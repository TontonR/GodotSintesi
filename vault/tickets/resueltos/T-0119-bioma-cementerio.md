# T-0119 · Añadir el bioma cementerio con fantasma y demonio

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world / enemies |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0113, T-0118 |

## Problema

`fantasma` y `demonio` existen como escena, script y tabla de loot, pero ningún bioma los
lista, así que son inalcanzables en una run normal. Falta además un bioma con identidad
propia morada/negra/gris que los justifique.

## Plan

1. Crear `resources/world/biomes/cementerio.tres` (`display_name = "Cemetery"`).
2. Tintes de vegetación morado/negro/gris: `grass_color`, `forest_color`,
   `vegetation_color`, `rock_color` y `decor_colors`; cielo morado oscuro y hojas moradas.
3. Listar `ghost.tscn`, `demon.tscn` y `skeleton.tscn` en `enemy_scenes` con
   `enemy_counts = [1, 1, 2]` (mismo orden).
4. Registrar el recurso en `WorldGenerator.biomes`.
5. Actualizar `docs/biomes.md`, `docs/enemies.md`, `docs/world.md` y `docs/loot.md`, más el
   vault (`enemies.md`, fichas de los cuatro enemigos y roadmap).

## Criterios de aceptación

- [ ] El cementerio aparece en runs normales a partir del tile 3072.
- [ ] Su vegetación y decoración se leen morado/negro/gris, sin nieve.
- [ ] Spawnean fantasma, demonio y dos esqueletos por chunk (antes del ramp ×0.5/×1.8).
- [ ] Fantasma y demonio dejan de estar marcados como inalcanzables en la documentación.
- [ ] `docs/biomes.md`, `docs/enemies.md`, `docs/world.md` y `docs/loot.md` actualizados.
- [x] F5 pendiente de Ruben.

## Resultado

Implementado el 2026-12-03 en `resources/world/biomes/cementerio.tres` y registrado en
`scripts/world_generator.gd`. El bioma usa `grass_color` `(0.45, 0.38, 0.52)`,
`forest_color` `(0.16, 0.13, 0.2)`, `vegetation_color` `(0.5, 0.38, 0.6)`,
`rock_color` `(0.6, 0.6, 0.66)`, cielo `(0.28, 0.25, 0.36)` y hojas moradas a densidad 0.35;
la decoración (`bush_1`, `bush_2`, `tree_dead`, `rock_1`, `rock_2`) toma tintes
morado/negro/gris. Spawn: 1 fantasma, 1 demonio y 2 esqueletos por chunk, peso 0.15,
desbloqueo en el tile 3072 y relieve ×0.9. No se tocó `EnemyBase` ni las escenas de los
enemigos: solo dejaron de estar fuera de todos los `enemy_scenes`. Queda F5 y el cierre.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
