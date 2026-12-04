# History — bugs that already bit us

_2026-10-20 · branch `feat/skills-and-complex-passives` · 2026-12-04_

Do not load unless something smells like this. What's current lives in its system doc.

## Drops and inventory

- **2026-10-15 · infinite flicker**: the ground ray was cast every frame; with `v < 35 px/s` it didn't reach the ground, the minimum bounce was unreachable and it entered a micro-loop at ~7 Hz. Fix: look up the ground once (`_ground_y`) and compare against a fixed height.
- **2026-10-14 · drops "that don't spawn"**: they were at y=0 and the ground is at y=400. Gravity corrects it; the legacy `coin` in `game.tscn` is still wrong.
- **2026-10-14 · healing passive**: removed (`heal_potion_passive.tres`, `HealPassive.gd`); git keeps it.
- **2026-10-14 · `Skills.gd`**: `EquipSlot { NONE = 0 }` was needed for the export to compile.

## Enemies

- **2026-10-14 · ghost without loot**: `ghost.tscn` had a `loot_table` override with an empty entry; removed.

## Enemies and FX (2026-12)

- **2026-12-03 · all enemies frozen**: T-0128's difficulty helpers were inserted in the middle of `EnemyBase._ready()` and the `detection_area`/`attack_range`/`flee_area` connections ended up after an unreachable `return`, so no enemy ever got `_player`. Fix: keep the connections inside `_ready()`; `tools/spawn_intro_probe.gd` fails if an orc does not close the distance.
- **2026-12-03 · archers swept half the screen**: `attack_rects()` returned the shapes of `attack_range` while attacking, and on ranged enemies that is the aiming radius (720×720 world px for the archer); the leaf FX lifted every leaf inside. Fix: empty rectangles for `ranged_enemy`.
- **2026-12-03 · enemies did not erase snow or sand**: `_footprint_of()` compared the bottom of the hurt box with the ground, but `EnemyBase.hurt_rect()` hangs 28 px below the feet, so it only matched on block corners. Fix: `is_on_floor()` plus "ground inside the actor's rect".
- **2026-12-03/04 · sand grains**: five tuning rounds sprayed sand outside the desert, T-0133 deleted the system, and the fusion brought it back scoped to column destruction (`_sand_destroyed`, 3 grains per column, 180 cap). Do not emit from entities: that is what broke it.
- **2026-12-03 · castle re-entry**: a castle could be entered again after leaving; `DungeonLayer._used_doors` now remembers the seed for the rest of the run.
- **2026-12-04 · the boss arena saves nothing**: `save_state()` is `{seed, floor}`, so loading inside the arena respawns the wizard and re-locks the exit portal (T-0137).

## HUD and world

- **2026-11-12 · coins over the stats**: `UILayer/coins` used full-screen anchors with centered text. At 768×432 it looked right, but the adaptive fullscreen viewport moved it down over `StatsPanel`. Fix: fixed rect (26, 26)–(120, 42) plus a 16×16 `coin_icon` (T-0055).
- **2026-11-12 · 30–40 tile mountains and 123-step ramps**: the red forest ran terrain noise ×1.35 amplitude / ×1.1 frequency while the ±1 column cap tried to follow it, so the ground lagged behind the noise. Fix: no biome above ×1.0 (T-0051).
- **2026-11-09 · drops at twice the distance**: a pickup positioned before being parented inherited the chunk transform twice. Fix: parent first, then `global_position` (`EnemyBase._spawn_pickup`).
