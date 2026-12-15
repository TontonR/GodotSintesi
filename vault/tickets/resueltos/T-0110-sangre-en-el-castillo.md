# T-0110 · La sangre atraviesa el suelo del castillo

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | fx |
| Creado | 2026-11-27 |
| Actualizado | 2026-12-12 |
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

## Segunda vuelta (2026-12-01): la sangre atraviesa el muro

### Problema

La sangre del hall seguía saliendo fuera del marco: hebras/costras rojas justo a la derecha del
muro, flotando sobre el vacío morado.

### Causa

`_ground_y()` solo lanzaba el rayo **hacia abajo** desde la herida. Una gota con velocidad
horizontal cruza la columna del muro sin que nada la pare; en la columna de fuera (vacío) la capa
1 no responde y, como `WorldGenerator` está descargado, el respaldo era el borde inferior del
canvas (`_origin.y + 159`), a media altura. Ahí secaba la costra. En la propia columna del muro,
el rayo nace dentro del collider y el `rest_surface()` de arriba devuelve la cara superior del
muro, así que también podía manchar arriba.

### Plan

1. `_ground_y()` devuelve `NAN` cuando no hay superficie física y el mundo no responde.
2. `_step()` retira la gota sin dibujar cuando su columna no tiene superficie (vacío del
   castillo) o cuando queda más de 8 px (`BURIED_TOLERANCE`) por debajo de ella: interior de un
   muro, cara frontal del suelo o gota que asciende dentro de un sólido. La niebla usa el mismo
   corte.
3. Eliminar el respaldo del borde del canvas. La gota enterrada ≤ 8 px sigue manchando (no rompe
   T-0112).
4. `docs/fx.md`, `docs/dungeon.md` y changelog.

### Criterios de aceptación

- [x] La sangre ya no deja costras fuera del marco del hall ni sobre la cara superior del muro.
- [x] Una gota que sale por una columna sin suelo desaparece en vez de manchar el vacío.
- [x] La sangre sobre el suelo del hall y del mundo abierto no cambia.
- [x] `docs/fx.md` actualizado.
- [x] F5: matar un arquero junto al muro derecho de la sala y comprobar que no queda sangre en
  el vacío.

### Resultado

`scripts/fx/spritefusion_blood.gd`: `_ground_y()` cachea `NAN` sin superficie,
`_step()` descarta la gota por encima de `BURIED_TOLERANCE` (8 px) bajo la superficie, también
si asciende, y `_draw_mist()` aplica el mismo corte.

### Causa raíz (2026-12-01)

El corte de 8 px no bastaba: `GroundProbe.rest_surface()` devolvía el primer sólido **por debajo**
del punto aunque el punto (la altura de la herida, siempre la misma para toda columna) estuviera
dentro del muro. El rayo empezaba dentro de la loseta y saltaba a la siguiente, así que
`_cast_surface()` tomaba el suelo del piso de abajo como superficie del muro y la gota nunca
quedaba "enterrada". `rest_surface()` ahora comprueba `intersect_point` y sube 1 px a la vez
hasta salir del sólido, tomando la superficie justo encima. Probe del escalón (seed 12345): de
1592 muestras dibujadas dentro de sólidos y gotas 157 px al otro lado, a **0** (probe final: 2201
muestras, 0 dentro, 44 costras en el suelo).

La comprobación de punto interior va después de la de aterrizaje: una gota que cae puede estar
1–8 px dentro del suelo durante un frame y debe manchar; solo se retiran las que están dentro de
un sólido sin haber aterrizado (una cara cruzada de lado o yendo hacia arriba).

### Tileset y hitboxes (comprobado)

No hay `.tres`: `scripts/structures/castle/castle_tiles.gd` construye el `TileSet` en código. El
probe headless volcó las celdas pintadas y sus polígonos: cada tile sólido (25, 41 y bordes
18–30) tiene un cuadrado completo de 32×32 y las plataformas 11–14 son one-way de 10 px. No
falta ninguna hitbox. El morado es `SOLID_FILL = 25`, el fondo original del atlas: arte, no un
hueco. Detalle en `docs/dungeon.md`.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
