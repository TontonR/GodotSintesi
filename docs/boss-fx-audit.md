# Boss FX audit (2026-12-15)

Scope: bosses only (`basic_wizard` + fire/ice/void/poison/electric variants and
their hazards). For each effect: whether it is a port of a Sprite Fusion recipe
(`assets/vfx/spritefusion/*.ts`) or custom code, and what changed on rework.

## Added recipes (MIT, in `assets/vfx/spritefusion/`)

- `ice.ts` — `SpriteFusionIce` (`scripts/fx/spritefusion_ice.gd`): `spikes`,
  `nova`, `crystals`, `freeze`.
- `fire.ts` — `SpriteFusionFire` (`scripts/fx/spritefusion_fire.gd`): burning
  box with tongues, licks, flames, embers and smoke; accepts a 9-tone ramp
  (`FIRE_RAMP`, `DARK_FIRE_RAMP`).
- `embers.ts` — `SpriteFusionEmbers` (`scripts/fx/spritefusion_embers.gd`):
  heat strip, sparks and cinders over an area, optional follow target.
- `movement.ts` — `SpriteFusionMovement` (`scripts/fx/spritefusion_movement.gd`):
  `dash` kind for the storm wizard's dash cast (T-0186); `blink` not ported.
- `fog.ts` — archived source only; no boss effect uses it.

## Now faithful Sprite Fusion ports

- Ice spikes (`ice_spikes.gd`) — `ice.ts` `spikes` (frost trail, staggered
  eruption, shard/mist break). Feet-based hit test and **damage only, no freeze**
  (T-0173/T-0195).
- Ice crystal clusters (`ice_crystal.gd`, T-0196) — `ice.ts` `crystals`
  (`shatter`) with a code-drawn icy rune telegraph. Eruption freezes, later
  contact damages only.
- Ice nova (`ice_nova.gd`) — `ice.ts` `nova` (core charge, release flare, ring
  bands, hoarfrost crust, dim back crystals). Unblockable hit untouched.
- Frost bursts on attack/phase break/death (`ice_wizard.gd`) — `ice.ts`
  `crystals` with `shatter` end.
- Player freeze (`player_freeze.gd`) — `ice.ts` `freeze` (faceted shell shaped
  like the knight's sprite frame silhouette, spires, cracks per jump, burst on
  the last of 2-5 random jumps; infinite until broken, T-0173).
- Ember aura (`fire_wizard.gd`) — `embers.ts` following the wizard.
- Ember bursts (attack/phase break/death, `fire_wizard.gd`) — `fire.ts` on a
  small box.
- Fire wall (`fire_wall.gd`, new in T-0173) — `fire.ts` on a 30 px front that
  follows the sweep; the drawn telegraph and a drawn fallback front stay on
  with the toggle off, because the hazard moves.
- Ember rain (`ember_rain.gd`, new in T-0173) — `fire.ts` per ground mark,
  with drawn rune/falling embers and a drawn fallback patch.
- Body fire (`fire_wizard.gd`, T-0173) — `fire.ts` licking the wizard's own
  outline (`follow`), stopped on death with the aura.
- Ember puddle (`ember_puddle.gd`) — `fire.ts` burning ground patch; telegraph
  rune kept in the same palette.
- Fire columns (`fire_columns.gd`, new in T-0185) — `fire.ts` per column slot
  (48×76 box, `fire_size` 1.5). The pulsing runes, the cool safe-gap ring and
  the drawn fallback columns are custom code and stay on with the toggle off,
  because the attack is unreadable without them.
- Arena embers (`dungeon_generator.gd::_spawn_arena_embers`, T-0185) —
  `embers.ts` over the floor of every fire/desert arena, `z_index -1`, density
  from `particle_scale()`.
- Knights dark fire (`basic_wizard.gd`) — `fire.ts` with `DARK_FIRE_RAMP`,
  following each summon.
- Void bursts (`void_wizard.gd`) — `fire.ts` with a violet ramp.
- Poison pool (`poison_puddle.gd`) — `poison.ts` `puddle` (`SpriteFusionPoison`).
- Poison spores (`poison_wizard.gd`) — `poison.ts` `aura` (`PoisonAura`).

## Already Sprite Fusion (unchanged)

- `dark_fire_column.gd` — Energy orb (`energy.ts`) + telegraph rune. Still the
  base wizard's `Cast.FIRE`; the fire wizard stopped casting it in T-0173 (the
  scene keeps `fire_column_scene`, it is just never picked).
- `wizard_bolt.gd` — Energy bolt + impact (`energy.ts`/`lightning.ts`).
- `wizard_black_hole.gd` — Black Hole (`black-hole.ts`).
- `lightning_strike.gd`, `electric_bolt.gd`, `chain_nodes.gd`, `electric_wizard`
  crackle and storm burst — `lightning.ts` (strike, arc, impact, crackle) and
  `energy.ts` (charge). The old `electric_beam.gd` was removed in T-0184. The
  electric wizard's persistent sky ceiling is `SpriteFusionLightning.play_storm_sky()`
  (Mode.CLOUD); its dash is `SpriteFusionMovement` (`movement.ts`, T-0186).

## Still NOT a Sprite Fusion recipe (reported)

- `summon_portal.gd` — custom tear/rim/sparks; no recipe covers a gateway.
- `ember_orb.gd` — custom pixel orb (palette now from `fire.ts`); `fire.ts`
  has no projectile. Out of the fire wizard's rotation since T-0173 (the scene
  still sets `projectile`, it is just never shot).
- `poison_orb.gd` — custom pixel orb (poison palette) plus green trajectory
  line; `poison.ts` has no projectile.
- `frost_orb.gd` (T-0198) — custom pixel orb (blue recolor of `poison_orb`'s
  glowing orb) plus blue particle trail and trajectory line; `ice.ts` has no
  projectile.
- `poison_cloud.gd` — custom gas lobes for the small orb burst; the big orb's
  6 s cloud uses `SpriteFusionPoison.play_cloud()` (the recipe's `cloud` kind)
  and hides the lobes with `draw_gas = false`. `PoisonBurst` (expanding ring
  plus Sprite Fusion recipe bubbles) plays on every orb landing.

## Notes

- All reworked kits keep their gameplay contracts: damage, timings, parry,
  `elemental_vfx_enabled` / `poison_vfx_enabled` toggles and saves untouched.
- **Flame sizes were raised across the fire kit in T-0185** (aura 68×86,
  body fire 42×64 @1.15, wall `fire_size` 1.7 on the same 30 px hitbox, rain
  and puddle patches 32 px tall @1.5): only recipe boxes and `fire_size`
  changed, so no hitbox, damage or timing moved.
- FX nodes live in world space (parent of the wizard) so the root ×2 scale
  never doubles pixels; the recipe light buffer is skipped like in the poison
  and blood ports.
- Verified with `--check-only` on every touched script and a headless smoke
  probe that instantiated and stepped all four ice kinds, fire (normal, dark
  follow) and embers. No F5 yet.
- T-0185 (2026-12-18) was checked by reading every touched file back instead:
  the `--check-only` pass was not run again (AGENTS: no Godot commands unless
  explicitly requested). Still no F5.

## Visual audit: void & fire vs ice/electric/poison (2027-01-02, T-0216 / T-0217)

Method: `tools/boss_shot.gd` entered real arenas with `debug_enter_top_floor`,
freezed player/boss and captured each attack at several timestamps (`Desert`,
`Cemetery`, `Snow`, `Red Forest`, `Meadow`). Selected frames are in
[`docs/boss-audit/`](boss-audit/README.md); screenshots are 960×540 for size.

### Quality bar (ice / electric / poison)

- Ice nova/crystal/spikes: readable floor marks or sparkles, layered pixel art,
  shard bursts, ground ring; electric strike: ceiling, sky beam, impact star,
  ground ring, sparks; poison puddle/orb: big gas cloud, seal + bubbles.
- Common bar: **clear telegraph** before every hazard, **pixel-art body** with
  dithering/ramp, **impact on the floor** (ring/flash/sparks), and no physics
  warnings in the console.

### Fire boss — findings before

- Wave (`desert_before_wave_1.png`): ~48×36 flame sprite, no telegraph at all,
  leaves the boss already at the player, no floor glow or trail.
- Pillars (`desert_before_pillars_1.png`): warning is a 36×4 polygon barely
  visible on sandstone; at 0.65 s no warning can be seen. Eruption columns are
  identical; tween callback flips `CollisionShape2D.disabled` during physics
  flush (`Can't change this state while flushing queries`, 2× per cast).
- Orbs (`desert_before_orbs_3.png`): tiny orb without halo/trail; puddle is
  placed at the orb's hit height, so a hit in mid-air leaves the coals floating
  at chest height and the telegraph nearly invisible.
- Phase-break/attack burst had only loose sparks; arena embers drew a dithered
  `heat` strip ~22 px above the floor that read as a dashed orange line across
  the whole sandstone (seen in the first desert base captures).

### Fire boss — changes (T-0217)

- `flame_wave.gd` (new): 0.55 s telegraph = charred lane + ember ticks + start
  seal + dark-backed chevrons; sweep = two `SpriteFusionFireFx` layers, floor
  glow, scorch trail and sparks at 300 px/s; jump still clears it, one hit.
- `flame_pillars.gd` (new): 0.95 s seal telegraph (double ring, spokes, closing
  ring, diamond, embers, dithered heat column); eruption = double-layer tall
  columns, ground flash/ring, sparks, shake, scorch. Footprint hit in
  `_process`, so no Area2D flush error; no tween touching collision.
  (`desert_after_pillars_1.png`, `desert_after_pillars_3.png`.)
- `ember_orb.gd`: 13-row fire body + halo + ember trail + dotted aim guide;
  `land()` snaps the puddle to `_ground_y_at` (floor) and defers the landing
  from `body_entered` (removes the monitoring flush error).
- `ember_puddle.gd`: stronger double-ellipse seal with spokes, closing ring
  and rising embers; coals patch 38 px tall @ 1.6 + ignition puff.
- `fire_wizard.gd`: uses the new hazards; constant `_spawn_ember_burst` adds a
  short `SpriteFusionFire` patch; burst visuals stay on existing particle FX.
- `dungeon_generator.gd`: arena embers `show_heat=false` (sparks/cinders kept).
- Balance kept: orb 14, wave 18, pillar 22, cooldown/offsets unchanged.

### Void boss — findings before

- Holy light telegraph (`cemetery_before_holy_0.png`): a faint vertical line
  and tiny ellipse, nearly invisible on the bright sky; strike
  (`cemetery_before_holy_2.png`) = three flat translucent rectangles, no
  dither/pixel body, no ground impact ring or sparks. Clearly below the storm
  strike/ice nova bar.
- Black hole (`cemetery_hole_1.png`): strong pixel swirl; cosmetic flaw: its
  soft glow circles bleed as large flat violet discs below the floor line.
- Summon portals + ghosts and bolt fan were already readable; bolt fan is the
  simple base filler (same as base wizard).

### Void boss — changes (T-0216)

- `spritefusion_holy_light.gd` rewritten on a 2 px grid with Bayer dither:
  telegraph = double floor seal with dark under-rings, spokes, closing ticks,
  diamond, dithered guide column with dark edges/bright core and rising motes;
  strike = violet pixel beam (bright core, scrolling streaks, irregular edges,
  aura cells), ground flash, expanding shock ring, radial spikes, rising sparks,
  fading scorch. Callback timing and low-quality fallback are unchanged.
- Known gap not touched here: the black hole glow bleed lives in
  `wizard_black_hole.gd`, which has uncommitted WIP in the main worktree; left
  for its owner to avoid clobbering that work.

### Verification

- Godot 4.7.2 runs on `tools/boss_shot.gd` for all five biomes; after-shots for
  Desert (`firefinal_*`) and Cemetery (`voidv_*`) reviewed frame by frame; no
  script errors left in the logs (the wave/orb monitoring flush error is gone).
- No F5 manual fight yet; timing/damage logic was kept from the previous kits
  except where noted above.
