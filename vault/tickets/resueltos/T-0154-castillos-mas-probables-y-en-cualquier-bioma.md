# T-0154 · Castillos un poco más probables y en cualquier bioma

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0130, T-0074 |

## Problema

Ruben pide subir un poco la frecuencia del castillo (la puerta del dungeon, `Test Tower` /
`scenes/structures/dungeon_entrance.tscn`) y que pueda aparecer en cualquier bioma.

Antes de este ticket: pradera y bosque rojo al 0.04 por chunk (≈1 cada 25 chunks, T-0130), y
nieve, cementerio y desierto **sin ninguna estructura** (`structure_kinds` vacío en sus `.tres`).

## Causa / contexto

La probabilidad es puramente de datos: `Biome.structure_kinds` + `structure_chances`
(`resources/world/biomes/*.tres`), una tirada independiente por chunk y tipo en
`WorldStructures.roll()` (`scripts/world/world_structures.gd`). `tower_test.tres` no filtra
biomas (`biomes` vacío = todos), así que bastaba con listarlo en los tres biomas que no lo
tenían. El resto de estructuras (ruina, tienda, tienda de campaña) no se añade: el encargo es
sólo el castillo.

## Plan

1. Pradera y bosque rojo: `Test Tower` 0.04 → 0.06.
2. Añadir `Test Tower` al 0.06 en cementerio, nieve y desierto, sin tocar sus demás listas.
3. Docs `world` y `biomes`; changelog, bitácora y `estado.md`.

## Criterios de aceptación

- [x] Los cinco biomas listan `Test Tower` al 0.06 y el `.tres` sigue cargando.
- [x] `docs/world.md` y `docs/biomes.md` con las probabilidades nuevas.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Hecho el 2026-12-04 por `buffy`.

- `resources/world/biomes/pradera.tres` y `bosque_rojo.tres`: `Test Tower` de 0.04 a 0.06
  (≈1 cada 17 chunks ≈ 68.000 px); ruina, tienda de campaña y puesto quedan igual.
- `resources/world/biomes/cementerio.tres`, `nieve.tres` y `desierto.tres`: `structure_kinds`
  con sólo `Test Tower` y `structure_chances` a 0.06. Son los tres biomas que no tenían
  ninguna estructura, así que ahora el castillo sale en todos.
- El tope sigue siendo el de siempre: `min_distance_tiles` 512 en `tower_test.tres` y el de
  cada bioma (cementerio 3072, desierto 2048, nieve 4096), así que en esos tres el primer
  castillo cae muy lejos del spawn.
- **Pendiente**: `tools/golden/*.json` (baseline de `tools/world_golden_test.gd`) cambia con
  cualquier ajuste del mundo. Reescribir con `--write` la próxima vez que se abra Godot; no se
  ha ejecutado nada en esta tarea.
- Sin F5: no se ha abierto el juego para ver un castillo en cada bioma.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
