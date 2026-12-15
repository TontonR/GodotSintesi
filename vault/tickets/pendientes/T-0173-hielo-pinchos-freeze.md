# T-0173 — Hielo: pinchos que dañan, FX al suelo y freeze infinito por saltos

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Rama:** `fix/boss-hielo-pinchos-freeze`
- **Fecha:** 2026-12-15

## Objetivo

Corregir el F5 del boss de hielo sobre el port de T-0172:

1. Los pinchos se veían bien pero no hacían daño.
2. La nova y el caparazón de freeze aparecían flotando sobre el suelo.
3. El freeze debe durar para siempre hasta salir del hielo y romperse con
   2-5 saltos aleatorios.
4. El caparazón de freeze debe adaptarse al sprite del caballero en vez de ser
   un rectángulo.

## Cambios

- `scripts/enemies/ice_spikes.gd`: la prueba de daño usa el punto de pies del
  jugador (`_feet_offset`) en lugar de `global_position.y - 12` (el origen está
  ~27 px sobre el suelo y nunca entraba en la tolerancia anterior). Llamada al
  freeze sin duración.
- `scripts/enemies/ice_wizard.gd`: `_spawn_nova` centra la nova en
  `_ground_y_at(global_position.x)` (suelo) en vez de `_body_center()`.
- `scripts/player.gd`: `apply_freeze()` ya no tiene temporizador; el hielo dura
  hasta romperlo y cada congelación sortea 2-5 saltos (`FREEZE_JUMPS_MIN/MAX`).
  `_thaw()` avisa al VFX (`shatter()`) en vez de borrarlo de golpe.
- `scripts/player_freeze.gd`: la silueta del caparazón se genera muestreando el
  canal alfa del frame actual del `AnimatedSprite2D` en píxeles de mundo (con
  fallback al rectángulo de cuerpo); el VFX sigue al jugador con
  `follow_target()` y estalla al romperse.
- `scripts/fx/spritefusion_ice.gd`: `setup_freeze(..., mask)` acepta máscara de
  silueta opcional; `_shell()` y el tinte del cuerpo respetan la máscara y el
  borde inferior real; `_process` corrige el offset del `follow` en `ice`.
- `scripts/enemies/ice_nova.gd`, `scripts/enemies/frost_wave.gd`: usan
  `apply_freeze()` (salto aleatorio, sin tiempo).
- Docs: `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md`.

## Comprobación

`godot --headless --path . --check-only -s` limpio en los 7 scripts tocados.
Probe headless desechable con `scenes/player.tscn` real: silueta de freeze de
31×47 px (728 px de máscara) apoyada en los pies, 2 saltos sorteados y
estallido al romperla; pinchos con jugador de pie a 27 px sobre el suelo:
`hp 100 → 91` y `frozen=true`. Sin F5.

## Pendiente

F5 de Ruben en un castillo de nieve para validar el daño de los pinchos, la
nova en el suelo, el caparazón con forma de caballero y el freeze por saltos.
