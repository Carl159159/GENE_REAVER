extends "res://tests/battle_feedback_acceptance.gd"

const Sequence := preload("res://app/battle_contact_sequence.gd")
const Motions := preload("res://assets/creatures/dog/base/frame_0/wetland_module_attacks.gd")
const Typography := preload("res://app/ui_typography.gd")

func _run() -> void:
	await _scratch()
	await _beak_and_tail()
	await _original_sequences()
	quit(1 if _failed else 0)

func _battle(stage: String, loadout: Dictionary) -> Trial:
	var trial := Trial.new()
	trial.trial_id = stage
	trial.testing = true
	trial.loadout = loadout
	root.add_child(trial)
	await process_frame
	trial._begin_trial()
	return trial

func _scratch() -> void:
	var trial := await _battle(Rules.DRY_RIVERBED, {"head": "A08", "tail": "A12"})
	trial._use_action(-2)
	await _contact(trial, &"canine_scratch", true, &"scratch", 11, 0, "battle-r4-player-scratch")
	await _wait_home(trial)
	await _close(trial)

	trial = await _battle(Rules.SNOW_FOREST_TRAIL, {"coat": "A02"})
	trial._use_action(trial.state.hand.find("A02"))
	await _contact(trial, &"canine_scratch", false, &"scratch", 0, 11, "battle-r4-blocked-scratch")
	await _wait_home(trial)
	await _close(trial)
	if not _failed:
		print("PASS scratch: right-facing canine contact and mirrored left-facing full block.")

func _beak_and_tail() -> void:
	var trial := await _battle(Rules.REED_SHOAL, {"head": "A07", "tail": "A05"})
	_check(trial.state.hand[0] == "A07" and trial.state.hand[1] == "A05", "A07 and A05 are actual usable skill IDs")
	_check(Rules.skill("A05")["name"] == "摆尾回旋", "A05 is the beaver rudder-tail sweep")
	trial._use_action(trial.state.hand.find("A07"))
	await _contact(trial, &"beak_peck", true, Motions.HERON, 16, 0, "battle-r4-player-beak")
	await _contact(trial, &"beak_peck", false, &"", 8, 0, "battle-r4-enemy-peck")
	await _wait_home(trial)

	trial._use_action(-1)
	await _contact(trial, &"beak_peck", true, Motions.HERON, 8, 0)
	await _contact(trial, &"beak_peck", false, &"", 18, 0)
	await _wait_home(trial)

	# Use an isolated fixture so the random redraw after A07 cannot remove A05 from the hand.
	await _close(trial)
	trial = await _battle(Rules.REED_SHOAL, {"tail": "A05", "coat": "A02"})
	trial._use_action(trial.state.hand.find("A05"))
	await _contact(trial, &"rudder_sweep", true, Motions.TAIL, 12, 0, "battle-r4-rudder-sweep")
	await _contact(trial, &"beak_peck", false, &"", 2, 6, "battle-r4-partial-peck")
	await _wait_home(trial)
	await _capture("battle-force-rudder-recovered")
	await _close(trial)
	if not _failed:
		print("PASS beak and tail: A07, heron basic bite, enemy peck and heavy thrust, A05 sweep and partial block.")

func _original_sequences() -> void:
	var trial := await _battle(Rules.DRY_RIVERBED, {})
	trial._use_action(-1)
	if await _until(func() -> bool: return _original(trial, Trial.BiteImpact) != null, "original bite pre-contact"):
		_check(trial._opponent_visual._reaction == null, "original bite starts before the contact frame")
		await _until(func() -> bool: return trial._opponent_visual._reaction != null, "bite contact reaction")
		_check(_original(trial, Trial.BiteImpact) != null and _first_sequence(trial, &"", 1.0) == null,
			"original bite still plays on its old path")
	await _wait_home(trial)
	await _close(trial)

	trial = await _battle(Rules.DRY_RIVERBED, {})
	trial._use_action(-3)
	if await _until(func() -> bool: return _original(trial, Trial.KickImpact) != null, "original kick pre-contact"):
		_check(trial._opponent_visual._reaction == null, "original kick starts before the contact frame")
		await _until(func() -> bool: return trial._opponent_visual._reaction != null, "kick contact reaction")
		_check(_original(trial, Trial.KickImpact) != null and _first_sequence(trial, &"", 1.0) == null,
			"original kick still plays on its old path")
	await _wait_home(trial)
	await _close(trial)
	if not _failed:
		print("PASS original bite and normal kick: timeline, contact feedback, return and cleanup.")

func _contact(trial: Trial, kind: StringName, player: bool, motion: StringName,
		damage: int, blocked: int, screenshot := "") -> void:
	var direction := 1.0 if player else -1.0
	var target := trial._opponent_visual if player else trial._actor_visual
	if not await _until(func() -> bool:
		return _first_sequence(trial, kind, direction) != null, "anticipation sprite: " + kind):
		return
	var effect := _first_sequence(trial, kind, direction)
	_check(not effect.landed and effect.frame < Sequence.CONTACT_FRAME and target._reaction == null,
		"anticipation appears before hit feedback: " + kind)
	if not await _until(func() -> bool: return effect.landed, "contact sprite lands: " + kind):
		return
	var marker: Vector2
	if player:
		marker = trial._rig.strike_marker(motion)
	elif trial._enemy_canine != null:
		marker = trial._enemy_canine.strike_marker(motion)
	else:
		marker = trial._wader.strike_marker()
	_check(effect.global_position.distance_to(marker) < 2.5, "sprite begins at the actual limb or beak marker: " + kind)
	_check(effect.flip_h == not player and _world_depth(effect) > Trial.ACTION_DEPTH and effect.get_parent() == trial._impact_fx,
		"correct contact orientation and depth: " + kind)
	_check(effect.frame in [Sequence.CONTACT_FRAME, Sequence.CONTACT_FRAME + 1]
		and target._reaction != null and effect.damage == damage and effect.blocked == blocked,
		"reaction and effect start together with the resolved hit and block: " + kind)
	_check((effect.material is ShaderMaterial) == (damage == 0 and blocked > 0), "only full blocks use the cool compact variant")
	await _frames(4)
	_check(effect.frame >= Sequence.CONTACT_FRAME + 2, "contact sheet advances at runtime: " + kind)
	if damage > 0:
		var digits := _damage_digits(trial, str(damage))
		_check(digits != null and digits.get_theme_font("font") == Typography.DAMAGE, "original white damage font is readable")
	if blocked > 0:
		_check(_has_label(trial._combat_numbers, "挡 %d" % blocked), "blocked contact retains its amount")
	if not screenshot.is_empty():
		await _capture(screenshot.replace("battle-r4-", "battle-force-"))

func _first_sequence(trial: Trial, kind: StringName, direction: float) -> Sequence:
	for child in trial._impact_fx.get_children():
		if child is Sequence and (kind.is_empty() or (child.kind == kind and child.direction == direction)):
			return child
	return null

func _original(trial: Trial, script: Script) -> Node:
	for child in trial._impact_fx.get_children():
		if child.get_script() == script:
			return child
	return null

func _wait_home(trial: Trial) -> void:
	await _until(func() -> bool: return not trial._busy, "both turns finish")
	_check_home(trial)
	await _until(func() -> bool: return trial._impact_fx.get_child_count() == 0, "impact sprites expire after recovery")
