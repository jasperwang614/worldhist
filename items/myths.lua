-- items/myths.lua — 荷马与神话小丑（第一批 6 张）
-- 神话小丑不进池，只能由荷马在回合结束时发出；每一张带 hist_myth 标记。

HIST = HIST or SMODS.current_mod

-- 荷马的发牌池（按图集格位顺序）
HIST.myth_keys = {
	"j_hist_zeus",
	"j_hist_athena",
	"j_hist_heracles",
	"j_hist_poseidon",
	"j_hist_odysseus",
	"j_hist_pandora",
	"j_hist_odin",
}

-- 神话小丑的唯一合法来源是荷马。任何「按 key 建卡」「按池抽样」的途径
-- 都要先用它剔除；荷马自己不在名单里，仍然解锁后正常进池。
HIST.myth_key_set = HIST.myth_key_set or {}
for _, k in ipairs(HIST.myth_keys) do
	HIST.myth_key_set[k] = true
end

function HIST.is_myth_key(key)
	return type(key) == "string" and HIST.myth_key_set[key] == true
end

-- 解锁状态存在 mod config（config/worldhist.jkr），跨局有效
function HIST.homer_unlocked()
	return HIST.config and HIST.config.homer_unlocked == true
end

function HIST.unlock_homer()
	if HIST.homer_unlocked() then
		return false
	end
	HIST.config = HIST.config or {}
	HIST.config.homer_unlocked = true
	if SMODS.save_mod_config then
		SMODS.save_mod_config(HIST)
	end
	return true
end

-- 发出 1 张随机神话小丑；场地满时不发
function HIST.myth_deal()
	if not (G.jokers and G.GAME) then
		return nil
	end
	local limit = G.jokers.config.card_limit or 5
	if #G.jokers.cards >= limit then
		return nil
	end
	local pool = HIST.myth_keys or {}
	if #pool == 0 then
		return nil
	end
	local key = pseudorandom_element(pool, pseudoseed("hist_homer_deal"))
	local c = SMODS.add_card({ key = key, area = G.jokers, silent = true })
	if c then
		c.ability.hist_myth = true
		c:juice_up(0.5, 0.6)
		if HIST.myth_verify_first_time then
			HIST.myth_verify_first_time()
		end
	end
	return c
end

return {
	items = {
		-- 荷马：每回合结束随机发 1 张神话小丑
		SMODS.Joker({
			key = "homer",
			config = { extra = {} },
			rarity = 4,
			cost = 10,
			atlas = "hist_jokers",
			pos = { x = 5, y = 5 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 43,
			in_pool = function(self, args)
				return HIST.homer_unlocked()
			end,
			calculate = function(self, card, context)
				if context.end_of_round and not context.blueprint and not context.retrigger_joker then
					local limit = (G.jokers and G.jokers.config.card_limit) or 5
					if #G.jokers.cards >= limit then
						return { message = localize("hist_homer_full"), colour = G.C.RED }
					end
					G.E_MANAGER:add_event(Event({
						trigger = "after",
						delay = 0.35,
						func = function()
							HIST.myth_deal()
							return true
						end,
					}))
					return { message = localize("hist_homer_deal"), colour = G.C.GOLD }
				end
			end,
		}),

		-- 宙斯：每手第一张计分的牌 X3
		SMODS.Joker({
			key = "zeus",
			config = { extra = { xmult = 3 } },
			rarity = 4,
			cost = 10,
			atlas = "hist_jokers",
			pos = { x = 6, y = 5 },
			blueprint_compat = true,
			eternal_compat = true,
			perishable_compat = true,
			order = 44,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				return { vars = { center.ability.extra.xmult } }
			end,
			calculate = function(self, card, context)
				if context.individual and context.scoring_hand then
					local first = context.scoring_hand[1]
					if first and context.other_card == first then
						return { xmult = card.ability.extra.xmult, card = card }
					end
				end
			end,
		}),

		-- 雅典娜：手牌上限 +1
		SMODS.Joker({
			key = "athena",
			config = { extra = { h_size = 1 } },
			rarity = 3,
			cost = 8,
			atlas = "hist_jokers",
			pos = { x = 7, y = 5 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 45,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				return { vars = { center.ability.extra.h_size } }
			end,
			add_to_deck = function(self, card)
				local n = card.ability.extra.h_size
				G.hand:change_size(n)
				card.ability.hist_h_size_applied = n
			end,
			remove_from_deck = function(self, card)
				local n = card.ability.hist_h_size_applied or card.ability.extra.h_size
				G.hand:change_size(-n)
				card.ability.hist_h_size_applied = nil
			end,
		}),

		-- 赫拉克勒斯：每回合结束永久 +4 筹码
		SMODS.Joker({
			key = "heracles",
			config = { extra = { gain = 4, chips = 0 } },
			rarity = 3,
			cost = 8,
			atlas = "hist_jokers",
			pos = { x = 8, y = 5 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 46,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				return { vars = { center.ability.extra.gain, center.ability.extra.chips } }
			end,
			calculate = function(self, card, context)
				if context.end_of_round and not context.blueprint and not context.retrigger_joker then
					card.ability.extra.chips = (card.ability.extra.chips or 0) + card.ability.extra.gain
					return { message = localize("hist_heracles_labour"), colour = G.C.CHIPS }
				end
				if context.joker_main and (card.ability.extra.chips or 0) > 0 then
					return { chips = card.ability.extra.chips, card = card }
				end
			end,
		}),

		-- 波塞冬：打出同花时本手 X2
		SMODS.Joker({
			key = "poseidon",
			config = { extra = { xmult = 2 } },
			rarity = 3,
			cost = 8,
			atlas = "hist_jokers",
			pos = { x = 9, y = 5 },
			blueprint_compat = true,
			eternal_compat = true,
			perishable_compat = true,
			order = 47,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				return { vars = { center.ability.extra.xmult } }
			end,
			calculate = function(self, card, context)
				if context.joker_main and not context.blueprint
					and context.scoring_name and context.scoring_name:find("Flush")
				then
					return { xmult = card.ability.extra.xmult, card = card }
				end
			end,
		}),

		-- 奥德修斯：每回合 +1 次弃牌
		SMODS.Joker({
			key = "odysseus",
			config = { extra = { discards = 1 } },
			rarity = 2,
			cost = 5,
			atlas = "hist_jokers",
			pos = { x = 5, y = 6 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 48,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				return { vars = { center.ability.extra.discards } }
			end,
			calculate = function(self, card, context)
				if context.setting_blind and not context.blueprint then
					local cr = G.GAME and G.GAME.current_round
					if cr then
						cr.discards_left = (cr.discards_left or 0) + card.ability.extra.discards
					end
					return { message = localize("hist_odysseus_turn"), colour = G.C.RED }
				end
			end,
		}),

		-- 潘多拉：每回合结束随机获得 1 张塔罗
		SMODS.Joker({
			key = "pandora",
			config = { extra = {} },
			rarity = 3,
			cost = 8,
			atlas = "hist_jokers",
			pos = { x = 6, y = 6 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 49,
			in_pool = function(self, args)
				return false
			end,
			calculate = function(self, card, context)
				if context.end_of_round and not context.blueprint and not context.retrigger_joker then
					G.E_MANAGER:add_event(Event({
						trigger = "after",
						delay = 0.3,
						func = function()
							local c = SMODS.create_card({ set = "Tarot", area = G.consumeables })
							if c then
								c:add_to_deck()
								G.consumeables:emplace(c)
								c:juice_up(0.3, 0.5)
							end
							return true
						end,
					}))
					return { message = localize("hist_pandora_open"), colour = G.C.PURPLE }
				end
			end,
		}),

		-- 奥丁：每打出 9 张牌获得 1 张倒吊人；每摧毁 1 张牌永久 +1 倍率（初始 +9）
		SMODS.Joker({
			key = "odin",
			config = { extra = { mult = 9, gain = 1, need = 9, cards = 0 } },
			rarity = 4,
			cost = 10,
			atlas = "hist_jokers",
			pos = { x = 7, y = 6 },
			blueprint_compat = false,
			eternal_compat = true,
			perishable_compat = true,
			order = 50,
			in_pool = function(self, args)
				return false
			end,
			loc_vars = function(self, info_queue, center)
				local e = center.ability.extra
				return { vars = { e.mult, e.gain, e.need, e.cards or 0 } }
			end,
			calculate = function(self, card, context)
				-- 用 after + full_hand 按「本手打出的牌数」累加：
				-- individual 会被红蜡封之类的重触发重复计数，after 每手只来一次。
				if context.after and not context.blueprint and context.full_hand then
					local e = card.ability.extra
					e.cards = (e.cards or 0) + #context.full_hand
					local gave = 0
					while e.cards >= e.need do
						e.cards = e.cards - e.need
						gave = gave + 1
					end
					if gave > 0 then
						G.E_MANAGER:add_event(Event({
							trigger = "after",
							delay = 0.35,
							func = function()
								for _ = 1, gave do
									if #G.consumeables.cards < G.consumeables.config.card_limit then
										local c = SMODS.add_card({ key = "c_hanged_man", area = G.consumeables, silent = true })
										if c then
											c:juice_up(0.4, 0.5)
										end
									else
										card_eval_status_text(card, "extra", nil, nil, nil, {
											message = localize("hist_odin_full"),
											colour = G.C.RED,
										})
									end
								end
								return true
							end,
						}))
						return { message = localize("hist_odin_hang"), colour = G.C.PURPLE }
					end
				end
				if context.joker_main then
					return { mult = card.ability.extra.mult, card = card }
				end
			end,
		}),
	},
}
