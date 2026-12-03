extends SceneTree

## Headless probe: the sand emitter runs in every biome, but it must throw no
## grains where the sand cover is 0 (meadow, forest, snow).
## Run with: godot --headless --path . --script res://tools/sand_biome_probe.gd

const BIOMES := {
	"meadow": "res://resources/world/biomes/pradera.tres",
	"forest": "res://resources/world/biomes/bosque_rojo.tres",
	"snow": "res://resources/world/biomes/nieve.tres",
	"desert": "res://resources/world/biomes/desierto.tres",
}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ok := true
	for name in BIOMES.keys():
		var grains: int = await _walk(name, BIOMES[name])
		var expected: bool = name == "desert"
		var pass_here: bool = (grains > 0) == expected
		ok = ok and pass_here
		print(name, ": max_grains=", grains, " expected_emission=", expected,
			" -> ", "PASS" if pass_here else "FAIL")
	quit(0 if ok else 1)


## One run with a single biome; returns the peak of live sand grains while
## walking right for 4 s.
func _walk(label: String, path: String) -> int:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	var biome := load(path) as Biome
	var only: Array[Biome] = [biome]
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
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	for _i in 60:
		await physics_frame

	var sand := game.get_node_or_null("biome_particles/sand")
	var peak := 0
	if sand != null:
		Input.parse_input_event(_key(KEY_D, true))
		for _i in 240:
			await physics_frame
			peak = maxi(peak, (sand.get("_sand_grains") as Array).size())
		Input.parse_input_event(_key(KEY_D, false))
	var cover := -1
	if sand != null:
		cover = 1 if bool(sand.call("_cover_at", player.global_position.x)) else 0
	print("  ", label, " cover_at_player=", cover)
	game.queue_free()
	await physics_frame
	return peak


func _key(key: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	return event
