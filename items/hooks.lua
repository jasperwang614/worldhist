-- items/hooks.lua — 登基 / 吞并 / 庇护系统（对应设计案 §2.1/§2.2，开发规范 §5.2）
-- 吞并系统的所有状态读写只经过本文件的函数（开发规范 §10）。
-- 会话内状态放 HIST（不序列化）；跨存档状态只存卡自身的 ability（原版序列化）。

HIST = HIST or SMODS.current_mod

-- ============ 数值 ============

-- 元老：皇帝触发效果时，场上每位带 hist_senator 角标的小丑各 +N 倍率（凯撒登基时授予左右邻座）
HIST.SENATOR_MULT = 8

-- ============ 时局计分规则（数据在 items/omens.lua 的池子里）============
-- lock_suit：只有该花色参与计分。
--   挂点是 G.FUNCS.get_poker_hand_info 的返回值——原版 evaluate_play 的计分循环
--   只遍历它返回的 scoring_hand（state_events.lua），smods 也重写了同一个函数，
--   返回值结构一致（overrides.lua:1575）。预览和结算共用这一个入口，
--   所以过滤是无条件的：UI 上看到多少分，结算就是多少分。
local OMEN_LOCK_SUIT = {
	court_of_hearts = "Hearts",
	spade_empire = "Spades",
}

function HIST.omen_lock_suit()
	local k = G.GAME and G.GAME.hist_omen
	return k and OMEN_LOCK_SUIT[k] or nil
end

function HIST.omen_score()
	local k = G.GAME and G.GAME.hist_omen
	local o = k and HIST.omens and HIST.omens[k]
	if not o then
		return nil
	end
	-- 大清洗的收益绑定"确实烧掉了一个花色"：牌组薄到没烧成时不给 +20 筹码，
	-- 否则就成了"付不出代价却照拿收益"。
	if k == "purge_suit" and not (G.GAME and G.GAME.hist_purged_suit) then
		return nil
	end
	return o.score
end

local get_poker_hand_info_ref = G.FUNCS.get_poker_hand_info
function G.FUNCS.get_poker_hand_info(cards, ...)
	local a, b, c, d, e = get_poker_hand_info_ref(cards, ...)
	local suit = HIST.omen_lock_suit()
	if suit and type(d) == "table" then
		local keep = {}
		for _, card in ipairs(d) do
			if card.base and card.base.suit == suit then
				keep[#keep + 1] = card
			end
		end
		d = keep
	end
	return a, b, c, d, e
end

-- Splash（原版小丑「水花」）会绕开上面的花色过滤。
-- 原版 evaluate_play 拿到 scoring_hand 之后还有一段（state_events.lua）：
--     if next(find_joker('Splash')) then scoring_hand[i] = G.play.cards[i] end
-- 也就是只要场上有 Splash，打出的每一张牌都会重新进入计分表，
-- 锁花色的代价当场归零（还白拿红桃 +4 / 黑桃 +50）。
-- find_joker 是全局函数（functions/misc_functions.lua），返回小丑表，调用方用 next() 判空；
-- 锁花色时让它返回空表，Splash 就"不存在"了。
-- ★ 不用包装 evaluate_play：smods 的 Blind:debuff_hand（overrides.lua:2584）也调 find_joker('Splash')
--   来算 Boss 的废牌型范围，包这一层两条路径同时生效，口径一致。
-- ★ 石头牌另说：它没有花色（原版把纯筹码牌视作不依赖花色），锁花色时仍按原版逻辑计分，
--   但拿不到 +50/+4 的花色加成（下面 get_chip_bonus / get_chip_mult 有花色判定）。
-- ★ 幂等标记：mod 重载时 hooks.lua 会再执行一遍，没有标记就会把包装套在自己身上，无限递归。
if not _G.HIST_FIND_JOKER_WRAPPED and type(find_joker) == "function" then
	_G.HIST_FIND_JOKER_WRAPPED = true
	local find_joker_ref = find_joker
	function find_joker(name, ...)
		if name == "Splash" and HIST.omen_lock_suit() then
			return {}
		end
		return find_joker_ref(name, ...)
	end
end

-- 察举制：所有牌型升级效果翻倍。level_up_hand 是全局函数（common_events.lua），
-- 包在这里后，星球牌 / 券 / 小丑等所有升级来源都多升 1 级。
local level_up_hand_ref = level_up_hand
function level_up_hand(card, hand, instant, amount)
	local amt = amount or 1
	if G.GAME and G.GAME.hist_omen == "meritocracy" then
		amt = amt + 1
	end
	return level_up_hand_ref(card, hand, instant, amt)
end

-- 时局计分加成（血色宫廷 / 黑铁时代 / 大清洗）
-- ★ 必须挂在 get_chip_bonus / get_chip_mult 上，不能挂 calculate_joker：
--   原版 eval_card 把扑克牌 calculate_joker 的返回值塞进 ret.jokers 子表，
--   而 evaluate_play 的计分循环只读 effects[ii].chips / .mult 这两个**顶层**字段，
--   并不会展开 jokers 子表 —— 从 calculate_joker 加数是无效的。
--   get_chip_bonus / get_chip_mult 的返回值才是真正进计分池的数值。
local get_chip_bonus_ref = Card.get_chip_bonus
function Card:get_chip_bonus()
	local n = get_chip_bonus_ref(self)
	local s = HIST.omen_score()
	if s and s.chips and not self.debuff
		and (not s.suit or (self.base and self.base.suit == s.suit))
	then
		n = n + s.chips
	end
	return n
end

local get_chip_mult_ref = Card.get_chip_mult
function Card:get_chip_mult()
	local n = get_chip_mult_ref(self)
	local s = HIST.omen_score()
	-- 幸运牌未触发时 get_chip_mult 返回 0，这不是"基础倍率 0"，不能往上加
	local lucky_miss = self.ability and self.ability.effect == "Lucky Card" and not self.lucky_trigger
	if s and s.mult and not self.debuff and not lucky_miss
		and (not s.suit or (self.base and self.base.suit == s.suit))
	then
		n = n + s.mult
	end
	return n
end

-- ============ 判定 ============

-- 皇帝判定：只有皇帝形态算皇帝（设计案 §2.1 补充拍板）
function HIST.is_emperor(card)
	return card
		and card.config
		and card.config.center
		and HIST.emperor_keys[card.config.center.key]
		or false
end

-- 返回场上第一张可登基人物（v1 只有一对形态；多形态后改返回列表交给器物选目标）
function HIST.find_crownable()
	if not G.jokers then
		return nil
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.config and c.config.center and HIST.forms[c.config.center.key] then
			return c
		end
	end
	return nil
end

-- 场上是否存在皇帝形态（蒙恬、罗伯斯庇尔等"皇帝在场"判定用）
function HIST.emperor_present()
	if not G.jokers then
		return false
	end
	for _, c in ipairs(G.jokers.cards) do
		if HIST.is_emperor(c) then
			return true
		end
	end
	return false
end

-- 指定 key 的皇帝是否在场（路易十六通胀用）
function HIST.emperor_key_present(key)
	if not G.jokers then
		return false
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.config and c.config.center and c.config.center.key == key then
			return true
		end
	end
	return false
end

-- 空着的小丑槽位数（伊壁鸠鲁的"闲适"用；吞并释放的槽位算空位，天然协同）
function HIST.empty_joker_slots()
	if not G.jokers then
		return 0
	end
	local limit = G.jokers.config and G.jokers.config.card_limit or 0
	return math.max(0, limit - #G.jokers.cards)
end

-- 某张小丑左右相邻的小丑数量（苏秦"合纵"用；位置机制，场上顺序即 G.jokers.cards 顺序）
function HIST.neighbour_count(card)
	if not (G.jokers and card) then
		return 0
	end
	local cards = G.jokers.cards
	local n = 0
	for i, c in ipairs(cards) do
		if c == card then
			if cards[i - 1] then
				n = n + 1
			end
			if cards[i + 1] then
				n = n + 1
			end
			break
		end
	end
	return n
end

-- 质数判定（毕达哥拉斯"万物皆数"用；点数之和最小 2 张×A14=…，上界不设）
function HIST.is_prime(n)
	n = math.floor(n or 0)
	if n < 2 then
		return false
	end
	if n % 2 == 0 then
		return n == 2
	end
	local i = 3
	while i * i <= n do
		if n % i == 0 then
			return false
		end
		i = i + 2
	end
	return true
end

-- ★ 统一静默判定：罗伯斯庇尔的"嫌疑"与光荣革命的"议会架空"走同一条静默通道
--   两者都只让小丑不结算，不动 debuff（避免和原版每手 debuff 重算打架）
function HIST.is_silenced(card)
	if not card then
		return false
	end
	if HIST.suspect_card == card then
		return true
	end
	return (card.ability and card.ability.hist_silenced) or false
end

-- ★ 光荣革命（Voucher）：每回合开始，最右侧的小丑被议会架空——本回合静默
--   只静默一张、且总是最右（玩家可控：把想保的往左挪），代价可预期
function HIST.glorious_silence()
	if not (G.jokers and G.jokers.cards) then
		return
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.ability.hist_silenced then
			c.ability.hist_silenced = nil
			c:remove_sticker("hist_silenced")
		end
	end
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_glorious"] and #G.jokers.cards > 0 then
		local last = G.jokers.cards[#G.jokers.cards]
		last.ability.hist_silenced = true
		last:add_sticker("hist_silenced", true)
	end
end

-- ============ 登基 ============

-- 凯撒登基：左右相邻的小丑获授"元老"角标（皇帝触发效果时，每位元老 +SENATOR_MULT 倍率）
-- 只授给普通小丑：皇帝不吃皇帝，被吞并的壳已有主人，都不授衔
function HIST.roman_senate(caesar)
	if not (G.jokers and caesar) then
		return
	end
	local idx
	for i, c in ipairs(G.jokers.cards) do
		if c == caesar then
			idx = i
			break
		end
	end
	if not idx then
		return
	end
	local granted = 0
	for _, i in ipairs({ idx - 1, idx + 1 }) do
		local c = G.jokers.cards[i]
		if c and c ~= caesar
			and not HIST.is_emperor(c)
			and not (c.ability and c.ability.hist_absorbed)
			and not (c.ability and c.ability.hist_senator)
		then
			c.ability.hist_senator = true
			c:add_sticker("hist_senator", true)
			c:juice_up(0.3, 0.5)
			granted = granted + 1
		end
	end
	return granted
end

-- 登基：人物 → 皇帝形态（同一张卡转形态，站位/版面保留），随即吞并全场（登朝）
function HIST.crown(card)
	if not (card and card.config and card.config.center) then
		return false
	end
	local emperor_key = HIST.forms[card.config.center.key]
	if not emperor_key or HIST.is_emperor(card) then
		return false
	end
	-- set_ability(center, initial, delay_sprites)：initial=true 不广播 setting_ability（smods overrides.lua:2701）
	card:set_ability(G.P_CENTERS[emperor_key], true, nil)
	-- 登朝即吞并为秦始皇专属（设计案 §2.1）：只有登记在 coronation_swallow 的皇帝才吞全场
	if HIST.coronation_swallow[emperor_key] then
		HIST.swallow_all(card)
	end
	-- 凯撒：登基即召开元老院——左右邻座受衔（元老效果见 Card:calculate_joker 包装）
	if emperor_key == "j_hist_caesar" then
		HIST.roman_senate(card)
	end
	card:juice_up(0.3, 0.5)
	return true
end

-- ============ 吞并（套壳）============

-- ★ 槽位增减的唯一通道：CardArea:change_size(delta)。
--   1.0.1o 的 config.card_limit 是元表虚字段（cardarea.lua:13）：读 = total_slots - extra_slots_used
--   （可能过期），写 = 只改 card_limits.mod、不刷 total_slots——直接 "+1" 读到过期值会被吞，
--   两次吞并 mod 只剩 1（实测 HUD 卡在 3/6 的根因）。change_size 的 SMODS bypass 正确累加 mod
--   （cardarea.lua:114），再镜像 smods utils.lua:3696 的公式立即刷新 total_slots。
function HIST.change_joker_limit(delta)
	if not G.jokers then
		return
	end
	G.jokers:change_size(delta)
	local cl = G.jokers.config.card_limits
	if cl then
		-- 同上兜底：字段缺失时这里设置的 total_slots 与元表读 card_limit 都会算错
		if cl.extra_slots_used == nil then
			cl.extra_slots_used = 0
		end
		cl.total_slots = (cl.extra_slots or 0) + (cl.base or 0) + (cl.mod or 0)
	end
	HIST.expected_limit = G.jokers.config.card_limit
end

-- 吞并一个小丑：打标 + 角标 + 释放槽位 + 记清单 + 会话内反向链接
-- 皇帝与壳都留在 G.jokers，序列化天然安全；断头台/出售皇帝时 unswallow_all 原地复活。
function HIST.swallow(emperor, target)
	if not (emperor and target and target ~= emperor) then
		return false
	end
	-- 皇帝不吃皇帝（设计案 §2.2）；一仆不事二主
	if HIST.is_emperor(target) or (target.ability and target.ability.hist_absorbed) then
		return false
	end
	target.ability.hist_absorbed = true
	target.hist_emperor = emperor -- 仅会话内，读档后由 start_run 钩子重建
	target:add_sticker("hist_swallowed", true)
	-- 吞并即释放槽位：壳仍占一个计数位（仍在 G.jokers.cards，判定是 #cards < card_limit），
	-- 所以走负片版同款的 +1 补偿记账（dump Card.lua:551 negative 分支同向）；
	-- 郡县制 Voucher 再 +1：吞并即扩张（设计案 §10.2，见 policies.lua）
	-- 吞并即释放：+1 补偿（壳仍占计数位）；郡县制再 +1（吞并即扩张）
	-- 不看 added_to_deck：壳恰处于 debuff 瞬窗（原版 remove_from_deck(true) 会让它变 false）时
	-- 也要照常计账，否则此时吞并会永久漏账；hist_limit_applied 标志保证收支严格对称
	--
	-- 负片壳例外：负片自身已经由原版 add_to_deck 的 edition.negative 分支 +1 自由槽，
	-- 我们的补偿不再叠加（否则双重腾位）；它的收费/回收也全权交还原版
	target.hist_limit_applied = nil
	target.hist_junxian_applied = nil
	if not (target.edition and target.edition.negative) then
		HIST.change_joker_limit(1)
		target.hist_limit_applied = true
	end
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_junxian"] then
		HIST.change_joker_limit(1)
		target.hist_junxian_applied = true
	end
	HIST.dbg(("[worldhist] swallow %s(neg=%s) -> limit=%d cards=%d"):format(
		target.config.center.key, tostring(target.edition and target.edition.negative),
		G.jokers.config.card_limit, #G.jokers.cards))
	local e = emperor.ability.extra
	e.absorbed = e.absorbed or {}
	e.absorbed[#e.absorbed + 1] = target.config.center.key
	target:juice_up(0.3, 0.5)
	return true
end

-- 登朝：吞并场上所有可吞小丑
function HIST.swallow_all(emperor)
	if not G.jokers then
		return
	end
	for _, c in ipairs(G.jokers.cards) do
		if c ~= emperor then
			HIST.swallow(emperor, c)
		end
	end
end

-- 是否真的在盲注里打牌（SELECTING_HAND / HAND_PLAYED / DRAW_TO_HAND）。
-- 别用 G.GAME.blind 判：击败 Boss 后它仍指向那个盲注，直到下一个盲注开始。
function HIST.in_blind_state()
	local st = G.STATE
	return st == G.STATES.SELECTING_HAND
		or st == G.STATES.HAND_PLAYED
		or st == G.STATES.DRAW_TO_HAND
end

-- 某人名下是否还有壳（旧存档兜底：曾用「抢壳」的存档里，壳可能挂在非 emperor_keys 的卡上，
-- 出售/销毁时必须能识别出来归还槽位，不能只靠 is_emperor 判定）
function HIST.has_shells(owner)
	if not G.jokers then
		return false
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.ability.hist_absorbed and c.hist_emperor == owner then
			return true
		end
	end
	return false
end

-- 解除吞并（出售/断头台/皇帝被毁）：恢复独立 + 归还槽位（树倒猢狲散）
function HIST.unswallow_all(emperor)
	if not G.jokers then
		return
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.ability.hist_absorbed and c.hist_emperor == emperor then
			c.ability.hist_absorbed = nil
			c.hist_emperor = nil
			c:remove_sticker("hist_swallowed")
			-- 对称回收：只看已计账标志（负片壳没有补偿账，这里自动跳过；郡县制按各自标志收）
			if c.hist_limit_applied then
				c.hist_limit_applied = nil
				HIST.change_joker_limit(-1)
			end
			if c.hist_junxian_applied then
				c.hist_junxian_applied = nil
				HIST.change_joker_limit(-1)
			end
			HIST.dbg(("[worldhist] unswallow %s -> limit=%d"):format(
				c.config.center.key, G.jokers.config.card_limit))
		end
	end
	if emperor.ability and emperor.ability.extra then
		emperor.ability.extra.absorbed = {}
	end
	HIST.expected_limit = G.jokers.config.card_limit
	HIST.dbg(("[worldhist] unswallow_all -> limit=%d cards=%d"):format(
		G.jokers.config.card_limit, #G.jokers.cards))
end

-- ============ 全局钩子 ============

-- ★ 槽位字段兜底（2026-09-14 崩溃修复）
--   smods src/utils.lua:3662 直接拿 card_limits.extra_slots_used 做算术，且没有 or 0 保护
--   （原版元表读 card_limit 有 or 0 保护，smods 这一行没有）。该字段只在
--   `if not G.TAROT_INTERRUPT then` 分支里赋值，而 G.TAROT_INTERRUPT 在使用消耗牌期间
--   等于 G.STATE（button_callbacks.lua:2212）。于是：某 joker 区的第一次 update 若正好
--   落在消耗牌结算期间（本 mod 的断头台就是消耗牌），字段永远是 nil -> 每帧 update 崩：
--   "utils.lua:3662: attempt to perform arithmetic on field 'extra_slots_used' (a nil value)"
--   这里在每次调用前补 0（兜住所有创建路径：init、读档 load、其它 mod 新建区），
--   并打印一次现场信息便于确认根因。
local HIST_slot_fix_logged = false
local handle_card_limit_ref = CardArea.handle_card_limit
function CardArea:handle_card_limit(...)
	local cl = self.config and self.config.card_limits
	if cl and cl.extra_slots_used == nil then
		cl.extra_slots_used = 0
		if not HIST_slot_fix_logged then
			HIST_slot_fix_logged = true
			HIST.dbg(("[worldhist] slot fix: extra_slots_used 补 0 (type=%s, is_G.jokers=%s, TAROT_INTERRUPT=%s)")
				:format(
					tostring(self.config and self.config.type),
					tostring(G.jokers and self == G.jokers),
					tostring(G.TAROT_INTERRUPT)
				))
		end
	end
	return handle_card_limit_ref(self, ...)
end

-- ★ 统一代发的门：被吞小丑静默，只有皇帝派发期间放行（HIST.dispatching 标志）
--   挂在 Card:calculate_joker 上：原版 1.0.1o 没有 Card:calculate，小丑结算全部走这里
--   （dump Card.lua:2655，smods overrides.lua:2693 在其外再包一层）。
--   副作用：皇帝（及壳）被 Boss debuff 时 calculate_joker 提前返回 → 帝国停摆（设计案 §一.5，自动成立）
local card_calculate_joker_ref = Card.calculate_joker
function Card:calculate_joker(context, ...)
	if self.ability and self.ability.hist_absorbed and not HIST.dispatching then
		return nil
	end
	-- 静默：被标记小丑本回合不结算（罗伯斯庇尔的"嫌疑"、光荣革命的"议会架空"）
	-- 与吞并门同一通道，皇帝代发时不拦截
	if HIST.is_silenced(self) and not HIST.dispatching then
		return nil
	end
	local ret, trig = card_calculate_joker_ref(self, context, ...)
	-- 验证弹窗掷点：每手一次，按场上带 hist_myth 标记的小丑数量计算
	if HIST.myth_verify_roll then
		HIST.myth_verify_roll(context)
	end
	-- 洛克·白板：这张卡刚真的触发了一次，场上每张白板 +1 经验（跨回合累计）
	HIST.blank_tick(self, context, ret, trig)
	-- 乾隆/弘历这类「每张计分牌各发一次」的筹码效果：若被放大器罩住，
	-- 在这里记账并摘掉，改由放大器在 joker_main 一次性结算（防止按牌数重复）
	HIST.ind_capture(self, ret, context)
	if context.joker_main then
		-- 莱布尼茨：左右相邻的小丑按 + → × → 幂 升阶（站位生效，永久）
		-- 先于牛顿跑：同一张卡同时吃到两张时，先升阶、再被逆转。
		HIST.leibniz_rewrite(self, ret)
		-- 牛顿：左邻那张小丑的效果被逆转（倍率 ↔ 筹码）
		HIST.newton_rewrite(self, ret)
	end
	-- 时局·军国主义：所有 X 倍率效果 ×1.25。
	-- 跳过蓝图/幻灵：它们自己不算 X 倍率，复制目标时目标卡的包装已经乘过一次。
	if ret and type(ret) == "table" and context.joker_main
		and G.GAME.hist_omen == "militarism"
		and self.ability and self.ability.set == "Joker"
		and self.ability.name ~= "Blueprint" and self.ability.name ~= "Brainstorm"
	then
		for _, k in ipairs({"xmult", "x_mult", "Xmult"}) do
			if type(ret[k]) == "number" and ret[k] ~= 1 then
				ret[k] = ret[k] * 1.25
			end
		end
	end
	-- ★ 元老（凯撒登基时授予邻座）：**皇帝触发效果时**，场上每位元老各 +SENATOR_MULT 倍率。
	--   触发者是皇帝，元老自己计分时不产生任何额外效果——所以这段放在 ret 出来之后，
	--   且条件里判的是 self（当前结算的这张卡）是不是皇帝。
	--   皇帝若被 debuff / 被噤声（ret == nil，原版提前返回），元老自然也不加。
	--   每位元老单独发 effect（不并进皇帝的 ret）：这样 +8 飘字和数字动画落在元老自己身上，
	--   而不是借用皇帝那张卡的反馈。
	if context.joker_main and type(ret) == "table" and HIST.is_emperor(self) then
		for _, c in ipairs(G.jokers and G.jokers.cards or {}) do
			if c.ability and c.ability.hist_senator
				and not c.ability.hist_absorbed
				and not c.debuffed
				and not HIST.is_silenced(c)
			then
				SMODS.calculate_effect({
					mult = HIST.SENATOR_MULT,
					message = localize("hist_senator_raise"),
					colour = G.C.MULT,
					card = c,
				}, c)
			end
		end
	end
	-- 石人一只眼（Voucher）：打出的牌型为高牌时，重新触发所有革命者小丑（设计案 §八）
	-- 实现：对原卡再结算一次，额外效果经 calculate_effect 转发；
	-- 蓝图/幻灵卡的 center.key 不是革命者 → 只翻原卡本尊
	if ret and not HIST.dispatching
		and context.joker_main
		and context.scoring_name == "High Card"
		and HIST.revolutionary_keys[self.config.center.key]
		and G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_stone_eye"]
	then
		local ret2, trig2 = card_calculate_joker_ref(self, context, ...)
		if ret2 or trig2 then
			if ret2 then
				SMODS.calculate_effect(ret2, self)
			end
			-- 这次是实打实的又一次触发（石人一只眼的重触发），白板也要记一笔
			HIST.blank_tick(self, context, ret2, trig2)
		end
	end
	return ret, trig
end

-- ★ 庇护：被吞小丑不可出售（售出按钮置灰；vanilla Card.lua:1975）
local can_sell_ref = Card.can_sell_card
function Card:can_sell_card(context)
	-- 周厉王·弭谤：本回合道路以目，什么都卖不得（设计案 §九）
	-- ⚠ 同印加：击败后 G.GAME.blind 仍指向他，只判 key 会让商店/开包阶段全都卖不了。
	local st = G.STATE
	local in_blind = st == G.STATES.SELECTING_HAND
		or st == G.STATES.HAND_PLAYED
		or st == G.STATES.DRAW_TO_HAND
	if in_blind and G.GAME.blind and G.GAME.blind.config and G.GAME.blind.config.blind
		and G.GAME.blind.config.blind.key == "bl_hist_zhouliwang"
	then
		return false
	end
	-- 琥珀屋：被点过的小丑身价翻倍且本局可破例出售一次，连永恒也能卖（设计案 §器物）
	if self.ability and self.ability.hist_amber then
		return true
	end
	if self.ability and self.ability.hist_absorbed then
		return false
	end
	return can_sell_ref(self, context)
end

-- ★ 结绳记事·印加（Boss）：本盲注内不能使用任何消耗牌（card.lua:1840 是唯一的可用性入口）
--   一个没有文字的帝国，靠绳结记账——你的塔罗、星球、器物在这片土地上都读不出来
--   ⚠ 必须限定"盲注进行中"：击败印加后 G.GAME.blind 仍指向它（直到下个盲注开始），
--     只判 key 会把商店、开包、结算整个阶段的所有消耗牌一起置灰——玩家会以为卡坏了。
--     原版允许用牌的状态只有 SELECTING_HAND / HAND_PLAYED / DRAW_TO_HAND。
local can_use_consumeable_ref = Card.can_use_consumeable
function Card:can_use_consumeable(any_state, skip_check)
	local b = G.GAME and G.GAME.blind
	local st = G.STATE
	local in_blind = st == G.STATES.SELECTING_HAND
		or st == G.STATES.HAND_PLAYED
		or st == G.STATES.DRAW_TO_HAND
	if in_blind and b and b.config and b.config.blind
		and b.config.blind.key == "bl_hist_inca"
	then
		return false
	end
	return can_use_consumeable_ref(self, any_state, skip_check)
end

-- ★ 出售钩子：卖皇帝先放壳（树倒猢狲散）；路易十六的头在革命者 Boss 战中出售 → 终结该 Blind
--   （blind:defeat 与 Cryptid lib/modifiers.lua:411 同款；revolution_bosses 罗伯斯庇尔加入后生效）
local sell_card_ref = Card.sell_card
function Card:sell_card()
	if self.config
		and self.config.center
		and self.config.center.key == "j_hist_louis_head"
		and G.GAME.blind
		and G.GAME.blind.config
		and G.GAME.blind.config.blind
		and HIST.revolution_bosses[G.GAME.blind.config.blind.key]
	then
		G.GAME.blind:defeat()
	end
	-- 卖皇帝先放壳；叶卡捷琳娜不是 emperor_keys 成员，但她抢来的壳同样要归还槽位，
	-- 所以判定用「名下有壳」而不是 is_emperor（否则那些 +1 永远收不回来）
	if HIST.is_emperor(self) or HIST.has_shells(self) then
		HIST.unswallow_all(self)
	end
	-- 范蠡：出售小丑 → 立即额外获得售价 × cash_rate 的现金（商店里也算）；
	-- 若这一卖发生在盲注内，再把售价 × per 压进下一手筹码（战斗中卖卡才有爆发）。
	-- 壳受庇护不能出售，所以永远吃不到被吞的卡——「留着代发」和「套现」互斥。
	if G.GAME and G.jokers and self.ability and self.ability.set == "Joker" then
		local in_blind = HIST.in_blind_state()
		for _, c in ipairs(G.jokers.cards) do
			if c ~= self and c.config and c.config.center
				and c.config.center.key == "j_hist_fanli"
				and c.ability and c.ability.extra
			then
				local price = self.sell_cost or 0
				local cash = math.max(1, math.floor(price * c.ability.extra.cash_rate))
				ease_dollars(cash)
				if in_blind then
					G.GAME.hist_fanli_pending = (G.GAME.hist_fanli_pending or 0)
						+ math.floor(price * c.ability.extra.per)
				end
			end
		end
	end
	return sell_card_ref(self)
end

-- ============ 赵高·指鹿为马：点击改花色 ============
-- 交互：点赵高进入改花色模式 → 点一张手牌 → 弹 overlay 选四种花色之一 → 改完退出
-- 频率：每个盲注（G.GAME.round）一次，记录在卡片的 ability.extra.used_round 上，
--       随存档保存，重开游戏也不会白嫖第二次。
HIST.zhaogao_round_key = function()
	if not G.GAME then
		return 0
	end
	local ante = (G.GAME.round_resets and G.GAME.round_resets.ante) or 0
	return ante * 100 + (G.GAME.round or 0)
end

HIST.zhaogao_used = function(card)
	return card and card.ability and card.ability.extra
		and card.ability.extra.used_round == HIST.zhaogao_round_key()
end

-- 真正改花色：就地换掉，永久生效（原版 Card:change_suit 会同步重算牌面）
HIST.zhaogao_apply = function(joker, target, suit)
	HIST.zhaogao_pick_joker = nil
	HIST.zhaogao_pick_target = nil
	if not (joker and joker.ability and joker.ability.extra and target and target.base) then
		return
	end
	if target.base.suit == suit then
		return
	end
	target:change_suit(suit)
	joker.ability.extra.used_round = HIST.zhaogao_round_key()
	card_eval_status_text(target, "extra", nil, nil, nil, {
		message = localize("hist_zhaogao_msg"),
		colour = (G.C.SUITS and G.C.SUITS[suit]) or G.C.GOLD,
	})
end

-- 花色选择面板：四颗按钮，底色即花色色，一眼能认
HIST.open_zhaogao_menu = function(joker, target)
	HIST.zhaogao_pick_joker = joker
	HIST.zhaogao_pick_target = target
	local function suit_button(suit, key)
		return UIBox_button({
			label = { localize("hist_suit_" .. key) },
			button = "hist_zhaogao_" .. key,
			colour = (G.C.SUITS and G.C.SUITS[suit]) or G.C.GOLD,
			minw = 3,
		})
	end
	G.FUNCS.overlay_menu({
		definition = create_UIBox_generic_options({
			contents = {
				{ n = G.UIT.R, config = { align = "cm", padding = 0.08 }, nodes = {
					{ n = G.UIT.T, config = {
						text = localize("hist_zhaogao_pick"),
						scale = 0.45,
						colour = G.C.UI.TEXT_LIGHT,
					} },
				} },
				{ n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
					suit_button("Spades", "spades"),
					suit_button("Hearts", "hearts"),
				} },
				{ n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
					suit_button("Clubs", "clubs"),
					suit_button("Diamonds", "diamonds"),
				} },
			},
		}),
	})
end

-- 四个按钮各自一个具名函数（不用循环闭包，避开 Lua 5.1 的捕获坑）
HIST.zhaogao_choose = function(suit)
	local joker, target = HIST.zhaogao_pick_joker, HIST.zhaogao_pick_target
	G.FUNCS.exit_overlay_menu()
	HIST.zhaogao_apply(joker, target, suit)
end
G.FUNCS.hist_zhaogao_spades = function() HIST.zhaogao_choose("Spades") end
G.FUNCS.hist_zhaogao_hearts = function() HIST.zhaogao_choose("Hearts") end
G.FUNCS.hist_zhaogao_clubs = function() HIST.zhaogao_choose("Clubs") end
G.FUNCS.hist_zhaogao_diamonds = function() HIST.zhaogao_choose("Diamonds") end

-- ============ 牛顿·反作用力：把左邻的计分效果整个逆转 ============
-- 不加分、不升阶，只做一件事：把左边那张卡的「倍率 ↔ 筹码」对调。
--   +倍率 ↔ +筹码        乘倍率 ↔ 乘筹码
-- 站位就是开关：想逆转谁就把他放在牛顿左边，挪走立刻恢复，不用点、不用次数限制。
-- 与莱布尼茨（左右相邻升阶）是两套相反的站位策略，同一张卡同时吃到会互相抵消，
-- 所以结算顺序固定为「先莱布尼茨、后牛顿」（见 Card:calculate_joker 包装）。
HIST.newton_locate = function()
	if not G.jokers or not G.jokers.cards then
		return nil
	end
	for i, c in ipairs(G.jokers.cards) do
		if c.config and c.config.center and c.config.center.key == "j_hist_newton" then
			return i, c
		end
	end
	return nil
end

-- 只看左边一张。逆转是单向的：牛顿右边的卡完全不受影响。
-- 命中时返回牛顿本尊（不是 true）：individual 型效果要按放大器分别记账。
HIST.newton_left = function(card)
	local i, me = HIST.newton_locate()
	if not i then
		return nil
	end
	if card ~= G.jokers.cards[i - 1] then
		return nil
	end
	return me
end

-- 两组键互换：a 组的值搬到 b 组，b 组的值搬回 a 组。
-- 必须收集完再统一写，否则 pairs 遍历顺序一变，mult → chips 和 chips → mult
-- 会互相覆盖，结果不可预测。
local function HIST_swap_effect(ret, a_keys, b_keys)
	local a, b, a_hit, b_hit
	for _, k in ipairs(a_keys) do
		if ret[k] ~= nil then
			a, a_hit = ret[k], true
			break
		end
	end
	for _, k in ipairs(b_keys) do
		if ret[k] ~= nil then
			b, b_hit = ret[k], true
			break
		end
	end
	if not (a_hit or b_hit) then
		return false
	end
	for _, k in ipairs(a_keys) do
		ret[k] = nil
	end
	for _, k in ipairs(b_keys) do
		ret[k] = nil
	end
	-- 统一落到标准键，免得把 mod 私有简写（xmult / xchips）传下去
	if a_hit then
		ret[b_keys[1]] = a
	end
	if b_hit then
		ret[a_keys[1]] = b
	end
	return true
end

HIST.newton_rewrite = function(card, ret)
	if type(ret) ~= "table" or not HIST.newton_left(card) then
		return
	end
	-- 先乘后加；两边都做，一张卡同时给 +N 和 ×X 时两个都要转，不能命中一个就 return。
	local touched = false
	if HIST_swap_effect(ret, { "x_mult", "xmult", "Xmult" }, { "x_chips", "xchips", "Xchip_mod" }) then
		touched = true
	end
	if HIST_swap_effect(ret, { "mult", "mult_mod", "h_mult" }, { "chips", "chip_mod", "h_chips" }) then
		touched = true
	end
	if touched then
		-- 原来的飘字还在说「倍率」，逆转后必须清掉，让游戏按新字段重新飘
		ret.message = nil
		ret.colour = nil
	end
end

-- ============ individual 型效果接入（乾隆御批 / 弘历练章）============
-- 这两张卡不在 joker_main 出效果，而是「每张计分牌各发一次」（context.individual）。
-- 放大器若在 individual 里直接改写，会按牌数重复：5 张牌各 +50 筹码，
-- 莱布尼茨升成乘算就是 ×1.5^5，牛顿逆转则是 +250 倍率，两边都会失控。
-- 所以 individual 阶段只做搬运：把原始筹码记到放大器名下，并把这笔效果从 ret 里摘掉；
-- 真正的换算留到放大器自己的 joker_main 一次性结算（HIST.leibniz_flush / HIST.newton_flush）。
-- 只搬「加筹码」：乘筹码（x_chips）在本 mod 里没有 individual 型的卡，
-- 硬搬会把逐张的乘数叠加成 2^N，再升幂直接算出 inf。
HIST.ind_pool = setmetatable({}, { __mode = "k" })
HIST.ind_hand = nil

HIST.ind_reset = function(hand)
	if not hand or hand == HIST.ind_hand then
		return
	end
	HIST.ind_hand = hand
	for k in pairs(HIST.ind_pool) do
		HIST.ind_pool[k] = nil
	end
end

local function HIST_ind_credit(owner, chips)
	local p = HIST.ind_pool[owner]
	if not p then
		p = { chips = 0 }
		HIST.ind_pool[owner] = p
	end
	p.chips = p.chips + chips
end

-- 出牌计分链的逐张阶段：命中就记账 + 摘掉，不在这里结算
HIST.ind_capture = function(self, ret, context)
	if type(ret) ~= "table" then
		return
	end
	if not (context.individual and context.cardarea == G.play) then
		return
	end
	-- 回合结束也会对留在手里的牌走一遍 individual，那不是出牌计分，不算「本手」
	if context.playing_card_end_of_round or context.end_of_round then
		return
	end
	local key, val
	for _, k in ipairs({ "chips", "chip_mod", "h_chips" }) do
		local v = ret[k]
		if type(v) == "number" and v > 0 then
			key, val = k, v
			break
		end
	end
	if not key then
		return
	end
	local lz = HIST.leibniz_adjacent(self)
	local nt = HIST.newton_left(self)
	if not lz and not nt then
		return
	end
	HIST.ind_reset(context.scoring_hand or (G.play and G.play.cards))
	if lz then
		HIST_ind_credit(lz, val)
	end
	if nt then
		HIST_ind_credit(nt, val)
	end
	ret[key] = nil
	-- 这笔筹码换了地方发，原来那张牌上的飘字也别留在原地
	ret.message = nil
	ret.colour = nil
end

-- 莱布尼茨：本手累计到的御批/练章筹码，整体升为 ×筹码
HIST.leibniz_flush = function(card)
	local p = HIST.ind_pool[card]
	if not p then
		return nil
	end
	HIST.ind_pool[card] = nil
	local total = p.chips or 0
	if total <= 0 then
		return nil
	end
	local e = (card.ability and card.ability.extra) or {}
	local per_chips = e.per_chips or 100
	local x = 1 + total / per_chips
	if x <= 1 then
		return nil
	end
	return {
		x_chips = x,
		message = HIST.loc_fmt("hist_leibniz_indchips", string.format("%.3g", x)),
		colour = G.C.CHIPS,
		card = card,
	}
end

-- 牛顿：把左邻累计到的御批/练章筹码逆转成 +倍率
HIST.newton_flush = function(card)
	local p = HIST.ind_pool[card]
	if not p then
		return nil
	end
	HIST.ind_pool[card] = nil
	local total = p.chips or 0
	if total <= 0 then
		return nil
	end
	return {
		mult = total,
		message = localize("hist_newton_swap"),
		colour = G.C.MULT,
		card = card,
	}
end

-- ============ 朱元璋·诛功臣：杀掉自己的小丑，永久化成倍率 ============
-- 点他进入诛杀模式 → 再点一张小丑 → 那张卡被永久摧毁，朱元璋永久 +per X 倍率。
-- 摧毁不是出售：不给钱、不触发范蠡、不给回收价——代价就是那张卡本身。
-- 与「人身保护」（大宪章）正面冲突：带 habeas 的卡杀不掉，这是该角标第一次真正保命。
HIST.can_manage_jokers = function()
	local st = G.STATE
	return st == G.STATES.BLIND_SELECT
		or st == G.STATES.SELECTING_HAND
		or st == G.STATES.SHOP
end

-- 带 #1# 占位的短提示：原版 localize{type='variable'} 只认 misc.v_dictionary，
-- 我们的短句都在 misc.dictionary 里，走那条路只会拿到 "ERROR"。这里自己补一次占位替换。
HIST.loc_fmt = function(key, ...)
	local s = localize(key)
	local args = { ... }
	if type(s) ~= "string" then
		return ""
	end
	return (s:gsub("#(%d)#", function(i)
		local v = args[tonumber(i)]
		return v ~= nil and tostring(v) or ""
	end))
end

-- ============ 洛克·白板：靠「别的卡触发」养大的阶梯卡 ============
-- 统计点选 Card:calculate_joker：1.0.1o 里小丑的每一次结算都必须经过它
-- （原版 card.lua 的 Card:calculate_joker，smods overrides.lua:2693 在外面再包一层）。
-- 只统计「出牌计分链」里的触发，判据是 context.scoring_hand——evaluate_play 构造的
-- 每个阶段 context 都带这个字段，而弃牌 / 回合结束 / 商店的 context 都不带。
-- 排除三类不是「本卡主动触发」的调用：
--   context.other_joker          —— 别的卡触发时回调我，不是我在触发
--   context.retrigger_joker_check —— 只是检查能不能重触发，还没真的触发
--   context.edition              —— 版本效果单算一次，会和主结算重复
--   context.repetition           —— 重触发检查，每张打出的牌各问一次，会把一次问询算成一次触发
-- 重触发（红蜡 / Hack / 蓝图 / 幻灵）会再进一次 calculate_joker，天然算作又一次触发。
HIST.BLANK_KEY = "j_hist_locke"
HIST.BLANK_STEPS = { 40, 100, 200, 350 }
-- 彩蛋：累计经验到一万，白板「完全觉醒」。卡面上不写，只飘字。
HIST.BLANK_AWAKEN = 10000

function HIST.blank_level(exp)
	local lv = 0
	for i, need in ipairs(HIST.BLANK_STEPS) do
		if (exp or 0) >= need then
			lv = i
		end
	end
	return lv
end

function HIST.blank_levelup(card, lv)
	-- 升级提示排在计分动画之后，否则会被随后的飘字盖掉
	G.E_MANAGER:add_event(Event({
		trigger = "after",
		delay = 0.1,
		func = function()
			if card and card.juice_up then
				card:juice_up(0.5, 0.4)
			end
			card_eval_status_text(card, "extra", nil, nil, nil, {
				message = HIST.loc_fmt("hist_locke_level", lv),
				colour = G.C.MULT,
			})
			return true
		end,
	}))
end

function HIST.blank_awaken(card)
	-- 排一个稍晚的事件：盖过升级飘字，也让觉醒那一下有单独的亮相
	G.E_MANAGER:add_event(Event({
		trigger = "after",
		delay = 0.35,
		func = function()
			if card and card.juice_up then
				card:juice_up(0.8, 0.6)
			end
			card_eval_status_text(card, "extra", nil, nil, nil, {
				message = HIST.loc_fmt("hist_locke_awaken"),
				colour = G.C.GOLD,
			})
			return true
		end,
	}))
end

function HIST.blank_tick(source, context, ret, triggered)
	if not (G.jokers and source and source.area == G.jokers) then
		return
	end
	if not (context and context.scoring_hand) then
		return
	end
	if context.other_joker or context.retrigger_joker_check or context.edition or context.repetition then
		return
	end
	-- 真的产生了效果才算触发；被 debuff / 被吞并 / 被噤声的卡在包装里已经提前返回 nil。
	-- triggered 是 SMODS 给卡自己留的「我处理了但没数值」的标记（calculate 的第二个返回值）。
	if not ((ret and next(ret)) or triggered) then
		return
	end
	if not (source.ability and source.ability.set == "Joker") then
		return
	end
	-- 本手累计：用 scoring_hand 的表身份判「换手了没有」。
	-- evaluate_play 每次出牌都新建一张 scoring_hand，同一手内 before/individual/main/after
	-- 各阶段共享同一个表引用，所以引用变了就是新的一手。
	-- 再叠一层 G.GAME.hands_played：它在计分结束后才 +1，同一手内恒定、每手不同，
	-- 用来兜住「表被复制过」这种极端情况。
	local hid = (G.GAME and G.GAME.hands_played) or 0
	if not rawequal(context.scoring_hand, HIST.blank_hand_tbl) or hid ~= HIST.blank_hand_id then
		HIST.blank_hand_tbl = context.scoring_hand
		HIST.blank_hand_id = hid
		HIST.blank_hand = 0
	end
	HIST.blank_hand = (HIST.blank_hand or 0) + 1
	-- 白板自己触发时不计（否则会自我加速）
	if source.config and source.config.center and source.config.center.key == HIST.BLANK_KEY then
		return
	end
	for _, c in ipairs(G.jokers.cards) do
		if c.config and c.config.center and c.config.center.key == HIST.BLANK_KEY then
			c.ability.extra = c.ability.extra or {}
			local before = c.ability.extra.exp or 0
			c.ability.extra.exp = before + 1
			if not c.ability.extra.awakened and c.ability.extra.exp >= HIST.BLANK_AWAKEN then
				c.ability.extra.awakened = true
				HIST.blank_awaken(c)
			end
			local lv_after = HIST.blank_level(c.ability.extra.exp)
			if lv_after > HIST.blank_level(before) then
				HIST.blank_levelup(c, lv_after)
			end
		end
	end
end

HIST.zhuyuanzhang_kill = function(joker, target)
	HIST.kill_mode = nil
	if not (joker and target and joker ~= target) then
		return
	end
	if joker.area ~= G.jokers or target.area ~= G.jokers then
		return
	end
	-- 人身保护：大宪章发的角标就是用来挡这一刀的
	if target.ability and target.ability.hist_habeas then
		card_eval_status_text(target, "extra", nil, nil, nil, {
			message = localize("hist_zhuyuanzhang_protected"),
			colour = G.C.RED,
		})
		return
	end
	if target.ability and target.ability.eternal then
		card_eval_status_text(target, "extra", nil, nil, nil, {
			message = localize("hist_zhuyuanzhang_eternal"),
			colour = G.C.RED,
		})
		return
	end
	-- 皇帝被杀：先放壳，否则壳挂在已死的卡上会被吞并门永久静默
	if HIST.is_emperor(target) or HIST.has_shells(target) then
		HIST.unswallow_all(target)
	end
	-- 被杀的若本身是壳：从旧主的清单里划掉，免得旧主的能力面板一直记着一个死人
	if target.ability and target.ability.hist_absorbed and target.hist_emperor then
		local owner = target.hist_emperor
		local list = owner.ability and owner.ability.extra and owner.ability.extra.absorbed
		if list then
			for i, k in ipairs(list) do
				if k == target.config.center.key then
					table.remove(list, i)
					break
				end
			end
		end
	end
	joker.ability.extra.x = (joker.ability.extra.x or 0) + joker.ability.extra.per
	card_eval_status_text(joker, "extra", nil, nil, nil, {
		message = HIST.loc_fmt("hist_zhuyuanzhang_gain", joker.ability.extra.per),
		colour = G.C.XMULT,
	})
	SMODS.destroy_cards({ target }, { pinch_anim = true })
end

-- ============ 莱布尼茨·运算升阶（+ → × → 幂） ============
-- 两条现成实现都看过了：
--   All-In-Jest  Items/Jokers/dor.lua：`local x = mult^powmult` 再 `Xmult_mod = x`，
--     等价于 mult^(1+powmult)。纯乘算字段，不依赖任何第三方。
--   Cryptid      items/epic.lua（starfruit）：直接返回 `emult`，走 Talisman/Amulet 的
--     e_mult 通道；Amulet/talisman/effects.lua 里 setfn[1] 就是 `c ^ a`。
-- 我们走 dor 那条：数学上完全等价于取幂，Amulet 装没装都一定生效，不会因为
-- e_mult 没注册就被 SMODS 静默丢掉。

-- 由「当前值 cur」与「目标指数 f」算出要乘上去的系数：cur * k = cur^f。
-- 结果封顶 1e15（与牛顿同口径），否则一次取幂就能冲到 inf，后面 ± 全被打坏。
HIST.leibniz_ratio = function(cur, f)
	if cur == nil or type(f) ~= "number" or f <= 1 then
		return nil
	end
	local function clean(v)
		if type(v) ~= "number" then
			return v
		end
		if v ~= v or v == math.huge then
			return nil
		end
		if v > 1e15 then
			v = 1e15
		end
		return v
	end
	if type(cur) == "number" then
		if cur <= 1 then
			return nil
		end
		local nv = clean(cur ^ f)
		if not nv then
			return nil
		end
		return nv / cur
	end
	-- Amulet/Talisman 的 cdata：交给自身运算符，别经 tonumber（会变 inf）
	local ok, ratio = pcall(function()
		return cur ^ f / cur
	end)
	if ok then
		return clean(ratio)
	end
	return nil
end

-- 把「乘算 X」升成「当前值取 f 次方」：f = 1 + (X-1) / pow_div。
-- pow_div=2 时 X2→^1.5、X3→^2、X5→^3。
-- 刻意不做 f = X：这是永久每手生效，X3 直接 mult^3 一局就能把倍率轴打穿。
HIST.leibniz_grade = function(cur, x, pow_div)
	if type(x) ~= "number" or x <= 1 then
		return nil, nil
	end
	local f = 1 + (x - 1) / (pow_div or 2)
	if f <= 1 then
		return nil, nil
	end
	return HIST.leibniz_ratio(cur, f), f
end

-- 找出场上那张莱布尼茨。没有就返回 nil：卡被卖了/被吞了，加成立刻停。
HIST.leibniz_locate = function()
	if not G.jokers or not G.jokers.cards then
		return nil
	end
	for i, c in ipairs(G.jokers.cards) do
		if c.config and c.config.center and c.config.center.key == "j_hist_leibniz" then
			return i, c
		end
	end
	return nil
end

-- 这张卡是否紧挨着莱布尼茨。左右各一张，站位就是选择：
-- 想升谁就把他放在旁边，不用点击、不用绑定，卖卡换位立刻跟着变。
HIST.leibniz_adjacent = function(card)
	local i, me = HIST.leibniz_locate()
	if not i then
		return nil
	end
	local cards = G.jokers.cards
	if card ~= cards[i - 1] and card ~= cards[i + 1] then
		return nil
	end
	return me
end

HIST.leibniz_rewrite = function(card, ret)
	if type(ret) ~= "table" then
		return
	end
	local me = HIST.leibniz_adjacent(card)
	if not me then
		return
	end
	local e = (me.ability and me.ability.extra) or {}
	local per = e.per or 4
	local per_chips = e.per_chips or 100
	local pow_div = e.pow_div or 2

	-- 倍率链，命中即止：① 已是 ×倍率 → 幂；② +倍率 → ×倍率。
	-- 先判乘算，否则一张同时给 +N 和 ×X 的卡会被从高档降回低档。
	for _, k in ipairs({ "x_mult", "xmult", "Xmult" }) do
		local x = ret[k]
		if type(x) == "number" and x > 1 then
			local ratio, f = HIST.leibniz_grade(mult, x, pow_div)
			if ratio then
				ret[k] = ratio
				ret.message = HIST.loc_fmt("hist_leibniz_powmult", string.format("%.2g", f))
				ret.colour = G.C.XMULT
			end
			return
		end
	end
	for _, k in ipairs({ "mult", "mult_mod", "h_mult" }) do
		local v = ret[k]
		if type(v) == "number" and v > 0 then
			ret[k] = nil
			ret.Xmult = (ret.Xmult or 1) * (1 + v / per)
			return
		end
	end

	-- 筹码链同理。筹码基数动辄上百，除数要大得多，否则 +50 筹码就成了 ×13。
	for _, k in ipairs({ "x_chips", "xchips", "Xchip_mod" }) do
		local x = ret[k]
		if type(x) == "number" and x > 1 then
			local ratio, f = HIST.leibniz_grade(hand_chips, x, pow_div)
			if ratio then
				ret[k] = ratio
				ret.message = HIST.loc_fmt("hist_leibniz_powchips", string.format("%.2g", f))
				ret.colour = G.C.CHIPS
			end
			return
		end
	end
	for _, k in ipairs({ "chips", "chip_mod", "h_chips" }) do
		local v = ret[k]
		if type(v) == "number" and v > 0 then
			ret[k] = nil
			ret.x_chips = (ret.x_chips or 1) * (1 + v / per_chips)
			return
		end
	end
end


-- ★ 点击交互：点皇帝进入吞并模式 → 再点任意小丑完成吞并；再点皇帝取消。
--   （Cryptid items/pointer.lua Card:click 包装同款先例）
local card_click_ref = Card.click
function Card:click()
	-- 拿破仑：自己加冕——点击可自登基人物即登基，无需器物（设计案 §六.2）
	if self.config and self.config.center
		and HIST.self_crowning[self.config.center.key]
		and self.area == G.jokers
	then
		HIST.crown(self)
		return
	end
	-- 吞并为秦始皇专属（设计案 §2.1/§5，设计者 2026-09-04 拍板）：
	-- 只有登记在 coronation_swallow 的皇帝能进入吞并模式。其他皇帝有皇帝形态但不能吞——
	-- 统一代发的循环只写在秦始皇卡上（emperors.lua），别家吞了壳没人代发，
	-- 壳会被 calculate_joker 的吞并门永久静默，等于连吞几张废几张。
	if self.area == G.jokers
		and self.config and self.config.center
		and HIST.coronation_swallow[self.config.center.key]
	then
		if HIST.eat_mode == self then
			HIST.eat_mode = nil
		else
			HIST.eat_mode = self
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_eat_prompt"),
				colour = G.C.GOLD,
			})
		end
		return
	end
	-- 赵高：点他进入改花色模式，再点一张手牌 → 弹花色选择（每个盲注一次）
	if self.area == G.jokers and self.config and self.config.center
		and self.config.center.key == "j_hist_zhaogao"
	then
		if HIST.zhaogao_mode == self then
			HIST.zhaogao_mode = nil
		elseif HIST.zhaogao_used(self) then
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_zhaogao_used"),
				colour = G.C.RED,
			})
		elseif G.STATE ~= G.STATES.SELECTING_HAND then
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_zhaogao_nowhere"),
				colour = G.C.RED,
			})
		else
			HIST.zhaogao_mode = self
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_zhaogao_prompt"),
				colour = G.C.GOLD,
			})
		end
		return
	end
	-- 赵高模式下手牌点击：不再走原版选中，直接开面板
	if HIST.zhaogao_mode and self.area == G.hand then
		local joker = HIST.zhaogao_mode
		HIST.zhaogao_mode = nil
		if joker.area == G.jokers and not HIST.zhaogao_used(joker)
			and G.STATE == G.STATES.SELECTING_HAND
		then
			HIST.open_zhaogao_menu(joker, self)
		end
		return
	end
	-- 模式开着却点了别的卡（换盲注、逛商店、点错）→ 自动取消，避免下次误触
	if HIST.zhaogao_mode and self ~= HIST.zhaogao_mode then
		HIST.zhaogao_mode = nil
	end
	-- 朱元璋：点他进入诛杀模式，再点一张小丑
	if self.area == G.jokers and self.config and self.config.center
		and self.config.center.key == "j_hist_zhuyuanzhang"
	then
		if HIST.kill_mode == self then
			HIST.kill_mode = nil
		elseif not HIST.can_manage_jokers() then
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_zhuyuanzhang_nowhere"),
				colour = G.C.RED,
			})
		else
			HIST.kill_mode = self
			card_eval_status_text(self, "extra", nil, nil, nil, {
				message = localize("hist_zhuyuanzhang_prompt"),
				colour = G.C.RED,
			})
		end
		return
	end
	-- 诛杀模式下落子：点中的小丑即为刀下鬼
	if HIST.kill_mode and self.area == G.jokers and self ~= HIST.kill_mode then
		HIST.zhuyuanzhang_kill(HIST.kill_mode, self)
		return
	end
	if HIST.kill_mode and self ~= HIST.kill_mode then
		HIST.kill_mode = nil
	end
	-- （叶卡捷琳娜的抢壳点击入口已于 2026-11-28 删除：改为打 Boss 扩张槽位）
	if HIST.eat_mode and self.area == G.jokers and self ~= HIST.eat_mode
		and HIST.eat_mode.config and HIST.eat_mode.config.center
		and HIST.coronation_swallow[HIST.eat_mode.config.center.key]
	then
		local emperor = HIST.eat_mode
		if HIST.swallow(emperor, self) then
			HIST.eat_mode = nil
			card_eval_status_text(emperor, "extra", nil, nil, nil, {
				message = localize("hist_swallowed_msg"),
				colour = G.C.GOLD,
			})
		end
		return
	end
	return card_click_ref(self)
end

-- ★ 壳离场兜底：已计账的壳若未解除就被移出牌组（销毁类效果），在这里对称收回
local remove_from_deck_ref = Card.remove_from_deck
function Card:remove_from_deck(from_debuff)
	remove_from_deck_ref(self, from_debuff)
	-- from_debuff=true 是 debuff 瞬窗，不算真离场（负片版同款口径）
	if not from_debuff and self.ability and self.ability.hist_absorbed and self.hist_limit_applied then
		self.hist_limit_applied = nil
		HIST.change_joker_limit(-1)
		HIST.dbg(("[worldhist] shell left deck %s -> limit=%d"):format(
			self.config.center.key, G.jokers.config.card_limit))
	end
end

-- ★ 黑死病（Boss）：从牌组永久带走若干张牌（2026-09-11 新增批次）
--   牌组卡走 start_dissolve：原版 Card:remove 会把它从 G.playing_cards 里摘掉（card.lua:5150），
--   与手牌销毁同一条路径；牌组留 8 张底，避免把牌组抽干导致无牌可打
function HIST.plague_kill(n)
	if not (G.deck and G.deck.cards) then
		return 0
	end
	local pool = {}
	for _, c in ipairs(G.deck.cards) do
		pool[#pool + 1] = c
	end
	if #pool <= 8 then
		return 0
	end
	local take = math.min(n, #pool - 8)
	local killed = 0
	for _ = 1, take do
		if #pool == 0 then
			break
		end
		local victim = pseudorandom_element(pool, pseudoseed("hist_plague"))
		for i, c in ipairs(pool) do
			if c == victim then
				table.remove(pool, i)
				break
			end
		end
		if victim then
			victim:start_dissolve()
			killed = killed + 1
		end
	end
	return killed
end

-- ★ 科举制（Voucher）：回合结束时，把本回合打出次数最多的牌型升一级
--   level_up_hand(card, hand, instant, amount)（common_events.lua:470）；无来源卡时走 instant=true，
--   from=nil 时 SMODS.upgrade_poker_hands 内部对 card 做了判空（utils.lua:3773），安全
function HIST.keju_graduate()
	local counts = G.GAME.hist_hand_counts
	if not counts or not G.GAME.hands then
		return nil
	end
	local best, bestn = nil, 0
	for k, n in pairs(counts) do
		if G.GAME.hands[k] and n > bestn then
			best, bestn = k, n
		end
	end
	if not best then
		return nil
	end
	local ok = pcall(level_up_hand, nil, best, true, 1)
	HIST.dbg(("[worldhist] keju: %s x%d -> %s"):format(best, bestn, tostring(ok)))
	return best, ok
end

-- ★ 槽位自愈 + 罗伯斯庇尔的恐怖统治（设计案 §五.4）
local set_blind_sync_ref = Blind.set_blind
function Blind:set_blind(blind, reset, silent)
	set_blind_sync_ref(self, blind, reset, silent)
	HIST.suspect_card = nil
	-- 时局·乱世 / 治世：本局所有 Boss 的**要求分数**（chips，即界面上的那个大数字）修正。
	-- 幂等：以首次算出的原始 chips 为基准，reset=true 或重复 set_blind 时不会叠乘。
	if not reset and self.boss and self.chips then
		if not self.hist_base_chips then
			self.hist_base_chips = self.chips
		end
		local mul = (G.GAME.hist_omen == "chaos" and 1.35)
			or (G.GAME.hist_omen == "pax" and 0.8)
			or nil
		if mul then
			self.chips = math.max(1, math.floor(self.hist_base_chips * mul))
			self.chip_text = number_format(self.chips)
		end
	end
	-- 光荣革命：议会开会，最右那张本回合闭嘴
	HIST.glorious_silence()
	-- 黑死病：进场即从牌组带走 2 张（永久）
	-- ★ 幂等：Blind:set_blind 在同一盲注内会被反复调用（每手结算、UI 刷新、读档重建），
	--   没有 guard 就会每调一次扣 2 张，牌组被反复抽干（2026-11-27 实测踩到）。
	--   key 用「ante + 盲注位」，同一场 Boss 只结算一次；写在 G.GAME 上，读档也不会重复扣。
	if self.config and self.config.blind and self.config.blind.key == "bl_hist_plague" then
		local plague_key = tostring((G.GAME.round_resets and G.GAME.round_resets.ante) or 0)
			.. ":" .. tostring(G.GAME.blind_on_deck or "Boss")
		if G.GAME.hist_plague_key ~= plague_key then
			G.GAME.hist_plague_key = plague_key
			local killed = HIST.plague_kill(2)
			G.E_MANAGER:add_event(Event({
				trigger = "after",
				delay = 0.5,
				func = function()
					card_eval_status_text(G.GAME.blind, "extra", nil, nil, nil, {
						message = killed > 0 and localize("hist_plague_hit") or localize("hist_plague_spare"),
						colour = G.C.RED,
					})
					return true
				end,
			}))
		end
	end
	-- 罗伯斯庇尔：皇帝在场则随机一张非皇帝小丑（含吞并壳以外的独立小丑）标记"嫌疑"
	-- 嫌疑不走原版 debuff，靠结算门静默，避免和原版每手 debuff 重算打架
	if self.config and self.config.blind
		and self.config.blind.key == "bl_hist_robespierre"
		and HIST.emperor_present()
	then
		local pool = {}
		for _, c in ipairs(G.jokers.cards) do
			if not HIST.is_emperor(c) and not (c.ability and c.ability.hist_absorbed) then
				pool[#pool + 1] = c
			end
		end
		if #pool > 0 then
			HIST.suspect_card = pseudorandom_element(pool, pseudoseed("hist_robespierre"))
			HIST.suspect_card:add_sticker("hist_suspect", true)
		end
	end
	-- 玄奘：每 ante 开始取回一卷真经——随机生成 1 张星球牌（设计案 §十五·宗教史）
	local ante_now = G.GAME.round_resets and G.GAME.round_resets.ante or 0
	if ante_now ~= (HIST.last_ante or -1) and G.jokers then
		HIST.last_ante = ante_now
		for _, c in ipairs(G.jokers.cards) do
			if c.config.center.key == "j_hist_xuanzang" then
				local sutra = SMODS.create_card({ set = "Planet", area = G.consumeables })
				if sutra then
					sutra:add_to_deck()
					G.consumeables:emplace(sutra)
					sutra:juice_up(0.3, 0.5)
				end
			end
		end
		-- 时局·改朝换代：一旦抽到就开启轮换模式（G.GAME.hist_omen_rotating），
		-- 之后每 N 个底注从整个池子重抽一个，**换到别的时局也不停**，直到本局结束。
		-- hist_omen_ante 记在档里 → 读档不会重轮。
		local every = G.GAME.hist_omen_rotating and G.GAME.hist_omen_rotate_every
		if every and every > 0 and ante_now > 1
			and (ante_now - 1) % every == 0
			and G.GAME.hist_omen_ante ~= ante_now
			and HIST.rotate_omen
		then
			G.GAME.hist_omen_ante = ante_now
			HIST.rotate_omen()
		end
		-- 底注变了，"下次几号底注换"的倒计时要跟着变
		if HIST.refresh_omen_hud then
			HIST.refresh_omen_hud()
		end
	end
	-- 槽位自愈：若上限被外部重算洗掉，按记录值补回（必须走 change_size，禁裸写虚字段）
	if HIST.expected_limit and G.jokers and G.jokers.config.card_limit < HIST.expected_limit then
		HIST.change_joker_limit(HIST.expected_limit - G.jokers.config.card_limit)
		HIST.dbg("[worldhist] limit wiped, restored to " .. G.jokers.config.card_limit)
	end
end

-- DebugPlus 控制台诊断：控制台里运行 HIST.debug_limit() 查看当前记账
function HIST.debug_limit()
	local n, linked = 0, 0
	for _, c in ipairs(G.jokers.cards or {}) do
		if c.ability.hist_absorbed then
			n = n + 1
			if c.hist_emperor then
				linked = linked + 1
			end
		end
	end
	return ("cards=%d limit=%d shells=%d(linked=%d) expected_limit=%s junxian=%s"):format(
		#(G.jokers and G.jokers.cards or {}),
		G.jokers and G.jokers.config.card_limit or -1,
		n, linked,
		tostring(HIST.expected_limit),
		tostring(G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_junxian"]))
end

-- ★ 大宪章"人身保护"：拒绝一切 debuff（含易腐到期）
--   2026-11-28 修：此前只写了一个 HIST.set_debuff 函数，既没有 hook 也没有调用点，
--   1.0.1o 的 Card:set_debuff 根本不遍历 mod_list，所以「不会被禁用」一直是空话。
--   直接包原函数：有 habeas 标记时短路，不动 debuff 状态、也不做 remove_from_deck 记账。
local set_debuff_ref = Card.set_debuff
function Card:set_debuff(should_debuff)
	if should_debuff and self.ability and self.ability.hist_habeas then
		return
	end
	return set_debuff_ref(self, should_debuff)
end

-- ★ 路易十六：赤字通胀——皇帝在场时商店内卡牌价格 +1（设计案 §五.2）
--   set_cost 每次都从零重算 cost，这里追加不叠加
-- ★ 分封制：藩镇割据，卖地不值钱——小丑售价减半（设计案 §八）
local set_cost_ref = Card.set_cost
function Card:set_cost()
	set_cost_ref(self)
	if HIST.emperor_key_present("j_hist_louis16")
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = self.cost + 1
	end
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_fengjian"]
		and self.area == G.jokers
	then
		-- 原版 set_cost 每次都会先用 base_cost 重算一遍（sell_cost = floor(cost/2) + extra_value），
		-- 所以这里不是"累进衰减"，不存在叠多少次的问题——这里拿到的 sell_cost 永远是干净的原售价。
		-- 掉到 1 的真正原因：售价本来就是半价，再半价 = 成本/4，再向下取整；成本 6 → 3 → 1。
		-- 改成向上取整，严格按"售价减半"的字面走：6 → 3 → 2，8 → 4 → 2，10 → 5 → 3。
		self.sell_cost = math.max(1, math.ceil((self.sell_cost or 0) / 2))
	end
	-- 路易十四：朕即国家——商店内所有卡牌价格翻倍（设计案 §九）
	if G.GAME.blind and G.GAME.blind.config and G.GAME.blind.config.blind
		and G.GAME.blind.config.blind.key == "bl_hist_louis14"
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = self.cost * 2
	end
	-- 吕底亚铸币：史上第一批钱币——商店内所有卡牌与补强价格 -1（设计案 §八候选转正）
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_lydia"]
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = math.max(0, self.cost - 1)
	end
	-- 交子：北宋的预支——下一个商店所有价格 +2（延迟代价，跨 ante 记在 G.GAME 上）
	if (G.GAME.hist_surcharge or 0) > 0
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = self.cost + G.GAME.hist_surcharge
	end
	-- 时局·重商主义：商店所有价格 +25%（钱多但东西贵）
	if G.GAME.hist_omen == "mercantilism"
		and self.cost and self.cost > 0
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = math.max(self.cost + 1, math.ceil(self.cost * 1.25))
	end
	-- 时局·军械库 / 大赦天下：消耗牌价格 +50%（换槽位、换等级都要付账）
	if (G.GAME.hist_omen == "arsenal" or G.GAME.hist_omen == "jubilee")
		and self.ability and self.ability.consumeable
		and self.area and self.area.config and self.area.config.type == "shop"
	then
		self.cost = math.max((self.cost or 0) + 1, math.ceil((self.cost or 0) * 1.5))
	end
	-- 时局·门阀：小丑售价 -50%（开局送的小丑不能立刻变现）
	if G.GAME.hist_omen == "patronage"
		and self.ability and self.ability.set == "Joker"
		and self.area == G.jokers
	then
		self.sell_cost = math.max(1, math.floor((self.sell_cost or 0) / 2))
	end
end

-- ★ 券的 apply_to_run 转发（2026-11-29 修：郡县制/分封制/献土/梭伦改革…全部没生效的根因）
--   原版 Card:apply_to_run 是一串写死的 if center_table.name == "Overstock"/"Antimatter"/…
--   （card.lua 里只认原版券名），SMODS 并没有接管这个函数，所以 SMODS.Voucher 里写的
--   apply_to_run 从来没有被调用过——写了等于没写。这里补一层转发：
--   先跑原版硬编码逻辑，再跑本 mod 券自己的 apply_to_run。
--   调用点：Card:redeem()（买券时）、Card.apply_to_run(nil, center)（挑战/牌组开局送券）。
local apply_to_run_ref = Card.apply_to_run
function Card:apply_to_run(center)
	local ret = apply_to_run_ref(self, center)
	local c = center or (self and self.config and self.config.center)
	if c and c.set == "Voucher" and type(c.apply_to_run) == "function" then
		-- 以中心表为 self、卡牌为第二参：现有各券的 apply_to_run 都只读 G，不依赖入参
		c.apply_to_run(c, self)
	end
	return ret
end

-- ============ 负片小丑生成（图坦卡蒙的「诅咒回礼」）============
-- 原版 create_card 的 _rarity 参数不是稀有度层级，而是 0~1 的采样值：
-- get_current_pool 里写的是 `rarity > 0.95 and 3 or rarity > 0.7 and 2 or 1`，
-- 直接传 2 会被判成 3、传 1 也会被判成 3。所以这里自己按 G.P_JOKER_RARITY_POOLS[r] 抽，
-- 拿到 key 再走 forced_key 造卡，绕开那套采样。
HIST.spawn_negative_joker = function(rarity)
	if not G.jokers then
		return nil
	end
	local src = (G.P_JOKER_RARITY_POOLS and G.P_JOKER_RARITY_POOLS[rarity]) or {}
	local pool = {}
	for _, v in ipairs(src) do
		local center = v.key and G.P_CENTERS[v.key]
		local banned = G.GAME and G.GAME.banned_keys and G.GAME.banned_keys[v.key]
		if center and not banned then
			local ok = true
			if type(center.in_pool) == "function" then
				-- SMODS 的 in_pool(center, args) 返回 false = 这张不进池（皇帝形态等）
				ok = center.in_pool(center, {}) ~= false
			elseif center.in_pool == false then
				ok = false
			end
			if ok then
				pool[#pool + 1] = v.key
			end
		end
	end
	if #pool == 0 then
		pool = { "j_joker" }
	end
	local key = pseudorandom_element(pool, pseudoseed("hist_negative_" .. tostring(rarity)))
	local c = SMODS.add_card({
		key = key,
		area = G.jokers,
		edition = "negative",
		silent = true,
	})
	if c then
		c:juice_up(0.5, 0.8)
	end
	return c
end

-- ★ 销毁拦截：免死金牌（本局一次，用后即弃）与大宪章人身保护（当回合，可多次）都在此免除
--   SMODS.destroy_cards 内部同样走 start_dissolve，两条销毁路都被覆盖
local start_dissolve_ref = Card.start_dissolve
function Card:start_dissolve(dissolve_colours, silent, dissolve_time_fac, no_juice)
	if self.ability and (self.ability.hist_exempt or self.ability.hist_habeas) then
		if self.ability.hist_exempt then
			self.ability.hist_exempt = nil
			self:remove_sticker("hist_exempt")
		end
		card_eval_status_text(self, "extra", nil, nil, nil, {
			message = localize("hist_exempt_saved"),
			colour = G.C.GOLD,
		})
		return
	end
	local rets = { start_dissolve_ref(self, dissolve_colours, silent, dissolve_time_fac, no_juice) }
	-- 奥丁：每摧毁 1 张扑克牌，永久 +1 倍率（初始 +9）。
	-- 这里只认扑克牌（config.card 非空）；免死金牌救下的在前面已 return，不会算进来。
	if self.config and self.config.card and G.jokers and G.jokers.cards then
		for _, j in ipairs(G.jokers.cards) do
			local ctr = j.config and j.config.center
			if ctr and ctr.key == "j_hist_odin" and j.ability and j.ability.extra then
				j.ability.extra.mult = (j.ability.extra.mult or 0) + (j.ability.extra.gain or 1)
				j:juice_up(0.4, 0.5)
			end
		end
	end
	-- 销毁观察回调（司马迁"史家绝唱"用；免死金牌救下的不算，没死就不进这里）
	-- ★ 只统计小丑：黑死病等效果销毁的是扑克牌，不能给司马迁加成（2026-09-11 修）
	if self.ability and self.ability.set == "Joker" then
		if HIST.on_destroyed then
			HIST.on_destroyed(self)
		end
		-- 克伦威尔：只数「看着别人死」，自己死了当然不算；不在场上（商店/图鉴里）的也不数
		for c in pairs(HIST.destroy_watchers or {}) do
			if c ~= self and c.area == G.jokers and c.ability and c.ability.extra then
				c.ability.extra.kills = (c.ability.extra.kills or 0) + 1
			end
		end
	end
	return unpack(rets)
end

-- ★ 九十五条论纲：每回合第一次重掷免费（反对赎罪券）。
--   把重掷费用清零后调原版（原版扣 0 元）；已知小瑕疵：之后 calculate_reroll_cost 从 0 起涨，
--   本次商店后续重掷比正常便宜一点，草案阶段接受
local reroll_shop_ref = G.FUNCS.reroll_shop
function G.FUNCS.reroll_shop(e)
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_95thesis"]
		and not G.GAME.hist_free_reroll_used
		and (G.GAME.current_round.reroll_cost or 0) > 0
	then
		G.GAME.current_round.reroll_cost = 0
		G.GAME.hist_free_reroll_used = true
	end
	return reroll_shop_ref(e)
end

-- ★ 卢比孔河：骰子已掷下——本回合不能弃牌（state_events.lua:390 入口）
-- ★ 波拿巴：第一次弃牌后炮兵就位（下一手牌 +40 筹码，emperors.lua 消费标志）
local discard_ref = G.FUNCS.discard_cards_from_highlighted
function G.FUNCS.discard_cards_from_highlighted(e, hook)
	-- hook=true 是盲注强制弃牌（钩子盲注等），不是玩家主动弃牌：
	-- 不能被卢比孔河拦掉，也不该触发拿破仑的「第一次弃牌」炮兵就位
	if HIST.rubicon and not hook then
		return
	end
	if not hook then
		HIST.artillery_ready = true
	end
	return discard_ref(e, hook)
end

-- ★ 匕首：下一手计分时 +1~10 倍率
-- 消耗牌写入 HIST.pending_mult，这里在 joker 结算阶段消费：
--   SMODS.trigger_effects 对每张小丑调用一次，返回值直接累加进本手 mult；
--   只认 ability.set == "Joker"，避免在手牌计分阶段重复注入。
local trigger_effects_ref = SMODS.trigger_effects
function SMODS.trigger_effects(effects, card)
	if HIST.pending_mult
		and card and card.ability and card.ability.set == "Joker"
		and G.play and G.play.cards and #G.play.cards > 0
	then
		local n = HIST.pending_mult
		HIST.pending_mult = nil
		effects = effects or {}
		effects[#effects + 1] = {
			jokers = {
				mult = n,
				message = localize("hist_dagger_boost"),
				colour = G.C.MULT,
				card = card,
			},
		}
	end
	return trigger_effects_ref(effects, card)
end

-- ★ 手牌计数：路易·奥古斯特"每回合首手牌"判定用（结算期间读旧值，0 = 首手）
local evaluate_play_ref = G.FUNCS.evaluate_play
function G.FUNCS.evaluate_play(e)
	evaluate_play_ref(e)
	G.GAME.hist_hand_played = (G.GAME.hist_hand_played or 0) + 1
	-- 科举制：记本回合各牌型打出的次数（G.GAME.last_hand_played 由 evaluate_play_intro 写入）
	local hk = G.GAME.last_hand_played
	if hk and G.GAME.hands and G.GAME.hands[hk] then
		G.GAME.hist_hand_counts = G.GAME.hist_hand_counts or {}
		G.GAME.hist_hand_counts[hk] = (G.GAME.hist_hand_counts[hk] or 0) + 1
	end
end

local new_round_ref = new_round
function new_round()
	new_round_ref()
	G.GAME.hist_hand_played = 0
	G.GAME.hist_free_reroll_used = nil
	G.GAME.hist_hand_counts = nil -- 科举制：本回合牌型计数
	G.GAME.hist_printed = nil -- 古腾堡：本回合是否已印回一张
	HIST.suspect_card = nil
	-- 牛顿的升格是本回合态，进新盲注即清
	-- 点击模式都是会话态，进新盲注一律复位，免得下场一点就误触发
	HIST.kill_mode = nil
	-- 交子：代价持续一整个 ante，跨过即清账（使用时记的是"下个 ante"）
	if G.GAME.hist_surcharge_ante and G.GAME.round_resets
		and G.GAME.round_resets.ante > G.GAME.hist_surcharge_ante
	then
		G.GAME.hist_surcharge = nil
		G.GAME.hist_surcharge_ante = nil
	end
	-- 大宪章角标逐回合重发：先清上一回合的
	if G.jokers then
		for _, c in ipairs(G.jokers.cards) do
			if c.ability.hist_habeas then
				c.ability.hist_habeas = nil
				c:remove_sticker("hist_habeas")
			end
		end
		-- ★ 发放（2026-11-28 补）：此前只写了回收，从来没有发过——券买了等于白买。
		--   随机挑一张场上小丑（排除被吞并的壳：壳本来就静默，保护它没有意义）授「人身保护」。
		if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_magna_carta"] then
			local pool = {}
			for _, c in ipairs(G.jokers.cards) do
				if not (c.ability and c.ability.hist_absorbed) then
					pool[#pool + 1] = c
				end
			end
			if #pool > 0 then
				local pick = pseudorandom_element(pool, pseudoseed("hist_magna_carta"))
				pick.ability.hist_habeas = true
				pick:add_sticker("hist_habeas", true)
				pick:juice_up(0.3, 0.5)
			end
		end
	end
	-- 乾隆御批角标逐回合重发：先清旧（打在手牌上，回合结束牌已回牌堆）
	if G.playing_cards then
		for _, c in ipairs(G.playing_cards) do
			if c.ability.hist_yubi then
				c.ability.hist_yubi = nil
				c:remove_sticker("hist_yubi")
			end
		end
	end
	-- 卢比孔河/萨拉丁均为一次性回合态，回合开始清账
	HIST.rubicon = nil
	HIST.saladin_discount = nil
	-- 梭伦改革：回合开始 -$2（解除债务奴隶的赎金，设计案 §八）
	if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_solon"] then
		ease_dollars(-2)
	end
end

-- 数值安全转换（Talisman/Amulet 兼容，unproven 同款思路）
function HIST.num(v)
	if type(v) == "number" then
		return v
	end
	if type(v) == "string" then
		local s = v:gsub(",", ""):gsub("%s+", "")
		return tonumber(s) or 1
	end
	local ok, s = pcall(tostring, v)
	if ok and s then
		local n = tonumber((s:gsub(",", "")))
		if n then
			return n
		end
	end
	return 1
end

-- 大数域（Amulet / Talisman）：mult 与 hand_chips 可能是 OmegaNum 的 cdata。
-- 经 HIST.num 转成 number 会变成 inf，再做加减就把分数彻底打坏了。
-- 这两个包装：普通数字走原路，其它类型直接让 cdata 自己的运算符接管。
function HIST.mul(v, k)
	if type(v) == "number" then
		return v * k
	end
	if type(v) == "string" then
		local n = tonumber((v:gsub(",", "")))
		return n and n * k or v
	end
	local ok, r = pcall(function() return v * k end)
	return ok and r or v
end

function HIST.add(v, k)
	if type(v) == "number" then
		return v + k
	end
	if type(v) == "string" then
		local n = tonumber((v:gsub(",", "")))
		return n and n + k or v
	end
	local ok, r = pcall(function() return v + k end)
	return ok and r or v
end

-- ★ 政策 Voucher / 全局效果结算通道（SMODS 把各上下文喂给 current_mod.calculate，unproven 同款）
HIST.calculate = function(self, context)
	-- 时局·乱世 / 治世：Boss 掉落修正（end_of_round 在盲注通过后触发，blind.boss 仍是刚打的这个）
	if context.end_of_round and G.GAME and G.GAME.blind and G.GAME.blind.boss then
		if G.GAME.hist_omen == "chaos" then
			ease_dollars(12)
		elseif G.GAME.hist_omen == "pax" then
			ease_dollars(-5)
		end
	end
	if context.end_of_round and G.GAME and G.GAME.used_vouchers then
		local v = G.GAME.used_vouchers
		-- 献土：回合结束 +$5（割地换和平，设计案 §八）
		if v["v_hist_xiantu"] then
			ease_dollars(5)
		end
		-- 屯田：回合结束时每剩 1 次出牌次数 +$1（闲时屯田，设计案 §八）
		if v["v_hist_tuntian"] then
			local left = math.max(0, G.GAME.current_round.hands_left or 0)
			if left > 0 then
				ease_dollars(left)
			end
		end
		-- 常平仓：金钱归零时回合结束 +$15，每局 2 次（官仓赈济，设计案 §八）
		if v["v_hist_changping"] and HIST.num(G.GAME.dollars) <= 0
			and (G.GAME.hist_changping or 0) < 2
		then
			G.GAME.hist_changping = (G.GAME.hist_changping or 0) + 1
			ease_dollars(15)
		end
		-- 圈地运动：回合结束 +$3（上限代价在 apply_to_run，设计案 §八候选转正）
		if v["v_hist_enclosure"] then
			ease_dollars(3)
		end
		-- 东印度公司：回合结束时，存款每 $10 生 $1 利息，每回合上限 $5（设计案 §八候选）
		if v["v_hist_eic"] then
			local purse = math.max(0, math.floor(HIST.num(G.GAME.dollars)))
			local interest = math.min(5, math.floor(purse / 10))
			if interest > 0 then
				ease_dollars(interest)
			end
		end
		-- 科举制：本回合打出最多的牌型升一级（2026-09-11 新增批次）
		if v["v_hist_keju"] then
			local best = HIST.keju_graduate()
			if best then
				card_eval_status_text(G.deck and G.deck.cards[1] or G.jokers, "extra", nil, nil, nil, {
					message = localize(best, "poker_hands"),
					colour = G.C.MULT,
				})
			end
		end
	end
	-- 卢比孔河：本回合所有出牌 X2；拿破仑法典：每回合第一手牌按法律升一级
	-- 都在 initial_scoring_step 动全局倍率（unproven 验证过：before 上下文会被基础倍率冲掉）
	if context.initial_scoring_step and G.GAME then
		local msg, colour
		if HIST.rubicon then
			mult = mod_mult(HIST.mul(mult, 2))
			msg, colour = localize("hist_rubicon_x"), G.C.XMULT
		elseif G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_code_napoleon"]
			and (G.GAME.hist_hand_played or 0) == 0
			and context.scoring_name and G.GAME.hands[context.scoring_name]
		then
			local hand = G.GAME.hands[context.scoring_name]
			hand_chips = mod_chips(HIST.add(hand_chips, hand.l_chips or 0))
			mult = mod_mult(HIST.add(mult, hand.l_mult or 0))
			msg, colour = localize("hist_code_up"), G.C.MULT
		end
		-- 光荣革命：王还在，发言的是议会——每张仍在说话的小丑 +20 筹码
		if G.GAME.used_vouchers and G.GAME.used_vouchers["v_hist_glorious"] then
			local speaking = 0
			if G.jokers then
				for _, c in ipairs(G.jokers.cards) do
					if not HIST.is_silenced(c) then
						speaking = speaking + 1
					end
				end
			end
			if speaking > 0 then
				hand_chips = mod_chips(HIST.add(hand_chips, 20 * speaking))
				msg, colour = msg or localize("hist_parliament"), colour or G.C.CHIPS
			end
		end
		if msg then
			return { message = msg, colour = colour }
		end
	end
end

-- ============ 存档恢复 ============

-- 读档后：按皇帝身上的 absorbed 清单重建反向链接（card 引用不可序列化），
-- 并按实际壳数重贴槽位扣减（vanilla 的 card_limit 在读档时重算，负片同款自愈）。
local start_run_ref = Game.start_run
function Game:start_run(args)
	start_run_ref(self, args)
	-- 读档后把 HUD 上的时局文字恢复（HUD 可能在存档前就建好了）
	if HIST.refresh_omen_hud then
		HIST.refresh_omen_hud()
	end
	if not (G.jokers and G.jokers.cards) then
		return
	end
	for _, c in ipairs(G.jokers.cards) do
		c.hist_emperor = nil
	end
	for _, em in ipairs(G.jokers.cards) do
		if HIST.is_emperor(em) and em.ability.extra and em.ability.extra.absorbed then
			for _, key in ipairs(em.ability.extra.absorbed) do
				for _, c in ipairs(G.jokers.cards) do
					if c.ability.hist_absorbed and not c.hist_emperor and c.config.center.key == key then
						c.hist_emperor = em
						break
					end
				end
			end
		end
	end
	local n = 0
	for _, c in ipairs(G.jokers.cards) do
		if c.ability.hist_absorbed then
			n = n + 1
		end
	end
	-- card_limits 随存档持久化（CardArea:save 连 config 一起存，补偿已在档内），
	-- 读档只重建反向链接，不得重贴补偿
	HIST.expected_limit = G.jokers.config.card_limit
	HIST.dbg(("[worldhist] start_run: limit=%d cards=%d shells=%d"):format(
		G.jokers.config.card_limit, #G.jokers.cards, n))
end

-- ============ 旧存档兼容：星球卡补齐 hand_type ============
-- v0.3.2 及更早的星图卡没写 config.hand_type，旧存档里这些卡的 ability.consumeable
-- 是读档时整块还原的（Card:load 直接 self.ability = cardTable.ability），
-- 不会重新走 set_ability，于是读档后仍旧缺字段 → 继续置灰、用了也没效果。
-- 这里在读档后按 center.config 补一次，新存档与旧存档行为一致。
local hist_card_load_ref = Card.load
function Card:load(cardTable, other_card)
	hist_card_load_ref(self, cardTable, other_card)
	local center = self.config and self.config.center
	local hand_type = center and center.config and center.config.hand_type
	if hand_type and self.ability and (center.set == "Planet" or self.ability.set == "Planet") then
		self.ability.consumeable = self.ability.consumeable or {}
		self.ability.consumeable.hand_type = self.ability.consumeable.hand_type or hand_type
	end
end
