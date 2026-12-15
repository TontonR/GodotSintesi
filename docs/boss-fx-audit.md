# Boss FX audit (2026-12-15)

Scope: bosses only (`basic_wizard` variants + their hazards). For each effect:
whether it is a port of a Sprite Fusion recipe (`assets/vfx/spritefusion/*.ts`)
or custom code, and what rework would be needed.

## Already Sprite Fusion

- `dark_fire_column.gd` — Energy orb (`energy.ts`) + telegraph rune.
- `wizard_bolt.gd` — Energy bolt + impact (`energy.ts`/`lightning.ts`).
- `wizard_black_hole.gd` — Black Hole (`black-hole.ts`).
- `electric_beam.gd` — Energy beam (`energy.ts`).
- `electric_bolt.gd` — Energy charge + lightning impact.
- `chain_nodes.gd` (impacts/chain) — `SpriteFusionLightning`.
- `electric_wizard` crackle aura — `SpriteFusionLightning.play_crackle`.
- `storm burst` (death) — `SpriteFusionLightning`.

## Custom (NOT Sprite Fusion) — candidates for rework

- `basic_wizard` summon portal (`summon_portal.tscn`/`.gd`) — custom tear + particles.
- Summoned knights dark fire — `CPUParticles2D` white-pixel trick.
- `fire_wizard` ember aura + ember burst — `CPUParticles2D`.
- `ember_orb.gd` / `ember_puddle.gd` — custom drawn orb + coals.
- `ice_wizard` frost burst — `CPUParticles2D`.
- `ice_spikes.gd` — custom facet crystals (ice.ts `spikes` exists).
- `frost_wave.gd` — custom crescent.
- `ice_nova.gd` — custom ring + crystals (ice.ts `nova` exists).
- `player_freeze.gd` — custom shell (ice.ts `freeze` exists).
- `void_wizard` void burst — `CPUParticles2D`.
- `poison_wizard` spores — `CPUParticles2D`.
- `poison_orb.gd` / `poison_puddle.gd` / `poison_cloud.gd` — custom
  (poison.ts provides `puddle`/`aura` recipes).

## Notes

- The original recipes for ice (`/tmp/ice.ts`: spikes/nova/crystals/shatter/freeze)
  and fog (`/tmp/fog.ts`) are available but not yet ported. Ice FX were already
  reworked once (facet crystals, nova ring) but are not faithful to the recipe.
- Rehacer means porting each custom effect to a code-drawn node matching the
  recipe (palette, timing, layers), keeping damage/timings intact and toggles.
- Recommended order: ice (recipes available) → fire → poison → void → portal.
