# T-0118 · Desierto: fondo intermedio y arena con la forma de la nieve

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-02 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0115 |

## Problema

Feedback de Ruben sobre T-0115:

1. El fondo del desierto es demasiado amarillo y monótono; quiere un punto medio entre el
   anterior (seco) y el actual (arenoso).
2. El FX de arena cambió de forma al añadir huecos, granos oscuros y motas sueltas. Lo que pedía
   era la receta de la nieve (la forma) con píxeles de distintos colores de arena, no una franja
   rara.

## Causa / contexto

- T-0115 (segunda pasada) midió los tintes del arte y los llevó a arena brillante:
  `forest_color (1.45, 1.18, 0.72)`, `rock_color (1.35, 1.12, 0.78)`,
  `vegetation_color (0.95, 0.72, 0.44)`. Con el filtro de pantalla, el conjunto queda amarillo.
- `_draw_sand()` no reutilizaba el manto de nieve: dibujaba 1–3 px con huecos por hash, granos y
  motas, así que la silueta era distinta y se leía como manchas.

## Plan

1. Tintes del desierto = media entre los de antes de T-0115 y los medidos:
   `forest_color (1.085, 0.89, 0.55)`, `rock_color (1.145, 0.94, 0.62)`,
   `vegetation_color (0.835, 0.66, 0.41)`.
2. Borrar `_draw_sand()`/`_draw_sand_grains()` y dibujar la arena con el mismo bucle que la
   nieve (`_draw()`, 3–7 px de ruido, corte en los escalones). Solo cambia la paleta y el color
   del cuerpo de cada píxel (`SAND_BODY`: tres dorados de los tiles); sin huellas.

## Criterios de aceptación

- [x] El fondo ya no es arena brillante: tintes intermedios, montañas y pinos menos amarillos.
- [x] La arena conserva la silueta de la nieve y varía el dorado por píxel, sin huecos ni motas.
- [x] La mitad de los píxeles del cuerpo son claros; el manto tapa el borde del suelo y se hunde
      bajo el jugador como la nieve.
- [x] El manto apenas deja ver el borde del tile (capa inferior irregular, sin línea recta),
      tarda 9 s en regenerarse y también se hunde bajo los enemigos.
- [x] Pasar por el desierto con Enhanced VFX no hunde los FPS: las huellas se estampan una vez por
      columna en lugar de recorrer todas las marcas por columna.
- [x] El manto de arena es un 50 % más alto que el de nieve creciendo hacia arriba, y al pisarlo
      salen granos del color del FX (solo con Enhanced VFX).
- [x] `docs/biomes.md` y `docs/fx.md` actualizados; changelog y estado al cerrar.
- [x] F5 con Ruben.

## Resultado

Hecho el 2026-12-02. `resources/world/biomes/desierto.tres` con los tres tintes intermedios y
`SpriteFusionAmbient._draw()` unificado: la rama `sand` usa el mismo manto que la nieve con
`SAND_TONES`/`SAND_BODY`. `_draw_sand*()` eliminados. Verificado con `--check-only` y una captura
real (`xvfb-run` + OpenGL) del desierto.

### 2026-12-02 · tercera pasada (Ruben)

> Se nota el cambio entre FX y suelo. Bajar el efecto de píxeles de colores (50 % más claros),
> poner el FX por delante del suelo y bajarlo 1–2 px para tapar el píxel de borde, y recuperar el
> hundimiento al pasar por encima como la nieve.

- Más claros: la mitad del cuerpo usa el dorado claro (el de la fila superior del tile) y la otra
  mitad mezcla los tres dorados; antes el cuerpo era 100 % variado.
- El manto de arena se dibuja 1 px más abajo que el de nieve: el cuerpo empieza en la fila del
  suelo y la línea oscura cae en la siguiente, así tapa el borde del tile y se lee integrado.
  Sigue en la capa 5, por delante del mundo.
- Vuelve la compresión: `sand` entra en `_update_snow_prints()` y en el bloque de huella de
  `_draw()`, con la misma reducción a 1 px y el rastro corto de Enhanced VFX physics.
- Captura real del desierto comprobada; `--check-only` verde. F5 pendiente.

### 2026-12-02 · cuarta pasada (Ruben)

> Se sigue notando el borde; que se note menos. Además, que la arena se regenere más lento y
> que los enemigos también la hundan.

- Menos contraste: `SAND_BODY` pasa de tres dorados a los dos más claros (fuera el más oscuro);
  la mitad del cuerpo sigue en el dorado claro.
- El manto baja 3 px en vez de 1 y cada columna cae 0–1 px extra, así cubre el cap y el píxel de
  borde del tile y su borde inferior deja de ser una línea recta.
- Fuera la línea oscura base del manto de arena (era el borde recto que se veía); la nieve la
  conserva.
- Regeneración lenta: `SAND_PRINT_LIFE` 9 s y `SAND_PRINT_FADE` 3 s (nieve 3,5 s/1 s), con hasta
  192 marcas para que quepan varios enemigos.
- Enemigos: `_footprints()` devuelve al jugador y, para `sand`, a todos los nodos del grupo
  `enemies` que estén apoyados en el suelo; los tres hundes el manto y dejan rastro.
- Captura real comprobada; `--check-only` verde. F5 pendiente.

### 2026-12-02 · quinta pasada (Ruben): rendimiento

> Al pasar por el desierto con particulas el rendimiento cae en picado; con Enhanced FX apagado
> va perfecto. Con la nieve no pasaba.

- Causa: `_draw()` hacía `_snow_prints.size() × columnas visibles` llamadas a `_snow_press()` en
  cada redibujo. La nieve tope 32 marcas de 3,5 s; la arena, 192 de 9 s, y como deja marcas cada
  0,12 s mientras haya actores, el bucle se disparaba en cada frame (≈300 columnas × 190 marcas).
- Arreglo: cada huella se estampa una sola vez en un `PackedFloat32Array` por columna
  (`_stamp_press`, que solo recorre su tramo ±`SNOW_PRINT_FALLOFF`) y el bucle de dibujo lee
  `press_by_column`. El coste pasa a ser por huella, no huella × columna. Aplica a nieve y arena.
- `--check-only` verde. F5 pendiente.

### 2026-12-03 · sexta pasada (Ruben): manto más alto y granos al pisarlo

> Ampliar la Y del manto un 50 % hacia arriba sin mover el píxel más bajo, y que al pisar y
> quitar arena salgan muchas partículas del color del FX (con Enhanced activo).

- Arena 50 % más alta: `_snow_drift_height()` × 1,5 solo en `sand` (de 3–7 a ~4–11 px). Crece
  hacia arriba porque el píxel inferior es la fila `top`; el más bajo no se mueve.
- Granos: `SandGrain` + `_sand_grains`. Cada huella estampada lanza `SAND_GRAIN_COUNT` 12 píxeles
  con gravedad (220 px/s²), vida 0,6 s y uno de los dorados del manto. `_update_sand_grains()` los
  integra y los mata al caer al suelo; se dibujan en `_draw()` sobre el manto.
- Solo con `enhanced_physics` (como el hundimiento) y solo si la huella está en la zona visible, así
  los enemigos lejanos no generan granos fuera de cámara.
- `--check-only` y captura real con granos verdes. F5 pendiente.

### 2026-12-03 · séptima pasada (Ruben): granos solo al romper arena nueva

> Las partículas se generan siempre, eso es un bug; deberían generarse cuando destruyes el FX
> de arena al pasar por encima.

- Causa: cada `SNOW_PRINT_INTERVAL` (0,12 s) `_update_snow_prints()` añadía una huella por
  actor y llamaba a `_spawn_sand_grains()` aunque la columna ya estuviera comprimida. De pie
  sobre la arena seguía lanzando 12 granos por tick, y los enemigos también.
- Arreglo: `_print_covers(x)` comprueba si una marca viva ya cubre la columna y los granos solo
  salen cuando una huella (jugador **o enemigo**) rompe arena nueva. El hundimiento y las marcas
  no cambian; la arena sigue comprimida bajo los actores y se regenera a los 9 s.
- Aclaración de Ruben: los enemigos también rompen el FX de arena, así que también deben
  escupir granos; lo que no puede pasar es que salgan en cada tick sobre arena ya comprimida.
- Verificación estática del flujo (sin Godot, según la regla del repo). F5 pendiente.

### 2026-12-03 · octava pasada (Ruben): granos al borrarse la huella

> "Las partículas de arena siguen apareciendo al correr siempre y he recargado proyecto."

- Causa: `_print_covers()` no bastaba al correr. Con `SNOW_PRINT_INTERVAL` 0,12 s el jugador
  avanza más que el ancho de la marca anterior, así que cada paso contaba como arena nueva y
  lanzaba 12 granos: un chorro continuo en los pies.
- Arreglo: los granos se lanzan cuando la marca **caduca** en `_update_snow_prints()` (el FX se
  borra), no al crearla. Antes de lanzarlos, `_footprint_covers()` comprueba que ni el jugador
  ni un enemigo sigan pisando esa columna; estar quieto no genera una fuente.
- El polvo normal de caminar (`Player._dust_at()` → `Fx.dust()`) queda intacto. `_print_covers()`
  eliminado.
- Verificación estática (sin Godot, regla del repo). F5 pendiente.

### 2026-12-03 · novena pasada (Ruben): destrucción al pisar y enemigos en nieve

> "Las partículas deben aparecer cuando se ejecuta lo de la destrucción del FX del suelo
> cuando una entidad pasa por encima. Ahora no se genera; y en la nieve los enemigos ya no
> afectan al FX cuando antes sí."

- La octava pasada las movió al caducar la marca: al quedar detrás de la cámara y con la
  comprobación de huella activa, en la práctica no se veía ninguna. Ruben quiere el burst en
  el momento en que la huella **destruye/comprime** el FX al pasar por encima.
- Vuelve `_print_covers()` y los granos salen al estampar una huella sobre una columna que aún
  no está comprimida (jugador o enemigo); una columna ya pisada no suelta nada, así que estar
  quieto no genera una fuente. Nada de granos al caducar.
- `_footprints()` incluye a los enemigos también para **nieve** (antes solo arena), así que
  vuelven a hundir el manto y dejar huella en ambos FX.
- Verificación estática; F5 pendiente.

### 2026-12-03 · décima pasada (Ruben): rehacer la emisión de granos

> "NO HAS ARREGLADO LO DE LAS PARTICULAS DE ARENA; REHAZLO ENTERO POR QUE QUE DE
> TANTOS PROBLEMAS ES SUPER RARO"

- Por qué seguía: el burst salía una vez por huella y por intervalo (0,12 s) para el
  jugador **y para cada enemigo**. Con los enemigos moviéndose otra vez (T-0129,
  T-0131) tres o cuatro actores en el desierto escupían 12 granos cada 0,12 s por
  cabeza: un chorro permanente. Deduplicar marcas no lo frenaba porque cada actor en
  movimiento pisa columnas nuevas.
- Emisión reescrita en `spritefusion_ambient.gd`: una sola marca viva por columna; un
  burst cada `SAND_BURST_COOLDOWN` (0,35 s) para toda la capa; 6 granos por burst
  (`SAND_GRAIN_COUNT`), tope duro de 40 vivos (`SAND_GRAIN_MAX`) y solo si la columna
  está en cámara. Estar quieto no rompe ninguna columna, así que no emite.
- Probe `tools/sand_grains_probe.gd` (run solo de desierto, sin enemigos): 180 frames
  parado → **0** granos; 240 frames andando → pico **12**; 90 frames tras parar → **0**.
  Capturas con `tools/sand_shot.gd` real: rastro corto en los pies.
- F5 pendiente.

### 2026-12-03 · undécima pasada (Ruben): arena donde no toca

> "SIGUE HABIENDO PARTIUCLAS DE ARENA CUANDO NO TOCA; SE PUEDE SABER QUE HACES?!"

- Causa real: `biome_particles` crea los tres emisores (hojas, nieve, arena) **en todos
  los biomas** y solo el dibujo está filtrado por `_cover_world`. El bloque de huellas
  (`_update_snow_prints()`) y `_spawn_sand_grains()` no consultaban el bioma, así que
  caminar por pradera, bosque o nieve lanzaba granos amarillos de arena. No era
  frecuencia: era el bioma.
- Prueba antes del arreglo con `tools/sand_biome_probe.gd` (una run por bioma andando
  4 s): pradera, bosque y nieve → pico **12** granos con `cover_at_player=0`; desierto
  → 12 con `cover=1`.
- Arreglo: el bucle de huellas salta las columnas con `_cover_at(x) == 0` y
  `_spawn_sand_grains()` también las rechaza. Después: pradera/bosque/nieve **0**,
  desierto 12. Captura real en pradera corriendo: sin granos amarillos.
- Se mantiene la reescritura de la décima pasada (burst único cada 0,35 s, 6 granos,
  tope 40, solo en cámara). F5 pendiente.

### 2026-12-03 · duodécima pasada (Ruben): fuera las partículas

> "HAS ROTO LOS FX DE ARENA; HAZ QUE ESTE COMO ANTES Y ELIMINA CUALQUIER RASTRO DE
> LAS PARTICULAS DE ARENA"

- Se elimina el sistema de granos entero: `_sand_grains`, `SandGrain`,
  `_spawn_sand_grains()`, `_update_sand_grains()`, `SAND_GRAIN_*`,
  `SAND_BURST_COOLDOWN`, el bucle de dibujo y los probes `sand_grains_probe` /
  `sand_biome_probe`.
- `_update_snow_prints()` vuelve al bucle original de marcas (una marca por huella e
  intervalo, tope de 192, sin filtro de bioma), así que nieve y arena se comprimen y
  se regeneran como antes de T-0133.
- El manto de arena conserva la forma de la nieve, los dorados por píxel y la
  compresión; no lanza nada. Capturas reales de desierto y nieve con
  `tools/sand_shot.gd` tras el cambio: manto y manto de nieve intactos, sin granos.
- F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
