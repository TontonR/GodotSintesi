# T-0195 — Hielo: fuera proyectil, pinchos sin freeze y salto congelado al 5 %

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `opencode` |
| Sistema | enemies / player |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0164, T-0172, T-0173 |

## Problema

Ajustes del *Wizard of the Frost* tras probarlo:

1. A veces lanza una onda de escarcha (`frost_wave.tscn` como `projectile`); sobra.
2. Congelado, el jugador conserva toda la fuerza de salto y puede atacar con normalidad.
3. Los pinchos de hielo también congelan, y deben dañar sin congelar.
4. Solo la nova (explosión) debe congelar al jugador si su radio lo alcanza.

## Plan

1. Quitar `projectile`/`Cast.BURST` de `ice_wizard` y borrar `frost_wave.gd/.tscn/.uid`.
2. `ice_spikes.gd`: quitar `apply_freeze()`; mantener daño y comprobación por pies.
3. `player.gd`: `_frozen` bloquea `_try_attack()` y reduce la velocidad de salto un 95 %
   (`FREEZE_JUMP_FACTOR = 0.05`); el freeze sigue rompiéndose con 2-5 saltos.
4. `BowPassive.gd`: no dispara mientras `is_frozen_now()` es true.
5. `ice_nova.gd`: mantiene `apply_freeze()` al alcanzar el radio de la explosión.

## Criterios de aceptación

- [ ] El mago de hielo no lanza proyectiles; solo pinchos, nova y repel.
- [ ] Los pinchos dañan pero no congelan.
- [ ] Congelado no se puede atacar (melee ni arco) y el salto es un 5 % del normal.
- [ ] El freeze se quita al romper el bloque con 2-5 saltos.
- [ ] La nova congela al jugador alcanzado por su radio.
- [ ] `docs/enemies.md`, `docs/player.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y vault al día.

## Resultado

Implementado en `fix/boss-hielo-ajustes`. Sin F5 ni comandos de Godot.
