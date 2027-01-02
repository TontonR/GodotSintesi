extends SceneTree

## Captures real in-game frames of boss attacks for visual review.
## Run with: <godot> --path . --script res://tools/boss_shot.gd -- <Biome> <prefix>
## Biomes: "Desert", "Cemetery", "Snow", "Red Forest", "Meadow".
## Output: res://_boss_shots/<prefix>_<attack>_<n>.png

const SEED := 12345

var _out_dir := "res://_boss_shots"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var biome := "Desert"
	var prefix := "desert"
	if args.size() >= 1:
		biome = String(args[0])
	if args.size() >= 2:
		prefix = String(args[1])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_dir))
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var intro := game.get_node_or_null("fall_intro")
	if intro != null:
		intro.queue_free()
	var player := game.get_node("player") as CharacterBody2D
	player.set("immortal", true)
	player.set("control_enabled", true)
	var dl := game.get_node("DungeonLayer")
	dl.call("debug_enter_top_floor", SEED, biome)
	await _wait(0.8)
	var dungeon := get_first_node_in_group("dungeon")
	var boss: Node2D = dungeon.call("boss") as Node2D
	if boss == null:
		print("no boss for ", biome)
		quit(1)
		return
	var entry: float = (dungeon.call("door_position", "entry") as Vector2).x
	var exit: float = (dungeon.call("door_position", "exit") as Vector2).x
	var center := (entry + exit) * 0.5
	var ground: float = dungeon.call("ground_y_at", center)
	var px := center - 90.0
	player.global_position = Vector2(px, ground - 27.0)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	boss.global_position = Vector2(center + 130.0, ground)
	boss.set_physics_process(false)
	boss.visible = true
	boss.modulate = Color(1, 1, 1, 1)
	# Boss body origin sits on its feet? check with a quick reference shot.
	await _wait(0.4)
	await _shot("%s_base" % prefix)
	var scenarios: Array = _scenarios_for(biome)
	if scenarios.is_empty():
		scenarios = _scenarios_for(prefix.capitalize())
	for scenario in scenarios:
		var attack_name: String = scenario["name"]
		var method: String = scenario["method"]
		var offsets: Array = scenario["shots"]
		await _wait(float(scenario.get("before", 0.1)))
		if boss.has_method("_face_player_for_shot"):
			pass
		boss.call(method)
		var last := 0.0
		var n := 0
		for t in offsets:
			await _wait(float(t) - last)
			last = float(t)
			await _shot("%s_%s_%d" % [prefix, attack_name, n])
			n += 1
		await _wait(float(scenario.get("after", 0.8)))
	# Burning player visual (Sprite Fusion fire on the silhouette).
	if biome == "Desert" and player.has_method("show_burn_fx"):
		player.call("show_burn_fx", 1.6)
		await _wait(0.55)
		await _shot("%s_burn" % prefix)
		await _wait(0.3)
	game.queue_free()
	await process_frame
	quit(0)


func _scenarios_for(name: String) -> Array:
	match name:
		"Desert":
			return [
				{"name": "wave", "method": "_cast_flame_wave", "shots": [0.15, 0.5, 0.72, 1.0, 1.35, 1.8], "after": 1.0},
				{"name": "pillars", "method": "_cast_flame_pillars", "shots": [0.3, 0.7, 0.93, 1.08, 1.35, 1.7], "after": 1.2},
				{"name": "orbs", "method": "_shoot_burst", "shots": [0.15, 0.5, 1.0, 2.2], "after": 1.0},
				{"name": "burst", "method": "_phase_break", "shots": [0.1, 0.25, 0.5], "after": 0.6},
			]
		"Cemetery":
			return [
				{"name": "holy", "method": "_spawn_fire_column", "shots": [0.2, 0.55, 0.8, 0.95, 1.2], "after": 0.8},
				{"name": "burst", "method": "_shoot_burst", "shots": [0.1, 0.35, 0.7], "after": 0.8},
				{"name": "summon", "method": "_summon_wave", "shots": [0.25, 0.6, 1.2], "after": 1.0},
				{"name": "hole", "method": "_cast_black_hole", "shots": [0.5, 1.5, 3.0, 4.2, 4.55, 4.75, 5.0], "after": 1.2},
			]
		"Snow":
			return [
				{"name": "spikes", "method": "_spawn_spikes", "shots": [0.2, 0.6, 0.9, 1.3], "after": 1.0},
				{"name": "crystal", "method": "_spawn_crystal", "shots": [0.3, 0.9, 1.3, 1.8], "after": 1.2},
				{"name": "nova", "method": "_spawn_nova", "shots": [0.5, 1.4, 1.9, 2.1, 2.4], "after": 1.0},
				{"name": "orb", "method": "_shoot_burst", "shots": [0.2, 0.8, 1.6], "after": 0.8},
			]
		"Red Forest":
			return [
				{"name": "chain", "method": "_spawn_chain", "shots": [0.2, 0.55, 0.8, 1.1], "after": 1.0},
				{"name": "strike", "method": "_spawn_strike", "shots": [0.5, 1.0, 1.2, 1.7, 2.1, 2.6], "after": 1.0},
				{"name": "dash", "method": "_spawn_dash", "shots": [0.1, 0.2, 0.35, 0.6], "after": 0.8},
				{"name": "orb", "method": "_shoot_burst", "shots": [0.2, 0.6, 1.0], "after": 0.8},
			]
		"Meadow":
			return [
				{"name": "puddle", "method": "_spawn_puddle", "shots": [0.3, 0.9, 1.2, 1.8, 2.6], "after": 1.0},
				{"name": "orb", "method": "_shoot_burst", "shots": [0.2, 0.8, 1.6, 2.4], "after": 1.2},
			]
	return []


func _wait(seconds: float) -> void:
	if seconds <= 0.0:
		await process_frame
		return
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	var image := root.get_texture().get_image()
	if image != null:
		image.save_png("%s/%s.png" % [_out_dir, name])
		print("shot ", name)
