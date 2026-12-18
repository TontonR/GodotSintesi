# Dungeon — explorable structure MVP (type 3)

_2026-11-26 · 2026-11-27 · 2026-12-02 · 2026-12-04 · 2026-12-11 · branch `feat/estructuras-detras-castillo-grande` · `fusion-ruben-forge` · T-0079, T-0087, T-0088, T-0093, T-0095, T-0080, T-0100, T-0116, T-0117, T-0134, T-0168_

## What it does and where it lives

- `scenes/structures/dungeon.tscn` + `scripts/structures/castle/dungeon_generator.gd` (`DungeonGenerator`): one side-view castle hall per floor, built from a seed, independent from the chunked world. It never instantiates nor keeps the player.
- Split: `CastleLayout` (pure data), `CastleTiles` (atlas + collision), `CastlePainter` (layers), `DungeonGenerator` (lifecycle, seed/floor, spawn, exit). `WorldGenerator`, `WorldStructure` and `BlockStructure` stay untouched.
- `DungeonLayer`/`DungeonEntrance` are the world side: door detection, fade, unload/rebuild of the chunks.
- `start(seed, floor)` builds the **whole tower** at once (`seed ^ (floor * 7919)`, never the global RNG): every floor is painted `FLOOR_ROWS` above and one hall to the right of the previous one (a diagonal tower, T-0117) and `save_state()` is `{seed, floor, position}` with the position absolute in the tower.
- **Floor count is seed-derived** (3..10): always at least 3 (`min_floors`), then each extra floor up to 10 (`max_floors`) requires an independent 50 % roll in a cascade (floor 4 needs roll1, floor 5 needs roll1 AND roll2, etc.). Same seed → same floor count always. `_compute_floor_count(seed)` uses salt `0xDEAD_F100R` so it doesn't collide with per-floor layout seeds.

## Hall composition

- 64 × 22 tiles of 32 px (`TOP_ROW = 6`, `FLOOR_BOTTOM = 20`), with ceiling visible on screen, windows (`y = 8`) and banners (`x = 11, 26, 41...`, `y = 8`).
- Continuous stepped stone floor (`MIN_BLOCK_TOP = 11` .. `MAX_BLOCK_TOP = 17`, no pits): alternates 1-tile stone steps, gentle descents (1–2 tiles) and 2–3 tile climbs with minimal one-way wooden `Platforms` (`11–14`) placed strictly for ascending.
- Reachability is verified via BFS (`_ensure_reachable()`) from `spawn_cell` to `exit_cell` within the player's jump limits (1 tile / 32 px up, ≤ 2 tiles across).
- `CastlePainter._paint_solid_grid()` builds a boolean `solid[x, y]` grid (frame + floor blocks) and autotiles every cell from its 8 neighbors using `SOLID_FILL` (`25`, `#423a51`), borders `20/24/19/22`, outer corners `18/21/26/23` and inner corners `28/29/27/30`.
- `Back` paints stone `41` inside the frame; outside shows `DungeonVoid` (`Polygon2D`, z = -5, `#423a51`), above world parallax (z = -100) and below `Back` (z = -4).
- `Walls` is solid (full-square collision on layer 1). `Platforms` is one-way (top 10 px only). `Back`/`Decor` are physics-free.
- **Black doors, F to use them** (2026-11-27, T-0100; T-0117): every floor has the stairs at the end of the hall (`Exit`) which climb one floor and, on the **top floor**, emit `exit_requested` and return to the world. Only **floor 0** has the `Leave` pad back to the world, `LEAVE_GAP_TILES` (4) tiles behind the spawn clamped to tile 2; floors 1+ have no way out except the stairs. The `Entry` ghost door is drawn only on floors 1+ (on floor 0 the player arrives from the world behind it, so it would be a dead black rectangle). Doors are black `Polygon2D` rectangles of 32×64 px at `z = -1` (behind the player) and **nothing is automatic**: they only carry a position, and `DungeonGenerator._unhandled_input` reads the `interact` action when the player is within `INTERACT_RADIUS_PX` (56 px) of the closest one. Climbing emits `floor_changed(floor)`; the next hall is already painted above, so `DungeonLayer` fades the player out and rises the body to the new `spawn_point`.
- **Prompt**: `F: enter` over the stairs, `F: exit` over the door behind the spawn (and over the stairs on the top floor, where they are the way out). Own `CanvasLayer` (`PadPrompt`, layer 8, same style as the world door prompt); `DungeonLayer` hides its own while inside. `INTERACT_LOCK_SECONDS` (0.35 s) ignores F right after a rebuild, so the press that entered cannot leave and one climb cannot chain two floors.
- **Contents per floor** (2026-11-27, T-0100; T-0117): `crates_per_floor` (3) and `coins_per_floor` (6) are rolled for the whole tower at `start()`, with `seed ^ (floor * 7919) ^ 0x00C0FFEE` over the free columns — never within 3 tiles of the spawn nor 2 of the stairs — under a `Contents` node emptied on every `start()`. Crates are the ruins' `BreakableBlock` at ×2 (32 px, the atlas scale) and drop coins/consumables; coins are the world's `coin.tscn`, born 40 px above the floor so their own raycast settles them (dungeon tiles are on physics layer 1). **Archers (`archers_per_floor` = 3) spawn only when their floor is loaded** (`_spawn_floor_archers()` from `start()` for the current floor and from `_step_forward()` as the climb starts, before the fade), tracked in `_archers_spawned` so a reload never duplicates them; they use `archer.tscn` rested on the floor with the same body-bottom helper `WorldGenerator` uses.

## Save and load (T-0080)

- Saving inside writes `[dungeon] state` = `{seed, floor, position, world_position}` and keeps `run/position` and `run/meters` in **world** space, so Continue restores the floor and the spot and the exit pad returns to the door.
- `game.gd` calls `DungeonLayer.restore_from_save()` after `refresh_chunks()`. Saves without the section load in the world as before.
- A door always starts on floor 0; only a loaded save restores another floor.
- **One visit per castle** (2026-12-03, T-0134): `DungeonLayer` keeps the layout seeds
  already opened in `_used_doors`. `_open_dungeon()` marks one as soon as it succeeds
  (including when a save restores it), `_nearest_door()` skips used seeds so the prompt
  no longer appears, and `enter()` refuses them too. The mark lives with the run (node
  memory), not with the chunk: rebuilding or teleporting does not reopen the door.

## F6 (manual, pending for Ruben)

- Open `scenes/structures/dungeon_test.tscn` and press F6: the player lands on `spawn_point`, keys 1/2 regenerate floor 0/1, F on the black pad at the end of the hall climbs (`Dungeon: climbed to floor N.`) and on the top floor prints `Dungeon: exit requested on floor N.` The scene needs its own `UILayer`, or the player fails to create one mid-setup.
- In game: walk to the tower, press F within 64 px, and the exit pad returns to the same world spot. The world door is now a 64×64 castle gate (`tower_test.png`) drawn at ×2 (128 px, 8 tiles), with its base on the ground and behind the player. KP3 lands on the next structure or door.

## Decisions and traps

- No partitions or interior doors: one open hall. The world door is external and handled by `DungeonLayer`.
- Atlas groups are not interchangeable: top = windows/banners/wood, middle = borders/corners, bottom = stone. Do not paint void tile `25`, do not cut out or replace the purple, and do not give `Platforms` full collision.
- `start()` is the floor switch: it clears `Platforms`, `Walls`, `Back` and `Decor`.
- The chunks must be gone before the dungeon appears: `unload_chunks()` frees them; `process_mode = DISABLED` only pauses the generator.
- The `Exit`/`Leave` pads are 32×64 px; a 16×32 pad keeps the old proportions. Their `Area2D`s are only anchors now: no `body_entered`, the distance check is in the generator.

## Fixed door columns and stone dust (2026-11-27, T-0102)

- `CastleLayout` now pins both doors to fixed columns: entry on tile `ENTRY_COLUMN` (4) and
  exit at `hall_width - EXIT_MARGIN` (5 from the right frame), with the Y read from the block
  that covers each column (`_top_at()`). Every floor has its doors on the same X, so the
  castle stacks vertically instead of drifting with the random block widths.
- The walk dust inside is stone grey: `DungeonLayer` sets `fx.dust_color` on the way in and
  clears it on the way out, so `Fx.dust()` stops sampling the biome grass under the castle
  (there is no biome there).

## The floor always reaches the exit door (2026-11-27, T-0109)

- The block loop stops at `cursor_x >= interior_end - 8`, and its `remaining - block_width < 6`
  guard accepts a **6-column remainder**: the last block could end at column 56 and leave
  57..62 with no floor above `bottom_row`. The exit door sits at column 59, so `_top_at()` found
  no block, returned `MAX_BLOCK_TOP` (17) and the stairs appeared **flying** 4 tiles above the
  pit; the player also fell to the frame floor to reach them.
- `CastleLayout._cover_interior()` now stretches the last block to `interior_end + 1` right
  after the loop, before `exit_cell` is read. It is idempotent, so the floors that already
  reached the frame are untouched, and both `_top_at()` (doors) and
  `DungeonGenerator._ground_top()` (crates, coins, archers) always find a block under every
  interior column.
- The doors are still the black 32×64 pads of T-0100 and keep the fixed columns of T-0102:
  only their Y was wrong.

## Coming back to the world (2026-11-27, T-0102)

- `DungeonLayer._close_dungeon()` removes the castle from the tree before `queue_free()`,
  so it cannot stay painted over the world for the rest of the frame.
- `_restore_world_view()` finishes the return: it asks `WorldGenerator.ground_y_at()` for
  the surface under the player and pulls the player down when the return spot is more than
  120 px above it (an old save without `world_position`, or a debug quick travel used inside
  the castle, used to leave the player in the sky with the world far below). Standing on the
  ground (~27 px above the surface) is left untouched.
- It also drops the camera smoothing so the view lands on the player in that frame, and if
  the chunk under the player is still not built it repeats `refresh_chunks()` on the next
  idle frame instead of leaving an empty world.

## The world cannot come back from inside (2026-11-27, T-0102)

- **Why the old world reappeared frozen**: the debug quick travel (KP4/KP6) called
  `WorldGenerator.refresh_chunks()` and then read `ground_y_at()`. Disabling the node's
  `process_mode` only pauses its `_process`; a direct method call still ran, so the chunks
  of the world were rebuilt around the origin. Chunks draw whether they process or not, and
  they sit at `z = 0` while the hall layers are `-1..-4`, so the old terrain was painted on
  top of the castle, motionless.
- `WorldGenerator` now has a **streaming lock**: `unload_chunks()` sets `_unloaded = true`,
  `_update_chunks()` and `refresh_chunks()` return immediately while it is set, and only
  `resume_streaming()` (called by `DungeonLayer._close_dungeon()`) clears it. `is_unloaded()`
  lets the FX know the world is not there.
- `DebugTools` asks for the open castle first (`DungeonGenerator` joins the `dungeon` group):
  the quick travel takes its height from `DungeonGenerator.ground_y_at()` (clamped to the
  hall, `NAN` when no floor is painted), never touches the world and never refreshes chunks;
  KP3 (structures) and KP0 (biomes) do nothing inside, because neither exists there.
- The hall is the only ground inside: nothing of the world survives the trip.

## Cajas del castillo (2026-11-27, T-0112)

- `DungeonGenerator._add_crate()` ya no escala la caja ×2: usa su tamaño nativo de 16 px como las ruinas. Las celdas del castillo son de 32 px, pero el jugador no escala, así que una caja de 32 se veía el doble de ancha que el personaje. Sigue siendo sólida y rompible.

## El tileset del castillo vive en código (2026-12-01, T-0110)

- No hay `.tres` ni TileMap pintado en el editor: `scripts/structures/castle/castle_tiles.gd` construye el `TileSet` en tiempo de ejecución (`build_walls`, `build_platforms`, `build_plain`) y `CastlePainter` pinta las celdas. Por eso no aparece buscándolo en `scenes/`.
- **La colisión es un cuadrado completo de 32×32** en cada tile sólido (`_full_polygon()`): `STONE_BODY` (41), `SOLID_FILL` (25) y todos los bordes (`18–30`). Las plataformas de madera (`11–14`) son one-way de 10 px. Comprobado con un probe headless que vuelca los polígonos de cada tile usado: no hay bloques sin hitbox.
- El morado de la cara frontal es `SOLID_FILL = 25`, el fondo morado original del atlas, horneado en los tiles de borde. No es un hueco ni un tile sin colisión: es arte. Por eso la sangre dibujada encima se leía como "flotando en el vacío" (ver `docs/fx.md`).

## The tower climbs in one camera move (2026-12-02, T-0116 · T-0117)

- **One tower, not one hall**: `DungeonGenerator._generate()` paints every floor of `_layouts` in one go, each `FLOOR_ROWS` above and `_floor_step_tiles()` to the right of the previous one, plus its doors. `start()` and `_step_forward()` only move `_floor_index`/`spawn_point`; nothing is rebuilt on a climb, so the next hall is already there while the camera rises.
- **All halls go left → right** (`CastleLayout`: spawn at `ENTRY_COLUMN` 4, stairs at `width - EXIT_MARGIN` 59), never mirrored: the diagonal shift is what puts the stairs of floor N above the spawn of floor N+1 (`col_shift = floor * (exit_x - spawn_x)`), the game direction stays right, and the tower still climbs straight up in the camera (probe: spawn X = previous stairs X for every floor).
- `FLOOR_ROWS` = `HALL_HEIGHT + 12` = **34 rows** (1088 px): the painted hall (22) plus a 12-row shaft, so from any hall the camera can never glimpse the floor above. (16 rows, T-0116, left the halls flush; the user wanted more height between floors.)
- **Transition** (`DungeonLayer._on_floor_changed`): the player freezes (`Player.door_transition`: no physics, collisions or input, `run_right` looping in place) and a tween fades it out (25 %), tweens `global_position` to the next `spawn_point` (50 %, `floor_transition_seconds` 0.9 s) and fades it back in (25 %). The camera is a child of the body, so the view rises with it; `_finish_door_transition()` returns control. The door lock (`INTERACT_LOCK_SECONDS` / `floor_transition_seconds`) stops a second F mid-climb.
- **Doors live in code** (`Doors` node, `_add_door()`), no `Exit`/`Leave` in `dungeon.tscn` any more: the scene is just layers + `spawn_point`. `Leave` is created only on floor 0, `Entry` only on floors 1+ (T-0117).
- **Saves**: `{seed, floor, position, world_position}`; the position is absolute in the tower, so a save on floor 2 restores on floor 2 at the same spot (`restore_from_save()` reopens the tower and teleports). Probe: enter, climb 0→1→2, leave to the world, re-enter, save on floor 1, leave, restore → floor 1, same position.
## The WIP "transition does not start" was a probe artifact
- **The WIP "transition does not start" was a probe artifact**: `start()` locks F for 0.35 s, and opening the castle during the initial fall makes `FallIntro` keep rewriting the player's Y. With the intro finished and the lock expired, the climb runs (probe: `door_transition` true, `modulate.a` 1→0→1, player at the next spawn).

## Boss arena on the top floor (2026-12-04)

- The last floor (`f == count - 1`) calls `CastleLayout.build_arena()` (28×22, flat floor at `MAX_BLOCK_TOP = 17`, no platforms, windows or banners, `arena = true`).
- `CastlePainter.paint()` skips `_paint_backdrop()` on the arena and `DungeonGenerator._update_arena_sky()` lays `ArenaSky` (`z_index = -5`) over `DungeonVoid` above the arena floor,   reading `RenderingServer.get_default_clear_color()` (falling back to daytime blue in standalone test scenes). The layout also returns `flanks`: solid wall masses at both sides, outside the room, up to the 64 tiles of a normal hall, so the arena does not float in the sky. Since T-0200 `ArenaClouds` (`scripts/structures/castle/arena_clouds.gd`) draws `cloud.png` in three rows drifting left over that sky (z = -5, after `ArenaSky`, under `Back`), so the arena shows passing clouds but not the world mountains or forests. In the snow castle (T-0204) `_update_arena_snow()` adds `ArenaSnow` (`arena_snow.gd`, z = -1 over `Walls`): a white snow blanket on the arena floor top, side-mass tops and door turret battlements, and `_spawn_arena_atmosphere()` turns the ambient emitter into heavy snowfall (170 flakes, bigger, with wind). Hidden for every other biome; gameplay does not change.
- **Arena silhouette (2026-12-11, T-0168; 2026-12-16, T-0179)**: the arena has no ceiling row (`_paint_solid_grid()` only frames the top row on normal floors), so the sky stays open above the side columns. The flanks are solid `Walls` cells autotiled with the frame `TileSet`: their top and outer-edge border continues the frame corner, their body is dark `SOLID_FILL` (25), and everything below the floor top row is forced dark so the base runs on to both sides. The old `_paint_flanks()` pink `STONE_BODY` backdrop is gone: `STONE_BODY` stays only in `_paint_door_bricks()` around both doors (and in normal-floor backdrops). `_paint_door_bricks()` runs from each door to its nearest side wall (entry to column 0, exit to `width - 1`), not a floating patch. `build_plain()` no longer needs `SOLID_FILL`.
- `_spawn_floor_boss()` places `bad_faith_wizard.tscn` on the arena's exit pad (`exit_cell.x`) on load (`_is_arena_floor()` skips archers, crates and coins). `DungeonGenerator.clamp_x_to_hall()` keeps boss summons inside the arena walls.
- The arena exit pad (`_portal_pad`) is a normal black door, starts hidden and locked in `_nearest_pad()`; `_on_boss_died()` reveals and unlocks it to exit back to the world.
- **Debug entry (2026-12-05)**: `DungeonLayer.debug_enter_top_floor(layout_seed)` opens the
  tower straight on its last floor and drops the player at that floor's `spawn_point`, using
  the same unload + fade path as `enter()` — `_world_position` is written first, so the world
  still comes back from the right spot on exit. It is what **Ctrl+2** calls
  (`DebugTools._go_to_boss_arena()`), replacing the old open-world summon: the boss is now
  tested where it actually lives. `TOP_FLOOR` is a huge index because
  `DungeonGenerator.start()` clamps it (`_floor_index = clampi(floor, 0, floor_count() - 1)`),
  so it needs no floor count before the tower is built. Called from inside a dungeon it
  rebuilds the tower in place rather than stacking a second copy. The seed is the nearest
  `dungeon_entrance.dungeon_seed` (so the trip lands in a castle that really exists in this
  run) or, with no door left, `Time.get_ticks_msec()` — never the global RNG.
- **Boss state saved (T-0137, 2026-12-15)**: `save_state()` returns `{seed, floor, biome, boss_defeated}`
  and `load_state()` / `_generate(boss_defeated)` keep the wizard dead and the portal shown, so
  saving inside the arena and loading no longer brings the boss back or re-locks the portal. The
  used-castle mark (T-0134) lives in `DungeonLayer`, not here.
- **No exclusive loot yet (T-0081/T-0084)**: `bad_faith_wizard.tscn` has no `item_drops`,
  so killing it only rolls the base coins. The arena also has no crates, coins or archers:
  `_spawn_floor_contents()` returns early on `_is_arena_floor()`.

## Boss by biome (2026-12-04, T-0152)

- **The castle knows its biome**: `DungeonLayer.enter()` reads
  `WorldGenerator.biome_at_world_x()` at the door **before unloading the world** (the door is
  a chunk child and dies with its chunk) and passes `Biome.display_name` to
  `DungeonGenerator.start(seed, floor, biome_name)`. `restore_from_save()` takes it back from
  the save, so loading inside the castle never changes the variant.
- **`save_state()` is `{seed, floor, biome}`** now (`DungeonLayer` adds `position` and
  `world_position`). Old saves without `biome` fall back to `""` and keep the purple wizard.
- **`_boss_scene_for()`** (`DungeonGenerator`) maps the biome to a scene: `Meadow` →
  `POISON_BOSS_SCENE` (`poison_wizard.tscn`), `Red Forest` → `ELECTRIC_BOSS_SCENE`
  (`electric_wizard.tscn`, T-0161), `Desert` → `FIRE_BOSS_SCENE` (`fire_wizard.tscn`,
  T-0163), `Snow` → `ICE_BOSS_SCENE` (`ice_wizard.tscn`, T-0164), `Cemetery` →
  `VOID_BOSS_SCENE` (`void_wizard.tscn`, T-0165), anything else → `BOSS_SCENE`
  (`bad_faith_wizard.tscn`). The pick happens once in `start()` and `_spawn_floor_boss()`
  instantiates `_boss_scene`. A debug start (`auto_start_seed`) has no biome and therefore
  the default boss.
- **The arena exit is a black door** like every other door; its colour no longer follows the
  boss variant (the old violet/green portal was removed on 2026-12-06).
- **All five biomes have their variant** (2026-12-12): meadow poison, red forest storm,
  desert fire, snow frost and cemetery void. Fire and frost bring no summons, so their arena
  drops the 75 % damage cut; frost is the only one that also slows the player. The void
  variant keeps the two knights and the cut. Every one keeps the 50 % phase break with the
  portal and the save.
- **Boss reference (2026-12-10)**: `_boss` is cleared in `_on_boss_died()` and `boss()` guards
  against a freed instance, so `game.gd::_update_music` and `DungeonLayer._update_boss_bar`
  no longer receive a previously freed instance (crash after killing the boss).
