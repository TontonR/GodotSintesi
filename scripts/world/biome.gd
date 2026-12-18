class_name Biome
extends Resource
## World biome: grass tint and its own enemies.
## The tint is multiplied over the gray grass texture, so any color works.

## Name shown in the inspector.
@export var display_name: String = ""
## Climate position: 0 = coldest (snow), 1 = hottest (desert). The temperature
## noise uses it to keep neighbouring runs coherent.
@export_range(0.0, 1.0, 0.01) var temperature: float = 0.5
## Grass tint (the texture is gray); white = untinted.
@export var grass_color: Color = Color.WHITE
## Tint of the background forests; independent from the grass.
@export var forest_color: Color = Color.WHITE
## Tint of the mountain's vegetation layer (the pines drawn on the rock).
## Alpha 0 keeps `forest_color`, so a biome can separate it only when it needs
## to (the desert turns it into shaded sand instead of bright dune sand).
@export var vegetation_color: Color = Color(0, 0, 0, 0)
## Tint of the mountain stone; white = untinted.
@export var rock_color: Color = Color.WHITE
## Tint of the mountain snow cap over its white tones. The default reproduces
## the original peak colour of the art (biomes add a tiny hue touch); the snow
## biome sets it to white. Alpha 0 hides the cap.
@export var snow_color: Color = Color(0.72, 0.66, 0.65, 1.0)
## Sky colour of the biome: the day colour of the viewport background while the
## player is inside it. The day/night cycle darkens it into night, and it blends
## through the biome transition window like the ground tint, so the sky fades in
## and out instead of switching at the seam.
@export var sky_color: Color = Color(0.50980395, 0.7882353, 0.99215686, 1)
## Ground TileSet of this biome; empty = the generator's `solid_tile_set`.
@export var ground_tile_set: TileSet
## Atlas row of `ground_tile_set` used for the surface tiles (0 = first row).
@export var ground_surface_row: int = 0
## Atlas row used for the fill tiles under the surface (1 = second row).
@export var ground_fill_row: int = 1
## Paint the gray grass overlay on the surface; the desert has sand, not grass.
@export var has_grass: bool = true
## Decoration tints for the bushes and the living tree (their textures are gray).
## Every decor sprite picks one of these at random; rocks and dead trees are never tinted.
@export var decor_colors: Array[Color] = []
## Weight of each `decor_colors` tint; same order (empty = all equal).
@export var decor_color_weights: Array[float] = []
## Decor sprites this biome spawns per chunk (0 = generator fallback).
@export var decor_per_chunk: int = 0
## Decor kinds by name, from the generator's `decor_names` (`bush_1`, `tree`…).
@export var decor_kinds: Array[String] = []
## Relative weight of each kind; same order as `decor_kinds` (empty = all 1).
@export var decor_weights: Array[int] = []
## Share of the living trees that come out dead, applied per chunk (0 = none).
@export_range(0.0, 1.0, 0.05) var decor_dead_tree_ratio: float = 0.0
## Structures this biome can place, by `display_name` from `WorldGenerator.structures`.
@export var structure_kinds: Array[String] = []
## Chance per chunk of each `structure_kinds` (same order; each one rolls alone,
## so a chunk can get none, some or all, never two of the same).
@export var structure_chances: Array[float] = []
## Ambient particles: "none", "leaves" or "snow" (snowflakes).
@export_enum("none", "leaves", "snow") var ambient: String = "none"
## Multiplier of the ambient particle count (1 = recipe density). The meadow
## uses 0.2 for a sparse green leaf rain.
@export_range(0.0, 1.0, 0.05) var ambient_density: float = 1.0
## Tint of open-sky leaves; alpha 0 keeps the recipe's autumn palettes.
@export var ambient_leaf_color: Color = Color(0, 0, 0, 0)
## Low ground fog of `SpriteFusionFog` (0 = none, 1 = dense). Independent from
## `ambient`, so the cemetery keeps its leaves and gets mist on top.
@export_range(0.0, 1.0, 0.05) var fog_density: float = 0.0
## Slanted rain of `SpriteFusionRain` (0 = none, 1 = full recipe pool).
## Independent from `ambient` and `fog_density`, so the cemetery keeps its
## purple leaves and mist and gets rain on top.
@export_range(0.0, 1.0, 0.05) var rain_density: float = 0.0
## Full-screen filter of the biome: RGB multiplies the frame and alpha is the
## strength (0 = no filter). It is drawn under the HUD, so text keeps its colour.
@export var screen_tint: Color = Color(1, 1, 1, 0)
## Extra tint towards the screen edges, on top of `screen_tint`; alpha is the
## strength (0 = off). Snow uses it for a colder frame.
@export var screen_edge_color: Color = Color(0, 0, 0, 0)
## Heat distortion of the screen filter: 0 = still, 1 = a full one-pixel wobble.
@export_range(0.0, 1.0, 0.05) var screen_wobble: float = 0.0
## Relative weight in the world's biome distribution.
@export var spawn_weight: float = 1.0
## Distance from the start (tiles) before this biome can appear at all.
@export var min_distance_tiles: int = 0
## Terrain noise amplitude multiplier (1 = unchanged); higher = more pronounced heights.
@export_range(0.1, 3.0, 0.05) var terrain_amplitude_multiplier: float = 1.0
## Terrain noise frequency multiplier (1 = unchanged); higher = more broken relief.
@export_range(0.1, 3.0, 0.05) var terrain_frequency_multiplier: float = 1.0
## Enemy scenes that spawn in the biome.
@export var enemy_scenes: Array[PackedScene] = []
## Amount per chunk, in the same order as `enemy_scenes`.
@export var enemy_counts: Array[int] = []
