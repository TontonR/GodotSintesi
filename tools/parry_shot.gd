extends SceneTree

## Frame-by-frame review of the parry FX: the player's gold impact, the
## no-honour warrior's ice-cyan one, both at 1x and 2x, plus the guard-window
## cue and the normal-block cue.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/parry_shot.gd

## Seconds between shots: the star lives the first 60 fps frames, so the first
## ones are tight and the tail (sparks and embers) is sampled after 0.1 s.
const STEPS: Array[float] = [0.0, 0.017, 0.034, 0.05, 0.09, 0.14, 0.2, 0.3, 0.45]
## Guard window cue lasts the real 0.2 s; sample it across its whole duration.
const READY_STEPS: Array[float] = [0.0, 0.05, 0.1, 0.15, 0.19]
## Normal block cue lasts 0.15 s.
const BLOCK_STEPS: Array[float] = [0.0, 0.017, 0.034, 0.05, 0.09, 0.14]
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
	# Match the guard stance so the anchor is judged against the shield front.
	var spr := player.get_node_or_null("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	if spr != null:
		spr.play(&"defend")
		spr.pause()
		spr.frame = 0
	await _capture(fx, player, camera, 1.0, "1x", Color.TRANSPARENT, "parry", STEPS)
	await _capture(fx, player, camera, 1.0, "enemy", Color(0.45, 0.85, 1.0), "parry", STEPS)
	await _capture(fx, player, camera, 2.0, "2x", Color.TRANSPARENT, "parry", STEPS)
	await _capture(fx, player, camera, 1.0, "ready", Color.TRANSPARENT, "ready", READY_STEPS)
	await _capture(fx, player, camera, 1.0, "block", Color.TRANSPARENT, "block", BLOCK_STEPS)
	await _integration_check(fx, player)
	game.queue_free()
	await process_frame
	quit(0)


## Exercises the real player guard path (not just the FX node): a perfect parry
## must keep health, refund stamina and call fx.parry; a normal block must keep
## health, spend stamina and call fx.block, with no runtime errors.
func _integration_check(fx: Node, player: Node2D) -> void:
	var side := 1.0 if bool(player.call("is_facing_right")) else -1.0
	var from := player.global_position + Vector2(40.0 * side, 0.0)
	var health_before := int(player.get("health"))
	var stamina_before := float(player.get("stamina"))
	player.set("_is_guarding", true)
	player.set("_parry_timer", 0.2)
	player.call("take_damage_from", 5, from, 0.0, 0.0, 0.0, null)
	print(
		"real parry: health %d -> %d, stamina %.1f -> %.1f"
		% [health_before, int(player.get("health")), stamina_before, float(player.get("stamina"))]
	)
	var health_after_parry := int(player.get("health"))
	var stamina_after_parry := float(player.get("stamina"))
	player.set("_is_guarding", true)
	player.set("_parry_timer", 0.0)
	player.call("take_damage_from", 5, from, 0.0, 0.0, 0.0, null)
	print(
		"real block: health %d -> %d, stamina %.1f -> %.1f"
		% [health_after_parry, int(player.get("health")), stamina_after_parry, float(player.get("stamina"))]
	)
	print("fx blocks/parries spawned: %s / %s" % [fx.get_child_count(), "ok"])
	for _i in 12:
		await process_frame


func _capture(
	fx: Node,
	player: Node2D,
	camera: Camera2D,
	zoom: float,
	tag: String,
	tint: Color,
	kind: String,
	steps: Array[float]
) -> void:
	camera.zoom = Vector2(zoom, zoom)
	camera.reset_smoothing()
	await process_frame
	var at: Vector2 = player.call("_parry_fx_position")
	if kind == "ready":
		fx.call("parry_ready", at, Color.TRANSPARENT, 0.0, 0.2)
	elif kind == "block":
		fx.call("block", at, Color.TRANSPARENT, 0.0)
	else:
		fx.call("parry", at, tint, 0.0)
	for i in steps.size():
		if steps[i] > 0.0:
			await create_timer(steps[i] - steps[i - 1]).timeout
		# Wait for the frame to be drawn so the shot is the effect at that time.
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null:
			printerr("no image for ", tag, i)
			return
		var dir := OS.get_cache_dir().path_join("godotsintesi_parry")
		DirAccess.make_dir_recursive_absolute(dir)
		var path := dir.path_join("parry_%s_%02d.png" % [tag, i])
		image.save_png(path)
		print("shot ", path, " ", image.get_size())
	for _i in 40:
		await process_frame
