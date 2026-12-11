extends SceneTree

const Trial := preload("res://app/wetland_trial_view.gd")
const Rules := preload("res://battle/wetland_trial.gd")
const Visual := preload("res://app/battle_combatant_visual.gd")
const Mixed := {"head": "A08", "fore": "A15", "coat": "A02", "hind": "A19", "tail": "A12"}
const Evidence := "res://build/creature-review/"
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await _dry_riverbed()
	await _snow_forest()
	await _reed_shoal()
	quit(1 if _failed else 0)

func _open(stage: String) -> Trial:
	var trial := Trial.new()
	trial.trial_id = stage
	trial.testing = true
	trial.loadout = Mixed.duplicate()
	root.add_child(trial)
	await process_frame
	trial._begin_trial()
	return trial

func _dry_riverbed() -> void:
	var trial := await _open(Rules.DRY_RIVERBED)
	var kick_card := trial.state.hand.find("A19")
	var target := trial._opponent_visual
	_check(kick_card >= 0, "mixed loadout has the requested heavy kick")
	trial._use_action(kick_card)
	await _until(func() -> bool: return trial._actor_visual.z_index == Trial.ACTION_DEPTH, "player takes foreground")
	_check(target._reaction == null and trial._enemy_bar.value == Rules.ENEMY_HEALTH[Rules.DRY_RIVERBED],
		"windup leaves pose and HP intact until contact")
	if await _until(func() -> bool: return target._reaction != null, "player kick contact"):
		await _frames(3)
		_check_contact(trial, true)
		_check(target.rotation > 0.0 and target.position.x > 0.0 and target.modulate.r > 1.0,
			"direct hit flashes warm and recoils in the attack direction")
		_check(_damage_digits(trial, "10") != null, "original kick shows readable 10 damage")
		_check(trial._impact_fx.get_child_count() > 0 and trial._impact_fx.get_child(0) is Trial.KickImpact,
			"original kick effect stays on the approved time line above both rigs")
		await _capture("battle-r3-player-kick")
	await _until(func() -> bool: return not trial._busy, "dry turn completes")
	_check_home(trial)
	_check(trial.state.enemy_shield == 12 and target.modulate == Visual.GUARDED and target._reaction == null,
		"raised shield keeps a steady tint without a new hit reaction")
	await _capture("battle-r3-guard-held")
	trial._use_action(-1)
	if await _until(func() -> bool: return target._reaction != null, "bite is blocked"):
		await _frames(3)
		_check(target.scale.y < 1.0 and is_zero_approx(target.rotation) and target.modulate.b > 1.0,
			"complete block contracts and flashes cool")
		_check(trial._enemy_bar.value == 40 and _damage_digits(trial, "8") == null
			and _has_label(trial._combat_numbers, "挡 8"), "full block shows only its block amount and spends no HP")
		_check(trial._impact_audio._strike.stream == trial._impact_audio.GUARD_CUE, "full block uses the existing guard cue")
		await _capture("battle-r3-full-block")
	await _until(func() -> bool: return not trial._busy, "counterattack completes")
	_check_home(trial)
	_check(trial.state.enemy_shield == 0 and target.modulate == Color.WHITE, "spent shield clears its persistent tint")
	await _capture("battle-r3-dry-home")
	await _close(trial)
	if not _failed:
		print("PASS dry riverbed: player kick foreground, original effect and digits, guard tint, full block, counterattack and home.")

func _snow_forest() -> void:
	var trial := await _open(Rules.SNOW_FOREST_TRAIL)
	trial._use_action(trial.state.hand.find("A02"))
	await _until(func() -> bool: return not trial._busy, "player shield absorbs wolf scratch")
	_check_home(trial)
	_check(trial.state.hp == Rules.MAX_HP, "player shield absorbed the first enemy attack")
	trial._use_action(-1)
	if await _until(func() -> bool: return trial._actor_visual._reaction != null, "enemy spring kick lands"):
		await _frames(3)
		_check_contact(trial, false)
		_check(trial._actor_visual.rotation < 0.0 and trial._actor_visual.position.x < 0.0,
			"enemy impact sends defender the opposite direction")
		_check(_damage_digits(trial, "12") != null and trial._enemy_canine._spring_legs[1].z_index == 4,
			"enemy kick displays 12 and preserves the raised near spring foot")
		await _capture("battle-r3-enemy-spring")
	await _until(func() -> bool: return not trial._busy, "wolf returns after counterattack")
	_check_home(trial)
	_check(trial.state.enemy_shield == 4 and trial._opponent_visual.modulate == Visual.GUARDED,
		"wolf spring kick retains its shield after landing")
	await _capture("battle-r3-snow-home")
	trial._use_action(-1)
	if await _until(func() -> bool: return trial._opponent_visual._reaction != null, "partial hit through wolf shield"):
		await _frames(3)
		_check(_has_label(trial._combat_numbers, "挡 4") and _damage_digits(trial, "4") != null
			and trial._opponent_visual.rotation > 0.0, "partial block still plays a reduced hurt reaction with both numbers")
		await _capture("battle-r3-partial-block")
		trial._restart()
		await _frames(45)
		_check_home(trial)
		_check(trial.state.round_number == 1 and trial.state.hp == Rules.MAX_HP and not trial._busy
			and trial._impact_fx.get_child_count() == 0 and trial._combat_numbers.get_child_count() == 0
			and not trial._impact_audio._strike.playing and not trial._impact_audio._follow_up.playing,
			"interrupt after contact leaves no stale round, effects, numbers or audio")
		await _capture("battle-r3-interrupt-reset")
	trial._use_action(-1)
	await _until(func() -> bool: return not trial._busy, "same scene accepts a new turn after interruption")
	_check_home(trial)
	await _close(trial)
	if not _failed:
		print("PASS snow forest: enemy spring foreground and home, partial block, shield persistence and interruption with reuse.")

func _reed_shoal() -> void:
	var trial := await _open(Rules.REED_SHOAL)
	trial._use_action(-1)
	if await _until(func() -> bool: return trial._actor_visual._reaction != null, "wader peck contact"):
		await _frames(3)
		_check_layers(trial, false)
		_check(trial._actor_visual.rotation < 0.0 and _damage_digits(trial, "8") != null,
			"wader contact drives the same defender reaction path")
		await _capture("battle-r3-reed-counter")
	await _until(func() -> bool: return not trial._busy, "wader lands")
	_check_home(trial)
	trial._use_action(-1)
	await _until(func() -> bool: return trial._actor_visual.z_index == Trial.ACTION_DEPTH, "reed attack starts before scene exit")
	await _close(trial)
	if not _failed:
		print("PASS reed shoal: wader counterattack, home and scene exit during windup.")

func _check_contact(trial: Trial, player: bool) -> void:
	_check_layers(trial, player)
	var player_bounds := _sprite_bounds(trial._actor_visual, trial._stage)
	var enemy_bounds := _sprite_bounds(trial._opponent_visual, trial._stage)
	_check(player_bounds.intersects(enemy_bounds), "actual sprite envelopes overlap at the captured contact frame")

func _check_layers(trial: Trial, player: bool) -> void:
	var attacker := trial._actor_visual if player else trial._opponent_visual
	var target := trial._opponent_visual if player else trial._actor_visual
	var front := _parts(attacker)
	var back := _parts(target)
	_check(front.size() >= 7 and back.size() >= 7, "check every rendered sprite on both rigs")
	var max_back := -4096
	for part: Sprite2D in back:
		max_back = maxi(max_back, _world_depth(part))
	for part: Sprite2D in front:
		_check(_world_depth(part) > max_back and _world_depth(part) < Trial.IMPACT_DEPTH,
			"foreground part draws above every defender part but beneath impact: " + str(part.get_path()))
	_check(_world_depth(trial._ground_fx) < Trial.BODY_DEPTH and trial._stage.get_parent().layer < 0,
		"ground below creatures, HUD and numbers on the main canvas")

func _check_home(trial: Trial) -> void:
	_check(trial._actor.position.is_equal_approx(Trial.PLAYER_HOME)
		and trial._opponent.position.is_equal_approx(Trial.ENEMY_HOME), "both combatants return to home coordinates")
	for visual: Visual in [trial._actor_visual, trial._opponent_visual]:
		_check(visual.z_index == Trial.BODY_DEPTH and visual.transform.is_equal_approx(Transform2D.IDENTITY),
			"steady layer and zero reaction transform after recovery")
	_check(trial._rig.position.is_zero_approx() and trial._rig.transform.x.x > 0.0
		and trial._rig._active_attack.is_empty(), "player rig has returned to its idle facing")
	if trial._enemy_canine != null:
		_check(trial._enemy_canine.position.is_zero_approx() and trial._enemy_canine.transform.x.x < 0.0
			and trial._enemy_canine._active_attack.is_empty(), "canine opponent has returned to idle facing")
	else:
		_check(trial._wader.position.is_zero_approx() and trial._wader.is_processing(), "wader has landed and resumed idle")

func _parts(visual: Node) -> Array[Node]:
	return visual.find_children("*", "Sprite2D", true, false).filter(
		func(sprite: Node) -> bool: return sprite.is_visible_in_tree())

func _sprite_bounds(visual: Node, stage: Node2D) -> Rect2:
	var bounds := Rect2()
	for sprite: Sprite2D in _parts(visual):
		var world_rect: Rect2 = (stage.global_transform.affine_inverse() * sprite.global_transform) * sprite.get_rect()
		bounds = world_rect if not bounds.has_area() else bounds.merge(world_rect)
	return bounds

func _world_depth(item: CanvasItem) -> int:
	var parent := item.get_parent() as CanvasItem
	return item.z_index + (_world_depth(parent) if parent != null and item.z_as_relative else 0)

func _damage_digits(trial: Trial, value: String) -> Label:
	for label: Label in trial._combat_numbers.find_children("DamageDigits", "Label", true, false):
		if label.text == value and label.get_parent().modulate.a > 0.6:
			return label
	return null

func _has_label(parent: Control, value: String) -> bool:
	for label: Label in parent.find_children("*", "Label", true, false):
		if label.text == value:
			return true
	return false

func _until(test: Callable, message: String) -> bool:
	for frame in 360:
		if test.call():
			return true
		await process_frame
	_check(false, message)
	return false

func _frames(count: int) -> void:
	for frame in count:
		await process_frame

func _capture(name: String) -> void:
	var folder := Evidence
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--packaged-evidence="):
			folder = argument.trim_prefix("--packaged-evidence=")
			name = "package-" + name
			break
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(folder.path_join(name + ".png")) == OK, "write " + name)

func _close(trial: Trial) -> void:
	trial.queue_free()
	await _frames(3)

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
