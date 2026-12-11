extends RefCounted

const SLOTS := {"fore": "前肢", "coat": "体表", "hind": "后肢"}
const START_EQUIPPED := {"fore": "grasp", "coat": "shell", "hind": ""}
const START_UNLOCKED := ["grasp", "shell"]
const MODULES := {
	"grasp": {
		"name": "捕捉前足", "slot": "fore", "species": "螳螂", "cost": 2, "terrain": "",
		"fact": "螳螂的带刺前足能迅速合拢，用来抓住靠近的猎物。",
		"effect": "造成 16 点伤害。消耗隐蔽时，伤害增加至 24。",
		"source": "https://www.amnh.org/explore/videos/biodiversity/mantises-predators",
		"unlock": "初始开放",
	},
	"shell": {
		"name": "闭合甲", "slot": "coat", "species": "东部箱龟", "cost": 1, "terrain": "",
		"fact": "东部箱龟能闭合带铰链的腹甲，把头和四肢保护在壳内。",
		"effect": "获得 12 点护盾，抵消下一次直伤。",
		"source": "https://www.mass.gov/info-details/learn-about-eastern-box-turtles",
		"unlock": "初始开放",
	},
	"leaf": {
		"name": "叶形体表", "slot": "coat", "species": "拟叶螳螂", "cost": 1, "terrain": "落叶",
		"fact": "一些螳螂的形状和颜色近似叶片，可以藏在背景中伏击猎物。",
		"effect": "在落叶场地获得隐蔽。下次直伤减半，并可强化抓握。",
		"source": "https://www.amnh.org/explore/videos/biodiversity/mantises-predators",
		"unlock": "在林下落叶观察拟叶螳螂",
	},
	"grip": {
		"name": "攀附趾垫", "slot": "hind", "species": "大壁虎", "cost": 1, "terrain": "垂直面",
		"fact": "大壁虎趾垫上的微细刚毛能帮助它攀附在许多表面上。",
		"effect": "在有垂直面的场地获得 10 点护盾，模拟寻找安全落脚点。",
		"source": "https://doi.org/10.1073/pnas.0408304102",
		"unlock": "在林下落叶观察大壁虎",
	},
	"snowfoot": {
		"name": "雪鞋宽足", "slot": "hind", "species": "雪鞋兔", "cost": 1, "terrain": "积雪",
		"fact": "雪鞋兔宽大的后脚有助于分散体重，让它更容易在雪地移动。",
		"effect": "在积雪场地清除迟滞，并获得 6 点护盾。",
		"source": "https://home.nps.gov/articles/snowshoe-hare.htm",
		"unlock": "首次完成林下落叶",
	},
	"winter": {
		"name": "季节毛色", "slot": "coat", "species": "雪鞋兔", "cost": 1, "terrain": "积雪",
		"fact": "雪鞋兔的毛色会随季节逐步换成近白或棕褐，帮助它融入环境。",
		"effect": "在积雪场地获得隐蔽。下次直伤减半，并可强化抓握。",
		"source": "https://home.nps.gov/articles/snowshoe-hare.htm",
		"unlock": "首次完成林下落叶",
	},
}

const STAGES := {
	"forest": {
		"name": "林下落叶", "enemy": "林下巡行者", "hp": 54, "tags": ["落叶", "垂直面"],
		"note": "落叶堆能掩护伏击，岩壁可以提供落脚点。观察两处微栖息地，或直接用初始配置出战。",
		"reward": ["snowfoot", "winter"],
	},
	"snow": {
		"name": "雪林边缘", "enemy": "雪林穿行者", "hp": 72, "tags": ["积雪"],
		"note": "留意第三回合的冲锋。宽足能解除积雪迟滞，季节毛色能让犬形模拟体更隐蔽。",
		"reward": [],
	},
}

static func usable(id: String, stage: String) -> bool:
	var terrain: String = MODULES[id]["terrain"]
	return terrain.is_empty() or terrain in STAGES[stage]["tags"]

static func ability_name(id: String) -> String:
	match id:
		"probe": return "试探"
		"brace": return "防守"
		_: return MODULES[id]["name"]

static func cost(id: String) -> int:
	match id:
		"probe": return 0
		"brace": return 1
		_: return MODULES[id]["cost"]
