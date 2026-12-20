extends SceneTree

## Plays every outcome of an enemy grab in the real game scene and checks it.
## With a display it also saves pictures in /tmp/grab_*.png.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/grab_probe.gd

var game: Node
var player: CharacterBody2D
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await _frames(320)
	player = game.get_node("player")
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	await _frames(2)

	for kind in ["orc", "skeleton", "viking", "slime", "werewolf", "mutant_toad", "void_wizard"]:
		var path := "res://scenes/enemies/%s.tscn" % kind
		var enemy := await _grabbed_by(path, kind + " escape")
		if enemy != null:
			var hp: float = enemy.health
			var limit := 400
			_shot(kind + "_hold")
			while _prompt() != null and limit > 0:
				limit -= 1
				await _solve(_prompt())
			_hold(KEY_A, false)
			_hold(KEY_D, false)
			await _frames(4)
			_shot(kind + "_escape")
			_check(kind + " escape: free", not player.is_grabbed() and player.health > 80)
			if kind != "skeleton":
				_check(kind + " escape: enemy hurt", enemy.health < hp)
			var own: int = player.health
			await _frames(60)
			_check(kind + " escape: lands, no extra hit", player.is_on_floor() and player.health == own)
			_check(kind + " escape: zoom and pose are back", _is_reset(enemy))
		await _clear()

		enemy = await _grabbed_by(path, kind + " fail")
		if enemy != null:
			var own: int = player.health
			for i in 400:
				await physics_frame
				if enemy._grab._state == EnemyGrab.State.FINISH:
					await _frames(int(enemy._grab.finish_seconds * 48.0))
					_shot(kind + "_finish")
					break
			await _frames(90)
			_check(
				"%s fail: free, %d -> %d" % [kind, own, player.health],
				not player.is_grabbed() and player.health < own - 5
			)
			_check(kind + " fail: zoom and pose are back", _is_reset(enemy))
		await _clear()

	var viking := await _grabbed_by("res://scenes/enemies/viking.tscn", "wrong key")
	if viking != null:
		var prompt := _prompt()
		while absf(prompt.marker - prompt.zone - 0.12) < 0.25:
			await physics_frame
		var left := prompt.seconds_left
		await _key(KEY_SPACE)
		_check("wrong key: no progress and time lost (%d, %.2f)" % [prompt.index, left - prompt.seconds_left], prompt.index == 0 and prompt.seconds_left < left - 0.4)
	await _clear()

	var skeleton := await _grabbed_by("res://scenes/enemies/skeleton.tscn", "freed")
	if skeleton != null:
		skeleton.queue_free()
		await _frames(30)
		_check("freed enemy: player is free", not player.is_grabbed() and _prompt() == null)
	await _clear()

	skeleton = await _grabbed_by("res://scenes/enemies/skeleton.tscn", "killed")
	if skeleton != null:
		skeleton._apply_dot_damage(9999.0)
		await _frames(30)
		_check("killed enemy: player is free", not player.is_grabbed() and _prompt() == null)
	await _clear()

	# Dodge: a real jump when the lunge starts.
	var orc := _spawn("res://scenes/enemies/orc.tscn")
	await _frames(20)
	orc._grab.start(player)
	await _frames(25)
	_shot("warn")
	await _frames(8)
	_hold(KEY_SPACE, true)
	await _frames(14)
	_hold(KEY_SPACE, false)
	await _frames(30)
	_check("jump: dodged", not player.is_grabbed() and orc._grab.is_busy())
	await _clear()

	orc = _spawn("res://scenes/enemies/orc.tscn")
	await _frames(20)
	player._facing_right = orc.global_position.x > player.global_position.x
	orc._grab.start(player)
	for _i in 80:
		player._is_guarding = true
		player._parry_timer = 0.2
		player.stamina = 100.0
		_hold_guard(true)
		await physics_frame
	_hold_guard(false)
	_check("parry: not grabbed", not player.is_grabbed())
	await _clear()

	await _random_rolls()
	await _clear()
	await _finishers()
	await _clear()

	# Death while held: the last case, the player stays dead.
	orc = await _grabbed_by("res://scenes/enemies/orc.tscn", "death")
	if orc != null:
		player.health = 1
		player._apply_poison_damage(50.0)
		await _frames(20)
		_check("death while held: prompt closed", _prompt() == null and not player.is_grabbed())

	print("RESULT failures=", failures)
	quit(1 if failures > 0 else 0)


## One right answer for the prompt on screen.
func _solve(prompt: GrabPrompt) -> void:
	match prompt.kind:
		GrabPrompt.Kind.MASH:
			await _key(KEY_SPACE)
		GrabPrompt.Kind.ALTERNATE:
			await _key(prompt.next_alternate())
			await _frames(5)
		GrabPrompt.Kind.TIMING:
			if prompt.marker_in_zone():
				await _key(KEY_SPACE)
			else:
				await _frames(1)
		GrabPrompt.Kind.SEQUENCE:
			await _key(prompt.sequence[prompt.index])
			await _frames(8)
		GrabPrompt.Kind.REACT:
			await _key(prompt.sequence[0])
			await _frames(3)
		GrabPrompt.Kind.PULL:
			_hold(prompt.pull_key, true)
			await _frames(6)


## The first attack is never a grab and two grabs never come in a row.
func _random_rolls() -> void:
	var orc := _spawn("res://scenes/enemies/orc.tscn")
	await _frames(20)
	orc.grab_chance = 1.0
	orc._grab._cooldown = 0.0
	_check("random: first attack is never a grab", not orc._grab.try_start(player))
	_check("random: then it can be", orc._grab.try_start(player))
	orc._grab.cancel()
	orc._grab._cooldown = 0.0
	player._grab_immunity = 0.0
	_check("random: never two in a row", not orc._grab.try_start(player))
	orc._grab._cooldown = 0.0
	_check("random: after a normal attack, again", orc._grab.try_start(player))
	orc._grab.cancel()
	orc.grab_chance = 0.35
	var grabs := 0
	for _i in 200:
		orc._grab._cooldown = 0.0
		player._grab_immunity = 0.0
		if orc._grab.try_start(player):
			grabs += 1
			orc._grab.cancel()
	_check("random: mixed attacks (%d grabs in 200)" % grabs, grabs > 20 and grabs < 110)


## Q on a weak enemy close by: prompt, combo, kill, heal; never on a boss.
func _finishers() -> void:
	var orc := _spawn("res://scenes/enemies/orc.tscn")
	orc.global_position = player.global_position + Vector2(40, 0)
	await _frames(20)
	await _frames(2)
	_check("finisher: no prompt at full health", player._finisher.target == null)
	orc.health = orc.max_health * 0.3
	await _frames(2)
	_check("finisher: prompt on a weak enemy", player._finisher.target == orc)
	_shot("finisher_prompt")
	player.health = 50
	await _key(KEY_Q)
	_check("finisher: starts", player.is_finishing())
	var hurt: int = player.health
	player.take_damage_from(30, orc.global_position, 0.0, 0.0, 0.0, orc)
	_check("finisher: player is safe meanwhile", player.health == hurt)
	await _frames(40)
	_shot("finisher_swing")
	await _frames(50)
	_check("finisher: enemy dead", not is_instance_valid(orc) or orc._is_dead)
	_check("finisher: healed (%d)" % player.health, player.health > 50)
	_check("finisher: over, control back", not player.is_finishing())
	# The camera eases back after the last swing.
	await _frames(20)
	_check("finisher: zoom is back (%s)" % player.camera.zoom, player.camera.zoom.is_equal_approx(Vector2.ONE))
	await _clear()

	# Every enemy has its own move: each one ends dead, with the knight back.
	for kind in ["skeleton", "viking", "slime", "werewolf", "mutant_toad", "archer"]:
		var enemy := _spawn("res://scenes/enemies/%s.tscn" % kind)
		enemy.global_position = player.global_position + Vector2(40, 0)
		await _frames(20)
		enemy.health = enemy.max_health * 0.3
		# The werewolf runs passes: hold it still until Q is pressed.
		enemy.set_physics_process(false)
		enemy.global_position = player.global_position + Vector2(40, 0)
		await _frames(2)
		if player._finisher.target != enemy:
			_check("finisher %s: prompt" % kind, false)
			await _clear()
			continue
		await _key(KEY_Q)
		enemy.set_physics_process(true)
		var style: StringName = player._finisher._style
		await _frames(45)
		_shot("finisher_" + kind)
		for _i in 120:
			if not player.is_finishing():
				break
			await _frames(1)
		_check("finisher %s (%s): dead" % [kind, style], not is_instance_valid(enemy) or enemy._is_dead)
		_check("finisher %s: knight back" % kind, not player.is_finishing() and player._motion._held_goal.length() < 0.5)
		await _clear()

	var boss := _spawn("res://scenes/enemies/void_wizard.tscn")
	boss.global_position = player.global_position + Vector2(40, 0)
	await _frames(20)
	boss.health = boss.max_health * 0.1
	await _frames(2)
	_check("finisher: never on a boss", player._finisher.target == null)


func _is_reset(enemy: EnemyBase) -> bool:
	if not player.camera.zoom.is_equal_approx(Vector2.ONE) or player._motion._held.length() > 0.5:
		return false
	return not is_instance_valid(enemy) or enemy.sprite.position.is_equal_approx(enemy._grab._sprite_position)


func _grabbed_by(path: String, label: String) -> EnemyBase:
	var enemy := _spawn(path)
	await _frames(20)
	_check(label + ": warning starts", enemy._grab.start(player))
	for _i in 90:
		await physics_frame
		if _i % 6 == 0 and OS.has_environment("GRAB_DEBUG"):
			print("  ", label, " t=", _i, " st=", enemy._grab._state, " gap=", enemy._grab._gap().round(), " vy=", roundi(enemy.velocity.y), " pfloor=", player.is_on_floor())
		if player.is_grabbed():
			break
	_check(label + ": grabbed", player.is_grabbed())
	if not player.is_grabbed():
		return null
	await _frames(20)
	return enemy


func _spawn(path: String) -> EnemyBase:
	var enemy := (load(path) as PackedScene).instantiate() as EnemyBase
	game.add_child(enemy)
	enemy.global_position = player.global_position + Vector2(70, -20)
	enemy._can_attack = false
	enemy._attack_timer.start(100.0)
	return enemy


func _clear() -> void:
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	player.health = player.max_health
	player._grab_immunity = 0.0
	await _frames(50)
	player._grab_immunity = 0.0


func _prompt() -> GrabPrompt:
	for child in game.get_children():
		if child is GrabPrompt and not child.is_queued_for_deletion():
			return child
	return null


func _key(code: Key) -> void:
	_hold(code, true)
	await _frames(2)
	# Keys arrive with the drawn frame, which can be slower than the physics.
	await process_frame
	await process_frame
	_hold(code, false)
	await _frames(1)


func _hold(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)


func _hold_guard(down: bool) -> void:
	_hold(KEY_E, down)


func _shot(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	root.get_texture().get_image().save_png("/tmp/grab_%s.png" % tag)


func _frames(count: int) -> void:
	for _i in count:
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("ok   " if ok else "FAIL ", label)
	if not ok:
		failures += 1
