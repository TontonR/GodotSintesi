extends SceneTree

## Headless probe: walk the real world around 7000 m at normal speed and look
## for columns where the auto step-up leaves the player stuck.
## Run with: godot --headless --path . --script res://tools/step_up_probe.gd

const START_X := 112_000.0
const SPOTS := 10
const SPOT_GAP := 360.0
const SETTLE := 6
const WALK := 200
## Frames in a row without progress that count as stuck (normal play: 130 px/s).
const STUCK_FRAMES := 20


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.time_scale = 1.0
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	game.get_node("map").set("world_seed", 12345)
	root.add_child(game)
	current_scene = game
	await physics_frame

	var player := game.get_node("player") as CharacterBody2D
	var intro := game.get_node_or_null("fall_intro")
	if intro != null:
		intro.queue_free()
	player.set("control_enabled", true)
	player.set("camera_follow_enabled", true)
	player.set("fall_speed_cap", 0.0)
	player.set("immortal", true)
	var map := game.get_node("map")

	Input.parse_input_event(_key(KEY_D, true))
	var failures := []
	var stalls := 0
	for spot in SPOTS:
		var start := START_X + float(spot) * SPOT_GAP
		player.set("velocity", Vector2.ZERO)
		player.global_position = Vector2(start, float(map.call("ground_y_at", start)) - 40.0)
		map.call("refresh_chunks")
		for _i in SETTLE:
			await physics_frame
		var last_x := player.global_position.x
		var stall := 0
		var worst := 0
		var worst_x := last_x
		for _f in WALK:
			await physics_frame
			var dx := player.global_position.x - last_x
			last_x = player.global_position.x
			if dx < 0.25:
				stall += 1
				if stall > worst:
					worst = stall
					worst_x = last_x
			else:
				stall = 0
		if worst >= STUCK_FRAMES:
			stalls += 1
			failures.append({
				"start": start,
				"stuck_x": snappedf(worst_x, 1.0),
				"frames": worst,
				"heights": _profile(map, int(floor(worst_x / 16.0))),
				"y": snappedf(player.global_position.y, 1.0),
			})
	print("stalls=", stalls, " of ", SPOTS)
	for failure in failures:
		print(failure)
	Input.parse_input_event(_key(KEY_D, false))
	game.queue_free()
	await physics_frame
	quit(0 if stalls == 0 else 1)


## Height rows of the columns around `tile` (`ground_y_at` / 16).
func _profile(map: Node, tile: int) -> Array:
	var rows := []
	for k in range(-4, 6):
		rows.append(int(round(float(map.call("ground_y_at", float((tile + k) * 16 + 8))) / 16.0)))
	return rows


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
