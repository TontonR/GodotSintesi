# Estado del proyecto

_Actualizado 2026-12-04 por `opencode`_

## Ahora mismo

| Campo | Valor |
|---|---|
| Rama | `fusion-ruben-forge`: une la cadena de Ruben (`feat/estructuras-detras-castillo-grande` → `feat/bioma-cementerio` → `fix/fx-arena-granos` → `feat/tienda-pequena-arbusto-spawn`, 63 commits, T-0110 a T-0134) y encima el trabajo de Jorge (`BOSSCODING+NEWITEMS`: boss Bad Faith Wizard, pasivas de arco, loadout T-0054 y muñeco) + arena del boss en la cima del castillo. `refactor/world-split` queda **descartado**: T-0114 ya partió `world_generator.gd` en módulos |
| Árbol | `revision` tras T-0080, T-0095, T-0097 y T-0098 (hall de 64×22 con suelo escalonado continuo, sin diagonales y con autotiling en las caras superiores): VFX ambientales de Sprite Fusion anclados al mundo (hojas y nieve con litter y ventisquero por tile, transición por densidad, hojas de ronda 9 sin oleadas ni montones tras TP, y sangre de la receta `blood` en golpes y muerte), castillo de 3–10 plantas que asciende al pisar la puerta (T-0095), hojas interactivas con disolución por píxeles y ajustes VFX (T-0096) y ronda 12: hojas verdes y escasas en el prado (densidad 0,2), ruido de nieve 3–7 px, ambiente con corte al 80 % y puerta del castillo con sprite de 64×64; ronda 13: subida automática con alcance real y apoyo, partículas con cantidad gradual y manto de nieve prolongado por terreno llano hasta un cambio de altura; ronda 14: rectángulos de ataque normalizados para que `flip_pivot` no genere `Rect2` negativos; ronda 15: hojas de arbusto en dos planos (la de detrás desde el jugador, `map/behind_leaves`, T-0108), ahora 3 y solo al entrar (T-0112), `debug_tools` apagado por defecto (T-0107) y suelo del castillo siempre hasta la columna de la puerta de salida (T-0109). F5 pendiente |
| Fase | Ruben en F5; `buffy` cerró ajustes, debug y la vuelta del castillo (T-0101, T-0102, T-0107). PixelForge sigue con el arte de T-0086. Planning de estructuras y tienda al **2026-12-11** |
| Siguiente paso | F5 de Ruben: cementerio (T-0119, fantasma y demonio vuelven a spawnear) y ajustes nuevos (T-0101: VSync, FPS, calidad, idioma EN/ES y remapeo), debug desde Ajustes (T-0107), castillo sin mundo dentro (T-0102: probar KP4/KP6 en la sala), vuelta del castillo (T-0102), sangre sobre los tiles del castillo (T-0110), decidir dónde se usa el atlas del desierto (T-0111), hojas del arbusto en dos planos (T-0108), puertas sobre el suelo (T-0109) y T-0112 (cajas del castillo, drops y hojas sobre el suelo real, arbustos solo al entrar y corte de New Game); T-0120 (tienda a 64 px, arbusto frontal y salida con fundido), T-0121/T-0122 (step-up y x64), T-0126/T-0127/T-0128 (noche, metros y dificultad), T-0124/T-0125 (aviso de inventario lleno y flechas), T-0123 (biomas por temperatura), T-0115 (filtro de pantalla del desierto y la nieve, montañas de arena y clima de arena) y después T-0081 (boss), T-0086 (arte de cajas) y T-0003 (inventario lleno) |
| Ramas | Limpieza 2026-11-26: 13 ramas locales y 6 remotas ya fusionadas borradas; `main` actualizado a `origin/main`. Se conservan `refactor/world-split` y `feat/enemigos-demon-toad-werewolf` porque no están fusionadas, y el worktree viejo `GodotSintesi-vfx` quedó guardado en `stash@{0}` antes de retirarlo. |
| Bloqueos | Ninguno: tienda completa (T-0078, T-0104), ajustes nuevos (T-0101) y debug desde el panel (T-0107); todo pendiente de F5 |

> **T-0117 en `revision` (`buffy`)**: torre del castillo en **diagonal** (todas las plantas se
> generan de izquierda a derecha y se desplazan en X para que la subida del piso N caiga en el
> spawn del N+1), 34 filas (1088 px) entre plantas para no ver nunca la de arriba, `Leave` solo
> en la planta 0, `Entry` solo en 1+ y arcos que aparecen al cargar cada piso. Incluye T-0116
> (transición de cámara con fundido y `spawn_point`). Probe completo entrar → subir 0→1→2 →
> salir → guardar en la planta 1 → restaurar. F5 pendiente con Ruben.
>
> **T-0114 en `revision` (`buffy`)**: `scripts/world_generator.gd` partido en ocho módulos con
> golden en verde y digest en juego idéntico. Ya se puede tocar el generador: si algo de este
> refactor chirría, el sitio natural para anotarlo es el ticket T-0114.
>
> **T-0119 en `revision` (`buffy`)**: bioma **cementerio** con vegetación morado/negro/gris,
> hojas moradas y 1 fantasma + 1 demonio + 2 esqueletos por chunk (peso 0.15, tile 3072).
> Fantasma y demonio vuelven a ser alcanzables. F5 pendiente.
>
> **T-0118 en `revision` (`buffy`)**: novena pasada: los granos vuelven al momento en que una
> huella (jugador o enemigo) destruye/comprime el FX al pasar; una columna ya pisada no suelta
> nada, así que estar quieto no genera fuente. Los enemigos vuelven a comprimir también la
> nieve, no solo la arena. F5 pendiente.
>
> **T-0123 en `revision` (`buffy`)**: temperatura por bioma y segundo ruido lento;
> nieve y desierto ya no pueden tocarse (siempre queda un bioma templado). Probe de
> 787 runs: 0 repeticiones, 0 empalmes polares/tropicales y secuencia determinista.
>
> **T-0124 · T-0125 en `revision` (`buffy`)**: aviso de HUD cuando el inventario está
> lleno (el objeto queda en el suelo) y verificación de que las flechas no mueven ni
> atacan al jugador. Probe `input_probe.gd` PASS; F5 visual de la pasada UX pendiente.
>
> **T-0126 · T-0127 · T-0128 en `revision` (`buffy`)**: velo nocturno a 0.18 y por
> debajo del HUD, contador de metros restaurado en `UILayer/Meters` y dificultad de
> spawn por metros/días/noche (tope 2.5×). Probe headless: noche/metros/dificultad PASS.
> F5 visual pendiente.
>
> **T-0134 en `revision` (`buffy`)**: `DungeonLayer` recuerda los castillos abiertos
> (`_used_doors` por seed); tras salir, la puerta ya no muestra `F: enter` ni acepta F.
> Cubre también la restauración de una partida dentro del castillo. F5 pendiente.
>
> **T-0132 en `revision` (`buffy`)**: `EnemyBase.attack_rects()` devuelve vacío para
> `ranged_enemy`; el arquero (y el fantasma) usaban su radio de puntería como caja de
> impacto y el FX de hojas levantaba 720×720 px con cada disparo. El cuerpo a cuerpo sigue
> igual. F5 pendiente.
>
> **T-0131 en `revision` (`buffy`)**: `_footprint_of()` acepta a cualquier actor con
> `is_on_floor` cuyo rect contenga el suelo; antes comparaba el fondo del `hurt_rect` con el
> suelo y los enemigos (caja 28 px bajo los pies) solo comprimían la nieve/arena en las
> esquinas. F5 pendiente.
>
> **T-0130 en `revision` (`buffy`)**: `Test Tower` (la puerta del castillo/dungeon) baja
> de 1.0 a 0.04 por chunk en bosque rojo y pradera y no aparece en los primeros 512 tiles
> (`min_distance_tiles`). F5 pendiente.
>
> **T-0129 en `revision` (`buffy`)**: `EnemyBase._ready()` recupera las conexiones de
> `detection_area`/`attack_range`/`flee_area` (T-0128 las había dejado detrás de un
> `return` inalcanzable y todos los enemigos estaban congelados). La aparición del
> jugador usa `run_right` durante la caída y la revelación (`spawn_run_animation`), sin
> fundido. Probe `tools/spawn_intro_probe.gd` en verde. F5 pendiente.
>
> **T-0121 · T-0122 en `revision` (`buffy`)**: step-up con `recovery_as_collision` para
> rechazar lifts que dejan el cuerpo 1 px dentro del escalón, y movimiento limitado a 16 px
> por eje/call cuando el frame dura más de 1/30 s. Probe headless: escalón de 16 px a x64
> PASS y 600 frames desde 10M sin caer (holgura mínima 27.2 px). F5 pendiente.
>
> **T-0120 en `revision` (`buffy`)**: tienda a 64 px y arbusto ×2.6 en el spawn. La entrada
> usa una copia frontal del arbusto (`z_index` 11) que tapa al jugador durante la caída; al
> aterrizar se retira, el arbusto queda detrás, hay 1 s de pausa y el jugador aparece con un
> fundido de 2,5 s (el de las puertas del castillo). Control bloqueado hasta el final. F5 pendiente.

## Foco por agente

| Agente | Trabajando en | Ficheros que toca |
|---|---|---|
| `humano-ruben` | F5 de la fusión, del castillo y del guardado; decisiones de diseño | — |
| `opencode-jorge` | Boss Bad Faith Wizard, pasivas de arco/loot y T-0074/T-0075, fusionados en `feat/fusion-ruben-forge`; pendientes de F5 y de portar sus docs a los refactors de Ruben | `scripts/enemies/{bad_faith_wizard,no_honour_warrior,viking}.gd`, `scripts/collectables/{AshesPassive,PenaPassive,BowPassive,TricksterCodexPassive,RangedMasteryPassive,player_projectile}.gd`, `scripts/debug_tools.gd`, `scenes/inventory/{inventory,inventory_screen}.gd`, `scripts/player.gd`, `scripts/fx.gd` |
| `buffy` | T-0093 VFX ambientales (rondas 4 y 5: suelo por tile, transición por densidad y hojas) + T-0094 sangre de Sprite Fusion + T-0095 castillo de 3–10 plantas + T-0096 hojas interactivas + T-0097 subida automática (revisada headless 2026-11-26) y borde de nieve + T-0098 rectángulos de ataque (hechos, pendientes de F5), más T-0107 (debug apagado), T-0108 (hojas del arbusto en dos planos), T-0109 (puertas del castillo) y T-0119 (bioma cementerio), más T-0120 (tienda pequeña, arbusto frontal y salida con fundido) | `resources/world/structures/shop_test.tres`, `scripts/world/fall_intro.gd`, `scripts/world/world_decor.gd`, `scripts/world/world_chunk_builder.gd`, `scripts/world/world_structures.gd`, `scripts/player.gd`, `scripts/world/spritefusion_ambient.gd`, `scripts/world/biome_particles.gd`, `scripts/world_generator.gd`, `scripts/fx/spritefusion_blood.gd`, `scripts/fx.gd`, `scripts/structures/castle/dungeon_generator.gd`, `scripts/world/dungeon_layer.gd`, `scripts/world/dungeon_test.gd`, `assets/vfx/spritefusion/`, `docs/player.md`, `docs/fx.md`, `docs/biomes.md`, `docs/world.md`, `docs/decor.md`, `docs/shop.md`, `docs/dungeon.md`, `scripts/vfx_settings.gd`, `assets/vfx/spritefusion/leaf_dissolve.gdshader`, `scripts/world/biome_screen_filter.gd` |
| `pixelforge` | T-0086 texturas de caja rompible | `assets/map/structures/crate_*.png` |

> Al reclamar un ticket, añade aquí tu firma y los ficheros. Al soltarlo, bórralo.

## Últimos cierres

| Fecha | Ticket | Qué |
|---|---|---|
| 2026-12-03 | T-0133 (sobre T-0118) | Sistema de granos de arena eliminado (código, constantes, dibujo y probes) y `_update_snow_prints()` restaurado al bucle original: nieve y arena como antes, sin partículas. Capturas reales de desierto y nieve. F5 pendiente |
| 2026-12-03 | T-0133 (sobre T-0118) | Arena solo con manto: los emisores corren en todos los biomas y las huellas no consultaban el bioma, así que pradera/bosque/nieve soltaban granos. Probe por bioma: 12 → 0 fuera del desierto, desierto sigue 12. F5 pendiente |
| 2026-12-03 | T-0133 (sobre T-0118) | Granos de arena reescritos: una marca viva por columna, un burst cada 0,35 s, 6 granos y tope de 40, solo en cámara. Probe: parado 0, andando pico 12, tras parar 0. F5 pendiente |
| 2026-12-03 | T-0133 | Subpasos de 16 px a velocidad alta, step-up validado por forma (jugador y enemigos), una marca de arena por columna y pase visual del HUD (paneles de metros/monedas, barras con marco, stats apagado, revelación más corta). Probes y capturas en verde. F5 pendiente |
| 2026-12-03 | T-0129 | Enemigos congelados (las conexiones de áreas de T-0128 quedaron tras un `return` inalcanzable en `_ready()`) y aparición del spawn con el ciclo de carrera en vez del fundido. Probe headless: intro en `run_right` y orc que persigue (112,5 px). F5 pendiente |
| 2026-12-03 | T-0123 | Biomas por temperatura: segundo ruido lento y prohibición de empalme nieve↔desierto; 787 runs sin repeticiones ni empalmes, determinista. F5 pendiente |
| 2026-12-03 | T-0124 · T-0125 | Aviso `UILayer/Toast` para inventario lleno/pasiva no recogible; flechas verificadas sin ataque (probe PASS). Pasada UX acotada, F5 visual pendiente |
| 2026-12-03 | T-0126 · T-0127 · T-0128 | Noche a 0.18 bajo el HUD, metros restaurados y dificultad de enemigos por metros/días/noche (tope 2.5×); debug muestra `diff`. Probe headless PASS. F5 pendiente |
| 2026-12-03 | T-0121 · T-0122 | Step-up con `recovery_as_collision` (rechaza lifts que dejan el cuerpo dentro del escalón) y límite de 16 px por eje/call en frames >1/30 s. Probe headless: escalón 16 px a x64 PASS y 600 frames desde 10M sin caer, holgura mínima 27.2 px. F5 pendiente |
| 2026-12-03 | T-0121 · T-0122 | Investigación del step-up a x64: el jugador se queda pillado/rebota porque `_try_step_up` acepta una subida 1 px corta (el test de apoyo da `true` también cuando el cuerpo solapa el escalón) y, con `delta` de 1,067 s, la gravedad mete ≈1493 px/frame y `move_and_slide` atraviesa el suelo. Mitigación parcial en `player.gd`: `MAX_FALL_PX_PER_FRAME = 16` solo cuando el frame dura más de 1/30 s (x64 en 1M px ya no cae; en 10M sigue). Tickets abiertos con repro (seed 12345, x64), plan y lo que falta. F5 pendiente |
| 2026-12-03 | T-0118 | Novena pasada: los granos vuelven al instante en que la huella (jugador o enemigo) destruye/comprime el FX; una columna ya pisada no suelta nada. Los enemigos vuelven a comprimir también la nieve. El polvo normal de caminar queda intacto. F5 pendiente |
| 2026-12-03 | T-0120 | Tienda `shop_test` de 6 a 4 tiles (96 → 64 px, ×0.667) y arbusto `bush_1` ×2.6 fijo en el tile del spawn del chunk 0; una copia frontal (`z_index` 11) tapa al jugador durante la caída, al aterrizar se retira, hay 1 s de pausa y el cuerpo aparece con un fundido de 2,5 s. Control bloqueado hasta el final. F5 pendiente |
| 2026-12-02 | T-0118 | Desierto: tintes de fondo a medio camino entre el desierto seco y el arenoso (`forest_color` 1.085/0.89/0.55, `rock_color` 1.145/0.94/0.62, `vegetation_color` 0.835/0.66/0.41) para quitar el amarillo plano, y la arena vuelve a la silueta del manto de nieve (3–7 px de ruido, corte en escalones) con tres dorados por píxel y sin huecos ni motas. 3.ª pasada: mitad del cuerpo en dorado claro, manto más abajo para tapar el borde del tile y hundimiento recuperado. 4.ª pasada: solo los dos dorados claros, borde inferior irregular 3 px abajo, línea oscura fuera, regeneración en 9 s y enemigos que también hunden. 5.ª pasada: huellas estampadas por columna (`_stamp_press`) para que el desierto no hunda los FPS. 6.ª pasada: manto 50 % más alto y granos del color del FX al pisarlo (solo con Enhanced VFX). Captura real del desierto con OpenGL. F5 pendiente |
| 2026-12-02 | T-0117 | Torre en diagonal: todas las plantas de izquierda a derecha (fuera la paridad que invertía las impares), desplazadas en X para que la subida del piso N caiga en el spawn del N+1, 34 filas de separación vertical, `Leave` solo en la planta 0 y `Entry` solo en 1+, y arcos creados al cargar el piso. Incluye la transición de cámara de T-0116. Probe completo: subir 0→1→2, salir, guardar en la planta 1 y restaurar. F5 pendiente |
| 2026-12-02 | T-0116 | Torre del castillo terminada: `FLOOR_ROWS` = 16 filas (la altura pintada del hall, sin el hueco morado de 6 filas), puertas alternando extremos para subir recto y transición de cámara con fundido del jugador (`door_transition`, tween 25/50/25). El "no arranca" del WIP era el bloqueo de F de `start()` más `FallIntro` reescribiendo la Y en el probe. Probe completo: entrar, subir 0→1→2, salir, guardar en la planta 1 y restaurar en la misma posición. F5 pendiente |
| 2026-12-01 | T-0110 · T-0112 | Causa raíz de la sangre que cruzaba los muros y de las monedas que caían bajo el suelo: `GroundProbe.rest_surface()` devolvía la loseta de abajo cuando el punto ya estaba dentro de un sólido; ahora usa `intersect_point` y sube 1 px hasta salir del sólido (un rayo desde 512 px arriba acertaba el techo de la sala y dejaba las monedas encima del techo). `Coin._settle()` revalida la superficie; la sangre descarta por consulta de punto solo las gotas no aterrizadas. Probes: 2201 muestras de sangre → 0 dentro de sólidos con 44 costras; 60 monedas/planta nacidas bajo el suelo → 0 debajo y 0 en el techo. F5 pendiente |
| 2026-12-01 | T-0115 | Filtro de pantalla por bioma (amarillo y ondulación de calor en el desierto, frío azulado con borde azul en la nieve) bajo el HUD, montañas y bosque de fondo del desierto en tonos arena sin capa de nieve, y clima de arena copiado de la nieve sobre los tiles; la caché de ambiente pasa a tener una clave por ambient para que `sand` y `leaves` no se pisen. Golden en verde y probe con OpenGL real; 2.ª pasada de Ruben: cielo azul (fuera el mostaza), montañas y dunas con tonos medidos del arte, capa de vegetación de la montaña con tinte propio y arena estática con los dorados exactos de los tiles. F5 pendiente |
| 2026-12-01 | T-0114 | Refactor de `world_generator.gd` (1834 → ~500 líneas) en ocho módulos `RefCounted` con dependencias por constructor; exports, API pública, orden de RNG, saves y señales intactos; golden de las seeds 1/12345/987654 en verde en cada fase y digest en juego idéntico al código previo. F5 y guardar/continuar pendientes de revisión |
| 2026-12-01 | T-0110 | La sangre del castillo ya no se pinta dentro de sólidos: sin superficie física (vacío del hall) la gota muere, y a más de 8 px bajo la superficie (muro cruzado, cara frontal o subiendo dentro de un bloque) también; niebla con el mismo corte. Tileset en `castle_tiles.gd` verificado: hitboxes 32×32 completas. F5 pendiente |
| 2026-12-01 | T-0113 | Bioma del desierto jugable: `desierto.tres` (sin césped, relieve ×0,8, esqueletos y arqueros), TileSet de suelo propio de 16 px con la colisión de siempre y cielo por bioma (`Biome.sky_color`, mezclado en la transición y usado por `DayNightCycle`); `--check-only` y probe de pintado verdes, F5 pendiente |
| 2026-12-01 | T-0111 | Atlas del desierto limpio de pixel-art: alfa duro y 22 tonos en la misma rejilla de 32 px (416 × 192), geometría intacta; original de Downloads intacto y versión suave en `d42df1e`; además variante a 16 px para el suelo del desierto (`assets/map/tile/desert_ground_tiles.png`, 208 × 96, piezas 48 × 48) |
| 2026-11-27 | T-0112 | Monedas, objetos, sangre y hojas se apoyan en la colisión real (`GroundProbe`) y salen de cualquier sólido; cajas del castillo a 16 px; hojas/nieve sin montón al correr; arbustos solo al entrar (3); New Game con la cámara del menú clavada en el aterrizaje y sin nieve en el prado; probes headless verdes, capturas alineadas, F5 pendiente |
| 2026-11-27 | T-0111 | Atlas del desierto normalizado a la rejilla de 32 px (416 × 192, piezas 3 × 3 y 1 × 3) e importado; sin conectar, falta decidir destino |
| 2026-11-27 | T-0110 | La sangre del castillo mancha su suelo: superficie por rayo de física en capa 1 cacheada por columna, respaldo analítico solo fuera del castillo; probe headless verde, F5 pendiente |
| 2026-11-27 | T-0102 (2.ª vuelta) | Cerrojo de streaming en `WorldGenerator` (`unload_chunks` → `resume_streaming`) y debug consciente del castillo (grupo `dungeon`, altura del hall): el mundo ya no se reconstruye congelado encima de la sala; F5 pendiente |
| 2026-11-27 | T-0101 · T-0107 | Ajustes de verdad (VSync, FPS, calidad, idioma EN/ES y remapeo de teclas en `[input] bindings`) y el debug del numpad de vuelta como casilla de Ajustes; probe headless verde, F5 pendiente |
| 2026-11-27 | T-0102 | Vuelta del castillo sin quedarse en el cielo: castillo fuera del árbol antes de liberar, snap al suelo real, cámara sin smoothing y refresco diferido si falta el chunk; F5 pendiente |
| 2026-11-27 | T-0109 | El último bloque del hall se estira hasta el marco derecho: la puerta de salida ya no queda volando sobre un hueco; F5 pendiente |
| 2026-11-27 | T-0107 · T-0108 | `debug_tools.enabled = false` (sin aviso ni teclas en partida normal) y hojas de arbusto a 4/9 en dos planos, la de detrás desde el jugador y con más física; F5 pendiente |
| 2026-11-27 | T-0078 | Tienda jugable: puesto de mercader con sprite nuevo, stock determinista de 3 consumibles, precios por stats y ventana de compra con F; zona segura y persistencia del stock pendientes, F5 pendiente |
| 2026-11-27 | T-0100 | Puerta `Leave` detrás del spawn, pads negros con F y prompt enter/exit, y 3 cajas + 6 monedas + 3 arqueros por planta; F5 pendiente |
| 2026-11-27 | T-0099 | Estructuras de sprite detrás del jugador (`z_index` −1), tienda hundida 6 px y castillo de 4 a 8 tiles escalando los `scene`; F5 pendiente |
| 2026-11-26 | T-0097 (ronda 2) | Subida automática: primera colisión, apoyo en destino y velocidad vertical a cero; 60/60 sintético 1×–64× y `game.tscn` 1×/16×/32×/64× sin errores; F5 visual pendiente |
| 2026-11-26 | T-0098 | Rectángulos de ataque normalizados bajo `flip_pivot`; `_lift_rect()` sanea `Rect2` negativos y deja de inundar el debugger; F5 pendiente |
| 2026-11-26 | T-0097 | Subida automática con alcance por velocidad y comprobación de apoyo; partículas con cantidad gradual y manto de nieve extendido por terreno llano hasta el primer cambio de altura; F5 pendiente |
| 2026-11-26 | T-0096 (ronda 12) | El prado gana hojas ambientales verdes a densidad 0,2 (una quinta parte del bosque rojo), incluidas las copas de sus árboles y el litter; F5 pendiente |
| 2026-11-26 | T-0096 (ronda 11) | Nieve con ruido de baja frecuencia 3–7 px, fin del degradado de ambiente (corte 0,8) y puerta del castillo con sprite 64×64 visible; F5 pendiente |
| 2026-11-26 | T-0096 (ronda 10) | Nieve de 3 px sobre el escalón real, sin picos ni diagonales; TP sin copas, sangre al golpe y castillo de 64 tiles restaurado; F5 pendiente |
| 2026-11-26 | T-0096 (ronda 9) | TP sin copas, nieve interpolada sin costuras, sangre al golpe y castillo de 64 tiles restaurado |
| 2026-11-26 | T-0096 (ronda 8) | Nieve por píxel sin bandas de 16 px, 1 px más alta, huella baja de 3,5 s con Enhanced VFX physics; hojas menos numerosas por golpe/carrera, con empuje lateral y sin volver al slot; F5 pendiente |
| 2026-11-26 | T-0096 | Hojas interactivas con jugador/enemigos/hitboxes, vida del litter, disolución por píxeles y ajustes de partículas/físicas VFX; F5 pendiente |
| 2026-11-26 | T-0093 (ronda 6) | Vuelta al hall de tres bloques sin autotiling diagonal, borde solo en la cara superior, hojas sin oleadas tras TP y copas por turnos; F5 pendiente |
| 2026-11-26 | T-0094 (ronda 6) | Sangre de muerte radial: más gotas en 360° y menos velocidad que el chorro, sin dirección contraria; F5 pendiente |
| 2026-11-26 | T-0095 | Castillo de 3 a 10 plantas: la puerta sube una planta y la última vuelve al mundo (`floor_changed`); F5 pendiente |
| 2026-11-26 | T-0093 (ronda 5) | Hojas a 0,75 px, 108 unidades precargadas ±260 px fuera de la vista con deriva propia y lluvia bajo las copas con el tinte del árbol; F5 pendiente |
| 2026-11-26 | T-0094 | Sangre de Sprite Fusion en la muerte de enemigos: hebras, gotas con estela, niebla, goteo y costras que secan 6 s sobre el suelo; rampa derivada de `blood_color`; F5 pendiente |
| 2026-11-26 | T-0093 (ronda 4) | Suelo de los VFX por tile (bandas de nieve escalonadas, sin diagonales) y transición por densidad por bloque, sin alfa; F5 pendiente |
| 2026-11-25 | T-0080 | Guardar dentro de la mazmorra conserva planta, posición y punto de vuelta; `run/position` y metros del mundo; partidas viejas cargan igual |
| 2026-11-26 | T-0093 (VFX) | Partículas ambientales de Sprite Fusion (hojas y nieve) ancladas al mundo, con litter, ventisquero y crossfade de ~64 tiles; F5 pendiente |
| 2026-11-25 | T-0093 (revisión) | Hall verificado en headless: colisión, one-way, semilla por planta; F6 arreglado con `UILayer` |
| 2026-11-24 | T-0090 | Interior del castillo con el atlas 8×6 de 32 px de `map.zip`: piedra, ladrillo, ventanas y estandartes; F5 pendiente |
| 2026-11-24 | T-0089 | Salida de la mazmorra: la cámara suavizada ya no arrastra el rango de chunks (49 → 5 chunks medidos); F5 pendiente |
| 2026-11-24 | T-0076 | Cajas rompibles en las ruinas: 40 de vida, 1–3 monedas, "ya roto" en `world/broken`; F5 pendiente |
| 2026-11-17 | T-0054 | 14 objetos de arquero, esqueleto, fantasma y demonio: arco cargado, invulnerabilidad, teleport, rata invulnerable, DOT de quemadura y loot en cuatro enemigos |
| 2026-11-17 | T-0073 | Editor web local de `vault/items`: landing con filtros por estado y edición de nombre, textura, habilidad y valores |
| 2026-11-17 | T-0072 | Inventario: fuentes más pequeñas, descripción que no estira la ventana y slots de tamaño fijo con el icono adaptado |
| 2026-11-17 | T-0069–T-0071 | Iconos definitivos de los 44 objetos, tiers de poción 20/50/100 y renombres (`Vigorizing Pie`, `Mucus Essence`, `Hunter's Faith`, `Sanguine Ruby`) |
| 2026-11-17 | T-0068 | Cierre en bloque de 52 tickets tras el F5 de Ruben, T-0002 descartado (sin skills) y diseño de objetos corregido (consumibles + coleccionables, sin armas) |
| 2026-11-13 | T-0066 · T-0067 | Biomas de 2–8 chunks, estamina más barata, monedas que afloran y salto que no corta la carrera (PR #3) |
| 2026-11-13 | T-0057..T-0064 | Decoración de bioma, daño al atravesar, muerte, 3 slots, metros, parry/stun del lobo y cimas nevadas (PR #1) |
| 2026-11-12 | T-0056 | Auditoría de documentación: `enemies`/`items` reescritos, `biomes`/`loot`/`passives` nuevos |

## Riesgos vivos

- El proyecto no tiene tests: cada cambio se verifica con F5 o un script headless desechable.
- `AGENTS.md` llama legacy a `item_pickup.gd/.tscn`, pero es el pickup **vivo** (`scripts/enemies/enemy_base.gd:54`). No borrar (T-0004).
- **Ningún bioma puede subir `terrain_amplitude_multiplier` ni `terrain_frequency_multiplier` por encima de 1.0**: con el tope de ±1 salen rampas de un escalón por columna (T-0051). Un bioma solo aplana.
- El tope de pendiente encadena alturas desde la columna 0: no recalcular una columna suelta sin su predecesora. `_clamped_last` es la semilla de la cadena.
- La montaña de la izquierda (T-0052) no pasa por `_build_clamped_heights()`: si entra en la cadena, el tope la vuelve escalable y deja el vacío a la vista.
- El editor abierto reserializa escenas: borra `node_paths` (el script lo tolera con `get_node_or_null`) y añade `unique_id`. Revisar `git status` antes de commitear.
- Los iconos son definitivos, pero el arte puede cambiar: `docs/items.md` los marca `assigned icon` y `vault/items.md` `icono asignado`.
- Las estructuras son placeholders: `assets/map/structures/*.png` se importan como textura (`.import` versionado) y el bioma las elige por `display_name`, así que renombrar una en su `.tres` rompe el `structure_kinds`.
- La mazmorra está separada en `CastleLayout` (datos), `CastleTiles` (atlas/colisión), `CastlePainter` (capas) y `DungeonGenerator` (ciclo); `WorldGenerator`/`WorldStructure` no se tocan. `Walls` lleva colisión completa y `Platforms` fina one-way: no mezclar.
- El atlas agrupa decoración/plataformas arriba, bordes/esquinas en medio y piedra de fondo abajo. Suelo: `20/24/19/22` + esquinas `18/21/26/23`. Marco que rodea la sala: `24/20/22/19` + esquinas interiores `28/29/27/30` (canto hacia dentro). `41` es piedra y `11-14` madera. El púrpura `#423a51` es el fondo original del atlas: no recortarlo ni sustituirlo por otro tono. `DungeonVoid` (`Polygon2D`, z = -5, mismo púrpura) tapa el parallax del mundo; no bajarlo por debajo de `z = -100` ni ponerlo delante de `Back` (z = -4).
- 16 enemigos por chunk maduro: si baja el rendimiento, `enemy_ramp_max_multiplier` y `decor_per_chunk` son las palancas.
- Las cajas rompibles son sólidas y solo salen en las ruinas y a partir del chunk 1: el chunk 0 (spawn) se queda sin cajas para no encerrar al jugador. Si se mueve el spawn, revisar `_crate_tiles()`.
- Volver a meter fantasma/demonio exige tocar a la vez `enemy_scenes` y `enemy_counts_per_chunk` (mismo orden) y `DISABLED_ENEMY_SCENES`.
- La mazmorra es autónoma: `DungeonLayer` vacía los chunks con `unload_chunks()` y pausa `map`. Guardar dentro sí está resuelto (T-0080): la partida lleva `[dungeon] state` (`seed`, `floor`, `position`, `world_position`) y `run/position`/metros siguen en coordenadas del mundo. Entrar por una puerta siempre empieza en la planta 0; solo cargar una partida restaura otra planta.
- La mazmorra usa celdas de **32 px** (atlas del castillo), no de 16: `dungeon.tscn` y el pad de salida (32×64) van con ella. El atlas `.tres` del pack no trae colisión, se construye en código.
- `WorldGenerator._update_chunks()` ignora la cámara si está a más de media vista + margen del jugador: sin esa guarda, salir de la mazmorra o un teletransporte del debug generan todos los chunks intermedios.
