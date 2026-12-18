# T-0189 - Rendimiento del mundo abierto: caché de conteos de bioma

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/cesped-bioma-rata-suelo`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0185 (tinte del césped), T-0188 (tinte del césped en esta rama)

## Objetivo

Ruben: el mundo abierto va a ~15 fps en una máquina potente y el castillo a 240 fps.
Medido en el juego real (ranura 0, bioma Nieve, sin F5 manual):

- `swaying_grass.gd::_draw()` costaba **36 ms/frame** de los 48 ms totales (20 fps).
- De esos 36 ms, **34 ms** eran `_biome_grass_tint()` -> `WorldBiomes.biome_color_at_tile()`
  -> `_biome_counts_at_tile()`, que recorre las 257 casillas de la ventana de transición
  (`chunk_width_tiles = 256`) en cada consulta; el césped lo pedía por cada tile visible
  (48 tiles) en cada frame: ~12.000 `biome_index_at_tile()` por frame.
- El dibujo de las briznas en sí costaba ~1,6 ms.

## Cambios

- `scripts/world/world_biomes.gd`: `_biome_counts_at_tile()` cachea el diccionario de
  conteos por `tile_x` en `_counts_cache` (tope 8192 entradas, luego se vacía). La suma
  de la ventana se hace una vez por bloque; el resultado solo cambia en la costura del
  bioma.

## Resultado

- Sonda con el juego cargado (ranura 0, Nieve, 60 frames): de **20 fps / 48 ms** a
  **~90 fps / 11 ms**; el césped pasa de ~36 ms a ~2,4 ms por frame.
- Coste restante medido al apagar capas una a una: partículas ambientales de nieve
  ~3 ms (114 -> 173 fps), filtro de pantalla ~0,4 ms, `day_night` ~0,4 ms, capas del
  mapa y chunks < 0,5 ms.
- `tools/perf_probe.gd` era temporal y no se commitea. Sin F5 manual.
- La rama `feat/cesped-bioma-ajustes-calidad` (T-0185) tiene el mismo tinte sin esta
  caché; al fusionarla hay que traer también este cambio de `world_biomes.gd`.
