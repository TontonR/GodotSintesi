# Biomes — resources, runs and tinting

_2026-11-01 · 2026-11-05 · 2026-11-10 · 2026-11-12 · 2026-11-13 · 2026-11-18 · 2026-11-24 · 2026-12-02 · 2026-12-03 · 2026-12-04_

## What it does and where it lives

- `scripts/world/biome.gd` (`class_name Biome`, `Resource`) describes one biome.
- Five resources in `resources/world/biomes/`, loaded by
  `WorldGenerator.biomes` (the first one is the safe zone):
  `pradera.tres`, `bosque_rojo.tres`, `nieve.tres`, `desierto.tres` and
  `cementerio.tres`.
- The biome decides the grass/forest/rock tints, the ambient particles, the terrain
  modifiers and **which enemies spawn in its chunks**.

## Fields

| Field | Meaning |
|---|---|
| `display_name` | Inspector name only |
| `temperature` | Climate position, 0 = polar (snow) and 1 = tropical (desert); the second noise uses it to keep runs coherent |
| `grass_color` | Tint over the gray grass texture (white = untinted) |
| `forest_color` | Tint of the background pines and the band under the mountains |
| `vegetation_color` | Tint of the mountain's vegetation layer; alpha 0 keeps `forest_color` |
| `rock_color` | Tint of the mountain stone (white = untinted) |
| `snow_color` | Tint of the mountain snow cap over its white tones; the default reproduces the original peak, snow uses white |
| `sky_color` | Day colour of the viewport sky while the player is inside it; the night is blended on top and it fades through the transition window |
| `ground_tile_set` | Ground `TileSet` of the biome; empty = the generator's `solid_tile_set` |
| `ground_surface_row` | Atlas row for the surface tiles (0 = first row) |
| `ground_fill_row` | Atlas row for the fill tiles under the surface (1 = second row) |
| `has_grass` | Paint the gray grass overlay on the surface; the desert draws its own sand |
| `decor_colors` | Tints for bushes and the living tree (gray textures); each sprite picks one at random |
| `decor_color_weights` | Weight of each `decor_colors` tint (same order; empty = equal) |
| `decor_per_chunk` | Decor sprites per chunk (0 = generator fallback, 16) |
| `decor_kinds` | Decor names from `WorldGenerator.decor_names` |
| `decor_weights` | Weight per kind (same order; empty = all 1) |
| `structure_kinds` | Structure `display_name`s from `WorldGenerator.structures` |
| `structure_chances` | Chance per chunk of each kind (same order; each one rolls alone) |
| `ambient` | `"none"`, `"leaves"`, `"snow"` or `"sand"` |
| `ambient_density` | Particle-count multiplier (1 = recipe density; meadow 0.2) |
| `ambient_leaf_color` | Open-sky leaf tint; alpha 0 keeps the autumn palettes |
| `fog_density` | Low ground mist of `SpriteFusionFog` (0 = none, 1 = dense); independent from `ambient` |
| `rain_density` | Slanted rain of `SpriteFusionRain` (0 = none, 1 = full recipe pool); independent from `ambient` and `fog_density` |
| `screen_tint` | Full-screen filter: RGB multiplies the frame, alpha is the strength |
| `screen_edge_color` | Extra tint towards the screen edges; alpha is the strength |
| `screen_wobble` | Heat distortion of the filter, 0..1 (1 = a full one-pixel wobble) |
| `spawn_weight` | Relative weight for the order roll |
| `min_distance_tiles` | Distance from tile 0 before the biome can appear |
| `terrain_amplitude_multiplier` | Noise amplitude multiplier; **never above 1.0** (see Traps) |
| `terrain_frequency_multiplier` | Noise frequency multiplier; **never above 1.0** |
| `enemy_scenes` | Scenes spawned in its chunks |
| `enemy_counts` | Base count per chunk, same order as `enemy_scenes` |

## Current biomes

| Biome | Grass | Forest | Rock | Decor | Ambient | Weight | Unlock | Enemies per chunk |
|---|---|---|---|---|---|---|---|---|
| Meadow (`pradera`) | `(0.72, 1, 0.28)` | `(0.233, 0.388, 0.388)` | white | 3 greens (4/4/3) | leaves, density 0.2 | 0.55 | tile 0 | 3 orc, 3 slime, 1 toad |
| Red Forest (`bosque_rojo`) | `(0.674, 0.196, 0.159)` | `(0.625, 0, 0.036)` | white | red/orange/yellow (6/3/1) | leaves | 0.30 | tile 0 | 1 wolf, 1 toad |
| Snow (`nieve`) | `(0.93, 0.96, 1)` | `(0.82, 0.88, 0.96)` | `(0.92, 0.94, 0.98)` | 3 near-whites (3/3/2) | snow | 0.20 | tile 4096 | 2 skeleton, 2 archer, 1 wolf, 2 viking |
| Desert (`desierto`) | `(1, 0.86, 0.62)` — **not painted**, only for the transition | `(1.085, 0.89, 0.55)` | `(1.145, 0.94, 0.62)` | 3 sands (3/2/1) | sand (drift + grain puffs) | 0.25 | tile 2048 | 2 skeleton, 2 archer |
| Cemetery (`cementerio`) | `(0.45, 0.38, 0.52)` | `(0.16, 0.13, 0.2)` | `(0.6, 0.6, 0.66)` | purple/near-black/gray (4/3/3) | leaves, density 0.35 (purple) + fog 0.55 + rain 1.0 | 0.15 | tile 3072 | 1 ghost, 1 demon, 2 skeleton |

The desert has `has_grass = false` (its own art carries the sand cap) but keeps its
`grass_color`: the neighbouring biomes fade their grass towards it at the seam.

Meadow, red forest and snow keep `terrain_amplitude_multiplier` at 0.95/0.95/1.0, the
desert uses 0.8 and the cemetery 0.9. All five keep `terrain_frequency_multiplier` at 1.0:
a biome only flattens, it never exaggerates relief.

### Cemetery (2026-12-03, T-0119)

The cemetery is the purple/black/grey biome. Its vegetation is
`vegetation_color = (0.5, 0.38, 0.6)` over the mountain layer, the grass is
`(0.45, 0.38, 0.52)`, the background pines go near-black (`forest_color =
(0.16, 0.13, 0.2)`), the rock is grey `(0.6, 0.6, 0.66)` and the sky is a dark
purple `(0.28, 0.25, 0.36)`. The bushes take the three `decor_colors`
(purple / near-black / grey, weights 4/3/3); the dead trees and rocks keep their
own art. The snow cap is hidden (`snow_color` alpha 0) and the ambient rain is
`leaves` at density 0.35 with a purple `ambient_leaf_color`.

It is also the biome that brings back the two enemies nobody spawned: **ghost,
demon and skeleton**, `enemy_counts = [1, 1, 2]` per chunk. It unlocks at tile
3072 (12 chunks) with `spawn_weight` 0.15, so it is rarer than the other four.

**Fog (2026-12-04, T-0146)**: `fog_density = 0.55` adds low banks of mist on top of
the purple leaves. It is not an `ambient` value: `SpriteFusionFog`
(`scripts/world/spritefusion_fog.gd`) reads the field through
`WorldGenerator.fog_density_at_world_x()`, which blends it over the same transition
window as the weather, so the mist fades at the seam and only the cemetery shows it.
The other four biomes keep `fog_density = 0` (the default). Low graphics quality
hides the fog; see `fx.md`.

**Rain (2026-12-18, T-0202)**: `rain_density = 1.0` makes it rain always in the
cemetery with the Sprite Fusion `rain` recipe (`scripts/world/spritefusion_rain.gd`,
`SpriteFusionRain`): slanted drops in three depths, rings and droplets on the ground and
a light mist along the floor. Like the fog it is not an `ambient` value:
`WorldGenerator.rain_density_at_world_x()` blends it over the transition window, so it
fades at the seam and only the cemetery shows it. The other four biomes keep
`rain_density = 0`. Low graphics quality halves the drops and thins the mist; the rain
never enters the castle/dungeon. See `fx.md`.

## Decor per biome

Each biome decides how much decoration its chunks get and of which kinds
(`decor_per_chunk`, `decor_kinds`, `decor_weights`) and how the tints are
weighted (`decor_color_weights`). Kinds are the generator's names (`bush_1`,
`bush_2`, `tree`, `tree_dead`, `rock_1`, `rock_2`); an unknown name is skipped.

| Biome | Per chunk | Weights (bush 1/2, tree, dead, rock 1/2) | Trees |
|---|---|---|---|
| Meadow | 20 | 3 / 3 / 9 / 1 / 1 / 1 | ~10 living |
| Red Forest | 26 | 3 / 3 / 12 / 3 / 1 / 1 | ~14 living |
| Snow | 10 | 2 / 2 / 5 / 0 / 2 / 2 | ~4 (40 % dead) |
| Cemetery | 16 | 2 / 2 / 0 / 4 / 3 / 3 | ~4 dead, 0 living |

The meadow keeps open air with plenty of trees; the red forest is the densest
canopy per chunk. Full reference: [`decor.md`](decor.md).

`bosque_rojo.tres` is back to `enemy_scenes = [wolf, toad]` with `enemy_counts = [1, 1]`, so
every count matches its scene again (the leftover `[1, 1, 1, 2]` from 2026-13-11 was cleaned
up). To bring an enemy back into a biome, add its scene **and** its count in the same
position; the loop stops at `scenes.size()`, so tail counts without a scene are ignored.

## Structures per biome (2026-11-18, T-0074)

Like decor, the biome decides which structures its chunks can get. Unlike decor, **each
structure rolls independently**: one roll per chunk and kind, so a chunk may get none,
one or several of them, never two of the same.

| Biome | Kinds (chance per chunk) |
|---|---|
| Meadow | Test Tower 6 %, Test Ruin 25 %, Test Tent 20 %, Test Shop 20 % |
| Red Forest | Test Tower 6 %, Test Ruin 30 %, Test Tent 20 %, Test Shop 20 % |
| Snow | Test Tower 6 % |
| Cemetery | Test Tower 6 % |
| Desert | Test Tower 6 % |

The castle gate is the only structure in snow, cemetery and desert (2026-12-04, T-0154):
those three biomes listed nothing before, so the current world has a gate in every biome.

The kinds are the `display_name`s of `WorldGenerator.structures`; an unknown name is
skipped. A biome that lists nothing places nothing. Full reference:
[`world.md`](world.md) § Structures.

## How runs are decided

- Biomes are decided **per run of blocks, not per chunk**:
  `_ensure_biome_runs()` builds a cached list of `{start, index, length}` left to right and
  any tile resolves to the run that contains it.
- The first run starts at tile 0 and is always `biomes[0]` (meadow): the safe zone.
- Length is rolled between `min_biome_tiles` 384 and `max_biome_tiles` 1536
  (rounded to `biome_sector_tiles`, 0 = one chunk, 256 tiles). Shortened on 2026-12-04
  (was 512–2048): biomes a little smaller. The 256-tile blend stays narrower than the
  shortest run, so two transitions never overlap.
- The next biome is picked by `_roll_biome_at()` among those unlocked at that distance and
  **never repeats the previous one**. `spawn_weight` only biases the pick; the noise
  (`biome_frequency` 0.12 per chunk, `biome_contrast` 2) decides the order.
- **Temperature (2026-12-03, T-0123):** every `Biome` has `temperature` (snow 0.05, cemetery
  0.30, meadow 0.50, red forest 0.55, desert 0.95). A second Perlin (`seed + 2000`,
  `TEMPERATURE_FREQUENCY_FACTOR` 0.35 of the order noise) gives a target climate at the run
  start; the candidate weights are multiplied by `1 - |biome.temperature - target|` (floor
  0.05). A polar biome (`<= 0.2`) and a tropical one (`>= 0.8`) can never share a seam, so
  snow and desert always have a temperate biome between them. The run order is still
  deterministic for a seed and does not repeat.
- Enemies stay per chunk: `_biome_for_chunk()` reads the biome of the chunk's central
  block, so a chunk whose seam falls inside a transition keeps one enemy set.

## Transitions and tint

- `biome_transition_tiles` 0 means one full chunk (256): each block uses the moving average
  of its window's biome colors (±128 blocks), so both color and terrain change as a
  gradient instead of stepping at the seam.
- `WorldChunk.paint()` receives one grass tint per block and paints each grass tile with
  its own color (`Grass` as a separate node disappeared: a `TileMapLayer` can only be
  tinted as a whole).
- Backgrounds: `forest_tint_paths` (far pine, near pine) use `forest_color`;
  `vegetation_tint_paths` (the mountain's vegetation layer) uses `vegetation_color`, which falls
  back to `forest_color` while it is transparent, so the old biomes keep their tint;
  `rock_tint_paths` (mountain stone) uses `rock_color`; the band under the
  mountains (`base_tint_paths`) uses `forest_color` darkened `MOUNTAIN_BASE_DARKENING`
  (0.35), which reproduces the meadow `#283D43`. The snow cap (`snow_tint_paths` → `mountains/Sprite2DSnow`) uses `snow_color`. The asset
  covers every rock tone of the mountain, not just the highlight: `mountain2_snow.png`
  maps the bright rim to pure white `(255)`, the lit face to `(222, 230, 242)` and the
  shadow faces to `(150, 162, 180)`, so the relief survives. The default `snow_color`
  `(0.72, 0.66, 0.65)` multiplied over those tones reproduces the original peak colour
  (≈ `184, 168, 166` where the art had `184, 172, 171`), so a biome that doesn't set it
  looks like the untouched art; meadow adds `(0.715, 0.675, 0.625)` and red forest
  `(0.74, 0.65, 0.625)` as a tiny hue touch (greener / warmer), and snow sets `(1, 1, 1)`
  for a white cap. Alpha 0 hides the cap (2026-11-13).
- The pine textures are gray versions of the originals, each with its own calibrated gray
  (far 116, near 92, mountain 172/211), so the tint doesn't flatten the depth difference.
- Ambient particles: `scripts/world/biome_particles.gd` keeps the three emitters on and each
  one asks `WorldGenerator.ambient_amount_at_world_x()` for every visible tile. The query
  uses the same ±`biome_transition_tiles` window that tints the terrain: the raw amount and
  the biome's `ambient_density` blend through the transition, so the particle quantity fades
  instead of switching. The snow blanket keeps a hard 0/1 edge at `AMBIENT_SHARE_CUTOFF`
  (0.8) and extends it over flat ground to the next height change. Both come from Sprite Fusion's MIT VFX library (`falling-leaves`: 108
  leaves + litter; `snow`: 260/150/30 flakes + drift) and live in world space: the layer
  copies the camera transform, so they scroll with the terrain and rest on the
  block-stepped ground; see `fx.md`. The meadow enables leaves at density 0.2, so it
  gets roughly one fifth of the red forest's rain, and `ambient_leaf_color` makes its
  open-sky leaves and litter green; the red forest keeps the autumn palettes.

## Ground art and sky per biome (2026-12-01, T-0113)

- `WorldChunk.paint()` takes `surface_row` and `fill_row`; the generator reads them from the
  biome of the chunk (`_biome_for_chunk`) and falls back to 0/1, which is what every old atlas
  uses. `Biome.ground_tile_set` lets a biome paint its own ground atlas, and `has_grass = false`
  passes a null grass set so the overlay is skipped.
- **Per chunk, not per block**: a `TileMapLayer` has a single `TileSet`, so the ground art
  switches at the chunk whose centre changes biome. The colour still blends block by block.
- `Biome.sky_color` is the day colour of the viewport background.
  `WorldGenerator.sky_color_at_world_x()` blends it over the same ±transition window as the
  ground tint and `DayNightCycle` uses it as its day colour (`day_color` is only the fallback;
  the night is still blended on top), so the sky fades in and out at the seam. The script
  default is the previous day sky `(0.51, 0.79, 0.99)`, so the three old biomes need no line;
  the desert sets a hazy sand `(0.965, 0.827, 0.596)`.
- Desert ground: `resources/world/tilesets/desert_ground_tileset.tres`, 16 px, source 0, with
  **surface row 0** (gold sill) and **fill row 2** of
  `assets/map/tile/desert_ground_tiles.png`. Row 1 is the frame's hole, so it cannot be the
  fill, and row 2 as exported was the **bottom of the frame**: stacking it repeated its bottom
  border every 16 px (a gold line plus transparent stipple), which read as horizontal bands
  cutting the desert. That row of the 16 px sheet is now **solid body**: body + left wall,
  solid body, body + right wall (holes patched from the nearest opaque pixel), so it tiles
  with no border and no transparency. The physics polygons are copied from the current ground,
  so slopes and steps collide exactly as before.

## Screen filter and sand weather (2026-12-01, T-0115)

- `Biome.screen_tint` (RGB multiplies the frame, alpha = strength), `screen_edge_color` (radial
  halo, alpha = strength) and `screen_wobble` (0..1 heat distortion). Defaults are transparent,
  so meadow and red forest draw nothing.
- `WorldGenerator.screen_filter_at_world_x()` returns `{tint, edge, wobble}` for the biome under
  the player, averaged over the same ±transition window as the ground and cached per tile.
- `scripts/world/biome_screen_filter.gd` (`biome_screen_filter` node, `CanvasLayer` 7) builds a
  full-screen `ColorRect` with a screen-texture shader: multiply tint, radial edge tint and a
  one-pixel horizontal wobble rounded to whole pixels, so the nearest-neighbour art stays crisp.
  Layer 7 is over the weather (5) and under the HUD (10): text and bars keep their colours. The
  rect hides itself without a player, without a generator, and while the castle has the world
  unloaded (`is_unloaded()`), so the hall never inherits the desert haze.
- Desert: `screen_tint = (1, 0.97, 0.9, 0.25)` (barely a haze) and `screen_wobble = 0.6`;
  `sky_color = (0.62, 0.78, 0.92)`, a clear blue with no yellow. Snow: `screen_tint =
  (0.62, 0.8, 1, 0.45)` (cold) and `screen_edge_color = (0.3, 0.52, 0.95, 0.4)` (bluer frame).
  Both fade in and out at the seam because the values average through the window.
- Desert mountains (2026-12-02, T-0118): the first pass mapped the art to bright dune sand and
  Ruben asked for a midpoint between the old dry palette and that one. `forest_color =
  (1.085, 0.89, 0.55)` and `rock_color = (1.145, 0.94, 0.62)` are the averages of the old and
  the measured tints: the mountains, the pine layers and the band under them stay sand but no
  longer wash the whole screen yellow. `vegetation_color = (0.835, 0.66, 0.41)` keeps the
  mountain's vegetation clumps a darker sand, so the layers separate. `snow_color` alpha 0
  removes the cap.
- Sand layer (2026-12-02, T-0118 · 2026-12-04): `ambient = "sand"` builds **no falling
  particles** in `SpriteFusionAmbient`; it is the **snow drift's own shape** (`_draw()`, 3–7 px of broad noise
  over the ground, ended by block steps) with the tiles' golds (`SAND_TONES`, from rows 0–2 of
  `desert_ground_tiles.png`). Half of the body pixels stay light (the tile's top gold) and the
  rest mix the two lightest golds (`SAND_BODY`), so it is not a flat band; there are no hashed
  gaps or loose specks (the first pass had them and read as weird shapes). The drift is 1.5× the
  snow's height (growing upwards, lowest row fixed) and drawn 2–3 px lower than the snow (3 px
  plus a 0–1 px per-column drop) so it covers the tile's gold cap and its border pixel, and its
  bottom edge is not a straight line. It lives in layer 5, over the desert tiles, and
  **compresses under the player and the enemies** (`_footprints`/`_snow_prints`): footprints last
  `SAND_PRINT_LIFE` **18 s** and fade over `SAND_PRINT_FADE` **8 s** (snow: 3.5 s/1 s), so the
  desert keeps a long trail. **Each destroyed column throws a puff**: an intact→pressed
  transition on a covered column spawns 3 grains (gravity 190, life 0.32–0.65 s, pool cap 180);
  standing still and the other biomes emit nothing, and no entity emits sand directly (the
  five T-0118 rounds that did were deleted in T-0133 and came back scoped in the fusion).
  Nothing falls or recycles from the sky, so it never reads as snow. Footprints are stamped
  into a per-column max once per redraw (`_stamp_press`), so cost grows with the number of
  footprints, not footprints × columns — the sand's long history is what made the naive loop
  drop the frame rate (T-0118).

## Adding a biome

1. Create `resources/<name>.tres` with the `Biome` script.
2. Add it to `WorldGenerator.biomes` (order matters only for the safe zone, which is index
   0; weights handle the rest).
3. Keep `terrain_amplitude_multiplier` and `terrain_frequency_multiplier` at or below 1.0.
4. Set `ambient` to one of the existing values (`leaves`, `snow`, `sand`); a new ambient needs a
   new recipe in `spritefusion_ambient.gd` and an emitter in `biome_particles.gd`.
5. If it has enemies, add both `enemy_scenes` and `enemy_counts` in the same order.

## Traps

- A biome with multipliers above 1.0 makes the ±1 step cap lag behind the noise and grows
  30–40 tile mountains with runs of 100+ single steps (T-0051). The cap is not a slope
  generator: it can only follow the noise.
- The blend order is fixed by biome index and computed in float64 so two chunks agree
  exactly at the seam; don't reorder `biomes` mid-run or the tint will step.
- `min_distance_tiles` is checked in tiles, not chunks (snow: 4096 = 16 chunks).
