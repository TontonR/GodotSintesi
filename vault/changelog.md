# Changelog — lo que ya está hecho

_Append-only: se añade arriba lo nuevo, no se reescribe lo viejo._


## 2027-01-02 - Fuego: pilares al suelo, ola con receta y jugador quemado visible (T-0225)


- `flame_pillars.gd` ancla las columnas por su borde inferior en el suelo; `flame_wave.gd` usa `SpriteFusionFire` para el carril de aviso y el muro móvil (fuera bloques y sprites prehechos); `ember_puddle.gd` pasa el charco a una banda plana de 4 px en el suelo (ya no flota). `SpriteFusionFire` gana modo actor (`play_on_actor`) con la silueta del jugador y `player.show_burn_fx()` muestra la quema al recibir daño de fuego (`ember_orb`, `ember_puddle`, `flame_wave`, `flame_pillars`, `dark_fire_column`); es visual, sin daño extra. Capturas nuevas en `docs/boss-audit/desert_after_*.png` y `tools/boss_shot.gd` toma `desert_burn`. Rama `feat/fire-boss-fx-fixes`, verificado con Godot 4.7.2, sin F5 manual.



## 2027-01-02 - Limpieza de assets sin uso (T-0224)


- Auditoria de todos los archivos de `assets/` contra scripts, escenas, recursos, tools y tablas de audio; se borran 1640 archivos (packs crudos, 1211 de items, 246 potions, frames y tiles sin uso, `.DS_Store`). Quedan 351 archivos y 0 rutas `res://assets/` rotas; `docs/assets.md` nuevo y `.local/` en `.gitignore`. Rama `feat/assets-cleanup`, sin F5.


## 2027-01-02 - Auditoría visual de los bosses de vacío y fuego (T-0216, T-0217)

- Investigación con capturas reales de los 5 bosses (`tools/boss_shot.gd`, Godot 4.7.2, 1920×1080) comparando vacío y fuego con hielo/electricidad/veneno; selección antes/después en `docs/boss-audit/` y análisis en `docs/boss-fx-audit.md`.
- **Fuego**: nuevos `flame_wave.gd` (carril+sello+chevrones y muro en dos capas a 300 px/s) y `flame_pillars.gd` (sello completo con columna de calor, columnas altas en dos capas, golpe por huella sin error de física); `ember_orb.gd` con halo/estela/guía y charco siempre en el suelo; `ember_puddle.gd` con sello reforzado y parche de 38 px; ráfagas con parche de `SpriteFusionFire`; fuera la tira `heat` de la arena (línea punteada flotante). Balance y tiempos de daño mantenidos.
- **Vacío**: `SpriteFusionHolyLight` reescrito al estilo pixel-art (sello y columna guía visibles, haz con núcleo blanco/vetas/aura, anillo de choque, púas, chispas y quemadura) con la misma paleta, radio 34, daño 24 y reserva de calidad baja.
- Docs: `enemies.md`, `fx.md`, `boss-fx-audit.md`, `boss-audit/README.md`; tickets T-0216/T-0217 en `resueltos/`. Queda fuera el brillo del agujero negro por debajo del suelo (WIP ajeno en `wizard_black_hole.gd`) y el F5 manual.

## 2027-01-02 - Barra del ciclo día/noche y spawn detrás de la zona llana (T-0222, T-0223)

- HUD: `UILayer/CycleBar` (100×7) bajo `DayLabel`, con `DayNightCycle.cycle_progress()` e `in_night_half()`; variaciones `HudCycleBar` (oro de día) y `HudCycleNightBar` (azul de noche) en `game_theme.tres` (T-0222).
- Mundo: `WorldGenerator.spawn_back_tiles` (8), `spawn_tile_x()` y `spawn_world_x()` colocan jugador, arbusto del spawn y el 0 m en la columna 42 (`x = 680`) sin cambiar el terreno; cámara del menú a `(680, 773)` (T-0223).
- Docs: `ui.md`, `world.md`, `decor.md`, `player.md`; `tools/ui_probe.gd` comprueba las dos variaciones nuevas. Comprobado con Godot 4.7.2 y capturas.

## 2027-01-01 - Ayuda: GIFs suavizados y nuevas secciones de Días, Estructuras, Jefes y Objetos (T-0221)

- Los 9 GIFs/previews de `HelpPanel` (176×96, 12 fps) se generan con `tools/help_gifs.py` usando fundidos de borde, movimiento periódico/easing, muertes con partículas y desvanecido, iconos que aparecen dentro de su hueco (sin cruzar el HUD) y transiciones de guardado con fundido a oscuro; barras de vida y estamina de enemigos/jefes se vacían suavemente.
- `help_days` (ciclo 5 min día / 3 min noche, `DAY 1`→`DAY 2` y barra de ciclo), `help_structures` (castillo con F, mazmorra/escaleras con F, puesto de mercader + caja), `help_bosses` (aviso rojo, columna de fuego, combo, parry y drop exclusivo) y `help_items` rehecho (consumibles, pasiva y botín; sin tienda) se añaden como sheets 30/24 frames + `.import` y GIFs en `docs/`.
- `HelpPanel` pasa a 9 tarjetas en orden Goal, Controls, World, Days, Structures, Combat, Bosses, Items y Saves; `game_settings.gd` añade claves EN/ES `help.days_*`, `help.structures_*`, `help.bosses_*` y reformula `help.world_body` e `help.items_*`. La tienda se documenta en Estructuras y solo se afirma que las pasivas exclusivas confirmadas (Venom Bloom, Storm Capacitor) caen siempre de su jefe.
- `docs/ui.md` actualizado. **Limitación:** F5 pendiente (sin Godot en el entorno); revisados frames/bucles con PIL y validación estática de escena/claves/assets. Rama `feat/help-visual-2`, mergeada en `fusion/test-ruben`.

## 2027-01-01 - Ayuda del menú: jerarquía visual y GIF de ejemplo por sección (T-0220)

- Feedback de Ruben tras F5 de T-0219: `SectionTitle` medía 13 px y `DialogBody` 16 px, así que los títulos de sección salían más pequeños que el cuerpo; la guía era un muro de texto sin apoyo visual.
- `resources/ui/game_theme.tres`: variaciones propias `HelpPanelTitle` (28 px), `HelpSectionTitle` (**20 px, dorado**), `HelpBody` (14 px) y `HelpCard` (tarjeta con borde y padding), sin estilos inline.
- `scenes/ui/help_panel.tscn`: panel 744×408 con cabecera, subtítulo EN/ES (`help.subtitle`), scroll y seis tarjetas (objetivo, controles, mundo/progresión, combate, objetos/tienda y guardado) con vista animada 176×96 a la izquierda y texto a la derecha; `Back`/Esc y foco se mantienen.
- `scripts/ui/help_preview.gd` (`class_name HelpPreview`): reproduce una tira horizontal de 24 frames a 12 fps mediante `AtlasTexture`, filtro nearest y solo mientras es visible (Godot no reproduce GIF de forma nativa).
- `tools/help_gifs.py`: generador reproducible con PIL que usa sprites del juego (héroe, slime, iconos) para crear los seis spritesheets `assets/ui/help/help_*_sheet.png` y sus GIF equivalentes `docs/ui-help-*.gif` (176×96, 12 fps, bucle).
- `scripts/game_settings.gd`: clave `help.subtitle` EN/ES. `tools/ui_probe.gd`: cuatro variaciones nuevas y tamaño 744×408. `docs/ui.md`: sección Help actualizada con los GIFs.
- Rama `feat/help-visual`, mergeada en `fusion/test-ruben`. Sin F5 (no hay binario de Godot en el entorno del agente): GIFs revisados con PIL, `git diff --check` y revisión estática de escena/tema/script.

## 2027-01-01 - Menú principal: botón de ayuda / guía del juego (T-0219)

- Nuevo `HelpPanel` (`scenes/ui/help_panel.tscn`, `scripts/ui/help_panel.gd`): modal 700×400 con el tema compartido y guía con scroll en EN/ES (`help.*` en `GameSettings.TRANSLATIONS`) sobre objetivo, controles, mundo/progresión, combate, objetos/tienda y guardado; `Back` o Esc cierra y emite `closed`.
- `scenes/main_menu.tscn` + `scripts/ui/main_menu.gd`: botón **Help / Ayuda** entre Settings y Quit, apertura/cierre con retorno de foco a Help y separación del VBox a 10 px para caber a 768×432 con Continue visible.
- `tools/ui_probe.gd` comprueba `help_panel.tscn` (700×400); `docs/ui.md` actualizado. Rama `feat/menu-help`, mergeada en `fusion/test-ruben`. Sin F5 (no hay Godot en el entorno del agente).

## 2027-01-01 - Rendimiento de FX y juego con prueba de fuego (T-0218)

- `scripts/fx.gd`: presupuestos de nodos vivos escalados por calidad (`MAX_BLOOD_SPRAYS` 14, `MAX_POISON_FX` 8, `MAX_NUMBER_LABELS` 48, `MAX_BURST_NODES` 120); al superarlos se omiten nuevos sprays/charros/números/ráfagas, manteniendo daño, hitboxes, drops, estados y sonido.
- `SpriteFusionBlood` redibuja a 30 fps (10 fps cuando solo quedan manchas secándose); `PoisonFan`, `PoisonAura`, `SpriteFusionPoison`, `SpriteFusionEmbers`, `PickupSparkles` y `StormCharge` a 30 fps; crackle eléctrico a 15 fps; `PoisonFan` cachea dimensiones de canvas.
- Límites de carga: auras de veneno enemigas 24/12 (Alta/Baja), nodos `lightning_fx` 24, estrellas de impacto 6 por cadena; `SpriteFusionRain` cachea densidad de bioma por columna de 16 px.
- Escenario reproducible y notas en `docs/performance.md` (índice de `AGENTS.md` actualizado). Rama `fix/perf-fx`, mergeada en `fusion/test-ruben`. **Medición real de FPS pendiente de F5** por no haber binario de Godot en el entorno del agente.

## 2026-12-27 - PR #20 integrada en fusion/test-ruben: agarres al 20 %

- Mergeada la PR #20 (`feat/more-grabs`: hombre lobo, sapo, magos jefe, agarres aleatorios y look God of War); el único conflicto era este changelog.
- `grab_chance` de todos los que agarran, jefes incluidos, baja de 0.35 a **0.20** (20 % por oportunidad de ataque); siguen sin poder salir en el primer ataque ni dos seguidos. `docs/enemies.md` y `tools/grab_probe.gd` al día. Sin F5.

## 2026-12-24 - Parry al frente de la pose de guardia y controles remapeables (T-0214)

- `PARRY_FX_OFFSET` pasa de `(-5, 2)` a `(4, 2)` y sigue espejándose con la mirada:
  el estallido y el arco quedan delante del escudo de la pose `defend`.
- `project.godot` añade las acciones `attack` (clic izquierdo) y `guard` (clic derecho y E);
  `player.gd` las usa en lugar de teclas/botones fijos.
- `GameSettings` y `SettingsPanel` permiten remapear `attack` y `guard` a teclas o botones
  de ratón (códigos negativos, captura en `_input`, textos EN/ES); `Reset keys` restaura
  los valores por defecto.
- `tools/parry_shot.gd` poses la animación `defend` y usa el ancla real. Capturas propias,
  panel (11 filas) y remapeo en memoria verificados; sin F5 manual.

## 2026-12-24 - Parry: efecto un poco por delante del personaje (T-0213)

- `PARRY_FX_OFFSET` pasa de `(0, 2)` a `(-5, 2)` y se espeja con la dirección a la que
  mira el jugador mediante `_parry_fx_position()`; parry, bloqueo y aviso de ventana de
  guardia comparten ancla.
- `tools/parry_shot.gd` usa el ancla real y guarda capturas en la caché del sistema
  (`godotsintesi_parry/`), apta para Windows y Linux.
- Capturas 1×/2× y en ambos sentidos revisadas; `fx blocks/parries spawned` y la
  comprobación de guardia pasan (parry 100 → 100; bloqueo 100 → 100 y estamina 100 → 60).
- `docs/fx.md` actualizado. Sin F5 manual.

## 2026-12-24 - Storm Capacitor: cargas liberadas sin error (T-0212)

- `StormChargePassive` lee `_charges.get(...)` sin tipar en `on_update`,
  `_apply_charge`, `_remove_charge` y `_has_charge`: si una carga quedó liberada
  porque su enemigo desapareció sin emitir `died`, la asignación tipada fallaba
  antes de `is_instance_valid` y el tick siguiente la borra.
- `docs/passives.md` actualizado. Sin F5.

## 2026-12-24 - Pantalla de muerte: salir al título (T-0211)

- La pantalla de muerte ya no ofrece salir del juego: queda un único botón
  **Salir al título** (`Exit to title`) que despausea y carga `scenes/main_menu.tscn`.
- Se elimina el botón `Quit`, su handler `_quit()` y la clave `death.quit`.
- `docs/ui.md` actualizado. Sin F5.

## 2026-12-18 - Límites de dificultad aumentados (T-0210)
## 2026-12-18 · 2026-12-21 — Agarres nuevos (T-0211)

- Agarres aleatorios: el primer ataque de un enemigo nunca es agarre y nunca hay dos seguidos;
  todos al 35 % (pedido por Renzo el 2026-12-21, antes 15 % por T-0208), jefes incluidos.
- Nuevos agarres: hombre lobo (salto y te tumba, `REACT`), sapo (lengua, `PULL`) y los 5 magos
  jefe (agarre telequinético, `SEQUENCE` de 6 teclas, solo si estás pegado a él).
- Look tipo God of War: botones redondos dorados, viñeta roja y barras de cine (`CinematicBars`).
- Debug: F1-F9 invocan enemigos. Fix: el prompt del agarre no falla sin escena actual.
- Los remates con Q (Renzo no los quiere de momento) quedan aparte en la rama `feat/finishers`;
  andar con escudo se probó y se descartó.


- Cantidad de enemigos por trozo: tope de `enemy_ramp_max_multiplier` sube de ×2,0 a
  **×10,0** (rampa lineal +0,05 por trozo desde ×0,5, alcanzado en el trozo 191,
  ~48 km).
- Salud/daño de enemigos: se quita el tope total. El factor de distancia pasa a
  `exp(km / 30)` (cerca de ×1 hasta ~30 km, muy notable a partir de ahí); días
  +6 % por día sin tope; noche ×1,15. Sin tope total.
- `tools/progression_probe.gd` actualizado. Rama `feat/dificultad-limites-mas-altos`,
  mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — QTE de agarre raro (T-0208)

- `grab_chance` 0.35 (orc) y 0.3 (skeleton, slime, viking) → **0.15** en los cuatro
  enemigos que agarran: 15 % por oportunidad de ataque, con el enfriamiento de 8 s y los
  3.2 s iniciales sin agarre intactos. `docs/enemies.md` actualizado. Rama `feat/qte-raro`,
  sin F5.

## 2026-12-18 — FX de veneno de Venom Bloom según Sprite Fusion (T-0209)

- `PoisonFan` rehecho con el aspecto de la receta `poison` de Sprite Fusion (gas tóxico
  dibujado como humo en capas, burbujas pixel con aro/brillo/pop, gotas con gravedad y
  motas brillantes; 8 tonos ácidos y Bayer). Dura 0.95 s.
- **Fuera la cuña y el arco exterior**: ya no hay marcador que indique dónde irá el
  veneno; el gas marca el área. Alcance 9 m, ±65°, 11 burbujas y veneno 4 dps / 4 s sin
  cambios; sigue respetando Calidad gráfica.
- Docs (`fx`, `passives`) y vault al día. Rama `feat/fx-veneno-receta`, mergeada en
  `fusion/test-ruben`. Sin F5.

## 2026-12-18 — KP . abre el selector de objetos debug (T-0206)

- `DebugItemPicker` (`scenes/inventory/debug_item_picker.gd`): panel en pausa con todos
  los `.tres` de `resources/` en rejilla (8 columnas, scroll, nombre/descripción al
  pasar el ratón); clic en uno lo da con `Inventory.debug_give_item()` y mantiene el panel
  abierto; Esc o `KP .` lo cierra.
- `DebugTools`: `KP .` abre/cierra el selector; `Ctrl+.` conserva el salto al castillo.
- `Inventory`: fuera las listas aleatorias y `KP 1` / `KP 2`; `KP /` sigue vaciando todo.
- Textos EN/ES, `docs/items.md`, `docs/player.md`, `docs/ui.md`, `docs/passives.md` y
  `README.md` al día. Rama `feat/debug-item-picker`, sin F5.

## 2026-12-18 — Ajustes de Venom Bloom y Storm Capacitor (T-0207)

- **Venom Bloom**: el abanico sale al empezar la estocada (tercer golpe), acierte o
  falle, una vez por estocada. Alcance 11,25 → **9 m** (20 % menos); ±65° y 11 partículas
  iguales. Ya no usa `on_player_melee_hit()`.
- **Storm Capacitor**: proyectiles cada **1 s** (antes 1,5 s); nunca apuntan a enemigos
  con carga ni a un objetivo al que ya vuela otro proyectil; si el objetivo gana una
  carga en vuelo, el impacto no la renueva. La cadena pulsa cada **1 s**
  (`chain_interval_seconds`) mientras haya cargas a 10 m o menos.
- Recursos, textos EN/ES, docs (`passives`, `items`, `enemies`, `fx`) y vault al día.
  Rama `feat/objetos-boss-ajustes`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — `fusion/test-ruben` fusionado en `main` (petición de Ruben)

- `origin/main` (PR #19: movimiento y agarres) entra primero en `fusion/test-ruben`.
- Conflictos resueltos en `scripts/player.gd` (firma `_apply_damage` con `attacker_position`
  + bloqueo por agarre) y `scripts/fx.gd` (`parry` con `aim`, `text` y hitstop del jugador).
- `enemy_grab.gd` pasa el texto de escape como cuarto argumento de `fx.parry()`.
- `fusion/test-ruben` mergeado en `main` y publicado. Sin F5.

## 2026-12-18 — Dificultad lineal con topes (T-0205)

- **Cantidad de enemigos** (`WorldSpawns.enemy_count_multiplier`): lineal desde ×0.5,
  +0.05 por trozo (`enemy_ramp_per_chunk`) y tope ×2.0 (`enemy_ramp_max_multiplier`),
  alcanzado en el trozo 31 (~8 km). Fuera la multiplicación por `1.06^(km)`.
- **Salud y daño** (`EnemyBase.difficulty_for`): `min(1 + 0.02×km, 2.0) ×
  min(1 + 0.06×días, 1.40) × (1.15 noche)`, con **tope total ×2.5**; antes era
  `1.06^(km) × 1.25^días × 1.15` sin tope.
- `world_generator.gd`/`world_spawner.gd`: rampa por defecto 0.05 y tope 2.0.
- `tools/progression_probe.gd` actualizado a la nueva fórmula y tope.
- Docs (`enemies`, `world`) y vault al día. Rama `feat/dificultad-lineal-topes`,
  mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Parry: encaje del impacto al sprite del jugador (T-0201)

- Ajuste pedido por Ruben: el impacto se veía demasiado subido y grande respecto al
  sprite del jugador. `SpriteFusionParry.size` 1.0 → 0.7 (rango 0.4–2.0) y `fx.parry()`
  lo fija en 0.7; estrella, arco, anillo y brasas guardan la proporción del personaje.
- `player.gd`: `PARRY_FX_OFFSET = (0, 2)` para parry, bloqueo y aviso de ventana (antes
  -26 px, por encima del sprite); el `PARRY!` del jugador pasa a -26 px desde el ancla y
  `tools/parry_shot.gd` se alinea con el nuevo punto.
- Capturas de `tools/parry_shot.gd` (1×/2×, cian, ventana, bloqueo y ruta real) revisadas
  por el agente opencode. Docs (`fx`, `player`), ticket T-0201, estado y bitácora al día.
  Rama `fix/parry-fx-fit`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Ajustes del boss de hielo y arena nevada (T-0204)

- `ice_wizard.gd`: orbe único (140 → **60 px/s**, `burst_count = 1` forzado en
  `_shoot_burst()` y en `ice_wizard.tscn`) y nova más lenta (`nova_charge` 0.8 → **1.8 s**).
- `frost_orb.gd`: velocidad 60 px/s y duración 6.0 s para mantener alcance.
- `ice_crystal.gd`: sin círculo de aviso; ahora marca el sitio con `TelegraphSparkles`
  (30 estrellas de hielo pixeladas que suben y se desvanecen, Calidad gráfica Alta).
- `ArenaSnow` (`scripts/structures/castle/arena_snow.gd`): manta de nieve en suelo,
  masas laterales y almenas de puertas; `_update_arena_snow()` en `dungeon_generator.gd`.
- `_spawn_arena_atmosphere()`: nevada fuerte en hielo (170 copos, más grandes, viento).
- Docs (`enemies`, `fx`, `dungeon`) y vault al día. Rama `feat/hielo-ajustes-ruben`,
  mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Lluvia siempre en el cementerio (T-0203)

- Receta MIT `rain` de Sprite Fusion guardada en `assets/vfx/spritefusion/rain.ts` y
  portada a `scripts/world/spritefusion_rain.gd` (`SpriteFusionRain`, world space):
  gotas inclinadas en tres profundidades (230/120/34), coronas y anillos en el suelo,
  gotitas de salpicadura y niebla baja junto al suelo; sigue el suelo real por columna.
- `Biome.rain_density` nuevo (0 por defecto, cementerio 1.0), mezclado en la transición
  por `WorldBiomes.rain_density_at_world_x()` y `WorldGenerator.rain_density_at_world_x()`.
- `BiomeParticles` añade el quinto emisor `rain`, independiente de hojas y niebla; se
  oculta con el clima dentro del castillo y en calidad Baja reduce gotas y niebla.
- Docs (`fx`, `biomes`, `world`), README de recetas y vault al día. Rama
  `feat/lluvia-cementerio`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Objeto exclusivo del boss de veneno: Venom Bloom (T-0202)

- **Venom Bloom** (`resources/venom_bloom.tres`, icono `assets/items/iconos/poisonW.png`,
  calidad `Boss`, 100 % del Wizard of the Rot): pasiva que, cuando la **estocada**
  (tercer golpe) hace daño a un enemigo, lanza **una vez por estocada** un abanico de
  veneno hacia delante de **11,25 m** y **±65°** (11 partículas). Todo enemigo dentro del
  cono recibe **4 dps de veneno durante 4 s**, sin daño directo. Medidas en metros.
- `scripts/collectables/VenomBloomPassive.gd` (nuevo): cono sobre el grupo `enemies` con
  `apply_poison`; ignora cajas y objetivos que no son enemigos; el VFX se salta en
  Calidad baja.
- `scripts/fx/poison_fan.gd` (nuevo `PoisonFan`): cuña de gas, arco exterior y burbujas
  del recetario `poison` de Sprite Fusion.
- Gancho nuevo `on_player_melee_hit(target, step, direction)` en `PassiveItems` /
  `PlayerPassives`, llamado desde `player.gd::_deal_damage()` tras `take_damage`; los
  proyectiles no lo disparan.
- `scenes/enemies/poison_wizard.tscn`: `item_drops` con Venom Bloom al 100 %; debug KP2 y
  textos EN/ES en `game_settings.gd`.
- Docs (`passives`, `items`, `enemies`, `loot`, `fx`) y vault al día. Rama
  `feat/objeto-boss-veneno`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Fix parser de StormChargePassive (T-0199)

- `StormChargePassive.gd` (extiende `Resource`) llamaba a `get_tree()` directamente y
  Godot fallaba al parsear; ahora usa `_scene_tree()` a partir de `_player.get_tree()` y
  comprueba nulos en `_find_target`, `_world_parent` y `_vfx_enabled`.
- Rama `fix/storm-passive-parser`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Parry: impacto direccional, aviso de ventana y bloqueo diferenciado (T-0201)

- `scripts/fx/spritefusion_parry.gd`: capas direccionales por `aim` (arco de guardia ~90°
  a 0.22 s, líneas de rechazo, anillo 0.20 s, esquirlas, chispas con estela y brasas);
  estrella de 4 frames alineada con el golpe.
- `scripts/fx/parry_cue.gd` (nuevo): `ParryCue` para el aviso persistente de la ventana
  (arco que se cierra en 0.2 s) y el bloqueo normal (arco acero de 0.15 s sin flash).
- `scripts/fx.gd`: `parry(pos, tint, aim)` con `PARRY!` y pop, sacudida/flash por rol y
  hitstop de 2 frames solo en el jugador; `parry_ready(..., duration)` y `block()` nuevos;
  `_number()` con escala opcional; `_hit_stop(frames)` parametrizable.
- `scripts/player.gd`: dirección del atacante, destello dorado y retroceso de 2-3 px al
  parar, `block()` en bloqueo normal; sin tocar daño, ventana, cooldown ni estamina.
- `scripts/enemies/no_honour_warrior.gd`: apunta al jugador y acorta el aviso cian.
- Docs (`fx`, `player`, `enemies`) y vault al día. Rama `feat/parry-vfx`, mergeada en
  `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Objeto exclusivo del boss eléctrico: Storm Capacitor (T-0199)

- **Calidad nueva `Boss`** en `Items.quality` (`Normal` / `Rare` / `Boss`) con color cian
  exclusivo (`Items.quality_color()`) pintado en el nombre del inventario y del tooltip.
- **Storm Capacitor** (`resources/condensador_tormenta.tres`, icono provisional
  `lightningW.png`, textos EN/ES): pasiva que suelta el Wizard of the Storm al 100 %.
  `StormChargePassive` + `StormCharge` + `StormChargeBolt`: al golpear a un enemigo se le
  pega una carga de 6 s (una por enemigo, se renueva); cada 1.5 s busca al enemigo sin
  carga más cercano a 12 m y le dispara un proyectil a 30 m/s (50 % del ataque) que al
  impactar deja otra carga; al nacer una carga a 10 m o menos de otras se forma una cadena
  que golpea una vez (20 % del ataque, el doble con carga). Todas las medidas en metros
  (1 m = 16 px). VFX con `SpriteFusionLightning`; sigue Calidad gráfica (Alto/Bajo, T-0190).
- `scenes/enemies/electric_wizard.tscn` gana `item_drops` con Storm Capacitor al 100 %;
  `inventory.gd` lo añade al debug KP2. Docs (`passives`, `items`, `enemies`, `loot`, `ui`)
  y vault al día. Sin F5.
## 2026-12-18 — Nubes pasando de fondo en la arena del boss (T-0200)

- `arena_clouds.gd` (`ArenaClouds`): tres filas de `cloud.png` (24/42/64 px/s hacia la
  izquierda, opacidades 0.5/0.75/1.0) dibujadas en coordenadas de mundo sobre el cielo
  de la arena, con margen de 640 px por lado y culling por cámara; z = -5 después de
  `ArenaSky`, bajo `Back` (-4).
- `dungeon_generator.gd`: `_update_arena_sky()` crea y configura `ArenaClouds` con el
  suelo de la arena y los bordes interiores de la sala. Las montañas y bosques del
  parallax del mundo siguen ocultos por el cielo de la arena.
- Docs (`dungeon`) y vault al día. Rama `feat/nubes-fondo-arena`, mergeada en
  `fusion/test-ruben`. Sin F5.

## 2026-12-18 — Hielo: orbe lento azul con estela y trayectoria (T-0198)

- `frost_orb.gd/.tscn`: proyectil azul recolor del orbe brillante de `poison_orb`
  (píxeles + halo, estela de partículas y línea `Line2D` de trayectoria), vuelo recto a
  140 px/s, 4 de daño y `apply_freeze()` al impactar; 3,5 s de vida, guardia/parry/golpes
  lo rompen.
- `ice_wizard.gd/.tscn`: vuelve `projectile = frost_orb.tscn` (un orbe por disparo);
  rotación cristales ~35 %, orbe ~20 %, nova ~25 %, pinchos el resto. `frost_wave` sigue
  fuera. Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día. Sin F5.

## 2026-12-18 — Hielo: cristales en el mapa con congelación al salir (T-0196)

- `ice_crystal.gd`: clúster estilo charco de veneno (runa de 1.1 s, `SpriteFusionIce`
  `crystals` 3 s, máximo 3 activos, parry y muerte lo rompen). Al salir congela si el
  jugador está dentro; después solo hace 2 de daño cada 0.5 s sin congelar.
- `ice_wizard.gd`: nuevo cast de cristales (~40 %; nova ~30 %, pinchos el resto)
  colocado en el suelo bajo el jugador con `_ground_y_at()`.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día. Sin F5.

## 2026-12-18 — Hielo: sin proyectil, pinchos sin freeze y salto reducido (T-0195)

- `ice_wizard.gd/.tscn`: fuera la onda de escarcha (`frost_wave.gd/.uid/.tscn` borrados);
  la rotación queda nova (~30 %) o pinchos, más el repel heredado.
- `ice_spikes.gd`: los pinchos y sus cristales solo dañan; ya no congelan.
- `player.gd`: `_frozen` bloquea `_try_attack()`; el salto conserva solo un 5 %
  (`FREEZE_JUMP_FACTOR`) mientras está congelado y sigue rompiendo el bloque con 2-5
  saltos. `is_frozen_now()` expone el estado; `BowPassive.gd` no dispara congelado.
- `ice_nova.gd` mantiene `apply_freeze()` en su radio. Docs y vault al día. Sin F5.
## 2026-12-18 — Sin topes y teleport a 500 m (T-0196)

- `EnemyBase.difficulty_for()`: fuera el tope ×4; el crecimiento compuesto sigue sin límite.
- `WorldSpawns.enemy_count_multiplier()`: fuera el tope ×3 de enemigos (`enemy_count_max_multiplier` eliminado).
- Teleport: `distance` 8000 px (500 m); `teleport_forward()` salta al suelo del destino y refresca chunks. Textos EN/ES y docs al día. Sin F5.

## 2026-12-18 — Dificultad exponencial y más enemigos (T-0194)

- `EnemyBase.difficulty_for()`: `1.06^(km) × 1.25^días × 1.15 noche`, tope 4×.
- `WorldSpawns.enemy_count_multiplier()`: el ramp por chunk se multiplica por la
  dificultad de distancia y se limita a ×3 (`enemy_count_max_multiplier`).
- Docs (`enemies`, `world`) y probe de progresión al día. Sin F5.

## 2026-12-18 — Contador de día en el HUD (T-0193)

- `DayNightCycle`: señal `day_changed(day)` y `current_day()` (1-based, empieza en 1).
- HUD: `UILayer/DayLabel` a la izquierda del contador de metros, `HudMeter`, clave
  `hud.day` (`DAY %d` / `DÍA %d`), se refresca al cambiar de día y de idioma.
- Docs (`ui`, `world`) y vault al día. Sin F5.

## 2026-12-16 — Mago eléctrico: cadena visible antes del daño y nube sin cortes (T-0184)
## 2026-12-18 - Las nubes vuelven a verse sobre el fondo oscuro (T-0198)

- `spritefusion_lightning.gd`: `CLOUD_DEEP` (0.008, 0.006, 0.02) para
  `_draw_storm_backing()` en vez de `CLOUD_BACK`; los puffs y sus bordes vuelven a leerse
  contra el fondo casi negro, que sigue tapando todo lo de arriba.
- Docs (`fx`) y vault al día. Rama `fix/nubes-visibles`. Sin F5.

## 2026-12-18 - Rayos más difíciles y cadena de cargas tras los rayos (T-0197)

- `electric_wizard.gd`: `strike_telegraph` 1.0 -> 0.35 s (ambas fases); la posición se
  guarda solo 0.35 s antes de cada rayo y el primer aro espera para que sigan cayendo a
  1.0, 1.5 y 2.0 s desde el pick. Cada rayo que cae deja una carga; al caer el tercero se
  conectan en cadena.
- `chain_nodes.gd`: modo live `setup_live()` / `add_charge()` / `connect_chain()`: solo
  cargas hasta conectar, luego arcos y aviso de `telegraph_time` con descarga normal.
- Docs (`enemies`, `fx`) y vault al día. Rama `feat/rayos-cadena`. Sin F5.

## 2026-12-18 - El dash del mago eléctrico no hace daño (T-0195)

- `electric_wizard.gd`: fuera `dash_damage` y el golpe del dash; el cuerpo desliza sin
  dañar. Nuevo `is_harmless_contact()` = `_dash_active`.
- `enemy_base.gd`: `is_harmless_contact()` por defecto `false`. `player.gd`:
  `_update_body_contact()` salta el contacto si el cuerpo es inofensivo ahora mismo.
- Docs (`enemies`, `fx`, `player`) y vault al día. Rama `feat/dash-sin-dano`. Sin F5.

## 2026-12-18 - La nube de tormenta cubre todo el ancho y tapa lo de encima (T-0194)

- `electric_wizard.gd`: `_ensure_sky_cloud()` amplía el medio ancho de la nube a
  medio ancho de sala + 700 px (viewport, offset de cámara y radio de puff incluidos).
- `spritefusion_lightning.gd`: `_draw_storm_backing()` pinta masa oscura `CLOUD_BACK`
  opaca detrás y encima de los puffs en `Mode.CLOUD`; no se ve cielo por huecos ni por
  arriba de la nube.
- Docs (`fx`, `enemies`) y vault al día. Rama `feat/nube-todo-ancho`. Sin F5.

## 2026-12-18 - La cadena eléctrica daña también por la línea (T-0192)

- `chain_nodes.gd`: la descarga de la cadena del *Wizard of the Storm* quita 9 de daño
  también si los pies del jugador están a `arc_half_width` (8 px) o menos de la línea
  entre dos puntos consecutivos; un golpe por descarga y sin doble golpe si pisa un
  punto. Guardia, parry e i-frames lo absorben igual.
- Docs (`enemies`) y vault al día. Rama `feat/cadena-electrica-dana`. Sin F5.

## 2026-12-18 - Césped animado oculto en calidad baja (T-0191)

- `swaying_grass.gd`: `_process()` oculta el nodo si `GameSettings.quality` es LOW
  (además de castillo/mazmorra), limpia los tallos doblados y no redibuja; al volver a
  Alta reaparece solo.
- `docs/fx.md` y vault al día. Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 - Efectos opcionales atados a la calidad gráfica (T-0190)

- Petición de Ruben: los ajustes de efectos de veneno, luciérnagas de noche, efectos
  eléctricos y efectos de jefes elementales no deben ser casillas aparte; se activan y
  desactivan todos a la vez con Calidad gráfica (Alta los dibuja, Baja los oculta).
- `vfx_settings.gd`: fuera las 4 propiedades, setters y claves `[vfx]`; quedan hojas y
  físicas VFX. `fx.gd`: `_high_quality_fx()` alimenta `poison/lightning/elemental_vfx_enabled()`.
  `fireflies.gd`: sólo visibles en calidad alta (consulta la calidad cada frame).
- `settings_panel.gd/.tscn`: fuera las 4 filas y callbacks; `game_settings.gd`: fuera sus
  claves de traducción. `tools/fireflies_shot.gd`: alterna calidad baja/alta.
- Docs (`ui`, `fx`, `enemies`) y vault al día. Rama `feat/cesped-bioma-rata-suelo`.
  Sin F5.

## 2026-12-18 - Rendimiento del mundo abierto: caché de conteos de bioma (T-0189)

- Medido en el juego real (ranura 0, Nieve): `swaying_grass.gd::_draw()` costaba
  36 ms/frame (20 fps); 34 ms eran `_biome_counts_at_tile()` recorriendo las 257
  casillas de la ventana de transición por cada tile visible y por frame.
- `world_biomes.gd`: `_biome_counts_at_tile()` cachea los conteos por `tile_x` en
  `_counts_cache` (tope 8192). Sonda tras el cambio: ~90 fps / 11 ms; el césped cuesta
  ~2,4 ms. Partículas de nieve ~3 ms, filtro ~0,4 ms, `day_night` ~0,4 ms.
- `docs/fx.md` y vault al día. Rama `feat/cesped-bioma-rata-suelo`. Sin F5 manual.

## 2026-12-18 - Césped con color de bioma y rata pegada al suelo (T-0188)

- `world_generator.gd`: `biome_color_at_world_x(world_x, channel = "grass")` expone la
  mezcla de `Biome.grass_color` que ya pinta el suelo.
- `swaying_grass.gd`: los cuatro tonos salen del tinte del bioma
  (`tint.darkened(1 - GRASS_SHADES[tone])`, sombras `[0.16, 0.24, 0.34, 0.46]`); sin
  mundo quedan los verdes de la receta. El césped cambia de color en cada bioma.
- `forest_rat.gd`: `Area2D` -> `CharacterBody2D` con gravedad, colisión solo con el
  mundo y `Area2D` hija para morder (máscara 12, como antes). Corre hacia la X del enemigo y sube
  escalones de 16 px con `_try_step_up()`; ya no vuela. `FEET_OFFSET` 31 -> 16 para que
  las patas caigan en el origen (suelo).
- `ForestForcePassive.gd`: castea la instancia a `Node2D`.
- Docs (`fx`, `items`, `passives`), `vault/items/fuerza_bosque.md` y vault al día.
  Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-17 - Mago de tormenta: guardado 0.5 s antes y optimización de rayos/nube (T-0187)

- `electric_wizard.gd`: `_spawn_strike()` arranca en `_pick_cast()` al elegir
  `CAST_STRIKE` (0.5 s antes del fotograma de impacto); `_perform_attack()` deja el caso
  como no-op. Guardados a 0.0, 0.5 y 1.0 s desde el pick; rayos a 1.0, 1.5 y 2.0 s.
- `spritefusion_lightning.gd`: redibujado acotado con `_redraw_wait` a 1/30 s (`REDRAW`)
  y nube en reposo a 0.1 s (`CLOUD_IDLE_REDRAW`), a 30 fps con aviso/destello/arcos y
  redibujado inmediato en `warn_sky()` / `flash_sky()`; `_draw_storm_clouds()` sin
  Dictionary por puff y con menos arcos por puff (~17 -> ~11); estelas de plasma/chispa
  con `draw_line` en vez de `_line` pixel a pixel.
- Docs (`enemies`, `fx`) y vault al dia. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 - Mago de tormenta: tres rayos en posiciones guardadas (T-0187)

- `electric_wizard.gd`: `_spawn_strike()` guarda la X del jugador (clamp a la sala) tres
  veces cada `strike_bolt_gap` 0.5 s (0.0, 0.5, 1.0 s) y crea un `LightningStrike` por
  punto con `strike_telegraph` 1.0 s (ambas fases), así que los rayos caen a 1.0, 1.5 y
  2.0 s en esas posiciones guardadas. Fuera `_second_strike()`, `strike_second_gap` y
  `strike_twice_in_phase_two`; fase 2 mantiene la papeleta extra de `CAST_STRIKE`.
- `lightning_strike.gd`: el VFX de cada rayo usa `strokes = 1` y `with_clouds = false`.
- `spritefusion_lightning.gd`: `play_strike(..., strokes = 3, with_clouds = true)`;
  `_build_strike()` limita los trazos a `_strike_bolts` y la nube local es opcional.
- Docs (`enemies`, `fx`) y vault al día. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 — Mago de tormenta: dash y nube fija en todo el cielo (T-0186)

- `assets/vfx/spritefusion/movement.ts` (MIT) y `SpriteFusionMovement`
  (`scripts/fx/spritefusion_movement.gd`): portado solo el kind `dash` (espera 0.12 s,
  deslizamiento con curva 1.6, fantasmas 12×30 cada 44 px, líneas de fricción, polvo,
  humo, chispas de derrape, marca en el suelo, aro de salida y glow azul); respeta el
  toggle **Lightning effects** y se libera 1.2 s tras el final.
- `electric_wizard.gd`: `CAST_DASH` (9) en el pool sin repetir seguido, exports
  `dash_damage` 12 / `dash_distance` 400 / `dash_time` 0.2, línea y mirada fijadas al
  elegir cast con tinte cian `DASH_TELL`; daño único por cruce de `hurt_rect()`.
  Nube persistente creada en `_ready()` bajo el padre de la arena con el ancho de la sala
  vía `clamp_x_to_hall`, liberada en `_on_death()`; aviso al elegir `CAST_STRIKE` y en
  cada rayo, destello con la señal `struck`.
- `spritefusion_lightning.gd`: `Mode.CLOUD`, `play_storm_sky(half_width)`, `warn_sky()`
  y `flash_sky()`; 4 capas de puffs escaladas al ancho de la sala y luz con foco en el
  objetivo que recorre toda la nube; `play_strike()` conserva su nube local.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al día.
  Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-16 - Mago eléctrico: cadena visible antes del daño y nube sin cortes (T-0184)

- `chain_nodes.gd`: los arcos de la cadena se lanzan en `_ready()` con los aros y se ven
  durante todo el aviso de 0.7 s; al hacer daño se relanzan 0.45 s con los impactos.
- `spritefusion_lightning.gd`: nube en 4 capas de puffs redondos (±620 px) con culling
  por cámara; fuera el rectángulo que la cortaba en vertical.
- Docs (`fx`, `enemies`) y vault al día. Sin F5.

## 2026-12-16 — Mago eléctrico: pulido de FX eléctricos, nube e impactos (T-0184)

- `spritefusion_lightning.gd`: rayos con horquillas recursivas y trazo grueso de tres
  pasadas + glow; partículas propias (gravedad, rebote, estelas, humo, polvo); `impact`
  de 1.6 s con estrella, esquirlas, anillo, puntos y arcos; `chain` con saltos entre
  puntos del suelo, discos, chispas y marcas; `crackle` con arcos cortos y glow. Nube del
  `strike` a escala de la receta y centrada en el punto de impacto, en 3 capas con arcos
  internos iluminados; cada rayo lanza un `play_impact()` en el suelo.
- `lightning_strike.gd`: aviso de 0.2 s y rayo visual lanzado en `_ready()` (cae con el
  cierre del aro y el daño, no un aviso tarde). `electric_wizard.gd`: `strike_telegraph`
  y de fase 2 a 0.2 s. `chain_nodes.gd`: impactos con rebote en el suelo.
- `scripts/fx.gd`: `damage_flash()` con `hold`/`fade`; flash del `strike` a 0.6·k con
  0.06 s de hold y 0.55 s de fade; `shock_screen()` a alfa 0.8, 0.3 s de hold y 1.3 s de
  fade. Docs (`fx`, `enemies`) y vault al día. Sin F5.

## 2026-12-16 — Mago eléctrico: relámpago del cielo y fuera el rayo horizontal (T-0184)

- `spritefusion_lightning.gd`: portado el kind `strike` de `lightning.ts`
  (`play_strike(at, hit_delay, seed)`): techo de nubes de tormenta, líder que baja,
  triple rayo desde el cielo, chispas y humo en el suelo, marca quemada y arcos que
  reptan. `SpriteFusionEnergy` se queda solo con `charge`.
- `lightning_strike.gd` (`LightningStrike`, nuevo): aro de aviso en el suelo 0,7 s
  (0,6 en fase 2), 14 de daño en 22 px a los pies y lanzamiento del rayo.
- `electric_wizard.gd`: `CAST_STRIKE` sustituye al beam (`_spawn_beam` y
  `_second_beam` fuera); exports `strike_*` y dos pasadas en fase 2. Borrado
  `electric_beam.gd/.uid`.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al día. Sin F5.

## 2026-12-16 — Césped en todo el mundo con físicas del jugador (T-0183)

- `swaying_grass.gd` (`SwayingGrass`, nodo `swaying_grass` en `game.tscn`): el césped
  de la receta sale de `Fireflies` a su propio nodo, visible de día y de noche en
  todos los biomas del mapa (se oculta con `is_unloaded()`), en z 0 detrás del
  jugador; los mechones se apartan y aplastan con un resorte amortiguado al pasar.
- `fireflies.gd` sin el césped ni código muerto; `docs/fx.md`, `docs/world.md` y
  vault al día. Sin F5.

## 2026-12-16 — Césped animado de la receta de luciérnagas (T-0182)

- `fireflies.gd`: portado el `grass` de `assets/vfx/spritefusion/fireflies.ts`
  (mechones de 2–11 px, 4 tonos, mecido por ruido, suelo real por tile). `GrassLayer`
  es hijo de `Fireflies` con z absoluto 0 para quedar detrás del jugador/entidades;
  misma noche, bosques, fade y toggle que las luciérnagas.
- `docs/fx.md`, `docs/world.md` y T-0182 al día. Sin F5.

## 2026-12-16 — Cajas: o monedas o consumible aleatorio (T-0181)

- `breakable_block.gd`: al romper la caja se lanza una moneda (50/50): o 1–3
  monedas o un consumible aleatorio del pool (garantizado), nunca ambos; fuera
  `item_drop_chance`. La tirada de pasivas de la caja sigue aparte.
- `docs/loot.md`, `docs/world.md` y T-0181 al día. Sin F5.

## 2026-12-16 — Inventario: fuera la línea amarilla de stats (T-0180)

- Inventario: eliminado el `Label` `ItemStats` del panel derecho, `_item_stats` y
  `_stats_text()` de `inventory_screen.gd`, la variación `ItemStats` del tema y las claves
  `inv.stat_*` de `game_settings.gd` (mostraban ceros o placeholders como `+%g px/s`).
- `docs/ui.md` y T-0180 al día. Sin F5.

## 2026-12-16 — Arena: laterales como muros sólidos con borde y base oscura (T-0179)

- `castle_painter.gd`: `_paint_flanks()` eliminado; los flancos son celdas sólidas en la capa
  `Walls`, autotiladas con el marco: borde superior y exterior continuando la esquina,
  cuerpo `SOLID_FILL` (25) y base totalmente oscura bajo la línea del suelo.
- El ladrillo rosa `STONE_BODY` queda solo en los torreones de las puertas y en el fondo de
  las plantas normales; `build_plain()` ya no registra `SOLID_FILL`.
- `docs/dungeon.md` y T-0179 al día. Sin F5.

## 2026-12-16 — Veneno: pulir burbujas y nube grande (T-0178)

- `poison_puddle.gd`: burbujas del telegraph 50 → 25; `poison_burst.gd`: 20/32 → 10/16.
- `poison_orb.gd`: nube grande 20 % menor (radio 58 px, `size` 1.12).
- `spritefusion_poison.gd`: más puffs de gas (26 en splash, emisión 0.20/frame), `spread`
  más cerrado, cuatro discos por puff con opacidades más bajas y variadas por `seed`.
- Docs (`enemies`, `fx`) y T-0178 al día. Sin F5.

## 2026-12-16 — Veneno: burbujas del recipe y orbe al suelo (T-0177)

- `poison_bubble_tex.gd`: burbuja con paleta, anillo y brillo del recipe `poison` de
  Sprite Fusion; `poison_puddle.gd` y `poison_burst.gd` la usan con rampa sólo alfa.
- `poison_puddle.gd`: fuera los `poison_tick` (cuadros 2×2) del telegraph; sólo burbujas.
- `poison_orb.gd`: el orbe apunta al suelo bajo el jugador (`ground_clearance = 0`) y
  estalla al tocarlo; fuera el `poison_tick` del impacto.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y T-0177 al día. Sin F5.

## 2026-12-16 — Veneno: burbujas del charco, explosión con expansión y nube de 6 s (T-0176)

- `poison_bubble_tex.gd` + `poison_burst.gd` (nuevos): burbuja pixel-art 9×9 y
  `PoisonBurst` (anillo expansivo + burbujas one-shot con `visibility_rect` amplio).
- `poison_puddle.gd`: el telegraph usa burbujas redondas en vez de cuadros 2×2.
- `poison_orb.gd` + `fx.gd`: cada explosión llama a `fx.poison_burst()`; la nube grande
  dura 6 s, radio 72 px y tamaño visual 1.4 (doble).
- `spritefusion_poison.gd`: canvas a 360×192 (offset -180, -176) para que la nube
  grande no recorte partículas; gotas del splash sin escalar como el recipe.
- `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y T-0176 al día. Sin F5.

## 2026-12-16 — Veneno: orbe grande, nube de Sprite Fusion y spawn del charco (T-0175)

- `poison_orb.gd`: hitbox de 4 px (×1.65 en orbes grandes), estallido 8 px antes del
  suelo con `GroundProbe.cast_down`, 20 % de orbes grandes y más brillantes, nube
  dañina de 2 s con doble dps (8) y línea verde `Line2D` siguiendo la parábola.
- `spritefusion_poison.gd` + `fx.gd`: `play_cloud()` / `fx.poison_cloud()` portan el
  kind `cloud` de `poison.ts` (gas, gotas, burbujas, motas y mancha) para la
  explosión del orbe grande; `poison_cloud.gd` añade `draw_gas` para no duplicarlo.
- `poison_puddle.gd`: fuera el anillo brillante del telegraph; ahora partículas y
  burbujas de veneno repartidas por la zona de spawn.
- `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y T-0175 al día. Sin F5.

## 2026-12-16 — Veneno: orbe en parábola y explosión pequeña (T-0174)

- `poison_orb.gd`: el orbe vuela con gravedad hasta la posición del jugador en el lanzamiento,
  no hace daño directo y al morir (impacto, guardia, parry o golpe) deja una explosión
  pequeña con `fx.poison_tick()` y un `PoisonCloud` de 14 px / 0.45 s que sólo envenena 1 s.
- `poison_cloud.gd`: nuevo flag `deals_damage` para nubes que sólo aplican el estado.
- `poison_wizard.gd`: el charco de veneno nace en el suelo (`_ground_y_at`), sin el offset
  de -2 px que lo hacía flotar.
- `docs/enemies.md`, `docs/fx.md` y T-0174 al día. Sin F5.

## 2026-12-15 — Hielo: daño de pinchos, FX al suelo y freeze infinito por saltos (T-0173)

- `ice_spikes.gd`: la prueba de daño usa los pies del jugador (`_feet_offset`) en vez
  del origen (~27 px sobre el suelo), que con la tolerancia anterior nunca tocaba; un
  jugador de pie sobre la púa recibe los 9 de daño y el freeze.
- `ice_wizard.gd`: la nova nace en el suelo (`_ground_y_at`) en vez del centro del
  cuerpo del mago; ya no flota.
- `player_freeze.gd` + `spritefusion_ice.gd`: el caparazón usa la silueta real del frame
  actual del caballero (máscara de alfa en píxeles de mundo) en vez de un rectángulo,
  sigue al jugador con `follow_target` y estalla al romperse sin desaparecer de golpe.
- `player.gd`: `apply_freeze()` ya no caduca por tiempo; dura hasta romperlo con 2-5
  saltos aleatorios (`FREEZE_JUMPS_MIN/MAX`). La nova y `frost_wave.gd` usan el mismo
  freeze.
- `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y ticket T-0173 al día.
  `--check-only` limpio + probe headless OK; sin F5.

## 2026-12-15 — FX de bosses con recetas de Sprite Fusion (T-0172)

- Añadidas `ice.ts`, `fire.ts`, `embers.ts` y `fog.ts` (MIT) a
  `assets/vfx/spritefusion/` y nuevos ports `SpriteFusionIce` (spikes, nova,
  crystals, freeze), `SpriteFusionFire` (caja de fuego con rampa) y
  `SpriteFusionEmbers`.
- Hielo: pinchos, nova, ráfagas y congelación del jugador pasan a `SpriteFusionIce`.
  Fuego: aura (`embers`), ráfagas, charco (`fire`) y fuego oscuro de caballeros
  (`DARK_FIRE_RAMP`). Vacío: ráfagas con `fire` violeta. Veneno: charco con
  `SpriteFusionPoison` y esporas con `PoisonAura`. Sin tocar daño, tiempos ni toggles.
- Auditoría en `docs/boss-fx-audit.md` y resumen en `docs/fx.md`. Quedan sin
  receta `summon_portal`, `frost_wave`, `ember_orb`, `poison_orb` y
  `poison_cloud`. `--check-only` limpio + probe headless OK; sin F5.

## 2026-12-15 — Recuperado el agujero negro de Jorge en el boss de vacío (T-0165)

- `void_wizard.gd` lanza el agujero de `wizard_black_hole.gd`: **sale en el centro de la
  arena**, se queda quieto, atrae y al implosionar **el mago reaparece en el sitio de la
  explosión** (con partículas y sacudida) en vez de en la puerta de entrada. Solo se abre por
  debajo del 50 % con el `_pick_cast()` del base.
- El remolino ya no está congelado: `_bake_art()` hornea **16 frames** del `tex()` y
  `_draw_hole()` los reproduce a 0.09 s; siguen en vivo la escala de formación/colapso, el
  wobble, la sacudida, el flicker y el brillo. `LIFE` sube a 4.6 s. Se quita la persecución
  (`HOLE_SPEED`/`HOMING_RATE`).
- **Columna de fuego oscura restaurada**: `Cast.FIRE` vuelve a ser el hechizo del mago base
  (uno de los de Jorge); solo la runa estática desaparece. `docs/enemies.md` y el ticket
  T-0165 al día; `--check-only` limpio. Sin F5.

## 2026-12-15 — Integración de `enemy-changes` (Jorge) en `feat/tickets-abiertos`

- Fusionados los 7 commits de `origin/enemy-changes` sin perder los 91 locales de la rama: agujero negro y puerta-a-puerta del mago (`wizard_black_hole.gd/.tscn`, `WizardBlackHole` para no chocar con el `BlackHole` del mago de vacío), `Ctrl+2` abre la arena del castillo, `door_position()` en el generador, `debug_enter_top_floor()`, deriva lateral de `dark_fire_column`, ratas de *Forest's Might* con sprites y cadencia de 7 s, icono de Mucus Potion y pickups a 32 px (T-0138/T-0139 de Jorge).
- El teletransporte del mago queda activo s?lo con `shuttle_enabled = false`; en la arena manda el shuttle entre puertas. Docs (`dungeon`, `enemies`, `loot`, `player`) y vault resueltos a mano. `--check-only` en los scripts tocados; sin F5.

## 2026-12-15 — Nieve gradual 60 % más rápida, guardia +20 % y bloqueo -40 % estamina (T-0171)

- **Nieve** (`spritefusion_ambient.gd`): deja las marcas de 3.5 s y usa vida por columna
  independiente (`_snow_column_life`), con recuperación gradual en 15 s (`SNOW_PRINT_LIFE` =
  24 s de arena / 1.6); arena conserva sus 24 s y su propio diccionario.
- **Guardia** (`player.gd`): `guard_drain_per_second` pasa de 12 a 14.4 (+20 %). Un bloqueo
  frontal fuera de `parry_window` gasta `guard_block_stamina_fraction` (0.4 = 40 % de la
  estamina máxima) y rompe la guardia si la barra llega a 0; el perfect parry sigue igual.
- Docs `fx.md` y `player.md` al día; falta F5.

## 2026-12-15 — Contador de FPS con las debug tools activas (T-0170)

- `DebugTools._info_text()` añade `N fps` (`Engine.get_frames_per_second()`) a la segunda línea
  del aviso `DebugHint`, que se refresca cada frame; `debug.info` y `debug.info_unknown` (EN/ES)
  llevan el nuevo campo. Con las tools apagadas no se dibuja nada.
- Docs `player.md` y `README.md` al día; falta F5.

## 2026-12-15 — `KP .` dentro del castillo salta a la puerta de escaleras (T-0169)

- `DungeonGenerator.next_door_x()` devuelve la X de la puerta `exit` del piso actual (NAN sin pads).
- `DebugTools._teleport_to_castle()`: si hay castillo abierto (grupo `dungeon`) viaja a esa X con
  `_travel_to_x()`, que ya toma la altura de `ground_y_at()`; no entra ni sube sola. En el mundo
  sigue saltando a la siguiente puerta de castillo derecha.
- Docs `player.md` y `README.md` al día; falta F5.

## 2026-12-12 — bosses de fuego, hielo y vacío por bioma (T-0163 · T-0164 · T-0165)

- **Fire wizard / *Wizard of the Embers*** (`fire_wizard.gd/.tscn`, desierto): ropa naranja
  con `storm_robe.gdshader` (ventana 0.02–0.09), sin invocaciones. El `Cast.FIRE`
  usa `dark_fire_column` con `fire_mode` (rampa `FIRE`), 16 de erupción + 2 por tic, y en
  fase 2 una segunda columna a 90 px; el proyectil es `ember_orb.gd/.tscn`, 8 de daño, que
  deja un `ember_puddle.gd` (runa 0.6 s, brasas 2.2 s, 1 por tic de 0.45 s).
- **Ice wizard / *Wizard of the Frost*** (`ice_wizard.gd/.tscn`, nieve): ropa cian hielo
  (ventana 0.48–0.55), sin invocaciones ni congelación. `ice_spikes.gd` pone 4 marcas (5 en
  fase 2), 0.75 s de aviso, 9 de daño y `apply_slow(0.55, 1.2)`; `frost_wave.gd/.tscn` es la
  medialuna lenta, 4 de daño + slow.
- **Void wizard / *Wizard of the Void*** (`void_wizard.gd/.tscn`, cementerio): conserva los
  2 caballeros y el 75 %. `black_hole.gd` avisa 0.8 s mientras `Player.pull_towards` empuja,
  implosiona 12 en radio 42 px y en fase 2 repite a 0.9 s; `Cast.FIRE` es la misma runa con
  atracción 0, 14 de daño y una sola detonación. Abanico de 2 proyectiles.
- `DungeonGenerator._boss_scene_for()`: casos `Desert`, `Snow` y `Cemetery`; los cinco
  biomas tienen ya su variante.
- **Nuevo ajuste**: Ajustes → vídeo → **Elemental boss effects** (`VfxSettings.elemental_enabled`,
  `[vfx] elemental`) apaga el dibujo de los tres kits sin apagar daño, atracción ni tiempos.
- Docs `enemies`/`dungeon`/`fx`/`player` al día. Parseo y `.tscn` comprobados headless; falta
  el F5 de Ruben en un castillo de cada bioma.
- Los tres tickets quedan en `resuelto`.

## 2026-12-12 — F5 en bloque: 86 tickets cerrados (T-0082)

- **54 tickets que seguían en `revision`** pasan a `cerrado` y a `tickets/resueltos/`: interfaz
  (T-0101, T-0107, T-0124, T-0133, T-0143, T-0151, T-0166), mundo y castillo (T-0102, T-0108,
  T-0109, T-0110, T-0112, T-0113, T-0114, T-0115, T-0116, T-0117, T-0118, T-0119, T-0120,
  T-0123, T-0126, T-0127, T-0128, T-0134, T-0154, T-0168), jugador (T-0121, T-0122, T-0129,
  T-0131, T-0132, T-0135, T-0136, T-0142), efectos (T-0138, T-0139, T-0140, T-0144, T-0145,
  T-0146, T-0147, T-0149, T-0153, T-0155), enemigos y HUD (T-0152, T-0157) y audio y biomas
  (T-0158, T-0159, T-0160, T-0161, T-0162, T-0156).
- **32 tickets que ya estaban `resuelto`** en `tickets/resueltos/` reciben el mismo cierre:
  iconos e inventario (T-0069…T-0076), tienda (T-0078, T-0104…T-0106), mazmorra y guardado
  (T-0079, T-0080, T-0087…T-0100), T-0005, T-0006 y T-0167.
- Sin cambios de código: el trabajo ya estaba en `main`; este cierre es la verificación en
  bloque y la sincronización de vault, roadmap y estado.

## 2026-12-11 — la arena del castillo pierde el tejado y gana base oscura en los laterales (T-0168)

- **Sin tejado**: `CastlePainter._paint_solid_grid()` ya no añade la fila `top_row` del marco
  cuando `layout["arena"]`; el cielo sigue por encima de las dos columnas laterales.
- **Laterales con la base oscura del suelo**: `_paint_flanks()` mantiene `STONE_BODY` hasta la
  fila del suelo y pinta `SOLID_FILL` (25) por debajo, así que el ladrillo no sigue bajando por
  fuera de la línea del suelo. `build_plain()` registra ese tile para la capa `Back`.
- **Muros de puerta hasta el borde**: el parche de fondo de la puerta izquierda llega a la
  columna 0 y el de la derecha a `width - 1`, ya no son bloques flotantes de 5×6.
- Comprobado con capturas del probe de la arena (seed `4006017012`) desde los dos laterales y
  el centro; falta el F5 de Ruben.

## 2026-12-11 — fuera el checkout de ACE-Step 1.5: 29 GB recuperados (T-0167)

- El generador de la OST vivía fuera del repo (`~/Documents/programacion/personal/ACE-Step-1.5`,
  29 GB entre pesos, `.venv` y cachés) y el disco estaba al 95 %. Se borra entero: de
  **53 GB a 82 GB libres**.
- **Lo valioso estaba dentro y no versionado**: `ost_gen.py` y `make_loops.py` se copian a
  `tools/ace-step/` sin cambios, así que la cadena de generación y de corte ya vive en el repo.
  Las captions ya estaban en `docs/ost-prompts.md`.
- `docs/audio.md` explica dónde están ahora los scripts y cómo reponer el generador (clonar
  el upstream y bajar los pesos otra vez) si hay que regenerar algún tema.
- Hubo que parar `acestep-api.exe` (era el que bloqueaba `.venv` y su Redis local).

## 2026-12-11 — el español cubre todos los textos del juego (T-0166)

- **Objetos**: los 58 `.tres` siguen con `item_name`/`description` en inglés como reserva,
  pero el español vive en `GameSettings.TRANSLATIONS` (`item.<id>.name` / `.desc`) y las
  pantallas leen `Items.localized_name()` / `localized_description()`. Inventario, tooltip
  del suelo, filas de la tienda y el aviso `Bought %s` cambian de idioma.
- **HUD y castillo**: `POISONED`, `Floor N`, `Boss` y la barra `Boss N / N` tienen clave
  propia; `DungeonLayer` se relabela en `language_changed`.
- **Inventario**: la línea de stats (`+20 salud`, `Prob. crítico: +10%`, …) se construye
  con `inv.stat_*`; el preview abierto se refresca al cambiar de idioma.
- **Debug**: hint, inmortal, línea de posición y botón T-0054 traducidos.
- `tr_key_or()` cae al texto del `.tres` si a un objeto nuevo le falta la clave, así que
  nunca aparece una clave cruda en pantalla.

## 2026-12-11 · `opencode-jorge` · F5 de las ratas: suelo, animación y cadencia de 7 s (T-0138)

- **Suelo**: en la hoja las patas del ratón tocan la fila 31 de un frame de 32 px y el sprite estaba a `-8 px`, así que caminaba 23 px por debajo del suelo. Ahora `FEET_OFFSET = 31` (patas sobre el origen del nodo, que es el suelo), `SPAWN_OFFSET = (-18, 2)` a la altura del suelo del jugador y `_hug_floor()` con `GroundProbe.rest_surface()` (±20 px) para que abrace la pendiente en vez de cortar una colina; más lejos de 20 px sigue la línea recta al enemigo.
- **Animación**: el ciclo de 4 frames a 8 fps se avanza a mano desde `_physics_process` (`_advance_walk`), con el mismo tick que mueve la rata y solo mientras corre, así no puede quedarse congelado mientras el cuerpo se desliza.
- **Cadencia**: `interval` pasa de 15 s a **7 s** y el temporizador corre sin esperar a que muera la rata: sale una nueva cada 7 s aunque la anterior siga viva (antes el ciclo real era `interval + lifetime` = 23 s). `_rats` guarda las vivas para limpiarlas en `on_unequip`.
- **Rata blanca**: la lógica de la moneda está bien; a 1 % con 1 de cada 6 ratas blancas harían falta ~600 ratas. El usuario decide **mantener el 1 %**.
- Ficheros: `scripts/collectables/{forest_rat,ForestForcePassive}.gd`, `resources/fuerza_bosque.tres`, `docs/{passives,items}.md`, `vault/items/fuerza_bosque.md`, `vault/pasivas/arquero.md`, `vault/ideas.md`, T-0138. Rama `enemy-changes`, **F5 #2 pendiente**.

## 2026-12-11 · `opencode-jorge` · Los pickups del mundo miden todos 32 px (T-0139)

- **Collar de huesos arreglado**: el pickup de *Wolf Fang* (`Icon34.png`, 32×32) salía en el mundo a 64 px, el doble que el resto. `item_pickup.tscn` escala el `Sprite2D` ×2 pensando en los iconos de 16×16; ahora `ItemPickup._fit_icon_to_world_size()` fija `sprite.scale = 32 / max(textura)`, así **todo drop mide 32 px** sea cual sea su textura.
- Afecta también a los otros tres iconos de 32×32 (`Icon12` Wolf Claws, `slime potion.png` Mucus Potion, `sanguine_ruby` Sanguine Ruby), la misma lista que `docs/ui.md` ya había resuelto en los slots con `expand_icon` (T-0072). Los iconos de 16×16 siguen a ×2: sin cambio visual.
- Ficheros: `item_pickup.gd`, `docs/loot.md`, T-0139. Rama `enemy-changes`, sin F5.

## 2026-12-11 · `opencode-jorge` · Icono de Mucus Potion y ratas de Forest's Might (T-0138)

- **Mucus Potion** por fin con su arte: `resources/pocion_mocos.tres` pasa de `assets/items/Icon19.png` a `assets/items/slime potion.png` (32×32, aportada por el usuario).
- **Forest's Might** reescrito: la rata ya no sigue al jugador ni bloquea proyectiles. Sale cada 15 s, corre al enemigo vivo más cercano (`group enemies`), le pega **una vez** y sigue con el siguiente hasta agotar sus 8 s. Daño = `hitbox_damage * 0.05 + 3`, leído en cada mordisco para que los buffos de atque cuenten.
- Sprites nuevos de `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/` (6 pelajes, hoja 128×32 = 4 frames): `forest_rat.gd` monta el `SpriteFrames` con un `AtlasTexture` por frame, elige pelaje al azar y voltea el sprite al cambiar de sentido. **Todos los pelajes son iguales**; la única diferencia es la **rata blanca**, con 1 % de soltar una moneda (`coin.tscn`) al salir.
- Ficheros: `scripts/collectables/{ForestForcePassive,forest_rat}.gd`, `resources/{fuerza_bosque,pocion_mocos}.tres`, `docs/{passives,items}.md`, `vault/items/{fuerza_bosque,pocion_mocos}.md`, `vault/items.md`, `vault/pasivas/arquero.md`, `vault/ideas.md`, `vault/roadmap.md`, T-0138.
- Sin F5: los PNG de `force of nature/` aún no tienen `.import` (los genera el editor al escanear) y falta ver la rata correr, el mordisco único y el icono en el HUD.
## 2026-12-10 — salto al siguiente castillo en el numpad y tres fichas de boss

- **Debug**: `KP .` (y `Ctrl+.`) lleva al jugador a la siguiente **puerta de castillo**
  a la derecha sin parar en ruinas, tiendas ni campamentos.
  `WorldGenerator.next_castle_door_x()` filtra la estructura de la puerta por
  `CASTLE_DOOR_STRUCTURE_PATH` sobre los mismos 64 chunks que ya recorría KP3, y
  `DebugTools._teleport_to_castle()` reutiliza `_travel_to_x()`, así que el cuerpo cae
  sobre el suelo al lado de la torre y el prompt `F: enter` aparece. **No entra solo**:
  la puerta mantiene su regla de una visita por run (T-0134). Dentro del castillo no
  hace nada, porque el mundo está descargado.
- **Tickets**: T-0163 (*Wizard of the Embers*, fuego, desierto), T-0164 (*Wizard of the
  Frost*, hielo, nieve) y T-0165 (*Wizard of the Void*, agujeros negros y explosiones,
  cementerio) abiertos con propuesta de identidad, ataques, valores, FX y las preguntas
  que Ruben tiene que cerrar. Sin empezar: la tabla de T-0150 queda completa.
- **OST aprobada**: Ruben dio por buena la música el 2026-12-10, así que el F5 de
  T-0158 y T-0160 queda cerrado y sólo falta el merge de `feat/audio-ost`.

## 2026-12-10 — OST entera rehecha, sin flautas y con instrumentos fantásticos (T-0158, T-0160)

- **15 temas nuevos** (2 tomas de 240 s cada uno). Fuera los bancos genéricos:
  **huesos** en el desierto (marimba de costillas y mazas huecas sobre arena),
  **almas** en el cementerio (coro sin palabras que tararea un motivo de cuatro
  notas, cálido y pegadizo), **hielo y carámbanos** en la nieve, órgano y metal
  en el castillo, fiddle en el bosque rojo.
- **Ni una flauta**: eliminados todos los vientos de las captions (lista negra:
  flute, woodwind, clarinet, oboe, recorder, pipe, whistle). Los leads pasan a
  fiddle, cello, cristal, hueso, órgano y coro.
- Producción **hi-fi** pedida en la caption (wide stereo, transients nítidos, sin
  lo-fi ni retro): el pixelart no obliga a sonar retro.
- Cortados con la cadena limpia: bucles de ~3:55, -16 LUFS (día -3 dB).
- Captions exactas archivadas en `docs/ost-prompts.md` para poder reconstruir
  cualquier tema.

## 2026-12-10 — pradera contenida y OST sin ruido de radio (T-0158, T-0160)

- **Pradera rehecha**: fuera el colchón pastoral en Sol mayor con arpa, flauta y
  brisa. Ahora es un underscore contenido en **D menor a 88 BPM** (noche en A
  menor a 72): pad grave, pulso apagado y notas oscuras al fondo, sin melodía ni
  timbres brillantes. Sigue de fondo, pero ya no pide atención.
- **Fin del "ruido de radio"** en toda la OST: el modelo dejaba hiss/aire en las
  pausas y el `loudnorm` de una pasada subía ese floor ~5 dB en cada pasaje
  tranquilo porque era dinámico. Ahora la cadena es `afftdn` (12 dB, floor -42) +
  highpass 30 Hz + -1,2 dB en 320 Hz y **ganancia estática** a -16 LUFS (día -3
  dB, true-peak -1,5), encode q7. El prompt de producción pide mezcla limpia en
  vez de "warm analog".
- Los 29 bucles se re-cortaron desde los WAV existentes: la música es la misma
  salvo la pradera, el fondo de ruido baja ~15 dB allí y ~5 dB en el resto
  (medido en las pausas; falta oírlo en F5).

## 2026-12-10 — el bosque rojo estrena boss de tormenta (T-0161)

- **Wizard of the Storm**: el castillo de bosque rojo ya no cae al mago morado. La
  variante hereda cuerpo, fase al 50 %, teleport y portal, pero **no invoca**: sin
  caballeros no hay reducción del 75 % y el daño entra completo.
- **Ropa amarilla** por shader (`storm_robe.gdshader`) que remapea el violeta a
  amarillo conservando luces y sombras; el `modulate` multiplicativo no bastaba.
- **Kit**: cadena de 3 puntos eléctricos en el suelo (4 en fase 2, aviso 0,7 s, 9 de
  daño por punto), **beam** horizontal a la altura del pecho (aviso 0,7/0,6 s, 14 de
  daño, se salta o se sale del tramo, dos pasadas en fase 2) y bolt cargado (10 de
  daño) que aplica el **shock** de pantalla: un frame congelado, flash 0,2 s y
  fundido de 1 s, sin DOT. Guardia o parry lo apagan sin castigo. `Cast.FIRE` ya no
  sale y la nova de empuje se queda, en cian.
- **VFX**: `SpriteFusionLightning` (arcos, impactos, aura) y `SpriteFusionEnergy`
  (carga, beam) portados de las recetas MIT; `lightning.ts` guardada junto a
  `energy.ts`. Ajuste nuevo en vídeo: **Lightning effects**, que apaga el dibujo y
  el flash pero no el daño.
- Docs `enemies`, `dungeon` y `fx` al día. Sin F5: parseo, shader y aspecto quedan
  pendientes de que Ruben entre a un castillo de bosque rojo.

## 2026-12-10 — la OST entera de cuatro minutos y el bosque rojo rehecho (T-0158, T-0160)

- Los **15 temas** se regeneraron en ACE-Step SFT a 64 pasos con tomas de 240 s:
  los 29 bucles duran **3:54–3:57** (antes ~1:25 en los biomas y ~2:56 en los
  boss). Mismos nombres de archivo, así que `Music.GROUPS` no cambia.
- Cada caption pide un **arco** de cuatro minutos (entrada, desarrollo, medio más
  fino y vuelta) en vez de un ánimo plano, que es lo que hacía cansino un bucle
  largo.
- **Bosque rojo, enfoque nuevo**: fuera el colchón de día. Ahora es *ember folk*
  en 6/8 con un motivo de cinco notas de flauta sobre mandolina/charango, arpa
  de marco coja y cello drone — 88 BPM en D dórico de día y el mismo motivo a
  66 BPM en D menor de noche.
- Medido (no escuchado): dinámica p10–p90 de 7–21 dB y 1,2–2,4 ataques/s; ninguna
  toma vacía. Falta el F5 de Ruben.

## 2026-12-10 — los boss con groove y aire (T-0162)

- Los dos temas de boss se regeneraron como **groove**: `boss` a 112 BPM (D
  menor) y `boss_poison` a 108 BPM (G menor), con taiko/tom sincopado y
  silencios, motivo corto de cuerdas en vez de melodía y un arreglo que entra
  desde un pulso, rompe a drone y vuelve más pesado.
- Antes iban a 138/132 BPM con percusión continua y la energía no se movía en
  todo el bucle; ahora p10-p90 sube a ~13-20 dB y cada bucle dura ~2:56.
- Cada boss tiene **dos tomas** en `Music.GROUPS` que rotan entre peleas. Los
  cuatro `.ogg` cargan con `loop=true`.

## 2026-12-10 — día de fondo y una OST por boss (T-0160, T-0162)

- Las cinco pistas de **día** de los biomas se regeneraron como **música de
  fondo**: colchones sostenidos, drones y texturas, sin melodía protagonista,
  tempo más lento y dinámica baja. Nombres de archivo intactos; las tomas de
  noche no se tocan.
- **Cada boss tiene su tema**: el mago morado mantiene `boss` y *Wizard of the
  Rot* estrena `boss_poison` (132 BPM, sucio y húmedo). El boss declara
  `music_theme` y `game.gd` lo lee del nodo; una variante nueva solo necesita su
  grupo en `Music.GROUPS` y una línea en su `_init`.

## 2026-12-10 — shatter, sangre azul en fantasma, sin chispas en el slash y toad landing

- **Enemigos**: nueva propiedad `shatters` (incompatible con `has_blood`) para romperse en
  muchos pixeles (`SpriteFusionShatter`) en lugar de sangre; el esqueleto la usa. El fantasma
  ahora sangra azul en vez de no tener sangre. `fx.enemy_hit`/`enemy_death` aceptan `shatter`
  y `shatter_color`.
- **Slash**: se eliminan las chispas (sparks) del burst; quedan las virutas (shavings).
- **Toad**: ventana de gracia en el despegue para no quedarse congelado en el frame de
  aterrizaje.
- Docs `enemies` y `fx` al día. Sin F5.

## 2026-12-10 — una música por bioma, de día y de noche, y volumen de audio

- La OST pasa a **14 temas con dos variantes cada uno** (27 bucles): cada bioma
  tiene día y noche (`meadow`, `forest`, `cemetery`, `desert`, `snow`), más
  castillo, boss, tienda y menú. `Music` rota entre las dos tomas sin repetir la
  anterior.
- Modelo **`acestep-v15-sft` a 32 pasos** en vez del turbo de 8: el turbo era lo
  que sonaba áspero y cansaba; el SFT tarda ~20 s por tema de 90 s. Cadena de
  `make_loops.py` suave: corte de graves por debajo de 30 Hz y un pelín menos de
  agudos.
- **Volumen de música y de efectos en Ajustes** (columna Gameplay): dos sliders
  que escriben en los buses `Music` y `SFX` al momento y se guardan en
  `user://settings.cfg` (`[audio] music / sfx`). `GameSettings` crea los buses; el
  de SFX queda de momento sin sonidos que lo usen.

## 2026-12-10 — romper una caja en mitad de un golpe ya no cae el juego (T-0159)

- `breakable_block.gd` añadía el pickup y las monedas con `add_child()` desde
  `take_damage()`, dentro del callback de física: `Can't change this state while
  flushing queries`. Ahora el nodo entra y se coloca en diferido, como ya hacía
  `EnemyBase`.

## 2026-12-10 — música de la OST y gestor de audio (T-0158)

- Siete temas instrumentales generados en local con **ACE-Step 1.5** (RTX 4060,
  DiT 2B turbo, sin LM) y cortados en bucles alineados al compás: `title`,
  `world_day`, `world_night`, `cemetery`, `castle`, `boss` y `shop`, en
  `assets/audio/music/*.ogg` (48 kHz, import con `loop=true`).
- Autoload **`Music`** (`scripts/audio/music.gd`): dos `AudioStreamPlayer` con
  crossfade y un bus `Music` a -6 dB. `play()` es idempotente, así que el mundo
  puede pedir el tema cada segundo sin reiniciar el bucle.
- `game.gd` cambia de tema cada segundo según el contexto: boss y castillo
  dentro de la dungeon, cementerio por bioma y noche/día fuera. El menú pide
  `title` y la tienda `shop`.
- Bosque rojo, nieve y desierto reutilizan día/noche: los filtros, tintes y
  ambient ya los separan. Sin SFX, stingers ni sliders de volumen todavía.

## 2026-12-06 · arranque en fullscreen y dos errores del log (T-0101)

- El juego arranca en el modo de ventana guardado: `Fullscreen` cae a
  `WINDOW_MODE_FULLSCREEN` si el driver rechaza el exclusivo (D3D12/DXGI).
  Ojo: el fullscreen no se puede probar con el juego embebido en el editor.
- `GameSettings.get_instance()` ya no deja el nodo fuera del árbol cuando el panel
  de ajustes lo crea durante el `_ready` del menú: VSync, tope de FPS y teclas
  guardadas se aplican al arrancar de verdad.
- Los drops de enemigos añaden el pickup en diferido: se acabó el error
  `area_set_shape_disabled ... while flushing queries` al matar cerca del jugador.

## 2026-12-04 · `buffy` · HUD del castillo: el contador muestra el piso y bossbar (T-0157)

- Dentro del castillo el contador de metros pasa a mostrar `Floor N`; en la arena del
  boss se sustituye por una bossbar grande con la vida del boss, refrescada cada frame.
- `DungeonGenerator` expone `current_floor()`, `is_boss_floor()` y `boss()`.
- `game.gd` deja de sobrescribir el label mientras se está dentro del castillo.
- Sin F5.

## 2026-12-04 · `buffy` · Biomas un poco más pequeños y curación pequeña para no-consumibles (T-0156)

- **Biomas**: `min_biome_tiles` 512→384 y `max_biome_tiles` 2048→1536 en `scripts/world_generator.gd`.
- **Curación**: `fx.heal(..., big = false)`; si no es `big`, un pequeño burst verde del jugador
  en vez del nodo `SpriteFusionHeal`. `Player.heal(amount, big_fx = false)` propaga el flag.
  Sólo los consumibles (`consumable.gd`) pasan `true`; las pasivas siguen con el default.
- Docs `biomes`, `world` y `fx` al día. Sin F5.

## 2026-12-04 · `buffy` · Wizard of the Rot: boss de veneno del castillo de pradera (T-0152)

- **El castillo ya sabe su bioma**: `DungeonLayer.enter()` lee `biome_at_world_x()` en la
  puerta antes de descargar el mundo y lo pasa a `DungeonGenerator.start(seed, floor,
  biome_name)`; `save_state()` guarda `{seed, floor, biome}` y `restore_from_save()` lo
  devuelve, así que cargar dentro no cambia de variante. `_boss_scene_for()` mapea
  `Meadow` → `poison_wizard.tscn`; el resto de biomas sigue con el morado y el portal de la
  arena se pinta verde en un castillo de pradera.
- **`poison_wizard.gd`** (hereda `bad_faith_wizard`, sin tocar el base): ropa y sangre verdes
  (tinte, sin arte nuevo), esporas alrededor del cuerpo y tell verde en la nova. Orbe de
  veneno en lugar del abanico, charco telegrafiado en lugar de la columna de fuego oscuro y
  **2 slimes** en lugar de los caballeros, sin fuego oscuro. Se mantienen la fase del 50 %,
  el 75 % de daño con invocaciones vivas, la nova y la muerte conjunta de los summons.
- **`poison_orb.gd/.tscn`**: orbe dibujado en código a 140 px/s y 8 de daño directo que
  estalla en una nube de veneno de 26 px.
- **`poison_puddle.gd`**: runa de 0,6 s y charco de 3 s que cada 0,5 s hace 2 de daño por
  `take_damage_from` (guardia y parry cuentan), deja 2 dps / 3 s de veneno y ralentiza un
  20 %; máximo 3 a la vez y un parry perfecto lo apaga.
- **`poison_cloud.gd` generalizada** con `setup(...)` y `hits_player`/`hits_enemies`: la
  pasiva de los túberculos se comporta exactamente igual. **`Player.apply_slow()`**: slow
  genérico de hazard que multiplica en `effective_move_speed()`, no se acumula y se renueva.
- Docs `enemies`, `dungeon`, `fx` y `player` al día. Sin F5 y sin texturas nuevas.

## 2026-12-04 · `buffy` · FX de ataque un 15 % más grandes (T-0155)

- **`SIZE_SCALE` 1.15** en `scripts/fx/player_slash.gd`: radio del arco 21 → 24 px, banda
  (5.5) y eco un 15 % más gruesos, y la estocada del ataque 3 llega a ~60 px en vez de 54
  (`_thrust_end()`, que interpola desde `THRUST_BASE` y deja quieta la empuñadura).
- Sólo tamaño: `ARC_CENTER`, los ángulos y las ventanas de tiempo no cambian, y el arco sigue
  dentro de la hitbox. Las chispas y el destello escalan solos porque salen de `radius`.
- Docs `fx` al día. Sin F5.

## 2026-12-04 · `buffy` · Castillos al 6 % y en los cinco biomas (T-0154)

- **Más probables**: `Test Tower` (la puerta del dungeon) pasa de 0.04 a 0.06 por chunk en
  `resources/world/biomes/pradera.tres` y `bosque_rojo.tres`: ≈1 cada 17 chunks ≈ 68.000 px.
  Ruina, tienda de campaña y puesto de la pradera/bosque no se tocan.
- **En cualquier bioma**: `cementerio.tres`, `nieve.tres` y `desierto.tres` listaban
  **ninguna** estructura; ahora llevan `structure_kinds = ["Test Tower"]` con 0.06 y nada
  más. `tower_test.tres` ya tenía `biomes` vacío (todos), así que no hubo que filtrar nada.
- El resto de topes sigue: 512 tiles desde el spawn para la puerta y el `min_distance_tiles`
  de cada bioma (cementerio 3072, desierto 2048, nieve 4096), de modo que allí el primer
  castillo cae lejos.
- Docs `world` y `biomes` al día. Los `tools/golden/*.json` quedan desfasados (hay que
  reescribirlos con `--write`). Sin F5.

## 2026-12-04 · `buffy` · Rotura de cajas con VFX de Sprite Fusion y su loot table

- **Efecto**: `SpriteFusionCrate` (`scripts/fx/spritefusion_crate.gd`) dibuja la rotura
  píxel a píxel con dither Bayer: destello blanco de 0.08 s sobre la huella 16×16, 13 tablas
  y astillas que voltean (cambian ancho por alto), rebotan una vez en la línea del suelo
  (+8 px) y se asientan, 12 bocanadas de polvo y 6 destellos dorados. Paleta sacada del
  propio `crate.png`, `z_index` 4 y 1.1 s de vida; el nodo se libera solo.
  `fx.crate_break()` lo instancia y mantiene el shake; el golpe sigue con el `_burst` barato.
- **Loot**: `BreakableBlock.collectible_drops` (`Array[LootEntry]`, la misma forma que los
  `item_drops` de los enemigos) suma las probabilidades y elige una fila ponderada, en una
  tirada independiente de la del consumible. Tabla en `scenes/world/breakable_block.tscn`:
  amuleto de ataque, anillo de vigor y pies ligeros al 3 %, corazón de hierro y talismán de
  regeneración al 2 % (13 % en total).
- Docs `fx` y `loot` al día. Sin F5.

## 2026-12-04 · `buffy` · Parry con el VFX `impact` de Sprite Fusion (T-0153)

- **`SpriteFusionParry`** (`scripts/fx/spritefusion_parry.gd`) porta la receta `impact`
  (MIT, `assets/vfx/spritefusion/impact.ts`), variante `hit`: estrella de 8 púas, 4 esquirlas
  curvas, anillo que abre a 20 px, chispas con estela que caen y un pop caliente de 50 ms.
  Todo dibujado en código con dither Bayer, sin texturas, en `z_index` 5.
- **`fx.parry()`** lo instancia y le pasa su `tint` (dorado por defecto, cian en el guerrero
  sin honor) y conserva `PARRY!`, la sacudida y el destello. `parry_ready()` no cambia.
- **Ajustes sobre la receta**: la estrella dura 4 frames en vez de 2 (a 60 fps era un
  parpadeo) y el anillo pasa a 1 px y color ascua, porque a 1:1 se leía como una burbuja.
- Docs `fx` al día y receta añadida al índice de `assets/vfx/spritefusion/`. Revisado con
  `tools/parry_shot.gd` (dorado a 1×, cian y 2×). Sin F5.

## 2026-12-04 · `buffy` · Consumibles sueltos por el mapa

- `WorldGenerator` estrena grupo **Consumables**: `consumable_scene` (el `item_pickup.tscn`
  de siempre), `consumable_chance_per_chunk` (0.4), `consumable_pool` (vacío = las 9 pociones
  y tónicos de `BreakableBlock.CONSUMABLE_PATHS`) y `consumable_spawn_height` (24 px).
- `WorldSpawns.roll_consumables()` tira **como mucho uno por chunk** (nunca en el del spawn)
  con RNG propio (seed + chunk + sal `i:`), así que decor y estructuras no se movieron.
- El pickup lleva `expires = false`: no parpadea a los 25 s ni desaparece a los 60 s, se
  queda hasta que se coge. Nueva señal `picked_up`; su id (`i:x:y`) va a la persistencia de
  `collected`, así que no se puede farmear volviendo a la zona y viaja en la partida guardada.
- Docs `loot` y `world` al día. Sin F5.

## 2026-12-04 · `buffy` · La aparición del spawn espera 1 s antes de correr

- `FallIntro.run_delay_seconds` (1 s por defecto): la aparición ya no arranca con el ciclo
  de carrera. La caída y el aterrizaje usan la animación normal y, al cumplirse el segundo,
  se enciende `spawn_run_animation` y el cuerpo sale corriendo del arbusto (la salida
  `spawn_auto_walk` no empieza antes). Con 0 se recupera el comportamiento anterior.
- Docs `player` y `world` al día. Sin F5.

## 2026-12-04 · `buffy` · Los slimes ya no envenenan (ajuste de T-0145)

- Fuera el veneno del slime: `scripts/enemies/slime.gd` ya no define `poison_dps` /
  `poison_seconds`, así que su mordisco hace sólo el daño de melee. Ningún enemigo aplica
  veneno ahora; el estado y sus VFX siguen para la nube de *Skin Tubercles* y los enemigos
  futuros que activen los exports de `EnemyBase`. Docs `enemies` y `player` al día.

## 2026-12-04 · `buffy` · Luciérnagas de noche en los bosques (T-0147)

- **`Fireflies`** (`scripts/world/fireflies.gd`, nodo `fireflies` de `game.tscn`) porta la
  receta `fireflies` (MIT) de Sprite Fusion: 26 puntos con núcleo, anillo y estela, con
  parpadeo propio y deriva suave, 1–2 px cada uno.
- **Sólo de noche y en bosque**: nuevo `DayNightCycle.night_factor()` (fade continuo) × la
  parte del bioma, limitado a **Red Forest** y **Meadow**; en castillo/dungeon `is_unloaded()`
  lo apaga. Entra y sale con `move_toward`, sin salto.
- **Pool world-space** con hogares a 8–74 px sobre `ground_y_at()`, reciclados al salir del
  rect visible: coste de un `_draw()` y casilla **Fireflies at night** en Ajustes → vídeo.
- Verificado con `tools/fireflies_shot.gd` y una captura de la escena real de noche; docs `fx`
  y `world` al día. Sin F5.

## 2026-12-04 · `buffy` · Niebla de ambiente en el cementerio (T-0146)

- **Efecto**: `SpriteFusionFog` (`scripts/world/spritefusion_fog.gd`) dibuja bancos bajos
  de niebla con una textura generada (300×44, Perlin de dos octavas) y un pool fijo de 9
  sprites; siguen el suelo, derivan despacio y se reciclan con un módulo, sin nodos nuevos.
- **Solo cementerio**: `Biome.fog_density` (0 por defecto, 0.55 en el cementerio) se mezcla
  en `WorldGenerator.fog_density_at_world_x()` con la misma ventana que el clima, así que
  se apaga en la transición; las hojas moradas siguen y la mazmorra oculta la capa.
- **Calidad**: menos bancos y más tenues a calidad media; en baja la niebla desaparece.
  Es translúcida y baja, no tapa jugador, enemigos ni HUD.
- Verificado con `tools/fog_probe.gd` (cementerio 0.52, pradera 0.00) y `tools/fog_shot.gd`
  a 1× y 2×. Docs `fx` y `biomes` al día. Sin F5.

## 2026-12-04 · `buffy` · Curación con el VFX de Sprite Fusion (T-0144)

- **Efecto nuevo**: `SpriteFusionHeal` (`scripts/fx/spritefusion_heal.gd`) porta la receta
  `heal` (MIT, `assets/vfx/spritefusion/heal.ts`): charco de luz que se abre en el suelo,
  22 columnas, tres bandas que suben por el cuerpo y 18 cruces con contorno y destello,
  todo píxel a píxel con dither Bayer y sin texturas.
- **Entrada única**: `fx.heal()` instancia el nodo (antes era un `_burst` verde) y conserva
  el `+N` verde, ahora 58 px sobre los pies; `Player.heal()` pasa `global_position + (0, 27)`.
- **Cuerpo aproximado**: 24×54 que se estrecha a 12 px en la cabeza (solo lo dispara el
  jugador); calidad baja reduce cruces y partículas con `particle_scale()`. Vive 2.8 s y se
  libera solo; dos heals solapados no dejan nodos.
- Verificado con `tools/heal_probe.gd` y `tools/heal_shot.gd` a 1× y 2×. Docs `fx` al día.
  Sin F5.

## 2026-12-04 · `buffy` · Veneno y estar envenenado (T-0145)

- **Estado `poisoned`** en `EnemyBase` y `Player` con `apply_poison(dps, seconds)`: renueva,
  no acumula. Tic de 1 s directo a `health` (la guardia, el parry, la defensa y los i-frames
  no lo paran), `has_poison()` / `poison_dps_now()` y `has_dot()` lo cuenta.
- **VFX de Sprite Fusion** (`poison`, MIT): `SpriteFusionPoison` (charco con burbujas, gotas,
  gas y motas) y `PoisonAura` (goteo sobre la silueta y banda verde ascendente).
- **A quién**: la nube de *Skin Tubercles* pasa a envenenar (4 dps / 3 s renovados) y el slime
  deja 1.5 dps / 3 s al morder, con `poison_dps` / `poison_seconds` exportados para el resto.
- **HUD**: `UILayer/Poison` con `POISONED Ns`; ajustes → vídeo estrena **Poison effects**
  (`VfxSettings.poison_enabled`, EN/ES), que sólo apaga el dibujo.
- Verificado con `tools/poison_shot.gd` y capturas; docs `fx`, `enemies`, `player`, `items` y
  `ui` al día. Sin F5.

## 2026-12-04 · `buffy` · El panel de stats vuelve a la izquierda (T-0151)

- `Player.show_stats_panel` vuelve a `true` por defecto: las seis filas (Damage, Atk.
  speed, Crit. damage, Crit. chance, Speed, Luck) se ven otra vez en (5, 82), debajo de
  las monedas, translúcidas y con la variación `HudStats` del tema único.
- No se toca el resto del panel: mismos valores, mismo crit en rojo con bonus y mismo
  refresco solo cuando cambia algo.
- Comprobado con `tools/ui_shot.gd` a 768×432 (`docs/ui-hud.png`); docs `ui` y `player`
  corregidos. Sin F5.

## 2026-12-04 · `buffy` · Un tema único para toda la interfaz (T-0143)

- **`resources/ui/game_theme.tres` manda en todo**: HUD, inventario, menú principal,
  pausa, ajustes, muerte, tienda, tooltip del pickup, toast, prompts de mundo y aviso de
  debug. Se borraron los `StyleBoxFlat` inline y `resources/inventory/slot_*.tres`.
- **Variaciones tipadas** (`Hud*`, `ScreenWindow`, `SectionPanel`, `SlotButton` /
  `SlotButtonSelected`, `MenuAction`, `Dialog*`, `Death*`, `Shop*`, `Tooltip*`,
  `WorldPrompt`…) para que cada escena solo asigne `theme` + `theme_type_variation`.
  `MenuButton` pasó a `MenuAction`: era el nombre de una clase nativa de Godot.
- **Código**: `InventorySlot` cambia de variación en vez de exportar tres estilos; tienda,
  prompts, toast, monedas, barras y stats leen el tema.
- **Estados vacíos**: el inventario explica que se llena recogiendo objetos (`Empty`,
  EN/ES); la tienda mantiene sus mensajes de sin hueco / sin monedas.
- **Verificado** con `tools/ui_probe.gd` (headless: variaciones y encaje a 768×432) y
  `tools/ui_shot.gd` en xvfb a 768×432; las siete capturas están en `docs/ui.md`. Sin F5.

## 2026-12-04 · `buffy` · El slash va con cada ataque (T-0149)

- **Tres formas** en `PlayerSlash`: ataque 1 sube, ataque 2 baja y ataque 3 es una estocada
  horizontal con líneas de velocidad. Antes los tres eran el mismo creciente inscrito en la
  caja de golpe.
- **Geometría calcada del art** en vez de la caja: creciente vertical de radio 21 centrado
  34 px delante (ajustado a la estela pintada de `Attack 1 f4` / `Attack 2 f2`) y estocada de
  x 16 a 54 a la altura de la hoja (de `Attack 3 f2`). La "ventana" de barrido es propia por
  ataque (0.20→0.55, 0.30→0.65, 0.30→0.62 de la animación).
- `_spawn_slash()` deja de leer la caja de golpe: solo pasa forma, cara y duración.
- **Verificado frame a frame con Godot 4.7.2 en xvfb**: `tools/slash_shot.gd` nuevo
  (jugador solo, suelo plano, caja en magenta, un PNG por frame de animación). Cuatro
  iteraciones hasta que la estocada clavó su punta blanca en la punta de la espada (x ≈ 50)
  y el creciente cayó sobre la estela del sheet. Docs `fx` y `player` al día.

## 2026-12-04 · `buffy` · El arbusto tapa el spawn y el jugador sale andando (T-0142)

- **Fuera la invisibilidad del spawn** (T-0141, descartado el mismo día): no hay
  `modulate.a = 0` ni fundido. La copia frontal del arbusto (`z_index` 11) tapa al jugador
  durante la caída, el aterrizaje y la salida.
- **Salida andando**: al tocar el suelo `FallIntro` activa `spawn_auto_walk` y el cuerpo corre
  solo a la derecha con física normal hasta pasar el borde derecho de la copia +
  `exit_margin_px` (24 px); entonces se quita la copia, el arbusto real vuelve detrás y se
  entrega el control. `max_walk_seconds` 2.5 s devuelve el control si algo lo bloquea.
- `Player.spawn_auto_walk`: en la rama de control desactivado la X tiende a
  `effective_move_speed()` al estar en el suelo (antes frenaba a 0). La cámara acompaña en
  horizontal durante la salida, así que el cambio de mando no salta.
- Se van los exports `reveal_delay_seconds` / `reveal_seconds`. Docs `player`, `world` y
  `decor` reescritos. **Sin F5**.

## 2026-12-04 · `buffy` · Spawn invisible con fundido y monedas desde lejos (T-0141, T-0138)

- `scripts/world/fall_intro.gd`: el cuerpo arranca en `modulate.a = 0`, así que la **caída es
  invisible**, y `_start_reveal()` espera `reveal_delay_seconds` (0.4 s) y funde a 1 durante
  `reveal_seconds` (1.4 s) con `tween_callback(_finish)`. T-0129 había quitado ese fundido y
  el jugador caía opaco. `_finish()` sigue forzando alpha 1 como red.
- `scripts/collectables/coin.gd`: `magnet_radius` **40 → 64 px**; las monedas se recogen desde
  lejos (los objetos de T-0140 se quedan en 24).
- Docs: `player`, `world` y `decor` dejan de decir que el fundido desapareció y corrigen los
  valores viejos (1 s / 2.5 s); `fx` y `loot` con el radio nuevo. **Sin F5**.

## 2026-12-04 · `buffy` · Objetos menos imantados y cheats de ítems de vuelta (T-0140)

- `item_pickup.gd`: `magnet_radius` **44 → 24 px**, así que un consumible o una pasiva del
  suelo ya no sale volando desde tan lejos (la moneda se queda en 40). El efecto de T-0138 no
  cambia, solo el umbral.
- `scenes/inventory/inventory.gd`: fuera la constante `DEBUG_TOOLS` (T-0005). Los cheats
  `KP 1` (consumible), `KP 2` (pasiva) y `KP /` (vaciar) leen ahora
  `GameSettings.debug_tools`, el mismo interruptor **Ajustes → Debug tools** del resto del
  numpad, así que no hay dos switches que cuadrar. `_give_debug_item()` avisa con
  `push_warning` si un `.tres` ya no existe.
- Comprobadas las 53 rutas de las cuatro listas de debug. Docs (`items`, `player`, `ui`) y
  `README` con la tabla de teclas al día. **Sin F5**.

## 2026-12-04 · `buffy` · Slash de Sprite Fusion en los ataques del jugador (T-0139)

- **Nuevo**: `scripts/fx/player_slash.gd` (`PlayerSlash`), port de la receta `slash` (MIT) con
  la fuente en `assets/vfx/spritefusion/slash.ts`: creciente principal + eco interior, estela,
  destello en la punta, 10 chispas y 16 virutas de acero con `fx.shake(0.6, 0.05)`.
- **Encuadrado con la hitbox**: `Player._spawn_slash()` toma el centro (`_hitbox_offsets`
  espejado por la dirección) y la mitad del tamaño de la hitbox activa, así que el arco queda
  **inscrito** en el rectángulo del ataque (1 y 2: 36×37 en (20, −1.5)/(20, −1); 3: 37×26 en
  (19.5, 0), más plano y bajo). No hay offsets a mano: mover la hitbox mueve el arco.
- **Duración = animación**: `frames / fps / speed_scale` (0.5 s en el ataque 1, 0.286 s en 2 y
  3) con las proporciones sweep/hold/trail de la receta, así que la velocidad de ataque acorta
  también el barrido. Sólo el jugador; los enemigos no cambian.
- `docs/fx.md` y `docs/player.md` actualizados. **Sin F5**: no se ha abierto Godot.

## 2026-12-04 · `buffy` · Efecto de recogida de Sprite Fusion (T-0138)

- **Nuevo**: `PickupMagnet` (`scripts/collectables/pickup_magnet.gd`, movimiento y helpers de
  jugador) y `PickupSparkles` (`scripts/fx/pickup_sparkles.gd`, dibujo píxel a píxel), port de
  la receta `pickup` (MIT) con la fuente en `assets/vfx/spritefusion/pickup.ts`.
- **Monedas y objetos se recogen volando**: dentro de `magnet_radius` (40 px monedas, 44 px
  objetos) suben 8 px y trazan un arco con Bézier cuadrática en 0.34 s (ease 2.2) hasta el
  centro del hurt box del jugador; las monedas giran sobre su eje y ambos dejan estela de 7
  puntos.
- **Flotando**: dos motas en órbita, destello de 4 puntas cada 1.3 s y sombra oscura que respira
  en el suelo. **Al llegar**: flash, anillo de 20 px, 14 chispas que se curvan hacia el jugador
  y motas que suben. `fx.coin_pickup()` y `fx.item_pickup()` siguen igual.
- **Sin pago doble** (`body_entered` ignorado en vuelo) y **sin spam** de inventario lleno: el
  objeto vuelve a su sitio y no se reintenta hasta que el jugador se aleja.
- `docs/fx.md`, `docs/loot.md` y `docs/items.md` actualizados. **Sin F5**: no se ha abierto
  Godot.

## 2026-12-04 · `buffy` · Documentación completa al día tras la fusión

- **12 docs corregidos** contra el código de `fusion-ruben-forge`: `fx` (granos de arena acotados a la destrucción de columna, vida 18/8 s y sangre por enemigo con `has_blood`/`blood_color`), `world` (nieve con viking, enemigos de estructura, arena con granos), `biomes` (nieve 2 viking, castillos al 4 %, `bosque_rojo` con `[1, 1]`), `player` (panel de stats apagado por defecto), `ui` (paleta pizarra + `game_theme.tres`), `dungeon` (arena y sus dos huecos), `enemies` (fantasma/demon ya no están «disabled», trío sin loot), `passives` (**catálogo real de 46**, antes 35), `items` (12 consumibles + 46 pasivas, «27 con drop»), `loot` (tablas vacías del boss y los nuevos), `shop` (zona segura y stock ya hechos, panel sin duplicar) e `historial` (6 lecciones nuevas de 2026-12).
- **Vault**: `vault/items.md` pasa a 58 objetos con los 14 de T-0054 y ficha propia para cada uno; `vault/enemies.md` añade viking, no-honour warrior, Bad Faith Wizard y muñeco y corrige la tabla de spawns; `vault/documentacion.md` mapea `dungeon`/`shop`/`decor` y deja de decir que morir respawnea.
- **Tickets**: T-0074/T-0075 renumerados a **T-0135/T-0136** (esos ids ya eran de estructuras por chunk y por bloques); T-0103…T-0106 y T-0130 movidos a `resueltos/`; **T-0137** abierto con el boss que no se guarda. Verificación estática, sin F5.

## 2026-12-04 · `buffy` · `fusion-ruben-forge` fusionada en `main`

- La rama de fusión (8 commits sobre `main`) entra en `main` en un solo squash: cadena de Ruben T-0110…T-0134, trabajo de Jorge (`BOSSCODING+NEWITEMS`) y los tres commits de la propia fusión (arena del boss, spawns exclusivos + sangre por tipo, paleta de UI).
- Los ids duplicados de ticket que traía la fusión quedan renumerados (T-0135/T-0136) y el hueco del boss detectado en la auditoría queda en T-0137. F5 de toda la fusión pendiente con Ruben.

## 2026-12-04 · `fusion-ruben-forge` — Arena lenta/densa, spawns exclusivos y sangre por enemigo

- `SpriteFusionAmbient`: `SAND_GRAIN_MAX = 180`, 3 granos por columna destruida y regeneración lenta (`SAND_PRINT_LIFE = 18.0`, `SAND_PRINT_FADE = 8.0`).
- `no_honour_warrior` (escala `1.3`) pasa a spawnear solo en castillos (`DungeonGenerator`, 2 por planta) y ruinas abandonadas (`WorldChunkBuilder`, 1–2 por ruina). `viking` (escala `1.6`) pasa a spawnear solo en `nieve.tres`.
- `EnemyBase` añade `@export var has_blood: bool = true` y `fx.gd` lo respeta en golpe/muerte. `skeleton` y `ghost` quedan sin sangre; `slime` y `mutant_toad` usan sangre verde, `demon` violeta oscuro y `bad_faith_wizard` violeta arcano. Sin F5 aún.

## 2026-12-04 · `fusion-ruben-forge` — Partículas de arena al destruir columnas del manto (T-0118)

- `SpriteFusionAmbient` extrae `_collect_press_by_column()` y añade `_update_sand_grains()` / `_spawn_sand_grain()` con pool `SandGrain` (tope `SAND_GRAIN_MAX = 40`).
- Solo cuando una columna de arena intacta (`_cover_at(center_x)`) pasa a estar aplastada (`press >= SAND_PRESS_THRESHOLD`) se marca en `_sand_destroyed` y lanza un grano en esa columna; estar quieto u otros biomas no emiten nada. Sin F5 aún.

## 2026-12-04 · `fusion-ruben-forge` — Arena del boss en la última planta del castillo

- `CastleLayout.build_arena()` genera la última planta del castillo como una arena plana al aire libre de 28×22 (sin plataformas, ventanas ni estandartes) con `arena = true`.
- `CastlePainter.paint()` omite el muro de fondo en la arena y `DungeonGenerator._update_arena_sky()` coloca `ArenaSky` (`z_index = -5`) sobre `DungeonVoid` usando el color de cielo vivo de `RenderingServer` (azul diurno por defecto en escenas sueltas).
- `DungeonGenerator._spawn_floor_boss()` instancia a `bad_faith_wizard.tscn` en el centro de la arena (sin arqueros, cajas ni monedas) y oculta/bloquea el portal violeta de salida hasta `died`.
- `bad_faith_wizard.gd` consulta primero el grupo `dungeon` (`ground_y_at()` sin `NAN` y nuevo `clamp_x_to_hall()`) para posicionar invocaciones dentro de la arena.
- `bad_faith_wizard.tscn` retirado del mundo abierto (`world_generator.gd`, `pradera.tres`, `bosque_rojo.tres`, `nieve.tres`); `viking` y `no_honour_warrior` siguen en esos biomas. Sin F5 aún.

## 2026-12-03 · `buffy` · Fuera las partículas de arena (T-0118, T-0133)

- Eliminado el sistema de granos de arena completo (`_sand_grains`, `SandGrain`, spawner, updater, constantes, dibujo y sus probes). El manto conserva la forma de la nieve, los dorados y la compresión bajo actores, pero no lanza nada.
- `_update_snow_prints()` vuelve al bucle original de marcas, así que nieve y arena se comportan como antes de T-0133. Capturas reales de desierto y nieve: sin granos y con el manto intacto. F5 pendiente.

## 2026-12-03 · `buffy` · Arena solo donde hay arena (T-0118, T-0133)

- Los tres emisores corren en todos los biomas y solo el dibujo estaba filtrado: caminar por pradera, bosque o nieve soltaba granos de arena. El bucle de huellas exige ahora `_cover_at(x)` y `_spawn_sand_grains()` rechaza columnas sin manto.
- Probe `tools/sand_biome_probe.gd`: pradera/bosque/nieve daban pico 12 granos y ahora 0; el desierto sigue dando 12. Captura real en pradera sin granos amarillos. F5 pendiente.

## 2026-12-03 · `buffy` · Granos de arena reescritos (T-0118, T-0133)

- La emisión salía una vez por huella y por intervalo (0,12 s) para el jugador y para cada enemigo; con los enemigos moviéndose otra vez era un chorro permanente. Reescrita: una marca viva por columna, un burst cada 0,35 s para toda la capa, 6 granos por burst, tope de 40 vivos y solo en cámara. Parado no emite.
- Probe `tools/sand_grains_probe.gd`: parado 180 frames → 0 granos; andando 240 → pico 12; tras parar → 0. Capturas reales con `tools/sand_shot.gd`. F5 pendiente.

## 2026-12-03 · `buffy` · Un castillo solo deja entrar una vez (T-0134)

- `DungeonLayer` recuerda en `_used_doors` el seed de cada castillo abierto y lo marca al
  arrancar el dungeon (también al restaurar una partida guardada dentro).
- `_nearest_door()` ignora las puertas usadas, así que el prompt `F: enter` desaparece, y
  `enter()` las rechaza aunque se llame desde código. El registro es por seed y vive con la
  run, no con el chunk, así que reconstruir el mundo no reabre la puerta.
- Sonda headless: entrar → salir → `nearest=null`, prompt oculto y segundo `enter()`
  bloqueado. `docs/dungeon.md` actualizado. F5 pendiente.

## 2026-12-03 · `buffy` · Los arqueros ya no barren las hojas con el radio de puntería (T-0132)

- `EnemyBase.attack_rects()` devolvía las formas de `attack_range` mientras el enemigo
  atacaba. En los enemigos a distancia ahí está el radio de puntería (arquero: círculo de
  180 px escalado ×2 → caja de 720×720), y el FX de hojas levantaba todo lo que caía dentro,
  así que cada flecha sacudía media pantalla sin tocar nada.
- Ahora devuelve vacío si `ranged_enemy`; el fantasma tampoco. El cuerpo a cuerpo mantiene su
  rectángulo real (orco: 63×60). `docs/fx.md` actualizado. F5 pendiente.

## 2026-12-03 · `buffy` · Movimiento, arena y HUD (T-0133)

- Velocidad alta: el frame largo se parte en subpasos de 16 px (`_move_and_slide_substepped()`) en vez de limitar la velocidad; a x32 el jugador recorre la distancia real y sigue sin atravesar el suelo.
- Step-up: el lift se valida con `intersect_shape` (jugador y enemigos). El terreno por 7000 m aceptaba una subida de 15 px para un escalón de 16 y el jugador subía y caía en bucle; ahora 0 atascos en 10 tramos.
- Arena: una marca viva por columna en `_update_snow_prints()`; ya no se expulsan marcas vivas ni se repiten granos en columnas comprimidas.
- HUD: paneles para metros y monedas, barras con marco y filo claro, monedas doradas, panel de stats apagado por defecto, revelación del spawn más corta (0,4 + 1,4 s) con el HUD visible desde el aterrizaje.
- Probes `speed_probe`, `step_up_probe`, `enemy_step_probe`, `spawn_intro_probe` y capturas con `hud_shot` en verde. F5 pendiente.

## 2026-12-03 · `buffy` · Enemigos ya hunden la nieve y la arena (T-0131)

- `_footprint_of()` exigía que `hurt_rect().end.y` quedara a ≤14 px del suelo, pero
  `EnemyBase.hurt_rect()` fusiona una caja que cuelga 28 px por debajo de los pies, así que
  casi ningún enemigo comprimía el manto (solo cuadraba en bordes de bloque: las "esquinas").
- Ahora usa `is_on_floor()` y acepta el suelo dentro del rectángulo vertical del actor. Los
  enemigos en el aire (demonio) siguen sin comprimir. Sonda: `fp` de `(inf, inf)` a `(x, 14)`
  y 14 marcas creadas. `docs/fx.md` actualizado. F5 pendiente.

## 2026-12-03 · `buffy` · Castillos mucho menos frecuentes (T-0130)

- La puerta del dungeon (`Test Tower` / `dungeon_entrance.tscn`) salía con probabilidad 1.0
  por chunk en bosque rojo y pradera, o sea un castillo cada 4096 px. Baja a 0.04 (≈1 cada
  25 chunks, ≈102.000 px).
- `tower_test.tres` añade `min_distance_tiles = 512` (8192 px): la run no empieza con un
  castillo al lado del spawn. Ruinas, tiendas y tiendas de campaña no cambian.
- `docs/world.md` actualizado. F5 pendiente.

## 2026-12-03 · `buffy` · Enemigos congelados y aparición corriendo (T-0129)

- Bug grave de T-0128: los helpers de dificultad se insertaron en medio de `EnemyBase._ready()` y las conexiones de `detection_area`/`attack_range`/`flee_area` quedaron detrás de un `return` inalcanzable. Ningún enemigo recibía `_player`: se quedaban en idle para siempre. Vuelven a ver, perseguir y atacar.
- La aparición del spawn ya no es un fundido: `Player.spawn_run_animation` fuerza `run_right` durante la caída y la revelación, y `FallIntro` la apaga al devolver el control.
- Probe `tools/spawn_intro_probe.gd`: `intro_run=PASS` y `enemies=PASS` (orc a 220 px cierra 112,5 px). Antes: 0 px en 600 frames. F5 pendiente.

## 2026-12-03 · `buffy` · Biomas por temperatura (T-0123)

- `Biome.temperature` (nieve 0.05, cementerio 0.30, pradera 0.50, bosque rojo 0.55, desierto 0.95) y un segundo Perlin lento (seed +2000) que fija la temperatura objetivo de cada run.
- El peso de cada candidato se modula por cercanía térmica; nieve y desierto no pueden compartir empalme, así que siempre queda un bioma templado entre ellos. Siguen la no-repetición, las longitudes 512–2048 y el determinismo por seed.
- Probe `tools/biomes_probe.gd`: 787 runs, 0 repeticiones, 0 empalmes, determinista. F5 pendiente.

## 2026-12-03 · `buffy` · Aviso de inventario y flechas (T-0124, T-0125)

- `UILayer/Toast` + `Player.show_toast()`: aviso breve (1,1 s + 0,35 s de fundido) cuando el inventario está lleno o la pasiva no se puede recoger; el objeto permanece en el suelo. Claves EN/ES `hud.inventory_full` y `hud.cannot_pickup`.
- T-0125 no se reproduce: las flechas no están conectadas al jugador ni a los hitboxes; el FX de hojas solo mira `is_attacking_now()`/`attack_rects()`. Probe `tools/input_probe.gd`: flechas sin ataque, ataque real con rectángulos. F5 visual de la pasada UX pendiente.

## 2026-12-03 · `buffy` · Noche, metros y dificultad (T-0126, T-0127, T-0128)

- Noche: `night_veil_alpha` 0.18 (antes 0.1) y `NightVeilLayer` en 9, debajo del HUD, que conserva el brillo.
- HUD: restaurado `UILayer/Meters`; `Game._process()` ya calculaba los metros desde el spawn. Probe: +160 px = `10 m`.
- Enemigos: `EnemyBase.difficulty_for()` combina metros (+2%/1000 m), días (+15%) y noche (+15%), tope 2.5×; se congela al spawnear y solo afecta vida/daño. `DayNightCycle.days_elapsed()` cuenta ciclos; el overlay muestra `diff X.XXx`.
- Probe `tools/progression_probe.gd`: PASS en los tres. F5 visual pendiente.

## 2026-12-03 · `buffy` · Step-up a x64 y caída a través del suelo (T-0121, T-0122)

- Ruben: a x64 el jugador se queda pillado al subir ciertos bloques y, avanzando
  mucho, el mundo se rompe. Investigación headless con `game.tscn`, KP5, D pulsada,
  `Engine.time_scale = 64` y `map.world_seed = 12345`.
- T-0121: `_try_step_up()` acepta una subida 1 px corta (15 px para un escalón de 16)
  porque el test de apoyo también da `true` cuando el cuerpo queda solapado con el
  escalón. El cuerpo queda dentro del bloque, el jugador se para y con delta grande
  rebota. Repro: x ≈ 32856, `sup = true` desde lift 15.
- T-0122: con `delta ≈ 1,067 s` la gravedad mete ≈1493 px/frame y `move_and_slide`
  atraviesa los tiles de 16 px. Desde x = 1M caía al frame ≈17; desde 10M, al ≈145.
  A x8/x16 no cae; a x1 tampoco, así que no es precisión de `float32`.
- Mitigación parcial en `scripts/player.gd`: `MAX_FALL_PX_PER_FRAME = 16` cuando el
  frame dura más de 1/30 s (limita la caída por frame y restaura la velocidad si sigue
  en el aire). 1M x64 ya no cae; 10M x64 sigue cayendo.
- Tickets T-0121 y T-0122 abiertos con repro, plan y criterios. F5 pendiente.

## 2026-12-03 · `buffy` · Step-up y movimiento a x64 (T-0121, T-0122)

- `_try_step_up()` usa `recovery_as_collision = true` en los probes horizontal, de headroom y de apoyo: un lift de 15 px para un escalón de 16 se rechaza al solapar el cuerpo, en vez de aceptarse por el test de apoyo. El lookahead se limita a 16 px.
- Con `delta > 1/30 s` se limita el movimiento a 16 px por eje y por `move_and_slide`, restaurando la velocidad real después. A 60/120 FPS no se aplica.
- Probe `tools/player_physics_probe.gd`: escalón sintético de 16 px a x64 PASS; 600 frames desde x=10.000.000 sin caer, holgura mínima 27.2 px. F5 pendiente.

## 2026-12-03 · `buffy` · Arena: granos al destruir el FX y enemigos en nieve (T-0118, 9.ª pasada)

- Los granos vuelven al momento en que una huella (jugador o enemigo) destruye/comprime una columna de arena; no al caducar la marca. `_print_covers()` evita que una columna ya pisada suelte nada, así que estar quieto no genera fuente.
- `_footprints()` incluye a los enemigos también para la nieve: vuelven a hundir el manto y dejar huella, como en la arena.
- `docs/fx.md`, `docs/biomes.md` y `docs/world.md` actualizados. Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · Entrada del arbusto: 1 s de pausa y fundido de 2,5 s (T-0120, 3.ª pasada)

- Tras tocar el suelo, el jugador queda invisible 1 s (`reveal_delay_seconds`) y después aparece con un fundido de 2,5 s (`reveal_seconds`), el mismo `modulate:a` de las puertas del castillo.
- El control y el HUD siguen bloqueados durante la pausa y el fundido. La copia frontal se retira al aterrizar y el arbusto real queda detrás.
- `docs/world.md` y `docs/decor.md` actualizados. Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · Árbol del spawn: copia frontal y salida con fundido (T-0120, 2.ª pasada)

- `FallIntro` oculta el arbusto real y pone una copia estática delante (`z_index` 11) durante la caída; al aterrizar el jugador pasa a alpha 0, se retira la copia, el arbusto queda en `z_index` −1 y un tween de `modulate:a` 0 → 1 (`reveal_seconds` 1 s) lo hace aparecer, como el fundido de las puertas del castillo.
- `control_enabled` sigue en false hasta que termina el fundido; la copia es local al intro, así que un chunk 0 reconstruido no queda tapando al jugador.
- `docs/world.md` y `docs/decor.md` actualizados. Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · Arena: granos al borrarse la huella, no al pisar (T-0118, 8.ª pasada)

- Los granos ya no se lanzan al crear cada huella (al correr cada paso contaba como arena nueva): se lanzan cuando la marca caduca en `_update_snow_prints()`, con `_footprint_covers()` para no generar nada si el jugador o un enemigo siguen pisando la columna. `_print_covers()` eliminado.
- El polvo normal de caminar (`Player._dust_at()` → `Fx.dust()`) queda intacto.
- `docs/fx.md` y `docs/biomes.md` actualizados. Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · Tienda más pequeña y arbusto bajo el spawn (T-0120)

- `shop_test` de 6 a 4 tiles (96 → 64 px, ×0.667): el puesto se apoya en el suelo con el mismo `y_offset_px` y la misma escena.
- Chunk 0 añade un `bush_1` fijo ×2.6 en el tile del spawn, con `z_index` −1 y 4 tiles de decor/estructuras despejados; sin colisión, el jugador cae a través y aterriza en el suelo.
- `docs/shop.md`, `docs/decor.md` y `docs/world.md` actualizados. Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · Desierto: manto 50 % más alto y granos al pisarlo (T-0118, 6.ª pasada)

- Manto de arena 50 % más alto que el de nieve: `_snow_drift_height()` × 1,5 solo para `sand`
  (3–7 → ~4–11 px). Crece hacia arriba, así que el píxel inferior (la fila `top`) no se mueve.
- Granos al comprimirlo: `SandGrain`/`_sand_grains` + `_update_sand_grains()`. Cada huella
  estampada lanza 12 píxeles en los dorados del manto, con gravedad y 0,6 s de vida; se dibujan
  sobre el manto en `_draw()`. Solo con Enhanced VFX physics y solo dentro de la zona visible
  (los enemigos lejanos no generan granos fuera de cámara).
- `docs/biomes.md` y `docs/fx.md` actualizados; `--check-only` y captura real verdes. F5
  pendiente.

## 2026-12-02 · `buffy` · Desierto: arreglado el bajón de FPS de la arena (T-0118, 5.ª pasada)

- Ruben: al pasar por el desierto con Enhanced VFX el rendimiento cae en picado (apagado va
  perfecto). Causa: `_draw()` pedía `_snow_press()` para **cada marca × cada columna** visible en
  cada redibujo; la nieve tiene 32 marcas de 3,5 s, la arena 192 de 9 s, así que en el desierto
  el bucle pasaba de ~300 × 32 a ~300 × 190 por frame.
- Arreglo: cada huella se estampa una vez en un `PackedFloat32Array` por columna
  (`_stamp_press`, limitado a su tramo ±`SNOW_PRINT_FALLOFF`) y el dibujo lee el array. Coste por
  huella, no huella × columna. Nieve y arena.
- `docs/biomes.md` y `docs/fx.md` actualizados; `--check-only` verde. F5 pendiente.

## 2026-12-02 · `buffy` · Desierto: borde de arena disimulado, regeneración lenta y enemigos (T-0118, 4.ª pasada)

- `SAND_BODY` se queda con los dos dorados más claros (fuera el oscuro) y la mitad del cuerpo
  sigue en el dorado claro: menos contraste con el suelo.
- El manto de arena baja 3 px (antes 1) y cada columna cae 0–1 px extra; además se elimina su
  línea oscura base. Así cubre el cap y el píxel de borde del tile y su borde inferior ya no es
  una línea recta.
- Regeneración lenta: `SAND_PRINT_LIFE` 9 s, `SAND_PRINT_FADE` 3 s (la nieve sigue en 3,5/1 s);
  el límite de marcas sube a 192 para varios actores.
- `sand` usa `_footprints()`, que añade al jugador y a todos los nodos del grupo `enemies`
  apoyados en el suelo: los enemigos también hunden la arena y dejan rastro.
- `docs/biomes.md` y `docs/fx.md` actualizados; captura real y `--check-only` verdes. F5
  pendiente.

## 2026-12-02 · `buffy` · Desierto: arena más clara, integrada y con hundimiento (T-0118, 3.ª pasada)

- La mitad de los píxeles del cuerpo del manto de arena usan ahora el dorado claro; la otra
  mitad sigue mezclando los tres dorados. Menos contraste y más luz.
- El manto se dibuja 1 px más abajo que el de nieve: el cuerpo empieza en la fila del suelo y la
  línea oscura cae en la siguiente, así tapa el píxel de borde del tile en vez de quedar como
  una franja suelta por encima. Sigue en la capa 5, por delante del mundo.
- Vuelve la compresión bajo el jugador (`sand` usa `_update_snow_prints()` y el bloque de huella
  de `_draw()`): se hunde a 1 px y deja el rastro corto con Enhanced VFX physics.
- `docs/biomes.md` y `docs/fx.md` actualizados; captura real del desierto y `--check-only`
  verdes. F5 pendiente.

## 2026-12-02 · `buffy` · Desierto: fondo intermedio y arena con forma de nieve (T-0118)

- Feedback de Ruben sobre T-0115: el fondo era demasiado amarillo y la arena había cambiado de
  forma. Tintes de `desierto.tres` a la media entre el desierto seco anterior y los medidos del
  arte: `forest_color` (1.085, 0.89, 0.55), `rock_color` (1.145, 0.94, 0.62) y
  `vegetation_color` (0.835, 0.66, 0.41), para que montañas, pinos y vegetación sigan siendo
  arena sin teñir la pantalla de amarillo plano.
- `SpriteFusionAmbient._draw()` ya no tiene una rama propia de arena: `sand` dibuja el **mismo
  manto que la nieve** (3–7 px de ruido sobre el suelo, cortado por los escalones) con
  `SAND_TONES`; el cuerpo de cada píxel elige uno de tres dorados (`SAND_BODY`) para que no sea
  una banda plana. Fuera huecos por hash, granos oscuros y motas sueltas (`_draw_sand*()`
  eliminados). Sigue sin huellas del jugador.
- `docs/biomes.md` y `docs/fx.md` actualizados. Verificado con `--check-only` y una captura real
  (`xvfb-run` + OpenGL). F5 pendiente.

## 2026-12-02 · `buffy` · Torre diagonal, puertas y enemigos al cargar (T-0117)

- Fuera la paridad de `CastleLayout`: **todas** las plantas se generan de izquierda a derecha
  (spawn en la columna 4, subida en la 59) y la torre sube en diagonal desplazando cada planta
  `floor * 55` tiles en X (`CastlePainter.paint()` acepta `col_shift`). La subida del piso N cae
  en la X del spawn del N+1 y el juego deja de ir a contramarcha en los pisos impares.
- `FLOOR_ROWS` = `HALL_HEIGHT + 12` = 34 filas (1088 px): 12 filas de hueco para que la cámara
  no vea nunca la planta de arriba.
- `Leave` (salida al mundo) solo en la planta 0 y `Entry` (puerta negra fantasma) solo en las
  plantas 1+; en la 0 el jugador aparece desde el mundo y no hay rectángulo muerto.
- Los arcos (`archers_per_floor` = 3) se crean al cargar el piso (`_spawn_floor_archers()` en
  `start()` para el actual y en `_step_forward()` al empezar la subida), con `_archers_spawned`
  para no duplicarlos al recargar. Crates y monedas siguen generándose para toda la torre.
- `ground_y_at()` y el contenido (cajas, monedas, arcos) aplican el desplazamiento en X.
- Probe del juego completo (seed 12345): spawn 144 → 1904 → 3664, cada uno en la X de la subida
  anterior; 3 arcos por piso cargado. `docs/dungeon.md` actualizado. F5 pendiente.

## 2026-12-02 · `buffy` · Torre del castillo y transición entre puertas (T-0116)

- `DungeonGenerator` pinta la torre entera de una vez (`FLOOR_ROWS` = la altura pintada del hall,
  16 filas = 512 px por planta, no `HALL_HEIGHT` 22): la base de una planta queda pegada al techo
  de la de abajo y la cámara ya no cruza 6 filas de vacío morado. Las puertas alternan extremos
  por paridad, así que la subida del piso N y la aparición del N+1 comparten X. Las puertas se
  crean en código (`Doors`); `dungeon.tscn` solo lleva capas + `spawn_point`.
- `DungeonLayer._on_floor_changed` funde al jugador, tweena su `global_position` hasta el
  `spawn_point` de la planta nueva (la cámara sube con el cuerpo) y lo vuelve a fundir;
  `Player.door_transition` congela física/input y deja `run_right` en bucle.
- El "la transición no arranca" del WIP era un artefacto del probe: `start()` bloquea F 0,35 s y
  `FallIntro` reescribe la Y del jugador durante la caída inicial. Probe del juego completo:
  entrar → subir 0→1→2 (X 144/1904, cámara y jugador a la altura del spawn) → salir al mundo
  (chunks repintados) → entrar → guardar en la planta 1 → salir → restaurar en la misma posición.
- `docs/dungeon.md` reescrito para la torre. F5 pendiente.

## 2026-12-01 · `buffy` · `GroundProbe`: un punto enterrado se apoya en su sólido (T-0110, T-0112)

- `GroundProbe.rest_surface()` devolvía la loseta **de abajo** cuando el punto ya estaba dentro de
  un sólido: el rayo empezaba dentro de la de arriba y saltaba a la siguiente. En el castillo
  (losetas de 32 px apiladas) y en el relleno del desierto las monedas nacidas dentro del suelo
  se asentaban hasta 115 px por debajo, y la sangre tomaba el piso de abajo como superficie del
  muro y lo cruzaba.
- Ahora comprueba `intersect_point` (capa 1) y, si el punto está dentro, sube 1 px a la vez hasta
  salir del sólido y toma la superficie justo encima: la de ese sólido, no la de un techo lejano.
  Lo comparten monedas, objetos, sangre y hojas.
- `Coin._settle()` vuelve a comprobar la superficie y nunca se asienta por debajo (red para un
  chunk recién pintado cuya colisión aún no está registrada).
- La primera versión lanzaba el rayo desde 512 px por encima del punto enterrado: en el castillo
  acertaba el **techo de la sala** y las monedas se quedaban encima del techo, sin caer. La subida
  px a px lo arregla; la sangre, además, retira por consulta de punto las gotas dentro de un sólido
  una vez descartado el aterrizaje (una que cae puede estar 1–8 px dentro del suelo un frame).
- Probes: escalón del castillo, 2201 muestras de sangre, 0 dentro de sólidos y 44 costras en el
  suelo; 60 monedas por planta nacidas 10 px bajo el suelo (seeds 1/7/42/12345, plantas 0–2) → 0
  debajo y 0 en el techo; monedas del mundo en todos los biomas (40 px encima y 10 px debajo) → 0.
  F5 pendiente.

## 2026-12-01 · `buffy` · Segunda pasada de colores del desierto (T-0115)

- Cielo: fuera el mostaza. `sky_color` pasa a `(0.62, 0.78, 0.92)` y el filtro de pantalla queda
  casi imperceptible (`screen_tint` `(1, 0.97, 0.9, 0.25)`).
- Montañas con tonos medidos del propio arte: `rock_color` `(1.35, 1.12, 0.78)` da la rampa de
  arena `#d9a673`/`#f8c185`/`#90795f`; `forest_color` `(1.45, 1.18, 0.72)` convierte los dos
  pinos de fondo en dunas `#a88851`/`#856c41`; y un canal nuevo (`Biome.vegetation_color` +
  `vegetation_tint_paths`) deja las manchas de vegetación de la montaña en arena sombreada
  `#c8975a` en vez del crema `#fff794` que salía al compartir tinte con los pinos.
- La arena deja de parecer nieve: `effect = "sand"` no construye copos ni recicla partículas. Es
  una franja estática sobre el suelo con los cinco dorados de `desert_ground_tiles.png`
  (`SAND_TONES`), 1–3 px con huecos por hash, granos oscuros y motas sueltas, determinista por
  columna y sin huellas del jugador, así que no se regenera al caminar.
- Comprobado con el frame renderizado (xvfb + OpenGL, muestreo por bandas): cielo `#9ec5e5`,
  montaña `#d9a570`/`#91785d`/`#f9bf82`, dunas `#a88851`/`#856c41`, vegetación `#c8975a`; emisor
  de arena con 0 sprites y 95/95 columnas cubiertas. Golden regenerado: el diff son solo 1.056
  valores `samples/sky` y la comparación vuelve a PASS. F5 pendiente.

## 2026-12-01 · `buffy` · Filtro de pantalla por bioma, clima de arena y montañas del desierto (T-0115)

- `Biome` gana `screen_tint` (RGB multiplica la pantalla, alfa = fuerza),
  `screen_edge_color` (halo radial) y `screen_wobble` (ondulación de calor 0..1).
  `WorldGenerator.screen_filter_at_world_x()` los mezcla en la ventana de transición (cacheado
  por tile) y `scripts/world/biome_screen_filter.gd` (`CanvasLayer` 7) los aplica con un
  `ColorRect` a pantalla completa y shader de textura de pantalla: tinte multiplicativo, borde
  radial y ondulación de 1 px redondeada a píxel entero. Va encima del clima (5) y debajo del
  HUD (10); se esconde sin jugador, sin generador y con el castillo abierto (`is_unloaded()`).
- Desierto: filtro amarillo suave `(1, 0.92, 0.66, 0.5)` con ondulación 0,6; montañas y bosque
  de fondo en tonos arena (`forest_color` 0.72/0,6/0,38 y `rock_color` 0,94/0,76/0,46) y sin
  capa de nieve (`snow_color` alfa 0). Nieve: frío azulado `(0,62, 0,8, 1, 0,45)` y borde más
  azul `(0,3, 0,52, 0,95, 0,4)`.
- Desierto `ambient = "sand"`, densidad 0,4: copia de la receta de nieve en
  `SpriteFusionAmbient` con paleta y ventisquero de arena, dibujada en la capa 5, así que las
  motas y la capa van siempre por encima de los tiles de arena.
- La caché de ambiente metía todo lo que no fuera `snow` en el mismo slot: `sand` y `leaves` se
  pisaban (habría salido arena en el prado y las hojas desaparecían). Ahora hay una clave por
  ambient. Golden del generador en verde (3 seeds) y probe con OpenGL real sin errores de
  shader: capa de arena 95/95 columnas en el desierto, 0 en prado/nieve. F5 pendiente.

## 2026-12-01 · `buffy` · Generador del mundo partido en módulos (T-0114)

- `scripts/world_generator.gd` pasa de 1834 a ~500 líneas y queda como **fachada**: `@export`s,
  `_ready`/`_process`, spawn, `ground_y_at`, `chunk_at_world_x`, `next_structure_x`,
  `_keep_player_inside_world`, `_update_biome_tint` y la API pública delegando.
- Ocho módulos `RefCounted` nuevos en `scripts/world/`: `WorldBiomes`, `WorldTerrain`,
  `WorldPersistence`, `WorldDecor`, `WorldSpawns`, `WorldStructures`, `WorldChunkBuilder` y
  `WorldChunkStreamer`. Dependencias por constructor, sin `get_node` ni globals.
- Refactor puro: ningún `@export` movido ni firma pública cambiada, mismo orden de RNG
  (enemigos → monedas → decor → estructuras), formato de save intacto y señales con
  `bind(spawn_id)` desde el generador.
- Red de seguridad: `tools/world_golden_test.gd` congeló las seeds 1, 12345 y 987654 (chunks
  0..30 y muestreo del mundo) en `tools/golden/`; en verde en todas las fases. Digest en juego
  comparado contra `94c95bd` en un worktree: idéntico.
- `WorldBiomes` se construye de forma perezosa porque `DayNightCycle` pide el cielo en su
  `_ready`, antes del generador; eso destapó una rareza previa (el primer run de bioma se decide
  con seed 0) que se conserva y está anotada en `REFACTOR_NOTES.md`. F5 pendiente.

## 2026-12-01 · `buffy` · Bioma del desierto con suelo propio y cielo por bioma (T-0113)

- Nuevo `resources/world/biomes/desierto.tres` (peso 0,25, a partir del tile 2048, relieve ×0,8,
  esqueletos y arqueros), registrado como cuarto bioma en `WorldGenerator.biomes`.
- Suelo del desierto: `resources/world/tilesets/desert_ground_tileset.tres`, 16 px y source 0,
  con la repisa dorada en la **fila 0** y la base de roca en la **fila 2** (la fila 1 es el hueco
  del marco) y los mismos polígonos de física que el suelo actual, así que la colisión no cambia.
- `Biome` gana `ground_tile_set`, `ground_surface_row`, `ground_fill_row` y `has_grass`, y
  `WorldChunk.paint()` recibe las filas. El desierto no pinta el césped gris, pero conserva su
  `grass_color` arenoso para que el césped de los biomas vecinos se funda hacia él.
- `Biome.sky_color` + `WorldGenerator.sky_color_at_world_x()`: el cielo del bioma bajo el jugador
  se mezcla en la misma ventana que el tinte del suelo y `DayNightCycle` lo usa como color de
  día (la noche se sigue mezclando encima). El valor por defecto es el azul de siempre, así que
  los tres biomas viejos no cambian; el desierto usa una bruma de arena `(0.965, 0.827, 0.596)`.
- Probado con `--check-only` (verde en los cuatro scripts) y un probe headless que pinta un
  chunk con el TileSet del desierto: 21 celdas, filas 0/2 y 0 rects de césped.
- Las líneas horizontales que se veían en partida eran la base del marco repetida: la fila 2 de
  la lámina de 16 px es ahora relleno macizo (cuerpo + muro lateral, sin borde ni huecos), así
  que el suelo ya no se corta cada 16 px. **F5 pendiente**.

## 2026-12-01 · `buffy` · La sangre no cruza los muros del castillo (T-0110)

- El chorro de `SpriteFusionBlood` atravesaba el marco del hall y dejaba costras flotando en el
  vacío morado. La causa: el rayo de superficie solo mira hacia abajo, así que una gota que
  vuela en horizontal pasaba el muro; al salir a una columna sin suelo y estar el mundo
  descargado, el respaldo era el borde del canvas y la costra secaba a media altura.
- `_ground_y()` devuelve `NAN` sin superficie (fuera de la capa 1 y sin mundo cargado) y
  `_step()` retira la gota sin manchar. El respaldo del borde del canvas desaparece.
- Afinado: una gota o niebla a más de 8 px bajo la superficie de su columna (interior de un muro,
  cara frontal del suelo o ascendiendo dentro de un sólido) se retira sin dibujar; el margen
  anterior de 32 px y las gotas ascendentes dejaban sangre sobre el morado del atlas.
- Comprobado con un probe headless: el tileset del castillo (`castle_tiles.gd`, en código) tiene
  hitboxes de 32×32 completas en todos los tiles sólidos; el morado es `SOLID_FILL` (fondo del
  atlas), no un hueco. Render de la sala + sangre simulado y volcado a PNG para revisarlo.
- Docs en `docs/fx.md` y `docs/dungeon.md`. F5 pendiente de matar a un arquero junto a un escalón.

## 2026-12-01 · `buffy` · Atlas del desierto a pixel-art limpio (T-0111)

- `assets/map/structures/dessert_tiles.png` era un reescalado suave: 14 175 colores opacos y
  11 836 píxeles semitransparentes en 416 × 192, de ahí que se viera a medio borroso.
- Ahora es pixel-art: alfa binario (corte en 128, sin antialias) y paleta de **22 tonos**
  elegida por frecuencia con distancia mínima de 13 y mapeo al más cercano, sin tramado.
- Geometría intacta: mismos 416 × 192 (= 13 × 6 tiles de 32), mismos 62 547 píxeles opacos y
  cada pieza sigue pegada al borde inferior de su celda de 32 px, así que encaja con el césped
  y con `castle_tiles.png` igual que antes. El original de Downloads no se toca y la versión
  suave queda en `d42df1e`.
- Las piezas no son estructuras: van a sustituir el césped/tierra del bioma del desierto, y el
  suelo se pinta a 16 px (`TILE_SIZE = 16`; `ground_tile.png` 48 × 64 = 3 × 4 tiles de 16), así
  que las celdas de 32 px eran el doble de grandes. Nuevo
  `assets/map/tile/desert_ground_tiles.png`: 208 × 96 (13 × 6 celdas de 16), piezas de 48 × 48
  (3 × 3 tiles) y barra de 16 × 48, con **9 tonos planos**: el primer corte promediaba los
  bloques de 2 × 2 y se veía blando, así que ahora toma el tono dominante y colapsa la rampa de
  color (tonos separados ≥ 45, más despeckle). El de 32 px se queda tal cual en `structures/`.

## 2026-11-27 · `buffy` · Suelo sólido, hojas y corte de New Game (T-0112)

- Monedas, objetos, sangre y hojas ya no se entierran: `scripts/world/ground_probe.gd`
  (`GroundProbe`) pregunta a la colisión real (capa 1: terreno, castillo y cajas) y, si el punto
  nace dentro de un bloque, busca la superficie desde arriba y lo deja encima.
- La causa de los drops bajo el suelo era el spawn: los enemigos los soltaban a la altura de sus
  pies con ±15 px y las cajas dentro de su propio collider de 16 px; ahora salen siempre arriba.
  Monedas e `ItemPickup` reintentan la búsqueda de suelo en vez de quedarse volando.
- Hojas y nieve: al salir de la vista por un lado con la cámara rápida se rearman a una altura
  aleatoria (antes todas caían desde el borde superior y se amontonaban). El litter decide su
  densidad una sola vez al nacer y vive hasta agotar su vida; no desaparece al cambiar el share.
- Arbustos: solo sueltan hojas al entrar (3, antes 4 y además 9 al salir).
- Cajas del castillo a tamaño nativo de 16 px (estaban ×2 = 32, el doble que el jugador).
- New Game: la cámara del menú usa el offset del jugador `(60, -102)` y `FallIntro` la deja
  clavada en el punto de aterrizaje; el jugador cae desde fuera del encuadre. El clima espera a
  que exista el mundo (antes podía nevar en el prado los primeros frames) y `ground_y_at()` usa
  la fila pintada (tiendas) para el spawn y los VFX.
- Verificado con `--check-only` y probes headless desechables: moneda y objeto nacidos 10 px bajo
  el suelo acaban en 792,4/784,0 con el suelo en 800; sangre a 800; 16 hojas visibles tras 3 s
  corriendo, 2 en el cuarto superior, 0 nieve en el prado. Capturas del menú y del primer frame
  del mundo: cielo y montañas alineados (diferencia media 0–1,8/255); F5 pendiente.
- Afectados: `scripts/world/ground_probe.gd` (nuevo), `coin.gd`, `item_pickup.gd`,
  `enemy_base.gd`, `breakable_block.gd`, `spritefusion_blood.gd`, `spritefusion_ambient.gd`,
  `decor_prop.gd`, `world_generator.gd`, `fall_intro.gd`, `dungeon_generator.gd`,
  `main_menu.gd/.tscn`, `docs/world.md`, `docs/fx.md`, `docs/decor.md`, `docs/dungeon.md`,
  `docs/ui.md` y T-0112.

## 2026-11-27 · `buffy` · Atlas del desierto a la rejilla del juego (T-0111)

- El PNG de `~/Baixades/tileset dessert.png` se copia como
  `assets/map/structures/dessert_tiles.png` (el original no se toca) y se normaliza a la escala
  de estructura del proyecto: **32 px de celda**, 416 × 192 = 13 × 6 tiles.
- Cada pieza va de 290 px a 96 px (LANCZOS, 0,33×) y apoya en el borde inferior de su celda:
  marco hueco, marco con repisa, medio marco y cruz en 3 × 3 tiles; la barra en 1 × 3. Las dos
  filas se conservan porque son dos sombreados distintos.
- `.import` generado con `--headless --import` (sin cambios colaterales) y textura cargada en
  headless a 416 × 192.
- **Sin conectar**: falta decidir si es una estructura del desierto, una variante del castillo
  o un prop suelto.
- Docs: `docs/world.md`.

## 2026-11-27 · `buffy` · La sangre del castillo mancha su propio suelo (T-0110)

- `SpriteFusionBlood._ground_y()` deja de creer la altura analítica del mundo: lanza un rayo
  hacia abajo (512 px) en la capa de física 1 y usa el primer píxel sólido, así que los muros
  y las plataformas del castillo, el terreno por chunks y las cajas paran las gotas. El
  resultado se cachea por columna de 16 px.
- `WorldGenerator.ground_y_at()` queda solo como respaldo y se salta mientras el mundo está
  descargado (`is_unloaded()`), para que una gota perdida no aterrice en terreno que no existe.
- Probe headless: semilla 12345, `ground_y_at(300) = 512` (fila 16) y primera costra en
  `y = 512`. **F5 pendiente.**
- Docs: `docs/fx.md`.

## 2026-11-27 · `buffy` · El mundo ya no puede volver dentro del castillo (T-0102)

- **Causa**: el viaje rápido del debug llamaba a `WorldGenerator.refresh_chunks()`; desactivar
  `process_mode` no frena una llamada directa, así que los chunks se reconstruían alrededor
  del origen y, a `z = 0` frente a las capas `-1..-4` del hall, el mundo viejo aparecía
  congelado encima del castillo.
- `WorldGenerator` gana un cerrojo de streaming (`_unloaded` + `resume_streaming()`),
  `DungeonGenerator` entra en el grupo `dungeon` y `DebugTools` toma la altura de
  `DungeonGenerator.ground_y_at()` dentro del castillo, sin tocar el mundo; KP3/KP0 no hacen
  nada ahí.
- Comprobado con `--check-only`; **F5 pendiente**.
- Docs: `docs/dungeon.md`.

## 2026-11-27 · `buffy` · Ajustes de verdad: vídeo, idioma y controles, y el debug de vuelta (T-0101, T-0107)

- **Panel**: `SettingsPanel` pasa a dos columnas. Vídeo: modo de ventana, resolución, VSync
  (Off/On/Adaptive), tope de FPS (30/60/120/144/sin límite), calidad (Low/High), hojas,
  físicas VFX y **Debug tools**. Gameplay: idioma y la lista de teclas remapeables con
  `Reset keys`.
- **`GameSettings`** (`scripts/game_settings.gd`, singleton perezoso, sin autoload): dueño de
  `[video]`, `[language]`, `[input]` y `[debug]` de `user://settings.cfg`. VSync y FPS se
  aplican al instante y al arrancar; la calidad baja reduce a la mitad las partículas
  ambientales (`spawn_chance`) y los estallidos de `Fx`.
- **Idioma EN/ES** sin reiniciar: diccionario en `GameSettings`, `metadata/locale_key` en las
  etiquetas de las escenas, `localize_tree()` al cambiar y refresco de lo dinámico (tienda,
  prompts, slots, panel de stats, contador de páginas).
- **Controles**: `movement` (derecha/izquierda), `interact`, `inventory` (Tab/I) y
  `use_slot_1..3`; se capturan los valores de `project.godot`, se guardan en `[input]
  bindings` y `Reset keys` los restaura.
- **Debug**: las herramientas del numpad no se borran; se encienden y apagan en
  **Ajustes → Debug tools** (`[debug] tools`) y `DebugTools._set_active()` reacciona en
  caliente. Siguen apagadas por defecto, así que el aviso no puede salir solo.
- Probe headless: panel con 8 filas de teclas, títulos ES/EN, placeholder de semilla
traducido, remapeo aplicado al `InputMap` y reset a F, `particle_scale` 0.5/1.0 y
`DebugHint` creado/eliminado al alternar la casilla. **F5 pendiente.**
- Docs: `docs/ui.md`, `docs/player.md`, `README.md`.

## 2026-11-27 · `buffy` · Volver del castillo ya no deja el mundo abajo (T-0102)

- `DungeonLayer._close_dungeon()` saca el castillo del árbol antes de `queue_free()` y
  llama a `_restore_world_view()`: si la posición de vuelta está a más de 120 px sobre el
  suelo de `ground_y_at()` (partida vieja sin `world_position` o viaje rápido dentro del
  castillo), el jugador baja al suelo; además `Camera2D.reset_smoothing()` y un
  `refresh_chunks()` diferido si el chunk aún no está montado.
- Comprobado por lectura y `--check-only`; **F5 pendiente**.
- Docs: `docs/dungeon.md`.

## 2026-11-27 · `buffy` · Puertas del castillo siempre sobre el suelo (T-0109)

- El bucle de bloques de `CastleLayout.build()` podía dejar 6 columnas sin suelo antes del
  marco derecho; la puerta de salida (columna 59) caía en ese hueco y `_top_at()` devolvía el
  respaldo `MAX_BLOCK_TOP`, así que aparecía volando 4 tiles sobre el fondo del marco.
- `_cover_interior()` estira el último bloque hasta `interior_end + 1` al salir del bucle, antes
  de leer `exit_cell`; es idempotente y no toca las plantas que ya llegaban al marco.
- Ticket T-0109. Comprobado por lectura, F5 pendiente.

## 2026-11-27 · `buffy` · Aviso de debug apagado del todo y hojas de arbusto en dos planos (T-0107, T-0108)

- **T-0107**: `DebugTools.enabled` (`false` por defecto y en `game.tscn`) apaga el nodo
  entero: sin `DebugHint`, sin teclas del numpad y con `Engine.time_scale` en x1. El aviso que
  salía en la captura de Ruben ya no puede aparecer en una partida normal; para depurar se
  marca `enabled` en el inspector. README y `docs/player.md` al día.
- **T-0108**: estallido del arbusto a 4 hojas al entrar y 9 al salir, repartido entre el
  ambiente de delante (`biome_particles`) y una capa nueva `map/behind_leaves` que se dibuja
  tras el terreno y antes de los chunks (`rain = false`, piscina solo para estallidos,
  `burst_z = 0`). La parte de detrás sale desde el jugador (`behind_leaves_follow_player`) y
  `burst_force` sube a 112 con un abanico más amplio. `docs/fx.md` y `docs/decor.md`.
- Comprobado por lectura; F5 pendiente para los dos (profundidad del arbusto y ausencia del HUD).

## 2026-11-27 · `buffy` · Debug del numpad apagado, docs de enemigos cerrados y seis tickets a resueltos

- `DEBUG_TOOLS = false` (T-0005): ningún atajo del numpad toca la partida; el código se queda
  para T-0002 (`KP 3`). README, `docs/items.md` y `docs/player.md` actualizados.
- T-0006 cerrado: `docs/enemies.md` ya documenta lobo, sapo mutante y demonio con los `@export`
  reales, así que los docs sueltos de la rama no hacen falta.
- A `resueltos/`: T-0005, T-0006, T-0056, T-0078, T-0099 y T-0100. Roadmap y enlaces al día.

## 2026-11-27 · `buffy` · `icon_max_width` como constante de tema en la tienda (T-0106)

- `shop_screen.gd:157` asignaba `button.icon_max_width = 16`; en `Button` eso es una
  constante de tema, así que cada `open()` tiraba un error de runtime. Ahora va con
  `add_theme_constant_override("icon_max_width", 16)`.
- Ticket T-0106. Comprobado por lectura, F5 pendiente.

## 2026-11-27 · `buffy` · Puertas alineadas, polvo de piedra y tienda con zona segura (T-0102 parcial, T-0104)

- `CastleLayout` fija la columna de entrada y de salida: todas las plantas del castillo
  comparten la X de las dos puertas.
- `Fx.dust_color`: el polvo de caminar deja de leer el bioma dentro del castillo (gris piedra).
- `EnemyBase` no persigue ni ataca a menos de 96 px de un mercader.
- El stock vendido se recuerda por `spawn_id|resource_path` y viaja en el guardado.
- Sigue pendiente de T-0102 el "mundo congelado" al salir del castillo.
- Docs: `docs/shop.md`, `docs/dungeon.md`.

## 2026-11-27 · `buffy` · Hojas al entrar y salir del arbusto (T-0103) y error de parseo de la tienda (T-0105)

- `SpriteFusionAmbient.burst_leaves()` reutiliza la piscina de hojas del clima; `DecorProp`
  la usa al entrar (7 hojas) y al salir (18), con el tinte del bioma. Sin ambiente cae al
  `fx` viejo. Con las hojas desactivadas no sale nada.
- `shop_screen.gd:176` daba `Parser Error` (`var sold :=` sobre una llamada sin tipo): tipo
  explícito y `call()`, que era lo que impedía abrir la ventana de la tienda.
- Comprobado por lectura; F5 pendiente en los dos.
- Docs: `docs/fx.md`; tickets T-0103 y T-0105.

## 2026-11-27 · `buffy` · Tienda del mercader con stock y precios (T-0078)

- Puesto nuevo (`shop_test.tres` → `scenes/shop/merchant.tscn`) con sprite generado de
  96×96 px y alfa en `assets/map/structures/merchant_stall.png`; se coloca como estructura
  de tipo 1 en prado y bosque rojo (0.2), aplanando su huella y hundido 4 px.
- Stock determinista de 3 consumibles distintos por puesto (`hash` de la posición), sin tocar
  el RNG del chunk; precio derivado de las stats: 20 puntos = 5, 50 = 13, 100 = 25 y 20 para
  los efectos especiales.
- `ShopScreen` a código: pausa el árbol, prompt `F: shop` a 56 px, teclado y ratón, cobra con
  `spend_coins()` comprobando antes monedas y hueco libre; lo comprado queda `sold`.
- Decisiones que bloqueaban T-0078 tomadas con el recorte del planning (stock fijo 3, sin
  recompra, moneda = `current_coins`); la zona segura queda pendiente.
- F5 pendiente: ni el sprite, ni la ventana, ni la compra vistos en el editor.
- Docs: `docs/shop.md` (nuevo, en el índice de `AGENTS.md`), `docs/world.md`; ticket T-0078.

## 2026-11-27 · `buffy` · Puertas negras con F y contenido del castillo (T-0100)

- `Leave`: puerta nueva detrás del spawn (4 tiles, mínimo tile 2) para volver al mundo; el
  `Exit` del fondo sigue subiendo planta. Las dos son rectángulos negros de 32×64 px en
  `z = -1` y ya no se disparan al pisarlas: se usan con F dentro de 56 px.
- Prompt propio: `F: enter` en la escalera y `F: exit` en la puerta de atrás (y en la
  escalera de la última planta). Bloqueo de 0,35 s tras cada reconstrucción para que la
  misma pulsación no salga ni encadene dos plantas.
- Contenido por planta: 3 cajas rompibles (×2, las de las ruinas), 6 monedas y 3 arqueros,
  con RNG derivado de semilla y planta y un nodo `Contents` que se vacía en cada `start()`.
- F5 pendiente: no se ha visto ninguna puerta ni el contenido en el editor.
- Docs: `docs/dungeon.md`; ticket T-0100.

## 2026-11-27 · `buffy` · Estructuras de sprite al fondo y castillo más grande (T-0099)

- `WorldStructure.z_index` pasa a `-1` por defecto: tiendas y puerta del castillo se pintan
  detrás del suelo y del jugador. El `player` es hermano anterior a `map` en `game.tscn`,
  así que a `z_index` 0 cualquier cosa del chunk le pasaba por delante.
- La tienda se hunde 6 px (`y_offset_px`) en vez de 3 y la hierba le tapa la base.
- Las estructuras de tipo `scene` escalan como los sprites con `size_tiles`/`pixel_size`: la
  puerta del castillo pasa de 4 a 8 tiles (64 px → 128 px), con `flatten_ground` y 2 px de
  hundido.
- F5 pendiente: el escalado y el orden de dibujo no se han visto en el editor.
- Docs: `docs/world.md`, `docs/dungeon.md`; ticket T-0099.

## 2026-11-26 · `buffy` · Subida automática estable a cualquier velocidad (T-0097)

- `_try_step_up()` localiza la primera colisión dentro del avance del frame y sube solo
  ese escalón; comprueba hueco y apoyo de 2 px en el destino y anula la velocidad Y para
  no quedar 1 px por debajo del borde siguiente.
- Si el contacto cae justo al final del avance, no consume la subida: `move_and_slide`
  frena contra la cara y el frame siguiente reintenta. Esto corrige los atascos con KP9
  alto y escalones consecutivos.
- Verificado headless: 60/60 casos sintéticos de 8/16 px (anchos, estrechos y encadenados)
  a 1×–64×, y el `game.tscn` real avanzando a 1×/16×/32×/64× sin errores. F5 visual
  pendiente.
- Docs: `docs/player.md`, `docs/world.md`; ticket T-0097.

## 2026-11-26 · `buffy` · Rectángulos espejados y errores de `_lift_rect` (T-0098)

- `EnemyBase._collision_rect()` y `Player._shape_rect()` normalizan el tamaño/radio con
  `absf`: las `attack_range` de los enemigos cuelgan de `flip_pivot`, y al mirar a la
  izquierda su `scale.x = -1` producía un `Rect2` de ancho negativo.
- `SpriteFusionAmbient._lift_rect()` sanea cualquier rectángulo negativo con `Rect2.abs()`
  antes de `get_center()`/`has_point()`, así que las hitboxes espejadas dejan de llenar el
  debugger y las hojas siguen reaccionando.
- Docs: `docs/fx.md`; ticket T-0098.
- Limpieza: la rama de trabajo queda como rama única de consolidación; se borraron 13
  ramas locales y 6 remotas ya fusionadas, y `main` se actualizó a `origin/main`. El
  worktree viejo `GodotSintesi-vfx` se guardó en `stash@{0}` antes de retirarlo.

## 2026-11-26 · `buffy` · Subida automática y borde del manto de nieve (T-0097)

- La subida automática mira el alcance real del movimiento y comprueba que el cuerpo
  elevado tenga apoyo; deja de fallar de forma intermitente al correr y no sube a
  salientes sin suelo.
- Las partículas ambientales vuelven a tener cantidad gradual: `ambient_amount_at_world_x`
  da la cuota 0..1 y `ambient_density_at_world_x` mezcla la densidad del bioma. El manto
  de nieve conserva un borde duro, pero se prolonga por terreno llano hasta el primer
  cambio de altura (subida o bajada), sin cortarse en mitad de una llanura.
- Docs: `docs/player.md`, `docs/world.md`, `docs/fx.md`, `docs/biomes.md`; ticket T-0097.

## 2026-11-26 · `buffy` · Hojas verdes y escasas en el prado (T-0096 ronda 12)

- El prado activa `ambient = "leaves"` con `ambient_density = 0.2`: tiene hojas
  ambientales, pero aproximadamente una quinta parte de las del bosque rojo.
- `Biome.ambient_leaf_color` tiñe de verde las hojas de cielo abierto y el litter del
  prado; las copas de sus árboles ya usan su propio tinte verde. El bosque rojo conserva
  las paletas de otoño y su densidad completa.

## 2026-11-26 · `buffy` · Nieve con ruido, corte de ambiente y puerta del castillo (T-0096/T-0095 ronda 11)

- La nieve recupera un ruido de baja frecuencia (3–7 px) que ondula la superficie sin
  los picos de 1 px que se leían como líneas; el corte en los escalones sigue limpio.
- El ambiente ya no se degrada durante toda la transición: solo se enciende cuando al
  menos el 80 % de la ventana pertenece al bioma (`AMBIENT_SHARE_CUTOFF`).
- La entrada al castillo usa una puerta de 64×64 (4 tiles) en `tower_test.png`, visible
  sobre el suelo; antes era un placeholder de 16×16 con `z_index = -1`.
- `assets/downloads/` queda ignorado: son fuentes externas, no arte de runtime.

## 2026-11-26 · `buffy` · Nieve uniforme sin líneas (T-0096 ronda 10)

- El ventisquero vuelve a una altura uniforme de 3 px sobre el escalón real: fuera las
  pendientes diagonales entre plataformas y los picos de 1 px que se leían como líneas.
- El borde del bloque corta el manto y lo retoma en la repisa inferior; las partículas y
  la huella del jugador conservan su comportamiento.

## 2026-11-26 · `buffy` · TP de hojas, nieve continua, sangre al golpe y castillo restaurado (T-0096/T-0095 ronda 9)

- El re-scatter tras teletransporte ya no asigna hojas a las copas: llena la vista al
  aire; el reciclado normal deja ~35 % bajo copas y el resto repartido.
- La nieve interpola el suelo entre muestras de 16 px para que los escalones no dejen
  líneas verticales; las partículas siguen usando el escalón real.
- `fx.enemy_hit()` lanza un chorro de sangre direccional en cada golpe; la muerte
  conserva el estallido radial.
- Se restauró el castillo de 64 tiles de HEAD (T-0095): el working tree había vuelto a
  la sala antigua de 34 tiles.

## 2026-11-26 · `buffy` · Nieve por píxel y hojas dirigidas (T-0096 ronda 8)

- El ventisquero vuelve a dibujarse píxel a píxel, sin bandas de 16 px ni interpolación
  diagonal entre alturas; cada columna cubre solo su superficie. Sube 1 px, se comprime
  hasta 1 px bajo la huella del jugador con **Enhanced VFX physics** y deja una huella
  baja de 3,5 s.
- Las hojas ya no salen casi solo hacia arriba: el empuje lateral sigue el movimiento o
  el centro de la hitbox. Los golpes limitan a 4 hojas por lote (0,3 s) y correr a 2 por
  lote (0,18 s).

## 2026-11-26 · `buffy` · Hojas interactivas, disolución por píxeles y ajustes VFX (T-0096)

- Todas las copas vivas entran en la lluvia: fuera el 55 %, el cursor por turnos también
  cubre la siembra inicial y el re-scatter tras un TP, así que ningún árbol se queda seco.
- Las hojas reaccionan al jugador y a los enemigos al pasar; correr las lanza más lejos y
  las hitboxes del jugador y de los enemigos levantan las que caen dentro. El litter del
  suelo gana 5 s de vida y cancela su disolución al tocarlo.
- `VfxSettings` (autoload) + `SettingsPanel`: **Leaf particles** apaga hojas, litter y
  ráfagas de arbusto; **Enhanced VFX physics** enciende o apaga gravedad, rebotes y giro.
  Se guardan en `[vfx]` de `user://settings.cfg` sin pisar `[display]`.
- La retirada ya no es un fundido: `assets/vfx/spritefusion/leaf_dissolve.gdshader` descarta
  píxeles aleatorios por texel, tanto en las hojas que caen como en el litter.
- `player.gd` y `enemy_base.gd` exponen `hurt_rect()`, `attack_rects()` e
  `is_attacking_now()`; los enemigos entran en el grupo `enemies`.
- Docs: `docs/fx.md`, `docs/decor.md`, `docs/world.md`, `docs/ui.md`. Sin Godot en esta
  sesión: F5 pendiente.

## 2026-11-26 · `buffy` · Vuelta al hall de tres bloques, sangre radial y hojas estables (T-0093 ronda 6, T-0094)

- `CastleLayout` vuelve al hall de 34×22 con tres bloques y dos fosas, repisas de madera,
  8 ventanas y 2 estandartes; fuera el suelo continuo escalonado, el BFS y el ancho 64.
- `CastlePainter` pinta sin autotiling de 8 vecinos y deja el ladrillo solo en la cara
  superior de cada bloque: laterales y fondo son piedra, sin aspecto de cubo Minecraft.
- La muerte lanza la sangre en radial (dirección 0): más gotas, 360° y menos velocidad
  que el chorro, que ya no sale hacia el lado contrario del cadáver.
- Hojas: probabilidad 0..1 independiente por partícula contra la cuota de su tile (una
  tirada, sin agruparse; si falla queda oculta 5–9 s, un ciclo) y re-scatter a alturas
  aleatorias tras un TP para que no caigan todas de golpe desde arriba; siembra inicial
  sin copas y turnos entre árboles.

## 2026-11-26 · `buffy` · Castillo de 3 a 10 plantas y subida por la puerta (T-0095)

- `DungeonGenerator.max_floors` pasa de 6 a 10: la cascada del 50 % sigue desde la
  planta 3, así que un castillo puede tener de 3 a 10.
- La salida es la escalera: pisarla reconstruye el hall una planta más arriba y emite
  `floor_changed(floor)`; `DungeonLayer` funde a negro, teletransporta al nuevo
  `spawn_point` y vuelve. Solo la última planta emite `exit_requested` y deja el castillo.
- El guardado por planta (T-0080) no cambia: se guarda `{seed, floor}`.

## 2026-11-26 · `buffy` · Hojas: más pequeñas, precargadas y bajo los árboles (T-0093 ronda 5)

- 108 hojas a 0,75 px por píxel de arte (antes 80 a 1 px) y cada una con su propia
  dirección y velocidad de deriva, en vez de todas hacia la derecha.
- Se generan y se reciclan a ±260 px fuera de la vista, con el suelo y la cuota de
  bioma muestreados también en ese margen: al correr ya están cayendo en el tramo que
  va a entrar, sin montones que aparecen de golpe.
- Los árboles vivos entran en el grupo `decor_tree`; el 55 % de las hojas nacen bajo
  una copa visible con el `tint_color` de ese árbol, así que el bosque rojo llueve
  hojas rojas/naranjas bajo sus propios árboles.

## 2026-11-26 · `buffy` · VFX: suelo por tile, transición por densidad y sangre de Sprite Fusion (T-0093 ronda 4, T-0094)

- El suelo se lee y se dibuja por tile de 16 px: el ventisquero de nieve pinta bandas
  completas y las hojas y copos se posan en la fila del bloque, así que dos alturas nunca
  forman una diagonal.
- Fuera el tween de alfa: `ambient_share_at_world_x()` da la cuota 0..1 de cada tile con la
  misma ventana ±`biome_transition_tiles` que tiñe el terreno, y cada partícula se genera
  (o no) contra esa probabilidad; el clima se aclara bloque a bloque, sin transparencias.
- `scripts/fx/spritefusion_blood.gd` porta la receta MIT `blood` de Sprite Fusion: hebras,
  chorro, niebla, gotas, costras que secan 6 s y rampa derivada de `blood_color`; sustituye
  las 4 capas de `CPUParticles2D` en `enemy_death()`.

## 2026-11-25 · `buffy` · VFX anclados al mundo con litter y ventisquero (T-0093)

- La capa de ambiente copia la transformada de cámara: las partículas pasan a
  coordenadas de mundo y se generan/reciclan alrededor del rect visible, no del jugador.
  Al caminar hacen scroll con el terreno en vez de moverse con él.
- Portados los suelos de las recetas: litter de hojas determinista cada 18 px y
  ventisquero de nieve por ruido; los copos cercanos se derriten con fundido.
- `ground_y_at()` por columna de mundo cada 0,1 s; en mazmorra se usa el fondo de vista.

## 2026-11-25 · `buffy` · VFX: escala, suelo y crossfade (T-0093)

- Partículas a 1 px por píxel de arte (`pixel_scale`), la mitad de tamaño.
- `ground_y_at()` muestreado por la transformada de cámara: hojas y nieve se posan,
  descansan con fundido y renacen; sin generador el fondo de pantalla es el suelo.
- `WorldGenerator.ambient_weight_at_world_x()` da la cuota del blend de ±32 tiles y
  los efectos la persiguen, así que hojas y nieve se funden a lo largo de ~64 tiles.

## 2026-11-25 · `buffy` · VFX ambientales de Sprite Fusion (T-0093)

- `scripts/world/spritefusion_ambient.gd` porta `falling-leaves` y `snow` de la
  librería VFX gratuita (MIT) de Sprite Fusion: 80 hojas con 3 siluetas y 4 paletas
  de otoño, y 440 copos en tres profundidades con cristales animados y viento.
- `biome_particles.gd` cambia sus `CPUParticles2D` por estos emisores `Sprite2D`;
  el contrato del bioma (`ambient`) y el fundido de 0,4 s no cambian.
- Fuentes y licencia en `assets/vfx/spritefusion/`; validado en headless, falta F5.

## 2026-11-25 · `test/fusion-structure` — pisos aleatorios por semilla (T-0093)

- `DungeonGenerator` reemplaza `@export var floors` por `min_floors` (3) y `max_floors` (6) como exports.
- `floor_count()` es ahora determinista y derivado de la semilla: garantiza `min_floors` y luego intenta añadir pisos con una tirada del 50 % encadenada (cada piso extra requiere que el anterior también saliera exitoso) hasta `max_floors`.
- `_compute_floor_count(seed)` usa salt `0xDEAD_F100R` para no colisionar con las semillas por planta.
- La identidad seed → número de pisos es reproducible: la misma semilla siempre produce el mismo castillo con el mismo número de plantas.

## 2026-11-25 · `test/fusion-structure` — pasillo procedural continuo, autotiling 8-vecinos y salida diferida (T-0093)

- `DungeonGenerator._on_exit_body_entered()` emite `exit_requested.emit.call_deferred()` para evitar el error de físicas (`flushing queries`) al reconstruir chunks al salir.
- `CastleTiles` añade `SOLID_FILL` (`25`, `#423a51`) a `build_walls()`; `CastlePainter._paint_solid_grid()` construye un grid booleano `solid[x, y]` (marco + bloques) y resuelve bordes, esquinas exteriores e interiores (`27`–`30`) por sus 8 vecinos, eliminando huecos, bordes dobles y recortes negros.
- `CastleLayout` amplía el hall a `64` tiles, baja el techo (`TOP_ROW = 6`) con ventanas/estandartes en `y = 8`, sustituye las fosas por un suelo continuo escalonado (alternando escalones de piedra y subidas de 2–3 tiles con plataformas mínimas) y verifica alcanzabilidad por BFS (`tested_layouts=20 failed=0`).

## 2026-11-25 · `opencode-jorge` · T-0080 guardado y carga dentro de la mazmorra

- `DungeonLayer.save_state()` (`{}` en el mundo o `{seed, floor, position,
  world_position}`) y `restore_from_save()`: la carga descarga el mundo, genera la planta
  guardada y teletransporta al jugador. `enter()` y la carga comparten `_open_dungeon()`.
- `scripts/save_game.gd`: guardar dentro escribe `run/position`/`run/meters` del mundo y
  añade `[dungeon] state`; `request_load()` lo lee en `SaveGame.data["dungeon"]`. Sin
  subir `VERSION`: las partidas viejas leen `{}`.
- `scripts/game.gd` llama a `restore_from_save()` tras `refresh_chunks()`.
- Entrar por una puerta sigue empezando en la planta 0; solo cargar restaura otra planta.
- Verificado en headless (Godot 4.7.2): guardar dentro, continuar en la planta 1, salir al
  punto de la puerta y liberar la mazmorra; `game.tscn`/`dungeon_test.tscn` sin errores.
  Falta F5 de Ruben.
- Revisión de T-0093 (de `buffy`) en la misma sesión: probe del hall, comentario muerto de
  `CastleTiles` y `UILayer` en `dungeon_test.tscn` para que F6 no suelte errores.

## 2026-11-24 · `buffy` · T-0093 fondo original sin shader

- Eliminado el shader de recorte y sus materiales: el PNG del atlas nunca se
  modificó; su púrpura `#423a51` es el fondo original y los bordes de ladrillo
  terminan contra él sin el degradado inventado.
- `DungeonVoid` es ahora un `Polygon2D` opaco del mismo púrpura en `z=-5`, por
  encima del parallax del mundo y debajo de `Back`. El interior de los bordes
  usa otra vez el fondo original, como el borde del mapa.
- Probe con fondo falso magenta: no aparece dentro del hall. F5/F6 pendientes.

## 2026-11-24 · `buffy` · T-0093 orientación del marco y fondo del dungeon

- Solo el marco que rodea la sala vuelve a la orientación interior: borde
  `24/20/22/19` y esquinas `28/29/27/30`; los bloques de suelo conservan
  `20/24/19/22` con esquinas `18/21/26/23`.
- El fondo normal del mundo se colaba porque el parallax está en `z = -100` y el
  `CanvasLayer -10` quedaba detrás. `DungeonVoid` pasa a ser un `Polygon2D`
  oscuro en `z = -5`: tapa el parallax, queda debajo de `Back` y mantiene el
  negro del exterior y de las fosas.
- Chequeo visual con fondo falso magenta: no debe verse dentro del hall. F5/F6
  pendientes.

## 2026-11-24 · `buffy` · T-0093 corrección de paredes/suelo

- El atlas tiene esquinas reales: marco y suelo usan bordes `20/24/19/22` y
  esquinas `18/21/26/23`; el canto claro queda fuera del ladrillo. Las piezas
  interiores `27–30` no se usan.
- El púrpura `#423a51` pasa a ser clave de color con
  `resources/shaders/castle_cutout.gdshader`; `Back` deja de pintar `25` y
  `DungeonVoid` (CanvasLayer oscuro) da el negro exterior y de las fosas.
- Chequeo headless: marco/esquinas correctos, fosas/exterior sin celdas de
  fondo y materiales activos; F5/F6 pendientes.

## 2026-11-24 · `buffy` · T-0093 rework: sala de referencia por capas

- La mazmorra pasa de cadena de salas a **una sala de 34 × 22**: tres bloques de
  suelo, dos fosas, ocho ventanas 2×2, dos estandartes y tres plataformas de madera.
- El fondo deja de estar oscurecido; las fosas tienen repisa de madera one-way.
- Separación por responsabilidades en `scripts/structures/castle/`: `CastleLayout`
  (datos), `CastleTiles` (atlas/colisión), `CastlePainter` (capas) y
  `DungeonGenerator` (ciclo de vida). `WorldGenerator`/`WorldStructure` no se tocan.
- La capa `Floor` se renombra a `Platforms`; `Walls` conserva la colisión completa.
  Verificado con probe headless KP3 → F (semilla `20261124`, plantas 0/1); faltan F5/F6.

## 2026-11-24 · `buffy` · Mazmorra del castillo como hall de plataformas (T-0093)

- `dungeon_generator.gd`: el castillo pasa de sala plana a hall abierto con 7/9
tramos en filas 32–34, huecos de 2–3 tiles, repisa inferior con escalón de
recuperación, losas sobre huecos anchos y ruta alta con escalera en la sala central.
- El fondo de piedra `41` llega hasta el marco inferior y solo se recorta a vacío en
las fosas; las plataformas usan el remate `18` (claro arriba) en vez del `24` de techo.
- Ventanas cada 5 tiles y estandartes al 25/50/75 % del ancho. Capturas finales en
`vault/estructuras/platform_f0_*.png` y `platform_f1_*.png`.
- Verificado con harness headless (KP3 → F, semilla `20261124`, plantas 0/1): sin
errores de script. Falta F5/F6 de Ruben.

## 2026-11-24 · `buffy` · Tilemap del castillo sin huecos (T-0091)

- `dungeon_generator.gd`: el atlas no tiene un ladrillo continuo (las celdas
  `20/25/26/30` llevan el interior morado), así que `Back`, muros y techo usan la
  losa completa `41` y el remate `31`; `Floor` fija `32`/`40`.
- `_build_rooms()` reparte las salas en 4–11 tiles y la última ya no se lleva el
  resto (20 medidos con la semilla de prueba).
- Ventanas 2×2 dejan un tile antes de la partición; ventanas y estandartes no se
  colocan sobre la salida.
- Verificado con harness de renderizado (KP3 → F, plantas 0/1); falta F5/F6 de
  Ruben. `docs/dungeon.md` actualizado.

## 2026-11-24 · `buffy` · Interior de castillo y salida sin tirón (T-0089, T-0090)

- T-0090: el interior explorable usa `assets/map/structures/castle_tiles.png` (atlas 8×6
  de 32 px de `map.zip`): losas de piedra en `Back`, ladrillo naranja en `Walls`/techo,
  piedra en `Floor` y ventanas/estandartes en la nueva capa `Decor`. Celdas de 32 px,
  salas de 75×6 tiles, puerta de 4 tiles y pad de salida de 32×64 px.
- T-0089: `WorldGenerator._update_chunks()` usa la X del jugador si la cámara suavizada
  está a más de media vista + margen; la salida de la mazmorra ya no genera todos los
  chunks hasta el origen (medido a 200 000 px: 49 chunks → 5, 140 ms).
- `docs/dungeon.md` y `docs/world.md` actualizados; validado en headless, falta F5/F6.

## 2026-11-24 · `buffy` · Bugs de la fusión (T-0088)

- `DungeonLayer` coloca la mazmorra en `WORLD_OFFSET` (y −10000): ocultar/pausar `map` no desactiva la colisión de sus tiles y una montaña podía atrapar al jugador.
- `ruin_tileset.tres`: la piedra clara 8 ya tiene polígono de cuadro completo, así que las piedras del frente son sólidas; un patrón sin `tileset` se descarta y las piedras del frente se dibujan detrás del decor.
- `docs/world.md`/`docs/dungeon.md` corregidos (campo `weight` inexistente, física real del atlas, offset).

## 2026-11-24 · `buffy` · Fusión de estructuras + arte de la mazmorra (T-0088)

- `test/fusion-structure`: merge de `feat/bloques-rompibles` (T-0074/T-0075/T-0076) y
  `feat/estructura-explorable` (T-0079/T-0087); se conservan estructuras, cajas y puertas.
- La mazmorra deja `ground_tile.png` y pinta con el atlas de ruinas: ladrillo oscuro
  (`ruin_tiles_dark.png`) en fondo, techo y muros; piedra clara (`ruin_tiles.png`) en el
  suelo, con relleno oscuro debajo y física de cuadro completo.
- `docs/dungeon.md`, T-0079 y T-0088 actualizados.

## 2026-11-24 · `buffy` · Entrada a la mazmorra desde el mundo (T-0087)

- `scenes/structures/dungeon_entrance.tscn` + `scripts/world/dungeon_entrance.gd`:
  bloque negro placeholder con `Area2D`; F entra en la mazmorra.
- `WorldGenerator` coloca una puerta fija en el chunk 0 y una tirada por chunk, sin
  mover enemigos, monedas ni decor; `DungeonLayer` (`scenes/game.tscn`) oculta y pausa
  el mundo, instancia `dungeon.tscn` y la salida devuelve al jugador al mismo punto.
- `docs/dungeon.md`; pendiente F5 de Ruben y la persistencia por piso (T-0080).

## 2026-11-24 · `buffy` · Interior explorable MVP (T-0079)

- `scenes/structures/dungeon.tscn` + `scripts/world/dungeon_generator.gd`: mazmorra de 2
  pisos con semilla, salas separadas por muros con puerta, arte de ruinas
  (`ruin_tiles_dark.png` para fondo/muros y `ruin_tiles.png` para el suelo),
  `spawn_point`, `exit_requested` y `save_state()`/`load_state()` puros.
- `scenes/structures/dungeon_test.tscn` + `scripts/world/dungeon_test.gd` (F6; teclas 1/2).
- `docs/dungeon.md` nuevo + fila en el índice de `AGENTS.md`. Pendiente F6 de Ruben.
- La puerta desde el mundo se añadió en T-0087; el estado por piso sigue en T-0080.

## 2026-11-24 · `feat/bloques-rompibles` — cajas rompibles en las ruinas

| Qué | Dónde | Ticket |
|---|---|---|
| `BreakableBlock` (40 de vida, 1–3 monedas al romperse, "ya roto" persistido) colocado por `crates_per_ruin` dentro de las ruinas; clave `world/broken` en el guardado | `scripts/world/breakable_block.gd`, `scenes/world/breakable_block.tscn`, `scripts/world_generator.gd`, `scripts/save_game.gd`, `docs/world.md` | [T-0076](tickets/resueltos/T-0076-bloques-rompibles.md) |

## 2026-11-19 · `opencode-jorge` · Quemadura a 1 s, maestría a 40 px y stats visibles

| Qué | Dónde | Ticket |
|---|---|---|
| Tick de quemadura de 0.5 s a 1 s (el número por tick se dobla solo; el dps total no cambia) | `EnemyBase._update_dots()` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Maestría a distancia: ya no mide una distancia fija; solo aplica a proyectiles y solo si estás fuera del `attack_range` del enemigo | `PassiveItems.on_projectile_attack()`, `PlayerPassives.trigger_projectile_passives()`, `RangedMasteryPassive` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Ficha del objeto en el inventario: ahora muestra crit, velocidad, ataque, vida, armadura, quemadura y flecha (antes solo `bonus`/`reduction`/`heal_per_tick`) | `scenes/inventory/inventory_screen.gd::_stats_text()` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Panel de stats: Crit. chance en **rojo** cuando supera el valor base; se reconstruye si `_ready()` corrió antes de que existiera `UILayer` | `scripts/player.gd::_update_crit_color()`, `_update_stats_ui()` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |

- F5 pendiente.

## 2026-11-19 · `opencode-jorge` · Quemaduras visibles y arco periódico

| Qué | Dónde | Ticket |
|---|---|---|
| Quemadura al 20 % del golpe/s (mín. 1 dps), número naranja + brasas por tick y DOT activo en el muñeco | `AshesPassive`, `PenaPassive`, `EnemyBase`, `fx`, `training_dummy` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Arco: el primer golpe melee fija al enemigo; dispara cada 0.6 s hasta que muera y golpear a otro reapunta; el clic siempre es melee | `scripts/player.gd`, `BowPassive`, `arco_basico.tres` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Códice del bromista: sin knockback; cada proyectil da +5 % de velocidad 3 s, máximo +15 % | `TricksterCodexPassive`, `player_projectile.gd`, `codice_bromista.tres` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |
| Flecha visible, orientación corregida, hitbox 26×10 y barrido por raycast | `player_arrow.tscn`, `player_projectile.gd` | [T-0075](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) |

- F5 pendiente.

## 2026-11-19 · `opencode-jorge` · Debug: loadout T-0054 y muñeco inmortal

| Qué | Dónde | Ticket |
|---|---|---|
| Botón `Apply T-0054 items` que limpia inventario/pasivas y equipa los 14 objetos | `scripts/debug_tools.gd`, `scenes/inventory/inventory.gd` | [T-0074](tickets/pendientes/T-0135-debug-loadout-y-dummy.md) |
| `TrainingDummy` inmortal, quieto, sin ataque, sin daño de contacto y sin loot | `scripts/enemies/training_dummy.gd`, `scenes/enemies/training_dummy.tscn` | [T-0074](tickets/pendientes/T-0135-debug-loadout-y-dummy.md) |

- El muñeco se instancia 96 px a la derecha del spawn y no forma parte de biomas,
  chunks ni partidas guardadas.
- F5 pendiente.
## 2026-11-18 · `opencode-jorge` · Estructuras por chunk (T-0074)

- `WorldStructure` (`scripts/world/structure.gd`) y 2 `.tres` de prueba con PNG
  placeholder: el bioma decide cuántas y cuáles, el generador las coloca por chunk con la
  semilla, apoyadas en el suelo, con márgenes y sin pisar la X de los enemigos.
- Sin colisión ni parallax; detrás del decor y de `Solid`/`GrassPaint`.
- Ficheros: `scripts/world/structure.gd` (nuevo), `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/structures/`, `assets/map/structures/`,
  `resources/world/biomes/{pradera,bosque_rojo}.tres`, `docs/world.md`, `docs/biomes.md`.
- Pendiente de F5 (rama `feat/estructuras-chunk`).

## 2026-11-17 · `buffy` · Merge de T-0054 y limpieza de ramas

| Qué | Dónde | Ticket |
|---|---|---|
| PR #8: `fix-items.icons` (Jorge) mergeada en `main` con **commit de merge** (no squash, para no perder sus commits `0860fd8`, `2477e74`, `5075d31`) | `main` `a16c11f` | [T-0054](tickets/resueltos/T-0054-nuevos-objetos-ideas.md) |

- Conflictos de 7 ficheros resueltos conservando los dos lados; `items.md` y
  `colgante_hierro.md` se quedan en `en proceso` a propósito (T-0073).
- Ramas borradas (locales y en `origin`) tras el merge: todas las de features ya
  integradas. Solo queda `main`.
- Trazabilidad: `feat/enemigos-demon-toad-werewolf` (punta `a5b95d9`, 2026-11-03) se
  borra porque su código entró en T-0019; lo único que no estaba en `main` eran packs
  de arte sin adoptar (`assets/enemies/Slime_*`, `ArcherHero`, `PixelRats`) y docs
  viejos que sustituye `docs/enemies.md`.

## 2026-11-17 · `opencode-jorge` · Editor: caché y servidor viejo (T-0073)

- `Cache-Control: no-store` en HTML/CSS/JS/API, `?v=5` en las URLs y comprobación de
  versión: si el servidor en marcha es antiguo, la página avisa de que hay que reiniciarlo.
- La ficha `colgante_hierro` quedó a medias por un guardado con el servidor viejo (el
  catálogo decía `icono asignado` y la ficha `en proceso`); se deja `en proceso` en los dos
  para que `pendientes.py` la siga listando.

## 2026-11-17 · `opencode-jorge` · Editor: alta, borrado y estado editable + `pendientes.py` (T-0073)

- Estado editable otra vez, cargando el real de la ficha; si cambias contenido y no tocas
  el estado, se guarda `en proceso`.
- `+ Nuevo` crea ficha desde plantilla (consumible/pasiva) y su fila de catálogo en orden;
  `Borrar objeto` elimina ficha y fila. Los `.tres` no se tocan en ningún caso.
- `vault/items-editor/pendientes.py`: lista las fichas `en proceso` y sus diferencias con
  el `.tres` (nombre, descripción, icono, valores) o avisa de que falta el recurso.
- Arreglado el parseo de fichas con tablas alineadas (`colgante_hierro` salía vacía).

## 2026-11-17 · `opencode-jorge` · Editor de objetos: estado real y valores en avanzadas (T-0073)

- El estado ya no sale siempre `en proceso`: se muestra el estado real de la ficha y el
  servidor fuerza `en proceso` al guardar (el `.tres` no se toca).
- Los valores del recurso se mueven a un desplegable de opciones avanzadas, aclarando que
  salen de la ficha y no del `.tres`.

## 2026-11-17 · `opencode-jorge` · Editor de objetos: CSS, iconos y fuente `.md` (T-0073)

- El servidor servía `style.css`/`app.js` como `text/plain` y el navegador los ignoraba:
  ahora se manda el MIME correcto y las rutas son relativas.
- Los iconos de la lista pedían `/items/*.png` (404); ahora `/assets/*.png`. Los 44 cargan.
- La lista se construye desde `vault/items/*.md` (el catálogo solo rellena huecos); el
  editor añade `?slug=` y un visor del `.md` guardado, y el estado arranca en `en proceso`.

## 2026-11-17 · `opencode-jorge` · Editor web de objetos (T-0073)

- `vault/items-editor/`: servidor Python (stdlib) + página que lista los 44 objetos con
  buscador y filtros por estado, y edita nombre, textura, estado, habilidad y valores del
  recurso. Guarda en la ficha y en su fila de `vault/items.md`, y deja el objeto
  `en proceso` con el pendiente "aplicar en el `.tres` y en el juego" (no toca los `.tres`).
- Arranque: `python3 vault/items-editor/server.py` → http://127.0.0.1:8765.
- Probado con `--root` sobre una copia del vault; la UI no se ha abierto en navegador.

## 2026-11-17 · `opencode-jorge` · Inventario legible y slots fijos (T-0072)

- Fuentes del panel derecho del inventario a 15 (nombre) y 12 (stats/descripción);
  cabeceras 13, contador 11 y preview 96 px.
- `ItemDescription.clip_text`: con nombre/stats/descripción largos la ventana ya no crece
  (mínimo 248 px en vez de 404).
- `InventorySlot.expand_icon = true` en la escena: el slot manda (18×18 HUD, 40×40
  inventario) y el icono se adapta; los 4 iconos de 32×32 ya no estiran la barra.
- Las 44 fichas de `vault/items/` regeneradas desde los `.tres` (valores, icono y estado).

## 2026-11-17 · `opencode-jorge` · Sincronizar el vault tras el F5 (T-0068)

- Ruben confirmó que todo lo que estaba en `revision` funciona probado en el editor:
  **52 tickets cerrados en bloque** (T-0001, T-0002, T-0017–T-0029, T-0030–T-0049,
  T-0051–T-0067) con sus casillas de F5 marcadas. T-0001 queda absorbido por T-0019.
- **T-0002 descartado**: no hay skills y no las habrá.
- Diseño de objetos confirmado: solo consumibles (huecos 1/2/3, ampliables) y
  coleccionables con una habilidad pasiva, siempre activa o condicional (taparrabos =
  siempre). **Sin armas, nunca.** `ideas.md` §4.1 y las decisiones 14-16 reescritas;
  `docs/items.md` con la nota de taxonomía; `docs/passives.md` y `vault/items.md` con
  "coleccionable" como nombre de diseño; `roadmap.md` sin skills/armas ni cerrados.
- `estado.md` reescrito: `main` en `3001492` con PR #1 y #3 mergeados, árbol limpio y
  siguiente paso T-0003 + coleccionables del arquero.
- Árbol: `mutant_toad.tscn` revertido (el editor borraba `node_paths`, el script ya tiene
  `get_node_or_null`) y `.obsidian/` añadido a `.gitignore`.

## 2026-11-17 · `fix-items.icons` — nuevos objetos de `ideas.md`

| Qué | Dónde | Ticket |
|---|---|---|
| 14 objetos nuevos (arquero, esqueleto, fantasma y demonio), arco cargado, invulnerabilidad, teleport, rata, DOT de quemadura y loot en cuatro enemigos; `Fragmento` queda fuera | `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/collectables/*.gd`, `resources/*.tres`, `scenes/collectables/player_arrow.tscn`, `scenes/enemies/*.tscn`, `docs/items.md`, `docs/player.md`, `docs/enemies.md`, `vault/ideas.md`, `vault/pasivas/arquero.md` | [T-0054](tickets/resueltos/T-0054-nuevos-objetos-ideas.md) |

## 2026-11-13 · `main` — correcciones de iconos de pasivas

| Qué | Dónde | Ticket |
|---|---|---|
| Ajustes de sprites pedidos y renombrados `Hunter's Faith` y `Sanguine Ruby`; preview de cambios | `resources/armadura_*.tres`, `resources/cazador.tres`, `resources/codicia.tres`, `resources/colmillo_lobo.tres`, `resources/corazon_hierro.tres`, `resources/garras_lobo.tres`, `resources/moco.tres`, `resources/piel_lobo.tres`, `resources/pies_ligeros.tres`, `resources/pulso_vampirico.tres`, `assets/items/sanguine_ruby.png`, `docs/items.md` | [T-0071](tickets/resueltos/T-0071-ajustes-iconos-pasivas.md) |

## 2026-11-13 · `main` — iconos de pasivas pendientes

| Qué | Dónde | Ticket |
|---|---|---|
| 34 pasivas con un `item###.png` distinto y adecuado (amuletos, anillo, armaduras, garras, botas...); `Focus` excluido; preview antes/despues | `resources/adn_hombre_lobo.tres`, `resources/amuleto_*.tres`, `resources/anillo_vigor.tres`, `resources/armadura_*.tres`, `resources/*.tres`, `docs/items.md`, `docs/pasivas-antes-despues.png` | [T-0070](tickets/resueltos/T-0070-iconos-pasivas-pendientes.md) |

## 2026-11-13 · `main` — iconos de consumibles y tiers de pociones

| Qué | Dónde | Ticket |
|---|---|---|
| Vida/estamina en tiers 20/50/100 con sus iconos; `Vital Essence` -> `Vigorizing Pie`; `Mucus Heart` -> `Mucus Essence`; preview antes/despues | `resources/pocion_*.tres`, `resources/elixir_vida.tres`, `resources/bebida_tonificante.tres`, `resources/esencia_vital.tres`, `resources/corazon_mucosil.tres`, `docs/items.md`, `docs/pociones-antes-despues.png` | [T-0069](tickets/resueltos/T-0069-iconos-consumibles-y-pociones.md) |

## 2026-11-12 · `main` — tope de pendiente en el terreno

| Qué | Dónde | Ticket |
|---|---|---|
| `max_step_tiles` (1) acota cada columna a ±1 fila de la anterior, con cadena cacheada por chunk y costuras exactas; fuera `_terrain_at_tile()` | `scripts/world_generator.gd`, `docs/world.md` | [T-0049](tickets/resueltos/T-0049-barreras-verticales-en-el-terreno.md) |

## 2026-11-10 · `main` — coords y seed en el debug, semilla al crear mundo

| Qué | Dónde | Ticket |
|---|---|---|
| El overlay de debug añade `pos`, `tile` y la seed de la partida; Nueva partida pide semilla (vacío = aleatoria) y se pasa al generador por `SaveGame.pending_seed` | `scripts/debug_tools.gd`, `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/save_game.gd`, `scripts/world_generator.gd` | [T-0048](tickets/resueltos/T-0048-coords-seed-en-debug-y-semilla-al-crear-mundo.md) |

## 2026-11-10 · `main` — fondo del menú igual que el del spawn

| Qué | Dónde | Ticket |
|---|---|---|
| La `Camera2D` del menú pasa a la posición del spawn (808, 773): las capas de pinos dejan de separarse y el menú encaja con el juego | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd` | [T-0047](tickets/resueltos/T-0047-fondo-del-menu-igual-al-spawn.md) |

## 2026-11-10 · `main` — pantalla completa sin bandas (viewport adaptativo)

| Qué | Dónde | Ticket |
|---|---|---|
| Fuera las bandas sin volver al factor fraccional: la escala es entera y el viewport crece a `ventana / factor` (más mundo visible); lista ampliada a 18 resoluciones | `scripts/ui/settings_panel.gd` | [T-0046](tickets/resueltos/T-0046-pantalla-completa-sin-bandas.md) |

## 2026-11-10 · `main` — parallax sin tirones: escala entera también en fullscreen

| Qué | Dónde | Ticket |
|---|---|---|
| Fuera `STRETCH_FRACTIONAL`: la escala es siempre entera (fullscreen 1080p = 2× con bandas), lo que elimina el tirón de las montañas; la lista de resoluciones pasa a ser solo múltiplos exactos del viewport | `scripts/ui/settings_panel.gd` | [T-0045](tickets/resueltos/T-0045-parallax-a-tirones-escala-fraccional.md) |

## 2026-11-10 · `main` — biomas por tramos y sangre por enemigo

| Qué | Dónde | Ticket |
|---|---|---|
| Biomas por tramos con duración mínima/máxima (sin microbiomas ni gigabiomas), desbloqueo por distancia y mundo generado solo hacia la derecha con tope en el borde izquierdo | `scripts/world_generator.gd`, `scripts/world/biome.gd`, `resources/world/biomes/nieve.tres` | [T-0044](tickets/resueltos/T-0044-biomas-por-tramos-y-solo-derecha.md) |
| `blood_color` por enemigo en el estallido de muerte (por defecto, el rojo de siempre) | `scripts/enemies/enemy_base.gd`, `scripts/fx.gd` | [T-0043](tickets/resueltos/T-0043-sangre-por-enemigo.md) |

## 2026-11-10 · `main` — pausa, ajustes compartidos y guardado

| Qué | Dónde | Ticket |
|---|---|---|
| Pausa con Esc (Reanudar / Ajustes / Guardar y salir), panel de ajustes reutilizado por menú y pausa, fullscreen y resoluciones no múltiplo a pantalla completa con `STRETCH_FRACTIONAL`, y guardado mínimo en `user://savegame.cfg` que Continúa donde se dejó | `scenes/ui/pause_menu.tscn`, `scenes/ui/settings_panel.tscn`, `scripts/ui/pause_menu.gd`, `scripts/ui/settings_panel.gd`, `scripts/save_game.gd`, `scripts/game.gd`, `scripts/player.gd`, `scenes/inventory/inventory.gd`, `scripts/collectables/player_passive.gd`, `scripts/world_generator.gd`, `scripts/world/fall_intro.gd` | [T-0042](tickets/resueltos/T-0042-menu-de-pausa-y-guardado.md) |

## 2026-11-10 · `main` — menú principal con ajustes

| Qué | Dónde | Ticket |
|---|---|---|
| Menú con Nueva partida, Continuar (solo si hay `user://savegame.cfg`), Ajustes y Salir; panel de ajustes con modo de ventana y resoluciones múltiplo del viewport guardadas en `user://settings.cfg` | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `docs/ui.md` | [T-0041](tickets/resueltos/T-0041-menu-principal-y-ajustes.md) |

## 2026-11-10 · `main` — banda de montaña con el color del bioma

| Qué | Dónde | Ticket |
|---|---|---|
| `MountainBase` pasa a teñirse con el `forest_color` del bioma oscurecido 0.35 (la pradera reproduce el `#283D43`), con la misma transición por bloque que pinos y roca | `scripts/world_generator.gd`, `docs/world.md`, `docs/ui.md` | [T-0040](tickets/resueltos/T-0040-mountainbase-color-de-bioma.md) |

## 2026-11-10 · `main` — caída inicial más corta

| Qué | Dónde | Ticket |
|---|---|---|
| Caída de entrada de 520→260 px y 300→620 px/s (~0,7 s en total con los 6 tiles del generador); red de seguridad de 6→3 s | `scripts/world/fall_intro.gd`, `docs/player.md` | [T-0039](tickets/resueltos/T-0039-caida-inicial-mas-corta.md) |

## 2026-11-10 · `main` — fuera skills, 3 consumibles

| Qué | Dónde | Ticket |
|---|---|---|
| Inventario de 3 consumibles con teclas 1-3; `Skills` eliminado y `docs/items.md` convertido en catálogo completo | `scenes/inventory/inventory.gd`, `inventory_ui.gd`, `inventory_screen.gd`, `inventory_screen.tscn`, `scripts/collectables/Skills.gd`, `project.godot`, `docs/items.md` | [T-0038](tickets/resueltos/T-0038-quitar-skills-3-consumibles.md) |

## 2026-11-09 · `main` — loot por enemigo, sin presets

| Qué | Dónde | Ticket |
|---|---|---|
| `item_drops` por escena con `LootEntry`; una sola tirada de objetos que suma probabilidades y elige ponderado, y monedas en tirada aparte (varias posibles) | `scripts/enemies/enemy_base.gd`, `scripts/resources/loot_entry.gd`, `scenes/enemies/{orc,werewolf,mutant_toad,slime}.tscn` | [T-0037](tickets/resueltos/T-0037-loot-por-enemigo-sin-presets.md) |

## 2026-11-09 · `main` — slimes en el bosque y menos lobos

| Qué | Dónde | Ticket |
|---|---|---|
| Bosque rojo: 2 slimes nuevos y lobos de 2 a 1 por chunk | `resources/world/biomes/bosque_rojo.tres` | [T-0036](tickets/resueltos/T-0036-slime-y-lobo-en-bosque.md) |

## 2026-11-09 · `main` — lobo menos agresivo

| Qué | Dónde | Ticket |
|---|---|---|
| Embestida a 150 px/s, 40 % del diámetro de detección y 1,5 s parado en el destino antes de repetir | `scripts/enemies/werewolf.gd` | [T-0035](tickets/resueltos/T-0035-lobo-menos-agresivo.md) |

## 2026-11-06 · `main` — inventario al doble

| Qué | Dónde | Ticket |
|---|---|---|
| Ventana 744×380, paneles 168/272/232, fuentes 16-20, huecos 40×40 y coleccionables 32×32 con el icono expandido; el HUD no cambia | `scenes/inventory/inventory_screen.tscn`, `scenes/inventory/inventory_screen.gd` | [T-0034](tickets/resueltos/T-0034-inventario-al-doble.md) |

## 2026-11-06 · `main` — la sacudida respeta el encuadre de cámara

| Qué | Dónde | Ticket |
|---|---|---|
| La sacudida se suma al `offset` base de la `Camera2D` (60, −70) y lo restaura al terminar, en vez de dejarlo a cero y recentrar la vista para siempre | `scripts/fx.gd` | [T-0033](tickets/resueltos/T-0033-sacudida-camara-offset-base.md) |

## 2026-11-05 · `main` — daño en el panel y ambiente más ancho

| Qué | Dónde | Ticket |
|---|---|---|
| Fila `Daño` en el panel de stats y panel bajado a (5, 82) para no pisar las monedas | `scripts/player.gd` | [T-0032](tickets/resueltos/T-0032-panel-dano-y-ambiente-horizontal.md) |
| Emisión de hojas/copos al doble de ancho (extents X ×1,2) y al doble de cantidad (56 hojas, 440 copos) | `scripts/world/biome_particles.gd` | [T-0032](tickets/resueltos/T-0032-panel-dano-y-ambiente-horizontal.md) |

## 2026-11-05 · `main` — parry retocado y estadísticas del jugador

| Qué | Dónde | Ticket |
|---|---|---|
| Parry de 0,2 s con enfriamiento de 0,3 s, aviso dorado al abrir la ventana y +30 stamina al acertar; la guardia ya no empuja | `scripts/player.gd`, `scripts/fx.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| Estadísticas base: `attack_speed`, `crit_chance`, `crit_damage`, `luck` (la velocidad es `move_speed`); crítico con FX propio | `scripts/player.gd`, `scripts/fx.gd`, `scripts/enemies/enemy_base.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| Panel `UILayer/StatsPanel` a la izquierda, siempre visible y alpha 0,6 | `scripts/player.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| La suerte suma `luck × 0,01` a todas las probabilidades de drop | `scripts/enemies/enemy_base.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |

## 2026-11-05 · `main` — polvo del bioma, parry y física de pickups

| Qué | Dónde | Ticket |
|---|---|---|
| Polvo teñido con el `grass_color` del bioma (verde en pradera) | `scripts/fx.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Ventana de parry de 0,18 s con chispas, `¡PARRY!`, destello y sacudida | `scripts/player.gd`, `scripts/fx.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Monedas con gravedad, rebote y vaivén; nacen 40 px sobre el suelo | `scripts/collectables/coin.gd`, `scripts/world_generator.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Objetos con salto inicial al dropearse (`drop_hop` 150 px/s) | `item_pickup.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |

## 2026-11-05 · `main` — polvo a los pies, sangre grande y moco por la hitbox

| Qué | Dónde | Ticket |
|---|---|---|
| El polvo de saltar/aterrizar/correr nace a ras de suelo (`_feet_offset()`) | `scripts/player.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |
| Muerte de enemigo con reventón de sangre en 4 capas y sacudida leve | `scripts/fx.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |
| Moco emitido en caja por toda la hitbox, no desde el centro | `scripts/collectables/moco_emitter.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |

## 2026-11-05 · `main` — efectos de combate y feedback de HUD

| Qué | Dónde | Ticket |
|---|---|---|
| Nodo `fx`: chispas, estallidos, polvo, chispas de pickups, números de daño, sacudida y flash rojo | `scripts/fx.gd`, `scenes/game.tscn` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Enganches de VFX en jugador, enemigos, monedas y pickups | `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/collectables/coin.gd`, `item_pickup.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Pop del contador de monedas y latido de la barra de vida con poca vida | `scripts/player.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Fundido y viento en hojas/copos | `scripts/world/biome_particles.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |

## 2026-11-05 · `main` — nieve separada, bioma de nieve y ambiente

| Qué | Dónde | Ticket |
|---|---|---|
| Overlay del bosque corregido (ya no incluye piedra ni nieve) y nieve extraída a `mountain2_snow.png`, dibujada encima y sin teñir | `assets/map/background/mountain2_gray.png`, `mountain2_snow.png`, `scenes/game.tscn` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| `Biome.rock_color` para la piedra; bioma de nieve con sus colores y enemigos; pesos 0.55/0.3/0.2 | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/*.tres` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| Bosque rojo 1.35/1.1 y pradera 0.95 de amplitud | `resources/world/biomes/*.tres` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| Hojas rojas y copos de nieve por bioma (`Biome.ambient`) | `scripts/world/biome_particles.gd`, `scenes/game.tscn` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |

## 2026-11-05 · `main` — un tono por capa de fondo

| Qué | Dónde | Ticket |
|---|---|---|
| Gris calibrado por capa (cercano 92, lejano 116, montaña 172/211) para que los tres fondos no queden del mismo color | `assets/map/background/{pine1,pine2,mountain2}_gray.png` | [T-0026](tickets/resueltos/T-0026-fondos-con-tono-propio-por-capa.md) |
| El tinte de cada bioma conserva los tres escalones de profundidad en pradera y bosque rojo | `resources/world/biomes/*.tres`, `docs/world.md` | [T-0026](tickets/resueltos/T-0026-fondos-con-tono-propio-por-capa.md) |

## 2026-11-05 · `main` — gris medio y verde original en la pradera

| Qué | Dónde | Ticket |
|---|---|---|
| Fondos de vegetación con gris medio (~113–129) en vez del gris claro (~165) | `assets/map/background/pine1_gray.png`, `pine2_gray.png`, `mountain2_gray.png` | [T-0025](tickets/resueltos/T-0025-gris-medio-y-verde-original-pradera.md) |
| `Biome.forest_color` separa el tinte de los fondos del césped; la pradera recupera `(27,45,45)` y el bosque rojo usa un rojo saturado | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/*.tres` | [T-0025](tickets/resueltos/T-0025-gris-medio-y-verde-original-pradera.md) |

## 2026-11-05 · `main` — fondos tintables y terreno por bioma

| Qué | Dónde | Ticket |
|---|---|---|
| Pinos y bosque de la montaña en gris claro; solo los píxeles verdes/teal se convierten y la punta de la montaña queda sin teñir | `assets/map/background/pine1_gray.png`, `pine2_gray.png`, `mountain2_gray.png`, `scenes/game.tscn` | [T-0024](tickets/resueltos/T-0024-fondos-tintables-y-terreno-por-bioma.md) |
| Bosque rojo con relieve más marcado: amplitud ×1.7 y frecuencia ×1.25, mezcladas en la transición de 256 bloques | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/bosque_rojo.tres` | [T-0024](tickets/resueltos/T-0024-fondos-tintables-y-terreno-por-bioma.md) |

## 2026-11-05 · `main` — biomas por bloque y más bosque rojo

| Qué | Dónde | Ticket |
|---|---|---|
| Bioma y césped decididos por bloque, con transición de 256 bloques (1 chunk) en vez de por chunks | `scripts/world_generator.gd`, `scripts/world/chunk.gd`, `scenes/world/chunk.tscn` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |
| Bosques de fondo teñidos al cambiar de bloque | `scripts/world_generator.gd` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |
| Más bosque rojo: pesos 0.6/0.4 y biomas de ~8 chunks (`biome_frequency` 0.12) | `resources/world/biomes/*.tres`, `scripts/world_generator.gd` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |

## 2026-11-05 · `main` — KP5 inmortal, pasivas sin stack y caducidad de pickups

| Qué | Dónde | Ticket |
|---|---|---|
| KP5 alterna la inmortalidad del jugador y el aviso de debug lo muestra | `scripts/debug_tools.gd`, `scripts/player.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |
| Las pasivas equipadas no vuelven a recogerse ni a dropearse (`has_passive`/`add_passive` + pool filtrado) | `scripts/collectables/player_passive.gd`, `scripts/collectables/passive_items.gd`, `scripts/enemies/enemy_base.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |
| Pickups: borrado a los 60 s desde el spawn; parpadeo a los 25 s y desaparición a los 30 s desde que se ven; monedas excluidas | `item_pickup.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |

## 2026-11-03 · `main` — voladores fuera, reparto y banda plana

| Qué | Dónde | Ticket |
|---|---|---|
| Fantasma y demonio desactivados (`DISABLED_ENEMY_SCENES`) y recuento base a `[4, 2, 1, 2, 2, 2]` | `scripts/world_generator.gd` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Enemigos repartidos en huecos iguales a lo ancho del chunk (±25 % de ruido) | `scripts/world_generator.gd` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Banda plana `#283D43` bajo las montañas en menú y partida | `scenes/main_menu.tscn`, `scenes/game.tscn` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Docs de todo el trabajo acumulado y primer commit de la tanda | `docs/`, `vault/` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) / [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |

## 2026-11-03 · `main` (local, sin commit) — arranque, drops y dificultad

| Qué | Dónde | Ticket |
|---|---|---|
| Caída inicial arreglada: sin parqueo de cámara (saltaba ~270 px al enganchar) y de 2200 → 520 px (~1,7 s) | `scripts/world/fall_intro.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Drops bastante más raros: moneda al 45 %, objeto al 30 %, `Raro` 0.25 y 2 monedas por chunk (antes 8) | `scripts/enemies/enemy_base.gd`, `scripts/world_generator.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Desactivados los 6 objetos originales (loot, debug y los dos pickups de prueba de `game.tscn`) | `scripts/enemies/enemy_base.gd`, `scenes/inventory/inventory.gd`, `scenes/game.tscn` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Balance: `maza` +2, `colmillo_lobo` +3, `pies_ligeros` 10 %, `piedra_oro` 10 % | `resources/*.tres` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Enemigos algo más fuertes (vida ×1.35, daño ×1.25) y slime más pequeño (×1.2) | `scripts/enemies/enemy_base.gd`, `scenes/enemies/slime.tscn` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Más enemigos por chunk con escalada: 3 en los chunks 0–1 y hasta 16 más adelante | `scripts/world_generator.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Fix: los 11 objetos del compañero apuntaban a `assets/icons/`, que no existe | `resources/*.tres` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |

## 2026-11-03 · `main` (local, sin commit)

| Qué | Dónde | Ticket |
|---|---|---|
| Fixes de prueba: relleno bajo las montañas, sin negro de transición, caída lenta (~7 s), enemigos al doble, iconos a 16 px y enemigos más cerca del spawn | `scenes/main_menu.tscn`, `scripts/world/fall_intro.gd`, `scenes/enemies/*.tscn`, `resources/*.tres`, `scripts/world_generator.gd` | [T-0018](tickets/resueltos/T-0018-menu-principal-y-caida.md) / [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| Todo lo del compañero (demonio, sapo, lobo, slime, esqueleto, arquero + 11 objetos) y loot por enemigo según su tabla | `scenes/enemies/*.tscn`, `scripts/enemies/*.gd`, `scripts/collectables/*`, `resources/*.tres`, `scripts/player.gd`, `scripts/world_generator.gd` | [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| 8 pasivas nuevas de rana y slime + sección `vault/pasivas/` con un `.md` por enemigo | `resources/*.tres`, `scripts/collectables/`, `vault/pasivas/` | [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| Nombre del juego **OffBeaten Path** + menú principal (cielo, nubes y montañas) y caída desde el cielo al empezar, como pantalla de carga | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `project.godot`, `scenes/game.tscn` | [T-0018](tickets/resueltos/T-0018-menu-principal-y-caida.md) |
| Ciclo día/noche: día 5 min, noche 3 min; la noche solo cambia el color del cielo | `scripts/world/day_night.gd`, `scenes/game.tscn` | [T-0014](tickets/resueltos/T-0014-ciclo-dia-noche.md) |
| Debug: velocidad x1/x2/x4 (KP7/8/9) y viaje rápido KP4/KP6 | `scripts/debug_tools.gd`, `scripts/player.gd`, `scenes/game.tscn` | [T-0015](tickets/resueltos/T-0015-debug-velocidad-y-viaje.md) |
| Noche: estrellas, montañas más oscuras y velo negro del 10% | `scripts/world/day_night.gd` | [T-0016](tickets/resueltos/T-0016-noche-estrellas-y-velo.md) |
| Debug: las velocidades x2/x4 pasan a x5/x20 | `scripts/debug_tools.gd` | [T-0015](tickets/resueltos/T-0015-debug-velocidad-y-viaje.md) |
| Pasivas de ogro y lobo (9): recursos, efectos y calidad | `resources/*.tres`, `scripts/collectables/*Passive.gd`, `scripts/enemies/enemy_base.gd` | [T-0017](tickets/resueltos/T-0017-pasivas-ogro-y-lobo.md) |
| Fix: `day_night.gd` no parseaba (dos líneas comidas) y `NightBonusPassive` no infería `night_now`; UID obsoleto en `ghost_projectile.tscn` | `scripts/world/day_night.gd`, `scripts/collectables/NightBonusPassive.gd`, `scenes/enemies/ghost_projectile.tscn` | [T-0017](tickets/resueltos/T-0017-pasivas-ogro-y-lobo.md) |

## 2026-10-29 · `main`

| Commit | Qué | Ticket |
|---|---|---|
| `a914593` | Loot de enemigos: parentar antes de `global_position` (el offset del chunk se sumaba dos veces) | [T-0011](tickets/resueltos/T-0011-fix-loot-drops.md) |
| `47647cb` | Cámara: seguimiento sobre `player.global_position` (el lag era permanente) | [T-0009](tickets/resueltos/T-0009-fix-camara.md) |
| `0e92787` | `stretch/scale_mode="integer"`: fullscreen a 2× exactos | [T-0010](tickets/resueltos/T-0010-fix-escala-entera.md) |
| `09d1679` | Saltos de 1 tile repartidos en 3 frames (máx. 6 px/frame) | [T-0009](tickets/resueltos/T-0009-fix-camara.md) |
| `932d79b` | Cámara redondeada a píxel entero; 2 chunks extra cargados | T-0009 / T-0013 |
| `6f79135` | Escala 2× entera, subida de escalón sin frenar, primer chunk seguro | T-0009 / T-0010 |

## 2026-10-25 → 2026-10-27 · `main`

| Commit | Qué | Ticket |
|---|---|---|
| `30b45de` | Más holgura de spawn (el fantasma atacaba al aparecer); cámara en física | T-0009 |
| `b9204c9` | Subida de escalones sin tirones; montañas más suaves | T-0009 |
| `bea8591` | Costuras de chunk, chunks de 256 tiles y menos enemigos | T-0013 |
| `e201ecd` | BIG REFACTOR de escala de pantalla | T-0010 |
| `19d7363` | Mundo procedural con montañas, chunks dinámicos y persistencia | T-0013 |

## 2026-10-22 → 2026-10-23 · `main`

- Pasivas paginadas en HUD (10 filas) e inventario (6 filas): `37fd815`.
- Inventario movido a `scenes/inventory/`, `InventorySlot` reutilizable en HUD: `7dfdd41`, `dbff31f` (T-0012).

## 2026-10-14 → 2026-10-15 · `main`

- Sistema de objetos: inventario de 5 huecos, consumibles, pasivas y loot enemigo (`2530489`, `8e52811`, `4c7f595`, `58c4a0f`) (T-0012).
- Recogida automática al tocar y física de drops (T-0011).

## 2026-09-17 → 2026-10-13 · base

- Movimiento, suelo y tilemaps; parallax y assets (Jorge: `7dd0e62`, `317c66a`, `60f4808`).
- Enemigo base, fantasma con TP y proyectil; orcos 2.0 (Jorge: `9aac4dc`, `1dba7bd`).
- Monedas, stamina y barra de vida.

## Rama del compañero (NO integrada)


**`origin/feat/enemigos-demon-toad-werewolf`** · `685bc30` (2026-10-27, Jorge) · base `58c4a0f` (2026-10-15) · 1 commit sobre su base.

Aporta tres enemigos completos (escena + script + doc) y assets:

| Enemigo | Scripts | Escenas | Doc de la rama |
|---|---|---|---|
| Demonio volador | `demon.gd`, `demon_fire.gd` | `demon.tscn`, `demon_fire.tscn` | `docs/enemigo_demon.md` |
| Sapo mutante | `mutant_toad.gd`, `toad_projectile.gd` | `mutant_toad.tscn`, `toad_projectile.tscn` | `docs/enemigo_mutant_toad.md` |
| Lobo | `werewolf.gd` | `werewolf.tscn` (+ `werewolf.tscn` y `plantilla_enemy.tscn` en la raíz) | `docs/enemigo_werewolf.md` |

También toca `scripts/player.gd` (knockback/knockup/`is_guarding`) y `scripts/world_generator.gd` (zonas). Detalle y plan de integración: [T-0001](tickets/resueltos/T-0001-integrar-enemigos-companero.md).

## 2026-11-13 · `feat/decor` — el lobo vuelve a moverse y elige salida tras el stun

| Qué | Dónde | Ticket |
|---|---|---|
| Arreglo: faltaba la rama `RECOVER` en el `match` del lobo, así que tras su primera embestida se quedaba quieto para siempre; ahora retoma el ataque o vuelve a vagar | `scripts/enemies/werewolf.gd`, `docs/enemies.md` | [T-0064](tickets/resueltos/T-0064-lobo-recuperacion-y-stun.md) |
| Al salir del stun el lobo elige al azar entre embestir y saltar (`stun_jump_chance` 0.5) en vez de repetir siempre embestida | `scripts/enemies/werewolf.gd` | [T-0064](tickets/resueltos/T-0064-lobo-recuperacion-y-stun.md) |

## 2026-11-13 · `feat/decor` — la cima mantiene su color original fuera de la nieve

| Qué | Dónde | Ticket |
|---|---|---|
| El canal `snow` se usa en todos los biomas: por defecto `(0.72, 0.66, 0.65)` devuelve el color original de la cima (±5 % medido), prado añade `(0.715, 0.675, 0.625)` y bosque rojo `(0.74, 0.65, 0.625)` como mini toque, y la nieve sigue en blanco | `scripts/world/biome.gd`, `resources/world/biomes/{pradera,bosque_rojo}.tres`, `docs/biomes.md` | [T-0063](tickets/resueltos/T-0063-cimas-blancas-nieve.md) |

## 2026-11-13 · `feat/decor` — la capa de nieve cubre toda la cima

| Qué | Dónde | Ticket |
|---|---|---|
| `mountain2_snow.png` solo recogía el tono de brillo (5.944 px) y dejaba la cara iluminada y la de sombra como roca teñida: se regenera con los tres tonos de la roca (blanco puro / `222, 230, 242` / `150, 162, 180`, 39.554 px) y la capa pasa a mostrarse solo en el bioma nevado (`snow_color` con alpha 0 por defecto) | `assets/map/background/mountain2_snow.png`, `scripts/world/biome.gd`, `resources/world/biomes/nieve.tres`, `docs/biomes.md` | [T-0063](tickets/resueltos/T-0063-cimas-blancas-nieve.md) |

## 2026-11-13 · `feat/decor` — cimas blancas en la nieve

| Qué | Dónde | Ticket |
|---|---|---|
| La capa de nieve de la montaña de fondo (`mountains/Sprite2DSnow`) gana su propio canal (`Biome.snow_color`, `snow_tint_paths`): el bioma nevado la empuja por encima de blanco (`1.55, 1.6, 1.65`) para que la cima quede blanca pura, y su `rock_color` sube a `(0.92, 0.94, 0.98)` | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/nieve.tres`, `docs/biomes.md` | [T-0063](tickets/resueltos/T-0063-cimas-blancas-nieve.md) |

## 2026-11-13 · `feat/decor` — el parry perfecto aturde al lobo

| Qué | Dónde | Ticket |
|---|---|---|
| `Player.parried(attacker)` avisa al enemigo del parry: el lobo corta la embestida y se queda en `STUN` 0.8 s (`parry_stun_time`, destello azulado) antes de volver al aviso. Su `charge_speed` baja a 140 (sigue por encima del paseo, 130) y `uses_custom_contact_damage()` evita que el daño de contacto genérico se sume a su hitbox | `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/enemies/werewolf.gd`, `docs/enemies.md`, `docs/player.md` | [T-0062](tickets/resueltos/T-0062-lobo-parry-aturdimiento.md) |

## 2026-11-13 · `feat/decor` — contador de metros arriba al centro

| Qué | Dónde | Ticket |
|---|---|---|
| `UILayer/Meters` muestra los bloques recorridos desde el spawn arriba al centro (`0 m` al empezar, negativos detrás del inicio) con `WorldGenerator.meters_at()` y refresco solo al cambiar de bloque; el guardado escribe `[run] meters` y Load lo enseña junto a las monedas | `scenes/game.tscn`, `scripts/game.gd`, `scripts/world_generator.gd`, `scripts/save_game.gd`, `scripts/ui/main_menu.gd`, `docs/ui.md` | [T-0061](tickets/resueltos/T-0061-contador-de-metros.md) |

## 2026-11-13 · `feat/decor` — aviso al guardar sin hueco libre

| Qué | Dónde | Ticket |
|---|---|---|
| New Game ya no borra la run más antigua en silencio: con los tres slots llenos, Start abre `LoadDialog` en modo sobrescritura (`No free slots — overwrite which run?`) para elegir qué partida se reemplaza; las filas muestran metros y monedas | `scripts/save_game.gd`, `scripts/ui/main_menu.gd`, `docs/ui.md` | [T-0060](tickets/resueltos/T-0060-guardado-en-tres-slots.md) |

## 2026-11-13 · `feat/decor` — arreglo: la pantalla de muerte no aparecía

| Qué | Dónde | Ticket |
|---|---|---|
| El editor abierto había reserializado `game.tscn` y borrado el nodo `DeathScreen`, así que al morir no se mostraba nada; vuelve el nodo a la escena y `Game._ensure_death_screen()` instancia `death_screen.tscn` si falta (comprobado headless: `screen_visible=true`, `paused=true`) | `scenes/game.tscn`, `scripts/game.gd`, `docs/ui.md` | [T-0059](tickets/resueltos/T-0059-pantalla-de-muerte-y-fin-de-run.md) |

## 2026-11-13 · `feat/decor` — menú con New Game, Continue y Load

| Qué | Dónde | Ticket |
|---|---|---|
| Vuelve el menú de New Game/Continue: Continue carga `latest_slot()` (el slot escrito más recientemente, la última run cerrada) y un botón Load abre `LoadDialog` con los tres slots (`Play` para cargar, `Erase` para liberar, `Back`/Esc); New Game escribe en el primer slot libre o, si los tres están llenos, en el más antiguo | `scripts/ui/main_menu.gd`, `scenes/main_menu.tscn`, `scripts/save_game.gd`, `docs/ui.md` | [T-0060](tickets/resueltos/T-0060-guardado-en-tres-slots.md) |

## 2026-11-13 · `feat/decor` — tres slots de guardado

| Qué | Dónde | Ticket |
|---|---|---|
| El guardado único pasa a tres runs en `user://run_slot_N.cfg` con `SaveGame.current_slot`: el menú estrena tres filas de slot (`Play` continúa o empieza una run nueva, `Erase` libera el slot) y "Guardar y salir" escribe en el slot en curso; empezar en un slot ocupado borra el guardado viejo al instante | `scripts/save_game.gd`, `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/ui/pause_menu.gd`, `docs/ui.md` | [T-0060](tickets/resueltos/T-0060-guardado-en-tres-slots.md) |

## 2026-11-13 · `feat/decor` — pantalla de muerte y fin de la run

| Qué | Dónde | Ticket |
|---|---|---|
| Morir ya no deja la partida abierta: `player.died` llega a `Game._on_player_died()`, que borra el slot de la run, espera 1.4 s y muestra `DeathScreen` (`You died` + seed/monedas + Menú principal/Salir) con el árbol pausado; una run muerta no se guarda ni se puede continuar | `scripts/player.gd`, `scripts/game.gd`, `scripts/save_game.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/death_screen.gd`, `scenes/ui/death_screen.tscn`, `scenes/game.tscn`, `docs/player.md`, `docs/ui.md` | [T-0059](tickets/resueltos/T-0059-pantalla-de-muerte-y-fin-de-run.md) |

## 2026-11-13 · `feat/decor` — atravesar enemigos cuesta vida

| Qué | Dónde | Ticket |
|---|---|---|
| El jugador ya no empuja a los enemigos al andar: slime, esqueleto y arquero bajan a `collision_mask` 1 (como el resto) y, al cruzar un cuerpo enemigo, recibe `body_contact_damage` (5) con `body_contact_cooldown` (1 s) por enemigo, vía `take_damage_from()` para que el guardia frontal lo pare | `scripts/player.gd`, `scenes/enemies/{slime,skeleton,archer}.tscn`, `docs/player.md`, `docs/enemies.md` | [T-0058](tickets/resueltos/T-0058-atravesar-enemigos-con-dano.md) |

## 2026-11-13 · `feat/decor` — vegetación nevada casi blanca

| Qué | Dónde | Ticket |
|---|---|---|
| La nieve estrena tintes de vegetación casi blancos (`0.98/0.88/0.78` con 3/3/2) para que arbustos y árboles vivos se lean escarchados en vez de grises | `resources/world/biomes/nieve.tres`, `docs/decor.md`, `docs/biomes.md` | [T-0057](tickets/resueltos/T-0057-decoraciones.md) |

## 2026-11-12 · `feat/decor` — tercera pasada de decoraciones

| Qué | Dónde | Ticket |
|---|---|---|
| Troncos ya no se tiñen: la copia tintada se genera por píxel en runtime y solo recolorea las hojas verdes, con `modulate` en blanco; separación mínima de 3 tiles mediante slots estratificados; densidad baja a 20/26/10 por chunk (pradera/bosque rojo/nieve); la nieve deja el 40% de sus árboles muertos con `decor_dead_tree_ratio` | `scripts/world_generator.gd`, `scripts/world/decor_prop.gd`, `scripts/world/biome.gd`, `resources/world/biomes/*.tres`, `docs/decor.md` | [T-0057](tickets/resueltos/T-0057-decoraciones.md) |

## 2026-11-12 · `feat/decor` — segunda pasada de decoraciones

| Qué | Dónde | Ticket |
|---|---|---|
| Decoración más grande (×1.7–1.9) y decidida por bioma: 32 por chunk en pradera (~13 árboles), 52 en bosque rojo (~35 árboles) y 24 en nieve, con tipos y pesos propios; tintes ponderados (rojo 6 / naranja 3 / amarillo 1 en bosque rojo); rocas a `z_index` −1 detrás de árboles y arbustos; arbustos se inclinan al pasar y sueltan 7 hojas vía `fx.leaves()` | `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/decor_prop.gd`, `scripts/fx.gd`, `resources/world/biomes/`, `docs/decor.md`, `docs/biomes.md`, `docs/world.md`, `docs/fx.md` | [T-0057](tickets/resueltos/T-0057-decoraciones.md) |

## 2026-11-12 · `feat/decor` — decoraciones de bioma

| Qué | Dónde | Ticket |
|---|---|---|
| Arbustos, árboles y rocas de `assets/map/decor` se spawnean por chunk detrás del suelo, apoyados en la superficie, sin colisión ni parallax; arbustos y árbol vivo usan copias grises y cada decorado tinta con un color aleatorio del array `decor_colors` del bioma (3 verdes, 3 rojos/naranjas, 3 verdes fríos) | `scripts/world_generator.gd`, `scripts/world/biome.gd`, `resources/world/biomes/`, `assets/map/decor/`, `docs/decor.md`, `docs/biomes.md`, `docs/world.md`, `AGENTS.md` | [T-0057](tickets/resueltos/T-0057-decoraciones.md) |

## 2026-11-12 · `main` — auditoría de documentación

| Qué | Dónde | Ticket |
|---|---|---|
| Docs de enemigos e items reescritos con datos verificados; nuevos `biomes`, `loot` y `passives`; corregidos mundo (ventana, biomas, caída), UI (debug), jugador (stats), historial y README; el vault estrena mapa de documentación con los huecos reales | `docs/`, `README.md`, `AGENTS.md`, `vault/documentacion.md`, `vault/pasivas/` | [T-0056](tickets/resueltos/T-0056-auditoria-documentacion.md) |

## 2026-11-12 · `main` — monedas arriba a la izquierda con icono

| Qué | Dónde | Ticket |
|---|---|---|
| `UILayer/coins` deja de ser un label de pantalla completa (en viewports grandes caía sobre el panel de stats) y pasa a rect fijo (26, 26)–(120, 42) con un `coin_icon` de 16×16 (primer frame de `MonedaD.png`) al lado | `scenes/game.tscn`, `scripts/player.gd`, `docs/ui.md` | [T-0055](tickets/resueltos/T-0055-monedas-arriba-a-la-izquierda-con-icono.md) |

## 2026-11-12 · `main` — viaje rápido sobre el terreno

| Qué | Dónde | Ticket |
|---|---|---|
| KP4/KP6 aterrizan `teleport_above_ground_tiles` (4) por encima del suelo del destino en vez de 10 tiles sobre la posición actual, y refrescan los chunks en el mismo frame | `scripts/debug_tools.gd`, `scripts/world_generator.gd`, `README.md`, `docs/player.md` | [T-0054](tickets/resueltos/T-0054-viaje-rapido-sobre-el-terreno.md) |

## 2026-11-12 · `main` — montaña en la barrera izquierda y debug de velocidad nuevo

| Qué | Dónde | Ticket |
|---|---|---|
| El borde izquierdo deja de ser un corte al vacío: 56 columnas pintadas como montaña, 2 escalones de 1 tile escalables andando y luego paredes de 4 filas (64 px, más que el salto) hasta `min_height`, con cresta plana; el tope del jugador pasa a la última columna pintada | `scripts/world_generator.gd`, `scripts/world/chunk.gd`, `docs/world.md` | [T-0052](tickets/resueltos/T-0052-montana-en-la-barrera-izquierda.md) |
| Debug de velocidad: KP7 parte a la mitad, KP9 duplica sin tope y KP8 resetea a x1 (antes x1/x5/x20); `game_speed` pasa a `start_speed` y la etiqueta muestra el factor | `scripts/debug_tools.gd`, `README.md`, `docs/player.md` | [T-0053](tickets/resueltos/T-0053-debug-velocidad-mitad-doble.md) |

## 2026-11-12 · `main` — fuera las elevaciones exageradas del bosque rojo

| Qué | Dónde | Ticket |
|---|---|---|
| Bosque rojo a 0.95/1.0 (como la pradera): su ×1.35 de amplitud y ×1.1 de frecuencia creaban montañas de 30–40 tiles con tramos de hasta 123 escalones; el peor relieve baja de 36 a 26 tiles y los tramos a 11–14 | `resources/world/biomes/bosque_rojo.tres`, `docs/world.md` | [T-0051](tickets/resueltos/T-0051-elevaciones-exageradas-del-bosque-rojo.md) |
| Revertido el terreno con losas de T-0050 (suelos de 2 tiles demasiado frecuentes): vuelve el tope de ±1 de T-0049 | `scripts/world_generator.gd` | [T-0050](tickets/resueltos/T-0050-terreno-redondeado-en-vez-de-escalera.md) |

## 2026-11-12 · `main` — terreno redondeado en vez de escalera

| Qué | Dónde | Ticket |
|---|---|---|
| Fuera el tope de ±1: `_shaped_step()` mantiene losas y pega paredes de 2 tiles (3 muy rara) para que las laderas no sean diagonales de un escalón por columna | `scripts/world_generator.gd`, `docs/world.md` | [T-0050](tickets/resueltos/T-0050-terreno-redondeado-en-vez-de-escalera.md) |

## 2026-11-12 · `main` — tope de pendiente en el terreno

| Qué | Dónde | Ticket |
|---|---|---|
| `max_step_tiles` (1) acota cada columna a ±1 fila de la anterior, con cadena cacheada por chunk y costuras exactas; fuera `_terrain_at_tile()` | `scripts/world_generator.gd`, `docs/world.md` | [T-0049](tickets/resueltos/T-0049-barreras-verticales-en-el-terreno.md) |

## 2026-11-10 · `main` — coords y seed en el debug, semilla al crear mundo

| Qué | Dónde | Ticket |
|---|---|---|
| El overlay de debug añade `pos`, `tile` y la seed de la partida; Nueva partida pide semilla (vacío = aleatoria) y se pasa al generador por `SaveGame.pending_seed` | `scripts/debug_tools.gd`, `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/save_game.gd`, `scripts/world_generator.gd` | [T-0048](tickets/resueltos/T-0048-coords-seed-en-debug-y-semilla-al-crear-mundo.md) |

## 2026-11-10 · `main` — fondo del menú igual que el del spawn

| Qué | Dónde | Ticket |
|---|---|---|
| La `Camera2D` del menú pasa a la posición del spawn (808, 773): las capas de pinos dejan de separarse y el menú encaja con el juego | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd` | [T-0047](tickets/resueltos/T-0047-fondo-del-menu-igual-al-spawn.md) |

## 2026-11-10 · `main` — pantalla completa sin bandas (viewport adaptativo)

| Qué | Dónde | Ticket |
|---|---|---|
| Fuera las bandas sin volver al factor fraccional: la escala es entera y el viewport crece a `ventana / factor` (más mundo visible); lista ampliada a 18 resoluciones | `scripts/ui/settings_panel.gd` | [T-0046](tickets/resueltos/T-0046-pantalla-completa-sin-bandas.md) |

## 2026-11-10 · `main` — parallax sin tirones: escala entera también en fullscreen

| Qué | Dónde | Ticket |
|---|---|---|
| Fuera `STRETCH_FRACTIONAL`: la escala es siempre entera (fullscreen 1080p = 2× con bandas), lo que elimina el tirón de las montañas; la lista de resoluciones pasa a ser solo múltiplos exactos del viewport | `scripts/ui/settings_panel.gd` | [T-0045](tickets/resueltos/T-0045-parallax-a-tirones-escala-fraccional.md) |

## 2026-11-10 · `main` — biomas por tramos y sangre por enemigo

| Qué | Dónde | Ticket |
|---|---|---|
| Biomas por tramos con duración mínima/máxima (sin microbiomas ni gigabiomas), desbloqueo por distancia y mundo generado solo hacia la derecha con tope en el borde izquierdo | `scripts/world_generator.gd`, `scripts/world/biome.gd`, `resources/world/biomes/nieve.tres` | [T-0044](tickets/resueltos/T-0044-biomas-por-tramos-y-solo-derecha.md) |
| `blood_color` por enemigo en el estallido de muerte (por defecto, el rojo de siempre) | `scripts/enemies/enemy_base.gd`, `scripts/fx.gd` | [T-0043](tickets/resueltos/T-0043-sangre-por-enemigo.md) |

## 2026-11-10 · `main` — pausa, ajustes compartidos y guardado

| Qué | Dónde | Ticket |
|---|---|---|
| Pausa con Esc (Reanudar / Ajustes / Guardar y salir), panel de ajustes reutilizado por menú y pausa, fullscreen y resoluciones no múltiplo a pantalla completa con `STRETCH_FRACTIONAL`, y guardado mínimo en `user://savegame.cfg` que Continúa donde se dejó | `scenes/ui/pause_menu.tscn`, `scenes/ui/settings_panel.tscn`, `scripts/ui/pause_menu.gd`, `scripts/ui/settings_panel.gd`, `scripts/save_game.gd`, `scripts/game.gd`, `scripts/player.gd`, `scenes/inventory/inventory.gd`, `scripts/collectables/player_passive.gd`, `scripts/world_generator.gd`, `scripts/world/fall_intro.gd` | [T-0042](tickets/resueltos/T-0042-menu-de-pausa-y-guardado.md) |

## 2026-11-10 · `main` — menú principal con ajustes

| Qué | Dónde | Ticket |
|---|---|---|
| Menú con Nueva partida, Continuar (solo si hay `user://savegame.cfg`), Ajustes y Salir; panel de ajustes con modo de ventana y resoluciones múltiplo del viewport guardadas en `user://settings.cfg` | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `docs/ui.md` | [T-0041](tickets/resueltos/T-0041-menu-principal-y-ajustes.md) |

## 2026-11-10 · `main` — banda de montaña con el color del bioma

| Qué | Dónde | Ticket |
|---|---|---|
| `MountainBase` pasa a teñirse con el `forest_color` del bioma oscurecido 0.35 (la pradera reproduce el `#283D43`), con la misma transición por bloque que pinos y roca | `scripts/world_generator.gd`, `docs/world.md`, `docs/ui.md` | [T-0040](tickets/resueltos/T-0040-mountainbase-color-de-bioma.md) |

## 2026-11-10 · `main` — caída inicial más corta

| Qué | Dónde | Ticket |
|---|---|---|
| Caída de entrada de 520→260 px y 300→620 px/s (~0,7 s en total con los 6 tiles del generador); red de seguridad de 6→3 s | `scripts/world/fall_intro.gd`, `docs/player.md` | [T-0039](tickets/resueltos/T-0039-caida-inicial-mas-corta.md) |

## 2026-11-10 · `main` — fuera skills, 3 consumibles

| Qué | Dónde | Ticket |
|---|---|---|
| Inventario de 3 consumibles con teclas 1-3; `Skills` eliminado y `docs/items.md` convertido en catálogo completo | `scenes/inventory/inventory.gd`, `inventory_ui.gd`, `inventory_screen.gd`, `inventory_screen.tscn`, `scripts/collectables/Skills.gd`, `project.godot`, `docs/items.md` | [T-0038](tickets/resueltos/T-0038-quitar-skills-3-consumibles.md) |

## 2026-11-09 · `main` — loot por enemigo, sin presets

| Qué | Dónde | Ticket |
|---|---|---|
| `item_drops` por escena con `LootEntry`; una sola tirada de objetos que suma probabilidades y elige ponderado, y monedas en tirada aparte (varias posibles) | `scripts/enemies/enemy_base.gd`, `scripts/resources/loot_entry.gd`, `scenes/enemies/{orc,werewolf,mutant_toad,slime}.tscn` | [T-0037](tickets/resueltos/T-0037-loot-por-enemigo-sin-presets.md) |

## 2026-11-09 · `main` — slimes en el bosque y menos lobos

| Qué | Dónde | Ticket |
|---|---|---|
| Bosque rojo: 2 slimes nuevos y lobos de 2 a 1 por chunk | `resources/world/biomes/bosque_rojo.tres` | [T-0036](tickets/resueltos/T-0036-slime-y-lobo-en-bosque.md) |

## 2026-11-09 · `main` — lobo menos agresivo

| Qué | Dónde | Ticket |
|---|---|---|
| Embestida a 150 px/s, 40 % del diámetro de detección y 1,5 s parado en el destino antes de repetir | `scripts/enemies/werewolf.gd` | [T-0035](tickets/resueltos/T-0035-lobo-menos-agresivo.md) |

## 2026-11-06 · `main` — inventario al doble

| Qué | Dónde | Ticket |
|---|---|---|
| Ventana 744×380, paneles 168/272/232, fuentes 16-20, huecos 40×40 y coleccionables 32×32 con el icono expandido; el HUD no cambia | `scenes/inventory/inventory_screen.tscn`, `scenes/inventory/inventory_screen.gd` | [T-0034](tickets/resueltos/T-0034-inventario-al-doble.md) |

## 2026-11-06 · `main` — la sacudida respeta el encuadre de cámara

| Qué | Dónde | Ticket |
|---|---|---|
| La sacudida se suma al `offset` base de la `Camera2D` (60, −70) y lo restaura al terminar, en vez de dejarlo a cero y recentrar la vista para siempre | `scripts/fx.gd` | [T-0033](tickets/resueltos/T-0033-sacudida-camara-offset-base.md) |

## 2026-11-05 · `main` — daño en el panel y ambiente más ancho

| Qué | Dónde | Ticket |
|---|---|---|
| Fila `Daño` en el panel de stats y panel bajado a (5, 82) para no pisar las monedas | `scripts/player.gd` | [T-0032](tickets/resueltos/T-0032-panel-dano-y-ambiente-horizontal.md) |
| Emisión de hojas/copos al doble de ancho (extents X ×1,2) y al doble de cantidad (56 hojas, 440 copos) | `scripts/world/biome_particles.gd` | [T-0032](tickets/resueltos/T-0032-panel-dano-y-ambiente-horizontal.md) |

## 2026-11-05 · `main` — parry retocado y estadísticas del jugador

| Qué | Dónde | Ticket |
|---|---|---|
| Parry de 0,2 s con enfriamiento de 0,3 s, aviso dorado al abrir la ventana y +30 stamina al acertar; la guardia ya no empuja | `scripts/player.gd`, `scripts/fx.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| Estadísticas base: `attack_speed`, `crit_chance`, `crit_damage`, `luck` (la velocidad es `move_speed`); crítico con FX propio | `scripts/player.gd`, `scripts/fx.gd`, `scripts/enemies/enemy_base.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| Panel `UILayer/StatsPanel` a la izquierda, siempre visible y alpha 0,6 | `scripts/player.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |
| La suerte suma `luck × 0,01` a todas las probabilidades de drop | `scripts/enemies/enemy_base.gd` | [T-0031](tickets/resueltos/T-0031-parry-stamina-y-estadisticas.md) |

## 2026-11-05 · `main` — polvo del bioma, parry y física de pickups

| Qué | Dónde | Ticket |
|---|---|---|
| Polvo teñido con el `grass_color` del bioma (verde en pradera) | `scripts/fx.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Ventana de parry de 0,18 s con chispas, `¡PARRY!`, destello y sacudida | `scripts/player.gd`, `scripts/fx.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Monedas con gravedad, rebote y vaivén; nacen 40 px sobre el suelo | `scripts/collectables/coin.gd`, `scripts/world_generator.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |
| Objetos con salto inicial al dropearse (`drop_hop` 150 px/s) | `item_pickup.gd` | [T-0030](tickets/resueltos/T-0030-polvo-bioma-parry-y-fisica-de-pickups.md) |

## 2026-11-05 · `main` — polvo a los pies, sangre grande y moco por la hitbox

| Qué | Dónde | Ticket |
|---|---|---|
| El polvo de saltar/aterrizar/correr nace a ras de suelo (`_feet_offset()`) | `scripts/player.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |
| Muerte de enemigo con reventón de sangre en 4 capas y sacudida leve | `scripts/fx.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |
| Moco emitido en caja por toda la hitbox, no desde el centro | `scripts/collectables/moco_emitter.gd` | [T-0029](tickets/resueltos/T-0029-polvo-pies-sangre-y-moco.md) |

## 2026-11-05 · `main` — efectos de combate y feedback de HUD

| Qué | Dónde | Ticket |
|---|---|---|
| Nodo `fx`: chispas, estallidos, polvo, chispas de pickups, números de daño, sacudida y flash rojo | `scripts/fx.gd`, `scenes/game.tscn` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Enganches de VFX en jugador, enemigos, monedas y pickups | `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/collectables/coin.gd`, `item_pickup.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Pop del contador de monedas y latido de la barra de vida con poca vida | `scripts/player.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |
| Fundido y viento en hojas/copos | `scripts/world/biome_particles.gd` | [T-0028](tickets/resueltos/T-0028-fx-de-combate-y-feedback-de-hud.md) |

## 2026-11-05 · `main` — nieve separada, bioma de nieve y ambiente

| Qué | Dónde | Ticket |
|---|---|---|
| Overlay del bosque corregido (ya no incluye piedra ni nieve) y nieve extraída a `mountain2_snow.png`, dibujada encima y sin teñir | `assets/map/background/mountain2_gray.png`, `mountain2_snow.png`, `scenes/game.tscn` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| `Biome.rock_color` para la piedra; bioma de nieve con sus colores y enemigos; pesos 0.55/0.3/0.2 | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/*.tres` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| Bosque rojo 1.35/1.1 y pradera 0.95 de amplitud | `resources/world/biomes/*.tres` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |
| Hojas rojas y copos de nieve por bioma (`Biome.ambient`) | `scripts/world/biome_particles.gd`, `scenes/game.tscn` | [T-0027](tickets/resueltos/T-0027-biooma-nieve-nieve-separada-y-ambiente.md) |

## 2026-11-05 · `main` — un tono por capa de fondo

| Qué | Dónde | Ticket |
|---|---|---|
| Gris calibrado por capa (cercano 92, lejano 116, montaña 172/211) para que los tres fondos no queden del mismo color | `assets/map/background/{pine1,pine2,mountain2}_gray.png` | [T-0026](tickets/resueltos/T-0026-fondos-con-tono-propio-por-capa.md) |
| El tinte de cada bioma conserva los tres escalones de profundidad en pradera y bosque rojo | `resources/world/biomes/*.tres`, `docs/world.md` | [T-0026](tickets/resueltos/T-0026-fondos-con-tono-propio-por-capa.md) |

## 2026-11-05 · `main` — gris medio y verde original en la pradera

| Qué | Dónde | Ticket |
|---|---|---|
| Fondos de vegetación con gris medio (~113–129) en vez del gris claro (~165) | `assets/map/background/pine1_gray.png`, `pine2_gray.png`, `mountain2_gray.png` | [T-0025](tickets/resueltos/T-0025-gris-medio-y-verde-original-pradera.md) |
| `Biome.forest_color` separa el tinte de los fondos del césped; la pradera recupera `(27,45,45)` y el bosque rojo usa un rojo saturado | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/*.tres` | [T-0025](tickets/resueltos/T-0025-gris-medio-y-verde-original-pradera.md) |

## 2026-11-05 · `main` — fondos tintables y terreno por bioma

| Qué | Dónde | Ticket |
|---|---|---|
| Pinos y bosque de la montaña en gris claro; solo los píxeles verdes/teal se convierten y la punta de la montaña queda sin teñir | `assets/map/background/pine1_gray.png`, `pine2_gray.png`, `mountain2_gray.png`, `scenes/game.tscn` | [T-0024](tickets/resueltos/T-0024-fondos-tintables-y-terreno-por-bioma.md) |
| Bosque rojo con relieve más marcado: amplitud ×1.7 y frecuencia ×1.25, mezcladas en la transición de 256 bloques | `scripts/world/biome.gd`, `scripts/world_generator.gd`, `resources/world/biomes/bosque_rojo.tres` | [T-0024](tickets/resueltos/T-0024-fondos-tintables-y-terreno-por-bioma.md) |

## 2026-11-05 · `main` — biomas por bloque y más bosque rojo

| Qué | Dónde | Ticket |
|---|---|---|
| Bioma y césped decididos por bloque, con transición de 256 bloques (1 chunk) en vez de por chunks | `scripts/world_generator.gd`, `scripts/world/chunk.gd`, `scenes/world/chunk.tscn` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |
| Bosques de fondo teñidos al cambiar de bloque | `scripts/world_generator.gd` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |
| Más bosque rojo: pesos 0.6/0.4 y biomas de ~8 chunks (`biome_frequency` 0.12) | `resources/world/biomes/*.tres`, `scripts/world_generator.gd` | [T-0023](tickets/resueltos/T-0023-biomas-por-bloque-y-bosque-rojo.md) |

## 2026-11-05 · `main` — KP5 inmortal, pasivas sin stack y caducidad de pickups

| Qué | Dónde | Ticket |
|---|---|---|
| KP5 alterna la inmortalidad del jugador y el aviso de debug lo muestra | `scripts/debug_tools.gd`, `scripts/player.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |
| Las pasivas equipadas no vuelven a recogerse ni a dropearse (`has_passive`/`add_passive` + pool filtrado) | `scripts/collectables/player_passive.gd`, `scripts/collectables/passive_items.gd`, `scripts/enemies/enemy_base.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |
| Pickups: borrado a los 60 s desde el spawn; parpadeo a los 25 s y desaparición a los 30 s desde que se ven; monedas excluidas | `item_pickup.gd` | [T-0022](tickets/resueltos/T-0022-inmortal-kp5-pasivas-sin-stack-y-caducidad.md) |

## 2026-11-03 · `main` — voladores fuera, reparto y banda plana

| Qué | Dónde | Ticket |
|---|---|---|
| Fantasma y demonio desactivados (`DISABLED_ENEMY_SCENES`) y recuento base a `[4, 2, 1, 2, 2, 2]` | `scripts/world_generator.gd` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Enemigos repartidos en huecos iguales a lo ancho del chunk (±25 % de ruido) | `scripts/world_generator.gd` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Banda plana `#283D43` bajo las montañas en menú y partida | `scenes/main_menu.tscn`, `scenes/game.tscn` | [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |
| Docs de todo el trabajo acumulado y primer commit de la tanda | `docs/`, `vault/` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) / [T-0021](tickets/resueltos/T-0021-voladores-reparto-y-banda.md) |

## 2026-11-03 · `main` (local, sin commit) — arranque, drops y dificultad

| Qué | Dónde | Ticket |
|---|---|---|
| Caída inicial arreglada: sin parqueo de cámara (saltaba ~270 px al enganchar) y de 2200 → 520 px (~1,7 s) | `scripts/world/fall_intro.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Drops bastante más raros: moneda al 45 %, objeto al 30 %, `Raro` 0.25 y 2 monedas por chunk (antes 8) | `scripts/enemies/enemy_base.gd`, `scripts/world_generator.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Desactivados los 6 objetos originales (loot, debug y los dos pickups de prueba de `game.tscn`) | `scripts/enemies/enemy_base.gd`, `scenes/inventory/inventory.gd`, `scenes/game.tscn` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Balance: `maza` +2, `colmillo_lobo` +3, `pies_ligeros` 10 %, `piedra_oro` 10 % | `resources/*.tres` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Enemigos algo más fuertes (vida ×1.35, daño ×1.25) y slime más pequeño (×1.2) | `scripts/enemies/enemy_base.gd`, `scenes/enemies/slime.tscn` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Más enemigos por chunk con escalada: 3 en los chunks 0–1 y hasta 16 más adelante | `scripts/world_generator.gd` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |
| Fix: los 11 objetos del compañero apuntaban a `assets/icons/`, que no existe | `resources/*.tres` | [T-0020](tickets/resueltos/T-0020-arranque-drops-y-dificultad.md) |

## 2026-11-03 · `main` (local, sin commit)

| Qué | Dónde | Ticket |
|---|---|---|
| Fixes de prueba: relleno bajo las montañas, sin negro de transición, caída lenta (~7 s), enemigos al doble, iconos a 16 px y enemigos más cerca del spawn | `scenes/main_menu.tscn`, `scripts/world/fall_intro.gd`, `scenes/enemies/*.tscn`, `resources/*.tres`, `scripts/world_generator.gd` | [T-0018](tickets/resueltos/T-0018-menu-principal-y-caida.md) / [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| Todo lo del compañero (demonio, sapo, lobo, slime, esqueleto, arquero + 11 objetos) y loot por enemigo según su tabla | `scenes/enemies/*.tscn`, `scripts/enemies/*.gd`, `scripts/collectables/*`, `resources/*.tres`, `scripts/player.gd`, `scripts/world_generator.gd` | [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| 8 pasivas nuevas de rana y slime + sección `vault/pasivas/` con un `.md` por enemigo | `resources/*.tres`, `scripts/collectables/`, `vault/pasivas/` | [T-0019](tickets/resueltos/T-0019-enemigos-y-loot-por-enemigo.md) |
| Nombre del juego **OffBeaten Path** + menú principal (cielo, nubes y montañas) y caída desde el cielo al empezar, como pantalla de carga | `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `project.godot`, `scenes/game.tscn` | [T-0018](tickets/resueltos/T-0018-menu-principal-y-caida.md) |
| Ciclo día/noche: día 5 min, noche 3 min; la noche solo cambia el color del cielo | `scripts/world/day_night.gd`, `scenes/game.tscn` | [T-0014](tickets/resueltos/T-0014-ciclo-dia-noche.md) |
| Debug: velocidad x1/x2/x4 (KP7/8/9) y viaje rápido KP4/KP6 | `scripts/debug_tools.gd`, `scripts/player.gd`, `scenes/game.tscn` | [T-0015](tickets/resueltos/T-0015-debug-velocidad-y-viaje.md) |
| Noche: estrellas, montañas más oscuras y velo negro del 10% | `scripts/world/day_night.gd` | [T-0016](tickets/resueltos/T-0016-noche-estrellas-y-velo.md) |
| Debug: las velocidades x2/x4 pasan a x5/x20 | `scripts/debug_tools.gd` | [T-0015](tickets/resueltos/T-0015-debug-velocidad-y-viaje.md) |
| Pasivas de ogro y lobo (9): recursos, efectos y calidad | `resources/*.tres`, `scripts/collectables/*Passive.gd`, `scripts/enemies/enemy_base.gd` | [T-0017](tickets/resueltos/T-0017-pasivas-ogro-y-lobo.md) |
| Fix: `day_night.gd` no parseaba (dos líneas comidas) y `NightBonusPassive` no infería `night_now`; UID obsoleto en `ghost_projectile.tscn` | `scripts/world/day_night.gd`, `scripts/collectables/NightBonusPassive.gd`, `scenes/enemies/ghost_projectile.tscn` | [T-0017](tickets/resueltos/T-0017-pasivas-ogro-y-lobo.md) |

## 2026-10-29 · `main`

| Commit | Qué | Ticket |
|---|---|---|
| `a914593` | Loot de enemigos: parentar antes de `global_position` (el offset del chunk se sumaba dos veces) | [T-0011](tickets/resueltos/T-0011-fix-loot-drops.md) |
| `47647cb` | Cámara: seguimiento sobre `player.global_position` (el lag era permanente) | [T-0009](tickets/resueltos/T-0009-fix-camara.md) |
| `0e92787` | `stretch/scale_mode="integer"`: fullscreen a 2× exactos | [T-0010](tickets/resueltos/T-0010-fix-escala-entera.md) |
| `09d1679` | Saltos de 1 tile repartidos en 3 frames (máx. 6 px/frame) | [T-0009](tickets/resueltos/T-0009-fix-camara.md) |
| `932d79b` | Cámara redondeada a píxel entero; 2 chunks extra cargados | T-0009 / T-0013 |
| `6f79135` | Escala 2× entera, subida de escalón sin frenar, primer chunk seguro | T-0009 / T-0010 |

## 2026-10-25 → 2026-10-27 · `main`

| Commit | Qué | Ticket |
|---|---|---|
| `30b45de` | Más holgura de spawn (el fantasma atacaba al aparecer); cámara en física | T-0009 |
| `b9204c9` | Subida de escalones sin tirones; montañas más suaves | T-0009 |
| `bea8591` | Costuras de chunk, chunks de 256 tiles y menos enemigos | T-0013 |
| `e201ecd` | BIG REFACTOR de escala de pantalla | T-0010 |
| `19d7363` | Mundo procedural con montañas, chunks dinámicos y persistencia | T-0013 |

## 2026-10-22 → 2026-10-23 · `main`

- Pasivas paginadas en HUD (10 filas) e inventario (6 filas): `37fd815`.
- Inventario movido a `scenes/inventory/`, `InventorySlot` reutilizable en HUD: `7dfdd41`, `dbff31f` (T-0012).

## 2026-10-14 → 2026-10-15 · `main`

- Sistema de objetos: inventario de 5 huecos, consumibles, pasivas y loot enemigo (`2530489`, `8e52811`, `4c7f595`, `58c4a0f`) (T-0012).
- Recogida automática al tocar y física de drops (T-0011).

## 2026-09-17 → 2026-10-13 · base

- Movimiento, suelo y tilemaps; parallax y assets (Jorge: `7dd0e62`, `317c66a`, `60f4808`).
- Enemigo base, fantasma con TP y proyectil; orcos 2.0 (Jorge: `9aac4dc`, `1dba7bd`).
- Monedas, stamina y barra de vida.

## Rama del compañero (NO integrada)


**`origin/feat/enemigos-demon-toad-werewolf`** · `685bc30` (2026-10-27, Jorge) · base `58c4a0f` (2026-10-15) · 1 commit sobre su base.

Aporta tres enemigos completos (escena + script + doc) y assets:

| Enemigo | Scripts | Escenas | Doc de la rama |
|---|---|---|---|
| Demonio volador | `demon.gd`, `demon_fire.gd` | `demon.tscn`, `demon_fire.tscn` | `docs/enemigo_demon.md` |
| Sapo mutante | `mutant_toad.gd`, `toad_projectile.gd` | `mutant_toad.tscn`, `toad_projectile.tscn` | `docs/enemigo_mutant_toad.md` |
| Lobo | `werewolf.gd` | `werewolf.tscn` (+ `werewolf.tscn` y `plantilla_enemy.tscn` en la raíz) | `docs/enemigo_werewolf.md` |

También toca `scripts/player.gd` (knockback/knockup/`is_guarding`) y `scripts/world_generator.gd` (zonas). Detalle y plan de integración: [T-0001](tickets/resueltos/T-0001-integrar-enemigos-companero.md).

## 2026-12-27 � T-0215 SFX y ambientes (rama feat/audio-sfx)

- Nuevos autoloads Sfx (pool de 20 players en bus SFX, tabla de ~80 cues con ganancia est�tica, variantes, throttle y limitador) y Ambience (crossfade de 5 lechos en bus SFX).
- Assets CC0 en ssets/audio/sfx/ (Kenney + OpenGameArt; sin CC-BY).
- Enganchados: x.gd, player.gd, enemigos (subagente), tienda/UI, inventario, pausa/ajustes y dungeon_layer.gd; ambiente por bioma/noche/castillo en game.gd.
- Docs: docs/sfx.md nuevo, docs/audio.md actualizado, entrada en el �ndice de AGENTS.md. Sin F5.

### Ajustes tras F5 (2026-12-27)
- Moneda: chime de recompensa (Rise02/Rise03, recortado a ~0,75 s) en vez del choque literal de moneda; grito de da�o/muerte del caballero m�s grave (hurt_05/scream_01); eliminados los graznidos/g�rgaras del sapo (	oad_croak, 	oad_shot) y su cue; eliminada la fogata de ambiente (Bosque Rojo sin lecho) y Ambience.stop() al volver al men� principal.

### Ajustes tras segundo F5 (2026-12-27)
- Subir escudo (guard_raise) ahora es un swish suave al aire en vez de desenvainar; el metal queda solo para parry/bloqueo.
- Golpes a enemigos rehechos con packs CC0 \	hwack-sounds\ + \impact\ (qubodupImpact): 10 variantes de \hit_flesh\, 3 de \hit_crit\ (m�s grave con cuerpo) y 4 de \hit_shatter\; \enemy_swing\ pasa a 3 variantes.

### Tercer pase de SFX (2026-12-27)
- Golpes por enemigo: \hit_slime\ (baboso), \hit_armor\ (vikingo/orco/guerrero sin honor), \hit_bone\ (esqueleto), \hit_ghost\ (fantasma); el resto mantiene \hit_flesh\/\hit_shatter\. La sangre suena con \lood_splat\ en golpes y muertes con sangre (3 variantes).
- Pasos por superficie (\step_grass\, \step_sand\, \step_snow\, \step_stone\ en mazmorra) seg�n bioma; entrar en arbustos suena (\ush_rustle\, 2 variantes); salto nuevo (tela + whoosh).
- Objetos especiales: ratas de Forest Force (\at_spawn\/ \at_bite\), arco (\rrow_shot\), proyectiles de pasivas (\magic_cast\) y rayo de Storm Charge (\lightning_zap\ al lanzar e impactar).\

### Cuarto pase de SFX (2027-01-01)
- Pasos de c\xC3\xA9sped cambiados por grabaciones de campo reales (Owlish Media sound-effects-pack, CC0): 7 variantes nuevas en lugar de las de Kenney, que no sonaban a c\xC3\xA9sped.
- ault/estado.md y el ticket T-0215 siguen abiertos a m\xC3\xA1s ajustes de o\xC3\xADdo.
