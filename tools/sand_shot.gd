extends SceneTree

## Forces a desert-only run and saves frames while the player walks, to review
## the sand fringe, footprints and grains.
## Run with: xvfb-run -a godot --path . --script res://tools/sand_shot.gd

const SHOTS := 6


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var biome_path := "res://resources/world/biomes/desierto.tres"
	var prefix := "/tmp/sand"
	if args.size() >= 1:
		biome_path = args[0]
	if args.size() >= 2:
		prefix = args[1]
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	var biome := load(biome_path) as Biome
	var map := game.get_node("map")
	var only: Array[Biome] = [biome]
	map.set("biomes", only)
	print("biome=", biome_path, " prefix=", prefix)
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
	_shot("%s_0.png" % prefix)

	Input.parse_input_event(_key(KEY_D, true))
	for shot in range(1, SHOTS + 1):
		for _i in 25:
			await physics_frame
		_shot("%s_%d.png" % [prefix, shot])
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
