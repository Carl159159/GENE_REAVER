extends RefCounted

const Adaptation := preload("res://content/habitat_adaptation.gd")
const Saves := preload("res://save/wetland_save.gd")
const ACHIEVEMENTS := "achievements"
const PENDING := "pending"
const SHOWN := "shown"

var _directory: String

func _init(run_name: String) -> void:
	if run_name.is_valid_identifier():
		_directory = "user://adaptation_internal".path_join(run_name)

func slot_path(slot: int) -> String:
	return Saves.slot_path(_directory, slot) if _valid_slot(slot) else ""

func snapshot(slot: int) -> Dictionary:
	if not _valid_slot(slot):
		return {}
	return _read(Saves.slot_config(_directory, slot))

func preview(slot: int, proposed: Dictionary) -> Dictionary:
	if not _valid_slot(slot) or not Adaptation.valid_equipment(proposed):
		return {}
	var before := snapshot(slot)
	var totals := Adaptation.scores(proposed, before["torso"])
	var delta := {}
	for category: String in totals:
		delta[category] = totals[category] - before["scores"][category]
	var target := Adaptation.choose_torso(totals, before["torso"])
	return {"scores": totals, "delta": delta, "torso": target, "transform": target != before["torso"],
		"missing_slots": Adaptation.missing_tiger_slots(proposed) if target == Adaptation.TIGER else PackedStringArray()}

# Only the isolated data harness can commit the simulated torso before art approval.
func commit(slot: int, proposed: Dictionary) -> bool:
	if not _valid_slot(slot) or not Adaptation.valid_equipment(proposed):
		return false
	var config := Saves.slot_config(_directory, slot)
	var before := _read(config)
	var equipment: Dictionary = before["equipment"].duplicate()
	for part_slot: String in Adaptation.SLOTS:
		equipment[part_slot] = proposed.get(part_slot, "")
	var target := Adaptation.choose_torso(Adaptation.scores(equipment, before["torso"]), before["torso"])
	if config == null:
		config = ConfigFile.new()
	elif config.has_section_key(Saves.SECTION, "torso") and before["equipment"] == equipment and before["torso"] == target:
		return true
	for part_slot: String in equipment:
		config.set_value(Saves.SECTION, part_slot, equipment[part_slot])
	config.set_value(Saves.SECTION, "torso", target)
	if target == Adaptation.TIGER and before["achievement"].is_empty():
		config.set_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, PENDING)
	if DirAccess.make_dir_recursive_absolute(_directory) != OK:
		return false
	return Saves.write(slot_path(slot), config)

func acknowledge_achievement(slot: int) -> bool:
	if not _valid_slot(slot):
		return false
	var config := Saves.slot_config(_directory, slot)
	if _read(config)["achievement"] != PENDING:
		return false
	config.set_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, SHOWN)
	return Saves.write(slot_path(slot), config)

func _valid_slot(slot: int) -> bool:
	return not _directory.is_empty() and slot >= 1 and slot <= Saves.SLOT_COUNT

func _read(config: ConfigFile) -> Dictionary:
	var equipment := {}
	var torso := Adaptation.DOG
	var achievement := ""
	for slot: String in Adaptation.SLOTS:
		equipment[slot] = config.get_value(Saves.SECTION, slot, "") if config != null else ""
	if config != null:
		torso = Adaptation.torso_id(config.get_value(Saves.SECTION, "torso", Adaptation.DOG))
		achievement = str(config.get_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, ""))
	return {"equipment": equipment, "torso": torso, "scores": Adaptation.scores(equipment, torso),
		"species": Adaptation.base_species(torso), "achievement": achievement}
