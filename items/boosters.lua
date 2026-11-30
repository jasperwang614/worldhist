-- 历史包：只出本 mod 的小丑（含皇帝形态），3 选 1。
-- 走 SMODS.Booster：lovely 的 booster.toml 会把 Card:open 里那段按名字找套路的
-- if/elseif 换成「SMODS 中心 → G.STATES.SMODS_BOOSTER_OPENED + 调 center:create_card」，
-- 所以卡包名字不必含 Buffoon，也不会走进原版那条按名字分派的建卡分支。
SMODS.Atlas({
	key = "hist_boosters",
	path = "hist_boosters.png",
	px = 71,
	py = 95,
})

SMODS.Booster({
	key = "hist_pack",
	kind = "Hist",
	atlas = "hist_boosters",
	pos = { x = 0, y = 0 },
	cost = 5,
	-- weight=3 时每个商店位约 11%、每个商店（两格）约 21%，也就是平均 5 个商店见一次。
	-- 原版所有包加起来总权重约 23，单个普通包只有 1 份，太罕见了。
	weight = 3,
	config = { extra = 3, choose = 1 },
	loc_txt = {
		["default"] = {
			name = "History Pack",
			group_name = "History Pack",
			text = {
				"Choose {C:attention}#1#{} of {C:attention}#2#{}",
				"{C:attention}History{} Jokers",
			},
		},
		["zh_CN"] = {
			name = "历史包",
			group_name = "历史包",
			text = {
				"从 {C:attention}#2#{} 张{C:attention}历史{}小丑中",
				"选择 {C:attention}#1#{} 张",
			},
		},
	},
	-- 只从本 mod 的小丑池里抽；同一包里不重复（挑过的 key 记在卡包卡上）
	create_card = function(self, card, i)
		local picked = card and card.ability and card.ability.hist_picks
		if type(picked) ~= "table" then
			picked = {}
			if card and card.ability then
				card.ability.hist_picks = picked
			end
		end
		local pool = {}
		for _, v in ipairs(G.P_CENTER_POOLS.Joker) do
			-- 神话小丑只由荷马发出：卡包直接遍历卡池，绕过了 in_pool，这里必须显式剔掉
			if type(v.key) == "string" and v.key:sub(1, 7) == "j_hist_"
				and not (HIST.is_myth_key and HIST.is_myth_key(v.key)) then
				local dup = false
				for _, k in ipairs(picked) do
					if k == v.key then
						dup = true
						break
					end
				end
				if not dup then
					pool[#pool + 1] = v.key
				end
			end
		end
		-- 种子要能区分「同一个 ante 里开的不同包」，否则两包内容会一模一样。
		-- 包卡自带唯一 sort_id，优先用它；拿不到再退回 ante + 序号。
		local seed = "hist_pack_" .. tostring(card and card.sort_id or 0)
			.. "_" .. tostring(i or 1)
			.. "_" .. tostring(G.GAME and G.GAME.round_resets and G.GAME.round_resets.ante or 0)
		local key = pseudorandom_element(pool, pseudoseed(seed))
		if key then
			picked[#picked + 1] = key
		end
		return {
			set = "Joker",
			area = G.pack_cards,
			skip_materialize = true,
			soulable = false,
			key = key,
			key_append = "hist",
		}
	end,
})
