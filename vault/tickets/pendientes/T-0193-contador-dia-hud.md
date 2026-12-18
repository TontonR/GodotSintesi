# T-0193 · Mostrar el día actual en el HUD

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | ui / world |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0128 |

## Problema

El jugador no ve en qué día va, aunque los días suben la dificultad de los enemigos
(+15 % por día completado).

## Plan

1. `DayNightCycle`: señal `day_changed(day)` y `current_day()` (1-based).
2. `Game`: label `UILayer/DayLabel` a la izquierda del contador de metros, con clave
   `hud.day` (EN/ES), refrescado con `day_changed` y `language_changed`.

## Criterios de aceptación

- [ ] Al empezar la partida se lee `DAY 1` / `DÍA 1` y sube a 2, 3… al cerrar cada ciclo.
- [ ] `docs/ui.md` y `docs/world.md` actualizados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Pendiente de F5.
