# T-0185 — Césped con color de bioma y VFX detallados solo en calidad alta

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `feat/cesped-bioma-ajustes-calidad`
- **Fecha:** 2026-12-17
- **Relacionado:** T-0183 (césped en todo el mundo), T-0145 (veneno), T-0147 (luciérnagas), T-0161/T-0184 (eléctrico), T-0163/T-0164/T-0165 (elementales)

## Objetivo

Ruben: que el color del césped animado se adapte al bioma y simplificar los ajustes
gráficos para que luciérnagas, efectos eléctricos, efectos de jefes elementales y de
veneno se activen con la calidad gráfica en Alta (sin casillas propias).

## Cambios

- `WorldGenerator.biome_color_at_world_x(x, channel="grass")`: consulta pública de la
  mezcla de `Biome.grass_color` (la misma que pinta el suelo).
- `swaying_grass.gd`: por tile, los cuatro tonos salen de
  `tint.darkened(1 - GRASS_SHADES[tone])` con `[0.16, 0.24, 0.34, 0.46]`; sin mundo
  (probes) quedan los verdes de la receta.
- `GameSettings.high_quality_vfx_enabled()`: verdadero solo con `Quality.HIGH`.
- `fx.gd` (`poison_vfx_enabled`, `lightning_vfx_enabled`, `elemental_vfx_enabled`) y
  `fireflies.gd` leen esa comprobación; el pool de luciérnagas es siempre completo.
- `vfx_settings.gd` solo guarda `leaves` y `enhanced_physics`; fuera los cuatro toggles
  y sus claves (`[vfx] poison/fireflies/lightning/elemental`).
- `settings_panel.gd/.tscn`: fuera las cuatro filas y handlers; quedan hojas, físicas y
  debug.
- `tools/fireflies_shot.gd`: la captura 02 baja la calidad en vez de apagar un toggle.
- Docs `fx.md`, `ui.md`, `enemies.md` actualizados.

## Resultado

Verificado con `git diff --check` y búsqueda de referencias huérfanas; sin F5 (regla del
repo). Rama pendiente de merge a `main`.
