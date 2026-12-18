# T-0190 - Efectos opcionales atados a la calidad gráfica (sin casillas propias)

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/cesped-bioma-rata-suelo`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0096 (VfxSettings), T-0101 (calidad gráfica), T-0145 (veneno), T-0147 (luciérnagas), T-0161 (eléctricos), T-0163/T-0164/T-0165 (jefes elementales)

## Objetivo

Ruben: los ajustes gráficos de efectos de veneno, luciérnagas de noche, efectos
eléctricos y efectos de jefes elementales no deben aparecer como casillas independientes;
se activan y desactivan todos a la vez con **Calidad gráfica** (Alta los dibuja, Baja
los oculta).

## Cambios

- `scripts/vfx_settings.gd`: fuera `poison_enabled`, `fireflies_enabled`,
  `lightning_enabled`, `elemental_enabled` y sus setters/claves `[vfx]`; quedan
  `leaves_enabled` y `enhanced_vfx_physics`.
- `scripts/fx.gd`: `_high_quality_fx()` (`GameSettings.quality == Quality.HIGH`) es lo
  que leen `poison_vfx_enabled()`, `lightning_vfx_enabled()` y `elemental_vfx_enabled()`.
- `scripts/world/fireflies.gd`: sólo se encienden en calidad alta (se consulta cada frame,
  así que el cambio en caliente las funde/oculta); el pool ya no depende de
  `particle_scale()`.
- `scripts/ui/settings_panel.gd` y `scenes/ui/settings_panel.tscn`: fuera las filas
  **Poison effects**, **Fireflies at night**, **Lightning effects** y **Elemental boss
  effects** con sus callbacks. Vídeo queda con Calidad gráfica, Partículas de hojas,
  Físicas VFX mejoradas y Herramientas de desarrollo.
- `scripts/game_settings.gd`: fuera las cuatro claves de traducción `settings.poison`,
  `settings.fireflies`, `settings.lightning` y `settings.elemental`.
- `tools/fireflies_shot.gd`: el sondeo alterna Calidad baja/alta en vez de la casilla
  eliminada.
- Docs: `docs/ui.md`, `docs/fx.md`, `docs/enemies.md` y vault.

## Resultado

- Calidad alta: los cuatro efectos se dibujan como antes. Calidad baja: ninguno se
  dibuja; el daño, los tiempos, los hit tests y los estados (veneno, freeze, etc.)
  siguen intactos.
- Las claves antiguas que sigan en `user://settings.cfg` se ignoran sin error.
- Sin F5 (no se ejecutó Godot en esta tarea). Pendiente: abrir Ajustes y ver que ya no
  están las cuatro casillas, y alternar Alta/Baja en partida con veneno, rayos, boss
  elemental y luciérnagas.
