extends RefCounted

const Catalog := preload("res://content/wetland_codex_catalog.gd")
const TigerArt := preload("res://assets/creatures/tiger/tiger_assembly.gd")
const SLOTS := ["head", "fore", "coat", "hind", "tail"]
const DOG := "dog_torso"
const TIGER := "tiger_torso"
const FOREST_CLAWS := "forest_ambush_claws"
const TIGER_COAT := "tiger_striped_coat"
const COUGAR_LEGS := "cougar_hindlegs"
const FOREST_ACHIEVEMENT := "forest_sovereign"
const FOREST_LIMIT := 8
const FOREST_MINIMUM := FOREST_LIMIT + 1
const CATEGORIES := [
	{"id": "forest", "name": "森林", "threshold": FOREST_MINIMUM, "torso": TIGER, "enabled": true},
	{"id": "wetland", "name": "湿地", "threshold": 8, "torso": "", "enabled": false},
	{"id": "desert", "name": "荒漠", "threshold": 8, "torso": "", "enabled": false},
	{"id": "cold", "name": "寒地", "threshold": 8, "torso": "", "enabled": false},
	{"id": "grassland", "name": "荒原", "threshold": 8, "torso": "", "enabled": false},
]
const INTERNAL_PARTS := {
	FOREST_CLAWS: {"slot": "fore", "name": "林地伏击宽爪"},
	TIGER_COAT: {"slot": "coat", "name": "虎纹短毛"},
	COUGAR_LEGS: {"slot": "hind", "name": "美洲狮强劲后腿"},
	"lynx_wide_paws": {"slot": "fore", "name": "猞猁宽掌"},
	"fennec_furred_paws": {"slot": "fore", "name": "耳廓狐覆毛足"},
}
const GENES := {
	FOREST_CLAWS: [{"category": "forest", "points": 3, "basis": "虎掌与植被伏击", "source": "https://animals.sandiegozoo.org/animals/tiger"}],
	TIGER_COAT: [{"category": "forest", "points": 3, "basis": "条纹在植被阴影中打散轮廓", "source": "https://animals.sandiegozoo.org/animals/tiger"}],
	COUGAR_LEGS: [
		{"category": "forest", "points": 3, "basis": "强健后肢支持跳跃", "source": "https://animals.sandiegozoo.org/animals/mountain-lion-puma-cougar"},
		{"category": "desert", "points": 1, "basis": "也活动于索诺兰沙漠岩地", "source": "https://www.nps.gov/orpi/learn/nature/canids-and-felids.htm"},
	],
	"A01": [{"category": "wetland", "points": 3, "basis": "趾间蹼膜推水", "source": "https://www.fws.gov/sites/default/files/documents/2024-04/2117.pdf#page=46"}],
	"A03": [{"category": "wetland", "points": 3, "basis": "长腿便于在浅水中涉行", "source": "https://www.allaboutbirds.org/guide/Great_blue_heron/id"}],
	"A04": [{"category": "wetland", "points": 2, "basis": "触须感知水下猎物", "source": "https://nationalzoo.si.edu/animals/north-american-river-otter"}],
	"A05": [{"category": "wetland", "points": 3, "basis": "扁尾辅助游泳转向", "source": "https://nationalzoo.si.edu/animals/beaver"}],
	"A06": [{"category": "wetland", "points": 2, "basis": "后足蹼膜用于划水", "source": "https://animaldiversity.org/accounts/Lithobates_catesbeianus/"}],
	"A07": [{"category": "wetland", "points": 2, "basis": "长喙便于捕捉浅水鱼类", "source": "https://www.allaboutbirds.org/guide/Great_Blue_Heron/lifehistory"}],
	"A08": [{"category": "wetland", "points": 2, "basis": "靠上的眼与鼻孔便于贴水观察和呼吸", "source": "https://tpwd.texas.gov/huntwild/wild/species/reptiles/alligator/"}],
	"A15": [{"category": "cold", "points": 2, "basis": "宽掌便于通过深雪", "source": "https://www.fws.gov/sites/default/files/documents/2025-01/wolverine-cpb-user-guide_idaho_v1_508.pdf#page=9"}],
	"A17": [
		{"category": "grassland", "points": 5, "basis": "斑驳体表用于开阔草原的群猎演示", "source": "https://animals.sandiegozoo.org/animals/painted-dog-african-hunting-dog"},
		{"category": "forest", "points": 1, "basis": "也能生活在较密的灌丛与林地", "source": "https://animals.sandiegozoo.org/animals/painted-dog-african-hunting-dog"},
	],
	"A18": [{"category": "cold", "points": 3, "basis": "稠密冬毛与雪地伪装", "source": "https://newsrelease.adfg.alaska.gov/index.cfm?adfg=tundra.ecology"}],
	"A20": [{"category": "cold", "points": 1, "basis": "宽足在积雪上分散重量", "source": "https://www.akc.org/expert-advice/dog-breeds/northern-breeds-rock-cold-weather/"}],
	"lynx_wide_paws": [
		{"category": "cold", "points": 3, "basis": "宽脚掌有助于在雪地移动", "source": "https://www.fws.gov/species/canada-lynx-lynx-canadensis"},
		{"category": "forest", "points": 1, "basis": "适应积雪林地", "source": "https://www.fws.gov/species/canada-lynx-lynx-canadensis"},
	],
	"fennec_furred_paws": [{"category": "desert", "points": 3, "basis": "脚底覆毛保护脚垫", "source": "https://animals.sandiegozoo.org/animals/fennec-fox"}],
}
# Game ratings in CATEGORIES order: forest, wetland, desert, cold, grassland.
# Each row rates the named part, independent of the species' overall habitat.
const RATINGS := {
	"A01": [1, 4, 1, 2, 2], "A02": [1, 4, 2, 2, 2],
	"A03": [1, 5, 1, 2, 3], "A04": [1, 5, 1, 3, 2],
	"A05": [1, 5, 1, 2, 2], "A06": [1, 5, 1, 1, 3],
	"A07": [1, 4, 1, 2, 3], "A08": [1, 5, 2, 1, 2],
	"A09": [1, 4, 1, 2, 1], "A10": [1, 2, 3, 1, 5],
	"A11": [1, 4, 1, 2, 1], "A12": [2, 2, 3, 1, 3],
	"A13": [1, 1, 4, 1, 5], "A14": [2, 2, 1, 4, 3],
	"A15": [2, 2, 1, 5, 2], "A16": [1, 1, 4, 3, 5],
	"A17": [1, 1, 3, 1, 5], "A18": [1, 2, 1, 5, 2],
	"A19": [1, 2, 2, 3, 4], "A20": [1, 2, 1, 5, 4],
	"A21": [1, 2, 3, 4, 4], "A22": [1, 2, 2, 3, 2],
	FOREST_CLAWS: [3, 2, 1, 2, 2],
	TIGER_COAT: [3, 2, 2, 3, 2],
	COUGAR_LEGS: [3, 2, 2, 3, 5],
	"B01": [0, 1, 1, 2, 2], "B02": [0, 1, 1, 2, 3],
	"B03": [0, 1, 1, 3, 2], "B04": [0, 1, 2, 2, 3], "B05": [0, 1, 1, 2, 2],
	"T01": [0, 2, 1, 2, 2], "T02": [0, 2, 1, 2, 3],
	"T03": [0, 2, 1, 3, 2], "T04": [0, 2, 2, 2, 3], "T05": [0, 2, 1, 2, 3],
	DOG: [0, 1, 1, 2, 2], TIGER: [0, 2, 1, 2, 2],
}
const TORSOS := {
	DOG: {
		"species": "canine", "genes": [],
		"mounts": {"neck": Vector2(78, -166), "pelvis": Vector2(-93, -116),
			"fore_near": Vector2(48, -122), "fore_far": Vector2(82, -112),
			"hind_near": Vector2(-103, -118), "hind_far": Vector2(-63, -112), "tail": Vector2(-113, -143)},
		"art": "res://assets/creatures/dog/base/frame_0/redrawn/torso.png",
		"torso_bounds": Rect2(-129, -204, 244, 130), "frame_bounds": Rect2(),
		"native_parts": {"head": "B01", "fore": "B02", "coat": "B03", "hind": "B04", "tail": "B05"},
		"variants": {}, "ready": true,
	},
	TIGER: {
		"species": "tiger", "genes": [], "mounts": TigerArt.MOUNTS, "art": TigerArt.ART + "torso.png",
		"torso_bounds": Rect2(-155, -239, 310, 145), "frame_bounds": Rect2(-321, -315, 639, 347),
		"native_parts": {"head": "T01", "fore": "T02", "coat": "T03", "hind": "T04", "tail": "T05"},
		"variants": TigerArt.MODULES, "ready": true,
	},
}

static func parts() -> Dictionary:
	var registry := {}
	for id: String in Catalog.ITEMS:
		var entry: Dictionary = Catalog.ITEMS[id]
		registry[id] = {"slot": Catalog.equipment_slot(id), "name": entry["name"],
			"genes": _genes(id).duplicate(true)}
	for id: String in INTERNAL_PARTS:
		registry[id] = INTERNAL_PARTS[id].duplicate()
		registry[id]["genes"] = GENES.get(id, []).duplicate(true)
	return registry

static func valid_equipment(equipment: Dictionary) -> bool:
	for slot: String in SLOTS:
		var id: Variant = equipment.get(slot, "")
		if not id is String or (not id.is_empty() and _equipment_slot(id) != slot):
			return false
	return true

static func resolved_parts(equipment: Dictionary, torso := DOG) -> Dictionary:
	var base := torso_id(torso)
	var fitted := {"torso": base}
	for slot: String in SLOTS:
		var id: Variant = equipment.get(slot, "")
		if not id is String or _equipment_slot(id) != slot or id == Catalog.base_id_for_slot(slot):
			id = native_part_id(base, slot)
		fitted[slot] = id
	return fitted

static func native_part_id(torso: String, slot: String) -> String:
	return TORSOS[torso_id(torso)]["native_parts"].get(slot, "")

static func visible_parts(equipment: Dictionary, torso: String) -> Dictionary:
	return resolved_parts({} if torso == TIGER else equipment, torso)

static func scores(equipment: Dictionary, _torso := DOG) -> Dictionary:
	var totals := part_scores("")
	for id: String in resolved_parts(equipment, DOG).values():
		for gene: Dictionary in _genes(id):
			totals[gene["category"]] += gene["points"]
	return totals

static func part_scores(id: String) -> Dictionary:
	var values := {}
	for category: Dictionary in CATEGORIES:
		values[category["id"]] = 0
	for gene: Dictionary in _genes(id):
		values[gene["category"]] += gene["points"]
	return values

static func _genes(id: String) -> Array:
	if not RATINGS.has(id):
		return GENES.get(id, [])
	var result: Array = []
	for index in CATEGORIES.size():
		var points: int = RATINGS[id][index]
		if points == 0:
			continue
		var category: String = CATEGORIES[index]["id"]
		var gene := {"category": category, "points": points, "basis": "游戏部件适应评分"}
		for reference: Dictionary in GENES.get(id, []):
			if reference["category"] == category:
				gene = reference.duplicate()
				gene["points"] = points
				break
		result.append(gene)
	return result

static func _equipment_slot(id: String) -> String:
	return INTERNAL_PARTS[id]["slot"] if INTERNAL_PARTS.has(id) else Catalog.equipment_slot(id)

static func torso_id(stored: Variant) -> String:
	return stored if stored is String and TORSOS.has(stored) else DOG

static func base_species(torso: String) -> String:
	return TORSOS[torso_id(torso)]["species"]

static func choose_torso(totals: Dictionary, current: String, categories: Array = CATEGORIES) -> String:
	var best := DOG
	var best_surplus := -1
	for category: Dictionary in categories:
		var surplus: int = totals.get(category["id"], 0) - category["threshold"]
		if category["enabled"] and surplus >= 0 and (surplus > best_surplus
				or (surplus == best_surplus and category["torso"] == current)):
			best = category["torso"]
			best_surplus = surplus
	return best

static func missing_tiger_slots(equipment: Dictionary) -> PackedStringArray:
	var missing := PackedStringArray()
	for slot: String in SLOTS:
		var id: String = equipment.get(slot, "")
		if id == Catalog.base_id_for_slot(slot):
			id = ""
		if not TigerArt.has_slot_art(slot, id):
			missing.append(slot)
	return missing
