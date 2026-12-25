-- items/verify.lua — 验证弹窗
-- 掷点：每手一次，按场上带 hist_myth 标记的小丑数量累加概率。
-- 弹窗在 SELECTING_HAND 的空闲帧打开，开着时拦住出牌/弃牌/点牌。

HIST = HIST or SMODS.current_mod

HIST.verify_chance_per_myth = (HIST.config and HIST.config.verify_chance_per_myth) or 0.01
HIST.verify_popup = nil
HIST.verify_state = nil
HIST.verify_pending = false
HIST.verify_sel = {}
HIST.verify_grid = nil
HIST.verify_first_done = false
HIST.verify_spin_ang = 0
HIST.verify_rebuild = false

-- ============ 配色 ============
local COL_INK = HEX("3c4043")
local COL_SUB = HEX("5f6368")
local COL_LINE = HEX("dadce0")
local COL_TILE = HEX("f1f3f4")
local COL_TILE_ON = HEX("d2e3fc")
local COL_BLUE = HEX("1a73e8")
local COL_PAPER = HEX("ffffff")
local COL_FAINT = HEX("f8f9fa")

local CARD_W = 7.8
local PAD = 0.18
local INNER = 7.3

-- 九宫格尺寸（可微调：屏幕可用高度 11.5，整卡高度不要超过 ~11.0）
HIST.verify_tw = 2.00      -- 格子宽
HIST.verify_th = 2.15      -- 格子高
HIST.verify_art_w = 1.28   -- 卡面宽（原版图比例 0.747，高 = 宽 / 0.747）
HIST.verify_art_h = 1.72   -- 卡面高

-- ============ 小工具 ============

local function hist_font(bold)
	return SMODS.Fonts and SMODS.Fonts[bold and "hist_roboto_bold" or "hist_roboto"]
end

local function txt(s, scale, colour, font)
	return {
		n = G.UIT.T,
		config = { text = s, scale = scale or 0.32, colour = colour or COL_INK, font = font },
	}
end

local function img(atlas, pos, w, h)
	local at = G.ASSET_ATLAS and G.ASSET_ATLAS[atlas]
	if not at then
		return { n = G.UIT.B, config = { w = w, h = h, colour = G.C.CLEAR } }
	end
	local s = Sprite(0, 0, w, h, at, pos or { x = 0, y = 0 })
	return { n = G.UIT.O, config = { object = s, w = w, h = h, can_collide = false } }
end

local function img_btn(atlas, pos, w, h, button)
	local at = G.ASSET_ATLAS and G.ASSET_ATLAS[atlas]
	local node = img(atlas, pos, w, h)
	return {
		n = G.UIT.C,
		config = {
			align = "cm", padding = 0.02,
			minw = w + 0.08, minh = h + 0.08, w = w + 0.08, h = h + 0.08,
			no_overflow = "hv", colour = G.C.CLEAR, r = 0.06, button = button,
			focus_args = { snap_to = true },
		},
		nodes = { node },
	}
end

local function spacer(w, h)
	return { n = G.UIT.B, config = { w = w, h = h or 0.1, colour = G.C.CLEAR } }
end

-- ============ 格位 ============

local function hist_myth_set()
	local set = {}
	for _, k in ipairs(HIST.myth_keys or {}) do
		set[k] = true
	end
	return set
end

local function hist_cells_from_centers(skip)
	local list = {}
	for _, v in pairs(G.P_CENTERS or {}) do
		if v.set == "Joker" and v.atlas == "hist_jokers" and v.pos then
			if not (skip and skip[v.key]) then
				list[#list + 1] = { key = v.key, pos = { x = v.pos.x, y = v.pos.y } }
			end
		end
	end
	table.sort(list, function(a, b)
		if a.pos.y ~= b.pos.y then
			return a.pos.y < b.pos.y
		end
		return a.pos.x < b.pos.x
	end)
	return list
end

local function hist_pick(t, seed)
	if #t == 0 then
		return nil
	end
	local i = pseudorandom(seed, 1, #t)
	return table.remove(t, i)
end

local function hist_build_grid()
	local skip = hist_myth_set()
	local gods = hist_cells_from_centers(nil)
	local only_gods = {}
	for _, v in ipairs(gods) do
		if skip[v.key] then
			only_gods[#only_gods + 1] = v
		end
	end
	local fillers = hist_cells_from_centers(skip)

	local n_god = math.min(#only_gods, pseudorandom("hist_vg_ngod", 2, 3))
	local cells = {}
	for i = 1, n_god do
		local v = hist_pick(only_gods, "hist_vg_g" .. i)
		if v then
			cells[#cells + 1] = { pos = v.pos, key = v.key, god = true }
		end
	end
	local guard = 0
	while #cells < 9 and guard < 40 do
		guard = guard + 1
		local v = hist_pick(fillers, "hist_vg_f" .. #cells .. "_" .. guard)
		if v then
			cells[#cells + 1] = { pos = v.pos, key = v.key, god = false }
		end
	end
	-- 洗牌
	for i = #cells, 2, -1 do
		local j = pseudorandom("hist_vg_sh" .. i, 1, i)
		cells[i], cells[j] = cells[j], cells[i]
	end
	return { cells = cells, n_god = n_god }
end

HIST.verify_build_grid = hist_build_grid

-- ============ UI 组装 ============

local function hist_header()
	return {
		n = G.UIT.R,
		config = { align = "cl", padding = 0.04, minw = INNER },
		nodes = {
			img("hist_v_logo", { x = 0, y = 0 }, 0.60, 0.60),
			{
				n = G.UIT.C,
				config = { align = "cl", padding = 0.02, minw = 3.2 },
				nodes = {
					txt("reCAPTCHA", 0.48, COL_SUB, hist_font(false)),
					txt(localize("hist_verify_privacy"), 0.26, COL_SUB),
				},
			},
		},
	}
end

local function hist_divider()
	return {
		n = G.UIT.R,
		config = { align = "cm", padding = 0.02, minw = INNER },
		nodes = { { n = G.UIT.B, config = { w = INNER - 0.12, h = 0.016, colour = COL_LINE, r = 0.01 } } },
	}
end

local function hist_spinner_node()
	local at = G.ASSET_ATLAS and G.ASSET_ATLAS["hist_v_spinner"]
	if not at then
		return img("hist_v_unchecked", { x = 0, y = 0 }, 0.64, 0.64)
	end
	local s = Sprite(0, 0, 0.64, 0.64, at, { x = 0, y = 0 })
	s.draw = function(self, ...)
		self.VT.r = HIST.verify_spin_ang or 0
		return Sprite.draw(self, ...)
	end
	return { n = G.UIT.O, config = { object = s, w = 0.64, h = 0.64, can_collide = false } }
end

local function hist_box()
	return {
		n = G.UIT.C,
		config = {
			align = "cm", padding = 0.02,
			minw = 0.86, minh = 0.86, w = 0.86, h = 0.86, no_overflow = "hv",
			colour = COL_FAINT, outline_colour = COL_LINE, r = 0.06,
		},
		nodes = { img("hist_v_god", { x = 0, y = 0 }, 0.6, 0.6) },
	}
end

local function hist_tile(idx, cell)
	local on = HIST.verify_sel[idx] and true or false
	-- 勾选图标常驻，选中与否只切 visible，避免每次点击重建整个弹窗
	local top = img("hist_v_check", { x = 0, y = 0 }, 0.32, 0.32)
	top.config.hist_check = true
	top.config.hist_check_on = on
	local cfg = {
		align = "cm", padding = 0.04,
		minw = HIST.verify_tw, minh = HIST.verify_th,
		w = HIST.verify_tw, h = HIST.verify_th, no_overflow = "hv",
		colour = on and COL_TILE_ON or COL_TILE,
		outline_colour = on and COL_BLUE or COL_TILE,
		r = 0.08,
		button = "hist_verify_tile",
		ref_table = { idx = idx },
		focus_args = { snap_to = true },
	}
	-- 悬停出名字：九宫格图太小认不出，读名字最直接
	local nm = cell.key and localize({ type = "name_text", set = "Joker", key = cell.key })
	if nm and nm ~= "ERROR" then
		cfg.hist_name = nm
		-- 第一行往下弹，其余往上弹，保证不盖住被悬停的那张图
		cfg.hist_tip_dy = (idx <= 3) and 2.18 or -0.82
	end
	return {
		n = G.UIT.C,
		config = cfg,
		nodes = {
			{ n = G.UIT.R, config = { align = "cr", padding = 0.01, minh = 0.2 }, nodes = { top } },
			{ n = G.UIT.R, config = { align = "cm", padding = 0.01 }, nodes = {
				img("hist_jokers", cell.pos, HIST.verify_art_w, HIST.verify_art_h),
			} },
		},
	}
end

local function hist_grid_rows()
	local rows = {}
	local cells = (HIST.verify_grid and HIST.verify_grid.cells) or {}
	for r = 0, 2 do
		local nodes = {}
		for c = 1, 3 do
			local idx = r * 3 + c
			if cells[idx] then
				nodes[#nodes + 1] = hist_tile(idx, cells[idx])
			end
		end
		rows[#rows + 1] = {
			n = G.UIT.R,
			config = { align = "cm", padding = 0.03, minw = INNER },
			nodes = nodes,
		}
	end
	return rows
end

local function hist_footer()
	return {
		n = G.UIT.R,
		config = { align = "cm", padding = 0.05, minw = INNER },
		nodes = {
			img_btn("hist_v_refresh", { x = 0, y = 0 }, 0.50, 0.50, "hist_verify_refresh"),
			img_btn("hist_v_audio", { x = 0, y = 0 }, 0.50, 0.50, "hist_verify_audio"),
			spacer(4.2, 0.1),
			{
				n = G.UIT.C,
				config = {
					align = "cm", padding = 0.02,
					minw = 1.75, minh = 0.70, w = 1.75, h = 0.70, no_overflow = "hv",
					colour = COL_BLUE, r = 0.07,
					button = "hist_verify_check",
					focus_args = { snap_to = true },
				},
				nodes = { txt(localize("hist_verify_verify"), 0.36, G.C.WHITE) },
			},
		},
	}
end

local function hist_small_card(rows)
	return {
		n = G.UIT.ROOT,
		config = {
			align = "cm", padding = PAD, minw = CARD_W, w = CARD_W, no_overflow = "h",
			colour = COL_PAPER, outline_colour = COL_LINE, r = 0.12, shadow = true,
		},
		nodes = rows,
	}
end

local function hist_definition()
	if HIST.verify_state == "success" then
		return hist_small_card({
			hist_header(),
			hist_divider(),
			{
				n = G.UIT.R,
				config = { align = "cl", padding = 0.14, minw = INNER },
				nodes = {
					img("hist_v_checked", { x = 0, y = 0 }, 0.82, 0.82),
					{ n = G.UIT.C, config = { align = "cl", padding = 0.1, minw = 4.4 }, nodes = {
						txt(localize("hist_verify_passed"), 0.44, COL_INK),
					} },
				},
			},
			spacer(0.3, 0.24),
		})
	end

	if HIST.verify_state == "grid" then
		local rows = { hist_header(), hist_divider() }
		-- 提示图标和说明并排，省下一整行高度给九宫格
		rows[#rows + 1] = {
			n = G.UIT.R,
			config = { align = "cl", padding = 0.05, minw = INNER },
			nodes = {
				hist_box(),
				{ n = G.UIT.C, config = { align = "cl", padding = 0.1, minw = INNER - 1.4 }, nodes = {
					txt(localize("hist_verify_pick_god"), 0.44, COL_INK),
				} },
			},
		}
		for _, r in ipairs(hist_grid_rows()) do
			rows[#rows + 1] = r
		end
		rows[#rows + 1] = hist_footer()
		return hist_small_card(rows)
	end

	local tick_box = HIST.verify_state == "spinner"
		and hist_spinner_node()
		or img_btn("hist_v_unchecked", { x = 0, y = 0 }, 0.64, 0.64, "hist_verify_start")
	return hist_small_card({
		hist_header(),
		hist_divider(),
		{
			n = G.UIT.R,
			config = { align = "cl", padding = 0.16, minw = INNER },
			nodes = {
				tick_box,
				{ n = G.UIT.C, config = { align = "cl", padding = 0.12, minw = INNER - 1.0 }, nodes = {
					txt(localize("hist_verify_not_robot"), 0.44, COL_INK),
				} },
			},
		},
		spacer(0.3, 0.18),
	})
end

-- ============ 开关与重建 ============

-- overlay_menu 建出来的是 UIBOX 层，绘制在手牌下面；
-- 挪进 POPUP 层才能压住卡牌（G.I.POPUP 在 Game:draw 里最后画）
local function hist_raise_to_popup(box)
	if not box then
		return
	end
	for k, v in pairs(G.I.UIBOX) do
		if v == box then
			table.remove(G.I.UIBOX, k)
			break
		end
	end
	box.config.instance_type = "POPUP"
	table.insert(G.I.POPUP, box)
end

-- 名字框自己接管，按格子所在行决定往上还是往下弹
local function hist_tip_hover(self)
	if (self.children and self.children.h_popup) or not (self.config and self.config.hist_name) then
		return
	end
	self.config.h_popup = create_popup_UIBox_tooltip({ text = { self.config.hist_name } })
	self.config.h_popup_config = {
		align = "tm",
		offset = { x = 0, y = self.config.hist_tip_dy or -0.82 },
		parent = self,
	}
	Node.hover(self)
end

local function hist_wire_tips(node, depth)
	depth = depth or 0
	if type(node) ~= "table" or depth > 7 then
		return
	end
	if node.config and node.config.hist_name then
		node.hover = hist_tip_hover
	end
	if node.config and node.config.hist_check then
		node.states.visible = node.config.hist_check_on and true or false
	end
	for _, v in pairs(node.children or {}) do
		hist_wire_tips(v, depth + 1)
	end
end

local function hist_rebuild_now()
	if not HIST.verify_popup then
		return
	end
	-- overlay_menu 内部会先移除旧的覆盖层，直接重建即可
	HIST.verify_opening = true
	G.FUNCS.overlay_menu({ definition = hist_definition(), config = { no_esc = true } })
	HIST.verify_opening = nil
	HIST.verify_popup = G.OVERLAY_MENU
	hist_raise_to_popup(HIST.verify_popup)
	hist_wire_tips(HIST.verify_popup.UIRoot)
end

function HIST.verify_ui_refresh()
	HIST.verify_rebuild = true
end

function HIST.verify_show()
	if HIST.verify_popup then
		return
	end
	if not HIST.verify_state then
		HIST.verify_state = "checkbox"
		HIST.verify_sel = {}
	end
	-- 用 overlay 菜单层：绘制在世界之上，且 ESC 关不掉
	HIST.verify_opening = true
	G.FUNCS.overlay_menu({
		definition = hist_definition(),
		config = { no_esc = true },
	})
	HIST.verify_opening = nil
	HIST.verify_popup = G.OVERLAY_MENU
	hist_raise_to_popup(HIST.verify_popup)
	hist_wire_tips(HIST.verify_popup.UIRoot)
end

function HIST.verify_close()
	if HIST.verify_popup then
		-- exit_overlay_menu 会一并清掉 G.OVERLAY_MENU 并解除暂停
		G.FUNCS.exit_overlay_menu()
		HIST.verify_popup = nil
	end
	HIST.verify_state = nil
	HIST.verify_sel = {}
	HIST.verify_grid = nil
	HIST.verify_rebuild = false
end

function HIST.verify_request()
	if HIST.verify_popup then
		return
	end
	HIST.verify_pending = true
end

function HIST.myth_verify_first_time()
	if HIST.verify_first_done or HIST.verify_popup then
		return
	end
	HIST.verify_first_done = true
	HIST.verify_request()
end

-- ============ 掷点 ============

local function hist_count_myth()
	local n = 0
	for _, c in ipairs((G.jokers and G.jokers.cards) or {}) do
		if c.ability and c.ability.hist_myth then
			n = n + 1
		end
	end
	return n
end

function HIST.myth_verify_roll(context)
	if HIST.verify_popup or HIST.verify_pending then
		return
	end
	if not (context and context.scoring_hand) then
		return
	end
	if context.other_joker or context.retrigger_joker_check or context.edition or context.repetition then
		return
	end
	local hid = (G.GAME and G.GAME.hands_played) or 0
	if rawequal(context.scoring_hand, HIST.verify_hand_tbl) and hid == HIST.verify_hand_id then
		return
	end
	HIST.verify_hand_tbl = context.scoring_hand
	HIST.verify_hand_id = hid

	local n = hist_count_myth()
	if n <= 0 then
		return
	end
	if pseudorandom("hist_myth_verify") < HIST.verify_chance_per_myth * n then
		HIST.verify_request()
	end
end

-- ============ 回调 ============

G.FUNCS.hist_verify_start = function(e)
	if HIST.verify_state ~= "checkbox" then
		return
	end
	play_sound("button", 1, 0.5)
	HIST.verify_state = "spinner"
	HIST.verify_spin_ang = 0
	HIST.verify_spin_t = 0
	HIST.verify_ui_refresh()
	-- 暂停时 G.E_MANAGER 不推进，转圈和切换都在 tick 里按真实时间走
end

G.FUNCS.hist_verify_tile = function(e)
	local idx = e and e.config and e.config.ref_table and e.config.ref_table.idx
	if not idx then
		return
	end
	local on
	if HIST.verify_sel[idx] then
		HIST.verify_sel[idx] = nil
		on = false
	else
		HIST.verify_sel[idx] = true
		on = true
	end
	play_sound("cardSlide1", 0.7, 0.4)
	-- 原地改样式和勾选，不重建（重建会让整个框重播入场动画）
	e.config.colour = on and COL_TILE_ON or COL_TILE
	e.config.outline_colour = on and COL_BLUE or COL_TILE
	local row = e.children and e.children[1]
	local chk = row and row.children and row.children[1]
	if chk and chk.states then
		chk.states.visible = on
	end
end

G.FUNCS.hist_verify_refresh = function(e)
	if HIST.verify_state ~= "grid" then
		return
	end
	play_sound("cardSlide2", 0.8, 0.4)
	HIST.verify_sel = {}
	HIST.verify_grid = hist_build_grid()
	HIST.verify_ui_refresh()
end

G.FUNCS.hist_verify_audio = function(e)
	play_sound("voice", 0.8, 0.4)
	attention_text({
		text = localize("hist_verify_audio"),
		scale = 0.7,
		hold = 1.4,
		major = G.ROOM,
		align = "cm",
	})
end

G.FUNCS.hist_verify_check = function(e)
	if HIST.verify_state ~= "grid" or not HIST.verify_grid then
		return
	end
	local picked, good = 0, true
	for i = 1, 9 do
		if HIST.verify_sel[i] then
			picked = picked + 1
			local cell = HIST.verify_grid.cells[i]
			if not (cell and cell.god) then
				good = false
			end
		end
	end
	if good and picked == HIST.verify_grid.n_god then
		HIST.verify_state = "success"
		HIST.verify_sel = {}
		HIST.verify_ok_t = 0
		HIST.verify_ui_refresh()
		play_sound("timpani", 0.9, 0.6)
	else
		play_sound("cancel", 0.9, 0.5)
		if HIST.verify_popup then
			HIST.verify_popup:juice_up(0.5, 0.4)
		end
		HIST.verify_sel = {}
		HIST.verify_grid = hist_build_grid()
		HIST.verify_ui_refresh()
	end
end

-- ============ 待机 / 解锁 / 帧循环 ============

local function hist_check_unlock()
	if not (G.GAME and G.jokers and G.STATE == G.STATES.SELECTING_HAND) then
		return
	end
	local rid = tostring(G.GAME.round or 0) .. "|" .. tostring((G.GAME.round_resets or {}).ante or 0)
	if HIST.unlock_round_id == rid then
		return
	end
	HIST.unlock_round_id = rid
	if HIST.homer_unlocked() then
		return
	end
	local n = 0
	for _, c in ipairs(G.jokers.cards) do
		local k = c.config and c.config.center and c.config.center.key
		if k and k:sub(1, 7) == "j_hist_" then
			n = n + 1
		end
	end
	if n >= 5 and HIST.unlock_homer() then
		HIST.homer_unlock_toast = true
	end
end

function HIST.myth_verify_tick(dt)
	if not G.GAME then
		return
	end
	if G.STAGE == G.STAGES.RUN then
		hist_check_unlock()
	end
	if HIST.homer_unlock_toast then
		HIST.homer_unlock_toast = nil
		play_sound("gong", 0.8, 0.5)
		attention_text({
			text = localize("hist_homer_unlock"),
			scale = 0.9,
			hold = 2.6,
			major = G.play or G.ROOM,
			align = "cm",
		})
	end
	if HIST.verify_pending and not HIST.verify_popup
		and G.STAGE == G.STAGES.RUN
		and G.STATE == G.STATES.SELECTING_HAND
		and not G.SETTINGS.paused
		and not G.OVERLAY_MENU
	then
		HIST.verify_pending = false
		HIST.verify_show()
	end
	if HIST.verify_popup and HIST.verify_rebuild then
		HIST.verify_rebuild = false
		hist_rebuild_now()
	end

	-- 弹窗打开时游戏是暂停的，事件队列不走，转圈和收尾都按真实帧时间推进
	if HIST.verify_popup then
		local d = (dt and dt > 0) and dt or love.timer.getDelta()
		if HIST.verify_state == "spinner" then
			HIST.verify_spin_ang = (HIST.verify_spin_ang + d * 6.5) % (math.pi * 2)
			HIST.verify_spin_t = (HIST.verify_spin_t or 0) + d
			if HIST.verify_spin_t > 1.2 then
				HIST.verify_state = "grid"
				HIST.verify_sel = {}
				HIST.verify_grid = hist_build_grid()
				HIST.verify_ui_refresh()
			end
		elseif HIST.verify_state == "success" then
			HIST.verify_ok_t = (HIST.verify_ok_t or 0) + d
			if HIST.verify_ok_t > 1.6 then
				HIST.verify_close()
			end
		end
	end
end

-- 帧循环：只做状态推进，出错不打断游戏
local game_update_ref = Game.update
function Game:update(dt)
	game_update_ref(self, dt)
	local ok, err = pcall(HIST.myth_verify_tick, dt)
	if not ok and not HIST.verify_err_logged then
		HIST.verify_err_logged = true
		print("[worldhist] verify tick error: " .. tostring(err))
	end
end

-- 弹窗开着时拦住出牌 / 弃牌 / 点牌
local play_ref = G.FUNCS.play_cards_from_highlighted
G.FUNCS.play_cards_from_highlighted = function(e, ...)
	if HIST.verify_popup then
		return
	end
	return play_ref(e, ...)
end

local discard_ref = G.FUNCS.discard_cards_from_highlighted
G.FUNCS.discard_cards_from_highlighted = function(e, ...)
	if HIST.verify_popup then
		return
	end
	return discard_ref(e, ...)
end

local card_click_ref = Card.click
function Card:click(...)
	if HIST.verify_popup then
		return
	end
	return card_click_ref(self, ...)
end

-- 弹窗开着时锁掉顶栏信息按钮，避免叠出第二层界面
local run_info_ref = G.FUNCS.run_info
G.FUNCS.run_info = function(e)
	if HIST.verify_popup then
		return
	end
	return run_info_ref(e)
end

local deck_info_ref = G.FUNCS.deck_info
G.FUNCS.deck_info = function(e)
	if HIST.verify_popup then
		return
	end
	return deck_info_ref(e)
end

-- 验证期间不允许再叠任何覆盖层（解锁弹窗、牌堆查看、菜单一律挡下）
local overlay_ref = G.FUNCS.overlay_menu
G.FUNCS.overlay_menu = function(args)
	if HIST.verify_popup and not HIST.verify_opening then
		return
	end
	return overlay_ref(args)
end
