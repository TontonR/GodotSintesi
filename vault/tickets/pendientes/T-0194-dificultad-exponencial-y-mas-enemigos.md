# T-0194 · Dificultad exponencial y más enemigos al subir

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies / world |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0128, T-0193 |

## Problema

La dificultad lineal casi no se nota. Además, la cantidad de enemigos por chunk
solo dependía de la distancia y no del nivel de dificultad.

## Plan

1. `EnemyBase.difficulty_for()`: crecimiento compuesto `1.06^(km) × 1.25^días × 1.15 noche`, tope 4×.
2. `WorldSpawns.enemy_count_multiplier()`: multiplica el ramp por la parte de distancia de la dificultad, con tope total ×3 (`enemy_count_max_multiplier`).

## Criterios de aceptación

- [ ] La vida y el daño crecen de forma compuesta con metros, días y noche.
- [ ] Los chunks lejanos traen más enemigos (hasta ×3 respecto a la base).
- [ ] `docs/enemies.md` y `docs/world.md` actualizados.

## Resultado

Pendiente de F5.
