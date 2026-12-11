extends RefCounted

const Catalog = preload("res://content/field_catalog.gd")
const VERSION := 1

var path := "user://field_profile.json"
var state: Dictionary = {}
var unlock_for_testing := bool(ProjectSettings.get_setting("playtest/unlock_all_genes", false))

func _init(file_path := "user://field_profile.json") -> void:
	path = file_path

func load_profile() -> bool:
	for candidate in [path, path + ".backup"]:
		if not FileAccess.file_exists(candidate):
			continue
		var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if value is Dictionary and value.get("version") == VERSION:
			state = _normalize(value)
			return true
	return false

func begin_profile() -> bool:
	return _commit({
		"version": VERSION,
		"unlocked": Catalog.START_UNLOCKED.duplicate(),
		"equipped": Catalog.START_EQUIPPED.duplicate(),
		"completed": [],
		"pending": {},
		"last_observations": [],
	})

func stage_open(id: String) -> bool:
	return id == "forest" or (id == "snow" and "forest" in state.get("completed", []))

func is_unlocked(id: String) -> bool:
	return Catalog.MODULES.has(id) and (unlock_for_testing or id in state.get("unlocked", []))

func observe(id: String) -> bool:
	if id not in ["leaf", "grip"] or state.is_empty():
		return false
	if id in state["unlocked"]:
		return true
	var next := state.duplicate(true)
	next["unlocked"].append(id)
	return _commit(next)

func equip(id: String, slot: String) -> bool:
	if slot not in Catalog.SLOTS or state.is_empty():
		return false
	if id != "" and (not is_unlocked(id) or Catalog.MODULES[id]["slot"] != slot):
		return false
	var next := state.duplicate(true)
	next["equipped"][slot] = id
	return _commit(next)

func record_win(stage: String, used: Array[String]) -> bool:
	if not stage_open(stage):
		return false
	if not state["pending"].is_empty():
		return state["pending"]["stage"] == stage
	var next := state.duplicate(true)
	next["pending"] = {"stage": stage, "used": used.duplicate()}
	return _commit(next)

func claim_win() -> bool:
	if state["pending"].is_empty():
		return true
	var next := state.duplicate(true)
	var result: Dictionary = next["pending"]
	var stage: String = result["stage"]
	if stage not in next["completed"]:
		next["completed"].append(stage)
		for id in Catalog.STAGES[stage]["reward"]:
			if id not in next["unlocked"]:
				next["unlocked"].append(id)
	next["last_observations"] = result["used"]
	next["pending"] = {}
	return _commit(next)

func _normalize(raw: Dictionary) -> Dictionary:
	var unlocked := _known_ids(raw.get("unlocked"), Catalog.MODULES)
	var completed := _known_ids(raw.get("completed"), Catalog.STAGES)
	for id in Catalog.START_UNLOCKED:
		if id not in unlocked:
			unlocked.append(id)
	if "forest" in completed:
		for id in Catalog.STAGES["forest"]["reward"]:
			if id not in unlocked:
				unlocked.append(id)
	var equipped: Dictionary = Catalog.START_EQUIPPED.duplicate()
	var current: Variant = raw.get("equipped")
	if current is Dictionary:
		for slot in Catalog.SLOTS:
			var id: Variant = current.get(slot)
			if id == "" or (id is String and Catalog.MODULES.has(id) and Catalog.MODULES[id]["slot"] == slot
					and (unlock_for_testing or id in unlocked)):
				equipped[slot] = id
	var pending: Dictionary = {}
	var result: Variant = raw.get("pending")
	if result is Dictionary and result.get("stage") in Catalog.STAGES:
		pending = {"stage": result["stage"], "used": _known_ids(result.get("used"), Catalog.MODULES)}
	return {
		"version": VERSION, "unlocked": unlocked, "equipped": equipped,
		"completed": completed, "pending": pending,
		"last_observations": _known_ids(raw.get("last_observations"), Catalog.MODULES),
	}

func _known_ids(values: Variant, known: Dictionary) -> Array:
	var result := []
	if values is Array:
		for id in values:
			if id is String and id in known and id not in result:
				result.append(id)
	return result

func _commit(next: Dictionary) -> bool:
	var absolute := ProjectSettings.globalize_path(path)
	var temp := absolute + ".next"
	var backup := absolute + ".backup"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(next))
	file.flush()
	var written := file.get_error() == OK
	file.close()
	if not written:
		return false
	if FileAccess.file_exists(absolute):
		if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup) != OK:
			return false
		if DirAccess.rename_absolute(absolute, backup) != OK:
			return false
	if DirAccess.rename_absolute(temp, absolute) != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(backup, absolute)
		return false
	state = next
	return true
