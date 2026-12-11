extends SceneTree

const Model := preload("res://content/habitat_adaptation.gd")
const Store := preload("res://save/adaptation_test_store.gd")
const Saves := preload("res://save/wetland_save.gd")
const Catalog := preload("res://content/wetland_codex_catalog.gd")

func _initialize() -> void:
	var result := _verify()
	quit(0 if result else 1)

func _verify() -> bool:
	var registry := Model.parts()
	for id: String in Catalog.ITEMS.keys() + Catalog.MODULES.keys() + Model.INTERNAL_PARTS.keys():
		if not _check(registry.has(id) and registry[id]["genes"] is Array, "every part has a gene list: " + id):
			return false
	for id: String in registry:
		var seen := {}
		for gene: Dictionary in registry[id]["genes"]:
			if not _check(not seen.has(gene["category"]) and gene["points"] is int
					and gene["points"] > 0 and not gene["basis"].is_empty(), "valid gene: " + id):
				return false
			seen[gene["category"]] = true
	for id: String in Catalog.ITEMS:
		var entry: Dictionary = Catalog.ITEMS[id]
		var pages: Array = entry.get("pages", [entry])
		for page: Dictionary in pages:
			if not _check(Catalog.observation_photo(page) != null and not Catalog.observation_credit(page).is_empty(),
					"real, attributed reference photo: " + id):
				return false
	var recipe := {"fore": Model.FOREST_CLAWS, "coat": Model.TIGER_COAT, "hind": Model.COUGAR_LEGS}
	var totals := Model.scores(recipe)
	if not _check(totals["forest"] == 9 and totals["desert"] == 5
			and Model.choose_torso({"forest": 8}, Model.TIGER) == Model.DOG
			and Model.choose_torso(totals, Model.DOG) == Model.TIGER, "strict 8/9 threshold and cross-category scoring"):
		return false
	var gear := {"coat": "A17", "hind": Model.COUGAR_LEGS, "head": "A04"}
	var mixed_totals := Model.scores(gear)
	if not _check(mixed_totals == {"forest": 4, "wetland": 10, "desert": 9, "cold": 13, "grassland": 15}
			and not Model.valid_equipment({"coat": "T03"}), "multi-axis ratings sum once per donor slot"):
		return false
	var duplicate := {"fore": "A01", "hind": "A01"}
	if not _check(Model.scores(duplicate) == Model.scores({"fore": "A01"}), "wrong-slot duplicate contributes no extra points"):
		return false
	for id: String in Catalog.ITEMS:
		var values := Model.part_scores(id)
		if not _check(values.values().count(0) <= 1, "catalog rating covers at least four habitats: " + id):
			return false
	for base: String in [Model.DOG, Model.TIGER]:
		var defaults := Model.resolved_parts({}, base)
		var mixed := Model.resolved_parts({"head": "A08", "fore": "A01", "coat": "B03", "hind": "A01"}, base)
		if not _check(defaults.size() == 6 and mixed["torso"] == base and mixed["head"] == "A08"
				and mixed["fore"] == "A01" and mixed["hind"] == defaults["hind"] and mixed["coat"] == defaults["coat"],
				"one real record per physical slot, with native fallback for legacy or wrong-slot equipment"):
			return false
		for id: String in defaults.values():
			if not _check(Model.part_scores(id)["forest"] == 0, "native forest baseline cannot trigger its own form: " + id):
				return false
		if not _check(Model.scores(recipe, base) == totals, "swapping the base keeps explicit equipment scores"):
			return false
	if not _check(Model.resolved_parts({}, Model.TIGER)["coat"] == "T03", "tiger resolves to its own native catalog records"):
		return false
	if not _check(Model.visible_parts(recipe.merged({"head": "A08", "tail": "A21"}), Model.TIGER)
			== {"torso": Model.TIGER, "head": "T01", "fore": "T02", "coat": "T03", "hind": "T04", "tail": "T05"},
			"wholly native tiger regardless of the contributing genes"):
		return false
	var rules := [
		{"id": "forest", "threshold": 8, "torso": Model.TIGER, "enabled": true},
		{"id": "wetland", "threshold": 10, "torso": "wetland_fixture", "enabled": true},
	]
	var tied := {"forest": 9, "wetland": 11}
	if not _check(Model.choose_torso(tied, "wetland_fixture", rules) == "wetland_fixture"
			and Model.choose_torso(tied, Model.DOG, rules) == Model.TIGER
			and Model.choose_torso({"forest": 8, "wetland": 11}, Model.TIGER, rules) == "wetland_fixture",
			"surplus ranking, retain current torso on ties, then fixed category order"):
		return false
	print("PASS model: strict 8/9, multi-category scores above three, whole native tiger, slot validation and tie breaks.")
	return _verify_slots(recipe)

func _verify_slots(recipe: Dictionary) -> bool:
	var run_name := "round3_%d" % Time.get_ticks_usec()
	var store := Store.new(run_name)
	var other := Store.new(run_name + "_other")
	var path := store.slot_path(1)
	var legacy := ConfigFile.new()
	legacy.set_value("loadout", "coat", "A02")
	legacy.set_value("loadout", "fore", "A01")
	legacy.set_value("trials", "dry_riverbed_completed", true)
	legacy.set_value("observations", "dry_riverbed", PackedStringArray(["A13"]))
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if not _check(Saves.write(path.get_base_dir().path_join(Saves.LEGACY_FILE), legacy), "seed legacy test file"):
		return false
	var before := store.snapshot(1)
	if not _check(before["torso"] == Model.DOG and before["equipment"]["coat"] == "A02"
			and not Saves.has_files(path), "read legacy without writing or changing its equipment"):
		return false
	var coat_only := {"coat": Model.TIGER_COAT}
	var forecast := store.preview(1, recipe)
	if not _check(store.preview(1, coat_only)["torso"] == Model.DOG and forecast["torso"] == Model.TIGER
			and forecast["missing_slots"].is_empty()
			and Model.missing_tiger_slots({"fore": "lynx_wide_paws"}) == PackedStringArray(["fore"])
			and store.commit(1, recipe), "coat independent; shipped and missing art differentiated; isolated commit"):
		return false
	store = Store.new(run_name)
	var committed := store.snapshot(1)
	var saved := Saves.load_config(path)
	if not _check(committed["torso"] == Model.TIGER and committed["species"] == "tiger"
			and committed["achievement"] == Store.PENDING and saved.get_value("trials", "dry_riverbed_completed")
			and Saves.trial_observations(saved, "dry_riverbed") == PackedStringArray(["A13"]),
			"reload torso, pending achievement and previous trial data"):
		return false
	if not _check(store.snapshot(2)["torso"] == Model.DOG and other.snapshot(1)["torso"] == Model.DOG
			and Store.new("..").slot_path(1).is_empty() and path.begins_with("user://adaptation_internal/"),
			"test slots and runs are isolated from the campaign"):
		return false
	if not _check(not store.commit(1, {"head": Model.TIGER_COAT})
			and DirAccess.make_dir_absolute(path + ".next") == OK, "reject invalid slot and simulate write failure"):
		return false
	var rejected := not store.commit(1, coat_only)
	DirAccess.remove_absolute(path + ".next")
	if not _check(rejected and store.snapshot(1) == committed, "write failure retains old equipment and achievement"):
		return false
	if not _check(store.acknowledge_achievement(1) and not store.acknowledge_achievement(1)
			and store.commit(1, coat_only) and store.snapshot(1)["torso"] == Model.DOG,
			"acknowledge once; removal returns to dog"):
		return false
	if not _check(store.preview(1, recipe)["delta"]["forest"] == 6 and store.commit(1, recipe)
			and store.preview(1, recipe)["transform"] == false and store.commit(1, recipe)
			and Store.new(run_name).snapshot(1)["achievement"] == Store.SHOWN
			and not store.acknowledge_achievement(1), "reinstall and confirm without awarding again"):
		return false
	print("PASS storage: old save, isolated slots, failed write, pending reload, acknowledgement and reinstall.")
	return true

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
	return condition
