# T-0179 — Arena: laterales como muros sólidos con borde y base oscura

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/arena-laterales-muros`
- **Fecha:** 2026-12-16

## Problema

Los laterales de la arena (los flancos a ambos lados de la sala) eran masas rosas de
`STONE_BODY` en la capa `Back`, sin borde y cortadas a lo bruto arriba, como fondo pegado
fuera del marco. El ladrillo rosa de fondo solo debe ir alrededor de las puertas.

## Cambios

- `scripts/structures/castle/castle_painter.gd`: fuera `_paint_flanks()`; los flancos se
  añaden como celdas sólidas en `_paint_solid_grid()`. El autotile les da el borde del marco
  continuando la esquina por arriba y por el lateral exterior, cuerpo `SOLID_FILL` (25) y
  base totalmente oscura por debajo de la fila del suelo (`y > floor_top`).
  `_is_solid()` acepta los límites horizontales de los flancos y deja expuestos sus bordes
  exteriores al cielo; las plantas normales siguen con los laterales exteriores oscuros.
- `scripts/structures/castle/castle_layout.gd`: comentario de `build_arena()` al día.
- `scripts/structures/castle/castle_tiles.gd`: `build_plain()` ya no registra `SOLID_FILL`
  (solo se usa en `Walls`).
- `docs/dungeon.md` y vault al día.

## Resultado

- Los laterales son muros macizos del mismo tileset que el marco: borde naranja continuando
  la esquina y cuerpo/base oscuro.
- El ladrillo rosa (`STONE_BODY`) queda solo en los torreones de las puertas (y en el fondo
  de las plantas normales).
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
