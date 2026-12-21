# T-0211 · Añadir agarres nuevos tipo God of War

| Campo | Valor |
|---|---|
| Estado | `hecho` (sin F5) |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `repo819-eng` (Renzo) |
| Sistema | enemies / player / ui |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-21 |
| Relacionado | PR #19 (agarres) |

## Problema

Los agarres solo existían para orco, esqueleto, vikingo y slime, y había que hacerlos
aleatorios: que el primer ataque no sea siempre un agarre. Además, Renzo pidió poder andar
despacio con el escudo viendo las piernas moverse. Los remates con Q se probaron y se dejaron
aparte en la rama `feat/finishers`.

## Plan

1. `EnemyGrab.try_start()`: el primer ataque nunca es agarre y nunca dos seguidos.
2. Prompts nuevos `REACT` (lobo) y `PULL` (sapo); `SEQUENCE` de 6 teclas para jefes.
3. Agarres en `scripts/enemies/grabs/`: `werewolf_pin_grab`, `toad_tongue_grab`, `wizard_grip_grab`.
4. Look tipo God of War en los prompts (`CinematicBars`, botones redondos, viñeta).
5. Andar con escudo: `guard_walk_scale` y la animación `defend_walk`.

## Criterios de aceptación

- [x] `tools/grab_probe.gd` pasa (escape y fallo de los 7 agarres, aleatoriedad).
- [ ] F5: los agarres nuevos y el andar con escudo se ven bien en el juego.
- [x] `docs/enemies.md` actualizado.
