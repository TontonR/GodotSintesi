extends SceneTree

## Visual check of the fireflies (T-0147): the player under a night cycle, one
## capture by night, one with the VFX toggle off and one back in daytime.
## Run with: xvfb-run -a godot --path . --script res://tools/fireflies_shot.gd

## The game's own scale: 1 art pixel = 1 world pixel, the viewport upscales it.
const ZOOM := 1.0
const SHOT_DIR := "/tmp/fireflies_shots"


func _initialize() -> void:
	call_deferred("_run")


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(SHOT_DIR)
	root.get_texture().get_image().save_png("%s/%s.png" % [SHOT_DIR, name])
	print("shot ", name)


func _run() -> void:
	var background := ColorRect.new()
	background.color = Color(0.12, 0.13, 0.18)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.z_index = -100
	root.add_child(background)

	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(4000.0, 40.0)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(0.0, 47.0)
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)

	# Night arrives after half a second and stays: the fade is the cycle's own.
	var cycle := (load("res://scripts/world/day_night.gd") as GDScript).new() as Node
	cycle.set("day_duration", 0.5)
	cycle.set("night_duration", 600.0)
	cycle.set("fade_seconds", 0.4)
	root.add_child(cycle)

	var flies := (load("res://scripts/world/fireflies.gd") as GDScript).new() as Node2D
	root.add_child(flies)

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	root.add_child(player)
	player.set("immortal", true)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.zoom = Vector2(ZOOM, ZOOM)
	camera.offset = Vector2.ZERO
	camera.position_smoothing_enabled = false
	player.set("camera_follow_enabled", true)

	for _i in 60:
		await physics_frame
	await _shot("01_night")
	print("night ", cycle.call("night_factor"), " visible ", flies.visible, " alpha ", flies.modulate.a)
	var pool: Array = flies.get("_flies")
	print("pool ", pool.size(), " view ", flies.get("_view"), " vp ", flies.get_viewport_rect())
	for index in mini(3, pool.size()):
		var fly: Dictionary = pool[index]
		print("fly ", index, " home ", fly["home"], " at ", flies.call("_position_of", fly))

	var settings := root.get_node_or_null("VfxSettings")
	if settings != null:
		settings.call("set_fireflies_enabled", false)
	for _i in 40:
		await physics_frame
	await _shot("02_toggle_off")
	print("off visible ", flies.visible)

	if settings != null:
		settings.call("set_fireflies_enabled", true)
	# Daytime: a long day restarts the cycle from 0.
	cycle.set("day_duration", 1000.0)
	cycle.set("_elapsed", 0.0)
	for _i in 40:
		await physics_frame
	await _shot("03_day")
	print("day ", cycle.call("night_factor"), " visible ", flies.visible)

	quit()
