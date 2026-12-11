extends "res://tests/battle_contact_acceptance.gd"

const SAMPLE_FRAMES := [-12, -4, 0, 4, 12, 24, 40, 54]
const FRAME_FOLDER := "res://build/creature-review/battle-force-frames/"

func _run() -> void:
	_check(DirAccess.make_dir_recursive_absolute(FRAME_FOLDER) == OK, "create comparison frames directory")
	for fixture: Dictionary in [
		{"id": "bite", "loadout": {}, "action": -1},
		{"id": "kick", "loadout": {}, "action": -3},
		{"id": "scratch", "loadout": {}, "action": -2},
		{"id": "beak", "loadout": {"head": "A07"}, "action": 0},
		{"id": "sweep", "loadout": {"tail": "A05"}, "action": 0},
	]:
		var trial := await _battle(Rules.DRY_RIVERBED, fixture["loadout"])
		trial._use_action(fixture["action"])
		await _record(trial, fixture["id"], trial._opponent_visual)
		await _wait_home(trial)
		await _close(trial)
	var blocked_trial := await _battle(Rules.DRY_RIVERBED, {})
	blocked_trial._use_action(0)
	await _wait_home(blocked_trial)
	blocked_trial._use_action(-2)
	await _record(blocked_trial, "block", blocked_trial._opponent_visual)
	await _wait_home(blocked_trial)
	await _close(blocked_trial)
	if not _failed:
		print("PASS same-camera comparison: five player moves + rightward full block, frames relative to first visible hit reaction.")
	quit(1 if _failed else 0)

func _record(trial: Trial, id: String, target: Visual) -> void:
	var history: Array[Image] = []
	var contact := -1
	for tick in 240:
		await RenderingServer.frame_post_draw
		if contact < 0 and target._reaction != null:
			contact = tick
			_check(history.size() >= absi(SAMPLE_FRAMES[0]), "enough lead frames " + id)
			if history.size() >= absi(SAMPLE_FRAMES[0]):
				for relative: int in SAMPLE_FRAMES:
					if relative < 0:
						_save_frame(history[history.size() + relative], id, relative)
			_check(trial._combat_numbers.get_child_count() > 0, "damage or block is visible on contact " + id)
		if contact < 0:
			history.append(_image())
			if history.size() > absi(SAMPLE_FRAMES[0]):
				history.pop_front()
			continue
		var offset := tick - contact
		if offset in SAMPLE_FRAMES:
			_save_frame(_image(), id, offset)
		if offset == SAMPLE_FRAMES.back():
			print("PASS captured ", id, ": ", SAMPLE_FRAMES, " ticks at 60 fps, contact tick ", contact)
			return
	_check(false, "visible comparison contact and tail: " + id)

func _image() -> Image:
	var frame := root.get_texture().get_image()
	frame.resize(512, 288, Image.INTERPOLATE_LANCZOS)
	return frame

func _save_frame(frame: Image, id: String, relative: int) -> void:
	_check(frame.save_png(FRAME_FOLDER + "%s_%+03d.png" % [id, relative]) == OK, "write frame " + id)
