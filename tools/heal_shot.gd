extends SceneTree

## Frame-by-frame review of the heal VFX on the real player at 1x and 2x zoom.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/heal_shot.gd

const SHOTS := 8
const STEP := 0.22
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
	await _capture(player, camera, 1.0, "1x")
	await _capture(player, camera, 2.0, "2x")
	game.queue_free()
	await process_frame
	quit(0)


func _capture(player: Node, camera: Camera2D, zoom: float, tag: String) -> void:
	camera.zoom = Vector2(zoom, zoom)
	camera.reset_smoothing()
	await process_frame
	player.call("heal", 30, true)
	for i in SHOTS:
		await create_timer(STEP).timeout
		var image := root.get_texture().get_image()
		if image == null:
			printerr("no image for ", tag, i)
			return
		var path := "/tmp/heal_%s_%02d.png" % [tag, i]
		image.save_png(path)
		print("shot ", path, " ", image.get_size())
	for _i in 30:
		await process_frame

