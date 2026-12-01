# T-0111 · Atlas del desierto a la rejilla del juego

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `asset` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-11-27 |
| Actualizado | 2026-12-01 |
| Relacionado | T-0090 (atlas del castillo) |

## Petición

> Añade el tileset '/home/usuari-tarda/Baixades/tileset dessert.png', adapta su textura para
> que este in game bien con sus resoluciones adecuadas, puedes editar el fichero pero jamás el
> original.

## Causa / contexto

El PNG original mide 1398 × 705 y trae cada pieza a ~290 px (unas 9× la escala del juego, con
bordes suavizados), en una rejilla de 4 columnas × 2 filas:

| Columna | Pieza | Tamaño original | Tiles |
|---|---|---|---|
| 1 | marco hueco | 290 × 289 | 3 × 3 |
| 2 | marco con repisa | 290 × 289 | 3 × 3 |
| 3 | medio marco | 290 × 290 | 3 × 3 |
| 4 | cruz | 293 × 289 | 3 × 3 |
| 5 | barra vertical | 98 × 289 | 1 × 3 |

La fila 2 no es un duplicado exacto: cambia el sombreado, así que se conservan las dos.

## Plan

1. Copiar el PNG al proyecto y reescalar cada pieza a la rejilla de 32 px (LANCZOS, 0,33×),
   apoyada en el borde inferior de su celda. El original no se toca.
2. Importar con los ajustes del resto de atlas (sin mipmaps, sin compresión, `fix_alpha_border`).
3. `docs/world.md`.

## Criterios de aceptación

- [x] El fichero de `~/Baixades` sigue intacto.
- [x] Atlas final en `assets/map/structures/dessert_tiles.png`, 416 × 192, rejilla de 32 px.
- [x] Las 10 piezas conservan su forma y apoyan en el borde inferior de su celda.
- [x] `.import` generado y textura cargada en headless (416 × 192).
- [x] Pixel-art limpio: alfa binario y paleta de 22 tonos, misma rejilla de 32 px.
- [ ] Decidir dónde se usa (estructura del desierto, variante del castillo o prop suelto).

## Resultado

Hecho el 2026-11-27 por `buffy`. `assets/map/structures/dessert_tiles.png` (416 × 192, 13 × 6
tiles de 32) + su `.import`. El atlas del castillo y el `merchant_stall.png` (96 px) confirman
que 32 px es la unidad de estructura del proyecto; el `merchant_stall.png` de 96 px es
justamente una pieza de este tamaño.

Verificado con `godot --headless --import` (sin cambios colaterales en escenas) y un probe
desechable que cargó la textura e imprimió `size=(416.0, 192.0)`.

**Sin conectar**: nada la referencia todavía. Falta elegir destino (ver el criterio abierto).

### 2026-12-01 · paso a pixel-art

El PNG seguía viéndose a medio borroso: el reescalado LANCZOS dejó 14 175 colores opacos y
11 836 píxeles semitransparentes en 416 × 192. Se ha vuelto a cuantizar **sin reescalar**
(no se toca la geometría ya validada): alfa con corte en 128 (cero antialias) y paleta de
**22 tonos** elegida por frecuencia con distancia Manhattan mínima de 13 y mapeo al tono más
cercano, sin tramado. Resultado: mismos 416 × 192 (13 × 6 tiles de 32), los mismos 62 547
píxeles opacos y cada pieza todavía pegada al borde inferior de su celda; filtro del proyecto
en nearest (`default_texture_filter=0`), así que en pantalla no se suaviza.

Original de `~/Baixades` intacto; la versión suave anterior se recupera de `d42df1e`.

### 2026-12-01 · resolución de terreno (16 px)

Ruben aclara que **no son estructuras**: reemplazarán los tiles de césped/tierra del bioma del
desierto. El suelo se pinta a **16 px** (`TILE_SIZE = 16`; `ground_tile.png` 48 × 64 = 3 × 4
tiles de 16 y `grass_tile_gray.png` 48 × 32 = 3 × 2), así que las celdas de 32 px son el doble
de lo necesario para ese trabajo.

Nuevo `assets/map/tile/desert_ground_tiles.png`: **208 × 96** (13 × 6 celdas de 16), piezas de
48 × 48 (3 × 3 tiles) y barra de 16 × 48, alfa binario y **9 tonos planos**. Cada bloque de
2 × 2 se reduce a su tono **dominante** (opaco con 2 de los 4 píxeles; los empates van al más
cercano a la media) y después la paleta se colapsa a tonos separados ≥ 45, con dos pasadas de
despeckle. El primer intento promediaba los 2 × 2 y Ruben lo vio "medio borroso": la media
inventa tonos intermedios y, a 16 px, la veta de piedra del original queda en ruido de un
píxel. Con 9 tonos planos encaja con `ground_tile.png` (11 tonos) y `grass_tile_gray.png` (6).

El de 32 px se queda como está en `assets/map/structures/dessert_tiles.png`, que a Ruben le
gusta. Siguiente paso: decidir cuál de los dos entra en el `TileSet` del desierto.
