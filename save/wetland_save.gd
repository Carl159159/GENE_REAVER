extends RefCounted

const Trials := preload("res://battle/wetland_trial.gd")
const Adaptation := preload("res://content/habitat_adaptation.gd")
const ACHIEVEMENTS := "achievements"
const SLOT_COUNT := 3
const LEGACY_FILE := "wetland_lab.cfg"
const SECTION := "loadout"
const FIRST_OBSERVATIONS := {Trials.DRY_RIVERBED: "A13", Trials.SNOW_FOREST_TRAIL: "A14"}

static func slot_path(directory: String, slot: int) -> String:
	return directory.path_join("wetland_slot_%d.cfg" % slot)

static func load_config(path: String) -> ConfigFile:
	for candidate in [path, path + ".backup"]:
		var config := ConfigFile.new()
		if config.load(candidate) == OK and config.has_section(SECTION):
			return config
	return null

static func slot_config(directory: String, slot: int) -> ConfigFile:
	var path := slot_path(directory, slot)
	var config := load_config(path)
	if config == null and slot == 1 and not has_files(path):
		return load_config(directory.path_join(LEGACY_FILE))
	return config

static func has_files(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".backup")

static func write_loadout(path: String, loadout: Dictionary) -> bool:
	var config := load_config(path)
	if config == null:
		config = ConfigFile.new()
	for slot: String in loadout:
		config.set_value(SECTION, slot, loadout[slot])
	return write(path, config)

static func fitted_torso(config: ConfigFile) -> String:
	if config == null:
		return Adaptation.DOG
	var equipment := {}
	for slot: String in Adaptation.SLOTS:
		equipment[slot] = config.get_value(SECTION, slot, "")
	var stored := Adaptation.torso_id(config.get_value(SECTION, "torso", Adaptation.DOG))
	return Adaptation.choose_torso(Adaptation.scores(equipment, stored), stored)

static func forest_achievement_pending(config: ConfigFile) -> bool:
	return config != null and config.get_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, "") == "pending"

static func commit_mutation(path: String, loadout: Dictionary, torso: String) -> bool:
	var config := load_config(path)
	if config == null or not Adaptation.valid_equipment(loadout):
		return false
	var current := fitted_torso(config)
	if torso != Adaptation.choose_torso(Adaptation.scores(loadout, current), current):
		return false
	if torso == Adaptation.TIGER and not Adaptation.TORSOS[torso]["ready"]:
		return false
	for slot: String in Adaptation.SLOTS:
		config.set_value(SECTION, slot, loadout.get(slot, ""))
	config.set_value(SECTION, "torso", torso)
	if torso == Adaptation.TIGER and not config.has_section_key(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT):
		config.set_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, "pending")
	return write(path, config)

static func acknowledge_forest_achievement(path: String) -> bool:
	var config := load_config(path)
	if not forest_achievement_pending(config):
		return false
	config.set_value(ACHIEVEMENTS, Adaptation.FOREST_ACHIEVEMENT, "shown")
	return write(path, config)

static func observations(path: String) -> PackedStringArray:
	var config := load_config(path)
	var learned := PackedStringArray()
	for trial_id in [Trials.DRY_RIVERBED, Trials.SNOW_FOREST_TRAIL, Trials.REED_SHOAL]:
		for id in trial_observations(config, trial_id):
			if id not in learned:
				learned.append(id)
	return learned

static func trial_observations(config: ConfigFile, trial_id: String) -> PackedStringArray:
	if config != null:
		var stored: Variant = config.get_value("observations", trial_id, PackedStringArray())
		if stored is PackedStringArray:
			return stored
	return PackedStringArray()

static func trial_completed(config: ConfigFile, trial_id: String) -> bool:
	return config != null and config.get_value("trials", trial_id + "_completed", false) == true

static func record_trial(path: String, observed: PackedStringArray, trial_id := Trials.REED_SHOAL) -> bool:
	var config := load_config(path)
	if config == null:
		return false
	var learned := trial_observations(config, trial_id)
	var first: String = FIRST_OBSERVATIONS.get(trial_id, "")
	if not first.is_empty() and first not in learned:
		learned.append(first)
	for id in observed:
		if id not in learned:
			learned.append(id)
	config.set_value("observations", trial_id, learned)
	config.set_value("trials", trial_id + "_completed", true)
	return write(path, config)

static func write(path: String, config: ConfigFile) -> bool:
	var target := ProjectSettings.globalize_path(path)
	var temp := target + ".next"
	var backup := target + ".backup"
	if config.save(temp) != OK:
		return false
	var previous := ConfigFile.new()
	if FileAccess.file_exists(target):
		if previous.load(target) == OK and previous.has_section(SECTION):
			if DirAccess.rename_absolute(target, backup) != OK:
				return false
		elif DirAccess.remove_absolute(target) != OK:
			return false
	if DirAccess.rename_absolute(temp, target) == OK:
		return true
	if FileAccess.file_exists(backup):
		DirAccess.copy_absolute(backup, target)
	return false
