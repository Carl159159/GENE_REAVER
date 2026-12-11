extends RefCounted

const PHOTOS := "res://assets/environments/lab/isolation_well/gene_codex/photos/"
const ICONS := "res://assets/creatures/dog/modules/"
const BASE_ART := "res://assets/creatures/dog/base/frame_0/parts/"
const EXPANSION_ART := "res://assets/creatures/dog/modules/wetland_expansion/"
const CANINE_ART := "res://assets/creatures/dog/modules/canine_variants/"
const TIGER_ART := "res://assets/creatures/tiger/"
const TIGER_SOURCE := "https://animals.sandiegozoo.org/animals/tiger"
const GROUPS := {
	"mammals": "哺乳类",
	"birds": "鸟类",
	"amphibians": "两栖类",
	"bivalves": "双壳类",
	"reptiles": "爬行类",
	"crustaceans": "甲壳类",
	"insects": "昆虫类",
	"cephalopods": "头足类",
}
const BODY_PARTS := {
	"head": "头部", "fore": "前腿", "coat": "体表", "hind": "后腿", "tail": "尾部", "shell": "外壳", "torso": "结构躯干",
}
const PHOTO_CREDITS := {
	"forest_tiger_paw.jpg": {"credit": "Enes Erdemli / Pexels",
		"photo_source": "https://www.pexels.com/photo/close-up-of-a-majestic-bengal-tiger-licking-paw-31791325/",
		"license": "https://www.pexels.com/license/"},
	"forest_tiger_coat.jpg": {"credit": "Lucas Pezeta / Pexels",
		"photo_source": "https://www.pexels.com/photo/photo-of-tiger-walking-near-grass-1926335/",
		"license": "https://www.pexels.com/license/"},
	"forest_cougar.jpg": {"credit": "Andrew Patrick Photo / Pexels",
		"photo_source": "https://www.pexels.com/photo/close-up-photo-of-a-brown-cougar-8708813/",
		"license": "https://www.pexels.com/license/"},
	"canine_hyena.jpg": {
		"credit": "Justin Ponder / iNaturalist · CC BY 4.0",
		"photo_source": "https://www.inaturalist.org/photos/568507046",
		"license": "https://creativecommons.org/licenses/by/4.0/",
	},
	"canine_wolf.jpg": {
		"credit": "Фосса · CC BY-SA 4.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Grey_wolf_profile.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/4.0/",
	},
	"canine_wolverine.jpg": {
		"credit": "MatthiasKabel · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Gulo_gulo_01.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"canine_coyote.jpg": {
		"credit": "Kevin Lynch / iNaturalist · CC BY 4.0",
		"photo_source": "https://www.inaturalist.org/photos/61403705",
		"license": "https://creativecommons.org/licenses/by/4.0/",
	},
	"canine_painted-dog.jpg": {
		"credit": "iNaturalist · CC0",
		"photo_source": "https://www.inaturalist.org/photos/95715136",
		"license": "https://creativecommons.org/publicdomain/zero/1.0/",
	},
	"canine_arctic-fox.jpg": {
		"credit": "Michael Bakker Paiva / iNaturalist · CC BY 4.0",
		"photo_source": "https://www.inaturalist.org/photos/198568610",
		"license": "https://creativecommons.org/licenses/by/4.0/",
	},
	"canine_rottweiler.jpg": {
		"credit": "Manfred Herrmann / ADRK · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Rottweiler_standing_facing_left.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"canine_malamute.jpg": {
		"credit": "Wonderlane / Flickr · CC BY 2.0",
		"photo_source": "https://www.flickr.com/photos/71401718@N00/3134785252",
		"license": "https://creativecommons.org/licenses/by/2.0/",
	},
	"canine_red-fox.jpg": {
		"credit": "David Willingham / iNaturalist · CC BY 4.0",
		"photo_source": "https://www.inaturalist.org/photos/289085807",
		"license": "https://creativecommons.org/licenses/by/4.0/",
	},
	"canine_shiba.jpg": {
		"credit": "_tar0_ / Flickr · CC BY 2.0",
		"photo_source": "https://www.flickr.com/photos/49946687@N05/6809424053",
		"license": "https://creativecommons.org/licenses/by/2.0/",
	},
	"freshwater_mussel.jpg": {
		"credit": "Tim Menard / USFWS · CC BY 2.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Freshwater_mussels.jpg",
		"license": "https://creativecommons.org/licenses/by/2.0/",
	},
	"great_blue_heron.jpg": {
		"credit": "Basar · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Ardea_herodias51.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"river_otter.jpg": {
		"credit": "pixel2013 / Pixabay · CC0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:North_American_river_otter.jpg",
		"license": "https://creativecommons.org/publicdomain/zero/1.0/",
	},
	"american_beaver.jpg": {
		"credit": "Steve / Flickr · CC BY-SA 2.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:American_Beaver.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/2.0/",
	},
	"american_bullfrog.jpg": {
		"credit": "lwolfartist · CC BY 2.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:American_bullfrog_(Lithobates_catesbeianus).jpg",
		"license": "https://creativecommons.org/licenses/by/2.0/",
	},
	"domestic_dog.jpg": {
		"credit": "Morten H. Hansen / Pexels",
		"photo_source": "https://www.pexels.com/photo/a-german-shepherd-on-a-grassy-field-6907083/",
		"license": "https://www.pexels.com/license/",
	},
	"alligator_head.jpg": {
		"credit": "Ianaré Sévi · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Alligator_mississippiensis_head.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"american_lobster.jpg": {
		"credit": "NOAA / OAR / NURP · CC BY 2.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Nur01521_-_Flickr_-_NOAA_Photo_Library.jpg",
		"license": "https://creativecommons.org/licenses/by/2.0/",
	},
	"giant_grasshopper.jpg": {
		"credit": "Quartl · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Giant_Grasshopper.JPG",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"common_cuttlefish.jpg": {
		"credit": "G. Mannaerts · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Sepia_officinalis.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
	"kinyongia_tail.jpg": {
		"credit": "Keultjes · CC BY-SA 3.0",
		"photo_source": "https://commons.wikimedia.org/wiki/File:Kinyongia_tenuis-Rollschwanz.jpg",
		"license": "https://creativecommons.org/licenses/by-sa/3.0/",
	},
}
const FOREST_ART := "res://assets/creatures/tiger/"
const FOREST_CODES := {"forest_ambush_claws": "F01", "tiger_striped_coat": "F02", "cougar_hindlegs": "F03"}
const FOREST_UNLOCKS := {
	"forest_ambush_claws": "dry_riverbed",
	"tiger_striped_coat": "snow_forest_trail",
	"cougar_hindlegs": "reed_shoal",
}
const MODULES := {
	"forest_ambush_claws": {"slot": "fore", "frame": 0, "name": "林地伏击宽爪", "species": "虎",
		"skill": "基础抓挠", "terrain_cn": "沿用基础动作", "terrain": "FOREST", "effect_cn": "装配后保留当前试炼的基础抓挠动作。"},
	"tiger_striped_coat": {"slot": "coat", "frame": 0, "name": "虎纹短毛", "species": "虎",
		"skill": "无专属战斗技能", "terrain_cn": "体表部件", "terrain": "FOREST", "effect_cn": "装配后更换体表纹样，保留当前试炼的基础动作。"},
	"cougar_hindlegs": {"slot": "hind", "frame": 0, "name": "美洲狮强劲后腿", "species": "美洲狮",
		"skill": "基础蹬腿", "terrain_cn": "沿用基础动作", "terrain": "FOREST / DESERT", "effect_cn": "装配后保留当前试炼的基础蹬腿动作。"},
	"A01": {
		"slot": "fore", "frame": 1, "name": "WEBBED PAWS", "species": "MALLARD",
		"terrain": "SHALLOW WATER", "terrain_cn": "浅水", "energy": 2, "skill": "划水突进",
		"effect": "Deal 14 damage.", "effect_cn": "向对手发动划水突进，造成 14 点伤害。",
	},
	"A02": {
		"slot": "coat", "frame": 1, "name": "MUSSEL GUARD", "species": "FRESHWATER MUSSEL",
		"terrain": "ANY TERRAIN", "terrain_cn": "任意地形", "energy": 1, "skill": "合壳护身",
		"effect": "Gain 12 shield.", "effect_cn": "获得 12 点一次性护盾，用于抵消下一次直伤。",
	},
	"A03": {
		"slot": "hind", "frame": 1, "name": "HERON STRIDE", "species": "GREAT BLUE HERON",
		"terrain": "SHALLOW WATER", "terrain_cn": "浅水", "energy": 1, "skill": "浅滩涉步",
		"effect": "Clear Bogged. Gain 8 shield.", "effect_cn": "清除自身的泥滞，并获得 8 点护盾。",
		"unlock": "Observe tracks at the reed shoal.",
	},
	"A04": {
		"slot": "head", "frame": 1, "name": "OTTER WHISKERS", "species": "NORTH AMERICAN RIVER OTTER",
		"terrain": "LOW VISIBILITY", "terrain_cn": "低可见", "energy": 1, "skill": "探流定位",
		"effect": "Clear enemy concealment. Next direct hit +4.",
		"effect_cn": "移除敌方的隐蔽，自身下一次直伤增加 4 点。",
		"unlock": "Record the river otter at the shoal.",
	},
	"A05": {
		"slot": "tail", "frame": 1, "name": "RUDDER TAIL", "species": "AMERICAN BEAVER",
		"terrain": "SHALLOW WATER", "terrain_cn": "浅水", "energy": 2, "skill": "摆尾回旋",
		"effect": "Deal 12 damage. Gain 6 shield if the target survives.",
		"effect_cn": "造成 12 点伤害。若对手仍存活，自身获得 6 点护盾。",
		"unlock": "Complete the first reed shoal trial.",
	},
	"A06": {
		"slot": "hind", "frame": 2, "name": "BULLFROG LEAP", "species": "AMERICAN BULLFROG",
		"terrain": "SOFT MUD", "terrain_cn": "软泥", "energy": 2, "skill": "跃岸突击",
		"effect": "Deal 16 damage. Skip the Bogged surcharge and clear Bogged if battle continues.",
		"effect_cn": "造成 16 点伤害，免除泥滞附加能耗。若战斗继续，清除自身的泥滞。",
		"unlock": "Complete the first reed shoal trial.",
	},
	"A07": {
		"slot": "head", "frame": 2, "name": "HERON BEAK", "species": "GREAT BLUE HERON",
		"asset": "heron", "reaction": "heron_call", "skill": "浅滩突刺",
		"terrain": "SHALLOW WATER", "terrain_cn": "浅水",
		"effect": "Coil back, then strike with the long bill.",
		"effect_cn": "在浅水中缩颈蓄势，随后伸出长喙突刺。",
	},
	"A08": {
		"slot": "head", "frame": 3, "name": "SAWTOOTH HEAD", "species": "AMERICAN ALLIGATOR",
		"asset": "alligator", "reaction": "alligator_roar", "skill": "巨颚钳制",
		"terrain": "CLOSE RANGE", "terrain_cn": "近身",
		"effect": "Clamp down to briefly restrain the target.",
		"effect_cn": "张开巨颚咬合，短暂钳制目标。",
	},
	"A09": {
		"slot": "fore", "frame": 2, "name": "CRUSHER CLAW", "species": "AMERICAN LOBSTER",
		"asset": "lobster", "skill": "碎壳夹击", "energy": 2,
		"terrain": "SHIELD BREAK", "terrain_cn": "破盾",
		"effect": "Break the enemy shield and deal 16 damage.",
		"effect_cn": "后腿撑地并抬起躯干，用巨螯夹碎敌方护盾，造成 16 点伤害。",
	},
	"A10": {
		"slot": "hind", "frame": 3, "name": "SPRING LEGS", "species": "GIANT GRASSHOPPER",
		"asset": "grasshopper", "skill": "弹跃踢击", "energy": 2,
		"terrain": "EVASION", "terrain_cn": "闪避",
		"effect": "Leap into a kick for 12 damage and gain 4 shield.",
		"effect_cn": "折叠后腿蓄力，蹬地后在空中伸腿踢击，造成 12 点伤害并获得 4 点护盾。",
	},
	"A11": {
		"slot": "coat", "frame": 2, "name": "SHIFTING MANTLE", "species": "COMMON CUTTLEFISH",
		"asset": "cuttlefish", "skill": "环境拟色",
		"terrain": "CONCEALMENT", "terrain_cn": "隐蔽",
		"effect": "Match nearby terrain for brief concealment.",
		"effect_cn": "让披膜浮现与地形相近的纹样，获得短暂隐蔽。",
	},
	"A12": {
		"slot": "tail", "frame": 2, "name": "ANCHOR TAIL", "species": "CHAMELEON",
		"asset": "chameleon", "skill": "卷尾固身",
		"terrain": "STABILITY", "terrain_cn": "稳定",
		"effect": "Coil around a support to resist knockback.",
		"effect_cn": "用卷尾扣住支点，抵抗击退。",
	},
	"A13": {
		"slot": "head", "frame": 4, "name": "HYENA HEAD", "species": "SPOTTED HYENA", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "犬型撕咬", 
		"effect": "Uses the canine bite.", "effect_cn": "沿用犬型扑咬动作和基础伤害。",
	},
	"A14": {
		"slot": "head", "frame": 5, "name": "GREY WOLF HEAD", "species": "GREY WOLF", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "犬型撕咬", 
		"effect": "Uses the canine bite.", "effect_cn": "沿用犬型扑咬动作和基础伤害。",
	},
	"A15": {
		"slot": "fore", "frame": 3, "name": "WOLVERINE PAWS", "species": "WOLVERINE", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "犬型抓挠", 
		"effect": "Uses the canine scratch.", "effect_cn": "沿用犬型抓挠动作和基础伤害。",
	},
	"A16": {
		"slot": "fore", "frame": 4, "name": "COYOTE FORELEGS", "species": "COYOTE", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "犬型抓挠", 
		"effect": "Uses the canine scratch.", "effect_cn": "沿用犬型抓挠动作和基础伤害。",
	},
	"A17": {
		"slot": "coat", "frame": 3, "name": "PAINTED COAT", "species": "AFRICAN WILD DOG", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "斑驳短毛", 
		"effect": "Changes the torso coat. Uses canine poses.", "effect_cn": "替换躯干外观，沿用犬型站姿和动作。",
	},
	"A18": {
		"slot": "coat", "frame": 4, "name": "WINTER COAT", "species": "ARCTIC FOX", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "冬季厚绒", 
		"effect": "Changes the torso coat. Uses canine poses.", "effect_cn": "替换躯干外观，沿用犬型站姿和动作。",
	},
	"A19": {
		"slot": "hind", "frame": 4, "name": "POWER HINDLEGS", "species": "ROTTWEILER", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "重蹬", "energy": 1, "motion": "kick", 
		"effect": "Canine builds can kick for 10 damage.", "effect_cn": "犬型兼容配装中可发动蹬腿，造成 10 点伤害。",
	},
	"A20": {
		"slot": "hind", "frame": 5, "name": "SLED HINDLEGS", "species": "ALASKAN MALAMUTE", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "长毛蹬击", "energy": 1, "motion": "kick", 
		"effect": "Canine builds can kick for 10 damage.", "effect_cn": "犬型兼容配装中可发动蹬腿，造成 10 点伤害。",
	},
	"A21": {
		"slot": "tail", "frame": 3, "name": "FOX BRUSH TAIL", "species": "RED FOX", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "长扫尾", 
		"effect": "Uses the canine tail pivot and poses.", "effect_cn": "更换长尾外观，沿用犬型尾根和摆尾动作。",
	},
	"A22": {
		"slot": "tail", "frame": 4, "name": "SHIBA CURL TAIL", "species": "SHIBA INU", "canine": true,
		"terrain": "CANINE ASSEMBLY", "terrain_cn": "犬型装配", "skill": "高卷尾", 
		"effect": "Uses a curled rest pose and canine tail motion.", "effect_cn": "更换卷尾外观，沿用犬型尾根和摆尾动作。",
	},
}
const SLOT_NAMES := {"head": "头部", "fore": "前肢", "coat": "体表", "hind": "后肢", "tail": "尾部"}
const ITEMS := {
	"forest_ambush_claws": {"group": "mammals", "body_part": "fore", "name": "林地伏击宽爪", "species": "虎",
		"scientific": "Panthera tigris", "title": "宽掌与伏击", "body": "宽大的脚掌为虎在林下行进时提供支撑。",
		"note": "观察虎掌的形状和落脚位置。", "photo": "forest_tiger_paw.jpg", "caption": "虎 · 实拍",
		"art": FOREST_ART + "tiger_forest_claws_icon.png", "unlock": "枯河床首胜",
		"source": "https://animals.sandiegozoo.org/animals/tiger"},
	"tiger_striped_coat": {"group": "mammals", "body_part": "coat", "name": "虎纹短毛", "species": "虎",
		"scientific": "Panthera tigris", "title": "林下阴影与条纹", "body": "虎纹会打散轮廓，在植被和交错的阴影中有助于隐蔽。",
		"note": "观察肩背的条纹和腹部浅色之间的区别。", "photo": "forest_tiger_coat.jpg", "caption": "虎 · 实拍",
		"art": FOREST_ART + "tiger_tiger_coat_icon.png", "unlock": "雪林兽径首胜",
		"source": "https://animals.sandiegozoo.org/animals/tiger"},
	"cougar_hindlegs": {"group": "mammals", "body_part": "hind", "name": "美洲狮强劲后腿", "species": "美洲狮",
		"scientific": "Puma concolor", "title": "后肢提供跃起力量", "body": "美洲狮的肌肉发达，能在林地和岩坡活动。后肢为跳跃提供动力。",
		"note": "照片记录了美洲狮的体色。切到技能效果可查看后肢装配图。", "photo": "forest_cougar.jpg", "caption": "美洲狮 · 实拍",
		"art": FOREST_ART + "tiger_cougar_legs_icon.png", "unlock": "芦苇浅滩首胜",
		"source": "https://animals.sandiegozoo.org/animals/mountain-lion-puma-cougar"},
	"A01": {
		"group": "birds", "body_part": "hind", "name": "湿地蹼足", "species": "绿头鸭",
		"scientific": "Anas platyrhynchos", "icon": "wet_webbed_paw.png",
		"pages": [
			{
				"label": "认识动物", "title": "认识绿头鸭",
				"body": "绿头鸭常活动在湖泊、池塘和浅水湿地。它在水面游动觅食，也会把头探入浅水，翻找水生植物和小型无脊椎动物。",
				"note": "观察提示\n留意它在岸边行走和下水后划动双脚的区别。",
				"photo": "mallard_habitat.jpg",
				"credit": "Ray Bilcliff / Pexels",
				"caption": "湿地环境中的绿头鸭",
				"source": "https://www.fws.gov/species/mallard-anas-platyrhynchos",
				"photo_source": "https://www.pexels.com/photo/duck-swimming-in-the-pond-17648607/",
				"license": "https://www.pexels.com/license/",
			},
			{
				"label": "看清部位", "title": "趾间的蹼膜",
				"body": "三个向前的脚趾之间连着薄薄的蹼膜。脚趾张开时，趾间的蹼随之展开，脚掌能以较大的面积推水。",
				"note": "图中标出了趾和蹼膜的位置。照片里的蹼足属于绿头鸭的后肢。",
				"photo": "mallard_foot.jpg",
				"credit": "Elien / Pexels",
				"caption": "脚掌局部 · 实拍裁切",
				"overlay": "anatomy",
				"source": "https://pmc.ncbi.nlm.nih.gov/articles/PMC10194065/",
				"photo_source": "https://www.pexels.com/photo/mallard-duck-standing-on-concrete-surface-outdoors-29379466/",
				"license": "https://www.pexels.com/license/",
			},
			{
				"label": "野外用途", "title": "脚掌怎样推水",
				"body": "划水时，脚掌向后推水，身体向前移动。蹼足让绿头鸭能够在水面移动觅食，也能在受到打扰时游离岸边。",
				"note": "游戏映射\n犬型前肢借用这种推水方式，在浅水发动划水突进。",
				"photo": "mallard_swim.jpg",
				"credit": "Chris F / Pexels",
				"caption": "水面上的绿头鸭 · 箭头示意前进方向",
				"overlay": "motion",
				"source": "https://www.fws.gov/sites/default/files/documents/2024-04/2117.pdf#page=46",
				"photo_source": "https://www.pexels.com/photo/a-mallard-duck-on-water-11798057/",
				"license": "https://www.pexels.com/license/",
			},
		],
	},
	"A02": {
		"group": "bivalves", "body_part": "shell", "name": "合壳护甲", "species": "淡水蚌",
		"scientific": "Bivalvia · 双壳类", "icon": "wet_mussel_guard.png",
		"title": "两瓣外壳怎样保护身体",
		"body": "淡水蚌的左右壳瓣可以合拢，包住柔软的身体组织。部分淡水蚌在受到扰动时会闭壳，闭壳期间滤食会暂时中断。",
		"photo": "freshwater_mussel.jpg", "caption": "野外调查记录的淡水蚌 · 实拍",
		"note": "观察提示\n找找两片壳瓣合拢的接缝。",
		"source": "https://www.fws.gov/sites/default/files/federal_register_document/2024-11645.pdf#page=20",
	},
	"A03": {
		"group": "birds", "body_part": "hind", "name": "高脚涉步", "species": "大蓝鹭",
		"scientific": "Ardea herodias", "icon": "wet_heron_stride.png",
		"title": "长腿让它站进水里",
		"body": "大蓝鹭用长腿在浅水中站立和缓慢涉步，身体可以保持在水面上方。它也会长时间静立，等待鱼等猎物靠近。",
		"photo": "great_blue_heron.jpg", "caption": "溪边涉水的成年大蓝鹭 · 实拍",
		"note": "观察提示\n比较水面和鸟腹的高度，找找露出水面的腿。",
		"unlock": "观察芦苇浅滩的大蓝鹭足迹",
		"source": "https://www.allaboutbirds.org/guide/Great_blue_heron/lifehistory",
	},
	"A04": {
		"group": "mammals", "body_part": "head", "name": "触须探流", "species": "北美河獭",
		"scientific": "Lontra canadensis", "icon": "wet_otter_whisker.png",
		"title": "用触须在水里找猎物",
		"body": "北美河獭口鼻周围有长而敏感的触须。它在水下捕猎时，触须能帮助定位猎物，在浑水或光线弱的环境中尤其有用。",
		"photo": "river_otter.jpg", "caption": "北美河獭的口鼻与触须 · 实拍",
		"note": "观察提示\n留意口鼻两侧向外伸出的长触须。",
		"unlock": "在芦苇浅滩记录北美河獭",
		"source": "https://www.ncwildlife.gov/species/north-american-river-otter",
	},
	"A05": {
		"group": "mammals", "body_part": "tail", "name": "舵尾", "species": "美洲河狸",
		"scientific": "Castor canadensis", "icon": "wet_beaver_tail.png",
		"title": "宽扁尾巴辅助转向",
		"body": "美洲河狸有宽而扁的尾巴。游泳时，尾巴协助转向，有助于它在岸边、浅水和巢穴附近的水道中改变方向。",
		"photo": "american_beaver.jpg", "caption": "美洲河狸的扁平尾巴 · 实拍",
		"note": "观察提示\n比较扁平尾巴与覆盖厚毛的躯干。",
		"unlock": "首次通过芦苇浅滩试炼",
		"source": "https://www.si.edu/newsdesk/factsheets/american-trail-animal-bios",
	},
	"A06": {
		"group": "amphibians", "body_part": "hind", "name": "跃岸后腿", "species": "美洲牛蛙",
		"scientific": "Lithobates catesbeianus", "icon": "wet_frog_leap.png",
		"title": "牛蛙怎样跳跃和游泳",
		"body": "美洲牛蛙有强壮的后肢和带蹼的后脚。后肢伸展时可以蹬地起跳，入水后也能用后脚划水。",
		"photo": "american_bullfrog.jpg", "caption": "美洲牛蛙的折叠后腿 · 实拍",
		"note": "观察提示\n找找蹲伏时折在身体两侧的粗壮后腿。",
		"unlock": "首次通过芦苇浅滩试炼",
		"source": "https://www.ncwildlife.gov/education/american-bullfrog-species-profile/open",
	},
	"A07": {
		"group": "birds", "body_part": "head", "name": "鸟喙首", "species": "大蓝鹭",
		"scientific": "Ardea herodias", "art": "heron/portrait.png",
		"title": "长喙与伏击", "body": "大蓝鹭常在浅水中缓慢涉步或静立，等鱼等小动物靠近，再迅速伸颈，用长喙捕捉猎物。",
		"photo": "great_blue_heron.jpg", "caption": "大蓝鹭的长喙与颈部 · 实拍",
		"note": "观察提示\n比较尖长的喙和收拢的颈部。",
		"unlock": "美术审核中",
		"source": "https://www.allaboutbirds.org/guide/Great_Blue_Heron/lifehistory",
	},
	"A08": {
		"group": "reptiles", "body_part": "head", "name": "锯齿兽首", "species": "美洲短吻鳄",
		"scientific": "Alligator mississippiensis", "art": "alligator/portrait.png",
		"title": "露出水面的眼和吻", "body": "美洲短吻鳄有宽厚的吻部，常浮在水面附近。成体也会发出低沉的吼声。",
		"photo": "alligator_head.jpg", "caption": "浮在水面的美洲短吻鳄 · 实拍",
		"note": "观察提示\n找找眼睛和鼻孔相对于水面的位置。",
		"unlock": "美术审核中",
		"source": "https://tpwd.texas.gov/huntwild/wild/species/reptiles/alligator/",
	},
	"A09": {
		"group": "crustaceans", "body_part": "fore", "name": "破壳巨螯", "species": "美洲龙虾",
		"scientific": "Homarus americanus", "art": "res://assets/creatures/dog/base/frame_0/redrawn/crusher_assembled.png",
		"title": "大小不同的两只螯", "body": "美洲龙虾的大螯擅长压碎硬壳，另一只螯较窄，能抓持或撕开食物。",
		"photo": "american_lobster.jpg", "caption": "美洲龙虾的大螯 · 实拍",
		"note": "观察提示\n看看大螯最厚的地方在哪里。",
		"unlock": "美术审核中",
		"source": "https://www.fisheries.noaa.gov/species/american-lobster",
	},
	"A10": {
		"group": "insects", "body_part": "hind", "name": "弹簧跳足", "species": "巨型蝗虫",
		"scientific": "Valanga irregularis", "art": "res://assets/creatures/dog/base/frame_0/redrawn/hopper_assembled.png",
		"title": "为跳跃增粗的后腿", "body": "巨型蝗虫的后腿发达。粗壮的腿节与细长的胫节折叠在一起，蹬地伸展时帮助它跳离地面。",
		"photo": "giant_grasshopper.jpg", "caption": "巨型蝗虫的折叠后腿 · 实拍",
		"note": "观察提示\n对比后腿和前两对足的粗细。",
		"unlock": "美术审核中",
		"source": "https://www.business.qld.gov.au/industries/farms-fishing-forestry/agriculture/biosecurity/plants/horticulture/giant-grasshopper",
	},
	"A11": {
		"group": "cephalopods", "body_part": "coat", "name": "变色披膜", "species": "欧洲乌贼",
		"scientific": "Sepia officinalis", "art": "cuttlefish/whole.tres",
		"title": "会改变纹样的体表", "body": "乌贼能快速改变体表的色彩、纹样和纹理。它随环境调整花纹，也会在交流时展示醒目的图案。",
		"photo": "common_cuttlefish.jpg", "caption": "欧洲乌贼的体表 · 实拍",
		"note": "观察提示\n找找披在身体侧缘的鳍和体表斑纹。",
		"unlock": "美术审核中",
		"source": "https://www.montereybayaquarium.org/animals-the-ocean/animals-a-to-z/common-cuttlefish",
	},
	"A12": {
		"group": "reptiles", "body_part": "tail", "name": "卷枝尾", "species": "变色龙",
		"scientific": "Kinyongia tenuis", "art": "chameleon/whole.tres",
		"title": "树枝上的支点", "body": "许多变色龙的尾巴能缠绕树枝。它在枝条间移动时，脚和尾巴都可以帮助身体保持稳定。",
		"photo": "kinyongia_tail.jpg", "caption": "盘卷尾巴的变色龙 · 实拍",
		"note": "观察提示\n观察尾巴卷成螺旋时的弧度。",
		"unlock": "美术审核中",
		"source": "https://animals.sandiegozoo.org/animals/chameleon",
	},
	"B01": {
		"group": "mammals", "name": "犬首", "species": "家犬", "scientific": "Canis lupus familiaris",
		"base_slot": "head", "icon": "upper_jaw.png",
		"title": "犬首的口鼻与耳朵", "body": "犬首由口鼻、颚、眼和耳共同构成。犬会利用嗅觉和听觉辨认周围动静。",
		"note": "观察提示\n找找耳尖、鼻孔和眼睛各在什么位置。",
		"photo": "domestic_dog.jpg", "caption": "家犬的头部 · 实拍局部", "label": "观察部位",
		"photo_region": Rect2(0.235, 0.225, 0.29, 0.355),
	},
	"B02": {
		"group": "mammals", "name": "犬前腿", "species": "家犬", "scientific": "Canis lupus familiaris",
		"base_slot": "fore", "icon": "fore_leg.png",
		"title": "前肢支撑与落地", "body": "犬的前肢在站立时承担身体前部的重量，行走或奔跑时参与支撑和落地。",
		"note": "观察提示\n沿着肩部往下看，找找前爪落地的位置。",
		"photo": "domestic_dog.jpg", "caption": "家犬的前腿 · 实拍局部", "label": "观察部位",
		"photo_region": Rect2(0.334, 0.505, 0.218, 0.464),
	},
	"B03": {
		"group": "mammals", "name": "犬体表", "species": "家犬", "scientific": "Canis lupus familiaris",
		"base_slot": "coat", "icon": "body.png",
		"title": "毛皮覆盖的躯干", "body": "家犬的毛发有助于保护皮肤和保持体温。不同犬种的毛色、毛长和厚度都会有所不同。",
		"note": "观察提示\n比较背部和腹侧毛发的颜色与长短。",
		"photo": "domestic_dog.jpg", "caption": "家犬躯干的毛发 · 实拍局部", "label": "观察部位",
		"photo_region": Rect2(0.428, 0.386, 0.315, 0.348),
	},
	"B04": {
		"group": "mammals", "name": "犬后腿", "species": "家犬", "scientific": "Canis lupus familiaris",
		"base_slot": "hind", "icon": "hind_leg.png",
		"title": "后肢推动身体", "body": "犬的后肢会蹬地推动身体前进，并在加速和跳跃时提供推进力。",
		"note": "观察提示\n沿髋部往下找，观察后腿站立时弯折的位置。",
		"photo": "domestic_dog.jpg", "caption": "家犬的后腿 · 实拍局部", "label": "观察部位",
		"photo_region": Rect2(0.595, 0.505, 0.238, 0.443),
	},
	"B05": {
		"group": "mammals", "name": "犬尾", "species": "家犬", "scientific": "Canis lupus familiaris",
		"base_slot": "tail", "icon": "tail.png",
		"title": "尾巴参与身体表达", "body": "犬会用尾巴的位置和动作传递信息。观察它时，也要留意耳朵、躯体姿势和当时的情境。",
		"note": "观察提示\n沿背线找到尾根，再观察尾巴在这张照片中的位置。",
		"photo": "domestic_dog.jpg", "caption": "家犬的尾巴 · 实拍局部", "label": "观察部位",
		"photo_region": Rect2(0.66, 0.435, 0.208, 0.407),
	},
	"A13": {
		"group": "mammals", "body_part": "head", "name": "斑鬣狗首", "species": "斑鬣狗",
		"scientific": "Crocuta crocuta", "art": CANINE_ART + "hyena-upper.png",
		"title": "圆耳与厚重的颚", "body": "斑鬣狗的圆耳轮廓很明显。厚重的颌骨与发达的咀嚼肌帮助它咬碎较硬的食物。",
		"note": "观察提示\n对照圆耳、吻部和下颌的位置。", "photo": "canine_hyena.jpg",
		"caption": "斑鬣狗 · 实拍", "source": "https://animals.sandiegozoo.org/animals/spotted-hyena", "unlock": "基础装配",
	},
	"A14": {
		"group": "mammals", "body_part": "head", "name": "灰狼首", "species": "灰狼",
		"scientific": "Canis lupus", "art": CANINE_ART + "wolf-upper.png",
		"title": "立耳和较长的吻部", "body": "灰狼的耳朵直立，吻部较长。观察侧面轮廓时，可以区分颊部、口鼻和耳朵。",
		"note": "观察提示\n找找鼻尖到眼睛之间的距离。", "photo": "canine_wolf.jpg",
		"caption": "灰狼 · 实拍", "source": "https://dnr.illinois.gov/content/dam/soi/en/web/dnr/education/cdindex/graywolf.pdf#page=1", "unlock": "基础装配",
	},
	"A15": {
		"group": "mammals", "body_part": "fore", "name": "狼獾宽爪前肢", "species": "狼獾",
		"scientific": "Gulo gulo", "art": CANINE_ART + "wolverine.png",
		"title": "宽掌与弯爪", "body": "狼獾的足掌相对宽大，长而弯的爪有助于攀爬和挖掘。宽足也有助于在积雪上移动。",
		"note": "观察提示\n看看爪尖怎样从宽掌的前端伸出。", "photo": "canine_wolverine.jpg",
		"caption": "狼獾 · 实拍", "source": "https://idfg.idaho.gov/ifwis/idnhp/cdc_pdf/U89GRO06.pdf#page=25", "unlock": "基础装配",
	},
	"A16": {
		"group": "mammals", "body_part": "fore", "name": "郊狼轻足前肢", "species": "郊狼",
		"scientific": "Canis latrans", "art": CANINE_ART + "coyote.png",
		"title": "细长的腿与紧凑的足掌", "body": "和体形相近的家犬相比，郊狼通常有更纤细的腿和较小的足掌。",
		"note": "观察提示\n沿前腿往下看，比较上臂和足掌的宽度。", "photo": "canine_coyote.jpg",
		"caption": "郊狼 · 实拍", "source": "https://www.adfg.alaska.gov/index.cfm?adfg=coyote.main", "unlock": "基础装配",
	},
	"A17": {
		"group": "mammals", "body_part": "coat", "name": "非洲野犬斑驳短毛", "species": "非洲野犬",
		"scientific": "Lycaon pictus", "art": CANINE_ART + "painted-dog.png",
		"title": "每只野犬都有不同的斑纹", "body": "非洲野犬的体表由黑、褐和白色不规则斑块组成。每只个体的斑纹排列都有区别。",
		"note": "观察提示\n比较肩背和侧腹的斑块边缘。", "photo": "canine_painted-dog.jpg",
		"caption": "非洲野犬 · 实拍", "source": "https://animals.sandiegozoo.org/animals/painted-dog-african-hunting-dog", "unlock": "基础装配",
	},
	"A18": {
		"group": "mammals", "body_part": "coat", "name": "北极狐冬绒", "species": "北极狐",
		"scientific": "Vulpes lagopus", "art": CANINE_ART + "arctic-fox.png",
		"title": "冬季的厚毛", "body": "北极狐的冬毛厚密，有助于保温。常见白色型北极狐换上冬毛后，在积雪背景中更难辨认。",
		"note": "观察提示\n留意背毛和腹侧的轮廓。", "photo": "canine_arctic-fox.jpg",
		"caption": "北极狐 · 实拍", "source": "https://animaldiversity.org/accounts/Vulpes_lagopus/", "unlock": "基础装配",
	},
	"A19": {
		"group": "mammals", "body_part": "hind", "name": "罗威纳重蹬后肢", "species": "罗威纳",
		"scientific": "Canis lupus familiaris", "art": CANINE_ART + "rottweiler.png",
		"title": "宽厚的大腿", "body": "罗威纳的大腿宽阔，肌肉发达。站立侧视时，可以顺着大腿看到膝、跗和后足的转折。",
		"note": "观察提示\n找出腿从哪里接进髋部。", "photo": "canine_rottweiler.jpg",
		"caption": "罗威纳 · 实拍", "source": "https://www.amrottclub.org/about-the-rottweiler/breed-standard/", "unlock": "基础装配",
	},
	"A20": {
		"group": "mammals", "body_part": "hind", "name": "阿拉斯加雪橇犬长毛后肢", "species": "阿拉斯加雪橇犬",
		"scientific": "Canis lupus familiaris", "art": CANINE_ART + "malamute.png",
		"title": "后腿外缘的长毛", "body": "阿拉斯加雪橇犬的双层被毛厚密。大腿后侧的毛比身体侧面的毛更长，侧影尤其容易看出。",
		"note": "观察提示\n沿大腿后缘看看长毛的方向。", "photo": "canine_malamute.jpg",
		"caption": "阿拉斯加雪橇犬 · 实拍", "source": "https://www.royalkennelclub.com/breed-standards/working/alaskan-malamute/", "unlock": "基础装配",
	},
	"A21": {
		"group": "mammals", "body_part": "tail", "name": "赤狐长扫尾", "species": "赤狐",
		"scientific": "Vulpes vulpes", "art": CANINE_ART + "red-fox.png",
		"title": "长尾与浅色尾尖", "body": "赤狐有蓬松的长尾，常可观察到浅色的尾尖。它和背毛的颜色可以形成明显区别。",
		"note": "观察提示\n从尾根一路找到尾尖。", "photo": "canine_red-fox.jpg",
		"caption": "赤狐 · 实拍", "source": "https://www.adfg.alaska.gov/index.cfm?adfg=redfox.main", "unlock": "基础装配",
	},
	"A22": {
		"group": "mammals", "body_part": "tail", "name": "柴犬高卷尾", "species": "柴犬",
		"scientific": "Canis lupus familiaris", "art": CANINE_ART + "shiba.png",
		"title": "向背部卷起的尾巴", "body": "柴犬的尾巴粗实，常以卷形或镰刀形举过背部。卷曲的松紧在不同个体间可以有差异。",
		"note": "观察提示\n观察尾根向上抬起后，尾尖朝哪里。", "photo": "canine_shiba.jpg",
		"caption": "柴犬 · 实拍", "source": "https://images.akc.org/pdf/breeds/standards/ShibaInu.pdf#page=1", "unlock": "基础装配",
	},
	"dog_torso": {"group": "mammals", "body_part": "torso", "reference_only": true,
		"display_id": "B00", "name": "犬型结构躯干", "species": "家犬", "scientific": "Canis lupus familiaris",
		"art": "res://assets/creatures/dog/base/frame_0/redrawn/torso.png", "photo": "domestic_dog.jpg",
		"title": "犬型结构基底", "body": "结构躯干提供犬型头颈、四肢和尾部的挂接位置。体表部件使用独立的装配槽。",
		"caption": "家犬 · 实拍"},
	"tiger_torso": {"group": "mammals", "body_part": "torso", "reference_only": true,
		"display_id": "T00", "name": "虎型结构躯干", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "torso.png", "photo": "forest_tiger_coat.jpg", "source": TIGER_SOURCE,
		"title": "虎型结构基底", "body": "森林适应超过 8 点时，实验室切换到整只原生虎。虎首、四肢、体表和长尾使用独立挂点。",
		"caption": "虎 · 实拍"},
	"T01": {"group": "mammals", "body_part": "head", "reference_only": true,
		"name": "原生虎首", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "head_upper.png", "photo": "forest_tiger_coat.jpg", "source": TIGER_SOURCE,
		"title": "虎的头部", "body": "观察虎的短圆耳、宽吻和面部条纹。", "caption": "虎 · 实拍"},
	"T02": {"group": "mammals", "body_part": "fore", "reference_only": true,
		"name": "原生虎前腿", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "fore.png", "photo": "forest_tiger_paw.jpg", "source": TIGER_SOURCE,
		"title": "虎的前腿与掌", "body": "前腿承托身体前部，宽掌参与行走和落地。", "caption": "虎掌 · 实拍"},
	"T03": {"group": "mammals", "body_part": "coat", "reference_only": true,
		"name": "原生虎体表", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "native_coat.png", "photo": "forest_tiger_coat.jpg", "source": TIGER_SOURCE,
		"title": "虎的原生条纹", "body": "深浅相间的条纹可在植被与阴影中打散轮廓。", "caption": "虎 · 实拍"},
	"T04": {"group": "mammals", "body_part": "hind", "reference_only": true,
		"name": "原生虎后腿", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "hind.png", "photo": "forest_tiger_coat.jpg", "source": TIGER_SOURCE,
		"title": "虎的后腿", "body": "观察行走时后腿的关节与脚掌落点。", "caption": "虎 · 实拍"},
	"T05": {"group": "mammals", "body_part": "tail", "reference_only": true,
		"name": "原生虎尾", "species": "虎", "scientific": "Panthera tigris",
		"art": TIGER_ART + "tail.png", "photo": "forest_tiger_coat.jpg", "source": TIGER_SOURCE,
		"title": "虎的尾部", "body": "观察长尾与体表相接处，以及末端的深浅环纹。", "caption": "虎 · 实拍"},
}

static func body_part(entry: Dictionary) -> String:
	return entry.get("body_part", entry.get("base_slot", ""))

static func parts_for_group(group: String) -> PackedStringArray:
	var parts := PackedStringArray()
	for part: String in BODY_PARTS:
		if not specimens_for(group, part).is_empty():
			parts.append(part)
	return parts

static func specimens_for(group: String, part: String) -> PackedStringArray:
	var ids := PackedStringArray()
	for id: String in ITEMS:
		var entry: Dictionary = ITEMS[id]
		if (group.is_empty() or entry["group"] == group) and (part.is_empty() or body_part(entry) == part):
			ids.append(id)
	return ids

static func base_id_for_slot(slot: String) -> String:
	for id: String in ITEMS:
		if ITEMS[id].get("base_slot") == slot:
			return id
	return ""

static func equipment_slot(id: String) -> String:
	var part: Dictionary = MODULES.get(id, {})
	if not part.is_empty():
		return part["slot"]
	var entry: Dictionary = ITEMS.get(id, {})
	return entry.get("base_slot", "")

static func part_art(entry: Dictionary) -> Texture2D:
	if entry.has("art"):
		var path: String = entry["art"]
		return load(path if path.begins_with("res://") else EXPANSION_ART + path)
	if not entry.has("icon"):
		return null
	var folder := BASE_ART if entry.has("base_slot") else ICONS
	return load(folder + entry["icon"])

static func skill_icon(module: Dictionary) -> Texture2D:
	if module.has("asset"):
		return load(EXPANSION_ART + module["asset"] + "/skill.png")
	return null

static func fit_voice(module: Dictionary) -> AudioStream:
	if module.has("reaction"):
		return load(EXPANSION_ART + module["asset"] + "/call.wav")
	return null

static func observation_photo(page: Dictionary) -> Texture2D:
	var file: String = page.get("photo", "")
	if file.is_empty() or not ResourceLoader.exists(PHOTOS + file):
		return null
	var original := load(PHOTOS + file) as Texture2D
	if not page.has("photo_region"):
		return original
	var region: Rect2 = page["photo_region"]
	var crop := AtlasTexture.new()
	crop.atlas = original
	crop.region = Rect2(region.position * original.get_size(), region.size * original.get_size())
	crop.filter_clip = true
	return crop

static func observation_credit(page: Dictionary) -> Dictionary:
	if page.has("photo_source"):
		return page
	return PHOTO_CREDITS.get(page.get("photo", ""), {})


