# T-0115 · Filtro de pantalla por bioma, clima de arena y montañas del desierto

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-01 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0113 |

## Petición

> Vale, bien, ahora quiero que el desierto te ponga un filtro de pantalla (Menos HUD) un poco
> amarillento, ademas, de un filtro de ondulaciones (muy leve) para simular calor. En el bioma
> helado color azulado frio y que el alrededor de la pantalla se vuelva más azul aun (leve). Y
> añade los colores de las montañas para que parezcan arena. Ahora, también quiero FX especiales
> en el desierto, copia el de la nieve, y que tenga los colores de la arena y siempre por encima
> de las tiles de arena este el FX de arena

## Causa / contexto

- No había ningún filtro de pantalla: el único velo era el de la noche (`DayNightCycle`,
  `CanvasLayer` 11, encima del HUD) y el cielo se pinta como color de fondo del viewport.
- `Biome` no tenía propiedades para un filtro, así que cada bioma solo podía cambiar el tinte
  del mundo, el cielo y el clima.
- `SpriteFusionAmbient` tenía dos recetas: hojas (`leaves`) y nieve (`snow`). El desierto
  estaba en `ambient = "none"`.

## Plan

1. `Biome`: `screen_tint` (RGB + fuerza en alfa), `screen_edge_color` (halo de borde) y
   `screen_wobble` (0..1, ondulación de calor).
2. `WorldBiomes`/`WorldGenerator`: canales `screen_tint`/`screen_edge` y media de
   `screen_wobble`, mezclados en la ventana de transición como el resto de colores.
3. Nuevo `scripts/world/biome_screen_filter.gd` (`CanvasLayer` 7, por encima del clima y por
   debajo del HUD): `ColorRect` a pantalla completa con shader de textura de pantalla, tinte
   multiplicativo, borde radial y ondulación de 1 px.
4. `SpriteFusionAmbient`: efecto `sand`, copia de la receta de nieve con la paleta y la
   acumulación de arena; se dibuja en la capa 5, siempre sobre los tiles de arena.
5. `desierto.tres`: `ambient = "sand"`, filtro amarillento y ondulación, `rock_color` y
   `forest_color` en tonos arena, sin capa de nieve.
6. `nieve.tres`: filtro azul frío y borde azul más marcado.
7. `docs/biomes.md`, `docs/fx.md`, `docs/world.md`.

## Criterios de aceptación

- [ ] En el desierto la pantalla se ve algo amarilla y ondula muy levemente; sin tocar el HUD.
- [ ] En la nieve el conjunto se ve azulado y los bordes de la pantalla más azules.
- [ ] Las montañas y el bosque de fondo del desierto parecen arena.
- [ ] El desierto tiene clima de arena (motas y capa sobre el suelo) por encima de los tiles.
- [x] Prado y bosque rojo no cambian (filtro transparente, sin ondulación).
- [x] `docs/<sistema>.md` actualizado y ticket cerrado en changelog/estado.

Quedan sin marcar solo los cuatro puntos visuales, que son F5 de Ruben: en headless no se
puede ver el filtro ni la arena.

## Resultado

Hecho el 2026-12-01 por `buffy`.

- `scripts/world/biome.gd`: `screen_tint`, `screen_edge_color` y `screen_wobble`.
- `scripts/world/world_biomes.gd`: canal `screen_tint`/`screen_edge`, media de `screen_wobble` y
  `screen_filter_at_world_x()` cacheado por tile. De paso, `_ambient_key()` separa la caché de
  `leaves`/`snow`/`sand` (compartían slot y se respondían la una por la otra).
- `scripts/world_generator.gd`: `screen_filter_at_world_x()` delegando en el módulo.
- `scripts/world/biome_screen_filter.gd` (nuevo) + nodo `biome_screen_filter` en `game.tscn`
  (`CanvasLayer` 7, encima del clima y debajo del HUD): `ColorRect` a pantalla completa con
  shader de textura de pantalla; oculto sin jugador, sin generador o con el castillo abierto.
- `scripts/world/spritefusion_ambient.gd`: `effect = "sand"` (receta de nieve con
  `_weather_colors()` y `SAND_DRIFT_HEX`), manto compartido con la nieve en `_refresh_ground()`.
- `scripts/world/biome_particles.gd`: tercer emisor `sand` con calidad y Enhanced VFX physics.
- `resources/world/biomes/desierto.tres`: filtro y ondulación, montañas/bosque de arena, sin
  capa de nieve, `ambient = "sand"` a densidad 0,4. `nieve.tres`: frío azulado y borde azul.
- Comprobado: `--check-only` verde en seis scripts; probe con `xvfb-run` y OpenGL real que
  instancia `game.tscn`, lo lleva al desierto y lee el material (`tint (1, 0.92, 0.66, 0.5)`,
  `wobble` 0,6, capa 7, `visible = true`; en el prado, identidad); capa de arena 95/95 columnas
  con `max_share` 0,4 y 0 en los otros biomas; golden del generador PASS en 1, 12345 y 987654.
- Fuera del ticket: F5 visual (no se ha mirado una sola captura) y el `_coin_probe.gd` que ya
  estaba sin versionar en la raíz, que no se ha tocado.

### 2026-12-01 · segunda pasada: colores (Ruben)

Ruben: "no me convencen los colores de prácticamente nada, el cielo es demasiado amarillento,
quiero que no haya nieve y la arena esta no se regenere, que tenga exactamente el mismo color
que el de las tiles, si es posible incluso cambiando algunos píxeles para que no sea un color
plano. Además, las montañas que se parezcan muchísimo más a la arena".

- Cielo `(0.62, 0.78, 0.92)` (azul claro, sin amarillo) y filtro casi imperceptible
  `(1, 0.97, 0.9, 0.25)`.
- Tonos medidos del arte, no inventados: `rock_color` `(1.35, 1.12, 0.78)` → piedra en
  `#d9a673`/`#f8c185`/`#90795f`; `forest_color` `(1.45, 1.18, 0.72)` → pinos de fondo como dunas
  `#a88851`/`#856c41`.
- Canal nuevo `Biome.vegetation_color` + `vegetation_tint_paths` (la capa de vegetación de la
  montaña, que antes compartía tinte con los pinos y salía en crema `#fff794` al empujar el
  tinte): el desierto la deja en arena sombreada `(0.95, 0.72, 0.44)`. Alfa 0 = usa
  `forest_color`, así que prado y bosque rojo no cambian.
- `effect = "sand"` ya no crea copos ni partículas: es una franja estática sobre el suelo con
  los cinco dorados de `desert_ground_tiles.png` (`SAND_TONES`), 1–3 px, con huecos por hash,
  granos oscuros y motas sueltas; determinista por columna y sin huellas del jugador, así que no
  se regenera al caminar.
- Verificación numérica del frame (xvfb + OpenGL, muestreo de bandas): cielo `#9ec5e5`,
  montaña `#d9a570`/`#91785d`/`#f9bf82`, dunas `#a88851`/`#856c41`, vegetación `#c8975a`; el
  emisor de arena con 0 sprites y 95/95 columnas cubiertas. Golden regenerado: el diff son solo
  1.056 valores `samples/sky` (el cielo del bioma) y la comparación vuelve a PASS.
- Sigue pendiente F5 visual con Ruben.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
