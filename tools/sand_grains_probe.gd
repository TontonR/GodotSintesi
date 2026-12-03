extends SceneTree

## Headless probe: sand grains must only appear where a footprint breaks the
## drift, never while standing still, and the pool must stay capped.
## Run with: godot --headless --path . --script res://tools/sand_grains_probe.gd

const MAX_GRAINS := 40


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.time_scale = 1.0
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	var desert := load("res://resources/world/biomes/desierto.tres") as Biome
	var only: Array[Biome] = [desert]
	game.get_node("map").set("biomes", only)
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
	# Enemies also break sand; remove them so the probe measures the player.
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	for _i in 90:
		await physics_frame

	var sand := game.get_node_or_null("biome_particles/sand")
	if sand == null:
		print("no sand emitter")
		quit(1)
		return
	var start: int = (sand.get("_sand_grains") as Array).size()
	var standing: int = await _sample(sand, 180, false)
	var walking: int = await _sample(sand, 240, true)
	for _i in 90:
		await physics_frame
	var after: int = (sand.get("_sand_grains") as Array).size()
	var marks: int = (sand.get("_snow_prints") as Array).size()
	var ok := start == 0 and standing == 0 and walking > 0 and walking <= MAX_GRAINS \
		and after == 0 and marks <= 192
	print("start=", start, " standing_max=", standing, " walking_max=", walking,
		" after_stop=", after, " marks=", marks,
		" -> ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)


func _sample(sand: SpriteFusionAmbient, frames: int, walk: bool) -> int:
	if walk:
		Input.parse_input_event(_key(KEY_D, true))
	var peak := 0
	for _i in frames:
		await physics_frame
		peak = maxi(peak, (sand.get("_sand_grains") as Array).size())
	if walk:
		Input.parse_input_event(_key(KEY_D, false))
	return peak


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
