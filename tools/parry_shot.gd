extends SceneTree

## Frame-by-frame review of the parry impact (Sprite Fusion `impact`): the
## player's gold one and the no-honour warrior's ice-cyan one, at 1x and 2x.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/parry_shot.gd

## Seconds between shots: the star lives two 60 fps frames, so the first ones
## are tight and the tail (sparks falling) is sampled every 0.1 s.
const STEPS: Array[float] = [0.0, 0.017, 0.034, 0.05, 0.09, 0.14, 0.2, 0.3, 0.45]
const WAIT_FRAMES := 320


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	for _i in WAIT_FRAMES:
		await physics_frame
	var tools := game.get_node_or_null("debug_tools")
	if tools != null and tools.has_method("_set_active"):
		tools.call("_set_active", false)
	for name in ["DebugHint", "DebugLoadoutButton"]:
		var node := game.get_node_or_null("UILayer/%s" % name)
		if node != null:
			node.queue_free()
	var dummy := game.get_node_or_null("TrainingDummy")
	if dummy != null:
		dummy.queue_free()
	var player := game.get_node_or_null("player")
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	var fx := game.get_node_or_null("fx")
	if player == null or fx == null:
		printerr("no player/fx in the scene")
		quit(1)
		return
	await _capture(fx, player, camera, 1.0, "1x", Color.TRANSPARENT)
	await _capture(fx, player, camera, 1.0, "enemy", Color(0.45, 0.85, 1.0))
	await _capture(fx, player, camera, 2.0, "2x", Color.TRANSPARENT)
	game.queue_free()
	await process_frame
	quit(0)


func _capture(fx: Node, player: Node2D, camera: Camera2D, zoom: float, tag: String, tint: Color) -> void:
	camera.zoom = Vector2(zoom, zoom)
	camera.reset_smoothing()
	await process_frame
	fx.call("parry", player.global_position + Vector2(0.0, -26.0), tint)
	for i in STEPS.size():
		if STEPS[i] > 0.0:
			await create_timer(STEPS[i] - STEPS[i - 1]).timeout
		var image := root.get_texture().get_image()
		if image == null:
			printerr("no image for ", tag, i)
			return
		var path := "/tmp/parry_%s_%02d.png" % [tag, i]
		image.save_png(path)
		print("shot ", path, " ", image.get_size())
	for _i in 40:
		await process_frame
