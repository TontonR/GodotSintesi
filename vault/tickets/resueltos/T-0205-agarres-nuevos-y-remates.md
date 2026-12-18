# T-0205 · Añadir agarres nuevos y remates tipo God of War

| Campo | Valor |
|---|---|
| Estado | `hecho` (sin F5) |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `repo819-eng` (Renzo) |
| Sistema | enemies / player / ui |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | PR #19 (agarres) |

## Problema

Los agarres solo existían para orco, esqueleto, vikingo y slime, y había que hacerlos
aleatorios: que el primer ataque no sea siempre un agarre. Faltaban los remates.

## Plan

1. `EnemyGrab.try_start()`: el primer ataque nunca es agarre y nunca dos seguidos.
2. Prompts nuevos `REACT` (lobo) y `PULL` (sapo); `SEQUENCE` de 6 teclas para jefes.
3. Agarres en `scripts/enemies/grabs/`: `werewolf_pin_grab`, `toad_tongue_grab`, `wizard_grip_grab`.
4. `PlayerFinisher` (Q) + `can_be_finished()` / `finish_off()` en `EnemyBase`.

## Criterios de aceptación

- [x] `tools/grab_probe.gd` pasa (escape y fallo de los 7 agarres, aleatoriedad, remates).
- [ ] F5: los agarres nuevos y el remate se ven bien en el juego.
- [x] `docs/enemies.md` actualizado.
