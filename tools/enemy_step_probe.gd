extends SceneTree

## Headless probe: a ground enemy must climb a 16 px step instead of getting
## stuck against its face.
## Run with: godot --headless --path . --script res://tools/enemy_step_probe.gd

const STEP_X := 200.0
const STEP_W := 64.0
const STEP_H := 16.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.time_scale = 1.0
	var world := Node2D.new()
	root.add_child(world)
	current_scene = world
	_add_box(world, Vector2(1200, 10), Vector2(2400, 20))
	_add_box(world, Vector2(STEP_X + STEP_W * 0.5, -STEP_H * 0.5), Vector2(STEP_W, STEP_H))

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	player.position = Vector2(420, -40)
	world.add_child(player)
	player.set("control_enabled", false)
	player.set("camera_follow_enabled", false)
	for _i in 30:
		await physics_frame

	var orc := (load("res://scenes/enemies/orc.tscn") as PackedScene).instantiate() as CharacterBody2D
	orc.position = Vector2(60, -40)
	world.add_child(orc)
	orc.set("_player", player)
	orc.set("_player_in_attack_range", false)
	orc.set("_player_in_flee_range", false)
	for _i in 30:
		await physics_frame

	var landed := orc.is_on_floor()
	var start_y := orc.global_position.y
	var min_y := start_y
	var max_x := orc.global_position.x
	for _i in 240:
		await physics_frame
		if not is_instance_valid(orc):
			break
		min_y = minf(min_y, orc.global_position.y)
		max_x = maxf(max_x, orc.global_position.x)
	var climbed := landed and min_y <= start_y - (STEP_H - 1.0)
	var passed := max_x > STEP_X + STEP_W + 8.0
	print("enemy landed=", landed, " start_y=", snappedf(start_y, 0.1),
		" min_y=", snappedf(min_y, 0.1), " max_x=", snappedf(max_x, 0.1),
		" climbed=", climbed, " passed=", passed,
		" -> ", "PASS" if climbed and passed else "FAIL")
	quit(0 if climbed and passed else 1)


func _add_box(world: Node2D, center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = center
	body.add_child(shape)
	world.add_child(body)
