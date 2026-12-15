# T-0168 · Arena del castillo: quitar el tejado, base oscura en los laterales y muros de puerta hasta el borde

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `opencode-jorge` |
| Sistema | world |
| Creado | 2026-12-11 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0102, T-0150 |

## Problema

En la arena del último piso del castillo (captura de Ruben, 768×432):

1. Los laterales (los bloques de piedra a ambos lados de la sala) siguen de ladrillo hasta el fondo, mientras el suelo de la arena termina con su base oscura (`SOLID_FILL`). Quedan dos criterios distintos en la misma línea.
2. La sala tiene tejado (la fila de marco del techo), aunque es una arena al aire libre.
3. Los bloques de fondo de las dos puertas son parches de 5×6 que flotan en el cielo: no llegan a los laterales.

## Causa / contexto

- `CastlePainter._paint_flanks()` pinta todo el lateral con `STONE_BODY` (41).
- `CastlePainter._paint_solid_grid()` añade siempre la fila `top_row` al marco, también en la arena (`arena = true`).
- `CastlePainter._paint_door_bricks()` pinta `cell.x ± 2`, sin mirar la pared lateral.

## Plan

1. Laterales: ladrillo (`STONE_BODY`) hasta la fila del suelo (`blocks[0].rect.position.y`), `SOLID_FILL` (25) por debajo, para que la base oscura del suelo siga por los dos lados.
2. Arena sin tejado: en `_paint_solid_grid()` no añadir la fila `top_row` cuando `layout["arena"]`.
3. Muros de puerta: el parche de la entrada llega hasta la columna 0 y el de la salida hasta `width - 1`.
4. `build_plain()` incluye `SOLID_FILL` (la capa `Back` necesita el tile oscuro).

## Criterios de aceptación

- [x] En F5, los dos laterales de la arena terminan con la misma base oscura que el suelo; no queda ladrillo por debajo de la línea del suelo.
- [x] La arena no tiene tejado: el cielo sigue por encima de las columnas laterales.
- [x] El fondo de la puerta izquierda toca la pared izquierda y el de la derecha la derecha.
- [x] `docs/dungeon.md` actualizado.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

- `scripts/structures/castle/castle_painter.gd`: `_paint_flanks()` usa `SOLID_FILL` bajo la superficie del suelo; `_paint_solid_grid()` omite el techo en la arena; `_paint_door_bricks()` extiende cada parche hasta su pared.
- `scripts/structures/castle/castle_tiles.gd`: `build_plain()` registra `SOLID_FILL`.
- Comprobado con `tools/arena_shot.gd` (probe temporal, borrado antes del commit) en el seed `4006017012`: capturas `/tmp/arena_center.png`, `/tmp/arena_bottom_left.png` y `/tmp/arena_bottom_right.png` a 1536×864. Falta el F5 de Ruben en el juego.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
