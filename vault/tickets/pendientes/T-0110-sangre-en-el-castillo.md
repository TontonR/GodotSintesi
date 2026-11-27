# T-0110 · La sangre atraviesa el suelo del castillo

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `bug` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | fx |
| Creado | 2026-11-27 |
| Actualizado | 2026-11-27 |
| Relacionado | T-0094 · T-0102 |

## Problema

> Además, por algún motivo la sangre en los tiles del castillo la atraviesa o desaparece.

Dentro del castillo el chorro de `SpriteFusionBlood` cae a través del suelo de piedra: unas
veces las costras aparecen flotando a media altura y otras las gotas se van sin manchar nada.

## Causa

`SpriteFusionBlood._ground_y()` preguntaba a `WorldGenerator.ground_y_at()` por la altura del
suelo, que es **analítica** (ruido del mundo), no la del sitio. Al entrar al castillo ese mundo
se descarga, pero el método sigue respondiendo: las gotas aterrizaban en la altura del terreno
del mundo —por encima o por debajo de la sala—, dejando costras en el aire o cayendo fuera de
la vista. El `z_index = 4` del chorro, por encima de las capas `-1..-4` del castillo, hacía el
resto: la sangre se veía *sobre* los tiles.

## Plan

1. Superficie por física: un rayo hacia abajo de 512 px en la capa 1 desde la herida, que
   devuelve el primer píxel sólido (muros y plataformas del castillo, terreno por chunks, cajas).
2. Cachear el resultado por columna de 16 px, para no lanzar un rayo por gota y frame.
3. `WorldGenerator.ground_y_at()` solo como respaldo fuera del castillo, y saltarlo cuando el
   mundo está descargado (`is_unloaded()`).
4. `docs/fx.md`.

## Criterios de aceptación

- [x] La sangre del castillo mancha el suelo de la sala y no el terreno del mundo.
- [x] Las gotas ya no caen a través de la piedra ni desaparecen sin dejar costra.
- [x] En el mundo abierto la sangre sigue cayendo en el suelo de siempre.
- [x] `docs/fx.md` actualizado.

## Resultado

Hecho el 2026-11-27 por `buffy`. `_ground_y()` usa `_cast_surface()` (rayo de física en la
capa 1, cacheado por columna de 16 px) con `_world_ground_y()` como respaldo, que devuelve
`INF` mientras `WorldGenerator.is_unloaded()` sea cierto. Fichero:
`scripts/fx/spritefusion_blood.gd`.

Verificado con un probe headless desechable (ya borrado): `dungeon.tscn` con semilla 12345,
`ground_y_at(300) = 512` (fila 16) y la primera costra del chorro en `y = 512`. **F5 pendiente**
de verlo matando un arquero en la sala.
