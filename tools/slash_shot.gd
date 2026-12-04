extends SceneTree

## Isolated frame-by-frame review of the three player attacks: the player alone on
## a flat floor, with the hitbox of each attack drawn in magenta, one screenshot
## per animation frame.
## Run with: xvfb-run -a godot --path . --script res://tools/slash_shot.gd

const ZOOM := 4.0
const ATTACKS := 3


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var background := ColorRect.new()
	background.color = Color(0.13, 0.14, 0.17)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.z_index = -100
	root.add_child(background)

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	root.add_child(player)
	player.set("immortal", true)
	# Flat floor whose top is exactly at the player's feet (origin + 27 px).
	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(4000.0, 40.0)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(0.0, 47.0)
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)

	var camera := player.get_node("Camera2D") as Camera2D
	camera.zoom = Vector2(ZOOM, ZOOM)
	camera.offset = Vector2.ZERO
	camera.position_smoothing_enabled = false
	player.set("camera_follow_enabled", true)
	for _i in 30:
		await physics_frame
	print("origin ", player.get_global_transform_with_canvas().origin, " scale ", player.get_global_transform_with_canvas().get_scale(), " window ", root.size)

	var boxes := _hitboxes(player)
	var sprite := player.get_node("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	for attack in ATTACKS:
		_outline(player, boxes[attack])
		player.set("_combo_index", attack)
		player.call("_try_attack")
		var seen := -1
		var guard := 0
		var shot := 0
		print("pivot ", player.get_node("SpritePivot").scale, " facing_right ", player.get("_facing_right"))
		while bool(player.get("_is_attacking")) and guard < 300:
			await physics_frame
			# The framebuffer is only final after the draw: wait for it so the shot
			# shows the state of the physics step just simulated.
			await RenderingServer.frame_post_draw
			var frame := sprite.frame
			if frame != seen:
				seen = frame
				var slash := player.get_node_or_null("PlayerSlash")
				print("  frame ", frame, " time ", ("%.3f" % float(slash.get("_time"))) if slash != null else "none")
				# The sequence number keeps every shot: an attack can show frame 0
				# twice (the loop of the last frame before the animation ends).
				_shot("/tmp/slash_%d_%02d_f%d.png" % [attack + 1, shot, frame])
				shot += 1
			guard += 1
		var extra := 0
		while bool(player.get_node_or_null("PlayerSlash") != null) and extra < 3:
			for _i in 3:
				await physics_frame
			await process_frame
			_shot("/tmp/slash_%d_x%d.png" % [attack + 1, extra])
			extra += 1
		for _i in 40:
			await physics_frame
		for line in player.get_children():
			if line is Line2D:
				line.free()

	# Same swings facing left: the arc mirrors by angles and the stab by facing,
	# so the mirror has to be looked at too.
	Input.parse_input_event(_key(KEY_A, true))
	for _i in 8:
		await physics_frame
	Input.parse_input_event(_key(KEY_A, false))
	for _i in 8:
		await physics_frame
	print("facing_right now ", player.get("_facing_right"))
	for attack in [0, 2]:
		var box: Vector4 = boxes[attack]
		_outline(player, Vector4(-box.x, box.y, box.z, box.w))
		player.set("_combo_index", attack)
		player.call("_try_attack")
		var seen_left := -1
		var guard_left := 0
		var shot_left := 0
		while bool(player.get("_is_attacking")) and guard_left < 300:
			await physics_frame
			await RenderingServer.frame_post_draw
			var frame := sprite.frame
			if frame != seen_left:
				seen_left = frame
				_shot("/tmp/slash_L%d_%02d_f%d.png" % [attack + 1, shot_left, frame])
				shot_left += 1
			guard_left += 1
		for _i in 40:
			await physics_frame
		for line in player.get_children():
			if line is Line2D:
				line.free()
	player.queue_free()
	await process_frame
	quit(0)


## Centre and size of each attack hitbox, in the player's own space.
func _hitboxes(player: CharacterBody2D) -> Array:
	var boxes := []
	for i in 3:
		var area := player.get_node("AttackHitbox%d" % (i + 1)) as Area2D
		var shape := area.get_node("CollisionShape2D") as CollisionShape2D
		var rect := shape.shape as RectangleShape2D
		boxes.append(Vector4(area.position.x + shape.position.x * shape.scale.x, area.position.y + shape.position.y * shape.scale.y, absf(rect.size.x * shape.scale.x), absf(rect.size.y * shape.scale.y)))
	return boxes


## Draws the hitbox of the running attack as a magenta rectangle over the player.
func _outline(player: Node2D, box: Vector4) -> void:
	var left := box.x - box.z * 0.5
	var top := box.y - box.w * 0.5
	var right := box.x + box.z * 0.5
	var bottom := box.y + box.w * 0.5
	var corners := [Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom), Vector2(left, top)]
	for i in 4:
		var line := Line2D.new()
		line.points = PackedVector2Array([corners[i], corners[i + 1]])
		line.width = 0.25
		line.default_color = Color(1.0, 0.1, 1.0)
		line.z_index = 20
		player.add_child(line)


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event


func _shot(path: String) -> void:
	var image := root.get_texture().get_image()
	if image == null:
		print("no image for ", path)
		return
	image.save_png(path)
	print("shot ", path, " ", image.get_size())
