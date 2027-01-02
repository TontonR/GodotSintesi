# Enemies — `EnemyBase` and the active catalog

_2026-10-20 · 2026-11-01 · 2026-11-10 · 2026-11-12 · 2026-11-13 · 2026-11-17 · 2026-11-19 · 2026-11-27 · 2026-12-01 · 2026-12-03 · 2026-12-04_

## What it does and where it lives

- `scripts/enemies/enemy_base.gd` (`CharacterBody2D`) holds all the shared AI: detection,
  chase/flee, attack, damage, loot and death. Each enemy scene in `scenes/enemies/` has its
  own script with `_init()` stats and only overrides behavior when it differs.
- Scenes are scaled ×2 at the root (`scale = (2, 2)`), so sprite, collider and areas are
  doubled; the slime is the exception at ×1.2. The generator rests the **bottom of the
  collider** on the ground (`_body_bottom()` already multiplies by the scale), not the origin,
  plus `spawn_y_offset` (the ghost rises 6 px because its tail draws below the collider).
- They find the player through the `player` group and only collide with the world
  (`collision_mask` 1): ground enemies walk through each other and cannot be climbed.
  The flyers are the exception: ghost and demon use mask 0 (they pass through the world);
  their sword hurtboxes are on layers 4 and 3 respectively.
  The player walks through them too (2026-11-13: slime, skeleton and archer still had
  mask 3 and got shoved by the player), and crossing a body costs the player a contact
  hit (see `docs/player.md`). Damage travels through `Area2D`, never through bodies.
- AI priority: **flee > attack > chase**. Children override `_update_behavior`,
  `_start_attack`, `_perform_attack` or `_on_death` when needed.

## Base exports (`EnemyBase`)

- Basic: `max_health` 10, `base_attack` 5, `base_defense` 0, `knockback_defense` 0,
  `speed_movement` 50, `attack_cooldown` 2, `step_height` 16, `spawn_y_offset` 0.
- Config: `flying_enemy` (floating motion, no gravity); `ranged_enemy` + `projectile`
  (**not `projectile_scene`**) + `projectile_speed` 200 / `projectile_damage` (−1 = use
  `base_attack`) / `projectile_spawn`; `flee_enemy` + `flee_area`.
- Attack: `attack_impact_delay` 0.5 and `attack_duration` 1.0 (the enemy stands still while
  attacking; the hit lands on impact and the animation finishes before releasing it).
- FX: `has_blood` (default `true`; `false` on skeleton) + `blood_color` (default `0.82, 0.11, 0.1`; green on slime/toad, dark purple on demon, arcane violet on wizard, blue on ghost) feed both `fx.enemy_hit()` and `fx.enemy_death()`. New alternative: `shatters` (default `false`, incompatible with `has_blood`) makes the enemy break into many pixels (`SpriteFusionShatter`) instead of bleeding; the skeleton uses it (`shatter_color` bone tone). Ghost now bleeds blue instead of shattering.
- Loot: `coin_drop_chance` 0.45, `coin_drop_amount` 1, `item_drops`
  (`Array[LootEntry]`), `loot_drop_spread` 15, `loot_drop_y` 15. Full rules in
  [`docs/loot.md`](loot.md).
- Difficulty: `health_multiplier` 1.35 and `attack_multiplier` 1.25 are applied in
  `_ready()`, after the children's `_init()` and the scene overrides.
- **Global spawn difficulty (2026-12-03, T-0128; exponential-ish, no cap since 2026-12-18, T-0210):** `EnemyBase.difficulty_for(meters, days, night)` returns `exp(km / 30) × (1 + 0.06 × days) × (1.15 if night else 1)`, **with no cap**. It stays near ×1 until ~30 km and becomes very noticeable from there. `_ready()` freezes it in `difficulty_multiplier` and multiplies health and attack; speed and loot are untouched. Enemies already alive never rescale. Distance comes from `WorldGenerator.meters_at(global_position.x)`, days from `DayNightCycle.days_elapsed()`; outside `game.tscn` it falls back to 1.0. Enemy count per chunk is separate and **linear with its own cap** (`WorldSpawns.enemy_count_multiplier`: from ×0.5, +0.05 per chunk, ×10.0 cap; T-0210). The debug overlay shows the current `diff X.XXx`.
- `take_damage(amount, critical = false)` announces criticals to `fx.enemy_hit()`. Any
  override (skeleton) must repeat that signature and pass `critical` to `super`, or the
  scene won't parse.
- API used by passives: `apply_slow(multiplier, seconds)` and the
  `PlayerPassives.trigger_kill_passives()` notice on death.

## Grabs (2026-12-16 · 2026-12-18)

`scripts/enemies/enemy_grab.gd` owns the flow (red ring → approach → hold → escape or finisher) and replaces the AI while busy. Each move is a child in `scripts/enemies/grabs/`, returned by the enemy's `_make_grab()`; `grab_chance` > 0 turns it on. Since T-0208 the four grabbers rolled **`grab_chance = 0.15`**; on 2026-12-27 (PR #20, lowered from 0.35) every grabber, bosses included, rolls **0.20** (20 % per attack opportunity), and the first attack is never a grab and two never come in a row; the first 3.2 s (`grab_cooldown × 0.4`) never grab either.

| Enemy | Move | Escape (`GrabPrompt.Kind`) | Failing |
|---|---|---|---|
| Orc | charges and lifts the player over his head | `MASH`: SPACE | slam into the ground, ×1.5 |
| Skeleton | leaps on his back, bites 3 every 0.9 s | `ALTERNATE`: A and D in turns | last bite, ×0.9 |
| Viking | axe against shield, pushes him back | `TIMING`: SPACE on green, 3 times | axe blow ×1.5, long throw and chill |
| Slime | hops on him and swallows him, 2 per s | `SEQUENCE`: 4 keys of WASD | spat upwards, ×1.5 and slowed 2.5 s |
| Werewolf | pounces (up to 150 px) and pins him on his back | `REACT`: one WASD key at a time, 0.9 s each, 4 hits; a miss bites ×0.5, 2 misses fail | maul and throw, ×1.6 |
| Mutant toad | tongue from where it sits (150 px), reels him in | `PULL`: hold the key away from the toad | swallowed and spat out, ×1.8 and slowed 2.5 s |
| Boss wizards | telekinetic grip, only when hugged (instead of the nova) | `SEQUENCE`: 6 keys in 4.6 s; a wrong key costs 3 | lifted, spun and slammed, ×1.4 |

- Guard does not stop it. Dodge: be in the air, walk out of reach or perfect parry. A miss leaves the enemy still for 0.8 s.
- Random (2026-12-18): every attack rolls `grab_chance`, but the first attack of an enemy is never a grab and two grabs never come in a row (`ATTACKS_BETWEEN_GRABS`). `max_start_distance` limits the wide moves (pounce, tongue, grip).
- `grab_cooldown` 8 s per enemy (10 s for bosses); after any grab the player cannot be grabbed for 4 s.
- While held only the holder can hurt the player (poison still ticks). The lifts and turns are drawing only (`player.hold_pose()`): the body stays on the ground, so it never ends inside a wall.
- `scripts/ui/grab_prompt.gd` swallows every key but Escape.
- Look (God of War, 2026-12-20): no panel; round dark buttons with a gold rim (`_button`), wide ones for SPACE/HOLD (`_capsule`), gold title between lines, a ring that closes in on the REACT key, arrows on PULL, gold rings on each good press, a red vignette that beats faster as time runs out, all at `UI_SCALE` 1.5. `scripts/ui/cinematic_bars.gd` (`CinematicBars`, shared, layer 9) slides black bars in while a prompt is on and gives `flash()`.
- Check: `tools/grab_probe.gd` plays every outcome in `game.tscn`.

## Damage over time (2026-11-17)

- `EnemyBase.apply_burn(dps, seconds, max_stacks = 5, special = false)` stores independent stacks.
  Normal burns stop at `max_stacks`; `special` is separate and only one can be active.
- `get_burn_count()` counts normal burns; `has_special_burn()` and `has_dot()` expose the state to
  passives (`AlmaPenaPassive`, `PenaPassive`).
- Ticks every 1 s and calls `_apply_dot_damage()`, which bypasses defence and does not flash the
  sprite. Each tick calls `fx.burn_tick()` (orange number + embers) and still triggers `_die()` normally.
  `_dot_tick` accumulates `delta`, so the per-tick number is `dps × elapsed` (double the old 0.5 s tick,
  same total dps).
- `apply_immobilize(seconds)` blocks movement and new behavior in `_physics_process()`; it does not
  cancel an attack that was already in progress, nor clear the burn.
- `ChainPerpetualConsumable` arms the player; on the next enemy hit the player applies a burn and,
  if the enemy already had burns, immobilizes it for 2 s.
- **Poison (2026-12-04, T-0145)**: `apply_poison(dps, seconds)` keeps a single status that
  **refreshes and never stacks** (the strongest dose and the longest time win), exposed through
  `has_poison()` and `poison_dps_now()`. It ticks once per second in `_update_poison()` and goes
  to `_apply_poison_damage()`, which writes `health` directly: guard, defence and i-frames do
  not stop it, and each tick calls `fx.poison_tick()`. While it lasts the sprite carries
  `POISON_TINT` (the red hit flash returns to that tint, not to white) and a `PoisonAura` hangs
  from the body; `has_dot()` answers true while poisoned too. The exports `poison_dps` /
  `poison_seconds` (group *Poison*) make an enemy leave the status on hit through
  `_deal_damage_to()`. No enemy ships a dose right now: the slime used to leave 1.5 dps for 3 s and
  lost it on 2026-12-04 (slimes carry no poison at all).

## Catalog (stats before the difficulty multipliers)

| Enemy | Scene / script | HP | Damage | Speed | Cooldown | Notes |
|---|---|---|---|---|---|---|
| Orc (ogre) | `orc.tscn` / `orc.gd` | 50 (67.5) | 15 (18.75) | 75 | 2.0 | Melee, hit window 0.66 s, 2.5 s animation |
| Slime | `slime.tscn` / `slime.gd` | 20 (27) | 6 (7.5) | 35 | 1.8 | Smallest: ×1.2 scale; its bite leaves no poison (2026-12-04) |
| Skeleton | `skeleton.tscn` / `skeleton.gd` | 40 (54) | 10 (12.5) | 50 | 2.0 | The first hit it takes deals 0 (flash only) |
| Archer | `archer.tscn` / `archer.gd` | 30 (40.5) | 8 (10) | 55 | 2.2 | Ranged, arrow at 240 px/s |
| Werewolf | `werewolf.tscn` / `werewolf.gd` | 60 (81) | 10 (12.5) | 75 | — | Roams, charges at 140; after 2 charges, a jump ×2; a perfect parry stuns it 0.8 s |
| Mutant toad | `mutant_toad.tscn` / `mutant_toad.gd` | 50 (67.5) | 8 (10) | hop 150 | — | High jumps; every 3 landings fires 3 projectiles |
| Ghost | `ghost.tscn` / `ghost.gd` | 40 (54) | 5 (6.25) | 85 | 2.0 | Flying, flee, ranged, teleport; **cemetery** |
| Demon | `demon.tscn` / `demon.gd` | 180 (243) | 5 (6.25) | fly 70 | — | Fire jet, guard stuns it; **cemetery** |
| Viking | `viking.tscn` / `viking.gd` | 45 (60.75) | 12 (15) | 55 | 2.0 | Ice-axe overhead (impact 0.15 s, 0.4 s total); **chills** attack + move speed for 3 s |
| Bad Faith Wizard | `bad_faith_wizard.tscn` / `bad_faith_wizard.gd` | **750 (1012.5)** | 15 (18.75) | 45 | 2.0 | **Boss**: 4 cast types (golden `attack2` push, black hole), pulls 2 knights, takes 75 % damage while they stand, 50 % invuln phase break, shuttles between the arena's two doors (never walks) |
| No-honour Warrior | `no_honour_warrior.tscn` / `no_honour_warrior.gd` | 55 (74.25) | 11 (13.75) | 50 | 2.0 | Swing (0.15 / 0.4 s); **parry = roll** to the player's back, ice-cyan FX |

Ghost and demon were unreachable until T-0119 (2026-12-03): the **cemetery** lists both
again, together with the skeleton. To remove one, delete its scene from that biome's
`enemy_scenes` **and** its count from `enemy_counts` (same order); there is no
`DISABLED_ENEMY_SCENES` list any more.


## New trio: viking / wizard / warrior (2026-11-27)

- Names are snake_case taken from the asset folders (`viking`, `Bad Faith Wizard`,
  `No_honour_warrior`). Each has `idle` + `walk` + `death` in its own `*_frames.tres`,
  the `body_hitbox` to receive damage and `detection_area` (r=200) to chase the player.
- **Attacks (2026-12-01)**: each `*_frames.tres` gained an `attack` animation and each
  scene an `attack_range` Area2D (layer 16 / mask 2) at `position (14,-12)` with a 20×20
  rect, so `_update_behavior()` reaches `_start_attack()`. **Exception: the wizard** now
  sits at `(60,-12)` with a `120×48` rect (world 240×96, i.e. 240 px in front, y −72…+24)
  because it is a ranged boss — see below. Frames come from viking sheet row 8
  (4 f), wizard `Attack1.png` (8 f), warrior `_Attack.png` (4 f), all at 10 fps. The
  `_init()` blocks set `attack_animation` plus `attack_impact_delay` / `attack_duration`:
  viking and warrior `0.15 / 0.4`, wizard `0.4 / 0.8` (wind-up is dodgeable on purpose).
  The wizard is the exception on variants: `Attack2.png` (8 f, 10 fps) became `attack2`
  and is picked in `_pick_cast()` **before** the base wind-up, so it starts on frame 1 —
  see the boss section. The packs still hold unused attack rows.
- Each `_on_death()` disables `body_hitbox`, plays `death` and awaits `animation_finished`
  before `queue_free()`; the base `_die()` stops the sprite right before calling it.
- All three face right (the `sprite_faces_right` default). Per-scene sprite scale and Y put
  the feet on the collider bottom: viking `0.8` @ `-23`, wizard `0.6` @ `-25`, warrior `1.0`
  @ `-40` — measured from each sheet's frame content, so do not reuse one value blindly.
- Taking damage keeps the red `_flash_hit()` flash; no hit animation was added on purpose.
- Spawned by biome/structure (updated 2026-12-04): `viking` (scale 1.6) spawns exclusively in `nieve.tres`; `no_honour_warrior` (scale 1.3) spawns only inside castles (`DungeonGenerator`, 2 per floor) and abandoned ruins (`WorldChunkBuilder`, 1–2 per ruin);   `bad_faith_wizard` is the castle top-floor boss.
- **No exclusive loot yet** (T-0081/T-0084): `viking`, `no_honour_warrior` and
  `bad_faith_wizard` ship with an empty `item_drops`, so they only roll the base coin
  chance. The boss loot and the exclusive structure items are still open.
- **Warrior parry (2026-12-01: now a roll)**: exports `parry_window` (0.7 s) and
  `parry_cooldown` (2.5 s). `_update_parry()` ticks them and only while `_player` is valid,
  so the `parry_ready` cue never spams the map. While the window is open `take_damage()`
  calls `_start_roll()` instead of taking damage: sparks, `roll` (12 f @ 16 fps = 0.75 s,
  measured in `_ready()`), and `_roll_target_x = player.x + behind * roll_offset` where
  `behind` comes from the new `player.is_facing_right()`. During the roll
  `_physics_process` runs `_step_roll()` instead of `super(delta)` (gravity + fitted dash
  + `move_and_slide`), the dash speed is capped by `roll_max_speed`, and `take_damage()`
  returns early — the tumble is i-frames. Burns ignore all of it because
  `_apply_dot_damage()` never goes through `take_damage()`.
- **Parry colour**: `fx.parry()`, `fx.parry_ready()` and `fx.block()` take an optional `tint`
  (`Color.TRANSPARENT` = default), so the player's gold is untouched and the warrior
  passes `no_honour_warrior.PARRY_TINT = Color(0.45, 0.85, 1.0)` (ice cyan). T-0201 aims
  the return arc at the player, shortens the window pulse to `minf(parry_window, 0.22)`
  and keeps the enemy parry lighter (`PARRY!` 10 px, `shake(0.9, 0.1)`, flash 0.12, no
  hitstop).
- **Viking chill (2026-12-01)**: `viking._deal_damage_to()` compares the player's health
  before/after `super` — a guard, parry or i-frame leaves it untouched, so nothing
  refreshes — and then calls `player.apply_viking_curse()`. That sets
  `_viking_curse_timer = viking_curse_duration` (3 s, **restarts**, never stacks) and is
  read through `effective_attack_speed()` / `effective_move_speed()`, used by the attack
  `speed_scale`, by `effective_speed` and by both HUD stat lines. The two multipliers are
  exports (`0.6` attack / `0.75` move) under the `Viking curse` group; since attack-move
  is `move_speed * 0.38`, slowing `move_speed` slows it too.

## Wizard boss (2026-12-02, second balance pass)

- **HP 750 base** (1012.5 with `health_multiplier` ×1.35). `base_attack` stays 15 (18.75),
  `ranged_enemy = true`, `projectile_speed = 240`. `damage_taken_multiplier = 0.75`.
- **Summons**: `summon_scene` = `no_honour_warrior.tscn`, `summon_count = 2`. `_summon_wave()`
  runs at the end of `_ready()` and again from the phase break, once only
  (`_second_wave_done`). Knights land `summon_offset` (72 px) to each side, clamped inside the hall when `dungeon.clamp_x_to_hall()` exists, with `y = _ground_y_at(x)` (checks group `dungeon` first, then `world_generator`, ignoring `NAN`), and only those kept in `_summons` count —
  `_living_summons()` prunes invalid / queued / `_is_dead` entries, so the map is never
  scanned.
- **Summoned knights are deliberately weaker** (set **after** `add_child`, so
  `attack_multiplier` ×1.25 cannot touch `summon_base_attack`): `summon_scale` **0.8**
  (2026-12-05, was 0.7: at the wild knight's 1.3 root scale that is 1.04, i.e. ~92 % of
  the player's 27.2 px collider instead of ~80 % — bigger, but still the smallest body on
  the field), `summon_base_attack` **8**
  (a wild one lands 13.75: 11 × `attack_multiplier` 1.25), `summon_attack_cooldown` **2.6**
  (wild 2.0) and
  `summon_attack_impact` **0.3** (wild 0.15) — slower to swing, not just softer.
  They fade in from alpha 0 and carry `summon_tint` (0.5, 0.4, 0.68) on the **root**, so
  the red hit flash cannot erase it.
- **Dark portal on arrival**: `summon_portal_scene` = `summon_portal.tscn`, spawned by
  `_spawn_portal()` at the knight's feet. `summon_portal.gd` builds a near-black tear
  (`Polygon2D`), a violet `Line2D` rim that snaps open with a back-ease and a
  `CPUParticles2D` spark burst, then frees itself after `lifetime` (0.7 s). Purely visual.
- **75 % cut**: `take_damage()` multiplies by `damage_taken_multiplier` while
  `_living_summons() > 0`, then calls `super`, then checks the phase break (so a killing
  blow never triggers it). While `_phase_invuln > 0` the hit is ignored outright.
- **Three casts** picked in `_start_attack()` → `_pick_cast()` (so the chosen
  `attack_animation` is already set when the base plays it at line 315) and consumed by
  `_perform_attack()`:
  - `_shoot_burst()` fans `burst_count` (3) `wizard_projectile`s over `burst_spread_deg`
    (46°) from `Pivot/projectile_spawn` `(13.5,-43)` (the floating rune orb, measured off
    `Idle.png` frame content). **12 per ray** (`projectile_damage = 12.0` in `_init()`).
  - `_spawn_fire_column()` drops `dark_fire_column.tscn` at the player's position with
    `setup()` **before** `add_child()`. **20 on the eruption, then 2 per tick**
    (`fire_erupt_damage` / `fire_tick_damage`), tick every `fire_tick` (0.5 s).
  - `_repel_player()` pushes to the edge of `detection_area` — **0 damage**
    (`repel_damage = 0.0`): the shove *is* the attack.
- **Repel gating**: `repel_chance` **0.15** on a roll **plus** the forced trigger inside
  `repel_forced_range` (70 px), **both gated by `repel_cooldown` (6 s)** —
  `_repel_cd_left` ticks in `_physics_process()`, so it can never chain while the player
  hugs the wizard.
- **Repel tell (no audio in the project yet)**: golden `REPEL_TELL` (1.0, 0.82, 0.32)
  tweened onto the root modulate by `_set_tell()` during the wind-up and released by
  `_end_repel_tell()`, plus the **`attack2`** animation (`Attack2.png`, 8 f, 10 fps).
  `attack2` **is** the push — it is also what the phase break plays.
- **Repel physics**: `gap = minf(_vision_range(), repel_max_distance) - distance`,
  `_vision_range()` reads the `CircleShape2D` radius × `global_scale.x` (640 world px since
  2026-12-05, see below) and `shove = sqrt(2 * friction * gap)` — fitted from
  `player.friction` (1000) so the slide lands *on* the radius instead of overshooting.
  `repel_max_distance` (400) is the ceiling: without it, growing `detection_area` would turn
  the nova into a cross-arena launch. The hit goes through
  `take_damage_from(0, pos, 0.0, repel_lock, 0.0, self)` (0 damage, but the control lock
  still applies), then `velocity.x` is set **afterwards** so a guarded hit still displaces.
  Note: 400 px ≈ one full screen, so the nova reads as a real get-away. Caveat: guard
  blocks the damage/lock but **not** the shove.
- **Parry vs the column**: `dark_fire_column` does a one-connect to `player.parried`
  (same pattern as the werewolf) and checks `attacker == self` — the column passes
  **itself** as the attacker (the `demon_fire` convention) so a perfect parry matches back
  to the right hazard. A match multiplies the remaining burn by `parry_burn_scale` **0.4**,
  i.e. a clean guard shortens the fire to 40 % of what was left.
- **50 % phase break** (`_phase_break()`, a coroutine so the beat is real time): sets
  `_phase_invuln = phase_invuln_time` (0.5 s) and `_second_wave_done`, freezes the AI
  (`_is_attacking = true`, `_can_attack = false`, `_attack_timer.start(attack_cooldown)`)
  so `_update_behavior()` cannot overwrite the cue, shows the golden beat for
  `phase_telegraph` (0.35 s), then plays `attack2`, fires the free push and pulls the
  second wave — invulnerable, golden and shoving at the same time.
- **Teleport (2026-12-06)**: `_physics_process()` decays `_teleport_cd_left` and, when it
  reaches 0 with the wizard idle, calls `_teleport()`: fade out (`teleport_fade` 0.16 s),
  `_land_from_teleport()` moves it to the farthest side of the player clamped by
  `dungeon.clamp_x_to_hall()` and grounded with `_ground_y_at()`, then fades back in. The
  fade sets `_phase_invuln` (same as the ghost) and freezes the AI with `_teleporting`, which
  ends with the tween. Cooldown **15 s**, slower than the ghost's 8 s, and distance
  120-240 px; `fx.dust()` marks both ends. The poison variant inherits it untouched. Gated by `shuttle_enabled`: with the 10 s door shuttle on (the arena default) teleport stays off; set `shuttle_enabled = false` to bring it back.
- **Death**: `_on_death()` calls `_die()` on every living summon before `super._on_death()`.
- `wizard_projectile.tscn` **runs `wizard_bolt.gd`** (2026-12-04), which
  `extends archer_projectile` and keeps its contract `setup(dir, speed, damage,
  shooter)`; circle r=5, **no sprite and no tint left**. The bolt is drawn by the
  script with Sprite Fusion's **Energy** recipe `bolt`
  (`assets/vfx/spritefusion/energy.ts`, pink ramp): four-disc core with four
  spinning spikes, a tapering glow trail (7 samples, 34 px max) and a 0.35 s
  impact flash (disc pop + cross + expanding ring) before it frees itself. Every
  length goes through `FIT = 0.6` so the head sits on the 5-world-px hitbox.
  The parent gained an `_impact()` hook: the arrow calls it to disappear at once,
  the bolt overrides it to flash first.
  **Not destructible (2026-12-02)**: the scene sets `destructible = false`, so
  `archer_projectile.take_damage()` is a no-op — guard and parry still stop the orb on
  contact (unchanged), but no player hit destroys it. The three attack paths read
  `is_destructible()` first and treat it as nothing: `player._register_hit()` (melee: no
  damage, no `_hit_targets` slot, no bow lock-on) and `player_projectile._hit_body()` /
  `_on_area_entered()` (arrows fly through instead of spending themselves). The archer's
  own arrow keeps `destructible = true`.
- `dark_fire_column.gd/.tscn` (2026-12-04): the visuals are Sprite Fusion's
  **Energy** plasma orb (`energy.ts`, kind `orb`, pink ramp) instead of dark fire.
  `TELEGRAPH` (0.75 s) keeps the pulsing `Polygon2D` ellipse + `Line2D` ring in
  magenta while the orb grows in over the same window → `BURN` (1.6 s): a
  Bayer-dithered ball (`orb_radius` 20) hovers `orb_hover` (56) above the ground
  line (`_base_y`, read from the collision box), six jagged filaments regenerate
  every 0.067 s, and **every ground zap is one damage tick** — `_zap()` fires on
  the `tick_interval` cadence (0.5 s) with a `CPUParticles2D` star burst, so art
  and damage cannot drift apart. Ends with a 0.4 s shrink instead of a fade.
  Once it erupts it **slides sideways** at `drift_speed` (60 px/s), the direction
  rolled 50/50 in `_ready()`; the telegraph does not move, so the warning still
  marks where the zone starts. Everything inside is a child, so the zaps, the
  warning ellipse and the sparks follow for free.
  Drawing is `_draw()` on the Area2D through `_px/_disc/_ring/_stroke`, plus
  `_bolt()` ported from the recipe's midpoint displacement + forks. `setup()`
  still takes 6 args (erupt, tick, caster, telegraph, burn, interval).

## Wizard of the Rot (meadow variant, 2026-12-04, T-0152)

- **Who**: `scenes/enemies/poison_wizard.tscn` / `scripts/enemies/poison_wizard.gd`
  (`poison_wizard`), inheriting `bad_faith_wizard`. The **meadow** castle picks it in
  `DungeonGenerator.start()` by the door's biome (`_boss_scene_for()`); every other biome
  still gets the purple wizard.
- **Inherited untouched**: HP 1012.5, `damage_taken_multiplier` 0.75, the 50 % phase break,
  the repel nova (0 damage, 6 s cooldown) and the 75 % cut while its summons live.
- **Green look, no new art**: `sprite.modulate = ROBE_TINT` (0.62, 1.0, 0.6), `_base_tint()`
  overridden so the hit flash returns to green instead of white, green `blood_color`
  (0.35, 0.85, 0.3), a `Spores` `CPUParticles2D` around the body (18 particles, 2×2 white
  pixel) and a green repel tell (`POISON_TELL`). The tint is a multiply over the purple
  sprite: a placeholder until the variant gets its own frames.
- **Two casts instead of three**: `_pick_cast()` rolls `puddle_chance` (0.4) for the puddle
  and otherwise the orb; `Cast.FIRE` (dark column) never comes out and the scene nulls
  `fire_column_scene`.
  - **Orb** (`poison_orb.gd/.tscn`, reworked 2026-12-16, T-0174/T-0175): `burst_count = 1`,
    **140 px/s** horizontal and **420 px/s²** gravity. It launches in a parabola to the
    player's spawn x at floor level (`_target`, one world ray at launch; `ground_clearance = 0`
    so it touches the floor), never deals direct damage, and has a 4 px hitbox (×1.65 on big orbs).
    **20 %** of orbs are big and brighter (hitbox and drawing ×1.65): their landing leaves a
    **6 s** damaging Sprite Fusion poison `cloud` (`BigCloud`: **58 px**, 8 dps = double the
    small burst, 0.5 s ticks through `take_damage_from`, 1 s poison per tick) anchored to the
    floor, drawn at `size` 1.12 on a 360×192 canvas so its gas and bubbles do not clip; its
    gas emits denser, overlapping puffs with lower, varied per-puff opacity. A small
    orb opens a **14 px / 0.45 s** burst (`PoisonCloud` with `deals_damage = false`):
    touching it only applies **1 s of poison** (4 dps), no damage tick. Every
    landing also spawns `PoisonBurst` (expanding ring plus round bubbles). Any death (landing,
    contact, guard, parry, player hit) opens the burst; the orb draws a green `Line2D`
    trajectory following the arc plus halo, gas trail and particles.
  - **Puddle** (`poison_puddle.gd`, instantiated by code): 1.1 s telegraph with 25 round
    Sprite Fusion `poison` recipe bubble particles (`PoisonBubbleTexture`, recipe tones) across
    the spawn zone (no outline rune, no square particles), then 3 s of pool sitting on
    the floor (`_ground_y_at(x)`, no vertical offset). Every 0.5 s inside: **2** damage through
    `take_damage_from` (so the guard and the parry count), 2 dps / 3 s of poison and a
    **20 % slow** (`player.apply_slow`, renewed each tick so it clears after leaving). Max
    **3** alive (`max_puddles`); the oldest closes early on the fourth. A perfect parry
    against it closes it at once (`attacker == self`).
- **Summons**: two normal `slime.tscn` instead of the knights, second wave at 50 %. Same
  placement (`summon_offset` 72, `clamp_x_to_hall`, `_ground_y_at`), fade in from alpha 0
  and a green spore puff (`fx.poison_pool` + `poison_tick`) instead of the abyssal portal.
  No `_dress_in_dark_fire`: slimes carry no dark fire.
- **Death**: a last spore burst and every living puddle closed, then the base corpse
  animation (and its summons die with it).
- **Exclusive loot (2026-12-18, T-0202)**: `poison_wizard.tscn` has `item_drops` with
  **Venom Bloom** (`resources/venom_bloom.tres`) at **100 %**. A `Boss`-quality passive:
  when the stab (third combo hit) starts, a wide poison fan (9 m, ±65°) goes forward once
  per stab, hit or miss (T-0207), and poisons every enemy inside (4 dps, 4 s, no direct
  damage). Full rules in [`docs/passives.md`](passives.md).

## Wizard of the Storm (red-forest variant, 2026-12-10, T-0161)

- **Who**: `scenes/enemies/electric_wizard.tscn` / `scripts/enemies/electric_wizard.gd`
  (`electric_wizard`), inheriting `bad_faith_wizard`. A **Red Forest** castle picks it in
  `DungeonGenerator._boss_scene_for()`; the meadow keeps the Rot, every other biome the
  purple wizard.
- **Inherited untouched**: HP 750, the 50 % phase break (0.5 s invulnerability, portal and
  save, T-0137) and the 15 s teleport. The repel nova stays (0 damage, 6 s cooldown), now
  read in cyan.
- **No summons at all**: `summon_scene`, `summon_portal_scene` and `fire_column_scene` are
  null, so there is no pull, no second wave and **no 75 % damage cut**: the boss always
  takes full damage. `Cast.FIRE` cannot come out.
- **Yellow robe**: `resources/shaders/storm_robe.gdshader`, applied to the sprite only in
  this variant. The violet band (hue 0.58–0.88 above 0.18 saturation) is rewritten into
  0.09–0.16 yellow keeping saturation and value, so folds, outlines, skin and staff
  survive; a `modulate` multiply could never turn purple into yellow. Blood is soft
  electric yellow (0.95, 0.85, 0.3).
- **Chain (main attack)**: `chain_nodes.gd` places 3 spots on the floor (4 in phase 2),
  one under the player and the rest to the sides, clamped to the hall and grounded. 0.7 s
  of ring plus rising sparks, and the chain arcs are already jumping between the spots
  during the whole warning (like the poison puddle's bubbles before the pool opens);
  when the ring closes the chain flashes again and every spot bursts. **9 damage per
  spot** the player's feet are standing on (radius 16 px); the **arcs between spots also
  hurt** (T-0192): the feet within `arc_half_width` 8 px of any link take one arc hit of
  the same 9 damage (no double hit if a spot already caught the player). Stepping off
  the rings and the line is the dodge.
- **Dash (`CAST_DASH`, T-0186)**: when the cast is picked the wizard locks a line across
  the flat floor toward the player (away if the wall leaves under 64 px), faces it and
  gets a cool cyan `DASH_TELL`. After the 0.4 s wind-up the Sprite Fusion `movement`
  recipe's `dash` plays (`spritefusion_movement.gd`): 0.12 s beat, then a 0.2 s slide
  eased with `1 - (1-u)^1.6`, up to `dash_distance` 400 px clamped to the hall. It is
  **only a reposition** (T-0195): it deals no damage and, while sliding,
  `is_harmless_contact()` returns `true` so crossing its body does not apply the
  player's generic body-contact hit either. The VFX adds a 12x30 wave afterimage trail,
  friction lines, floor ring, dust, smoke, sparks, skid mark and blue motion glow, and
  shakes the camera slightly at the stop. Never repeats back to back.
- **Persistent storm ceiling (T-0186)**: `SpriteFusionLightning.play_storm_sky()` is
  spawned once in `_ready()` as a sibling under the arena contents, centred on the hall
  and grounded, with puffs spanning half the hall + 700 px each side (the whole hall
  plus the viewport and margin, T-0194) and culled per camera like the strike cloud; a
  solid dark backing fills the area behind and above the puffs (T-0194), so the cloud
  covers everything horizontally and nothing shows above it. It stays visible for the whole fight and is freed on
  death. When a sky strike is picked (start of the wind-up) and again when each ring
  spawns, `warn_sky(x, seconds)` makes the whole cloud pulse blue with a brighter glow
  around the target X; `flash_sky(x)` flashes it when the bolt lands (`struck` signal).
- **Sky strike (`CAST_STRIKE`, T-0187 and T-0197; `lightning_strike.gd` from T-0184)**:
  three sky bolts per cast. Bolts still fall at **1.0, 1.5 and 2.0 s** after the cast
  pick (`FIRST_BOLT_TIME` 1.0, `strike_bolt_gap` 0.5), but the player's current X is now
  saved **much later** (T-0197): only `strike_telegraph` **0.35 s** before each bolt
  (both phases), so the rings appear at 0.65, 1.15 and 1.65 s and leave far less time
  to walk off the spot than the old 1.0 s. Each bolt is a single Sprite Fusion
  `lightning.ts` `strike` stroke (no local cloud: the persistent storm ceiling above is
  the cloud, and it pulses again for each spot), with leader, impact on the ground,
  plasma streaks, smoke, dust, scorch mark and crawling arcs, plus a strong cold white
  screen flash. **14 damage** once if the player's feet are inside the 22 px spot;
  guard/parry absorb it through `take_damage_from`. Each landed bolt leaves an electric
  **charge** on its spot (the chain spot look: ring, sparks, core) through
  `ChainNodes.setup_live()` / `add_charge()`; when the last bolt is down,
  `connect_chain()` links the charges into a chain: the arcs appear between them and the
  usual `chain_telegraph` 0.7 s warning and `chain_damage` 9 discharge follow (spots and
  arcs, T-0192). Charges closer than 12 px share one spot, so stacked bolts never
  multi-hit. Phase 2 keeps the same three-bolt cast (it only adds a second strike ticket
  to the pool).
- **Bolt**: `electric_bolt.gd/.tscn`, one per cast: 0.28 s charge in the hand, 200 px/s,
  **10 damage**, radius 5. A clean hit bursts and applies the shock; guard, parry,
  i-frames and player hits fizzle it **without** the shock.
- **Cast spread**: nova when glued or on a roll; otherwise bolts as filler with strike,
  chain and dash in the pool (phase 2 adds a second strike ticket). The chain, strike
  and dash never repeat back to back. `attack_cooldown` 2.4 s. New exports:
  `@export_group("Dash")` `dash_distance` 400, `dash_time` 0.2 (the old `dash_damage`
  is gone, T-0195);
  `@export_group("Strike")` `strike_telegraph` 0.35 (phase 2 0.35, T-0197),
  `strike_bolt_gap` 0.5.
- **Aura and death**: a crackling-arcs child of radius 15 world px (scale 0.5 inside the
  ×2 root) freed on death; the death plays four impacts and a chain across the body, with
  no damage.
- **Quality**: follows **Graphics quality** (`fx.lightning_vfx_enabled()`, High only,
  T-0190; the old **Lightning effects** switch is gone). In Low every attack keeps its
  damage and timing; the drawing and the screen flash go.
- **Exclusive loot (2026-12-18, T-0199)**: `electric_wizard.tscn` has `item_drops` with
  **Storm Capacitor** (`resources/condensador_tormenta.tres`) at **100 %**. It is a
  `Boss`-quality passive: hits stick storm charges that fire fast bolts every second to
  nearby uncharged enemies (never to charged ones or to a target another bolt is flying
  to) and form chains every second between nearby charges (T-0207). Full rules in
  [`docs/passives.md`](passives.md).

## Wizard of the Embers (desert variant, 2026-12-12, T-0163; kit rebuilt T-0217)

- **Who**: `scenes/enemies/fire_wizard.tscn` / `scripts/enemies/fire_wizard.gd`
  (`fire_wizard`), inheriting `bad_faith_wizard`. A **Desert** castle picks it in
  `DungeonGenerator._boss_scene_for()`.
- **Inherited untouched**: HP 750, the 50 % phase break (0.5 s invulnerability, portal and
  save, T-0137) and the 15 s teleport. The repel nova stays (0 damage, orange tell).
- **No summons**: `summon_scene`/`summon_portal_scene` null, so no pull, no second wave and
  **no 75 % damage cut**.
- **Orange robe**: `storm_robe.gdshader` with the destination window moved to `0.02–0.09`.
  Blood (0.95, 0.45, 0.2).
- **Cast rotation** (`_pick_cast`, T-0217): `FireCast.FIREBALLS`, `WAVE`, `PILLARS` and
  `REPEL`. Wave cooldown 5 s, pillars 6.5 s, `attack_cooldown` 2 s. The old shared fire
  column is no longer cast; `fire_wall.gd`, `ember_rain.gd` and `fire_columns.gd` stay in
  the repo as the earlier T-0173/T-0185 kit but are not used by this wizard.
- **Ember orb fan** (`Cast.BURST` + `_shoot_burst`, `ember_orb.gd/.tscn`): 3 orbs over 32°
  at 260 px/s, **14** direct damage. The orb draws a 13-row flickering fire body with
  halo, ember trail and a dotted aim guide. Where it lands it leaves an `ember_puddle.gd`
  patch **snapped to the floor** (`_ground_y_at`, T-0217: it used to keep the impact height
  and could float at chest level): 0.6 s seal telegraph (double ellipse, spokes, closing
  ring, rising embers), 2.2 s of coals (60×4 px `SpriteFusionFire` floor band, T-0225; a
  tall 38 px box made the fire hover at chest height) for **1** damage per 0.45 s tick.
  Guard, parry and player hits destroy the orb with no coals.
- **Flame wave** (`Cast.WAVE`, `flame_wave.gd`): 0.55 s telegraph uses the `SpriteFusionFire`
  recipe as a burning lane on the floor (`Rect2` 4 px high over the whole path) plus a
  thin start rune and embers; no more rectangular heat ticks or block chevrons (T-0225).
  Then a moving `SpriteFusionFire` wall (56×28 px box, `fire_size` 1.7) follows the front
  with floor glow, scorch trail and sparks, up to 440 px at 300 px/s. **18** damage, once
  per wave; jumping clears it (`HIT_HEIGHT` 24).
- **Flame pillars** (`Cast.PILLARS`, `flame_pillars.gd`): 3 sites at −110 / 0 / +110 px
  around the player, clamped to the hall. 0.95 s telegraph with a full floor seal (double
  ring, spokes, closing ring, diamond), embers and a dithered heat column; then a 0.7 s
  eruption of tall double-layer flame columns with ground flash, shock ring, sparks, shake
  and a fading scorch. Each column sprite is anchored by its bottom edge to the floor
  (T-0225: the centre had been placed on the floor, so the lower half drew below the
  ground). **22** damage, one hit per site, footprint check at eruption (no physics
  flush error).
- **Bursts** (`_spawn_ember_burst`): short `SpriteFusionFire` patch plus FX particles on
  attack, repel, phase break and death; the `embers.ts` aura follows the body.
- **Arena ambient** (`dungeon_generator.gd::_spawn_arena_embers`): sparks and cinders only;
  the floating `heat` strip is off from T-0217 because its dithered band read as a dashed
  artifact line above the sandstone floor.
- **Damage is direct; there is no burn status on the player** (design option B in the
  ticket). From T-0225, a fire hit that actually removes health shows the player burning
  for ~1–1.5 s with the Sprite Fusion `fire` actor mode (`SpriteFusionFire.play_on_actor`,
  `player.show_burn_fx()`): heat pixels on the silhouette, tongues/embers/smoke following
  the sprite. It is visual only: no extra damage, guard and parry do not trigger it.
- **Quality**: follows **Graphics quality** (High draws the aura/bursts, the wave/lane
  recipe fire and the burn visual; Low hides those and the wave falls back to a thin
  dithered ember lane; the pillar sprites stay so the attacks remain readable), never
  the damage.

## Wizard of the Frost (snow variant, 2026-12-12, T-0164)

- **Who**: `scenes/enemies/ice_wizard.tscn` / `scripts/enemies/ice_wizard.gd`
  (`ice_wizard`), inheriting `bad_faith_wizard`. A **Snow** castle picks it.
- **Inherited untouched**: HP 750, phase break, teleport, portal/save, the cyan repel nova.
- **No summons**: no knights, no second wave, no 75 % cut and no dark fire column.
  The casts are the crystals, the frost orb, the spikes, the nova and the inherited repel.
- **Pale cyan robe**: `storm_robe.gdshader` with the destination window at `0.48–0.55`.
  Blood (0.8, 0.95, 1.0).
- **Frost orb** (`scenes/enemies/frost_orb.tscn` / `scripts/enemies/frost_orb.gd`,
  `FrostOrb`, T-0198; tuned T-0204): **one** straight, very slow projectile at **60 px/s**
  (was 140 px/s; `burst_count = 1` is forced in `_shoot_burst()` and the scene), a blue
  recolor of the poison wizard's glowing pixel orb with halo, blue particle trail and a
  `Line2D` trajectory behind it. On hit it applies `apply_freeze()` and **4 damage** through
  `take_damage_from`; guard, parry and player hits destroy it, and it fades after 6.0 s
  (longer life keeps its reach at 60 px/s). Cast **~20 %** of the time (`orb_chance`).
  The old `frost_wave` crescent stays deleted.
- **Crystal clusters** (`ice_crystal.gd`, T-0196; telegraph T-0204): dropped on the player's spot like the
  poison wizard's puddles, one cast **~35 %** of the time. **Ice sparkles mark the spot** for 1.1 s
  (no ring or circle since T-0204: `TelegraphSparkles`, 30 rising four-point star particles in
  white/pale-cyan, skipped in Low Graphics quality), then a
  Sprite Fusion `ice.ts` `crystals` cluster erupts and stays 3 s. Anyone standing on it when
  it erupts gets `apply_freeze()`; afterward contact only deals **2 damage per 0.5 s**
  (`take_damage_from`, guard/parry count). Max **3** alive (`max_crystals`), oldest closes
  early on the fourth; a perfect parry shatters it early and death closes them all.
- **Ice spikes** (`ice_spikes.gd`): 4 floor marks (5 in phase 2), one under the player and
  the rest to the sides, clamped to the hall. 0.75 s warning (0.65 in phase 2), then spike
  crystals stay up (Sprite Fusion `ice.ts` `spikes`): **9 damage** if the player's feet
  (`_feet_offset`) are on a spike base (2026-12-15, T-0173: the old check used the body origin
  ~27 px above the floor and never hit). Spikes and their crystals **never freeze** (T-0195);
  crystal clusters only freeze at eruption, never on later contact. Walking out is the
  dodge; the drawing follows **Graphics quality** (T-0190).
- **Frost nova** (`ice_nova.gd`): charges **1.8 s** (T-0204: was 0.8 s), then releases an expanding ring (reach
  200 px) from the arena floor under the boss (T-0173: was the body centre, 20 px up) that
  snaps crystal clusters up along the ground. Anything inside the explosion radius takes
  **18 damage** + `apply_freeze()`; the hit is **unblockable** (bypasses guard and parry,
  not i-frames). Cast **~25 %** of the time; the nova, a crystal's eruption and the frost
  orb are the freeze sources, and spikes take the remaining ~20 %.
- **Freeze** (`Player.apply_freeze()`, T-0173/T-0195): locks horizontal movement **and
  attacking** (melee and bow) until the ice breaks; it never times out and every freeze
  rolls **2-5 jumps** (random). While frozen, jump velocity is reduced **95 %**
  (`FREEZE_JUMP_FACTOR` 0.05) so the knight hops inside the block; each jump cracks the
  shell and the last one shatters it. Frozen targets take +40 % damage. The shell
  (`player_freeze.gd` + `SpriteFusionIce` `freeze`) is built from the knight's current
  sprite frame silhouette (alpha mask), follows the player and sits on its feet.
- **Snow arena (T-0204)**: in the snow castle, `ArenaSnow` (`scripts/structures/castle/arena_snow.gd`)
  draws a white snow blanket (drifts, clumps, icicles and sparkles) over the arena floor,
  side-mass tops and door turret battlements, and the arena atmosphere becomes **heavy
  snowfall** (170 flakes instead of 28, bigger and with wind). Both follow
  `elemental_vfx_enabled()` only where they draw; gameplay is unchanged.
- **Quality**: drawn only in High graphics quality (T-0190).

## Wizard of the Void (cemetery variant, 2026-12-12, T-0165; polished T-0216)

- **Who**: `scenes/enemies/void_wizard.tscn` / `scripts/enemies/void_wizard.gd`
  (`void_wizard`), inheriting `bad_faith_wizard`. A **Cemetery** castle picks it; it is the
  canonical purple kit (robe untouched, violet blood).
- **Summons**: two void **ghosts** (`ghost.tscn`) instead of knights, one per side from an
  invocation portal, scale 0.75, **35 HP**, **4** base attack, `summon_tint`; the **75 %
  damage cut** while any summon lives and the second wave at 50 % are kept.
- **Black hole** (`Cast.BLACKHOLE`, recovered from Jorge's kit): `wizard_black_hole.gd/.tscn`,
  the Sprite Fusion hole recoloured violet. It sits in the **middle of the arena** (midpoint
  between the two doors, grounded), pulls with `Player.pull_x`/`pull_y`, lives 4.6 s with a
  16-frame swirl loop and implodes for **80 damage** inside its 20 px core. The wizard
  **vanishes** while it lives and **respawns out of the explosion**, at the hole's spot (or
  on the safety net). It only opens **below 50 % health** and once every 14 s
  (`black_hole_chance` 0.3 per roll) — the base `_pick_cast()` does all the gating.
- **Holy light smite** (`Cast.FIRE` -> `_spawn_fire_column`, `SpriteFusionHolyLight`,
  T-0216): replaces the dark fire column with a violet void-palette smite on the player's
  spot. Telegraph `fire_telegraph` seconds (double floor seal, closing ticks, spokes,
  diamond, dark-edged dithered guide column and rising motes), then a 0.45 s pixel beam
  with a white core, dithered violet ramps, expanding shock ring, floor spikes, sparks and
  a fading scorch. **24** damage in a 34 px radius (120 px vertical tolerance), blockable
  with `take_damage_from`; in Low graphics quality the telegraph still draws and damage
  lands, only the beam/strike drawing is skipped.
- **Bolt fan**: 2 bolts over 30° instead of 3, paying for the hole. Repel nova kept
  (violet tell).
- **Quality**: strike/telegraph draw with `elemental_vfx_enabled`; damage and timing never
  depend on it. Known cosmetic gap: the hole's soft glow discs bleed below the floor line
  (see `docs/boss-fx-audit.md`).

## Debug training dummy (2026-11-19)

- `scenes/enemies/training_dummy.tscn` + `scripts/enemies/training_dummy.gd` (`EnemyBase`):
  immortal, stationary, no attack, no contact damage and no loot. `DebugTools` instances it
  96 px right of the spawn; it is not part of any biome, chunk or save.
- It still receives hits and burns so the T-0054 passives can be tested; `take_damage()`
  restores its health after direct hits and DOT ticks normally, but its huge health keeps it
  alive. `uses_custom_contact_damage()` returns `true` so the player can walk through it unharmed.

## New trio: viking / wizard / warrior (2026-11-27)

- Names are snake_case taken from the asset folders (`viking`, `Bad Faith Wizard`,
  `No_honour_warrior`). Each has `idle` + `walk` + `death` in its own `*_frames.tres`,
  the `body_hitbox` to receive damage and `detection_area` (r=200) to chase the player.
- **Attacks (2026-12-01)**: each `*_frames.tres` gained an `attack` animation and each
  scene an `attack_range` Area2D (layer 16 / mask 2) at `position (14,-12)` with a 20×20
  rect, so `_update_behavior()` reaches `_start_attack()`. **Exception: the wizard** now
  sits at `(60,-12)` with a `120×48` rect (world 240×96, i.e. 240 px in front, y −72…+24)
  because it is a ranged boss — see below. Frames come from viking sheet row 8
  (4 f), wizard `Attack1.png` (8 f), warrior `_Attack.png` (4 f), all at 10 fps. The
  `_init()` blocks set `attack_animation` plus `attack_impact_delay` / `attack_duration`:
  viking and warrior `0.15 / 0.4`, wizard `0.4 / 0.8` (wind-up is dodgeable on purpose).
  The wizard is the exception on variants: `Attack2.png` (8 f, 10 fps) became `attack2`
  and is picked in `_pick_cast()` **before** the base wind-up, so it starts on frame 1 —
  see the boss section. The packs still hold unused attack rows.
- Each `_on_death()` disables `body_hitbox`, plays `death` and awaits `animation_finished`
  before `queue_free()`; the base `_die()` stops the sprite right before calling it.
- All three face right (the `sprite_faces_right` default). Per-scene sprite scale and Y put
  the feet on the collider bottom: viking `0.8` @ `-23`, wizard `0.6` @ `-25`, warrior `1.0`
  @ `-40` — measured from each sheet's frame content, so do not reuse one value blindly.
- Taking damage keeps the red `_flash_hit()` flash; no hit animation was added on purpose.
- Spawned by biome/structure (updated 2026-12-04): `viking` (scale 1.6) spawns exclusively in `nieve.tres`; `no_honour_warrior` (scale 1.3) spawns only inside castles (`DungeonGenerator`, 2 per floor) and abandoned ruins (`WorldChunkBuilder`, 1–2 per ruin);   `bad_faith_wizard` is the castle top-floor boss.
- **No exclusive loot yet** (T-0081/T-0084): `viking`, `no_honour_warrior` and
  `bad_faith_wizard` ship with an empty `item_drops`, so they only roll the base coin
  chance. The boss loot and the exclusive structure items are still open.
- **Warrior parry (2026-12-01: now a roll)**: exports `parry_window` (0.7 s) and
  `parry_cooldown` (2.5 s). `_update_parry()` ticks them and only while `_player` is valid,
  so the `parry_ready` cue never spams the map. While the window is open `take_damage()`
  calls `_start_roll()` instead of taking damage: sparks, `roll` (12 f @ 16 fps = 0.75 s,
  measured in `_ready()`), and `_roll_target_x = player.x + behind * roll_offset` where
  `behind` comes from the new `player.is_facing_right()`. During the roll
  `_physics_process` runs `_step_roll()` instead of `super(delta)` (gravity + fitted dash
  + `move_and_slide`), the dash speed is capped by `roll_max_speed`, and `take_damage()`
  returns early — the tumble is i-frames. Burns ignore all of it because
  `_apply_dot_damage()` never goes through `take_damage()`.
- **Parry colour**: `fx.parry()`, `fx.parry_ready()` and `fx.block()` take an optional `tint`
  (`Color.TRANSPARENT` = default), so the player's gold is untouched and the warrior
  passes `no_honour_warrior.PARRY_TINT = Color(0.45, 0.85, 1.0)` (ice cyan). T-0201 aims
  the return arc at the player, shortens the window pulse to `minf(parry_window, 0.22)`
  and keeps the enemy parry lighter (`PARRY!` 10 px, `shake(0.9, 0.1)`, flash 0.12, no
  hitstop).
- **Viking chill (2026-12-01)**: `viking._deal_damage_to()` compares the player's health
  before/after `super` — a guard, parry or i-frame leaves it untouched, so nothing
  refreshes — and then calls `player.apply_viking_curse()`. That sets
  `_viking_curse_timer = viking_curse_duration` (3 s, **restarts**, never stacks) and is
  read through `effective_attack_speed()` / `effective_move_speed()`, used by the attack
  `speed_scale`, by `effective_speed` and by both HUD stat lines. The two multipliers are
  exports (`0.6` attack / `0.75` move) under the `Viking curse` group; since attack-move
  is `move_speed * 0.38`, slowing `move_speed` slows it too.

## Wizard boss (2026-12-02, second balance pass)

- **HP 750 base** (1012.5 with `health_multiplier` ×1.35). `base_attack` stays 15 (18.75),
  `ranged_enemy = true`, `projectile_speed = 240`. `damage_taken_multiplier = 0.75`.
- **Summons**: `summon_scene` = `no_honour_warrior.tscn`, `summon_count = 2`. `_summon_wave()`
  runs at the end of `_ready()` and again from the phase break, once only
  (`_second_wave_done`). Knights land `summon_offset` (72 px) to each side, clamped inside the hall when `dungeon.clamp_x_to_hall()` exists, with `y = _ground_y_at(x)` (checks group `dungeon` first, then `world_generator`, ignoring `NAN`), and only those kept in `_summons` count —
  `_living_summons()` prunes invalid / queued / `_is_dead` entries, so the map is never
  scanned.
- **Summoned knights are deliberately weaker** (set **after** `add_child`, so
  `attack_multiplier` ×1.25 cannot touch `summon_base_attack`): `summon_scale` **0.7**
  (collider, sprite and violet flame all scale together), `summon_base_attack` **8**
  (a wild one lands 13.75: 11 × `attack_multiplier` 1.25), `summon_attack_cooldown` **2.6**
  (wild 2.0) and
  `summon_attack_impact` **0.3** (wild 0.15) — slower to swing, not just softer.
  They fade in from alpha 0 and carry `summon_tint` (0.5, 0.4, 0.68) on the **root**, so
  the red hit flash cannot erase it.
- **Dark portal on arrival**: `summon_portal_scene` = `summon_portal.tscn`, spawned by
  `_spawn_portal()` at the knight's feet. `summon_portal.gd` builds a near-black tear
  (`Polygon2D`), a violet `Line2D` rim that snaps open with a back-ease and a
  `CPUParticles2D` spark burst, then frees itself after `lifetime` (0.7 s). Purely visual.
- **75 % cut**: `take_damage()` multiplies by `damage_taken_multiplier` while
  `_living_summons() > 0`, then calls `super`, then checks the phase break (so a killing
  blow never triggers it). While `_phase_invuln > 0` the hit is ignored outright.
- **Three casts** picked in `_start_attack()` → `_pick_cast()` (so the chosen
  `attack_animation` is already set when the base plays it at line 315) and consumed by
  `_perform_attack()`:
  - `_shoot_burst()` fans `burst_count` (3) `wizard_projectile`s over `burst_spread_deg`
    (46°) from `Pivot/projectile_spawn` `(13.5,-43)` (the floating rune orb, measured off
    `Idle.png` frame content). **12 per ray** (`projectile_damage = 12.0` in `_init()`).
  - `_spawn_fire_column()` drops `dark_fire_column.tscn` at the player's position with
    `setup()` **before** `add_child()`. **20 on the eruption, then 2 per tick**
    (`fire_erupt_damage` / `fire_tick_damage`), tick every `fire_tick` (0.5 s).
  - `_repel_player()` pushes to the edge of `detection_area` — **0 damage**
    (`repel_damage = 0.0`): the shove *is* the attack.
- **Repel gating**: `repel_chance` **0.15** on a roll **plus** the forced trigger inside
  `repel_forced_range` (70 px), **both gated by `repel_cooldown` (6 s)** —
  `_repel_cd_left` ticks in `_physics_process()`, so it can never chain while the player
  hugs the wizard.
- **Repel tell (no audio in the project yet)**: golden `REPEL_TELL` (1.0, 0.82, 0.32)
  tweened onto the root modulate by `_set_tell()` during the wind-up and released by
  `_end_repel_tell()`, plus the **`attack2`** animation (`Attack2.png`, 8 f, 10 fps).
  `attack2` **is** the push — it is also what the phase break plays.
- **Repel physics**: `gap = _vision_range() - distance`, `_vision_range()` reads the
  `CircleShape2D` radius × `global_scale.x` (400 world px), and
  `shove = sqrt(2 * friction * gap)` — fitted from `player.friction` (1000) so the slide
  lands *on* the radius instead of overshooting. The hit goes through
  `take_damage_from(0, pos, 0.0, repel_lock, 0.0, self)` (0 damage, but the control lock
  still applies), then `velocity.x` is set **afterwards** so a guarded hit still displaces.
  Note: 400 px ≈ one full screen, so the nova reads as a real get-away. Caveat: guard
  blocks the damage/lock but **not** the shove.
- **Parry vs the column**: `dark_fire_column` does a one-connect to `player.parried`
  (same pattern as the werewolf) and checks `attacker == self` — the column passes
  **itself** as the attacker (the `demon_fire` convention) so a perfect parry matches back
  to the right hazard. A match multiplies the remaining burn by `parry_burn_scale` **0.4**,
  i.e. a clean guard shortens the fire to 40 % of what was left.
- **50 % phase break** (`_phase_break()`, a coroutine so the beat is real time): sets
  `_phase_invuln = phase_invuln_time` (0.5 s) and `_second_wave_done`, freezes the AI
  (`_is_attacking = true`, `_can_attack = false`, `_attack_timer.start(attack_cooldown)`)
  so `_update_behavior()` cannot overwrite the cue, shows the golden beat for
  `phase_telegraph` (0.35 s), then plays `attack2`, fires the free push and pulls the
  second wave — invulnerable, golden and shoving at the same time.
- **Death**: `_on_death()` calls `_die()` on every living summon before `super._on_death()`.
- `wizard_projectile.tscn` **reuses `archer_projectile.gd`** (contract
  `setup(dir, speed, damage, shooter)`); orb region `Rect2(96,0,16,16)` of
  `All_Fire_Bullet_Pixel_16x16_02.png`, tinted `Color(0.62,0.35,1)`, circle r=5.
  **Not destructible (2026-12-02)**: the scene sets `destructible = false`, so
  `archer_projectile.take_damage()` is a no-op — guard and parry still stop the orb on
  contact (unchanged), but no player hit destroys it. The three attack paths read
  `is_destructible()` first and treat it as nothing: `player._register_hit()` (melee: no
  damage, no `_hit_targets` slot, no bow lock-on) and `player_projectile._hit_body()` /
  `_on_area_entered()` (arrows fly through instead of spending themselves). The archer's
  own arrow keeps `destructible = true`.
- `dark_fire_column.gd/.tscn`: `TELEGRAPH` (pulsing `Polygon2D` rune + `Line2D` ring,
  0.75 s) → `BURN` (tapered tongue + violet `CPUParticles2D`, 1.6 s, first tick after
  0.5 s, `fx.shake(2.0, 0.18)`), then `set_deferred("monitoring", false)` and `queue_free()`.
  `setup()` takes 6 args (erupt, tick, caster, telegraph, burn, interval).


## Wizard boss: black hole, range, minions (2026-12-05)

- **Fourth cast `Cast.BLACKHOLE`** → `scenes/enemies/wizard_black_hole.tscn` +
  `scripts/enemies/wizard_black_hole.gd` (`extends Area2D`). Visual is Sprite Fusion's
  **Black Hole** pack (`assets/vfx/spritefusion/black-hole.ts`, row in its README),
  recoloured from the pack's nine oranges onto `RAMPS.pink` (eight purples, dark → light)
  so it reads as one of the wizard's own projectiles. Kept from the recipe: the black core
  with its event horizon, the disk squashed to 0.2 and tilted, the `tex()` streaks and the
  Bayer-dithered ramp; dropped: the Doppler shift and the jets.
- **Behaviour** (updated 2026-12-15): it stays where it is dropped — the void boss places it
  at the arena centre — `LIFE` 4.6 s = `FORM` 0.4 + sustain + `COLLAPSE` 0.42, with a
  16-frame baked swirl loop (`FRAMES`/`FRAME_TIME`, 0.09 s per frame) and `finished` on the
  implosion. Pull radius `PULL_RADIUS` 150: `Player.pull_x` is a fraction of the move speed
  (clamped ±0.7, folded into `direction` so the keys fight it) and `Player.pull_y` is
  integrated like gravity. **80 damage once** (`CORE_DAMAGE`, discharged on the first entry
  into the 20 px core) — one hit per hole, not a tick. Both pulls are released when the
  player leaves the radius **and** from `_exit_tree()`, so a freed hole can never leave the
  player stuck mid-drag.
- **Vanish and return**: `black_hole_vanish` (default **true**) makes `_cast_black_hole()`
  set `_vanished`, hide the root, `apply_immobilize(LIFE)` (otherwise `_update_behavior`
  would walk an invisible body across the arena) and disable `body_hitbox`. `take_damage()`
  refuses while `_vanished`. `finished` → `_return_from_black_hole()`: the base shows the
  wizard and moves him to the entry door; the void variant overrides it to **respawn at the
  hole's spot** with the implosion burst and shake. A safety net in `_physics_process`
  brings it back if the hole is ever freed without exploding.
- **Rotation lock**: while `_black_hole != null`, `_pick_cast()` can only return
  `Cast.REPEL` — no fan, no zone. With the wizard off screen nothing actually comes out of
  it; with `black_hole_vanish = false` it is the visible behaviour. Cooldown
  `black_hole_cooldown` 14 s, roll `black_hole_chance` 0.3.
- **Range (so it stops having to walk)**: `attack_range` rect (120,48) → **(240,96)** at
  `position.x` 60 → **120**; with the root scale of 2 that is a 480 × 192 world px box
  starting at the wizard's centre, and `flip_pivot` keeps it pointed at the player — the
  arena is ~448 px wide, so the box covers it from anywhere.
  `detection_area` radius 200 → **320** (400 → **640** world px), which is what stops
  `_player = null` (and the idle that follows) at the far end. Both answers were needed:
  attack range alone would leave the boss standing still *and* silent over there.

## Wizard boss: black hole fixes (2026-12-10)

Playtest pass over the 2026-12-05 hole. Three changes:

- **The hole is the second phase.** New export `black_hole_below_health_ratio`
  (default **0.5**): `_pick_cast()` only rolls `Cast.BLACKHOLE` when
  `health <= max_health * black_hole_below_health_ratio`, and the health test runs
  *before* the cooldown/`randf()` ones so no random number is burnt before the fight
  reaches that point. It used to be able to open the fight with the boss off screen.
- **The wizard comes back for sure.** `_return_from_black_hole()` now sets `visible`,
  the hitbox and `_refresh_area_flags()` **before** touching the position, and only
  then mirrors + grounds: grounding that returns `NAN`, or a height more than 400 px
  from where he vanished (the overworld fallback answering for an unloaded world),
  leaves the old Y alone. A wizard that reappears where he stood beats one nobody can
  find. `_ground_y_at()` also guards its world fallback with `is_nan`, so a `NAN`
  height can no longer reach any caller (summons included).
- **No more frame drop.** `_draw_hole()`'s per-pixel pass — ~6 k cells of
  `sin`/`pow`/`atan2` plus one `draw_rect` each, every frame — was the cost. The
  recipe is now baked once into **16 `ImageTexture` frames** (`_bake_art()`, paid by the
  first hole of the session, shared by every hole after) and drawn as a single
  `draw_texture` under `draw_set_transform`. The swirl advances one frame every 0.09 s
  (`FRAMES`/`FRAME_TIME`); live per frame: form/collapse scale, wobble, collapse shake,
  horizon flicker and brightness (alpha below 1, white-hot above).

## Wizard boss: the two doors (2026-12-11)

The arena is fixed (`build_arena`, 28 × 32 px tiles = 896 px, flat floor at row
17) and has exactly two doors: the **entry** (tile 4, left, where Ctrl+2 drops
you) and the **violet portal** (tile 23, right, opens on the boss's death). They
are now the boss's only two positions.

- **He starts on the portal.** `DungeonGenerator._spawn_floor_boss()` places him
  on `exit_cell.x` instead of the midpoint between the doors.
- **He never walks.** `bad_faith_wizard._update_behavior()` overrides the base:
  same shape, with `_chase()` swapped for `_stop()`, so leaving the attack box
  idles him instead of walking him off his post. `speed_movement` is therefore
  dead on this boss.
- **The shuttle is his only movement** (`shuttle_cooldown` 10 s,
  `shuttle_enabled`): `_shuttle()` blinks him to whichever door he is *not* on.
  The target is measured from the two door positions every time, never tracked
  in a flag, so a failed lookup or the black hole's return cannot desynchronise
  the alternation. Only X moves — the arena floor is one flat block.
  `_refresh_area_flags()` runs after the jump, since the attack box keeps stale
  overlaps across it. Unlike the ghost's trigger, this is a cooldown, so the
  fight keeps a readable beat.
- **New API** `DungeonGenerator.door_position(role)` → `"entry"` / `"exit"`
  world position for the current floor, `Vector2.INF` when there is no such
  door (floor 0 has no entry) or the doors are not built. The wizard reaches it
  through the `"dungeon"` group, so it degrades to "stay put" out in the world.
- **The black hole returns him to the entry door** — the far post from the
  portal he started on, a spot the player can always find — replacing the mirror
  around the player's X (`_mirror_x` is gone). It also resets the shuttle cd, so
  he holds that door for a full beat instead of blinking straight off it.
- **The return is now capped in time as well as in signals**:
  `black_hole_return_grace` (1 s) past `wizard_black_hole.LIFE`. `finished` is still
  the normal path; the cap only exists so a hole that never explodes cannot
  lose the boss for the rest of the fight. The check runs before `super()` in
  `_physics_process`, so the base can never be what stops it.

## Debug training dummy (2026-11-19)

- `scenes/enemies/training_dummy.tscn` + `scripts/enemies/training_dummy.gd` (`EnemyBase`):
  immortal, stationary, no attack, no contact damage and no loot. `DebugTools` instances it
  96 px right of the spawn; it is not part of any biome, chunk or save.
- It still receives hits and burns so the T-0054 passives can be tested; `take_damage()`
  restores its health after direct hits and DOT ticks normally, but its huge health keeps it
  alive. `uses_custom_contact_damage()` returns `true` so the player can walk through it unharmed.

## Behavior details

- **Orc**: plain melee; its `attack_range` offset is 35 px when the scene doesn't set one.
- **Slime**: plain melee, slow, short cooldown.
- **Skeleton**: melee; `_first_hit_blocked` eats the first `take_damage()` and only flashes.
- **Archer**: `ranged_enemy`; stops inside its (large) attack range and shoots a projectile
  from `Pivot/muzzle`, aiming at the player while detected. Has its own `item_drops`.
- **Werewolf**: wanders around its chunk (radius 400, speed 70), charges when the player is
  in range at 140 px/s (faster than walking, 130; slower than sprinting, 221) with a 0.25 s
  wind-up and 1.5 s recovery; the first hit of each charge knocks the player up
  (`knockup_force` 280, lock 0.12). Every 2 charges the next lap is a jump (`jump_force`
  −350, ×2 damage, 40 px impact radius). The 1.5 s `RECOVER` pause after each pass is
  driven by its own state machine (2026-11-13: the `RECOVER` branch was missing from the
  `match` and the wolf froze on the spot forever after its first charge).
- **Werewolf vs parry** (2026-11-13): a perfect parry of its own hit emits
  `Player.parried(attacker)` and cuts the pass into a `STUN` state of `parry_stun_time`
  (0.8 s) with a bluish flash: it stands still, deals no contact damage and, when the
  stun ends, either charges again or answers with the jump, 50/50 (`stun_jump_chance`,
  forced once through `_stun_next_attack`). Mid-air parries wait for the landing first. It is the only enemy with
  `uses_custom_contact_damage() = true`, so the player's generic body contact no longer
  stacks a second hit on top of its hitbox.
- **Mutant toad**: its own IDLE/JUMP/ATTACK loop; hops with `jump_force` −420 and
  `hop_speed` 150, waits 0.8–1.4 s between jumps and every 3rd landing fires a 3-projectile
  fan (`toad_projectile`, one hit destroys each). Fix 2026-12-10: added a takeoff grace window
  in `_process_jump` so the toad no longer gets stuck on its landing frame when it barely
  leaves the ground.
- **Ghost** (cemetery, T-0119): teleports to an elliptical ring between its flee and attack ranges,
  never above the player (`offset.y = minf(offset.y, 0)`), `tp_cooldown` 8 s,
  `tp_min_travel` 80, 12 attempts, invulnerable while teleporting; `charge_time` 0.4.
- **Demon** (cemetery, T-0119): flies `fly_height` 80 above its spawn in 3 s cycles, then a 0.75 s
  warning and a 3 s jet of `demon_fire` that stretches to the ground; blocking the jet with
  the guard stuns it for 5 s or until 3 hits.

## Spawning and density

- The generator picks the biome of the chunk's central block and uses its
  `enemy_scenes`/`enemy_counts`; `enemy_scenes`/`enemy_counts_per_chunk` in
  `world_generator.gd` are only a fallback (4 orc, 2 toad, 1 wolf, 2 slime, 2 skeleton,
  2 archer = 13). Current biome sets are in [`docs/biomes.md`](biomes.md).
- Chunks 0–1 spawn at ×0.5 (`enemy_ramp_first_chunks`), then +20 % per chunk up to ×1.8;
  the count is `floori(base × multiplier)`, so the first two chunks can have none of the
  scarce types.
- Enemies are distributed in equal slots across the chunk width with ±25 % slot noise, and
  chunk 0 starts after `safe_start_tiles + enemy_safe_gap_tiles` (50 + 20 tiles from the
  spawn).
- 2-tile margins; each spawn has a stable id (`e:x:y:index`); killed enemies are stored in
  the save and never respawn.

## Traps

- An empty `loot_table` override once left the ghost without drops; `item_drops` is the
  field now, and an empty array simply means "no items".
- A new ranged enemy must assign `projectile` (not `projectile_scene`) and its scene root
  must be a `Node2D` with `setup(direction, speed, damage, shooter)`.
- Clearing `enemy_scenes` while biomes still define theirs changes nothing: the biome wins.
- **Step assist (2026-12-03, T-0133)**: `_try_step_up()` scans for the first contact ahead, then lifts 1..`step_height+1` px and accepts the lowest lift where the raised body does not overlap a solid (`intersect_shape` with the body collider) and has ground within 2 px below. The old blind 17 px lift flew over half steps and got stuck against some faces. Probe `tools/enemy_step_probe.gd`: an orc climbs a 16 px block and reaches the player.
- **`_ready()` connections are load-bearing (2026-12-03, T-0129)**: `detection_area`, `attack_range` and `flee_area` are wired in `_ready()`. When the T-0128 difficulty helpers were inserted in the middle of it, the connections ended up after an unreachable `return` and every enemy stood still (no `_player`, no chase, no attack). Keep the block inside `_ready()`; `tools/spawn_intro_probe.gd` teleports the player next to an orc and fails if it does not close the distance.
