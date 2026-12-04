extends SceneTree

## Headless probe: at a high debug time scale the player must cover the real
## distance (speed x time_scale), not one 16 px step per frame.
## Run with: godot --headless --path . --script res://tools/speed_probe.gd

const SCALE := 32.0
const FRAMES := 20


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.time_scale = SCALE
	var world := Node2D.new()
	root.add_child(world)
	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(400_000, 20)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(200_000, 10)
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	player.position = Vector2(0, -40)
	world.add_child(player)
	for _i in 5:
		await physics_frame

	Input.parse_input_event(_key(KEY_D, true))
	# Let it reach full speed first (acceleration is also scaled by delta).
	for _i in 3:
		await physics_frame
	var start_x := player.global_position.x
	for _i in FRAMES:
		await physics_frame
	var covered: float = player.global_position.x - start_x
	Input.parse_input_event(_key(KEY_D, false))
	var speed: float = player.get("move_speed")
	var expected := speed * SCALE * float(FRAMES) / 60.0
	var ratio := covered / expected
	var ok := ratio > 0.9 and player.is_on_floor()
	print("speed_scale=", SCALE, " covered=", snappedf(covered, 1.0),
		" expected=", snappedf(expected, 1.0), " ratio=", snappedf(ratio, 0.01),
		" on_floor=", player.is_on_floor(), " -> ", "PASS" if ok else "FAIL")
	Engine.time_scale = 1.0
	world.queue_free()
	await physics_frame
	quit(0 if ok else 1)


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
