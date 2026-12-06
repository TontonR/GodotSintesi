class_name WorldChunkBuilder
extends RefCounted

## Builds the data of one chunk (T-0114): heights, edges, biome tints and the
## rolls of everything that lives in it.
##
## The order of the rolls is the world's seed and must not change: one RNG per
## chunk (seed + chunk coordinates), then enemies → coins → decor → structures.
## Each module always consumes its rolls, even for what it discards, so the rest
## of the chunk never moves.

const WARRIOR_SCENE := preload("res://scenes/enemies/no_honour_warrior.tscn")

var _world: WorldGenerator
var _biomes: WorldBiomes
var _terrain: WorldTerrain
var _spawns: WorldSpawns
var _decor: WorldDecor
var _structures: WorldStructures


func _init(
		world: WorldGenerator,
		biomes: WorldBiomes,
		terrain: WorldTerrain,
		spawns: WorldSpawns,
		decor: WorldDecor,
		structures: WorldStructures
) -> void:
	_world = world
	_biomes = biomes
	_terrain = terrain
	_spawns = spawns
	_decor = decor
	_structures = structures


func build(coord: Vector2i) -> Dictionary:
	var width := _world.chunk_width_tiles
	var clamped := _terrain.clamped_heights_for(coord.x)
	var heights := PackedInt32Array()
	heights.resize(width)
	for i in range(width):
		heights[i] = clamped[i + 1]
	# Grass colors for the tint pass (the terrain modifiers are already
	# baked into the clamped heights).
	var biome_data := _biomes.chunk_biome_data(coord.x)
	# Neighbor heights to choose the left/right edge tiles.
	var edge_left := clamped[0]
	var edge_right := clamped[width + 1]
	# Height of the next column: the chunk paints an extra column to
	# cover the 1 px gap between two chunks' layers.
	var edge_right_next := _terrain.height_at(coord.x * width + width + 1)

	# Same seed + same chunk = same spawns.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%d" % [_world.current_seed(), coord.x, coord.y])

	# Biome enemies; if it does not define any, those from the general list.
	var biome := _biomes.biome_for_chunk(coord.x)
	var enemies := _spawns.roll_enemies(coord, biome, heights, rng)
	var coins := _spawns.roll_coins(coord, heights, rng)
	# World consumables use their own RNG: they are added without moving the
	# decor or the structures that come after.
	var consumables := _spawns.roll_consumables(coord, heights)
	# Decor is rolled after enemies and coins so their positions never change.
	var decor := _decor.roll(coord, biome, rng)

	# Structures are rolled last so enemies, coins and decor keep their positions.
	# The biome decides the count; a chunk of a biome with 0 places nothing.
	var structures_here := _structures.roll(coord, biome, heights, enemies, rng)
	# Abandoned ruins (pattern structures) house 1..2 knights inside their span.
	for s_idx in structures_here.size():
		var s_entry: Dictionary = structures_here[s_idx]
		if s_entry.get("cells", []).is_empty():
			continue
		var center_x := int(s_entry["x"])
		var span_half := maxi(int(s_entry["half"]) - 1, 1)
		var w_count := rng.randi_range(1, 2)
		for k in w_count:
			var tile_x := clampi(center_x + rng.randi_range(-span_half, span_half), 1, width - 2)
			enemies.append({
				"id": "e:%d:%d:r%d_%d" % [coord.x, coord.y, s_idx, k],
				"scene": WARRIOR_SCENE,
				"position": Vector2(tile_x * WorldGenerator.TILE_SIZE, heights[tile_x] * WorldGenerator.TILE_SIZE),
			})
	# Level the footprint of the structures that ask for it (tents): the span goes
	# flat at its highest column before the chunk is painted, so the sprite is
	# never buried by a slope. Enemies and coins inside move up with the ground.
	for entry in structures_here:
		if not bool(entry.get("flatten", false)):
			continue
		var span_half := int(entry["half"])
		var flat := int(entry["y"])
		for dx in range(-span_half, span_half + 1):
			var tile := clampi(int(entry["x"]) + dx, 0, width - 1)
			flat = mini(flat, int(heights[tile]))
		for dx in range(-span_half, span_half + 1):
			heights[clampi(int(entry["x"]) + dx, 0, width - 1)] = flat
		entry["y"] = flat
		_spawns.level_entities(enemies, coins, consumables, int(entry["x"]), span_half, flat)
	# Nothing grows inside a ruin: decor under its span is dropped.
	if not structures_here.is_empty():
		decor = _decor.outside_structures(decor, structures_here)
	# The spawn chunk always has its cushion bush under the player (T-0120).
	if coord == Vector2i.ZERO:
		decor = _decor.with_spawn_cushion(decor, biome)

	return {
		"heights": heights,
		"edge_left": edge_left,
		"edge_right": edge_right,
		"edge_right_next": edge_right_next,
		"enemies": enemies,
		"coins": coins,
		"consumables": consumables,
		"decor": decor,
		"structures": structures_here,
		"biome": biome,
		"tints": biome_data["tints"],
	}
