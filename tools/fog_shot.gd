extends SceneTree

## Captures the cemetery fog on the real world at 1x and 2x.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/fog_shot.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	for _i in 180:
		await physics_frame
	var tools := game.get_node_or_null("debug_tools")
	if tools != null and tools.has_method("_set_active"):
		tools.call("_set_active", false)
	var world := get_first_node_in_group("world_generator")
	var player := game.get_node_or_null("player")
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	var x := NAN
	for tile in range(3072, 80000, 8):
		if float(world.call("fog_density_at_world_x", float(tile * 16))) >= 0.5:
			x = float(tile * 16) + 120.0
			break
	if is_nan(x):
		printerr("no cemetery")
		quit(1)
		return
	var y := float(world.call("ground_y_at", x)) - 30.0
	player.global_position = Vector2(x, y)
	camera.reset_smoothing()
	for _i in 90:
		await physics_frame
	await _shots("1x", camera, 1.0)
	await _shots("2x", camera, 2.0)
	game.queue_free()
	await process_frame
	quit(0)


func _shots(tag: String, camera: Camera2D, zoom: float) -> void:
	camera.zoom = Vector2(zoom, zoom)
	camera.reset_smoothing()
	for i in 4:
		await create_timer(0.8).timeout
		var image := root.get_texture().get_image()
		if image == null:
			return
		var path := "/tmp/fog_%s_%02d.png" % [tag, i]
		image.save_png(path)
		print("shot ", path)
