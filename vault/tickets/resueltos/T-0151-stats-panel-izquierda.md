# T-0151 · Devolver el panel de stats a la izquierda

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | player / ui |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0133, T-0143 |

## Problema

Ruben quiere de vuelta el panel de stats que antes se veía a la izquierda del HUD
(Damage, Atk. speed, Crit. damage, Crit. chance, Speed, Luck). Desde T-0133
(2026-12-03) `Player.show_stats_panel` viene en `false` y el panel no se construye.

## Causa / contexto

- `scripts/player.gd:98` exporta `show_stats_panel = false`; `_ensure_stats_ui()`
  sale en la primera línea cuando está apagado.
- El panel existe desde 2026-11-05 y se coloca en (5, 82), debajo de la línea de
  monedas, con `modulate` alpha 0.6. T-0143 ya lo pasó a las variaciones `HudStats`
  del tema único, así que solo falta encenderlo.

## Plan

1. Poner `show_stats_panel` en `true` por defecto.
2. Actualizar `docs/ui.md` y `docs/player.md`.

## Criterios de aceptación

- [x] El panel aparece a la izquierda al empezar una partida, sin tocar ajustes.
- [x] `docs/ui.md` y `docs/player.md` al día.
- [x] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

- `scripts/player.gd`: `show_stats_panel` vuelve a `true` por defecto, con el
  comentario actualizado. El panel se sigue creando en (5, 82), debajo de las
  monedas, translúcido (alpha 0.6) y con `HudStats`.
- Docs `ui` y `player` corregidos: ya no dicen "off by default".
- Comprobado con el HUD real de `tools/ui_shot.gd` a 768×432 (`docs/ui-hud.png`):
  las seis filas se ven a la izquierda sin tapar monedas ni medidores.
- Falta el F5 de Ruben.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
