return {
	descriptions = {
		Joker = {
			j_hist_homer = {
				name = "荷马",
				text = {
					"每回合结束时，随机获得 {C:attention}1{} 张神话小丑",
					"神话小丑不进入商店和小丑包，只能通过荷马获得",
					"{C:inactive}他讲了两个故事，讲了三千年。{}",
				},
			},
			j_hist_zeus = {
				name = "宙斯",
				text = {
					"每手第一张计分的牌 {X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}闪电劈向最先开口的那张。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_athena = {
				name = "雅典娜",
				text = {
					"手牌上限 {C:attention}+#1#{}",
					"{C:inactive}智慧不是多一张牌，是多一个选择。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_heracles = {
				name = "赫拉克勒斯",
				text = {
					"每回合结束时，永久 {C:chips}+#1#{} 筹码",
					"当前 {C:chips}+#2#{} 筹码",
					"{C:inactive}十二项任务，一项一项做完。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_poseidon = {
				name = "波塞冬",
				text = {
					"打出的牌型包含{C:attention}同花{}时",
					"本手 {X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}大海只认一种颜色。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_odysseus = {
				name = "奥德修斯",
				text = {
					"每回合 {C:attention}+#1#{} 次弃牌",
					"{C:inactive}归乡路上，多一次改主意的机会。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_pandora = {
				name = "潘多拉",
				text = {
					"每回合结束时，随机获得 {C:attention}1{} 张塔罗牌",
					"{C:inactive}最后留在盒底的，是希望。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_odin = {
				name = "奥丁",
				text = {
					"{C:mult}+#1#{} 倍率",
					"每打出 {C:attention}#3#{} 张牌，获得一张{C:attention}倒吊人{}（#4#/#3#）",
					"每摧毁 {C:attention}1{} 张牌，永久 {C:mult}+#2#{} 倍率",
					"{C:inactive}他用一只眼睛，换了一口井的水。{}",
					"{C:inactive}每张神话小丑，都会让某件事发生的概率提升——你知道是什么事。{}",
				},
			},
			j_hist_yingzheng = {
				name = "嬴政",
				text = {
					"打出的计分牌包含{C:attention}全部四种花色{}时",
					"本手牌 {X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}登基之前，他还不是皇帝。{}",
				},
			},
			j_hist_qinshihuang = {
				name = "秦始皇",
				text = {
					"{C:attention}吞并{}：点击他，再点击目标小丑",
					"被吞小丑的效果由他{C:attention}统一结算{}，并不再占用小丑位",
					"每吞并 {C:attention}1{} 个小丑，{C:chips}+#1#{} 筹码（当前 #2#）",
					"{C:inactive}六王毕，四海一。{}",
				},
			},
			j_hist_louis_auguste = {
				name = "路易·奥古斯特",
				text = {
					"每回合首手牌包含 {C:attention}K{} 时",
					"{C:money}+#1#{} 元",
					"{C:inactive}这把锁，修不好王朝。{}",
				},
			},
			j_hist_louis16 = {
				name = "路易十六",
				text = {
					"回合结束 {C:money}+#1#{} 元",
					"{C:red}商店价格 +1{}（赤字通胀）",
					"{C:inactive}登基获得。他越富有，越值得上断头台。{}",
				},
			},
			j_hist_louis_head = {
				name = "路易十六的头",
				text = {
					"已不在王座，无言计分",
					"在{C:red}革命者{} Boss 战中出售它：直接终结该 Blind",
					"{C:inactive}政府的抚恤金只要一个头。{}",
				},
			},
			j_hist_chensheng = {
				name = "陈胜",
				text = {
					"打出的牌型为{C:attention}高牌{}时",
					"{X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}王侯将相宁有种乎。{}",
				},
			},
			j_hist_spartacus = {
				name = "斯巴达克斯",
				text = {
					"点数最小的{C:attention}计分牌{}",
					"{X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}最被看轻的，最先爆发。{}",
				},
			},
			j_hist_lisi = {
				name = "李斯",
				text = {
					"{C:chips}+50{} 筹码",
					"{C:inactive}场上有嬴政或秦始皇时：{C:chips}+80{} 筹码、{X:mult,C:white}X1.5{} 倍率{}",
					"{C:inactive}现在站队还来得及。{}",
				},
			},
			j_hist_lisi_up = {
				name = "李斯",
				text = {
					"{C:chips}+80{} 筹码，{X:mult,C:white}X1.5{} 倍率",
					"{C:inactive}看，我说什么来着。{}",
				},
			},
			j_hist_mengtian = {
				name = "蒙恬",
				text = {
					"{C:blue}手牌上限 +1{}",
					"{C:inactive}场上有皇帝 Joker 时改为 {C:blue}+2{}{}",
					"{C:inactive}长城，就是多一张牌的容错。{}",
				},
			},
			j_hist_taichang = {
				name = "太常",
				text = {
					"每第 {C:attention}3{} 回合结束，生成",
					"{C:attention}1{} 张随机登基器物",
					"{C:inactive}太常寺，管的就是加冕礼。{}",
				},
			},
			j_hist_hongli = {
				name = "弘历",
				text = {
					"{C:chips}+#1#{} 筹码",
					"{C:inactive}圣孙。别急，会轮到你的。{}",
				},
			},
			j_hist_qianlong = {
				name = "乾隆",
				text = {
					"每盲注首手抽齐时，随机 {C:attention}1{} 张手牌盖「御批」",
					"被御批的牌每计分一次 {C:chips}+#1#{} 筹码",
					"{C:inactive}50 × 当前底注 #2#，见啥盖啥。{}",
				},
			},
			j_hist_bonaparte = {
				name = "波拿巴",
				text = {
					"每回合第一次弃牌后，下一手牌 {C:chips}+#1#{} 筹码",
					"{C:inactive}炮兵出身，勤恳攒战功。{}",
				},
			},
			j_hist_napoleon = {
				name = "拿破仑一世",
				text = {
					"点击他即可{C:attention}自己加冕{}（无需登基器物）",
					"每击败一个 Boss 盲注，{C:mult}永久 +#1#{} 倍率（当前 #2#）",
					"{C:inactive}教皇来了，也得他自己拿冠冕。{}",
				},
			},
			j_hist_julius = {
				name = "尤利乌斯",
				text = {
					"{C:mult}+#1#{} 倍率",
					"{C:inactive}高卢的军功簿还热着。{}",
				},
			},
			j_hist_caesar = {
				name = "凯撒",
				text = {
					"每回合首手牌 {X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}Veni, Vidi, Vici。{}",
				},
			},
			j_hist_brutus = {
				name = "布鲁图",
				text = {
					"{C:chips}+#1#{} 筹码；本局第 #2# 张计分牌结算时：",
					"若凯撒在场，将其{C:red}销毁{}，自身永久升至 {X:mult,C:white}X#3#{} 倍率（已计 #4#）",
					"{C:inactive}Et tu, Brute？{}",
				},
			},
			j_hist_jingke = {
				name = "荆轲",
				text = {
					"每手牌最后一张计分牌 {X:mult,C:white}X#1#{} 倍率",
					"该牌为 {C:attention}A{} 时改为 {X:mult,C:white}X4{}",
					"{C:inactive}图穷，匕见。{}",
				},
			},
			j_hist_cromwell = {
				name = "克伦威尔",
				text = {
					"每有 {C:attention}1{} 张小丑被摧毁，永久 {X:mult,C:white}+X1{} 倍率（已毁 #1# 张）",
					"本手牌 {X:mult,C:white}X#2#{} 倍率",
					"{C:inactive}护国公的账簿上，只记人头。{}",
				},
			},
			j_hist_richelieu = {
				name = "黎塞留",
				text = {
					"场上每有 {C:attention}1{} 张稀有及以上小丑，{C:mult}+#1#{} 倍率",
					"{C:inactive}红衣主教替你操盘。{}",
				},
			},
			j_hist_xufu = {
				name = "徐福",
				text = {
					"每回合结束 {C:green}15%{} 概率生成",
					"{C:attention}1{} 张随机消耗牌",
					"{C:inactive}仙药没找着，船没空着回。{}",
				},
			},
			j_hist_wangmang = {
				name = "王莽",
				text = {
					"连续两手打出{C:attention}同种牌型{}时",
					"{X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}两千年前的牌，我又打了一遍。{}",
				},
			},
			j_hist_simaqian = {
				name = "司马迁",
				text = {
					"每有 {C:attention}1{} 张小丑被销毁，{C:mult}永久 +#1#{} 倍率（当前 #2#）",
					"{C:inactive}史书一行，命一条。{}",
				},
			},
			j_hist_baiqi = {
				name = "白起",
				text = {
					"每回合结束时，弃牌堆每满 {C:attention}10{} 张，{C:mult}永久 +#1#{} 倍率（当前 #2#）",
					"{C:inactive}坑都挖好了，别怪我。{}",
				},
			},
			j_hist_imhotep = {
				name = "伊姆霍特普",
				text = {
					"每使用 {C:attention}#1#{} 张消耗牌，{C:chips}永久 +#2#{} 筹码（当前 #3#）",
					"{C:inactive}石头不会说谎。{}",
				},
			},
			j_hist_musa = {
				name = "曼萨·穆萨",
				text = {
					"每回合结束结算：金钱 ≥{C:money}$#1#{} 时下一回合 {X:mult,C:white}X#2#{}，",
					"否则下一回合 {C:chips}+#3#{} 筹码",
					"{C:inactive}有钱，仗都可以不用打。{}",
				},
			},
			j_hist_hannibal = {
				name = "汉尼拔",
				text = {
					"打出的牌恰为 {C:attention}5{} 张且首尾同点时",
					"{X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}大象都翻过山了，你怕什么。{}",
				},
			},
			j_hist_zhangqian = {
				name = "张骞",
				text = {
					"打出的牌型为{C:attention}顺子{}时，{C:chips}+#1#{} 筹码",
					"{C:inactive}路是走出来的。{}",
				},
			},
			j_hist_marco = {
				name = "马可·波罗",
				text = {
					"每局第一次出牌后触发一次：",
					"随机 {C:attention}1{} 张手牌随机变成另一张",
					"{C:inactive}我没见过，但我可以写。{}",
				},
			},
			j_hist_tut = {
				name = "图坦卡蒙",
				text = {
					"每盲注首手抽齐时 {C:green}25%{} 概率：{C:red}销毁{} 1 张随机其他小丑，",
					"自身 {C:chips}永久 +#1#{} 筹码（当前 #2#）",
					"被销毁的卡会留下同{C:attention}稀有度{}的{C:dark_edition}负片{}小丑",
					"{C:inactive}进来的时候，可没人逼你。{}",
				},
			},
			j_hist_ashoka = {
				name = "阿育王",
				text = {
					"ante {C:attention}1~2{}：{C:chips}+#1#{} 筹码",
					"ante {C:attention}≥3{}：反转，出牌 {X:mult,C:white}X#2#{} 倍率",
					"{C:inactive}前半生的账，后半生还。{}",
				},
			},
			j_hist_sofia = {
				name = "索菲娅",
				text = {
					"回合结束 {C:money}+#1#{} 元",
					"{C:inactive}嫁妆还没花完。{}",
				},
			},
			j_hist_catherine = {
				name = "叶卡捷琳娜二世",
				text = {
					"每击败 {C:attention}1{} 个 {C:attention}Boss 盲注{}：",
					"永久 {C:attention}+1{} 小丑槽位，并获得 {C:money}#1#{} 元",
					"{C:inactive}瓜分之后，地图上就没有波兰了。{}",
				},
			},
			j_hist_ganjiang = {
				name = "干将莫邪",
				text = {
					"每盲注首手抽齐时，随机 {C:attention}1{} 张手牌",
					"永久获得随机{C:attention}增强{C:inactive}（金/钢/玻璃）",
					"{C:inactive}剑成的那天，炉子里少了两个人。{}",
				},
			},
			j_hist_xuanzang = {
				name = "玄奘",
				text = {
					"每 ante 开始，生成 {C:attention}1{} 张随机{C:attention}星球牌{}",
					"{C:inactive}真经是自己走回来的。{}",
				},
			},
			j_hist_jianzhen = {
				name = "鉴真",
				text = {
					"每局第 {C:attention}#1#{} 次使用消耗牌后，生成 1 张该牌的复制",
					"{C:inactive}眼睛瞎了，方向没瞎。{}",
				},
			},
			j_hist_nicholas = {
				name = "圣尼古拉",
				text = {
					"每回合结束时若金钱 <$#1#，{C:money}+$#2#{}",
					"{C:inactive}钱是我塞的，别谢。{}",
				},
			},
			j_hist_battuta = {
				name = "伊本·白图泰",
				text = {
					"本局首次打出的每种牌型，{C:chips}永久 +#1#{} 筹码（当前 #2#）",
					"{C:inactive}马可·波罗走了三分之一，我走了全程。{}",
				},
			},
			j_hist_saladin = {
				name = "萨拉丁",
				text = {
					"击败 Boss 盲注后，下个商店价格 {C:money}-1{}",
					"{C:inactive}城是我的，命都是你们的。{}",
				},
			},
			j_hist_diogenes = {
				name = "第欧根尼",
				text = {
					"每盲注首手抽齐时，随机{C:red}弃掉 1{} 张手牌，{C:money}+$#1#{}",
					"{C:inactive}让一让，你挡着我晒太阳了。{}",
				},
			},
			j_hist_epicurus = {
				name = "伊壁鸠鲁",
				text = {
					"回合结束时，每个{C:attention}空着的小丑槽位{}",
					"{C:money}+$#1#{}（当前空 #2# 个）",
					"{C:inactive}花园里最贵的东西，是什么都不种的地方。{}",
				},
			},
			j_hist_suqin = {
				name = "苏秦",
				text = {
					"与他{C:attention}左右相邻{}的每个小丑，",
					"各为他提供 {C:chips}+#1#{} 筹码（当前 {C:chips}+#2#{}，#3# 个邻居）",
					"{C:inactive}合纵：六国是一条绳上的。{}",
				},
			},
			j_hist_quyuan = {
				name = "屈原",
				text = {
					"每弃掉 {C:attention}1{} 张牌，本局{C:chips}永久 +#1#{} 筹码",
					"（当前 {C:chips}+#2#{}）",
					"{C:inactive}被扔掉的东西，都沉到他那边去了。{}",
				},
			},
			j_hist_gutenberg = {
				name = "古腾堡",
				text = {
					"每回合{C:attention}第一次{}使用的消耗牌，",
					"用完后会被{C:green}印回一张{}（等于没消耗）",
					"{C:inactive}一个字母一个字母，把世界印成了批量。{}",
				},
			},
			j_hist_archimedes = {
				name = "阿基米德",
				text = {
					"出牌时，手牌中每张{C:attention}未打出{}的牌",
					"{C:mult}+#1#{} 倍率（当前 {C:mult}+#2#{}，剩 #3# 张）",
					"{C:inactive}给我一根足够长的杠杆。{}",
				},
			},
			j_hist_cailun = {
				name = "蔡伦",
				text = {
					"每持有 {C:attention}1{} 张消耗牌，{C:chips}+#1#{} 筹码",
					"（当前 {C:chips}+#2#{}，#3# 张）",
					"{C:inactive}纸出来了，字才留得住。{}",
				},
			},
			j_hist_pythagoras = {
				name = "毕达哥拉斯",
				text = {
					"计分牌{C:attention}点数之和为质数{}时",
					"{X:mult,C:white}X#1#{} 倍率",
					"{C:inactive}万物皆数：A=14，K=13，Q=12，J=11。{}",
				},
			},
			j_hist_galileo = {
				name = "伽利略",
				text = {
					"本回合每打出 {C:attention}1{} 手牌，本手牌",
					"{X:mult,C:white}X{} 倍率 {C:attention}+#1#{}（当前 {X:mult,C:white}X#2#{}）",
					"{C:inactive}可它仍在转动。{}",
				},
			},
			j_hist_genghis = {
				name = "成吉思汗",
				text = {
					"牌组中每 {C:attention}#1#{} 张牌，{C:mult}+#2#{} 倍率",
					"（当前 {C:mult}+#3#{}，共 #4# 张）",
					"{C:inactive}他走过的路，后来都成了版图。{}",
				},
			},
			j_hist_zhaogao = {
				name = "赵高",
				text = {
					"{C:attention}点击{}赵高，再点击一张手牌，选择它的新花色",
					"{C:inactive}（每个盲注一次）{}",
					"打出的牌型含{C:attention}同花{}时，{C:money}+$#1#{}",
					"{C:inactive}指鹿为马。{}",
				},
			},
			j_hist_fanli = {
				name = "范蠡",
				text = {
					"每当你{C:attention}出售{}一张小丑，额外获得其售价 {C:money}#3#%{} 的现金",
					"若在{C:attention}盲注内{}出售，下一手额外获得其售价 {C:chips}×#1#{} 的筹码",
					"（当前待结算 {C:chips}#2#{}）",
					"{C:inactive}功成身退，三致千金。{}",
				},
			},
			j_hist_newton = {
				name = "牛顿",
				text = {
					"{C:attention}左边{}那张小丑的计分效果被{C:attention}逆转{}：",
					"{C:mult}+倍率{} ↔ {C:chips}+筹码{}",
					"{X:mult,C:white}×倍率{} ↔ {X:chips,C:white}×筹码{}",
					"{C:inactive}每一个作用，都有大小相等、方向相反的反作用。{}",
				},
			},
			j_hist_zhuyuanzhang = {
				name = "朱元璋",
				text = {
					"点击他，再点一张小丑：将其{C:red}永久摧毁{}，",
					"每摧毁一张永久 {X:mult,C:white}X#1#{} 倍率（当前 {X:mult,C:white}X#2#{}）",
					"带{C:attention}人身保护{}的小丑杀不掉",
					"{C:inactive}飞鸟尽，良弓藏。{}",
				},
			},
			j_hist_leibniz = {
				name = "莱布尼茨",
				text = {
					"{C:attention}左右相邻{}的小丑获得运算升阶：",
					"{C:mult}+倍率{} → {X:mult,C:white}×{}（1 + 原值 ÷ #1#）",
					"{C:chips}+筹码{} → {X:chips,C:white}×{}（1 + 原值 ÷ #2#）",
					"已是 {X:mult,C:white}×倍率{} / {X:chips,C:white}×筹码{} 的，再升一级成{C:attention}幂{}（指数 1 + (X-1) ÷ #3#）",
					"{C:inactive}帕斯卡只会加，我让它会乘，再让它会乘方。{}",
				},
			},
			j_hist_locke = {
				name = "洛克",
				text = {
					"他牌每触发 {C:attention}1{} 次，本卡 {C:attention}+1{} 经验（永久）",
					"{C:attention}40{}：{C:mult}+触发×2{}　{C:chips}+经验筹码{}",
					"{C:attention}100{}：{C:mult}+触发×3{} {C:chips}+经验×2{}，本手重触发",
					"{C:attention}200{}：{X:mult,C:white}×2{} {C:mult}+经验÷10{} {C:chips}+经验×3{}，再计分",
					"{C:attention}350{}：{X:mult,C:white}×3{} {C:mult}+触发×4{} {C:chips}+经验×5{}，重触发×2",
					"经验 {C:attention}#1#{} → {C:attention}#2#{}　{C:inactive}一块白板。{}",
				},
			},
		},
		Tarot = {
			c_hist_yuxi = {
				name = "传国玉玺",
				text = {
					"登基 {C:attention}1{} 张可登基人物",
					"{C:inactive}若登基为秦始皇：立即吞并全场。{}",
					"{C:inactive}受命于天，既寿永昌。{}",
				},
			},
			c_hist_laurel = {
				name = "桂冠",
				text = {
					"登基 {C:attention}1{} 张可登基人物",
					"{C:inactive}若登基为秦始皇：立即吞并全场。{}",
					"{C:inactive}罗马的玉玺。{}",
				},
			},
			c_hist_tianzi_sword = {
				name = "天子剑",
				text = {
					"高亮 {C:attention}1{} 张非皇帝小丑、扑克牌或消耗牌后使用",
					"随机获得强化：小丑→{C:dark_edition}版面{}，扑克→{C:attention}金/钢/玻璃{}，消耗牌→随机替换",
					"{C:inactive}天子之剑，以天下为剑。{}",
				},
			},
			c_hist_guillotine = {
				name = "断头台",
				text = {
					"选择 {C:attention}1{} 张皇帝形态小丑使用",
					"还原为初始形态，并返还 {C:attention}1{} 张随机登基器物",
					"{C:inactive}对皇帝而言，这是退位。{}",
				},
			},
			c_hist_dagger = {
				name = "匕首",
				text = {
					"随机弃掉 {C:attention}1{} 张手牌",
					"下一手计分时 {C:mult}+1~10{} 倍率",
					"{C:inactive}元老们都说，这是为了共和。{}",
				},
			},
			c_hist_holy_fire = {
				name = "圣火令",
				text = {
					"使用时标记当前的 {C:attention}Boss 盲注{}",
					"之后再遇同一 Boss：其效果被{C:red}禁用{}",
					"{C:inactive}君子报仇，十年不晚。{}",
				},
			},
			c_hist_tieshiquan = {
				name = "免死金牌",
				text = {
					"高亮 {C:attention}1{} 张小丑后使用",
					"它本局第一次将被销毁时{C:money}免除{}",
					"{C:inactive}丹书铁券：发牌的人都死了，对你有用一次。{}",
				},
			},
			c_hist_zuizhao = {
				name = "罪己诏",
				text = {
					"{C:purple}重掷{}本局的下一个 Boss 盲注",
					"{C:inactive}皇帝写下检讨，老天换一种惩罚。{}",
				},
			},
			c_hist_crown = {
				name = "王冠",
				text = {
					"登基 {C:attention}1{} 张可登基人物",
					"{C:inactive}若登基为秦始皇：立即吞并全场。{}",
					"{C:inactive}欧洲的玉玺。{}",
				},
			},
			c_hist_hufu = {
				name = "虎符",
				text = {
					"从牌堆复制 {C:attention}2{} 张牌加入手牌",
					"{C:inactive}兵符在手，要多少兵有多少——先点两张。{}",
				},
			},
			c_hist_heshibi = {
				name = "和氏璧",
				text = {
					"生成 {C:attention}1{} 张{C:attention}传国玉玺{}",
					"{C:inactive}它本来就是玉玺的原料，只是还没雕。{}",
				},
			},
			c_hist_monomakh = {
				name = "莫诺马赫冠",
				text = {
					"登基 {C:attention}1{} 张可登基人物",
					"{C:inactive}若登基为秦始皇：立即吞并全场。{}",
					"{C:inactive}戴上它，你就是沙皇——理论上。{}",
				},
			},
			c_hist_anointing = {
				name = "涂油礼",
				text = {
					"登基 {C:attention}1{} 张可登基人物",
					"{C:inactive}若登基为秦始皇：立即吞并全场。{}",
					"{C:inactive}油抹上去，王位就合法了。{}",
				},
			},
			c_hist_jiaozi = {
				name = "交子",
				text = {
					"立刻获得 {C:money}$15{}，但{C:red}下一个 ante 的",
					"所有商店涨价 {C:red}$2{}",
					"{C:inactive}世界上第一张纸币，也是第一张欠条。{}",
				},
			},
		},
		Spectral = {
			c_hist_rubicon = {
				name = "卢比孔河",
				text = {
					"本回合所有出牌 {X:mult,C:white}X2{}，",
					"但本回合{C:red}不能再弃牌{}",
					"{C:inactive}骰子已掷下，弃牌的手也留下了。{}",
				},
			},
			c_hist_zhenghe = {
				name = "郑和宝船",
				text = {
					"{C:attention}永久{}给牌组加入 {C:attention}3{} 张随机牌",
					"{C:inactive}带回来的不止是长颈鹿。{}",
				},
			},
			c_hist_amber_room = {
				name = "琥珀屋",
				text = {
					"选择 {C:attention}1{} 张小丑：其{C:money}出售价值 +$8{}",
					"若它是{C:dark_edition}永恒{}的，本局可被{C:green}破例出售{}一次",
					"{C:inactive}用金子造的房子，最后还是被搬走了。{}",
				},
			},
		},
		Tag = {
			tag_hist_revolution_omen = {
				name = "革命预兆",
				text = {
					"下一个 Boss 盲注",
					"必为{C:red}革命者 Boss{}",
				},
			},
			tag_hist_coronation = {
				name = "加冕典礼",
				text = {
					"生成 {C:attention}1{} 张随机登基器物",
				},
			},
		},
		Voucher = {
			v_hist_junxian = {
				name = "郡县制",
				text = {
					"每吞并 {C:attention}1{} 个小丑，",
					"{C:attention}小丑上限{} {C:attention}+1{}",
					"{C:inactive}废分封，行郡县。{}",
				},
			},
			v_hist_stone_eye = {
				name = "石人一只眼",
				text = {
					"打出的牌型为{C:attention}高牌{}时",
					"{C:red}重新触发{}所有革命者小丑",
					"{C:inactive}石人一只眼，挑动黄河天下反。{}",
				},
			},
			v_hist_magna_carta = {
				name = "大宪章",
				text = {
					"每回合开始，随机 {C:attention}1{} 张小丑",
					"获得「人身保护」：本回合{C:money}不会被禁用或销毁{}",
					"{C:inactive}这一次，王权也进了法律。{}",
				},
			},
			v_hist_95thesis = {
				name = "九十五条论纲",
				text = {
					"每回合{C:money}第一次重掷免费{}",
					"{C:inactive}赎罪券？不用买了。{}",
				},
			},
			v_hist_xiantu = {
				name = "献土",
				text = {
					"{C:attention}小丑上限 -1{}；每回合结束 {C:money}+$5{}",
					"{C:inactive}割地换和平，先活过这个 ante。{}",
				},
			},
			v_hist_tuntian = {
				name = "屯田",
				text = {
					"回合结束时，每剩 {C:attention}1{} 次出牌次数 {C:money}+$1{}",
					"{C:inactive}闲时屯田，战时出兵。{}",
				},
			},
			v_hist_fengjian = {
				name = "分封制",
				text = {
					"{C:attention}小丑上限 +1{}；小丑{C:money}售价减半{}",
					"{C:inactive}封了藩镇，卖地不值钱。{}",
				},
			},
			v_hist_solon = {
				name = "梭伦改革",
				text = {
					"{C:blue}手牌上限 +2{}；每回合开始 {C:money}-$2{}",
					"{C:inactive}债清了，人自由了，钱我出。{}",
				},
			},
			v_hist_changping = {
				name = "常平仓",
				text = {
					"金钱归零时，回合结束 {C:money}+$15{}（每局 2 次）",
					"{C:inactive}谷贱籴，谷贵粜。{}",
				},
			},
			v_hist_code_napoleon = {
				name = "拿破仑法典",
				text = {
					"每回合第一手牌，牌型{C:mult}升一级{}",
					"{C:inactive}白纸黑字，一视同仁。{}",
				},
			},
			v_hist_lydia = {
				name = "吕底亚铸币",
				text = {
					"{C:money}商店内所有卡牌与补强价格 -1{}",
					"{C:inactive}明码标价的源头。{}",
				},
			},
			v_hist_enclosure = {
				name = "圈地运动",
				text = {
					"{C:blue}手牌上限 -1{}；每回合结束 {C:money}+$3{}",
					"{C:inactive}羊圈里长不出庄稼，但长得出钱。{}",
				},
			},
			v_hist_hansa = {
				name = "汉萨同盟",
				text = {
					"{C:attention}商店{}的商品槽 {C:attention}+1{}",
					"{C:inactive}从北海到波罗的海，柜台连成一片。{}",
				},
			},
			v_hist_library = {
				name = "亚历山大图书馆",
				text = {
					"{C:attention}消耗牌槽位{} {C:attention}+1{}",
					"{C:inactive}它装得下整个地中海的记忆。{}",
				},
			},
			v_hist_yam = {
				name = "蒙古驿站",
				text = {
					"每回合 {C:attention}+1{} 次出牌",
					"{C:inactive}帝国的速度，就是驿站之间的距离。{}",
				},
			},
			v_hist_keju = {
				name = "科举制",
				text = {
					"每回合结束时，本回合打出次数",
					"{C:attention}最多{}的牌型 {C:mult}升一级{}",
					"{C:inactive}考什么，什么就涨。{}",
				},
			},
			v_hist_eic = {
				name = "东印度公司",
				text = {
					"每回合结束时，存款每 {C:money}$10{} 获得 {C:money}$1{}",
					"（每回合最多 {C:money}$5{}）",
					"{C:inactive}钱生钱，船队替它跑。{}",
				},
			},
			v_hist_glorious = {
				name = "光荣革命",
				text = {
					"每回合开始，{C:attention}最右侧{}的小丑本回合{C:red}静默{}；",
					"每张{C:attention}仍在说话{}的小丑，本手牌 {C:chips}+20{} 筹码",
					"{C:inactive}国王还在，但从此以后，说话的是议会。{}",
				},
			},
		},
		Planet = {
			c_hist_ziwei = {
				name = "紫微垣",
				text = { "高牌等级 {C:attention}+1{}" },
			},
			c_hist_shuangzi = {
				name = "双子星",
				text = { "对子等级 {C:attention}+1{}" },
			},
			c_hist_sixiang = {
				name = "四象",
				text = { "四条等级 {C:attention}+1{}" },
			},
			c_hist_wuxing = {
				name = "五星连珠",
				text = { "顺子等级 {C:attention}+1{}" },
			},
			c_hist_yinhe = {
				name = "银河",
				text = { "同花等级 {C:attention}+1{}" },
			},
			c_hist_huangdao = {
				name = "黄道",
				text = { "同花顺等级 {C:attention}+1{}" },
			},
			c_hist_lianxing = {
				name = "联星",
				text = { "两对等级 {C:attention}+1{}" },
			},
			c_hist_sanhexing = {
				name = "三合星",
				text = { "三条等级 {C:attention}+1{}" },
			},
			c_hist_sanyuan = {
				name = "三垣",
				text = { "葫芦等级 {C:attention}+1{}" },
			},
		},
		Blind = {
			bl_hist_robespierre = {
				name = "恐怖统治·罗伯斯庇尔",
				text = {
					"场上有皇帝时：每回合开始",
					"随机 {C:attention}1{} 张非皇帝小丑被打上",
					"{C:red}「嫌疑」{}角标，本回合不结算",
				},
			},
			bl_hist_louis14 = {
				name = "朕即国家·路易十四",
				text = {
					"{C:red}商店内所有卡牌价格翻倍{}",
				},
			},
			bl_hist_suiyangdi = {
				name = "大运河·隋炀帝",
				text = {
					"每回合第一手牌必须打出",
					"{C:red}至少 4 张{}，否则无法出牌",
				},
			},
			bl_hist_zhouliwang = {
				name = "弭谤·周厉王",
				text = {
					"{C:red}本回合不能出售任何卡牌{}",
				},
			},
			bl_hist_plague = {
				name = "黑死病",
				text = {
					"进入本盲注时，从牌组",
					"{C:red}永久销毁 2 张随机牌{}",
					"{C:inactive}船上的人一个接一个少了下去。{}",
				},
			},
			bl_hist_inca = {
				name = "结绳记事·印加",
				text = {
					"{C:red}本盲注内不能使用任何消耗牌{}",
					"{C:inactive}他们没有文字，却记下了每一笔账。{}",
				},
			},
		},
	},
	misc = {
		dictionary = {
			hist_verify_not_robot = "我不是机器人",
			hist_verify_pick_god = "请选择所有包含「神」的图片",
			hist_verify_passed = "验证通过，欢迎回来，人类。",
			hist_verify_privacy = "隐私权 - 使用条款",
			hist_verify_verify = "验证",
			hist_verify_audio = "语音验证需要一位吟游诗人。",
			hist_homer_deal = "荷马开口了",
			hist_homer_full = "小丑位已满，故事咽了回去",
			hist_odin_hang = "绞刑架立起来了",
			hist_odin_full = "消耗牌栏已满",			hist_homer_unlock = "历史讲完了，该听神话了",
			hist_heracles_labour = "再添一项",
			hist_odysseus_turn = "+1 弃牌",
			hist_pandora_open = "盒子开了",
			hist_omen_title = "时局",
			hist_omen_sub = "此局世道如此，选一个，本局生效",
			hist_omen_pick = "选择",
			hist_omen_tag_reward = "奖励",
			hist_omen_tag_double = "双刃",
			hist_omen_tag_risk = "风险",
			hist_omen_tag_steady = "稳健",
			hist_omen_tag_random = "变数",
			hist_omen_random = "听天由命",
			hist_omen_random_up = "从其余时局中随机一个",
			hist_omen_random_down = "抽到什么就是什么",
			hist_omen_dynastic = "改朝换代",
			hist_omen_dynastic_up = "小丑槽 +1",
			hist_omen_dynastic_down = "此后每 2 个底注，时局随机更换",
			hist_omen_drawn = "抽到",
			hist_omen_changed = "时局已变",
			hist_omen_mercantilism = "重商主义",
			hist_omen_mercantilism_up = "开局 +$20",
			hist_omen_mercantilism_down = "商店价格 +25%",
			hist_omen_militarism = "军国主义",
			hist_omen_militarism_up = "X 倍率效果 +25%",
			hist_omen_militarism_down = "每回合弃牌 -1",
			hist_omen_bureaucracy = "官僚制",
			hist_omen_bureaucracy_up = "小丑槽 +1",
			hist_omen_bureaucracy_down = "手牌上限 -1",
			hist_omen_hundred_schools = "百家争鸣",
			hist_omen_hundred_schools_up = "消耗牌槽 +1",
			hist_omen_hundred_schools_down = "小丑槽 -1",
			hist_omen_chaos = "乱世",
			hist_omen_chaos_up = "每个 Boss 掉落 +$12",
			hist_omen_chaos_down = "Boss 要求分数 +35%",
			hist_omen_pax = "治世",
			hist_omen_pax_up = "Boss 要求分数 -20%",
			hist_omen_pax_down = "每个 Boss 掉落 -$5",
			hist_omen_court_of_hearts = "血色宫廷",
			hist_omen_court_of_hearts_up = "红桃每张 +4 倍率",
			hist_omen_court_of_hearts_down = "只有红桃能计分",
			hist_omen_spade_empire = "黑铁时代",
			hist_omen_spade_empire_up = "黑桃每张 +50 筹码",
			hist_omen_spade_empire_down = "只有黑桃能计分",
			hist_omen_purge_suit = "大清洗",
			hist_omen_purge_suit_up = "存活牌 +20 筹码",
			hist_omen_purge_suit_down = "开局焚毁一个花色",
			hist_omen_scorched_earth = "焦土",
			hist_omen_scorched_earth_up = "开局 +$25",
			hist_omen_scorched_earth_down = "随机焚毁 8 张牌",
			hist_omen_flush_era = "同花时代",
			hist_omen_flush_era_up = "同花系牌型 +3 级",
			hist_omen_flush_era_down = "手牌上限 -2",
			hist_omen_jubilee = "大赦天下",
			hist_omen_jubilee_up = "所有牌型 +1 级",
			hist_omen_jubilee_down = "消耗牌价格 +50%",
			hist_omen_meritocracy = "察举制",
			hist_omen_meritocracy_up = "牌型升级效果翻倍",
			hist_omen_meritocracy_down = "每回合出牌 -1",
			hist_omen_patronage = "门阀",
			hist_omen_patronage_up = "送 2 张稀有+ 小丑",
			hist_omen_patronage_down = "小丑售价 -50%",
			hist_omen_arsenal = "军械库",
			hist_omen_arsenal_up = "消耗槽 +2，送 3 塔罗",
			hist_omen_arsenal_down = "小丑槽 -2",
			hist_omen_golden_bull = "金牛犊",
			hist_omen_golden_bull_up = "开局 +$40",
			hist_omen_golden_bull_down = "利息上限降为 $2",
			hist_omen_schism = "分裂",
			hist_omen_schism_up = "手牌上限 +3",
			hist_omen_schism_down = "小丑槽 -2",
			hist_omen_conscription = "征兵制",
			hist_omen_conscription_up = "每回合出牌 +1",
			hist_omen_conscription_down = "每回合弃牌 -2",
			hist_omen_hud_label = "时局",
			hist_omen_hud_next = "底注 %d 更换",
			hist_omen_tip_up = "收益： ",
			hist_omen_tip_down = "代价： ",
			hist_crowned = "登基！",
			hist_senator_raise = "元老附议",
			hist_omen_score_boost = "时局",
			hist_dagger_boost = "匕首见血",
			hist_eat_prompt = "点击要吞并的小丑（再点自己取消）",
			hist_swallowed_msg = "已吞并",
			hist_zhaogao_msg = "指鹿为马",
			hist_zhaogao_prompt = "选一张手牌",
			hist_zhaogao_used = "本回合已改过",
			hist_zhaogao_nowhere = "只能在盲注内改",
			hist_zhaogao_pick = "改成哪个花色？",
			hist_suit_spades = "黑桃",
			hist_suit_hearts = "红桃",
			hist_suit_clubs = "梅花",
			hist_suit_diamonds = "方块",
			hist_zhuyuanzhang_prompt = "选一张要杀的小丑",
			hist_zhuyuanzhang_gain = "X+#1# 倍率",
			hist_zhuyuanzhang_protected = "人身保护，杀不得",
			hist_zhuyuanzhang_eternal = "永恒小丑不会死",
			hist_zhuyuanzhang_nowhere = "只能在商店或盲注里动手",
			hist_leibniz_powmult = "^#1# 倍率",
			hist_leibniz_powchips = "^#1# 筹码",
			hist_leibniz_indchips = "御批升为 ×#1# 筹码",
			hist_newton_swap = "筹码逆转为倍率",
			hist_locke_level = "觉醒 · 第 #1# 级",
			hist_locke_max = "已满级",
			hist_locke_awaken = "完全觉醒",
			hist_catherine_share = "瓜分",
			hist_fire_marked = "此仇已记下",
			hist_fire_active = "宿敌已废",
			hist_taichang_gift = "进贡登基器物",
			hist_exempt_saved = "免死！",
			hist_zuizhao_msg = "下罪己诏",
			hist_napoleon_win = "又一顶冠冕",
			hist_brutus = "Et tu, Brute？",
			hist_xufu_sail = "船回来了",
			hist_imhotep_layer = "金字塔 +1 层",
			hist_baiqi = "坑杀",
			hist_marco_tale = "我发誓是真的",
			hist_tut_curse = "诅咒应验了",
			hist_jianzhen = "第六次，成了",
			hist_nicholas = "有人悄悄塞了金币",
			hist_cynic_sun = "别挡我阳光",
			hist_epicurus = "及时行乐",
			hist_rubicon_x = "X2",
			hist_rubicon_cross = "骰子已掷下",
			hist_code_up = "依法升级",
			hist_sui_block = "第一手必须打出至少 4 张！",
			hist_simaqian_write = "记下来了",
			hist_quyuan_sink = "又沉一张",
			hist_gutenberg_press = "印回来了",
			hist_zhenghe_return = "宝船回港",
			hist_plague_hit = "有人没了",
			hist_plague_spare = "牌组太薄，无处下手",
				hist_prime = "质数",
				hist_parliament = "议会",
				hist_jiaozi_print = "印出来了",
				hist_amber_gilt = "镶金",
		},
	},
}
