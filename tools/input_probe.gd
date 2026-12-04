extends SceneTree

## Headless probe for T-0125: arrows must not move the player, start an attack
## or produce attack rectangles (the leaf FX only reacts to those).
## Run with: godot --headless --path . --script res://tools/input_probe.gd

const ARROWS := [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await physics_frame
	var intro := game.get_node_or_null("fall_intro")
	if intro != null:
		intro.queue_free()
	var player := game.get_node("player") as CharacterBody2D
	player.set("control_enabled", true)
	player.set("camera_follow_enabled", true)
	# Let the fall finish and the body rest on the ground.
	for _i in 45:
		await physics_frame
	var start_x := player.global_position.x

	for key in ARROWS:
		Input.parse_input_event(_key(key, true))
		await physics_frame
		Input.parse_input_event(_key(key, false))
		await physics_frame
	var arrows_ok := (
		is_equal_approx(player.global_position.x, start_x)
		and not bool(player.call("is_attacking_now"))
		and (player.call("attack_rects") as Array).is_empty()
	)
	# A real attack must still fill the rectangles.
	player.call("_try_attack")
	await physics_frame
	var attack_ok := bool(player.call("is_attacking_now")) \
		and not (player.call("attack_rects") as Array).is_empty()
	print("T-0125 arrows=", "PASS" if arrows_ok else "FAIL",
		" | real_attack=", "PASS" if attack_ok else "FAIL",
		" | x=", player.global_position.x, " start_x=", start_x)
	game.queue_free()
	await physics_frame
	quit(0 if arrows_ok and attack_ok else 1)


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
