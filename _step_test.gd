extends SceneTree
## Throwaway self-check for player._try_step_up: flat floor, a step in front.

func _make_world() -> Node2D:
	var world := Node2D.new()
	var floor_body := StaticBody2D.new()
	floor_body.collision_layer = 1
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(400, 32)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(0, 16)
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)
	return world


func _add_step(world: Node2D, height: float) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(200, height)
	shape.shape = rect
	shape.position = Vector2(104, -height * 0.5)
	body.add_child(shape)
	world.add_child(body)


func _run() -> void:
	for height in [16.0, 8.0]:
		var world := _make_world()
		root.add_child(world)
		var player: CharacterBody2D = load("res://player.tscn").instantiate()
		world.add_child(player)
		player.global_position = Vector2(0, -13.6)
		_add_step(world, height)
		for i in 4:
			await physics_frame
		var before := player.global_position.y
		var on_floor := player.is_on_floor()
		player._try_step_up(1.0)
		print("step %.0f px: on_floor=%s lift=%.1f" % [height, on_floor, before - player.global_position.y])
		player.queue_free()
		world.queue_free()
		await process_frame
	quit()


func _initialize() -> void:
	_run()
