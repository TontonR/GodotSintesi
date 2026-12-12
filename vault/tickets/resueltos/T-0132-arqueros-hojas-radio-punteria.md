# T-0132 · Los arqueros levantan las hojas con el radio de puntería

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0096, T-0098, T-0125 |

## Problema

Ruben: los arqueros al disparar hacen cosas raras con los FX de hojas; las flechas
"hacen volar" las hojas sin tocarlas con solo pasar cerca. Se supone que se arregló en
su día y no.

## Causa / contexto

No es la flecha (`archer_projectile.gd` no toca ningún FX). Es `attack_rects()` de
`EnemyBase` (`scripts/enemies/enemy_base.gd`): mientras `_is_attacking` está activo
(1,1 s de animación de disparo) devuelve las formas que cuelgan de `attack_range` como
caja de impacto. En enemigos cuerpo a cuerpo ahí vive un rectángulo pequeño, pero en
los enemigos a distancia `attack_range` es solo el **radio de puntería**:

- Arquero (`scenes/enemies/archer.tscn`): `CircleShape2D` radio 180 dentro de un nodo
  escalado ×2 → 360 px de radio.
- `_collision_rect()` convierte un círculo en su caja envolvente → **720×720 px**.

`SpriteFusionAmbient._react_to_actors()` levanta todas las hojas dentro de cada
`attack_rects()` del enemigo que está atacando, así que cada disparo sacudía las hojas
en un cuadrado enorme. El fantasma (`ghost.tscn`, radio 218,9) tenía el mismo problema.

## Plan

1. `attack_rects()` devuelve una lista vacía si `ranged_enemy` (no hay caja melee).
2. Dejar el resto igual: el cuerpo a cuerpo conserva su rectángulo real y el empuje al
   caminar sigue usando `hurt_rect()`.
3. Comprobar arquero, fantasma y orco (rectángulo pequeño) con sonda headless.

## Criterios de aceptación

- [x] Un arquero disparando no levanta hojas fuera de su cuerpo.
- [x] El fantasma tampoco.
- [x] Los enemigos cuerpo a cuerpo siguen levantando hojas con su golpe.
- [x] F5: disparar un arquero junto a un árbol y ver que solo se mueven las hojas que
      toca el cuerpo.
- [x] `docs/fx.md` actualizado; changelog y estado al cerrar.

## Resultado

`EnemyBase.attack_rects()` sale antes con `ranged_enemy` (comentario T-0132). Sonda
headless: arquero `rects=0`, fantasma `rects=0`, orco `rects=1` (63×60). F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
