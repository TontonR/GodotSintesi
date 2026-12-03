extends SceneTree

## Forces a desert-only run and saves frames while the player walks, to review
## the sand fringe, footprints and grains.
## Run with: xvfb-run -a godot --path . --script res://tools/sand_shot.gd

const SHOTS := 6


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	var desert := load("res://resources/world/biomes/desierto.tres") as Biome
	var map := game.get_node("map")
	var only: Array[Biome] = [desert]
	map.set("biomes", only)
	print("biomes=", (map.get("biomes") as Array).size())
	root.add_child(game)
	current_scene = game
	await physics_frame

	var intro := game.get_node_or_null("fall_intro")
	if intro != null:
		intro.queue_free()
	var player := game.get_node("player") as CharacterBody2D
	player.set("control_enabled", true)
	player.set("camera_follow_enabled", true)
	player.set("fall_speed_cap", 0.0)
	player.set("immortal", true)
	for _i in 90:
		await physics_frame
	_shot("/tmp/sand_0.png")

	Input.parse_input_event(_key(KEY_D, true))
	for shot in range(1, SHOTS + 1):
		for _i in 25:
			await physics_frame
		_shot("/tmp/sand_%d.png" % shot)
	Input.parse_input_event(_key(KEY_D, false))
	await physics_frame
	game.queue_free()
	await physics_frame
	quit(0)


func _shot(path: String) -> void:
	var image := root.get_texture().get_image()
	if image == null:
		return
	image.save_png(path)
	print("shot ", path)


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
