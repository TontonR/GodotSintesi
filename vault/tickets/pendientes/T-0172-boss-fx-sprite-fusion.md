# T-0172 — FX de bosses: portar recetas de Sprite Fusion que faltaban

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Rama:** `fix/boss-vacio-agujero-jorge`
- **Fecha:** 2026-12-15

## Objetivo

Auditar los FX de todos los bosses y rehacer los que no venían de una receta de
Sprite Fusion, manteniendo intactos todos los ataques originales (base y rama
de Jorge).

## Resultado

- Recetas nuevas en `assets/vfx/spritefusion/`: `ice.ts`, `fire.ts`,
  `embers.ts`, `fog.ts` (MIT) y tabla de `README.md` actualizada.
- Nodos de efecto nuevos: `scripts/fx/spritefusion_ice.gd` (`spikes`, `nova`,
  `crystals`, `freeze`), `scripts/fx/spritefusion_fire.gd` (llama sobre caja,
  rampa de 9 tonos, `DARK_FIRE_RAMP`) y `scripts/fx/spritefusion_embers.gd`.
- Kits conectados sin tocar daño, tiempos, parry ni toggles:
  - hielo: `ice_spikes.gd`, `ice_nova.gd`, `ice_wizard.gd` (ráfagas),
    `player_freeze.gd`;
  - fuego: `fire_wizard.gd` (aura `embers` + ráfagas `fire`), `ember_puddle.gd`
    (`fire`), `ember_orb.gd` (paleta `fire`);
  - caballeros: `basic_wizard.gd` `_dress_in_dark_fire` pasa a `fire` con
    `DARK_FIRE_RAMP`;
  - vacío: `void_wizard.gd` ráfagas con `fire` y rampa violeta;
  - veneno: `poison_puddle.gd` usa `SpriteFusionPoison` (`puddle`) y
    `poison_wizard.gd` usa `PoisonAura` (`aura`).
- Auditoría final y lista de FX que siguen sin receta en
  `docs/boss-fx-audit.md`. Resumen en `docs/fx.md`.

## Comprobación

`godot --headless --path . --check-only -s` limpio en todos los scripts
tocados y en los nuevos; probe headless desechable que instancia y avanza los
cuatro modos de hielo, fuego normal/oscuro con follow y embers: OK. Sin F5.

## Pendiente

F5 de Ruben para el visto bueno visual. FX que siguen sin receta propia:
`summon_portal.gd`, `frost_wave.gd`, `ember_orb.gd`, `poison_orb.gd` y
`poison_cloud.gd`.
