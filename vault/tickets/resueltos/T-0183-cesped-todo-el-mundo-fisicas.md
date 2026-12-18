# T-0183 — Césped animado en todo el mundo con físicas del jugador

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `feat/cesped-todo-mundo-fisicas`
- **Fecha:** 2026-12-16
- **Relacionado:** T-0182 (césped dentro de luciérnagas), T-0147 (luciérnagas)

## Objetivo

Ruben: sacar el césped animado de `Fireflies` a un nodo propio, que se vea en todo el
mundo (de día y de noche, en todos los biomas) y que reaccione al pasar el jugador.
`Fireflies` se queda sin el código, constantes y comentarios del césped.

## Cambios

- `scripts/world/swaying_grass.gd` (`SwayingGrass`, nuevo): mechones procedurales
  indexados por x del mundo (`GRASS`, `GRASS_SPACING` 1.6, 2–7 px + 4 px en el 15 %,
  mecido `noise(t * 0.7 + x * 0.04, 9) * 1.6 * u²`) apoyados en `ground_y_at()` y
  dibujados en `z_index` 0, detrás del jugador y las entidades. Visible en todo el
  sobremundo, día y noche; se oculta sólo con `is_unloaded()` (castillo/dungeon).
- Empuje del jugador: blades a menos de `PUSH_RADIUS` (22 px) y a la altura de sus
  pies (`PUSH_FEET_TOLERANCE` 24 px) se apartan con un resorte amortiguado
  (`PUSH_BEND` 10 px, `PUSH_SPRING` 140, `PUSH_DAMPING` 16), se aplastan hasta un
  40 % y vuelven al salir; más velocidad empuja más.
- `scripts/world/fireflies.gd`: fuera constantes (`GRASS*`, `TILE_SIZE`), `GrassLayer`,
  `_draw_grass()`, `_hash()` y `_noise()`; comentario actualizado.
- `scenes/game.tscn`: nodo `swaying_grass` con `35_grass`.
- `docs/fx.md` (sección propia de césped y sección de luciérnagas sin el césped) y
  `docs/world.md` al día; vault (ticket, changelog, bitácora, estado).

## Resultado

- Césped meciéndose en todo el mapa, de día y de noche, y apartándose al pasar el
  jugador; castillo y dungeon no lo muestran.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
