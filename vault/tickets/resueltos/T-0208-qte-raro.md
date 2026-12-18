# T-0208 · QTE de agarre poco probable (15 %)

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Tipo:** `cambio`
- **Prioridad:** `media`
- **Sistema:** enemies
- **Rama:** `feat/qte-raro` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0201 (parry), T-0205 (dificultad lineal)

## Petición de Ruben (2026-12-18)

Que los enemigos activen el QTE de agarre pocas veces (aprox. 10-20 %).

## Cambio

- `scripts/enemies/orc.gd`: `grab_chance` 0.35 → **0.15**.
- `scripts/enemies/skeleton.gd`, `slime.gd`, `viking.gd`: `grab_chance` 0.3 → **0.15**.
- Sin tocar el flujo de `EnemyGrab` (aviso, presa, escape, finisher), el enfriamiento de
  8 s ni la inmunidad de 4 s del jugador. Documentado en `docs/enemies.md`.

## Resultado

15 % de probabilidad por oportunidad de ataque cuando el enfriamiento está listo; el
primer agarre sigue bloqueado 3.2 s. Sin F5.
