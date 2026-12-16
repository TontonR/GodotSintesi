# Player — movement, combat, health and stamina

_2026-10-20 · 2026-11-13 · branch `feat/skills-and-complex-passives` · 2026-11-17 · 2026-11-19 · 2026-11-26 · 2026-12-03 · 2026-12-04_

## What it does and where it lives

- `scripts/player.gd` on a `CharacterBody2D` in `scenes/player.tscn`; it's in the `player` group (enemies detect it through that).
- ×2 scale: ≈56 px tall, 16×54 collider (origin sits ~27 px above the feet).
- HUD in `UILayer` (`HealthBar`, `StaminaBar`, coins); `_ensure_health_ui()` / `_ensure_stamina_ui()` recreate the bars in code if the editor deletes the nodes.

## Movement

- `move_speed` 130, `acceleration` 750, `friction` 1000, `jump_velocity` -340, `gravity` 1400, fall ×1.6, coyote 0.1, buffer 0.12.
- Keys read raw: A/D, jump Space/W. Shift = run (1.7×, 7 to start + 6/s; before 10 + 10/s, tuned 2026-11-13). The arrows are left only for the UI (passive and inventory pages).
- Jumping does not cancel the run (2026-11-13): `_is_running` only stops on release, guard, attack or empty stamina, so the 1.7× speed holds in the air, jumping doesn't brake, and landing with Shift held doesn't pay `run_initial_cost` again. The drain keeps running while airborne.
- Auto step-up of 1 tile (16 px) with `test_move` on the real shape: it scans the movement the body will cover this frame and uses the **first collision**, not the whole frame. It lifts only that step, checks headroom at the start and destination and 2 px of support at the destination, and clears `velocity.y` after the lift so gravity cannot push it back into the edge. If the first contact is exactly at the frame boundary, it does not lift: `move_and_slide` stops against the face and the next frame retries with a short probe. This fixes high `Engine.time_scale` cases where a frame reached two steps or ended level with the next edge. It rises the **lowest** height that frees the step (≈8 px on the ruins' half blocks, 16 px on whole tiles), using `safe_margin` 0 so the feet land **exactly on the surface**. 2026-11-24: the blind 17 px lift floated over half blocks, and raising the minimum plus 1 px made every step airborne (no `is_on_floor()` to chain the next one); now the body never leaves the floor, so a run of half blocks is climbed in a row. It only climbs one tile: 2+ tiles must be jumped. The sprite stays that lift below and rises interpolated in `step_duration` (0.08 s) so the hop isn't visible. Verified 2026-11-26 with headless 8/16 px steps, narrow ledges, chained steps and 1×–64×; F5 visual pending. **2026-12-03 (T-0121)**: the horizontal, headroom and support probes use `recovery_as_collision = true`, so a 15 px lift for a 16 px step is rejected instead of leaving the feet 1 px inside; `tools/player_physics_probe.gd` walks a synthetic 16 px step at x64 and climbs it.
- Attacking or guarding blocks jump and turn; while attacking it moves at 38%.
- Camera: `Camera2D` `offset (60,-102)`, physics `process_callback` (0). The follow target is `player.global_position`, never `camera.global_position`: using the camera's previous position makes the smoothing offset permanent. Each frame the global position is rounded to a whole pixel; on a step jump the Y advances up to 6 px/frame while the offset is ≤18 px. Measured over 1,200 frames on seeds 12345, 67890 and 20261029: max offset 10.21 px, max camera movement 6 px/frame and final offset after settling <0.28 px. `_diag.gd` repeats this check per seed.

## Sprite motion (2026-12-16)

- `scripts/player_motion.gd` (`PlayerMotion`) is visual only: no body, collider or velocity. `player.gd` calls `track()` after each `move_and_slide` and `update()` in `_process`.
- Air: the `jump` art (unused before) is not played as a clip; the vertical speed picks rise, apex or fall, and the landing crouch holds 0.14 s when standing still.
- `ALIGN` corrects each `run_right`/`jump`/`hurt` frame: the pack's frames are not centred (the head moved up to 22 px while running). Re-measure it if the art changes.
- Walk and run cycles follow the real speed (`WALK_REFERENCE`, `RUN_REFERENCE`). Squash/stretch is a spring around the feet; the lean is a shear.
- Film strip: `tools/motion_shot.gd`.

## Combat

- Left click: `attack_1/2/3` combo, `combo_window` 0.35 s, `hitbox_damage` 20. Every swing draws the Sprite Fusion slash (T-0139, three shapes T-0149): 1 rises, 2 falls, 3 stabs, with geometry copied from the art and the animation's own duration; enemies do not use it (`docs/fx.md`).
- Right click or E: guard (10 + 14.4/s, 20 % faster drain since 2026-12-15, T-0171; before 15 + 20/s, tuned 2026-11-13); blocks frontal damage (`from_front`). A normal block outside the perfect parry window costs `guard_block_stamina_fraction` (0.4 = 40 % of `max_stamina`); if it empties the bar, guard drops immediately.
- Parry: `parry_window` (0.2 s) from when the guard is raised. If a frontal hit lands within the window, it deals no damage, returns `parry_stamina_refund` (30) and fires `fx.parry()` (sparks, `PARRY!`, flash and shake); the window is consumed and the rest of the guard blocks normally. When the window opens a subtle notice plays (`fx.parry_ready()`). Every perfect parry emits `parried(attacker)` so the enemy can react: the wolf's charge is cut and it stays stunned 0.8 s (2026-11-13).
- Anti-spam: `parry_cooldown` (0.3 s) is added to the window when it opens (`_parry_cooldown_timer = parry_window + parry_cooldown`), so holding or mashing the click doesn't chain parries and each attempt pays the guard (10 + 14.4/s). A successful parry also resets that cooldown.
- Guard and parry don't push: `_apply_damage()` returns whether the hit actually removed health and `take_damage_from()` cuts before the knockback/knockup when it didn't.

## Item hooks (2026-11-17)

- `signal jumped`: emitted after a normal jump starts; `TricksterCodexPassive` uses it to store up to 3 charges.
- Bow: left click is always melee. The first enemy hit is passed to `BowPassive.lock_target()`; from then the bow fires at it every 3 s (`fire_interval`) until it dies. Hitting another enemy retargets, and repeated hits on the same enemy keep the cadence. `BowPassive` spawns `player_arrow.tscn`.
- Trickster's Codex projectiles emit `hit_enemy`; each hit adds `set_temporary_speed_bonus()` +5 % for 3 s, max 3 stacks (+15 %). The multiplier applies in `_physics_process` and expires on its own.
- `apply_invulnerability(seconds)`: `_apply_damage()` ignores the next hit while `_invulnerability_timer > 0` and consumes the window; `take_damage_from()` also drops knockback/knockup for that hit.
- `apply_control_lock(seconds)` and `teleport_forward(distance)`: used by `Teleport`; the second one advances in 4 px steps with `test_move`, so it stops before a wall.
- `arm_chain_perpetua(...)`: stores a 20 s charge; the next enemy that removes health is burned, and immobilized if it already had burns.
- `_apply_damage()` still applies knockback under debug immortality, but not under the invisibility window.

## Stats (2026-11-05)

- Base in `player.gd` ("Combat stats" group): `attack_speed` 1.0 (scales the attack animation and with it the combo cadence), `crit_chance` 0.05, `crit_damage` 2.0 and `luck` 0 (percentage points of drop). Speed is `move_speed` (130).
- Base critical: `_deal_damage()` makes its own roll after the passives and multiplies by `crit_damage`; passives like `amuleto_critico` still roll separately. A critical is announced in `fx.enemy_hit(..., critical)` with more gold sparks, a 12 px number and a short shake.
- Luck: `EnemyBase._luck_drop_bonus()` adds `luck × 0.01` to any loot `drop_chance` (with 0 nothing changes).
- API for passives: `add_attack_speed()`, `add_crit_chance()`, `add_crit_damage()`, `add_luck()`.
- `UILayer/StatsPanel` panel: 2-column `GridContainer` created by `_ensure_stats_ui()` on the left (5, 82, under the coin line). **On by default since 2026-12-04 (T-0151)**, after T-0133 had hidden it: `Player.show_stats_panel` gates it; `modulate` alpha 0.6 and 9 px font with shadow. `_update_stats_ui()` runs every frame but only rewrites labels whose value changed; Speed includes `_temporary_speed_bonus` and Crit. chance combines the base roll with passives exposing `display_crit_chance()`. The Crit. chance value turns **red** (`_update_crit_color()`) whenever it sits above the base `crit_chance`, to mark the bonus as not part of the base stat.
- Projectiles: `modify_projectile_damage()` runs `trigger_attack_passives()` and then `trigger_projectile_passives()`, so ranged-only hooks like `RangedMasteryPassive.on_projectile_attack()` never fire on a melee hit.
- **Poison (2026-12-04, T-0145)**: `apply_poison(dps, seconds)` refreshes instead of stacking and ticks once per second straight into `health`, so guard, parry, defence and `apply_invulnerability()` do not stop it; each tick fires `fx.poison_tick()`, a `PoisonAura` hangs from the body and `UILayer/Poison` shows `POISONED Ns` at the bottom centre. `_die()` clears the status. No enemy applies it right now: the slime's bite lost its 1.5 dps / 3 s dose on 2026-12-04, but `EnemyBase.poison_dps` / `poison_seconds` remain for future ones.
- **Slow (2026-12-04, T-0152)**: `apply_slow(multiplier, seconds)` is the hazard slow of the poison puddle (0.8 = 20 % slower). It only touches movement (`effective_move_speed()` multiplies by `_slow_factor`, and attack-move follows), never stacks — the strongest wins — and renews while the player stays inside, so leaving clears it in `slow_seconds`. The viking chill is separate and multiplies on top.
- Health `max_health` 100: `take_damage()`, `heal()`. `_die()` is final (2026-11-13): locks the player, plays `death`, emits `died`; `Game._on_player_died()` erases the run slot and shows `DeathScreen` after 1.4 s. There is no revive, and a dead run is never saved (`SaveGame.save_run()` refuses health ≤ 0, the pause menu skips it and `player.is_dead()` exposes the state).
- **Black-hole pull (2026-12-12, T-0165)**: `pull_towards(point, strength, seconds = 0.05)` adds `±strength` to `velocity.x` for as long as the void hole keeps renewing it; walking or jumping against it still moves the body. It is a nudge, not a lock: no input is taken away.
- Enemy push: `take_damage_from(amount, attacker_pos, knockback, lock, knockup)` applies damage and, if the guard doesn't block it, `apply_knockback()` / `apply_knockup()`. While `lock` lasts (0.12–0.15 s) horizontal input is ignored.
- `is_guarding()` for enemy areas that distinguish blocking (demon fire).
- The player's body only collides with the world (`collision_mask` 1): it passes through enemies, can't climb on them. Damage and hits go through `Area2D`.
- Passing through an enemy costs a contact hit (2026-11-13): `_update_body_contact()` queries the physics space with the player's own collider (mask `ENEMY_LAYER` 4) and applies `body_contact_damage` (5) through `take_damage_from()`, so a frontal guard/parry still blocks it and there is no knockback. Each enemy has its own `body_contact_cooldown` (1 s); `0` in `body_contact_damage` disables the whole thing. Enemies that already hurt with their own hitbox (`EnemyBase.uses_custom_contact_damage()`, the wolf) are skipped so the hit doesn't stack.
- Coins: `current_coins`, `initial_coins`.

## Initial fall (2026-11-03, retimed 2026-11-10)

- `scripts/world/fall_intro.gd` defaults: `fall_height_px` 260 and `fall_speed` 620, so the drop lasts ~0.4 s (it used to be 520 px at 300 px/s, ~1.7 s) plus the 6 tiles the generator leaves between the spawn point and the ground; `max_seconds` 3 is only the safety net. Change the exports, not the world generator.
- Three public variables handled by `scripts/world/fall_intro.gd`: `control_enabled` (false = no input, jump, attack or guard), `camera_follow_enabled` (false = camera doesn't follow) and `fall_speed_cap` (fall speed cap in px/s, 0 = no cap).
- With `control_enabled = false`, `_physics_process` cuts before stamina/combat: it brakes X, applies gravity ×1.6, limits Y and calls `move_and_slide()`. The animation keeps updating.
- **Large frames** (T-0122, reworked T-0133): when `delta > 1/30 s` (debug speed or a frame spike), `_move_and_slide_substepped()` splits the frame into up to 64 `move_and_slide` calls that each advance at most `MAX_MOVE_PX_PER_FRAME` (16 px), then restores the real velocity. The body cannot tunnel through the ground and the player still covers `move_speed × delta`. Before, the velocity was clamped to 16 px per frame and the player crawled at high debug speeds. At 60/120 FPS it is a single call. Probes: `tools/speed_probe.gd` (x32 covers exactly the expected distance) and `tools/player_physics_probe.gd` (16 px step at a large frame + 600 frames at x = 10,000,000 with x64, no fall).
- **Step-up validation** (T-0121, T-0133): `_try_step_up()` looks for the first contact ahead, lifts 1..`step_height+1` px and accepts the lowest lift where the raised destination does not overlap a solid (`intersect_shape` with the body shape, `test_move` alone reported a body 1 px inside the step as free) and has ground within 2 px below the feet (`test_move(..., recovery_as_collision = false)`). The real ground at 7000 m accepted a 15 px lift for a 16 px step and the player climbed half a pixel and fell back forever. Probe `tools/step_up_probe.gd`: walk from 112,000 to 115,240 px, 10 spots, 0 stalls (was 3).
- By default all three stay at their normal value (`true`, `true`, `0`): outside the intro the player behaves as before.
- **Spawn: the bush covers, then the body walks out (T-0120 · T-0129 · T-0142)**: `FallIntro` sets `spawn_run_animation` while control is off, but only after `run_delay_seconds` (1 s since the appearance starts): the fall and the landing play their normal animation and then the run cycle leads into the walk out. There is **no fading and no invisibility** at spawn (T-0142 removed it): a static copy of the spawn bush is drawn in front of the player (`z_index` 11) and covers him the whole time. Once on the ground, `spawn_auto_walk` makes him run to the right on his own with `effective_move_speed()` and normal physics, until he passes the copy's right edge plus `exit_margin_px` (24 px); then the copy goes away, the real bush comes back behind him and control returns. `max_walk_seconds` (2.5 s) gives control back anyway if something blocks him. `_update_animation()` returns early on the flag and `_finish()` clears both flags.

## Debug (temporary, 2026-11-03)

- **Switched from the settings panel (2026-11-27, T-0101/T-0107)**: **Settings → Debug
  tools** (`[debug] tools` in `user://settings.cfg`) turns the whole node on or off live,
  without reopening the game, and it ships off. Off, `debug_tools` builds no notice,
  listens to no key and forces `Engine.time_scale = 1`; the `enabled` export stays as an
  inspector override for a scene run from the editor. The shortcuts below only apply while
  it is on.

- `scripts/debug_tools.gd` (`DebugTools`, `debug_tools` node in `game.tscn`): KP7 halves `Engine.time_scale`, KP9 doubles it (no cap) and KP8 resets it to x1 (2026-11-12, T-0053); KP4/KP6 do a fast travel of 64 tiles left/right (`teleport_distance_tiles`) landing `teleport_above_ground_tiles` (4) above the ground at the destination, not 10 tiles above the current position: `WorldGenerator.ground_y_at()` gives the top row there and the destination chunks are refreshed in the same frame, so it never ends inside a slope. `start_speed` (default x1) is the speed at startup and `MIN_SPEED` (0.001) the floor, so halving never reaches x0 and freezes the game. The notice shows the current factor (`x0.5`, `x2`…).
- **KP5** toggles immortality (`player.toggle_immortal()` → `immortal`): with it active `_apply_damage()` exits without touching health; the push/knockback from `take_damage_from()` still applies. The debug notice shows `immortal yes/no`. It's an independent numpad key; it doesn't use slots 1-3.
- **KP3** jumps to the next structure to the right (`WorldGenerator.next_structure_x()` searches up to 64 chunk data blocks, generating them) and **KP0** to the start of the next biome run (`next_biome_start_x()`); both land above the ground at the destination with the same `debug_teleport` as KP4/KP6.
- **KP .** (numpad dot, or **Ctrl+.** on the top row) jumps straight to the next **castle door** on the right: `WorldGenerator.next_castle_door_x()` searches the same 64 chunks but keeps only the door structure (`CASTLE_DOOR_STRUCTURE_PATH`, `resources/world/structures/tower_test.tres`), so ruins, tents and stalls are skipped. It lands above the ground beside the tower, where the `F: enter` prompt appears, and **does not enter** (the door keeps its own one-visit rule, T-0134). Inside a castle it calls `DungeonGenerator.next_door_x()` and lands above the current floor's exit/stairs door, again without using it; the world is unloaded there.
- **Ctrl + top-row digit (2026-12-04)** answers to the same tools as the numpad (`Ctrl+7` = `KP7`, and so on), so a keyboard without a numeric pad loses nothing; the plain digits stay with the consumable slots. It is read in `_input`, not `_unhandled_input`, because `inventory.gd` matches `use_slot_N` **without** exact modifiers — `Ctrl+1` would otherwise drink a consumable. Two digits are new: **Ctrl+1** respawns the training dummy (it is gone for good once killed) and **Ctrl+2** takes the player to the castle's **top floor** (`DebugTools._go_to_boss_arena()` → `DungeonLayer.debug_enter_top_floor()`), replacing the old open-world `DebugBossWizard` summon — the boss is now tested where it really lives, arena and all (2026-12-05, see `docs/dungeon.md`).
- **Black-hole pull (2026-12-05)**: `pull_x` (a fraction of the move speed, folded in with `direction = clampf(direction + pull_x, -1, 1)`) and `pull_y` (px/s², added to `velocity.y` like gravity) are written by `wizard_black_hole.gd`. Folding `pull_x` into the direction instead of adding to `velocity` is deliberate: `move_toward()` would eat an added velocity every frame, while a folded value stays bounded by `effective_speed` and can still be out-walked with the opposite key. The hole clears both when the player leaves its radius and from `_exit_tree()`, so a freed hole can never leave the player stuck mid-drag.
- Travel calls `player.debug_teleport(offset)`: it moves, cuts velocity, clears the visual step offset and resets `_cam_y` so the camera doesn't drag the jump.
- `_exit_tree` returns `time_scale` to 1.0: leaving the scene doesn't leave the game sped up.
- The notice's second line is `pos · tile · chunk · seed · diff · fps`; `chunk` is `WorldGenerator.chunk_at_world_x()` and the FPS counter reads `Engine.get_frames_per_second()` every frame while the debug tools are on (2026-12-15, T-0170).
- The test items (KP1/KP2 give a random consumable/passive, KP_DIVIDE clears all) live separately, in `scenes/inventory/inventory.gd`, and follow **Ajustes → Debug tools** (`GameSettings.debug_tools`, T-0140): with the switch on they work again, with it off no key reaches the game. A path that no longer exists is skipped with a warning instead of silently doing nothing.

## Traps

- Turn with `sprite_pivot.scale.x`, never `flip_h`: with `flip_h` the feet shift because of the sword padding.
- Movement is read with `Input.is_key_pressed` raw, not with the `movement` action in `project.godot`.
