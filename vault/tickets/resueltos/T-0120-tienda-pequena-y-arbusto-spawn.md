# T-0120 · Tienda más pequeña y arbusto de amortiguación en el spawn

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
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
- [x] F5 pendiente de Ruben.

## Resultado

Implementado el 2026-12-03: `shop_test.tres` pasa de 6 a 4 tiles (96 → 64 px) sin tocar
`merchant.tscn` ni `merchant.gd`. `WorldDecor.with_spawn_cushion()` añade un `bush_1` ×2.6
en `safe_start_tiles`, con tinte `biome.decor_colors[0]` y `z_index` −1; borra el decor
aleatorio a menos de 4 tiles. `WorldStructures.roll()` descarta estructuras que lleguen al
spawn ±4, y `WorldChunkBuilder` llama al arbusto después de `outside_structures()`.
`WorldDecor.spawn()` acepta `scale`/`z_index` por entrada. Verificación estática de rutas y
`git diff --check`; F5 pendiente.

### Segunda pasada (Ruben, 2026-12-03): salir desde el arbusto

- Secuencia pedida: caída con el arbusto delante, control bloqueado, aterrizaje oculto, arbusto
  a la capa trasera y aparición gradual reutilizando el fundido de las puertas del castillo.
- `WorldDecor.spawn()` marca el arbusto del spawn con el grupo `spawn_cushion`. `FallIntro` lo
  oculta (`set_process(false)`) y crea una copia estática delante con el mismo texture/offset/
  scale/tinte en `z_index` 11 (el jugador es z 10). Al aterrizar: el jugador pasa a alpha 0, se
  quita la copia, se muestra el arbusto real y un tween de `modulate:a` 0 → 1 (`reveal_seconds`
  1 s) lo hace aparecer. `control_enabled` sigue en false hasta que el tween termina.
- La copia es local al intro: un chunk 0 reconstruido vuelve con el arbusto en `z_index` −1, así
  que no se queda tapando al jugador para siempre.
- Verificación estática; F5 pendiente.

### Tercera pasada (Ruben, 2026-12-03): pausa y fundido lento

- Añadido `reveal_delay_seconds` (1 s): desde que el jugador toca el suelo hasta que empieza
  el fundido no aparece; el arbusto real ya está detrás y el control sigue bloqueado.
- `reveal_seconds` sube de 1 s a 2,5 s para que la aparición sea bastante más lenta. El tween
  encadena `tween_interval(1 s)` + `modulate:a` 0 → 1 (2,5 s); el control y el HUD vuelven al
  terminar.
- Verificación estática; F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
