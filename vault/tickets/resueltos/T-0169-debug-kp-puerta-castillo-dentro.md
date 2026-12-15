# T-0169 — `KP .` dentro de un castillo salta a la siguiente puerta

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `baja` |
| Dueño | `opencode-jorge` |
| Sistema | mundo / debug |
| Creado | 2026-12-15 |
| Actualizado | 2026-12-15 |
| Relacionado | T-0100, T-0134, T-0140 |

## Petición

> Haz que al pulsar `.` del kp dentro de un castillo, me lleve a la siguiente puerta directamente.

## Plan

1. `DungeonGenerator.next_door_x()`: X de la puerta de salida/escaleras (`exit`) del piso actual.
2. `DebugTools._teleport_to_castle()`: si hay castillo abierto, viaja a esa X con `_travel_to_x()`;
   fuera del castillo mantiene el salto a la siguiente puerta del mundo.

## Criterios de aceptación

- [x] Con `KP .` / `Ctrl+.` dentro del castillo el jugador aterriza sobre la puerta de escaleras del piso actual, sin usarla sola.
- [x] `docs/player.md` y `README.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Hecho el 2026-12-15 por `opencode-jorge`. `DungeonGenerator.next_door_x()` devuelve la X de
`_floor_pad("exit")` (NAN sin pads); `DebugTools._teleport_to_castle()` detecta el castillo
abierto por el grupo `dungeon` y reutiliza `_travel_to_x()`, que ya calculaba la altura con
`ground_y_at()`. No entra ni sube de piso: deja el cuerpo sobre la puerta para pulsar F.
Comprobado con `--headless --check-only` en ambos scripts; falta F5 de Ruben.
