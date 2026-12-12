# T-0113 · Bioma del desierto con suelo propio y cielo por bioma

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-01 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0111 |

## Petición

> haz el tilemap para el desierto y crea el bioma. El desierto a diferencia de los demás, no
> tendrá un césped que cambie de color, pero ponle un color para intentar conectarlo, ponle un
> color igualmente para la transición, que el color del cielo al estar dentro cambie (una
> propiedad global nueva de biomas, si eso puedes cambiar un poco los anteriores). Las montañas
> de fondo ya le pongo yo luego los colores.

## Causa / contexto

- El suelo se pinta en `scripts/world/chunk.gd` con un único `TileSet` (`solid_tile_set`) y un
  atlas de 3 columnas por borde (izq./centro/der.) × 2 filas usadas como superficie/relleno.
  No había forma de que un bioma pintara otro atlas ni otras filas.
- El cielo lo llevaba solo `DayNightCycle` con un `day_color` fijo, así que el bioma no podía
  cambiar el color del cielo al entrar.
- La lámina del desierto no sirve tal cual como autotile: en su rejilla de 16 px la **fila 0**
  (repisa dorada) y la **fila 2** (base de roca) son las únicas sólidas de lado a lado; la
  fila 1 lleva el hueco del marco.

## Plan

1. `Biome`: `sky_color`, `ground_tile_set`, `ground_surface_row`, `ground_fill_row`, `has_grass`.
2. `WorldChunk.paint()`: filas de superficie/relleno por parámetro.
3. `WorldGenerator`: pasar la configuración del bioma del chunk y añadir
   `sky_color_at_world_x()` con el canal `"sky"` en la mezcla.
4. `DayNightCycle`: usar el cielo del bioma como color de día.
5. TileSet del desierto + `.tres` del bioma y registro en `WorldGenerator.biomes`.
6. `docs/biomes.md`.

## Criterios de aceptación

- [x] El desierto pinta la lámina de 16 px sin césped gris encima.
- [x] La colisión del suelo es la misma de siempre (polígonos copiados).
- [x] El cielo cambia al entrar en el desierto y se mezcla en la transición; la noche se sigue
      aplicando encima.
- [x] Los tres biomas anteriores conservan su cielo actual.
- [x] F5: ver el desierto en partida (aparición, relieve, decoración y enemigos).
- [ ] Colores de las montañas de fondo del desierto (los pone Ruben).
- [x] `docs/biomes.md` actualizado.

## Resultado

Hecho el 2026-12-01 por `buffy`.

- `scripts/world/biome.gd`: `sky_color`, `ground_tile_set`, `ground_surface_row`,
  `ground_fill_row`, `has_grass`.
- `scripts/world/chunk.gd`: `paint()` acepta `surface_row`/`fill_row` (por defecto 0/1).
- `scripts/world_generator.gd`: `_load_chunk()` lee la configuración de `_biome_for_chunk()`,
  nuevo `sky_color_at_world_x()` y canal `"sky"` en `_mixed_biome_color()`; el desierto entra en
  `biomes` como cuarto elemento.
- `scripts/world/day_night.gd`: `world_path` (`../map`) y `_biome_sky()` como color de día; si
  no hay mundo o biomas, sigue usando `day_color`.
- `resources/world/tilesets/desert_ground_tileset.tres`: 16 px, source 0, filas 0 y 2 con los
  polígonos de física del suelo actual.
- `resources/world/biomes/desierto.tres`: `has_grass = false`, `ground_fill_row = 2`,
  `grass_color = (1, 0.86, 0.62)` para la transición, `sky_color = (0.965, 0.827, 0.596)`,
  peso 0,25, desde el tile 2048, relieve ×0,8, esqueletos y arqueros.
- Los tres `.tres` anteriores no cambian: el valor por defecto de `sky_color` en el script es
  justo el azul de día que ya había, así que se quedan como estaban.

Comprobado: `--check-only` verde en los cuatro scripts; probe headless que carga el TileSet
(6 tiles) y el bioma (filas 0/2, `has_grass = false`) y pinta un chunk con la configuración del
desierto → 21 celdas, filas 0 y 2, 0 rects de césped. F5 pendiente.

### 2026-12-01 · líneas horizontales en el suelo

Ruben: el desierto tiene "líneas extrañas que lo separan horizontalmente". Causa: la fila 2 de
la lámina es la **base del marco**, así que al apilarla se repetía su borde inferior cada
16 px (línea dorada + punteado transparente) y además metía huecos en el terreno.

Arreglo en `assets/map/tile/desert_ground_tiles.png` (16 px), sin tocar código ni el TileSet:
la fila 2 pasa a ser relleno macizo hecho con el propio arte — izquierda con muro de ladrillo
+ cuerpo, centro cuerpo liso, derecha cuerpo + muro, con los huecos rellenados desde el píxel
opaco más cercano. Comprobado: 0 píxeles transparentes y 0 dorados en esa fila, y un montaje de
superficie + 3 filas de relleno sin líneas. La lámina de 32 px de `structures/` sigue intacta.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
