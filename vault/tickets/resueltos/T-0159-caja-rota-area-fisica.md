# T-0159 — Caja rota revienta el juego al soltar loot

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | — |

## Problema

Al romper una caja con el último golpe del boss delante, el juego caía con
`breakable_block.gd:152` (`_spawn_item()`): `Can't change this state while
flushing queries`. La caja añadía el pickup (un `Area2D`) con `add_child()`
desde `take_damage()`, que corre dentro del callback de física.

## Causa / contexto

Mismo fallo que ya se arregló en los drops de enemigos: crear un `Area2D`
mientras el servidor de física está vaciando consultas rompe. `EnemyBase` ya lo
hace en diferido; la caja se quedó atrás.

## Plan

1. Añadir el pickup con `add_child.call_deferred()` y posicionarlo con
   `set_deferred("global_position", ...)`.
2. Lo mismo con las monedas, que usaban el patrón antiguo.

## Criterios de aceptación

- [ ] Romper una caja durante un golpe ya no cae el juego.
- [ ] Las monedas y el objeto salen igual, por encima de la caja.

## Resultado

`scripts/world/breakable_block.gd`: `_drop_coins()` y `_spawn_item()` instancian,
marcan la posición en diferido y añaden el nodo con `call_deferred`, como
`EnemyBase`. La posición se calcula antes de añadir. Falta el F5 rompiendo
cajas con enemigos pegados.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
