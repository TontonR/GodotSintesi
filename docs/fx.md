# FX and combat feedback

_2026-11-05 · 2026-11-10 · 2026-11-19 · 2026-12-03 · 2026-12-04_

- `scripts/fx.gd` (`fx` node in `game.tscn`, `fx` group): creates particles, damage numbers and screen layers in code. No new scenes or textures: the particles' white pixel is generated with `Image`.
- World particles (single-use `CPUParticles2D`): sparks when hitting an enemy, burst on death, dust when jumping/landing/running and sparks when picking up coins, items or healing.
- Bushes: `fx.leaves(world_position, color, amount)` (called by `DecorProp` when the
  player walks through) throws 7 slow leaves in the bush's own tint. It uses the shared
  `fx` node, so there is no particle node per bush and nothing inherits the sprite scale.
- Floating numbers: `Label` in `CanvasLayer` 8, placed with `get_canvas_transform()` (fixed size even if the camera has zoom), rising 18 px and fading in 0.65 s. Enemy in warm white, player in red, coin `+1` gold, healing `+N` green.
- Player damage: `shake()` moves `Camera2D.offset` with falloff for 0.18 s and `damage_flash()` places a red `ColorRect` (CanvasLayer 9, under the HUD) with alpha 0.3 → 0 in 0.32 s.
- The shake respects the camera framing: `shake()` saves the base `offset` at the start (60, −102 in the player's) and restores it at the end. Before, it wrote `Vector2.ZERO` at the end, so the first hit recentered the view forever (T-0033).
- HUD: `add_coin()` gives the counter a scale pop; the health bar pulses red below 30 %.
- To hook more effects: `fx.enemy_hit()`, `fx.enemy_death()`, `fx.player_hit()`, `fx.coin_pickup()`, `fx.item_pickup()`, `fx.heal()`, `fx.dust()`, `fx.shake()`. Consumers look up the node through the `fx` group.
- Dust: the player emits it at `_feet_offset()` (bottom half of its hitbox, 27 px below the origin), so it comes out at ground level when jumping, landing and running, with its own gravity (240) to stay down. The color is no longer fixed: `dust()` asks for the biome at that X from `WorldGenerator.biome_at_world_x()` and uses its `grass_color` lightened by 35 % (green in meadow, reddish in red forest, whitish in snow); without a generator it falls back to the previous toasted gray.
- Crates (`scripts/world/breakable_block.gd`): `fx.crate_hit(pos)` throws 6 wood splinters (streak texture aligned to velocity) plus a little dust on every sword hit. `fx.crate_break(pos)` creates a `SpriteFusionCrate` (see below) and adds `shake(1.2, 0.09)`. Both receive the crate's center (`global_position + (8,-8)`) and are called through the `fx` group with `has_method`, so a crate still works without the node.
- Parry: `fx.parry(pos, tint, aim)` fires the Sprite Fusion `impact` clash with directional guard arc, rejection streaks and lingering embers (`SpriteFusionParry.play(pos, aim)`); `aim` points from the guard to the attacker. Player: gold, `PARRY!` popping at 12 px, `shake(2.0, 0.13)`, warm flash 0.26 and a 2-frame hitstop (`_hit_stop(2)`, guarded against pause and already frozen clock). No-honour warrior: cyan tint, smaller `PARRY!` at 10 px, `shake(0.9, 0.1)`, flash 0.12 and no hitstop. Player reaction is a gold sprite flash (`animated_sprite.modulate`) and 2-3 px recoil on `sprite_pivot.position.x`; the hit itself is unchanged (`parry_window` 0.2 s, `parry_cooldown` 0.3 s, refund 30, `parried`).
- Window-open notice: `fx.parry_ready(pos, tint, aim, duration)` draws a persistent directional guard arc closing over the real window (player 0.2 s; no-honour warrior `minf(parry_window, 0.22)`), no text, shake or flash.
- Normal block: `fx.block(pos, tint, aim)` draws a short muted steel arc and sparks (0.15 s) with no text, shake or flash, so a perfect parry reads apart from a plain block.
- Critical: `fx.enemy_hit(pos, damage, critical)` with `critical = true` switches to 14 gold sparks + 6 white, a 12 px amber number and `shake(1.0, 0.06)`. `_number()` accepts an optional font size (9 by default).
- Burn tick: `fx.burn_tick(pos, damage)` throws 3 small embers and a decimal orange number. `EnemyBase._apply_dot_damage()` calls it every 1 s, so burn damage is visible even though the sprite does not flash.
- Enemy death: since 2026-11-26 the burrito comes from `scripts/fx/spritefusion_blood.gd` (see the blood bullet below) plus a light spark burst and `shake(1.4, 0.12)`. `_burst()` still accepts `gravity`, `radius`, `spread` and `align_to_velocity` for the other effects.
- **Blood per enemy** (2026-11-10, extended 2026-12-04, 2026-12-10): `fx.enemy_hit(pos, damage, critical, blood_color, has_blood)` and `fx.enemy_death(pos, blood_color, has_blood)` pass the color to the spray, which derives its whole 6-tone ramp from it; with `has_blood = false` neither the drop nor the death spray is created (the spark burst and the shake stay). `EnemyBase` exports both: `has_blood` (default `true`, **off** on skeleton) and `blood_color` (default `fx.BLOOD_COLOR` `0.82, 0.11, 0.1`; **green** on slime `0.25, 0.85, 0.3` and toad `0.35, 0.78, 0.25`, **dark purple** on demon `0.55, 0.12, 0.45`, **arcane violet** on the wizard `0.58, 0.22, 0.98`, **blue** on ghost `0.3, 0.55, 1.0`). Set them per scene; `viking`, `no_honour_warrior` and the rest keep the base red.
- **Shatter** (2026-12-10): alternative to blood for bone/stone enemies. `EnemyBase.shatters` (default `false`, incompatible with `has_blood`) swaps the blood spray for `SpriteFusionShatter` (`scripts/fx/spritefusion_shatter.gd`): the enemy cracks into many small pixels (1–2 px) that fly out with gravity plus a dust cloud and a white flash, in tones derived from `shatter_color`. `fx.enemy_hit`/`enemy_death` now take `shatter` and `shatter_color`; the skeleton uses it (`shatter_color` bone tone). Ghost now bleeds blue instead.
- Mucus (`scripts/collectables/moco_emitter.gd`): 14×48 px box emission covering the player's hitbox, so it drips from the whole body instead of a central point.
- Biome particles (`scripts/world/biome_particles.gd`): leaves and snowflakes carry sideways wind and no longer pop in abruptly when crossing the border. There is no alpha crossfade: the layer is never translucent (2026-11-26).
- Ambient VFX (**2026-11-25, T-0093**): `scripts/world/spritefusion_ambient.gd` replaces the generated 5×5 leaf and 3×3 flake with the free MIT pixel-art effects from Sprite Fusion (`falling-leaves`, `snow`, sources in `assets/vfx/spritefusion/`). Leaves use 3 shapes × 4 autumn palettes, pendulum sway, flipping and 108 particles; snow uses four tones, three depths (260/150/30), animated 7×7 crystals, wind noise and the recipe's speeds (26/52/86 px/s). Each art pixel is 1 screen px (`pixel_scale`). The meadow runs the leaf recipe at density 0.2 and tints open-sky leaves and litter green (`ambient_leaf_color`), while the red forest keeps the full autumn cloud.
- **Sand layer** (2026-12-01, T-0115 · 2026-12-02, T-0118): the desert uses `ambient = "sand"`; `SpriteFusionAmbient` builds **no flakes** for it and draws the **snow drift's own shape** (`_draw()`, 3–7 px of broad noise over the ground, ended by block steps) with the ground art's own gold (`SAND_TONES`). Half of the body pixels stay light and the rest mix the two lightest golds (`SAND_BODY`), so the fringe has colour variation without hashed gaps or loose specks (the first pass had both and read as weird shapes). It is drawn 2–3 px lower than the snow (3 px + a 0–1 px per-column drop) so it covers the tile cap and its border pixel without a straight bottom edge, and it is 1.5× taller than the snow drift (growing upwards, lowest row fixed). It **compresses under the player and every enemy** (`_footprints` covers the `enemies` group for snow and sand): sand and snow keep per-column life that decays gradually as soon as the actor leaves (sand 24 s; since 2026-12-15, T-0171, snow recovers the same way but 60 % faster, 15 s = 24 / 1.6, with independent state and constants), keeping the trail of the whole run. **Compressing a covered column throws a small puff of sand**: every intact→pressed transition spawns 3 `SandGrain` pixels (gravity 190, life 0.32–0.65 s, pool capped at `SAND_GRAIN_MAX` 180) in the drift's golds; standing still throws nothing and nothing emits outside the desert. Normal walk dust is untouched. Marks are stamped into a per-column max once per redraw (`_stamp_press`), so the cost scales with footprints, not footprints × columns; the naive loop with the sand's long history was what tanked the frame rate (T-0118). Nothing falls or recycles, so it never looks like snow. It is drawn in layer 5, over the desert tiles. Fix 2026-12-10: sand recovery is now gradual from the moment the actor leaves (per-column life decays every frame, 24 s) instead of holding at full strength until the last mark expires.
- **World-space, not screen-space** (T-0093 round 3): `biome_particles.gd` copies `get_canvas_transform()` into the `CanvasLayer.transform` every frame and the effects spawn/recycle around the visible world rect (from the camera, not the player). Walking scrolls the particles with the terrain instead of dragging them; the ground is `ground_y_at()` per tile column, sampled every 0.1 s. Without a generator (dungeon) the bottom of the view is the ground.
- **Ground layers**: the leaf recipe's litter is generated deterministically per 18 px world slot (shape/palette/angle from a hash), so it never slides; the snow recipe's drift is drawn with `_draw()` from a per-pixel ground line and the same colours (#e9f0ff/#c3cff0/#8e9ccc). Leaves and the two near snow layers land and rest 1–5 s; leaves now dissolve pixel by pixel, the near snow layers keep their short fade, and background flakes vanish on contact.
- **Per-pixel snow drift** (2026-11-26, T-0096): the ground is sampled once per 16 px tile (`GROUND_STEP`), and `_draw()` paints the drift one world pixel at a time, like the first version: no full-width tile bands. The cap follows the stepped ground and takes its height (3–7 px) from a broad low-frequency noise, so the surface undulates without the dense 1 px spikes that used to read as lines at 4x. At a block edge it ends on the upper ledge and restarts on the lower one, with no diagonal seam. Resting flakes also use `_ground_at()`. With **Enhanced VFX physics** the player's and every enemy's footprint compress the cap to 1 px and leave a low trail that lasts 3.5 s after leaving, then fades back. Only an actor with `is_on_floor` whose body rect contains the sampled ground counts (T-0131: enemies merge a default hurt box 28 px below their feet, so the old rect-bottom-vs-ground check only matched on block corners and enemies erased nothing on flat drift). Without the toggle it keeps its normal height.
- **Gradual particle quantity and flat-edge snow cap** (2026-11-26, T-0097): `WorldGenerator.ambient_amount_at_world_x()` returns the raw 0..1 share of the ±`biome_transition_tiles` window for particles, and `ambient_density_at_world_x()` blends the biomes' density over that same window. Leaves and snowflakes therefore grow and shrink in count through the transition instead of switching at 0.8; a failed roll still hides the particle for one fall + rest cycle. The snow blanket keeps a hard 0/1 edge (`ambient_share_at_world_x` at `AMBIENT_SHARE_CUTOFF`), but `_snow_cover_columns()` extends that edge left and right over flat ground until the surface height changes, so the cap stops on a step instead of a vertical seam. Leaves re-scatter across the new view after a teleport (KP4/KP6, door, spawn) instead of every culled particle falling from the top in a wave, and crowns take turns so one tree never dumps a pile while the rest stay quiet (T-0093 round 6).
- **Mirrored attack boxes (2026-11-26, T-0098)**: `EnemyBase._collision_rect()` and `Player._shape_rect()` normalize the rectangle size with `absf` because enemy `attack_range` nodes live under `flip_pivot`, whose `scale.x` is `-1` when facing left. A negative-size `Rect2` is rejected by `get_center()`/`has_point()`, so every attack near leaves spammed the debugger with thousands of errors. `_lift_rect()` also sanitizes incoming rectangles with `Rect2.abs()` as a defensive fallback. The visual side of the interactive leaves is unchanged.
- **Interactive leaves and pixel dissolve (2026-11-26, T-0096)**: every living crown takes part in the round-robin, but only about 35 % of normal recycling leaves are born under a crown; the rest fills the open sky. The initial fill and the post-teleport scatter disable canopy spawning entirely, so a TP cannot pile leaves on the visible trees. `VfxSettings` (autoload) owns `[vfx] leaves` and `[vfx] enhanced_physics` in `user://settings.cfg`; `SettingsPanel` adds **Leaf particles** and **Enhanced VFX physics**, and the bush bursts obey the same leaf toggle. The player and enemies brush the leaves through `hurt_rect()`, and the active sword/enemy `attack_rects()` lift the ones inside the box (up to 4 per hit with a short cooldown; running brushes at most 2 per batch). Ranged enemies return no `attack_rects()` (T-0132): their `attack_range` is the targeting radius (the archer's is a 180 px circle scaled ×2), and the old bounding box flipped every leaf in a 720 px square while the bow animation ran. Melee enemies keep their real rectangle hitbox. Their lateral push comes from the movement direction or the hitbox side, not only upward. Ground litter lives 18–34 s, gains 5 s and cancels its dissolve when touched. Removal uses `assets/vfx/spritefusion/leaf_dissolve.gdshader`: a per-texel hash discards random pixels as `dissolve` grows, so leaves never fade as a whole.
- Blood (2026-11-26, T-0094): `scripts/fx/spritefusion_blood.gd` ports Sprite Fusion's free MIT `blood` recipe (source in `assets/vfx/spritefusion/blood.ts`). One world-space node per spray draws into a 256×160 RGBA8 canvas: 7 strands grow in 90 ms, drops and a jet fly with drag and gravity, splat on `ground_y_at()` leaving stains that dry over 6 s, plus mist, drips and a 6-tone ramp derived from `blood_color`. `fx.enemy_hit()` now creates a smaller directional jet away from the player on every hit; `fx.enemy_death()` keeps its signature, a light spark burst and the camera hit, and passes direction **0**, which turns the death spray into a radial, slower, 1.6×-heavier explosion (72 drops + 20 ring drops) instead of a directional jet, so blood never flies away from the corpse. The four `CPUParticles2D` blood layers are gone.

## Bush leaves (2026-11-27, T-0103)

- `DecorProp` no longer uses the old `fx.gd` burst: it asks the Sprite Fusion ambient
  (`SpriteFusionAmbient.burst_leaves(world_position, color, amount)`) so the bush sheds the
  same leaf art as the weather. The burst reuses the ambient pool (idle leaves re-seeded on
  the spot and kicked outwards) instead of creating nodes, and it does nothing while the
  leaves toggle is off (`visible == false`).
- Entering the bush throws `leaves_per_burst` (7) and leaving throws `leaves_on_exit` (18).
- Without an ambient in the scene (dungeon test scenes) it falls back to `fx.leaves()`.

## Bush leaves in depth (2026-11-27, T-0107)

- **Fewer leaves**: `leaves_per_burst` 7 → 4 and `leaves_on_exit` 18 → 9; the burst read as
  a green cloud over the player.
- **Two layers**: `leaves_behind_share` (0.45) splits every burst. The front part still goes
  to the `biome_particles` ambient (CanvasLayer 5, over everything); the behind part goes to
  the new `behind_leaves` node, a `SpriteFusionAmbient` child of `map` placed **before the
  chunks**, so it draws over the terrain but behind the bushes (bushes are their chunk's
  first child). `DecorProp._back_ambient()` finds it by name.
- That layer has `rain = false`: `SpriteFusionAmbient` builds only the pool, parks every leaf
  hidden (`_hide_leaf()`, `wait = INF`) and `_scatter()`/`_reset_leaf()` never spawn weather in
  it. `burst_leaves()` accepts parked leaves (it only skips the ones already in the air), and
  `burst_z = 0` keeps them from jumping in front of the foliage. `density` 0.35, `rng_seed` 21.
- **Trailing leaves**: the behind part is born at the player's body (`_behind_origin()`,
  `behind_leaves_follow_player`), so while he walks away they keep falling on him for a moment
  instead of all at the crown. The front part keeps the crown.
- **More physics**: `burst_force` (112, `BURST_FORCE` as the script default) and a wider
  lateral/upward roll (`±1.2 * force`, `0.55–1.2 * force`, spin ±8) make the leaves travel a
  little further and bounce before resting.
- The `Single leaf toggle` still wins: with leaves off (`ambient.visible == false`) neither
  layer throws anything.

## Blood respects the floor it can see (2026-11-27, T-0110)

- **Problem**: inside the castle the spray fell through the hall and vanished. `_ground_y()`
  asked `WorldGenerator.ground_y_at()` for the analytic terrain height, which there belongs
  to the world that entering the castle unloaded; the stains appeared at that height (in the
  air, over the floor) or the drops never found anything and died mid-flight.
- **Surface by physics**: `_ground_y()` now casts a ray **down 512 px on layer 1** from the
  wound and takes the first solid pixel, so the castle `Walls`, the one-way `Platforms`, the
  chunked terrain and the crates all catch the blood. The result is cached per 16 px column
  (`SURFACE_COLUMN_PX`): a spray casts a few rays instead of one per drop and frame.
- **Fallback**: only outside the castle. `WorldGenerator.ground_y_at()` is used when the cast
  hits nothing, and it is skipped entirely while `is_unloaded()` is true, so a stray drop
  cannot land on terrain that is not there.
- The z-order is unchanged (spray `z_index = 4`, hall layers `-1..-4`), so the stains read on
  the floor line; with the surface fixed they no longer float nor cross the floor.
- Probe: dungeon scene from seed 12345, `ground_y_at(300) = 512` (row 16) and the spray's
  first stain at `y = 512`.

## Superficies de la sangre (2026-11-27, T-0112)

- `SpriteFusionBlood._cast_surface()` usa `GroundProbe.rest_surface()` sobre la columna del charco: capa 1 (castillo, terreno, cajas) y, si la herida nace dentro del suelo, la superficie de arriba. Antes el rayo salía de la herida y una gota nacida bajo el suelo no encontraba nada.
- La gota mancha en cuanto su `y` cae bajo la superficie (sin comparar con la `y` anterior): una gota que nace enterrada aterriza en vez de atravesar el suelo y volar.

## Sangre que no cruza los muros (2026-12-01, T-0110)

- **Problema**: el chorro del castillo atravesaba el muro del fondo y dejaba costras flotando en el vacío morado, al otro lado del marco de la sala. El rayo solo mira hacia abajo: una gota que vuela en horizontal pasa por la columna del muro, y al salir a una columna sin suelo no encontraba superficie; como `WorldGenerator` está descargado, el respaldo era el borde inferior del canvas, así que la costra se secaba a media altura.
- **Sin superficie, sin mancha**: `_ground_y()` devuelve `NAN` cuando la capa 1 no responde y el mundo no da altura (`is_unloaded()`), y `_step()` retira la gota sin manchar. Se elimina el respaldo del borde del canvas.
- **Nada dentro de un sólido**: si la gota queda más de 8 px (`BURIED_TOLERANCE`) por debajo de la superficie de su columna —muro cruzado, cara frontal del suelo del castillo, o yendo hacia arriba— se retira sin dibujar. Antes el margen era de 32 px y las gotas ascendentes sobrevivían, así que se pintaban sobre el morado del atlas.
- La niebla se salta con el mismo criterio. Una gota enterrada hasta 8 px (herida dentro del suelo) sigue manchando.
- El morado de la cara frontal **es arte del atlas**: `SOLID_FILL` (25) es el fondo morado original, no un hueco; no se cambia aquí.

### Causa raíz: `rest_surface()` de un punto enterrado (2026-12-01)

- `GroundProbe.rest_surface()` devolvía el primer sólido **por debajo** del punto aunque el punto
  estuviera ya dentro de un sólido: el rayo empezaba dentro de la loseta y saltaba a la
  siguiente. En el castillo (losetas de 32 px apiladas) `_cast_surface()` tomaba el suelo del
  piso de abajo como superficie de la columna del muro, así que las gotas dentro del muro nunca
  superaban el margen de 8 px y se seguían dibujando.
- Ahora `rest_surface()` comprueba primero si el punto está dentro de un sólido (`intersect_point`,
  capa 1) y en ese caso sube 1 px a la vez hasta salir de él y toma esa superficie: la del sólido
  que contiene el punto, no la de un techo lejano. Sangre, monedas, objetos y hojas usan el mismo
  helper. Lanzar el rayo desde 512 px por encima (lo que hacía antes) acertaba el techo de la
  sala, no el suelo.
- La comprobación de punto interior de `_step()` va **después** de la de aterrizaje: una gota que
  cae puede estar 1–8 px dentro del suelo durante un frame (paso de frame) y debe manchar; la
  consulta solo retira las gotas que están dentro de un sólido sin haber aterrizado (una cara
  cruzada de lado o yendo hacia arriba).
- Probe: chorro contra un escalón del castillo (seed 12345). Antes, 1592 muestras dibujadas
  dentro de sólidos y gotas hasta 157 px al otro lado del muro; ahora **0**.

## Sand grains: one puff per destroyed column (2026-12-04, T-0118)

- **Ten rounds of history, now settled.** T-0118 tuned kicked-up sand five times, T-0133
  deleted the whole system (`_sand_grains`, `SandGrain`, spawner, updater, draw loop and
  probes) because it sprayed where it should not, and the fusion brings it back **only**
  on the destruction of a column, never from entities.
- `SpriteFusionAmbient._collect_press_by_column()` samples the compression of every
  covered column of the visible span. When a column with `_cover_at(center_x)` goes from
  intact to `press >= SAND_PRESS_THRESHOLD`, it is marked in `_sand_destroyed` and
  `_spawn_sand_grain()` throws **3 grains** in that column (a live pool capped at
  `SAND_GRAIN_MAX` 180). `_update_sand_grains()` integrates gravity 190 and expires them
  at `SAND_GRAIN_LIFE_MIN/MAX` 0.32/0.65 s; they are drawn over the drift in `_draw()`.
- Standing still emits nothing (a destroyed column is not destroyed again), walking in
  snow/meadow/forest emits nothing (no cover there) and the player's normal walk dust is
  untouched. The snow drift keeps its own behaviour, no grains.
- Since 2026-12-15 (T-0171) both snow and sand use per-column life dictionaries
  (`_snow_column_life` / `_sand_column_life`, independent); the old 192-mark snow
  loop is gone. Snow lasts 15 s (`SNOW_PRINT_LIFE`, 60 % faster than sand's 24 s)
  and both decay gradually from the moment the actor leaves.

## Pickup magnet and sparkles (2026-12-04, T-0138)

- **Effect**: the free (MIT) `pickup` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/pickup, source in
  `assets/vfx/spritefusion/pickup.ts`). It is split in two: `PickupMagnet`
  (`scripts/collectables/pickup_magnet.gd`) owns the motion and the shared player helpers;
  `PickupSparkles` (`scripts/fx/pickup_sparkles.gd`) draws every pixel in code.
- **Idle**: two specks orbit the object on a flat 9×2.6 ellipse (2.6 rad/s; the one whose
  sine is negative is drawn behind and the other in front), a four-point star twinkles every
  1.3 s at the upper left, and a dark shadow (`#0b0814`) sits on the ground, narrower and
  fainter the higher the object is. The shadow follows the bob, not the sprite.
- **Collection**: within `magnet_radius` (64 px on coins, which are picked up from afar, and 24 px on items since 2026-12-04 —an object has to be almost stepped on—; `0` turns it off)
  the object hops 8 px in 0.1 s and then flies into the middle of the player's hurt box
  (`PickupMagnet.chest_point()`) along a quadratic Bézier in 0.34 s with an ease of 2.2, its
  control point `max(40, distance × 0.35)` px above both ends. Coins spin on their Y axis
  (`|cos(5.2 t)|` with a 0.15 floor) and both leave a 7-point trail.
- **Pop**: at the player the pickup pays out (coin `add_coin`, item `on_pickup()` or
  `Inventory.add_item()`) and the sparkles detach to the `fx` node (which draws over the
  world at z 60; the pop goes to 3, below the blood sprays' 4) with their scale reset to one
  world pixel, so they outlive the pickup: white flash shrinking in 0.08 s, ring expanding to
  20 px in 0.4 s, 14 sparks
  (150–300 px/s) that fly free for 0.12 s and then curve into the chest at
  `380 + 900·age` px/s, plus 2 motes per absorbed spark. Ring outlines walk the
  circumference instead of testing a filled disc, so a frame costs ~260 pixels.
  `fx.coin_pickup()` (10 sparks + `+1`) and `fx.item_pickup()` (14 green sparks) are
  unchanged and fire on the same frame.
- **No double pickup**: `body_entered` is ignored while the flight is active, so a coin that
  overlaps the player on the way cannot pay twice.
- **Refusal** (T-0124): with a full inventory or a passive the player already has, the item
  returns to its rest spot and is not offered again until the player leaves the radius, so
  the toast cannot loop while he stands on it. A flight that ends without a player
  (respawn, chunk unload) also puts the pickup back on its spot.
- **Pixels**: one world pixel per art pixel. The coin's own 0.72 scale is cancelled inside
  the child; the item (2× sprite) passes `half_width`/`half_height` 16 so its shadow and
  twinkle keep their size. Palettes are the recipe's `coin` gold and `orb` green (5 tones),
  both in the scripts, not in the `.tres` files.
- **Limits**: the effect draws in world pixels, so a camera zoom other than 1 would scale it
  with the world; the pop only survives while the `fx` node exists.

## Player slash (2026-12-04, T-0139 · three shapes T-0149)

- **Effect**: the free (MIT) `slash` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/slash, source in
  `assets/vfx/spritefusion/slash.ts`), ported to `scripts/fx/player_slash.gd`
  (`PlayerSlash`) and used **only by the player's attacks**. Enemy swings keep their own
  tells.
- **One shape per attack** (`SHAPE_UP` / `SHAPE_DOWN` / `SHAPE_THRUST`, chosen in
  `Player._spawn_slash()` by the combo step): attack 1 **rises** (the crescent is swept from
  the low front upwards), attack 2 **falls** (the same arc the other way round) and attack 3
  is a straight **stab** with speed lines and no arc.
- **Fitted to the art, not to the hitbox** (T-0149): the geometry copies the smear the
  artist paints in the sheets — a vertical crescent of radius 21 px centred 34 px in front of
  the body (`ARC_CENTER`, `ARC_RADIUS`, ±`ARC_END` 1.48 rad ≈ 170°) and, for the stab, the
  blade's own line (`THRUST_BASE` 16 → `THRUST_TIP` 54 at `THRUST_Y` +4). `SIZE_SCALE` 1.15
  (T-0155) is the one knob that grows it: radius 21 → 24 px, band and echo 15 % thicker and
  the stab's tip at ~60 (`_thrust_end()`, grown from the hilt so its base stays on the body).
  Checked against the game pixels: the white head of the stab lands on the sword's tip and
  the crescent sits on the painted trail. The hitbox is wider than both, so a hit at its
  outer edge is generous, as it already was.
- **Timing is per shape and the animation's own**: `_attack_seconds()` = frames / fps /
  `speed_scale`, so attack speed passives shorten the sweep too. `SWEEP_IN`/`SWEEP_OUT`
  place the cut on the frame where the sheet has the blade out (attack 1 0.20→0.55, attack 2
  0.30→0.65, attack 3 0.30→0.62); the rest of the duration is hold and trail, and the
  crescent is drawn twice (main band plus a thin inner echo 20 % later).
- **Frame-by-frame review**: `tools/slash_shot.gd` spawns the player alone on a flat floor,
  outlines the hitbox in magenta and saves one PNG per animation frame of each attack, first
  facing right and then (attacks 1 and 3) facing left, to check the mirror as well
  (`xvfb-run -a godot --path . --script res://tools/slash_shot.gd` → `/tmp/slash_*.png`).
  It is how the placement above was checked and how to re-check it after a change.
- **Burst**: when the sweep lands, 16 steel shavings fly outwards from the arc (life
  0.25–0.55 s) plus a small glint at the tip and `fx.shake(0.6, 0.05)` (the tip sparks
  were removed). Their speeds are `radius × …` and the glint's arm `radius × 0.22`, so
  they follow `SIZE_SCALE` too.
- **Placement**: the node is a child of the player, so it follows him during the attack;
  `z_index` 4 keeps it over the sprite. It mirrors by angles (`PI − a` when facing left)
  rather than by scale, so the pixels stay on the art grid, and it frees itself once the
  particles are gone.
- **Cost**: the crescent tests the pixels of its own ellipse (43×43 at radius 21) per frame
  for the length of the swing; the echo doubles it. Noticeable only in bursts of ~0.3–0.5 s
  and never measured in game.

## Arrow keys and attack boxes (2026-12-03, T-0125)

- No code path connects the arrow keys to the player: `player.gd` reads `movement`
  (A/D), Space/W, Shift and the mouse; `ui_left`/`ui_right` only page the passive grid
  and the inventory. The leaf FX only lifts leaves from `is_attacking_now()` and
  `attack_rects()`, so arrows cannot shake them.
- Headless probe `tools/input_probe.gd`: pressing Left/Right/Up/Down leaves the player
  at x = 808, `is_attacking_now()` false and `attack_rects()` empty; a real `_try_attack()`
  then fills the rectangles. No gameplay change was needed.

## Poison pool and body aura (2026-12-04, T-0145)

- **Effect**: the free (MIT) `poison` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/poison, source in
  `assets/vfx/spritefusion/poison.ts`). It ships two kinds and both are ported, each one a
  node that draws every pixel in code:
  - `SpriteFusionPoison` (`scripts/fx/spritefusion_poison.gd`), the `puddle`: a green pool
    that opens on the ground, bubbles that grow and pop into drops, gas puffs that rise and
    drift, specks in the air and a dithered damp patch around it. It casts nothing and needs
    no floor query: it opens exactly on the point it is given (the target's feet).
  - `PoisonAura` (`scripts/fx/poison_aura.gd`), the `aura`: a child of the poisoned body that
    follows it, drops and bubbles out of its silhouette, gases around it, marks the ground
    and sweeps a **green band upwards over the body**. The band samples the current frame of
    the sprite (`sprite_frames.get_frame_texture()`) pixel by pixel, so it only tints the
    silhouette and not the empty box.
- **Palette**: the recipe's 8 acid tones (`#f6ffc2 #cfff63 #8eea3f #55b92f #318232 #23552e
  #173320 #0e1d14`), white first. Two exports tune them in the pool: `size` (width, bubbles
  and gas).
- **Who draws what**: `fx.poison_pool(ground, lifetime, size)` creates the pool (world space,
  `z_index` 3, under the slash's 4); the aura is created by the poisoned body so it moves
  with it. Both check `fx.poison_vfx_enabled()`, true only in High graphics quality
  (T-0190; the old `VfxSettings.poison_enabled` switch is gone); the status keeps
  ticking in Low.
- **Ticks**: `fx.poison_tick(pos, damage)` throws a small green bubble burst and the decimal
  number in the acid palette, so it reads apart from the orange burn tick.
- **Boss hazards (2026-12-04, T-0152; FX 2026-12-06; reworked 2026-12-16, T-0174/T-0175)**:
  `PoisonOrb` draws itself (a 7 px pixel circle with a hot core, a pulsing halo, a
  `CPUParticles2D` gas trail and a green `Line2D` following the arc) and flies in a gravity
  arc to the floor under the player's spawn spot (`ground_clearance = 0`, touches the floor).
  A small orb's death opens a small `PoisonCloud` (`deals_damage = false`, 14 px, 0.45 s); the
  orb deals 0 direct damage and the burst only applies 1 s of poison. Every orb death also
  calls `fx.poison_burst(pos, radius, big)`: a `PoisonBurst` node (expanding acid ring +
  inner ring + one-shot `PoisonBubbleTexture` bubbles drawn with the recipe's tones).
  The big orb (20 %, brighter and ×1.65) opens a 6 s damaging `PoisonCloud` (`draw_gas =
  false`, double dps, 58 px) plus `fx.poison_cloud(ground, 6.0, 1.12)`:
  `SpriteFusionPoison.play_cloud()` ports the Sprite Fusion `poison` recipe's `cloud` kind
  (ground-hugging gas burst, bubbles, drops, specks and a damp stain, no pool body) on a
  360×192 canvas (`CANVAS_OFFSET` -180,-176) so it never clips as it rises; cloud gas
  spawns denser, tighter puffs with four disc layers per puff at lower, varied opacity. `PoisonCloud` keeps layered gas lobes for the small burst.
  `PoisonPuddle`'s telegraph is `CPUParticles2D` emitting `PoisonBubbleTexture` bubbles (the
  Sprite Fusion recipe's palette, ring and highlight) across the spawn zone (no ring, no
  square ticks), and the pool sits on `_ground_y_at(x)`. Hazards keep working in Low quality — only the drawing
  checks `fx.poison_vfx_enabled()`. The wizard's spore aura is a `CPUParticles2D` child of
  the body, same white-pixel trick as the summons' dark fire.
- **Ice crystal telegraph and snow arena (T-0204)**: the crystal cluster of the frost
  wizard no longer draws a floor ring; `IceCrystal` emits `TelegraphSparkles` (30
  `CPUParticles2D` star sparkles in white/pale cyan rising from the spot) during the
  1.1 s warning, stopped when the crystals erupt or a parry closes it. In the snow castle
  the arena gets `ArenaSnow` (white drifts, clumps, icicles and sparkles over the floor and
  ledges, static `_draw` at z = -1) and a heavy snowfall particle emitter (170 flakes,
  wind and stronger fall). Both skip drawing when `elemental_vfx_enabled()` is false (Low
  Graphics quality).
- **Venom fan (T-0202, reworked T-0209)**: `PoisonFan` (`scripts/fx/poison_fan.gd`, created
  by `VenomBloomPassive`) follows the Sprite Fusion `poison` recipe look
  (`assets/vfx/spritefusion/poison.ts`): a rolling forward wave of toxic gas puffs drawn
  like smoke (layered alpha discs, noise wobble, growing and fading), 11 pixel bubbles
  with rings, white highlights and pops, acid drops falling with gravity and glowing
  specks, using the recipe's 8 acid tones and Bayer dithering on a small RGBA8 canvas.
  It covers ±65° up to 9 m (144 px, T-0207) in 0.95 s and draws **no wedge or arc
  marker** (removed in T-0209): the gas itself marks the area. It is skipped when
  `fx.poison_vfx_enabled()` is false (Low Graphics quality); the poison state on enemies
  still applies.
- **Review**: `tools/poison_shot.gd` poisons the player and a slime on a flat floor and saves
  `/tmp/poison_shots/*.png` at 0.1/0.6/0.9/1.4 s (`xvfb-run -a godot --path . --script
  res://tools/poison_shot.gd`). It is how the pool width, the gas density and the band
  strength were tuned: the first pass filled the screen with gas and made the slime a lit
  blob, so the pool is 14 px half-width, gas is capped at 18 puffs and the band tops at 0.38.

## Crate break (2026-12-04)

- **Effect**: `SpriteFusionCrate` (`scripts/fx/spritefusion_crate.gd`), built in the style
  of the free (MIT) Sprite Fusion recipes already ported: everything is drawn per pixel
  with Bayer dithering, no textures and no node per particle.
- **Layers**: a white flash on the 16×16 crate footprint for the first 0.08 s; 13 planks and
  splinters flying outwards, tumbling (their rect swaps width/height), with a light rim and
  the crate's outline on the underside, bouncing once on the crate's own ground line (+8 px)
  and settling; 12 dust puffs opening outwards behind them; 6 golden glints with a cross
  twinkle. Everything lives 1.1 s and the node frees itself.
- **Palette**: the four tones of the crate art (`#b07a42`, `#8b5a2b`, `#5c3a1c`, `#2a1a10`,
  sampled from `assets/map/structures/crate.png`), lifted towards the light for the dust and
  golden for the glints. `z_index` 4: over the ground and the enemies, under the player.
- **Quality**: counts scale with `GameSettings.particle_scale()` (low quality keeps a
  minimum of 4 shards / 3 puffs / 2 glints). `fx.crate_break()` is the only entry point;
  the hit keeps the cheap `_burst` so a sword hit does not build a node.

## Healing VFX (2026-12-04, T-0144)

- **Effect**: the free (MIT) `heal` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/heal, source in
  `assets/vfx/spritefusion/heal.ts`), ported to `scripts/fx/spritefusion_heal.gd`
  (`SpriteFusionHeal`). Everything is drawn per pixel with Bayer dithering: no textures,
  scenes or one node per glyph.
- **Layers**: a light puddle widens on the ground (19.5 px × (1 − (1 − t/0.45)³), flattened
  to 26×7 so it lies on the surface) with specks crawling up, 22 columns of light rise from
  the feet, three bands climb the body (at 0.1 / 0.65 / 1.2 s) and 18 outlined crosses rise,
  sway and glint white over 1–1.4 s.
- **Entry point**: `fx.heal(feet_position, amount, big)` creates the node, calls `play()` and
  keeps the green `+N` number, now 58 px above the feet. `big = true` only for consumables;
  otherwise a small burst of green particles rises from the player. `Player.heal()` passes
  the feet (`global_position + (0, 27)`).
- **Body**: only the player triggers it, so the recipe's silhouette sweep uses an
  approximate body: 24 px wide at the feet, narrowing to 12 px at the head, 54 px tall.
  If the player's sprite or hitbox changes size, retune `BODY_HALF_WIDTH` / `BODY_HEIGHT`.
- **Quality and lifecycle**: `GameSettings.particle_scale()` halves crosses and particles on
  low quality, like `_burst`. The node lives 2.8 s (floor fades 1.9 → 2.7) and frees itself.
  `tools/heal_probe.gd` checks that two overlapping effects leave nothing behind;
  `tools/heal_shot.gd` saves `/tmp/heal_1x_*.png` and `/tmp/heal_2x_*.png` for review.

## Fireflies at night (2026-12-04, T-0147)

- **Effect**: the free (MIT) `fireflies` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/fireflies, source in
  `assets/vfx/spritefusion/fireflies.ts`), ported to `scripts/world/fireflies.gd`
  (`Fireflies`), the `fireflies` node of `game.tscn` (world space, `z_index` 5).
  Fixed pool of 26 dots: warm core (`#faffbe`), lime glow ring (`#c8ff5a`) and a dim trail
  (`#6f8f2a`), 1–2 px each, that blink with their own 2.2–3.6 Hz sine and drift in slow
  curves (`sin`/`cos` around a home point plus a 3 px/s sideways wander).
- **Only at night, only over forests**: `_update_level()` reads
  `DayNightCycle.night_factor()` (the same 0..1 fade as the sky, the stars and the veil; new
  public method) and `WorldGenerator.biome_at_world_x()`, and only wakes up for the biomes in
  `forest_biomes` (`Red Forest` and `Meadow`, so the cemetery keeps its fog to itself). The
  level is multiplied by `ambient_share_at_world_x()` and eased (`move_toward`, ×4/s) into
  `modulate.a`, so they fade in and out without a switch. Inside the castle/dungeon
  `is_unloaded()` returns 0 and nothing is drawn.
- **Pool**: home points live 8–74 px above the ground (`ground_y_at()`, the player's feet or
  the bottom of the view as fallbacks) inside the camera's visible world rect (the zoom is
  divided out). Anything that leaves the view is re-seeded on the far side, so walking never
  leaves a screen without fireflies and nothing is created or freed.
- **Swaying grass**: it was born inside `Fireflies` in T-0182 and moved to its own node in
  T-0183 (`scripts/world/swaying_grass.gd`); see **Swaying grass across the world** below.
- **Cost and quality**: one `_draw()` with ~26 rects per frame, count × `density`;
  follows **Graphics quality** (High draws them, Low fades them out, T-0190; the old
  **Fireflies at night** switch is gone).
- **Review**: `tools/fireflies_shot.gd` runs the cycle, captures `/tmp/fireflies_shots/`
  at night, in Low quality and back in daytime, and prints the pool, the view and the
  first homes (`xvfb-run -a godot --path . --script res://tools/fireflies_shot.gd`).

## Swaying grass across the world (2026-12-16, T-0183)

- **Effect**: the Sprite Fusion `fireflies` recipe's `grass` layer (MIT, source in
  `assets/vfx/spritefusion/fireflies.ts`), ported in T-0182 and moved to
  `scripts/world/swaying_grass.gd` (`SwayingGrass`), the `swaying_grass` node of `game.tscn`.
  It shows over the whole overworld, day and night and in every biome, and hides only while
  the castle or dungeon unloads the world (`is_unloaded()`).
- **Look**: one blade every 1.6 world px (hash jitter), 2–7 px tall (15 % add 4 px), 3 dark
  green tones with a lighter tip, swaying with `noise(t * 0.7 + x * 0.04, 9) * 1.6 * u²`.
  It follows the real `ground_y_at()` per tile and draws at `z_index` 0, behind the player
  and entities. All visible blades (recipe's front 25 % included) draw in that layer, no
  particles and no stored nodes.
- **Biome tint (2026-12-18, T-0188)**: each tile asks
  `WorldGenerator.biome_color_at_world_x(x, "grass")` (the same blended
  `Biome.grass_color` as the ground) and builds the four blade tones as
  `tint.darkened(1 - GRASS_SHADES[tone])` with `[0.16, 0.24, 0.34, 0.46]`, so the blades
  keep their dark-to-tip ramp in meadow green, red forest, snow, desert sand and cemetery
  purple. Without a world (probes) the recipe `GRASS` greens remain.
- **Cost (2026-12-18, T-0189)**: the tint is asked per visible tile every frame.
  `WorldBiomes._biome_counts_at_tile()` used to walk the 257-block transition window on
  every call, so `_draw()` took ~36 ms/frame in the open world (~34 ms only in tint).
  Counts are now cached per tile in `_counts_cache` (8192 entries): grass costs ~2.4 ms
  and a 60-frame probe in Snow went from 20 to ~90 fps.
- **Quality (2026-12-18, T-0191)**: `swaying_grass` follows Graphics quality like the
  other ambient FX: in Low it hides itself, clears the bent blades and skips `_draw()`;
  switching back to High shows it again in the next frame.
- **Player push**: blades near the player's feet (22 px radius, 24 px feet tolerance) part
  away from the body with a damped spring (`PUSH_BEND` 10 px, stiffness 140, damping 16).
  They also flatten up to 40 % while walked through and spring back when the player leaves;
  walking faster pushes them harder.
- **Review**: `tools/fireflies_shot.gd` still captures the night scene; run the game (F5)
  to see the grass in daylight and to walk through it.

## Cemetery fog (2026-12-04, T-0146)

- **Effect**: low banks of mist for the cemetery, in the spirit of Sprite Fusion's free
  (MIT) `fog` recipe (https://www.spritefusion.com/pixel-art-vfx/fog), in
  `scripts/world/spritefusion_fog.gd` (`SpriteFusionFog`). No external texture: the bank
  image (300×44) is generated once with a two-octave Perlin, dense at the bottom, ragged at
  the top and faded at both horizontal ends, then drawn by a fixed pool of 9 sprites.
- **World space and ground**: the `biome_particles` layer already copies the camera
  transform, so the banks live in world coordinates. Each bank follows the lowest of three
  `ground_y_at()` samples (so it hugs steps instead of floating over a pit), drifts at
  3–8 px/s and recycles around the camera with a modulo, never creating nodes.
- **Per-biome density**: `Biome.fog_density` (0 = none) is blended over the same
  ±`biome_transition_tiles` window as the weather through
  `WorldGenerator.fog_density_at_world_x()`; the cemetery sets 0.55, so the mist fades out
  at the seam and no bank appears in the meadow or the dungeon (the layer is hidden there).
- **Not only fog**: it is a fourth emitter in `BiomeParticles`, independent from `ambient`,
  so the cemetery keeps its purple leaves and gets mist on top. The fog is translucent
  (0.62 × density) and low, so it never covers the player's body or the HUD.
- **Quality**: `GameSettings.particle_scale()` shows fewer banks and lowers their alpha on
  medium; low quality drops the fog entirely (`SpriteFusionFog.set_active(false)`).
  `tools/fog_probe.gd` checks density outside/inside the biome and the fixed pool;
  `tools/fog_shot.gd` saves `/tmp/fog_1x_*.png` and `/tmp/fog_2x_*.png`.
- **Fix 2026-12-10**: the fog is now drawn per column following each column's own
  ground height (shorter 24 px banks), so it no longer floats over ledges or sinks
  into steps on height changes; the bank height dropped from 44 to 24 px.

## Cemetery rain (2026-12-18, T-0203)

- **Effect**: the free (MIT) `rain` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/rain, source in
  `assets/vfx/spritefusion/rain.ts`), ported to `scripts/world/spritefusion_rain.gd`
  (`SpriteFusionRain`). Slanted drops fall in three depths, splash into short crowns and
  rings on the wet ground, throw little droplets and leave a light mist along the floor.
  The recipe palette and counts are unchanged: 230 far, 120 mid and 34 near drops,
  speeds 760/1050/1450 px/s with the -0.22 slant; the far layer evaporates above the
  ground, the near layer always splashes and the mid layer rolls 60 %. One world pixel is
  one recipe pixel in the 768x432 viewport (2 screen px at the 1536x864 window).
- **Always in the cemetery**: `Biome.rain_density` (0 = none, 1 = full pool) is 1.0 in
  `cementerio.tres` and 0 in the other four biomes. `WorldBiomes.rain_density_at_world_x()`
  blends it over the same ±`biome_transition_tiles` window as fog and ambient, through
  `WorldGenerator.rain_density_at_world_x()`; `SpriteFusionRain` thins its pool per column
  with a fixed per-drop roll, so the rain fades at the seam and never falls outside the
  cemetery. It is independent from `ambient` and `fog_density`: the cemetery keeps its
  purple leaves and mist. Day or night does not matter, and the layer is hidden inside
  the castle/dungeon with `biome_particles`.
- **World space and ground**: fifth emitter in `BiomeParticles` (`node rain`, after
  `fog`), drawn with one `_draw()` in world coordinates. The visible rect is refreshed
  every 0.1 s; ground is cached per 16 px tile via `ground_y_at()` (bottom of the view
  fallback). Entering the rain or a teleport (> 768 px) re-scatters the pool in the new
  view, and ground splashes follow each column's real surface instead of the screen
  bottom. Outside the rain the node skips updates and ground queries.
- **Quality**: follows Graphics quality (T-0101). Low keeps half the drops (per-drop
  roll) and a thinner mist; it does not remove the rain. There is no own Settings
  checkbox, like the fog and the other ambient layers.
- **Review**: not run in Godot yet (no F5). Check in the cemetery that rain fills the
  view over the purple leaves and fog, fades at the biome seam, never enters the castle,
  and still falls (sparser) in Low quality.

## Parry impact (2026-12-04, T-0153)

- **Effect**: the free (MIT) `impact` recipe from Sprite Fusion
  (https://www.spritefusion.com/pixel-art-vfx/impact, source in
  `assets/vfx/spritefusion/impact.ts`), ported to `scripts/fx/spritefusion_parry.gd`
  (`SpriteFusionParry`). It is the clash `fx.parry()` fires: no textures, every pixel drawn
  in code with Bayer dithering, `z_index` 5 (over the blood sprays' 4).
- **Layers** (the recipe's `hit` kind, the free-floating one; a parry has no surface, so
  there are no chips, dust or smoke): a star of 8 spikes on the contact point, longer along
  the aim, 4 crescent shards thrown outwards from the longest ones, a ring that opens to
  20 px, sparks with pixel trails that fall with gravity, and a hot 50 ms pop.
- **Tuning against the recipe**: its star only lasts the first two 60 fps frames, which at
  this frame rate is a single blink, so the parry holds it **4 frames**, thinning out; its
  ring is drawn thick against a 2× pixel grid, so at one world pixel it is now **1 px and
  ember-coloured** and closes at 0.16 s, otherwise it read as a bubble around the player.
- **Colour**: `tint` (transparent = default) rebuilds the recipe's six tones from it:
  gold for the player, ice cyan (`no_honour_warrior.PARRY_TINT`) for the enemy.
- **Directional parry layers (2026-12-18, T-0201)**: `SpriteFusionParry.play(pos, aim)`
  now aligns a larger star, a ~90° guard arc in front (`0.22 s`), rejection streaks
  thrown along the blow, a wider ring (`0.20 s`), longer spark trails and lingering embers
  with `aim`; `fx.parry()`/`parry_ready()`/`block()` pass the real attacker direction.
  `ParryCue` (`scripts/fx/parry_cue.gd`) handles the persistent window arc and the muted
  0.15 s normal-block arc. Player reaction adds the gold body flash, 2-3 px recoil,
  `PARRY!` scale pop, `shake(2.0, 0.13)`, flash 0.26 and a 2-frame hitstop; enemy parry
  keeps cyan at lower shake/flash with no hitstop.
- **Fit to the character (2026-12-18, T-0201 follow-up)**: the impact is drawn at
  `size` 0.7 (range 0.4-2.0) and `fx.parry()` sets that size explicitly, so the star, arc,
  ring and embers match the ~50 px character sprite without covering it. The player
  anchors parry, block and the window cue at `_parry_fx_position()`:
  `global_position + PARRY_FX_OFFSET`, mirrored with facing. Since T-0214 the offset
  is `(4, 2)`: aligned with the shield front of the `defend` stance so the star, arc and
  block read just ahead of the character (T-0213's `-5` was too far left); the player
  `PARRY!` notice keeps moving with that anchor above the head.
  Enemy parries keep their own anchor and lighter text. `tools/parry_shot.gd` poses the
  `defend` frame 0, uses the real anchor and saves to the OS cache dir
  (`godotsintesi_parry/`).
- **Cost**: star, guard arc, 14-34 sparks (quality-scaled), shards, ring and embers drawn
  for up to 0.36 s; `GameSettings.particle_scale()` cuts the sparks on low quality.
- **Review**: `tools/parry_shot.gd` captures gold 1×/2×, cyan enemy, window and block
  sequences to the OS cache dir (`godotsintesi_parry/parry_*.png`) and runs a guard-path
  check (health, stamina, FX calls);
  `xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/parry_shot.gd`.

## Storm lightning, energy and the electric shock (2026-12-10, T-0161)

- **Sources**: the free (MIT) `lightning.ts` and `energy.ts` recipes from Sprite Fusion
  (both in `assets/vfx/spritefusion/`), ported to two code-drawn nodes.
- **`SpriteFusionLightning`** (`scripts/fx/spritefusion_lightning.gd`): `play_arc(from,
  to)`, `play_chain(points)`, `play_impact(at, size, ground_y)`, `play_crackle(radius)` and
  `play_strike(at, hit_delay, seed)`. Bolts are midpoint-displacement paths with recursive
  forks, re-jagged every 33 ms and drawn in three passes (night-blue halo, sky body, white
  core on the trunk) plus a soft glow; the impact is a 7-bolt star that pops in two frames,
  a thick dithered ring, shards, lingering dots, crawling arcs, 64 plasma streaks and 5
  smoke puffs (1.6 s, halved on low quality); the chain hops between floor spots with end
  discs, sparks, dust, crawls and small scorch marks; the crackle is the aura the wizard
  carries (2-3 short arcs at 15 fps, plasma and a periodic shock glow). `z_index` 5, above
  the blood and below the HUD, and every one-shot node frees itself.
- **`SpriteFusionEnergy`** (`scripts/fx/spritefusion_energy.gd`): `play_charge(seconds)`
  (orb growing in the hand, arcs and motes closing in). The horizontal `beam` left this
  port in T-0184 with `electric_beam.gd`.
- **Shock** (`FX.shock_screen()`): one rendered frame at `Engine.time_scale = 0` (two
  `process_frame` waits, since the signal fires before the draw), a cold white flash
  (alpha 0.8) held 0.3 s and faded over 1.3 s on its own `CanvasLayer` (9), above the red
  damage flash. `FX.damage_flash()` takes optional `hold` and `fade` so the strike can keep
  its own cold flash (alpha 0.6*k, hold 0.06 s, fade 0.55 s) longer. It never fights a
  paused tree or a frozen clock, never stacks (each impact restarts the tween) and does
  nothing in Low graphics quality. No DOT and no extra lock: the cost is the hit and
  the lost half second of reading.
- **Quality**: follows **Graphics quality** (T-0190; the old **Lightning effects**
  switch is gone). High draws it, Low hides it; attacks keep their damage, timing and
  hit tests in Low, only the drawing and the flash go.
- **Not verified in-engine**: closed without running Godot (repo rule). Parse, shader
  compile and feel are for the F5 inside a red-forest castle.

## Storm sky strike (2026-12-16, T-0184)

- **Strike** (`SpriteFusionLightning.play_strike(at, hit_delay, seed)`): the fourth and
  last kind of the MIT `lightning` recipe, at the recipe's own scale (sky top 204 px above
  the ground, bolts 18/-14/6 px off the column). The storm ceiling is three layers of 30
  billowing puffs centred on the spot (span 600 px), drifting and breathing with noise, a
  solid dark bank above them, rim and underside arcs that light up blue within 120 px of
  the strike column, inner underside arcs, soft glow and short arcs flickering inside the
  cloud until 1 s after the hit. The leader descends over 0.42 s (shorter when `hit_delay`
  is small), then three thick bolts land at `hit_delay`, +0.4 s and +0.74 s with the
  recipe's flicker curve and forks. Each landing spawns a `play_impact()` on the ground
  (first 1.15-1.5x, later 0.85-1.1x), 60 ground plasma streaks (halved on low quality),
  smoke, dust, a scorch oval that cools to soot over 2.2 s and crawling floor arcs. It
  shakes the camera (0.5*k, 0.12 s) and calls `damage_flash(cold white, 0.6*k, hold 0.06,
  fade 0.55)`. FX are skipped in Low graphics quality.
- **Node** (`lightning_strike.gd`, `LightningStrike`): single floor warning ring with
  rising sparks for `telegraph_time` (0.2 s in both phases; ring and cloud start together
  in `_ready()`), feet-based hit test (radius 22 px + 4 px tolerance) and a `struck`
  signal. The first bolt lands when the ring closes and `_hit_player()` applies the damage
  (before, the visual was spawned after the hit and arrived one telegraph late). The node
  frees itself 0.25 s after the hit; the visual frees itself 2.8 s after the first bolt.
  Replaces `electric_beam.gd` (deleted).
- **Chain and impact polish**: `chain_nodes.gd` passes `ground_y = 0.0` to its spot
  impacts so sparks bounce on the floor; `play_chain` detects floor points (same y) and
  draws hopping arcs instead of straight links.
- **Beam gone**: `SpriteFusionEnergy` keeps only `charge`; its beam mode and the
  horizontal ray attack left the storm wizard. Graphics quality still gates every
  drawing and the flash (Low hides them; T-0190), never the damage.

## Storm sky strike polish and blindness (2026-12-16, T-0184 follow-up)

- **Scale and cut fix**: the first strike port drew the cloud and sky at twice the
  recipe's height (`STRIKE_TOP` -408, cloud span -490..+260, radii 24-44), so the cloud
  sat above the camera (visible top is ~-313 px from the floor). The cloud is now centred
  on the strike spot with four overlapping layers of round puffs across +/-620 px (20/26/
  34/30 puffs: upper back mass, lower back mass, main and front) and sits between
  `floor - 350` and `floor - 120`. The flat ceiling rect that showed a vertical cut on the
  right is gone; puffs outside the camera rect are culled every frame (`_view_rect_local`)
  so the cloud covers the whole viewport with soft scalloped edges and stays cheap.
- **Less stiff lightning**: all bolts use the recipe's recursive forks and thick
  three-pass stroke plus soft glow; particles are simulated in the node (gravity, drag,
  floor bounce, streak trails, smoke, dust) instead of square CPUParticles2D dots;
  impact, chain and crackle follow the web recipe's behaviour and timing.
- **Chain before damage**: `ChainNodes` starts the chain arcs in `_ready()` together
  with the rings, so the arcs jump and crawl between the spots during the whole 0.7 s
  warning (like the poison puddle's bubbles); on discharge the same chain node restarts
  for 0.45 s and the impacts burst at each spot with the damage.
- **Timing and aim**: the strike targets the player's current x at cast time, clamped to
  the hall and grounded, and warns for **0.2 s** (both phases; phase 2 still strikes
  twice, 0.9 s apart, re-aimed). The cloud appears at cast and the first bolt lands
  0.2 s later, together with the damage.
- **Blindness**: strike flash alpha 0.16 -> 0.6 (hold 0.06 s, fade 0.55 s); shock screen
  alpha 0.55 -> 0.8, hold 0.2 -> 0.3 s, fade 1.0 -> 1.3 s.
- **Impact on lightning**: every strike landing spawns `play_impact()` on the ground
  point (star, ring, shards, dots, arcs, plasma, smoke).
- **Not verified in-engine** (repo rule): F5 inside a red-forest castle.

## Elemental boss kits (2026-12-12, T-0163 / T-0164 / T-0165)

- **All drawn in code, no new textures**: the fire column reuses the shared orb port
  (dark_fire_column.gd, ire_mode swaps the magenta ramp for the ember one), the ember
  orb and coals (ember_orb.gd, ember_puddle.gd), the ice marks and spikes
  (ice_spikes.gd), the frost crescent (rost_wave.gd) and the void hole/rune
  (lack_hole.gd). Each node checks x.elemental_vfx_enabled() in _draw() only, so the
  damage, the pull and the timings keep working with the effects off.
- **Robe hue**: the fire and frost wizards reuse storm_robe.gdshader with the destination
  window moved to orange (.02-0.09) and pale cyan (.48-0.55); no new shader.
- **Quality**: follows **Graphics quality** (High draws the fire, frost and void kits,
  Low hides them; T-0190; the old **Elemental boss effects** switch is gone).


## Boss FX — recetas de Sprite Fusion (2026-12-15, T-0172)

- **Hielo** (`ice.ts`, MIT -> `SpriteFusionIce`): `ice_spikes.gd` usa `spikes`;
  `ice_nova.gd` usa `nova` (carga, anillo, escarcha y cristales); `ice_crystal.gd`
  y las ráfagas de `ice_wizard.gd` usan `crystals` con final `shatter`;
  `player_freeze.gd` usa `freeze` (caparazón facetado, pinchos, grietas por salto
  y estallido al tercero).
- **Fuego** (`fire.ts`, `embers.ts`, MIT -> `SpriteFusionFire`, `SpriteFusionEmbers`):
  aura del mago con `embers` siguiéndolo; ráfagas, charco de brasas
  (`ember_puddle.gd`) y fuego oscuro de los caballeros (`basic_wizard.gd`) con
  `fire` (rampa `FIRE_RAMP` o `DARK_FIRE_RAMP`); `ember_orb.gd` toma la paleta.
- **Vacío** (`fire.ts` con rampa violeta en `void_wizard.gd`).
- **Veneno** (`poison.ts`, ya en el proyecto): `poison_puddle.gd` usa
  `SpriteFusionPoison` (`puddle`) y `poison_wizard.gd` usa `PoisonAura` (`aura`).
- Los nodos de FX viven en espacio de mundo (padre del mago) para que la escala
  ×2 de la raíz no duplique píxeles; se omite el buffer de luz como en los ports
  de veneno y sangre. Todos los daños, tiempos, parry y toggles quedan igual.
- Sin receta de Sprite Fusion (documentados en `docs/boss-fx-audit.md`):
  `summon_portal.gd`, `ember_orb.gd`, `poison_orb.gd` y
  `poison_cloud.gd`. `--check-only` limpio y probe headless OK; sin F5.

## Hielo: pinchos que dañan, FX al suelo y freeze por saltos (2026-12-15, T-0173)

- `ice_spikes.gd`: la prueba de daño usa los pies (`_feet_offset`) en vez del origen
  del caballero (~27 px sobre el suelo): los pinchos ya pegan (9 de daño + freeze).
- `ice_wizard.gd`: la nova se centra en `_ground_y_at()` (suelo), no en `_body_center()`.
- `player_freeze.gd`: el caparazón de `SpriteFusionIce` `freeze` se construye con la
  silueta alfa del frame actual del `AnimatedSprite2D` (máscara en píxeles de mundo),
  sigue al jugador con `follow_target()` y estalla al romperse.
- `player.gd`: `apply_freeze()` no caduca por tiempo; dura hasta romperlo con 2-5
  saltos aleatorios (`FREEZE_JUMPS_MIN/MAX`). `ice_nova.gd` lo usa.
- `--check-only` limpio + probe headless OK; sin F5.

## Hielo: sin proyectil, pinchos sin freeze y salto reducido (2026-12-18, T-0195)

- `ice_wizard.gd/.tscn`: fuera la onda de escarcha (`frost_wave.gd/.tscn/.uid` borrados);
  la rotación queda nova (~30 %) o pinchos, más el repel heredado.
- `ice_spikes.gd`: los pinchos y sus cristales solo dañan; ya no llaman a `apply_freeze()`.
- `ice_nova.gd`: el radio de la explosión sigue congelando al jugador alcanzado.
- `player.gd`: `_frozen` bloquea `_try_attack()` (melee y pases de ataque); el salto
  conserva solo `FREEZE_JUMP_FACTOR` 0.05 (95 % menos) mientras está congelado y sigue
  rompiendo el caparazón con 2-5 saltos. `is_frozen_now()` expone el estado.
- `BowPassive.gd`: no dispara flechas mientras el jugador está congelado.

## Hielo: cristales en el mapa con congelación al salir (2026-12-18, T-0196)

- `ice_crystal.gd`: runa dibujada 1.1 s, luego `SpriteFusionIce.setup_crystals(..., "shatter", 2.5)`
  durante 3 s. Al abrir congela con `apply_freeze()` si el jugador está dentro; después
  solo aplica daño de contacto (2 cada 0.5 s) por `take_damage_from`. Máximo 3 activos,
  el más viejo se rompe antes; parry perfecto lo rompe antes y la muerte del mago los cierra.
- `ice_wizard.gd`: nuevo cast `CAST_CRYSTAL` (~40 %, nova ~30 %, pinchos el resto);
  `_spawn_crystal()` lo coloca en el suelo bajo el jugador como el charco de veneno.
- `--check-only` y probe headless no ejecutados en esta tarea; sin F5.

## Hielo: orbe lento azul con estela y trayectoria (2026-12-18, T-0198)

- `frost_orb.gd/.tscn`: `FrostOrb` recolor azul del orbe de píxeles con halo de
  `poison_orb.gd` (paleta `CORE`/`BODY`/`RIM`/`TRAIL` azul), con estela
  `CPUParticles2D` azul y línea `Line2D` de trayectoria. Vuelo recto lento a 60 px/s (T-0204; era 140),
  **4 de daño** + `apply_freeze()` al impactar; guardia, parry y golpes del jugador lo
  rompen y caduca a los 3,5 s. El dibujo y la estela respetan el toggle elemental.
- `ice_wizard.gd/.tscn`: vuelve `projectile = frost_orb.tscn` (un solo orbe por disparo,
  `burst_count = 1`, `burst_spread_deg = 0`). Rotación: cristales ~35 %, orbe ~20 %,
  nova ~25 %, pinchos el resto (~20 %), más el repel heredado. `frost_wave` sigue borrado.
- Sin comandos de Godot ni F5 en esta tarea.
## Mago de tormenta: dash y nube fija en todo el cielo (2026-12-17, T-0186)

- **Fuente**: `movement.ts` (MIT, `https://www.spritefusion.com/pixel-art-vfx/movement`),
  ahora en `assets/vfx/spritefusion/`. Solo se porta `dash`; `blink` queda sin usar.
- **`SpriteFusionMovement`** (`scripts/fx/spritefusion_movement.gd`): `play_dash(from_x,
  to_x, ground_y, seconds)`. Traza en pixeles de mundo (`PX` 2, `top_level` para no
  heredar el x2 del jefe): espera 0.12 s (`D0`), desliza con `1 - (1-u)^1.6`, deja
  fantasmas de la silueta de la receta (12x30, cada 44 px, 0.4 s), 4 lineas de friccion
  cada 1/30 s (0.2 s), polvo y humo al salir y al frenar, chispas de derrape, marca de
  neumon en el suelo, elipse+aro de salida (D0..D0+0.08 s) y glow azul de movimiento.
  Se libera 1.2 s despues del final; solo se dibuja en calidad gráfica alta (T-0190).
- **Jefe** (`electric_wizard.gd`): `CAST_DASH` (9) en el pool (no repite seguido). Al
  elegir cast fija la linea hacia el jugador (o hacia el otro lado si la pared deja
  <64 px), mira hacia ella y tinte cian `DASH_TELL`; a los 0.4 s de wind-up arranca
  `_spawn_dash()` y el cuerpo avanza con la misma curva, clamp a la sala. No daña
  (T-0195): es solo reposicionamiento, y mientras desliza `is_harmless_contact()` evita
  tambien el golpe de contacto del cuerpo del jefe.
- **Nube persistente** (`spritefusion_lightning.gd`): `play_storm_sky(half_width)` usa
  el modo `CLOUD` y reutiliza las 4 capas de puffs con culling por camara y arcos
  internos. `_draw_storm_backing()` (T-0194) pinta una masa solida detras de los puffs,
  desde muy arriba hasta las capas altas y de lado a lado de la nube, para que no se vea
  cielo por los huecos ni por encima; el jefe la pide con medio ancho de sala + 700 px,
  asi que cubre todo el eje horizontal en cualquier posicion de camara. Desde T-0198 usa
  el tono casi negro `CLOUD_DEEP` (0.008, 0.006, 0.02) y no `CLOUD_BACK` (el cuerpo de
  los puffs): con el mismo tono, los puffs se fundian con el fondo y la nube parecia
  desaparecer. El jefe la crea en `_ready()`
  como hija del padre de la arena, centrada en la sala y apoyada en el suelo; vive todo
  el combate y se libera en `_on_death()`. `warn_sky(x, s)` (al elegir `CAST_STRIKE` y
  al crear cada `LightningStrike`) pulsa el brillo de toda la nube con foco en x;
  `flash_sky(x)` (senal `struck`) la destella al caer el rayo.

## Mago de tormenta: tres rayos a posiciones guardadas (2026-12-17, T-0187)

- **Casteo de rayo del cielo** (`electric_wizard.gd`): `CAST_STRIKE` ya no tira un
  triple rayo en un solo punto ni repite en fase 2. La secuencia arranca en el
  **cast pick** (`_pick_cast()`, medio segundo antes del fotograma de impacto): cada
  `strike_bolt_gap` 0.5 s guarda la X del jugador (clamp a la sala) tres veces (0.0,
  0.5 y 1.0 s desde el pick) y cada punto se marca con un `LightningStrike` que avisa
  `strike_telegraph` 1.0 s (ambas fases): los rayos caen a 1.0, 1.5 y 2.0 s desde el
  pick en las posiciones guardadas. Exports fuera: `strike_second_gap`,
  `strike_twice_in_phase_two`; nuevo `strike_bolt_gap`; `strike_telegraph` y
  `strike_telegraph_phase_two` pasan a 1.0.
- **Un solo rayo por punto** (`spritefusion_lightning.gd`): `play_strike(at, hit_delay,
  seed, strokes = 3, with_clouds = true)`; `LightningStrike` pide `strokes = 1` y
  `with_clouds = false` porque la nube persistente del jefe ya cubre toda la sala (antes
  cada rayo superponia su nube local opaca y tapaba el aviso luminoso global).
- **Nube**: `_warn_sky()` se refresca al guardar cada uno de los tres puntos y
  `flash_sky()` destella en cada `struck`.

## Mago de tormenta: optimizacion de rayos y nube (2026-12-17, T-0187 seguimiento)

- **Redibujado acotado** (`spritefusion_lightning.gd`): `_process()` ya no llama a
  `queue_redraw()` en cada fotograma renderizado; reconstruye comandos como mucho a
  `REDRAW` = 1/30 s (`_redraw_wait`). La nube `Mode.CLOUD` en reposo baja a
  `CLOUD_IDLE_REDRAW` = 0.1 s (10 fps: su deriva y respiracion son lentas); con
  `_cloud_warn > 0`, `_cloud_flash > 0` o arcos activos vuelve a 30 fps, y
  `warn_sky()` / `flash_sky()` fuerzan redibujado inmediato (`_redraw_wait = 0`).
- **Nube mas barata por dibujo**: `_draw_storm_clouds()` recorre `_strike_clouds` por
  capa sin asignar un Dictionary por puff y `_cloud_base_y(x)` lee la geometria base;
  los arcos por puff bajan de ~17 a ~11 llamadas (rim trasero 4→3 trozos, rim 5→4,
  interior 2→1).
- **Particulas**: las estelas solidas de plasma/chispa usan `draw_line` (1 comando)
  en vez del trazado pixel a pixel `_line` (hasta ~9 `draw_rect` por linea); mismo
  aspecto al ser colores opacos.
- **Casteo adelantado**: `_pick_cast()` lanza `_spawn_strike()` al elegir
  `CAST_STRIKE` (0.5 s antes del fotograma de impacto); `_perform_attack()` deja ese
  caso como no-op. La nube ya no duplica el aviso al pick. Sin F5.
- **Pendiente**: F5 en un castillo de bosque rojo para ajustar brillo/velocidad del dash
  y de la nube (sin ejecutar Godot por regla del repo).

## Mago de tormenta: rayos más difíciles y cadena tras los rayos (2026-12-18, T-0197)

- **Guardado tardío** (`electric_wizard.gd`): los rayos siguen cayendo a 1.0, 1.5 y 2.0 s
  desde el pick (`FIRST_BOLT_TIME`) pero la posición del jugador se guarda solo
  `strike_telegraph` 0.35 s antes de cada rayo (antes 1.0): el primer aro espera
  `FIRST_BOLT_TIME - warning` y los aros salen a 0.65, 1.15 y 1.65 s.
- **Cargas y cadena** (`chain_nodes.gd` + `electric_wizard.gd`): cada rayo que cae llama
  a `_on_strike_struck()` y deja una carga en su punto mediante `ChainNodes.setup_live()`
  y `add_charge()` (solo aro, chispas y núcleo, sin arcos). Al caer el tercero,
  `connect_chain()` enlaza las cargas con `play_chain()` y empieza el aviso normal
  (`chain_telegraph` 0.7 s); luego descarga spots y arcos con `chain_damage` 9. Cargas a
  menos de 12 px comparten punto. Sin F5.

## Auditoría visual de jefes: vacío y fuego (2027-01-02, T-0216 / T-0217)

- **Vacío, holy light** (`scripts/fx/spritefusion_holy_light.gd`, `SpriteFusionHolyLight`):
  reescrito sobre rejilla de 2 px y dither Bayer. Aviso: doble sello en el suelo con
  aros de borde oscuro, radios, anillo de cierre, rombo, columna guía punteada con
  bordes oscuros/núcleo claro y motas ascendentes. Golpe (0.45 s): haz de píxeles
  violeta con núcleo blanco, vetas y bordes irregulares, destello y anillo de choque,
  púas radiales, chispas y quemadura que se apaga. Mismos tiempos, callback y reserva
  de calidad baja (solo se dibuja el aviso).
- **Fuego, ola** (`scripts/enemies/flame_wave.gd`): aviso de carril quemado + sello +
  chevrones (0.55 s) y muro en dos capas `SpriteFusionFireFx` con brillo, rastro y
  chispas; 300 px/s, 18 de daño, un golpe, se salta.
- **Fuego, columnas** (`scripts/enemies/flame_pillars.gd`): sello completo + brasas +
  columna de calor (0.95 s), erupción de columnas en dos capas con anillo, chispas y
  quemadura (0.7 s); golpe por huella en `_process`, sin error de física al eruptar.
- **Fuego, orbes y charco** (`ember_orb.gd`, `ember_puddle.gd`): orbe con halo,
  estela y guía; el charco aterriza siempre en el suelo (`_ground_y_at`) y su sello
  es doble elipse con radios y chispas; parche de fuego 38 px @ 1.6.
- **Arena** (`dungeon_generator.gd`): `_spawn_arena_embers` con `show_heat = false`
  (fuera la línea punteada que flotaba sobre la arena); se quedan ascuas y chispas.
- Capturas antes/después en `docs/boss-audit/` y detalle en `docs/boss-fx-audit.md`;
  sin F5 manual de la pelea completa.

## Revisión de fuego: suelo, ola receta y jugador quemándose (2027-01-02, T-0225)

- **Ola** (`flame_wave.gd`): el aviso ya no dibuja bloques rectangulares; usa
  `SpriteFusionFire` como carril de fuego real sobre el suelo (caja de 4 px de alto) más
  un sello de inicio fino y brasas. El muro que avanza también es `SpriteFusionFire`
  siguiendo el nodo (`follow`), con `fire_size` 1.7, y se suelta al terminar para que se
  apague en el sitio. En calidad Baja queda una línea fina de ascuas con dither.
- **Columnas** (`flame_pillars.gd`): cada sprite se ancla por su borde inferior al suelo
  (antes el centro quedaba en `pos.y` y la mitad inferior se dibujaba bajo el muro).
- **Charco de brasas** (`ember_puddle.gd`): el parche de `SpriteFusionFire` pasa de una
  caja vertical de 38 px (que hacía flotar las llamas) a una banda plana de 4 px en el
  suelo; las lenguas suben desde la línea del suelo.
- **Jugador quemado** (`spritefusion_fire.gd`, `player.gd`): nuevo modo actor de la
  receta `fire.ts` (`play_on_actor`): lee la silueta del frame actual del jugador
  (`SpritePivot/AnimatedSprite2D`), pinta heat pixels sobre el cuerpo y lenguas, licks,
  chispas y humo desde la parte alta, con `lean` según la velocidad. `player.show_burn_fx(seconds)`
  lo reinicia al recibir un golpe de fuego que quite vida (`ember_orb`, `ember_puddle`,
  `flame_wave`, `flame_pillars`, `dark_fire_column`); es solo visual, sin daño extra.
- Capturas nuevas en `docs/boss-audit/desert_after_*.png` (incluye `desert_after_burn.png`);
  `tools/boss_shot.gd` toma la de quema al final del bioma Desert. Sin F5 manual.
