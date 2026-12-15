# T-0123 · Biomas por ruido de temperatura: evitar desierto junto a nieve

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0115, T-0119 |

## Problema

Se acordó que los biomas dependieran de una generación aleatoria con su ruido, sobre
todo por **temperatura**: ahora pueden aparecer un desierto y una zona nevada pegados,
que rompe la sensación de mundo. Hoy `WorldBiomes` (`scripts/world/world_biomes.gd`)
decide el bioma con un Perlin 1D que solo ordena la lista y una tirada ponderada
(`_roll_biome_at`), sin ninguna noción de clima ni continuidad: el bioma nunca repite
el anterior, pero puede alternar desierto ↔ nieve.

## Causa / contexto

- `_biome_noise` (`FastNoiseLite`, tipo `PERLIN`, seed +1000, frecuencia
  `biome_frequency / chunk_width_tiles`) se usa como ruido de orden, no como
  temperatura. `_make_biome_run` tira la longitud entre `min_biome_tiles` (512) y
  `max_biome_tiles` (2048) y `_roll_biome_at` pondera por `spawn_weight`.
- No hay atributo de temperatura/altura por bioma en `resources/world/biomes/*.tres`
  (`Biome` en `scripts/world/biome.gd`).
- Los tres biomas actuales: bosque, nieve y desierto (+ cementerio, T-0119).

## Plan

1. Añadir a `Biome` un rango de temperatura (`min_temperature`/`max_temperature`) y,
   si hace falta, humedad; valores en cada `.tres`.
2. Un segundo ruido de temperatura a más baja frecuencia que el de orden; el bioma
   elegido debe caer dentro de la banda de temperatura de esa zona (rechazo o peso).
3. Mantener las garantías de hoy: nunca el mismo bioma seguido, longitudes entre
   `min_biome_tiles` y `max_biome_tiles`, respetar `min_distance_tiles`.
4. Hacer determinista (seed de la run) y actualizar la transición de tintes/ambient
   para que no cambie nada más.

## Criterios de aceptación

- [x] En una run larga no aparece nieve junto a desierto sin bosque/cementerio entre medias.
- [x] La secuencia es determinista por seed y no repite bioma seguido.
- [x] `docs/world.md` y `docs/biomes.md` actualizados; changelog y estado al cerrar.

## Resultado

Resuelto el 2026-12-03. `Biome.temperature` va de 0 (nieve) a 1 (desierto); un segundo `FastNoiseLite` lento (seed +2000, 0.35× la frecuencia del ruido de orden) fija la temperatura objetivo de cada run y multiplica el peso de los candidatos por su cercanía. Nieve (0.05) y desierto (0.95) tienen pesos incompatibles en un empalme directo, así que siempre queda un bioma templado entre ellos. Se mantienen la longitud 512–2048, `min_distance_tiles`, la no-repetición y el determinismo por seed.

Probe `tools/biomes_probe.gd` (1.000.000 tiles, 787 runs): 0 repeticiones, 0 empalmes polares/tropicales, longitudes válidas y secuencia idéntica al reconstruir `WorldBiomes` con la misma seed.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
