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
