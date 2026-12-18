# T-0203 · Lluvia siempre en el cementerio

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world / fx |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0148 (lluvia ocasional, otro alcance), T-0146 (niebla cementerio), T-0202 (Venom Bloom, usó antes el id) |

## Problema

Ruben pide que en el cementerio **siempre llueva**, con la receta `rain` de Sprite
Fusion (https://www.spritefusion.com/pixel-art-vfx/rain). El ticket T-0148 es otra
cosa (lluvia ocasional en el resto de biomas) y sigue abierto.

## Plan

1. Guardar la receta MIT en `assets/vfx/spritefusion/rain.ts` y referenciarla en el README.
2. Portarla a `scripts/world/spritefusion_rain.gd` (`SpriteFusionRain`, world space, un
   `_draw()`): gotas inclinadas en tres profundidades, coronas/anillos en el suelo y
   niebla baja.
3. Añadir `Biome.rain_density` (0 por defecto, cementerio 1.0), mezcla en
   `WorldBiomes.rain_density_at_world_x()` y wrapper en `WorldGenerator`.
4. Enganchar la capa en `BiomeParticles` (calidad gráfica: menos gotas en Baja) y
   ocultarla con el resto del clima dentro del castillo.
5. Actualizar `docs/fx.md`, `docs/biomes.md`, `vault/` y cerrar el ticket.

## Criterios de aceptación

- [ ] En el cementerio llueve siempre, de día y de noche, sin depender de `ambient` ni
      de la niebla; en el resto de biomas no cae ni una gota.
- [ ] La lluvia se mezcla en la transición del bioma y no aparece dentro del castillo.
- [ ] Calidad Baja reduce la lluvia (menos gotas y niebla más tenue), no la apaga.
- [ ] `docs/<sistema>.md` actualizado, entrada en `changelog.md` y `estado.md`.

## Resultado

- `assets/vfx/spritefusion/rain.ts`: receta MIT original y fila `Rain` en el README.
- `scripts/world/spritefusion_rain.gd`: `SpriteFusionRain` world space con el pool de la
  receta (230/120/34 gotas, velocidades 760/1050/1450, inclinación -0.22), anillos y
  gotitas de salpicadura, niebla baja, caché de suelo por tile y re-scatter al entrar o
  tras teletransporte; sin coste en biomas sin lluvia.
- `Biome.rain_density` (cementerio 1.0, resto 0) + `WorldBiomes.rain_density_at_world_x()`
  + `WorldGenerator.rain_density_at_world_x()`, mezclado en la transición.
- `BiomeParticles`: quinto emisor `rain` independiente de hojas y niebla; calidad Baja
  deja la mitad de gotas y la niebla más tenue; se oculta en castillo/dungeon con la capa.
- Docs (`fx`, `biomes`, `world`), changelog, estado y bitácora al día.
- Comprobado solo de forma estática (`git diff --check`); no se ejecutó Godot ni F5.
  Pendiente en F5: ver la lluvia continua en cementerio, el corte en la transición, la
  ausencia dentro del castillo y la reducción en calidad Baja.
