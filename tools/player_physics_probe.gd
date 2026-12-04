extends SceneTree

## Headless probe for T-0121 / T-0122.
## 1) Synthetic 16 px step: walk right at x64 and check the body climbs it.
## 2) Real world at x = 10,000,000: walk right at x64 and check it never falls
##    below the ground.
## Run with: godot --headless --path . --script res://tools/player_physics_probe.gd

const STEP_TOP := -16.0
const STEP_X := 300.0
const START_Y := -40.0
const FRAMES := 120
## Large-frame scale (> 1/30 s) but slow enough to land and meet the step over
## several frames: at x64 the player crossed the 64 px step inside one frame once
## the movement is sub-stepped (T-0129).
const STEP_SCALE := 8.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var step_ok := await _probe_step()
	var far_ok := await _probe_far()
	print("T-0121 step16=", "PASS" if step_ok else "FAIL",
		" | T-0122 far10M=", "PASS" if far_ok else "FAIL")
	Engine.time_scale = 1.0
	quit(0 if step_ok and far_ok else 1)


func _probe_step() -> bool:
	Engine.time_scale = STEP_SCALE
	var world := Node2D.new()
	root.add_child(world)
	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(2400, 20)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(1200, 10)
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)
	var step_body := StaticBody2D.new()
	var step_shape := CollisionShape2D.new()
	var step_rect := RectangleShape2D.new()
	step_rect.size = Vector2(64, 16)
	step_shape.shape = step_rect
	step_shape.position = Vector2(STEP_X + 32.0, -8)
	step_body.add_child(step_shape)
	world.add_child(step_body)

	var scene := load("res://scenes/player.tscn") as PackedScene
	var player := scene.instantiate() as CharacterBody2D
	player.position = Vector2(0, START_Y)
	world.add_child(player)
	for _i in 30:
		await physics_frame
	var landed := player.is_on_floor()
	var resting_y: float = player.global_position.y
	Input.parse_input_event(_key(KEY_D, true))
	var max_x: float = player.global_position.x
	var min_y: float = resting_y
	for _i in FRAMES:
		await physics_frame
		max_x = maxf(max_x, player.global_position.x)
		min_y = minf(min_y, player.global_position.y)
	Input.parse_input_event(_key(KEY_D, false))
	var climbed := landed and max_x > STEP_X + 40.0 and min_y <= resting_y - 15.0
	print("step landed=", landed, " resting_y=", resting_y, " min_y=", min_y,
		" max_x=", max_x, " x=", player.global_position.x, " climbed=", climbed)
	world.queue_free()
	await physics_frame
	return climbed


func _probe_far() -> bool:
	Engine.time_scale = 64.0
	var game_scene := load("res://scenes/game.tscn") as PackedScene
	var game := game_scene.instantiate()
	game.get_node("map").set("world_seed", 12345)
	root.add_child(game)
	await physics_frame
	var player := game.get_node("player") as CharacterBody2D
	var intro := game.get_node_or_null("fall_intro")
	if intro != null:
		intro.queue_free()
	player.set("control_enabled", true)
	player.set("camera_follow_enabled", true)
	player.set("fall_speed_cap", 0.0)
	player.set("immortal", true)
	# Move far away; the world generator rebuilds around the new position.
	player.global_position = Vector2(10_000_000.0, player.global_position.y)
	Input.parse_input_event(_key(KEY_D, true))
	var min_clearance := INF
	var fell := false
	for _i in 600:
		await physics_frame
		var map := game.get_node("map")
		var ground := float(map.call("ground_y_at", player.global_position.x))
		var clearance: float = ground - player.global_position.y
		min_clearance = minf(min_clearance, clearance)
		if player.global_position.y > ground + 80.0:
			fell = true
			break
	Input.parse_input_event(_key(KEY_D, false))
	var far_x := player.global_position.x
	var far_y := player.global_position.y
	var on_floor := player.is_on_floor()
	print("far x=", far_x, " y=", far_y,
		" min_clearance=", min_clearance, " fell=", fell,
		" on_floor=", on_floor)
	var ok := not fell and far_x > 10_000_000.0
	game.queue_free()
	await physics_frame
	return ok


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
