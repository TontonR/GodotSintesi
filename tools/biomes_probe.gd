extends SceneTree

## Headless probe for T-0123: long biome run sequence must be deterministic, never
## repeat the previous biome and never put snow directly next to desert.
## Run with: godot --headless --path . --script res://tools/biomes_probe.gd

const LAST_TILE := 1_000_000


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await physics_frame
	var map := game.get_node("map") as WorldGenerator
	var first := WorldBiomes.new(map)
	first.biome_index_at_tile(LAST_TILE)
	var runs: Array = first.get("_biome_runs")
	var resources: Array[Biome] = map.biomes
	var repeated := 0
	var seam := 0
	var bad_length := 0
	for i in runs.size():
		var length := int(runs[i]["length"])
		if length < map.min_biome_tiles or length > map.max_biome_tiles:
			bad_length += 1
		if i == 0:
			continue
		var previous := resources[int(runs[i - 1]["index"])]
		var current := resources[int(runs[i]["index"])]
		if previous == current:
			repeated += 1
		if WorldBiomes._is_climate_seam(previous, current):
			seam += 1
	var second := WorldBiomes.new(map)
	second.biome_index_at_tile(LAST_TILE)
	var runs2: Array = second.get("_biome_runs")
	var deterministic := runs.size() == runs2.size()
	if deterministic:
		for i in runs.size():
			if int(runs[i]["start"]) != int(runs2[i]["start"]) \
					or int(runs[i]["index"]) != int(runs2[i]["index"]) \
					or int(runs[i]["length"]) != int(runs2[i]["length"]):
				deterministic = false
				break
	var ok := repeated == 0 and seam == 0 and bad_length == 0 and deterministic \
		and int(runs[0]["index"]) == 0
	print("T-0123 runs=", runs.size(), " repeated=", repeated, " seam=", seam,
		" bad_length=", bad_length, " deterministic=", deterministic,
		" -> ", "PASS" if ok else "FAIL")
	game.queue_free()
	await physics_frame
	quit(0 if ok else 1)
