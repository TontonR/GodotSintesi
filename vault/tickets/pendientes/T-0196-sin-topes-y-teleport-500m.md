# T-0196 · Quitar topes de dificultad y teleport a 500 m

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies / world / inventory / player |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0194 |

## Problema

La dificultad y la cantidad de enemigos tienen tope (×4 y ×3), así que el
crecimiento exponencial se frena. El consumible Teleport solo avanza 96 px.

## Plan

1. `EnemyBase.difficulty_for()` sin `DIFFICULTY_MAX`.
2. `WorldSpawns.enemy_count_multiplier()` sin `enemy_count_max_multiplier`.
3. `Teleport`: `distance` 8000 px (500 m); `Player.teleport_forward()` salta al
   suelo del destino y refresca los chunks.

## Criterios de aceptación

- [ ] La vida y el daño siguen creciendo sin tope con metros, días y noche.
- [ ] La cantidad de enemigos por chunk sigue creciendo sin tope con la distancia.
- [ ] Teleport desplaza 500 m hacia delante y aterriza sobre el suelo.
- [ ] Docs (`enemies`, `world`, `items`, `player`) y vault al día.

## Resultado

Pendiente de F5.
