class_name WorldGenerator
extends Node
## Procedural world by chunks. Owns the terrain height chain, the chunk
## streaming loop and the public API. Biome logic lives in WorldBiomeManager,
## decor selection/tinting in WorldDecorManager and entity spawning in
## WorldSpawner — each managed as a RefCounted, instantiated in _ready.

## Tile size in pixels. The only place where it is defined.
const TILE_SIZE := 16
## The mountain base band darkens the biome's forest color by this factor
## (the meadow's `#283D43` comes out of `forest_color` darkened 0.35).
const MOUNTAIN_BASE_DARKENING := 0.35
@export_group("World")
## World seed; 0 = random per run.
@export var world_seed: int = 0
## Width of each chunk in tiles.
@export var chunk_width_tiles: int = 256
## World bottom row. Terrain fills up to here. Must be greater than max_height.
@export var chunk_height_tiles: int = 140
## Flat tiles at the start so the player spawns safely.
@export var safe_start_tiles: int = 15
## Tiles the player, the spawn bush and the 0 m mark sit behind
## `safe_start_tiles`, so the flat start keeps going to the right of the bush
## and the spawn walk-out never meets a terrain step. 0 = old spawn;
## terrain generation does not change.
@export var spawn_back_tiles: int = 8
## Transition tiles between the flat start and the noise.
@export var start_blend_tiles: int = 24
## Extra margin in pixels to load the neighboring chunk before seeing it.
@export var load_margin_px: float = 96.0
## Height above the ground where the player spawns, in tiles.
@export var player_spawn_height_tiles: int = 6

@export_group("Terrain")
## Average ground height in tiles (the row grows downward).
@export var base_height: int = 60
## Maximum height variation; higher = bigger mountains.
@export var height_amplitude: float = 20.0
## Noise frequency; lower = wider mountains.
@export var noise_frequency: float = 0.007
@export var noise_octaves: int = 4
@export var noise_gain: float = 0.45
## Minimum ground row (highest peak). Do not go below 0.
@export var min_height: int = 5
## Maximum ground row (deepest valley).
@export var max_height: int = 110
## Maximum rise/drop between two neighboring columns, in tiles.
@export var max_step_tiles: int = 1

@export_group("Tiles")
## TileSet with the 3x3 atlas (surface, fill and reserved).
@export var solid_tile_set: TileSet
## Grass TileSet painted over the surface.
@export var grass_tile_set: TileSet
@export var tile_source_id: int = 0
## Atlas coordinate of tile 1 (top-left corner of the 3x3 block).
@export var tile_atlas_origin: Vector2i = Vector2i(0, 0)
## Enable if the left/right edges come out swapped.
@export var swap_left_right: bool = false

@export_group("Left wall")
## Columns painted left of tile 0 as a mountain.
@export var left_wall_tiles: int = 56
## First columns of the wall you can climb (1 tile each).
@export var left_wall_climb_tiles: int = 2
## Rows each wall column rises after the climbable stretch.
@export var left_wall_step_rows: int = 4

@export_group("Enemies")
## Enemy scene list (fallback if a biome does not define its own).
@export var enemy_scenes: Array[PackedScene] = [
	preload("res://scenes/enemies/orc.tscn"),
	preload("res://scenes/enemies/mutant_toad.tscn"),
	preload("res://scenes/enemies/werewolf.tscn"),
	preload("res://scenes/enemies/slime.tscn"),
	preload("res://scenes/enemies/skeleton.tscn"),
	preload("res://scenes/enemies/archer.tscn")
]
## Base counts per chunk, in the same order as the scenes.
@export var enemy_counts_per_chunk: Array[int] = [4, 2, 1, 2, 2, 2]

@export_group("Biomes")
## World biomes; the first one is the safe zone.
@export var biomes: Array[Biome] = [
	preload("res://resources/world/biomes/pradera.tres"),
	preload("res://resources/world/biomes/bosque_rojo.tres"),
	preload("res://resources/world/biomes/nieve.tres"),
	preload("res://resources/world/biomes/desierto.tres"),
	preload("res://resources/world/biomes/cementerio.tres")
]
## Frequency of the noise that distributes biomes (per chunk).
@export var biome_frequency: float = 0.12
## Biome noise contrast; higher = extremes more frequent.
@export var biome_contrast: float = 2.0
## Lengths of the biome runs are rounded to this many tiles (0 = one chunk).
@export var biome_sector_tiles: int = 0
## Shortest a biome can last before it may change (avoids micro-biomes).
@export var min_biome_tiles: int = 384
## Longest a biome can last before it has to change (avoids endless ones).
@export var max_biome_tiles: int = 1536
## Blocks the color transition between biomes lasts (0 = one full chunk).
@export var biome_transition_tiles: int = 0
## Nodes (Sprite2D) of the background forests, tinted by the biome's `forest_color`.
@export var forest_tint_paths: Array[NodePath] = [
	^"../far_forest/Sprite2D",
	^"../near_forest/Sprite2D",
]
## Nodes (Sprite2D) of the mountain's vegetation layer: the biome's
## `vegetation_color`, or its `forest_color` when that one is transparent.
@export var vegetation_tint_paths: Array[NodePath] = [
	^"../mountains/Sprite2DGreen",
]
## Nodes (Sprite2D) of the mousonntain rock, which use the biome's `rock_color`.
@export var rock_tint_paths: Array[NodePath] = [
	^"../mountains/Sprite2D",
]
## Nodes (Sprite2D) of the mountain snow cap.
@export var snow_tint_paths: Array[NodePath] = [
	^"../mountains/Sprite2DSnow",
]
## Nodes (ColorRect) of the band under the mountains: they take a dark
## shade of the biome's `foressont_color`.
@export var base_tint_paths: Array[NodePath] = [
	^"../mountains/MountainBase",
]

@export_group("Spawns")
## Margin in tiles to avoid spawning glued to the chunk edge.
@export var enemy_spawn_margin_tiles: int = 2
## Safe margin tiles after the player spawn before the first enemy.
@export var enemy_safe_gap_tiles: int = 20
## Initial chunks with fewer enemies.
@export var enemy_ramp_first_chunks: int = 2
## Enemy multiplier in the first chunks.
@export var enemy_ramp_first_multiplier: float = 0.5
## Linear multiplier increase per chunk beyond the initial stretch (T-0205).
@export var enemy_ramp_per_chunk: float = 0.05
## Cap on the per-chunk enemy multiplier (linear growth stops here, T-0210).
@export var enemy_ramp_max_multiplier: float = 10.0

@export_group("Coins")
@export var coin_scene: PackedScene = preload("res://scenes/collectables/coin.tscn")
@export var coins_per_chunk: int = 2
## Height above the ground where coins spawn.
@export var coin_spawn_height: float = 40.0
@export_group("Consumables")
## Pickup scene for the consumables found on the map (the legacy root
## `item_pickup.tscn`, the same one enemy drops use).
@export var consumable_scene: PackedScene = preload("res://item_pickup.tscn")
## Chance (0-1) that a chunk carries one consumable resting on its ground.
## 0 disables world consumables.
@export_range(0.0, 1.0, 0.05) var consumable_chance_per_chunk: float = 0.4
## Consumables it can place; empty uses the same potions and tonics the crates
## drop (`BreakableBlock.CONSUMABLE_PATHS`).
@export var consumable_pool: Array[Items] = []
## Height above the ground where the consumable appears: it falls and settles
## with the pickup's own physics.
@export var consumable_spawn_height: float = 24.0
@export_group("Decor")
## Decor names the biomes use in `Biome.decor_kinds` (same order as arrays below).
@export var decor_names: Array[String] = [
	"bush_1", "bush_2", "tree", "tree_dead", "rock_1", "rock_2"
]
## Textures in `assets/map/decor`.
@export var decor_textures: Array[Texture2D] = [
	preload("res://assets/map/decor/Bush/bush_1.png"),
	preload("res://assets/map/decor/Bush/bush_2.png"),
	preload("res://assets/map/decor/Tree/tree.png"),
	preload("res://assets/map/decor/Tree/tree_dead.png"),
	preload("res://assets/map/decor/Rock/rock_1.png"),
	preload("res://assets/map/decor/Rock/rock_2.png"),
]
## Whether each texture takes the biome tint (same order).
@export var decor_tinted: Array[bool] = [true, true, true, false, false, false]
## Sprite scale (same order).
@export var decor_scales: Array[float] = [1.9, 1.9, 1.8, 1.8, 1.7, 1.7]
## Draw order inside the chunk; negative values go behind the grass row.
@export var decor_z_index: Array[int] = [0, 0, 0, 0, -1, -1]
## Bushes wobble and drop leaves while the player walks through them.
@export var decor_sways: Array[bool] = [true, true, false, false, false, false]
## Fallback weights for biomes without `decor_kinds`.
@export var decor_weights: Array[int] = [4, 4, 1, 1, 2, 2]
## Fallback decor per chunk for biomes without `decor_per_chunk`.
@export var decor_per_chunk: int = 16
## Margin in tiles to keep decor away from the chunk edges.
@export var decor_margin_tiles: int = 2
## Minimum gap in tiles between two decor props of the same chunk.
@export var decor_min_gap_tiles: int = 3
## Radius where a bush starts to bend and drop leaves (px).
@export var decor_sway_radius_px: float = 48.0

@export_group("Structures")
## Structures the biomes can name in `Biome.structure_kinds` (by `display_name`).
@export var structures: Array[WorldStructure] = [
	preload("res://resources/world/structures/tower_test.tres"),
	preload("res://resources/world/structures/ruin_test.tres"),
	preload("res://resources/world/structures/tent_test.tres"),
	preload("res://resources/world/structures/shop_test.tres")
]
## Minimum gap in tiles between two structures of the same chunk.
@export var structure_min_gap_tiles: int = 3

@export_group("Breakables")
## Crate scene spawned inside the type 2 ruins (T-0076).
@export var crate_scene: PackedScene = preload("res://scenes/world/breakable_block.tscn")
## Crates rolled per ruin; 0 disables them.
@export var crates_per_ruin: int = 2

@export_group("Chunks")
@export var chunk_scene: PackedScene = preload("res://scenes/world/chunk.tscn")

@onready var player: CharacterBody2D = get_parent().get_node_or_null("player")
@onready var _template_solid: TileMapLayer = get_node_or_null("solid_map_layer")
@onready var _template_grass: TileMapLayer = get_node_or_null("grass_map_layer")

## Ground heights from the noise chain (`world_terrain.gd`).
var _terrain: WorldTerrain
var _seed: int = 0
var _camera: Camera2D
## Kills, coins, crates and purchases of the run (`world_persistence.gd`).
var _persistence: WorldPersistence
var _forest_tint_nodes: Array[CanvasItem] = []
var _vegetation_tint_nodes: Array[CanvasItem] = []
var _rock_tint_nodes: Array[CanvasItem] = []
var _snow_tint_nodes: Array[CanvasItem] = []
var _base_tint_nodes: Array[ColorRect] = []
var _last_biome_tile: int = -999999
## Biome runs, transitions and the ambient windows (`world_biomes.gd`).
var _biomes: WorldBiomes
## Decor kinds, tints and sprites (`world_decor.gd`).
var _decor: WorldDecor
## Enemies and coins of each chunk (`world_spawns.gd`).
var _spawns: WorldSpawns
## Structures and their tints (`world_structures.gd`).
var _structures: WorldStructures
## Assembly of one chunk's data (`world_chunk_builder.gd`).
var _builder: WorldChunkBuilder

## Sub-managers (RefCounted, rebuilt per run).
var _biome: WorldBiomeManager
var _decor_manager: WorldDecorManager
var _spawner: WorldSpawner


func _ready() -> void:
	add_to_group("world_generator")
	# What the run remembers: killed enemies, taken coins, crates, purchases.
	_persistence = WorldPersistence.new()
	# The old layer stays in game.tscn as a TileSet template.
	if solid_tile_set == null and _template_solid:
		solid_tile_set = _template_solid.tile_set
	if grass_tile_set == null and _template_grass:
		grass_tile_set = _template_grass.tile_set

	_seed = world_seed if world_seed != 0 else randi()
	if SaveGame.pending_seed != 0:
		_seed = SaveGame.pending_seed
		SaveGame.pending_seed = 0
	if SaveGame.pending_load:
		_seed = int(SaveGame.data.get("seed", _seed))
		_persistence.restore(SaveGame.data)
	# Biome runs and blends in their own module; the exports stay here.
	# It may already exist: `DayNightCycle` asks for the sky in its own `_ready`,
	# which runs before this one and long before the seed is resolved.
	if _biomes == null:
		_biomes = WorldBiomes.new(self)
	else:
		_biomes.configure_noise()
	# Terrain heights: noise, clamped chain and painted left wall.
	_terrain = WorldTerrain.new(self, _biomes)
	# Decor rolls, biome tints and their sprites.
	_decor = WorldDecor.new(self, _biomes)
	# Enemies and coins; both report their kills/takes back to the facade.
	_spawns = WorldSpawns.new(self, _persistence, _on_enemy_died, _on_coin_collected)
	# Structures share the decor tint cache for their moss.
	_structures = WorldStructures.new(self, _decor)
	# Order of the rolls per chunk: enemies, coins, decor, structures.
	_builder = WorldChunkBuilder.new(self, _biomes, _terrain, _spawns, _decor, _structures)
	# Painted chunks, streaming window and the dungeon's lock on the world.
	_streamer = WorldChunkStreamer.new(
		self, _biomes, _terrain, _decor, _structures, _spawns, _persistence, _builder,
		_on_crate_broken
	)

	if player:
		_camera = player.get_node_or_null("Camera2D") as Camera2D
		var spawn_x := spawn_world_x()
		var spawn_y := _terrain.height_at(spawn_tile_x()) * TILE_SIZE - player_spawn_height_tiles * TILE_SIZE
		player.position = Vector2(spawn_x, spawn_y)

	for path in forest_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_forest_tint_nodes.append(node)
	for path in vegetation_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_vegetation_tint_nodes.append(node)
	for path in rock_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_rock_tint_nodes.append(node)
	for path in snow_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_snow_tint_nodes.append(node)
	for path in base_tint_paths:
		var node := get_node_or_null(path) as ColorRect
		if node:
			_base_tint_nodes.append(node)

	_streamer.update_chunks(true)
	_update_biome_tint(true)
	# The spawn follows the painted surface: a structure that leveled its
	# footprint changed the rows after the first estimate above.
	if player:
		var settled_x := spawn_world_x()
		player.position.y = ground_y_at(settled_x) - player_spawn_height_tiles * TILE_SIZE


func _process(_delta: float) -> void:
	if player:
		_keep_player_inside_world()
		_streamer.update_chunks(false)
		_update_biome_tint(false)


# ==============================================================================
# MANAGERS SETUP
# ==============================================================================

func _build_biome_manager() -> void:
	_biome = WorldBiomeManager.new()
	_biome.biomes = biomes
	_biome.chunk_width_tiles = chunk_width_tiles
	_biome.transition_tiles = biome_transition_tiles
	_biome.min_biome_tiles = min_biome_tiles
	_biome.max_biome_tiles = max_biome_tiles
	_biome.biome_sector_tiles = biome_sector_tiles
	_biome.biome_contrast = biome_contrast
	_biome.setup(_seed, biome_frequency)
	for path in forest_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_biome.forest_tint_nodes.append(node)
	for path in rock_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_biome.rock_tint_nodes.append(node)
	for path in snow_tint_paths:
		var node := get_node_or_null(path) as CanvasItem
		if node:
			_biome.snow_tint_nodes.append(node)
	for path in base_tint_paths:
		var node := get_node_or_null(path) as ColorRect
		if node:
			_biome.base_tint_nodes.append(node)


func _build_decor_manager() -> void:
	_decor_manager = WorldDecorManager.new()
	_decor_manager.decor_names = decor_names
	_decor_manager.decor_textures = decor_textures
	_decor_manager.decor_tinted = decor_tinted
	_decor_manager.decor_scales = decor_scales
	_decor_manager.decor_z_index = decor_z_index
	_decor_manager.decor_sways = decor_sways
	_decor_manager.decor_weights = decor_weights
	_decor_manager.biome_manager = _biome


func _build_spawner() -> void:
	_spawner = WorldSpawner.new()
	_spawner.enemy_scenes = enemy_scenes
	_spawner.enemy_counts_per_chunk = enemy_counts_per_chunk
	_spawner.coin_scene = coin_scene
	_spawner.crate_scene = crate_scene
	_spawner.structures = structures
	_spawner.chunk_width_tiles = chunk_width_tiles
	_spawner.enemy_spawn_margin_tiles = enemy_spawn_margin_tiles
	_spawner.enemy_safe_gap_tiles = enemy_safe_gap_tiles
	_spawner.enemy_ramp_first_chunks = enemy_ramp_first_chunks
	_spawner.enemy_ramp_first_multiplier = enemy_ramp_first_multiplier
	_spawner.enemy_ramp_per_chunk = enemy_ramp_per_chunk
	_spawner.enemy_ramp_max_multiplier = enemy_ramp_max_multiplier
	_spawner.coins_per_chunk = coins_per_chunk
	_spawner.coin_spawn_height = coin_spawn_height
	_spawner.crates_per_ruin = crates_per_ruin
	_spawner.structure_min_gap_tiles = structure_min_gap_tiles
	_spawner.decor_sway_radius_px = decor_sway_radius_px
	_spawner.decor_manager = _decor_manager


# ==============================================================================
# TERRAIN HEIGHT
# ==============================================================================
## The world only grows to the right. Left of tile 0 there is no chunk, only the
## painted mountain, so the last column of the wall is the hard stop: the player
## can climb its foot but never walks off the painted terrain.
func _keep_player_inside_world() -> void:
	var min_x := TILE_SIZE
	if left_wall_tiles > 0:
		min_x = -maxi(left_wall_tiles - 1, 0) * TILE_SIZE
	if player.global_position.x < min_x:
		player.global_position = Vector2(min_x, player.global_position.y)
		player.velocity.x = maxf(player.velocity.x, 0.0)


## Chunk index (x) containing `world_x`; chunks only grow to the right.
func chunk_at_world_x(world_x: float) -> int:
	return maxi(floori(world_x / float(chunk_width_tiles * TILE_SIZE)), 0)


## Camera the streaming follows (the player's camera), if any.
func camera_node() -> Camera2D:
	return _camera


## Next structure to the right of `world_x`: its center X in pixels, or -1 when
## `search_chunks` chunks ahead have none. Dungeon doors are structures, so they
## count here too. Generates the chunk data it looks at.
func next_structure_x(world_x: float, search_chunks: int = 64) -> float:
	var first := chunk_at_world_x(world_x)
	for i in range(search_chunks):
		var coord := Vector2i(first + i, 0)
		var data := _streamer.ensure_data(coord)
		# Nearest one to the right inside this chunk: structures and doors roll
		# in no X order, so the first match is not necessarily the closest.
		var nearest := -1.0
		for entry in data["structures"]:
			var x := (coord.x * chunk_width_tiles + int(entry["x"])) * TILE_SIZE + TILE_SIZE * 0.5
			if x > world_x + 1.0 and (nearest < 0.0 or x < nearest):
				nearest = x
		if nearest >= 0.0:
			return nearest
	return -1.0


## Resource of the dungeon door. Its scene is the only structure that carries
## `DungeonEntrance`, so the path is what the castle key looks for; renaming the
## tower inside its `.tres` does not matter, but swapping the resource does.
const CASTLE_DOOR_STRUCTURE_PATH := "res://resources/world/structures/tower_test.tres"

## Next castle door to the right of `world_x`: its center X in pixels, or -1 when
## `search_chunks` chunks ahead have none. Unlike `next_structure_x()` it skips
## the ruin, the tent and the stall, which is what the `KP .` debug key wants.
func next_castle_door_x(world_x: float, search_chunks: int = 64) -> float:
	var first := chunk_at_world_x(world_x)
	for i in range(search_chunks):
		var coord := Vector2i(first + i, 0)
		var data := _streamer.ensure_data(coord)
		var nearest := -1.0
		for entry in data["structures"]:
			var structure: WorldStructure = entry["structure"]
			if structure == null or structure.resource_path != CASTLE_DOOR_STRUCTURE_PATH:
				continue
			var x := (coord.x * chunk_width_tiles + int(entry["x"])) * TILE_SIZE + TILE_SIZE * 0.5
			if x > world_x + 1.0 and (nearest < 0.0 or x < nearest):
				nearest = x
		if nearest >= 0.0:
			return nearest
	return -1.0


## Ground Y in pixels at `world_x`, i.e. the top row of that column. Used by the
## debug quick travel, the blood fallback, the ambient weather and the spawn.
## A generated chunk answers with its painted rows, because structures that
## level their footprint (tents) change them: the unflattened noise height left
## the spawn and the VFX a few pixels off the real surface.
func ground_y_at(world_x: float) -> float:
	var tile_x := floori(world_x / float(TILE_SIZE))
	if tile_x >= 0 and _streamer != null:
		var chunk_x := floori(float(tile_x) / float(chunk_width_tiles))
		var data: Dictionary = _streamer.chunk_data().get(Vector2i(chunk_x, 0), {})
		var heights: PackedInt32Array = data.get("heights", PackedInt32Array())
		var local := tile_x - chunk_x * chunk_width_tiles
		if local >= 0 and local < heights.size():
			return float(heights[local] * TILE_SIZE)
	return float(_terrain.height_at(tile_x) * TILE_SIZE)


# ==============================================================================
# BIOMES (delegated to `WorldBiomes`)
# ==============================================================================
## These queries are the only part of the world that other nodes may ask for
## before this node's `_ready` (the day/night cycle reads the sky in its own),
## so the module is built on first use instead of there.
func _biomes_or_create() -> WorldBiomes:
	if _biomes == null:
		_biomes = WorldBiomes.new(self)
	return _biomes


## Biome of the block containing `world_x`; used by the ambient VFX.
func biome_at_world_x(world_x: float) -> Biome:
	return _biomes_or_create().biome_at_world_x(world_x)


## Blended biome tint at `world_x` for a channel ("grass", "forest", ...).
func biome_color_at_world_x(world_x: float, channel: String = "grass") -> Color:
	var tile_x := floori(world_x / float(TILE_SIZE))
	return _biomes_or_create().biome_color_at_tile(tile_x, channel)


## Raw share (0..1) of the transition window that belongs to `ambient`.
func ambient_amount_at_world_x(world_x: float, ambient: String) -> float:
	return _biomes_or_create().ambient_amount_at_world_x(world_x, ambient)


## Hard snow-cover edge: 1 once `AMBIENT_SHARE_CUTOFF` of the window is `ambient`.
func ambient_share_at_world_x(world_x: float, ambient: String) -> float:
	return _biomes_or_create().ambient_share_at_world_x(world_x, ambient)


## Density multiplier of the ambient, blended over the transition window.
func ambient_density_at_world_x(world_x: float, ambient: String) -> float:
	return _biomes_or_create().ambient_density_at_world_x(world_x, ambient)


## Fog density of the biome at `world_x`, blended at the seam (T-0146).
func fog_density_at_world_x(world_x: float) -> float:
	return _biomes_or_create().fog_density_at_world_x(world_x)


## Rain density of the biome at `world_x`, blended at the seam (T-0203).
func rain_density_at_world_x(world_x: float) -> float:
	return _biomes_or_create().rain_density_at_world_x(world_x)


## Open-sky leaf tint of the biome at `world_x`; transparent = autumn palette.
func ambient_leaf_color_at_world_x(world_x: float) -> Color:
	return _biomes_or_create().ambient_leaf_color_at_world_x(world_x)


## Sky colour of the biome at `world_x`; `DayNightCycle` uses it as its day colour.
func sky_color_at_world_x(world_x: float) -> Color:
	return _biomes_or_create().sky_color_at_world_x(world_x)


## Screen filter of the biome at `world_x` (tint, edge halo and heat wobble),
## blended like the terrain colours. Used by the `biome_screen_filter` layer.
func screen_filter_at_world_x(world_x: float) -> Dictionary:
	return _biomes_or_create().screen_filter_at_world_x(world_x)


## Start X (pixels) of the next biome run to the right of `world_x`.
func next_biome_start_x(world_x: float) -> float:
	return _biomes_or_create().next_biome_start_x(world_x)


# ==============================================================================
# CHUNK STREAMING
# ==============================================================================
## True when the chunk containing `world_x` is already instantiated. Used by the
## initial fall: without world below, the fall cannot end.
func is_ready_at(world_x: float) -> bool:
	return _streamer != null and _streamer.is_ready_at(world_x)


## Loads the chunks around the player right now. The game root calls it after
## restoring a saved position, so the ground exists on the next frame. It does
## nothing while the world is unloaded for the castle: rebuilding there would
## paint the old terrain over the hall again (T-0102).
func refresh_chunks() -> void:
	if _streamer == null:
		return
	_streamer.refresh()


## Hands the world back after `unload_chunks()`: releases the lock and builds
## the chunks around the player's current spot. Only `DungeonLayer` calls it.
func resume_streaming() -> void:
	if _streamer == null:
		return
	_streamer.resume()


## True while the castle displaced the world (chunks freed, streaming locked).
func is_unloaded() -> bool:
	return _streamer != null and _streamer.is_unloaded()


## Frees every loaded chunk but keeps the run (seed, chunk data, defeated,
## collected and broken ids), so `resume_streaming()` rebuilds the same world.
func unload_chunks() -> void:
	if _streamer == null:
		return
	_streamer.unload_all()
## Painted chunks, streaming window and the dungeon's lock on the world.
var _streamer: WorldChunkStreamer


## Seed of this run; the save stores it to rebuild the same world.
## Tile column where the player, the spawn bush and the 0 m mark sit.
func spawn_tile_x() -> int:
	return clampi(safe_start_tiles - spawn_back_tiles, 0, chunk_width_tiles - 1)


## World X of the spawn point: centre of `spawn_tile_x()`.
func spawn_world_x() -> float:
	return float(spawn_tile_x()) * float(TILE_SIZE) + float(TILE_SIZE) * 0.5


## Blocks (tiles) traveled from the spawn point; negative behind it.
func meters_at(world_x: float) -> int:
	return floori((world_x - spawn_world_x()) / float(TILE_SIZE))


func current_seed() -> int:
	return _seed


## Spawn ids that must survive a save/load (killed enemies, taken coins).
func save_persistent_state() -> Dictionary:
	return _persistence.to_dictionary()


## True when that merchant item was bought earlier in this run (T-0104).
func is_item_sold(spawn_id: String, item_path: String) -> bool:
	return _persistence.is_item_sold(spawn_id, item_path)


## Remembers a purchase: survives a chunk unload and the save.
func mark_item_sold(spawn_id: String, item_path: String) -> void:
	_persistence.mark_item_sold(spawn_id, item_path)


## Applies the current biome tint to the background forests, the mountain
## stone and the band under the mountains. Updated when the block changes,
## not the chunk, so the change is continuous.
func _update_biome_tint(force: bool) -> void:
	if (_forest_tint_nodes.is_empty() and _vegetation_tint_nodes.is_empty() and _rock_tint_nodes.is_empty() and _snow_tint_nodes.is_empty() and _base_tint_nodes.is_empty()) or not player:
		return
	var tile_x := floori(player.global_position.x / float(TILE_SIZE))
	if not force and tile_x == _last_biome_tile:
		return
	_last_biome_tile = tile_x
	var forest := _biomes.biome_color_at_tile(tile_x, "forest")
	var vegetation := _biomes.biome_color_at_tile(tile_x, "vegetation")
	var rock := _biomes.biome_color_at_tile(tile_x, "rock")
	var snow := _biomes.biome_color_at_tile(tile_x, "snow")
	for node in _forest_tint_nodes:
		node.modulate = forest
	for node in _vegetation_tint_nodes:
		node.modulate = vegetation
	for node in _rock_tint_nodes:
		node.modulate = rock
	# Snow cap: can be brighter than white (values above 1) so a snowy peak
	# reads as snow instead of as tinted rock.
	for node in _snow_tint_nodes:
		node.modulate = snow
	var base := forest.darkened(MOUNTAIN_BASE_DARKENING)
	for node in _base_tint_nodes:
		node.color = base


func _on_enemy_died(spawn_id: String) -> void:
	_persistence.mark_defeated(spawn_id)


func _on_coin_collected(spawn_id: String) -> void:
	_persistence.mark_collected(spawn_id)


## A broken crate stays broken for the rest of the run, like a defeated enemy.
func _on_crate_broken(spawn_id: String) -> void:
	_persistence.mark_broken(spawn_id)
