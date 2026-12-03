# T-0120 · Tienda más pequeña y arbusto de amortiguación en el spawn

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-03 |
| Relacionado | T-0078, T-0099, T-0118, T-0119 |

## Problema

La tienda ambulante (`shop_test.tres`) ocupa 6 tiles (96 px) y se ve grande frente al
resto del mundo. Además, la caída inicial (`FallIntro`, 260 px) aterriza en el spawn sin
nada que la justifique visualmente.

## Causa / contexto

`shop_test.tres` dibuja `merchant_stall.png` (96×96) a `size_tiles = 6`, es decir, a su
tamaño nativo. El spawn real es `safe_start_tiles * 16 + 8` (x = 808 en `game.tscn`) y el
generador no coloca decoración fija ahí: solo decor aleatorio que puede no caer en el tile.

## Plan

1. Bajar `shop_test.tres` a `size_tiles = 4` (64 px, ×0.667) manteniendo `pixel_size` 96.
2. Añadir a `WorldDecor` el arbusto fijo de spawn: `bush_1`, ×2.6, `z_index` −1 y tinte
   del bioma, añadido después de `outside_structures()` en el chunk 0.
3. Despejar 4 tiles de decor aleatorio alrededor del spawn y saltar las estructuras cuyo
   span llegue al tile del spawn.
4. Actualizar `docs/shop.md`, `docs/world.md` y `docs/decor.md`, más roadmap/estado/bitácora.

## Criterios de aceptación

- [ ] La tienda se dibuja a 64 px (4 tiles) y sigue apoyada en el suelo.
- [ ] En el chunk 0 siempre hay un arbusto grande justo debajo del spawn.
- [ ] El jugador se dibuja delante del arbusto y la caída lo atraviesa (sin colisión).
- [ ] `docs/shop.md`, `docs/world.md` y `docs/decor.md` actualizados.
- [ ] F5 pendiente de Ruben.

## Resultado

Implementado el 2026-12-03: `shop_test.tres` pasa de 6 a 4 tiles (96 → 64 px) sin tocar
`merchant.tscn` ni `merchant.gd`. `WorldDecor.with_spawn_cushion()` añade un `bush_1` ×2.6
en `safe_start_tiles`, con tinte `biome.decor_colors[0]` y `z_index` −1; borra el decor
aleatorio a menos de 4 tiles. `WorldStructures.roll()` descarta estructuras que lleguen al
spawn ±4, y `WorldChunkBuilder` llama al arbusto después de `outside_structures()`.
`WorldDecor.spawn()` acepta `scale`/`z_index` por entrada. Verificación estática de rutas y
`git diff --check`; F5 pendiente.
