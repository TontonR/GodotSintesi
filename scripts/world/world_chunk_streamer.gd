class_name WorldChunkStreamer
extends RefCounted

## Chunks around the player (T-0114): which ones are built, which ones are
## painted, and when they are freed. Also the lock the castle dungeon takes on
## the world.
##
## Layout is the same as always: `_chunk_data` (only the ids and rows),
## `_loaded_chunks` (the painted `WorldChunk` nodes) and the last window of
## chunks, which is what tells a teleport from a normal step.

## Extra chunks kept loaded on each side: enemies do not disappear when
## crossing a seam (only chunks 2 further back are freed).
const KEEP_CHUNKS_SIDE := 2

var _world: WorldGenerator
var _biomes: WorldBiomes
var _terrain: WorldTerrain
var _decor: WorldDecor
var _structures: WorldStructures
var _spawns: WorldSpawns
var _persistence: WorldPersistence
var _builder: WorldChunkBuilder
## Handler of the facade for a broken crate (the signal carries the spawn id).
var _on_crate_broken: Callable

var _loaded_chunks: Dictionary = {}
var _chunk_data: Dictionary = {}
var _last_first: int = 999999
var _last_last: int = -999999
## True from `unload_all()` until `resume()`: the dungeon owns the screen and no
## chunk may be built in the meantime, not even from a stray `refresh_chunks()`.
var _unloaded := false


func _init(
		world: WorldGenerator,
		biomes: WorldBiomes,
		terrain: WorldTerrain,
		decor: WorldDecor,
		structures: WorldStructures,
		spawns: WorldSpawns,
		persistence: WorldPersistence,
		builder: WorldChunkBuilder,
		on_crate_broken: Callable
) -> void:
	_world = world
	_biomes = biomes
	_terrain = terrain
	_decor = decor
	_structures = structures
	_spawns = spawns
	_persistence = persistence
	_builder = builder
	_on_crate_broken = on_crate_broken


## Chunk data of the run, keyed by `Vector2i(chunk_x, 0)`.
func chunk_data() -> Dictionary:
	return _chunk_data


## Data of a chunk, built on demand: `next_structure_x` walks chunks that may
## not be painted yet.
func ensure_data(coord: Vector2i) -> Dictionary:
	if not _chunk_data.has(coord):
		_chunk_data[coord] = _builder.build(coord)
	return _chunk_data[coord]


# ==============================================================================
# STREAMING
# ==============================================================================
func update_chunks(force: bool) -> void:
	var player := _world.player
	if _unloaded or not player:
		return

	# Real view center (respects smoothing, drag and limits) and visible
	# width in world coordinates (viewport / zoom).
	var center_x := player.global_position.x
	var zoom_x := 1.0
	var camera := _world.camera_node()
	if camera:
		center_x = camera.get_screen_center_position().x
		zoom_x = camera.zoom.x
	var half_width := _world.get_viewport().get_visible_rect().size.x / zoom_x * 0.5
	# A teleport (dungeon exit, debug quick travel) moves the player before the
	# smoothed camera reaches it. Following that stale view would put `first`
	# back at the old spot and generate every chunk in between in one frame.
	if absf(center_x - player.global_position.x) > half_width + _world.load_margin_px:
		center_x = player.global_position.x
	var chunk_width_tiles := _world.chunk_width_tiles
	var chunk_width_px := float(chunk_width_tiles * WorldGenerator.TILE_SIZE)
	var first := floori((center_x - half_width - _world.load_margin_px) / chunk_width_px)
	var last := floori((center_x + half_width + _world.load_margin_px) / chunk_width_px)

	# The player's chunk is never unloaded.
	var current := floori(player.global_position.x / chunk_width_px)
	first = mini(first, current)
	last = maxi(last, current)
	# Keep neighboring chunks loaded even if the view no longer touches them.
	first -= KEEP_CHUNKS_SIDE
	last += KEEP_CHUNKS_SIDE
	# No chunk is generated to the left of the start: the world only grows
	# to the right, so nothing is spent on terrain the player never sees.
	first = maxi(first, 0)
	last = maxi(last, 0)

	if not force and first == _last_first and last == _last_last:
		return
	_last_first = first
	_last_last = last

	# Data first (only the visible ones + 1 to the right to anticipate).
	for x in range(first, last + 2):
		ensure_data(Vector2i(x, 0))

	for x in range(first, last + 1):
		var coord := Vector2i(x, 0)
		if not _loaded_chunks.has(coord):
			_load_chunk(coord)

	for coord in _loaded_chunks.keys():
		if coord.x < first or coord.x > last:
			_unload_chunk(coord)

	# Free data of chunks that are far away (outside first..last+1).
	for coord in _chunk_data.keys():
		if coord.x < first or coord.x > last + 1:
			_chunk_data.erase(coord)
	# Idem for the clamped heights (`_clamped_last` stays inside the terrain, so
	# the slope chain can be rebuilt without walking back to the start).
	_terrain.forget_heights_outside(first, last + 1)


## True when the chunk containing `world_x` is already instantiated. Used by the
## initial fall: without world below, the fall cannot end.
func is_ready_at(world_x: float) -> bool:
	var coord_x := floori(world_x / float(_world.chunk_width_tiles * WorldGenerator.TILE_SIZE))
	return _loaded_chunks.has(Vector2i(coord_x, 0))


## Loads the chunks around the player right now. The game root calls it after
## restoring a saved position, so the ground exists on the next frame. It does
## nothing while the world is unloaded for the castle: rebuilding there would
## paint the old terrain over the hall again (T-0102). Coming back from the
## castle is `resume()`.
func refresh() -> void:
	if _unloaded:
		return
	update_chunks(true)


## Hands the world back after `unload_all()`: releases the lock and builds the
## chunks around the player's current spot. Only `DungeonLayer` calls it.
func resume() -> void:
	_unloaded = false
	update_chunks(true)


## True while the castle displaced the world (chunks freed, streaming locked).
func is_unloaded() -> bool:
	return _unloaded


## Frees every loaded chunk but keeps the run (seed, `_chunk_data`, defeated,
## collected and broken ids), so `resume()` rebuilds the same world. Removing
## first and freeing after makes the terrain and its collision vanish this same
## frame: the dungeon scene is placed at the origin while the world is unloaded,
## so nothing can catch the player there. It also locks the streaming: only
## `resume()` can bring the chunks back.
func unload_all() -> void:
	_unloaded = true
	for coord in _loaded_chunks.keys():
		var chunk := _loaded_chunks.get(coord) as WorldChunk
		_loaded_chunks.erase(coord)
		if is_instance_valid(chunk):
			_world.remove_child(chunk)
			chunk.queue_free()


# ==============================================================================
# ONE CHUNK
# ==============================================================================
func _load_chunk(coord: Vector2i) -> void:
	var world := _world
	var data := ensure_data(coord)

	var tints: PackedColorArray = data.get("tints", PackedColorArray())
	var chunk: WorldChunk = world.chunk_scene.instantiate()
	chunk.name = "Chunk_%d" % coord.x
	chunk.position = Vector2(coord.x * world.chunk_width_tiles * WorldGenerator.TILE_SIZE, 0)
	world.add_child(chunk)
	var wall := PackedInt32Array()
	if coord.x == 0 and world.left_wall_tiles > 0:
		wall = _terrain.left_wall()
	# Ground art, rows and grass come from the chunk's biome; the generator's
	# exports are the fallback for any biome that does not set them.
	var biome := _biomes.biome_for_chunk(coord.x)
	var ground_set := world.solid_tile_set
	var ground_grass := world.grass_tile_set
	var surface_row := WorldChunk.ROW_SURFACE
	var fill_row := WorldChunk.ROW_FILL
	if biome != null:
		if biome.ground_tile_set != null:
			ground_set = biome.ground_tile_set
		surface_row = biome.ground_surface_row
		fill_row = biome.ground_fill_row
		if not biome.has_grass:
			ground_grass = null
	chunk.paint(
		data["heights"],
		data["edge_left"],
		data["edge_right"],
		data["edge_right_next"],
		ground_set,
		world.tile_source_id,
		world.tile_atlas_origin,
		ground_grass,
		world.chunk_height_tiles,
		world.swap_left_right,
		tints,
		wall,
		surface_row,
		fill_row
	)
	_spawn_chunk_entities(chunk, data)
	_loaded_chunks[coord] = chunk


func _unload_chunk(coord: Vector2i) -> void:
	var chunk := _loaded_chunks.get(coord) as WorldChunk
	if is_instance_valid(chunk):
		chunk.queue_free()
	_loaded_chunks.erase(coord)


func _spawn_chunk_entities(chunk: WorldChunk, data: Dictionary) -> void:
	var world := _world
	# Decor first: each sprite is moved to index 0, so they stay behind Solid and
	# GrassPaint. Their bottom edge rests on the surface row (same height as the
	# grass) and they have no collision.
	_decor.spawn(chunk, data)

	# Structures go behind the decor (moved to index 0 after it): big ruins that
	# read as background. Type 2 ruins also put a few light, solid blocks in front
	# of the dark wall, so the player can climb on the rubble.
	var structures_here: Array = data.get("structures", [])
	_structures.spawn(chunk, data)

	# Breakable crates of the ruins (T-0076): on the ground row, in front of the
	# dark wall. Broken ones are skipped through their persisted id.
	if world.crate_scene != null:
		for entry in structures_here:
			for crate_entry in entry.get("crates", []):
				var crate_id: String = crate_entry["id"]
				if _persistence.is_broken(crate_id):
					continue
				var crate := world.crate_scene.instantiate() as BreakableBlock
				if crate == null:
					continue
				var tile_x := int(crate_entry["x"])
				crate.name = "Crate_%s" % crate_id.replace(":", "_")
				crate.spawn_id = crate_id
				crate.position = Vector2(
					tile_x * WorldGenerator.TILE_SIZE,
					int(data["heights"][tile_x]) * WorldGenerator.TILE_SIZE
				)
				chunk.entities.add_child(crate)
				crate.broken.connect(_on_crate_broken)

	_spawns.spawn_enemies(chunk, data)
	_spawns.spawn_coins(chunk, data)
	_spawns.spawn_consumables(chunk, data)
