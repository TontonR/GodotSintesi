# T-0180 — Inventario: quitar la línea amarilla de stats

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/inventario-quitar-stats-amarillos`
- **Fecha:** 2026-12-16

## Problema

El panel derecho del inventario mostraba una línea amarilla de stats con textos sin
sentido (`Daño: +2 · Velocidad: +%g px/s · Salud máxima: +0 · Aguante máximo: +%g`):
`"prop" in item` daba por buenas propiedades heredadas a cero o con placeholders. La
descripción blanca ya indica el efecto.

## Cambios

- `scenes/inventory/inventory_screen.tscn`: fuera el `Label` `ItemStats`.
- `scenes/inventory/inventory_screen.gd`: fuera `_item_stats` y `_stats_text()`.
- `resources/ui/game_theme.tres`: fuera la variación `ItemStats`.
- `scripts/game_settings.gd`: fuera las claves `inv.stat_*` (ya no se usan).
- `docs/ui.md` y vault al día.

## Resultado

- El panel derecho muestra icono, nombre y descripción; sin línea amarilla.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
