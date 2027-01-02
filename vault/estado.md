# Estado del proyecto

_Actualizado 2027-01-02 (T-0216, T-0217, T-0218, T-0219, T-0220, T-0221, T-0222 y T-0223 resueltos, pendientes de F5) con T-0216/T-0217 (auditoría visual de los bosses de vacío y fuego), T-0221 (ayuda: 9 tarjetas y GIFs suavizados con secciones de Días, Estructuras, Jefes y Objetos), T-0220 (ayuda visual: tarjetas, títulos de 20 px y animaciones por sección), T-0215 (SFX y ambientes CC0 en rama `feat/audio-sfx`, worktree `.worktree-audio-sfx`, pendiente de F5), T-0214 (parry al frente de la pose de guardia y controles de ataque/defensa remapeables), T-0213 (parry un poco por delante del personaje), T-0212 (Storm Capacitor sin error de instancia liberada), T-0211 (pantalla de muerte: salir al título en vez de cerrar el juego), T-0210 (límites de dificultad aumentados), T-0209 (FX de veneno de Venom Bloom según Sprite Fusion, sin marcador), T-0208 (QTE de agarre al 15 %), T-0207 (ajustes de Venom Bloom y Storm Capacitor), T-0206 (selector de objetos debug en KP .), T-0205 (dificultad lineal con topes), T-0204 (ajustes de hielo), T-0203 (lluvia cementerio), T-0202 (Venom Bloom) y el encaje del parry de T-0201 sobre T-0200, T-0199 y T-0198_

## Ahora mismo

| Campo | Valor |
|---|---|
| Rama | `fusion/test-ruben` (rama de integración: T-0218 rendimiento de FX con presupuestos, redibujado adaptativo y caché de lluvia; T-0219 botón Help/Ayuda EN/ES, T-0220 ayuda visual con tarjetas, títulos de 20 px y animaciones por sección y T-0221 ayuda con 9 tarjetas y GIFs suavizados (Días, Estructuras, Jefes, Objetos) en el menú principal; T-0214 parry al frente de la pose de guardia y ataque/defensa remapeables en Ajustes, T-0213 parry un poco por delante del personaje, T-0212 fix de carga liberada en Storm Capacitor, T-0211 pantalla de muerte con botón «Salir al título» (sin salir del juego), T-0209 FX de veneno de Venom Bloom (gas con humo, burbujas, gotas y motas; sin cuña ni arco), T-0208 QTE de agarre al 15 %, T-0207 ajustes de Venom Bloom (abanico 9 m en toda estocada) y Storm Capacitor (proyectiles y cadena cada 1 s, sin apuntar a enemigos con carga), T-0206 picker de objetos debug en KP ., T-0205 dificultad lineal con topes (enemigos ×0.5→×2.0 lineal; stats ×2.5 máx.), T-0204 hielo (orbe único 60 px/s, nova 1,8 s, chispas de cristal, arena nevada), T-0203 lluvia cementerio, T-0202 Venom Bloom, T-0201 parry, T-0200 nubes arena, T-0199 Storm Capacitor, hielo T-0195/0196/0198, HUD/dificultad T-0193/0194/0196, tormenta T-0186/0187/0192/0194/0195/0197/0198, césped T-0188..0191); `main` tiene todo `fusion/test-ruben` fusionado el 2026-12-18 (incluido el PR #19 de movimiento y agarres) |
| Árbol | Limpio. T-0214 (parry a la altura del escudo y controles de ataque/defensa remapeables) sin F5 manual (capturas, panel y remapeo en memoria revisados); T-0213 (parry un poco por delante y espejado con la mirada) sin F5 manual; T-0212 (Storm Capacitor sin error al liberarse una carga) sin F5; T-0211 (botón de muerte «Salir al título») sin F5; Bosses nuevos y FX con recetas de Sprite Fusion (T-0172/T-0173/T-0186/T-0187) esperando F5; T-0188 y T-0190 pendientes de F5; T-0202 Venom Bloom sin F5; T-0203 lluvia cementerio sin F5; T-0204 ajustes de hielo y arena nevada sin F5; T-0205 dificultad lineal con topes sin F5; T-0206 picker de objetos debug sin F5; T-0207 ajustes de Venom Bloom y Storm Capacitor sin F5; T-0208 QTE de agarre al 15 % sin F5; T-0209 FX de veneno de Venom Bloom sin F5; T-0218 rendimiento de FX y T-0219/T-0220/T-0221 Ayuda del menú (9 tarjetas, GIFs suavizados y nuevas secciones) sin F5 (falta medir FPS y revisar Help en Godot) |
| Fase | Boss por bioma completo: pradera (veneno), bosque rojo (tormenta), desierto (fuego), nieve (hielo) y cementerio (vacío) |
| Siguiente paso | F5 de T-0221 (abrir Help/Ayuda en EN/ES: comprobar las 9 tarjetas en orden, animaciones 24/30 frames de Días/Estructuras/Jefes/Objetos y las suavizadas, scroll, Back/Esc y foco; SeedDialog/LoadDialog/Settings siguen), F5 de T-0220 (abrir Help/Ayuda en EN/ES: comprobar tarjetas, títulos de 20 px dorados, animaciones 176×96, scroll, Back/Esc y foco; SeedDialog/LoadDialog/Settings siguen), F5 de T-0218 (medir FPS en el escenario de `docs/performance.md`: seed 12345, Debug tools, KP5, KP ., todos los objetos, Teleport 500 m ×2/KP6 y muchos enemigos, en Alta y Baja), F5 de T-0219 (abrir Help/Ayuda, scroll, EN/ES, Back/Esc y foco; SeedDialog/LoadDialog/Settings siguen), F5 de T-0214 (parry delante del escudo y remapear Atacar/Defenderse en Ajustes > Controles, también con botones de ratón), F5 de T-0213 (parry: comprobar en juego que el estallido y el arco quedan un poco por delante del personaje en ambos sentidos), F5 de T-0212 (Storm Capacitor: recoger cargas y comprobar que no sale «Trying to assign invalid previously freed instance» en consola al desaparecer enemigos), F5 de T-0211 (morir y pulsar «Salir al título»: vuelve al menú principal sin cerrar el juego), F5 de T-0209 (Venom Bloom: abanico de gas tóxico con burbujas, gotas y motas, sin cuña ni arco marcador), F5 de T-0208 (QTE de agarre: orc, esqueleto, slime y viking solo 15 % por ataque; sin Godot), F5 de T-0207 (Venom Bloom: abanico 9 m al iniciar toda estocada, acierte o falle; Storm Capacitor: proyectiles y cadena cada 1 s, sin apuntar a enemigos con carga), F5 de T-0206 (KP . abre el picker de objetos debug en pausa: clic para dar consumible o pasiva, Esc o KP . cierra, Ctrl+. sigue llevando al castillo; sin Godot), F5 de T-0205 (dificultad lineal con topes: `diff` del overlay y cantidad de enemigos por trozo; sin Godot), F5 de T-0204 (ajustes del boss de hielo: orbe único lento, nova 1,8 s, cristal con partículas, arena nevada con nevada fuerte), F5 de T-0203 (lluvia siempre en el cementerio, sin Godot), F5 de T-0202 (Venom Bloom: abanico de veneno 9 m ±65° en toda estocada; drop 100 % del Wizard of the Rot), F5 de T-0201 (parry: impacto dorado/cian ya encajado al sprite con size 0.7 y ancla +2 px, ventana y bloqueo, hitstop), F5 de T-0200 (nubes pasando de fondo en la arena del boss, sin montañas), F5 de T-0198 (nubes visibles sobre el fondo casi negro), F5 de T-0197 (rayos con aviso de 0.35 s y cadena de cargas al caer), F5 de T-0195 (dash del mago eléctrico sin daño ni contacto), F5 de T-0194 (nube a todo el ancho y masa oscura encima), F5 de T-0192 (la línea de la cadena eléctrica quita 9 de daño), F5 de T-0188/T-0189 (césped con color de bioma y rata pegada al suelo; rendimiento del mundo abierto medido en sonda: 20 -> ~90 fps en Nieve) y de T-0190 (veneno, luciérnagas, efectos eléctricos y jefes elementales atados a Calidad gráfica, sin casillas propias), T-0191 (césped oculto en Calidad baja), más T-0186/T-0187 (dash, nube y tres rayos). Mago de veneno dado por listo por Ruben (T-0176/T-0177/T-0178). Queda F5 de nieve, desierto y cementerio; si cuadra, `cerrado` |
| Ramas | **Checkout principal fijo en `fusion/test-ruben`** (Ruben prueba ahí; los agentes desarrollan en worktrees `.worktree-<slug>/` y mergean lo acabado en `fusion/test-ruben`, sin cambiar de rama la carpeta principal). `fix/parry-controls` (T-0214) mergeada en `fusion/test-ruben`; `fix/parry-posicion` (T-0213) mergeada en `fusion/test-ruben`; `fix/storm-charge-freed` (T-0212) mergeada en `fusion/test-ruben`; `fix/muerte-salir-titulo` (T-0211) mergeada en `fusion/test-ruben`; `feat/cesped-bioma-rata-suelo` pendiente de F5 y fusión; `feat/rayo-dash-nube` (T-0186/T-0187) pendiente de F5 y fusión; `feat/cesped-bioma-ajustes-calidad` (T-0185) pendiente de fusión. `feat/shop-new-items` sigue en el remoto sin fusionar; `feat/parry-vfx` (T-0201) mergeada en `fusion/test-ruben`; `feat/lluvia-cementerio` (T-0203) mergeada en `fusion/test-ruben`; `feat/hielo-ajustes-ruben` (T-0204) mergeada en `fusion/test-ruben`; `feat/dificultad-lineal-topes` (T-0205) mergeada en `fusion/test-ruben`; `feat/objetos-boss-ajustes` (T-0207) mergeada en `fusion/test-ruben`; `feat/debug-item-picker` (T-0206) mergeada en `fusion/test-ruben`; `feat/qte-raro` (T-0208) mergeada en `fusion/test-ruben`; `feat/fx-veneno-receta` (T-0209) mergeada en `fusion/test-ruben`; `fix/parry-fx-fit` (T-0201) mergeada en `fusion/test-ruben`; `fix/perf-fx` (T-0218) mergeada en `fusion/test-ruben`; `feat/menu-help` (T-0219) mergeada en `fusion/test-ruben`; `feat/help-visual` (T-0220) mergeada en `fusion/test-ruben`; `feat/help-visual-2` (T-0221) mergeada en `fusion/test-ruben` |
| Bloqueos | Ninguno |

> **T-0216 · T-0217 resueltos (`buffy`, 2027-01-02)**: auditoría visual con capturas de los 5 bosses (`tools/boss_shot.gd`, `docs/boss-audit/`, `docs/boss-fx-audit.md`). Fuego: `flame_wave.gd` y `flame_pillars.gd` nuevos con telegrafía/sello/secciones en capas, `ember_orb.gd` con halo/estela y charco siempre en el suelo, `ember_puddle.gd` con sello y parche de 38 px, ráfagas con parche de fuego y arena sin la tira `heat` (línea punteada). Vacío: `SpriteFusionHolyLight` reescrito al estilo pixel-art (sello y columna guía, haz con dither, anillo, púas, chispas y quemadura). Rama `feat/bosses-void-fire-audit`, mergeada en `fusion/test-ruben`; pendiente de F5 y del brillo del agujero negro (WIP ajeno en `wizard_black_hole.gd`).
>
> **T-0215 en revisión (`opencode`, 2026-12-27)**: primer lote de SFX y ambientes con packs CC0 (Kenney + OpenGameArt) en `assets/audio/sfx/`; autoloads `Sfx` y `Ambience` (`scripts/audio/`), enganchados en `fx.gd`, `player.gd`, enemigos, tienda/UI, inventario y dungeon; ambientes por bioma/noche/castillo. Rama `feat/audio-sfx` en `.worktree-audio-sfx`, pendiente de F5 (ver `docs/sfx.md`).

> **T-0221 resuelto (`buffy`, 2027-01-01)**: ayuda con 9 tarjetas (Goal, Controls, World, Days, Structures, Combat, Bosses, Items, Saves) y GIFs suavizados (`tools/help_gifs.py`): fundidos de borde, muertes con partículas, iconos dentro de su hueco, guardado con fundido a oscuro, barras de vida/estamina suavizadas; nuevas secciones Días (5 min día / 3 min noche, `DAY 1`→`DAY 2`), Estructuras (castillo, escaleras, puesto y caja), Jefes (telegrafía, parry, drop exclusivo) y Objetos sin tienda. Rama `feat/help-visual-2`, mergeada en `fusion/test-ruben`; pendiente de F5.
>
> **T-0220 resuelto (`buffy`, 2027-01-01)**: rediseño visual de la ayuda del menú principal: `HelpPanel` 744×408 con tarjetas `HelpCard`, títulos `HelpSectionTitle` de 20 px dorados (antes 13 px frente a 16 px de cuerpo), subtítulo y seis animaciones `HelpPreview` de 176×96 (spritesheets generados con `tools/help_gifs.py`; GIFs en `docs/ui-help-*.gif`). Rama `feat/help-visual`, mergeada en `fusion/test-ruben`; pendiente de F5.
>
> **T-0218 · T-0219 resueltos (`buffy`, 2027-01-01)**: rendimiento de FX (presupuestos de nodos, redibujado adaptativo 30/10 fps y caché de densidad de lluvia; ver `docs/performance.md`) y botón **Help / Ayuda** en el menú principal (`HelpPanel`, EN/ES, Back/Esc y foco; ver `docs/ui.md`). Ramas `fix/perf-fx` y `feat/menu-help`, mergeadas en `fusion/test-ruben`; pendientes de F5 (T-0218 sin medición real de FPS por no haber Godot en el entorno del agente). **T-0216 · T-0217 siguen abiertos**: boss de vacío y boss de fuego; ver `vault/roadmap.md` y sus tickets.

> **T-0163 · T-0164 · T-0165 implementados (`opencode-jorge`, 2026-12-12)**: fuego sin
> invocaciones y sin estado de quemadura (columna clara + charco de brasas, opción B); hielo
> sin invocaciones, sólo `apply_slow` y sin congelación; vacío con los 2 caballeros del base
> (75 %). El único ajuste nuevo es **Ajustes → vídeo → Elemental boss effects**, que apaga el
> dibujo de los tres kits sin apagar el daño. Falta F5.
>
> **T-0165 recuperado (`opencode`, 2026-12-15)**: el boss de vacío usa solo el agujero negro
> de Jorge (`wizard_black_hole.gd`): sale en el **centro de la arena**, anima el remolino con
> 16 frames, atrae y, al implosionar, **el mago reaparece en la explosión**. La columna de
> fuego oscura del base se conserva; borrado el agujero estático de Ruben
> (`black_hole.gd`). Sin F5.
>
> **T-0137 abierto (`buffy`)**: la arena del boss no guarda `boss_defeated`; cargar dentro
> revive al mago y rebloquea el portal. Documentado como hueco en `docs/dungeon.md`.
>
> **T-0111 abierto**: el tileset del desierto no está conectado a ningún bioma; falta decidir
> su destino antes de tocarlo.
>
> **Debug**: `KP .` abre el **picker de objetos** (`DebugItemPicker`, T-0206) en pausa;
> `Ctrl+.` salta a la siguiente **puerta de castillo** a la derecha
> (`WorldGenerator.next_castle_door_x()`), sin entrar solo. Dentro del castillo salta a la
> puerta de salida/escaleras del piso actual (`DungeonGenerator.next_door_x()`). El aviso
> `DebugHint` muestra también los **FPS** mientras las debug tools están activas.
>
> **Balance (T-0171, 2026-12-15)**: nieve recupera su huella gradualmente en 15 s (60 % más
> rápido que los 24 s de arena, estado y constantes independientes); guardia drena 14.4/s
> (+20 %) y cada bloqueo sin perfect parry cuesta 40 % de la estamina máxima.

## Foco por agente

| Agente | Trabajando en | Ficheros que toca |
|---|---|---|
| `humano-ruben` | F5 de los bosses nuevos y decisiones de diseño | — |
| `opencode-jorge` | Integración de `enemy-changes` hecha; T-0163/64/65 y T-0138/T-0139 esperando F5 | `scripts/enemies/`, `scenes/enemies/`, `scripts/fx/`, `docs/*`, `vault/*` |
| `buffy` | T-0216 (boss vacío), T-0217 (boss fuego), T-0218, T-0219, T-0220, T-0221, T-0222, T-0223 y T-0224 (limpieza de assets) resueltos y mergeados, pendientes de F5; pendientes T-0137 (guardado del boss) y T-0111 (destino del tileset) | `scripts/enemies/`, `scripts/fx/`, `scripts/ui/`, `docs/`, `vault/` |
| `pixelforge` | T-0086 texturas de caja rompible | `assets/map/structures/crate_*.png` |

> Al reclamar un ticket, añade aquí tu firma y los ficheros. Al soltarlo, bórralo.

## Últimos cierres

| Fecha | Ticket | Qué |
|---|---|---|
| 2027-01-02 | T-0225 | Fuego: columnas ancladas al suelo, aviso y muro de ola con `SpriteFusionFire`, charco plano en el suelo y quema visible del jugador (`play_on_actor` + `show_burn_fx`); capturas nuevas en `docs/boss-audit/`. Rama `feat/fire-boss-fx-fixes`, sin F5 |
| 2027-01-02 | T-0224 | Limpieza de assets: 1640 archivos sin uso borrados (packs crudos, 1211 items, 246 potions, frames/tiles/`.DS_Store`), quedan 351 y 0 rutas `res://assets/` rotas; `docs/assets.md` y `.local/` en `.gitignore`. Rama `feat/assets-cleanup` |
| 2027-01-02 | T-0216 | Boss de vacío: auditoría visual con capturas y `SpriteFusionHolyLight` reescrito (sello/columna guía visibles, haz pixel-art con dither, anillo de choque, púas, chispas y quemadura); capturas antes/después en `docs/boss-audit/`. Rama `feat/bosses-void-fire-audit`, sin F5 manual |
| 2027-01-02 | T-0217 | Boss de fuego: auditoría visual con capturas y ataques al nivel del resto (`flame_wave.gd`, `flame_pillars.gd` nuevos; orbe con halo/estela y charco en el suelo; sello y parche de brasas; ráfagas con parche de fuego; arena sin la tira `heat`). Rama `feat/bosses-void-fire-audit`, sin F5 manual |
| 2027-01-02 | T-0223 | Spawn y arbusto 8 tiles atrás (`spawn_back_tiles` 8, columna 42, `x=680`): la salida automática tras caer corre en llano sin cambiar la generación; cámara del menú a `(680, 773)`. Rama `feat/hud-ciclo-spawn`, sin F5 manual |
| 2027-01-02 | T-0222 | Barra del ciclo día/noche en el HUD (`UILayer/CycleBar`, 100×7, dorada de día y azul de noche) con `DayNightCycle.cycle_progress()` e `in_night_half()`. Rama `feat/hud-ciclo-spawn`, sin F5 manual |
| 2027-01-01 | T-0221 | Ayuda con 9 tarjetas y GIFs suavizados: 3 animaciones nuevas (Días, Estructuras, Jefes, 30 frames), `Objetos` rehecho sin tienda y los 6 existentes pulidos (fundidos, easing, partículas, muerte/parry suaves, guardado con fundido a oscuro); `docs/ui.md` y `.import` al día. Rama `feat/help-visual-2`, mergeada en `fusion/test-ruben`, pendiente de F5 |
| 2027-01-01 | T-0220 | Ayuda del menú rediseñada: títulos de sección `HelpSectionTitle` de 20 px dorados frente a cuerpo `HelpBody` de 14 px, tarjetas `HelpCard` con vista animada 176×96 y seis animaciones `HelpPreview` (spritesheets + GIF en `docs/`); panel 744×408 con subtítulo EN/ES. Rama `feat/help-visual`, mergeada en `fusion/test-ruben`, pendiente de F5 |
| 2027-01-01 | T-0219 | Botón **Help / Ayuda** en el menú principal: `HelpPanel` (700×400, tema compartido) con guía EN/ES de objetivo, controles, mundo, combate, objetos/tienda y guardado; Back/Esc cierra y devuelve el foco; `docs/ui.md` y `tools/ui_probe.gd` al día. Rama `feat/menu-help`, mergeada en `fusion/test-ruben`, pendiente de F5 |
| 2027-01-01 | T-0218 | Rendimiento de FX: presupuestos de sangre/veneno/números/ráfagas escalados por calidad, redibujado 30 fps (sangre 10 fps en reposo), límite de auras y rayos, caché de densidad de lluvia y escenario de prueba en `docs/performance.md`. Rama `fix/perf-fx`, mergeada en `fusion/test-ruben`; medición FPS pendiente de F5 |
| 2026-12-24 | T-0214 | Parry al frente de la pose `defend` (`PARRY_FX_OFFSET` `(4, 2)`) y acciones `attack`/`guard` remapeables en Ajustes > Controles, con soporte de teclas y botones de ratón. Rama `fix/parry-controls`, mergeada en `fusion/test-ruben` |
| 2026-12-24 | T-0213 | Parry un poco por delante del personaje: `PARRY_FX_OFFSET` `(-5, 2)` espejado con la mirada y `_parry_fx_position()` para parry, bloqueo y aviso de ventana; capturas propias revisadas, tool con ancla real y caché del sistema. Rama `fix/parry-posicion`, mergeada en `fusion/test-ruben` |
| 2026-12-18 | T-0210 | Límites de dificultad aumentados: enemigos por trozo hasta ×10,0; salud/daño sin tope con factor de distancia `exp(km/30)` (perceptible a partir de ~30 km), días +6 % sin tope y noche ×1,15. Rama `feat/dificultad-limites-mas-altos`, sin F5 |
| 2026-12-18 | T-0208 | QTE de agarre poco probable: `grab_chance` 0.35/0.3 → **0.15** en orc, esqueleto, slime y viking (15 % por oportunidad de ataque; enfriamiento de 8 s y 3.2 s iniciales sin cambios). Rama `feat/qte-raro`, sin F5 |
| 2026-12-18 | T-0206 | Selector de objetos debug en `KP .`: `DebugItemPicker` en pausa con todos los `.tres` de `resources/` en rejilla, clic para dar consumible o pasiva y Esc/`KP .` para cerrar; fuera las claves aleatorias `KP 1`/`KP 2`; `Ctrl+.` conserva el salto al castillo. Rama `feat/debug-item-picker`, sin F5 |
| 2026-12-18 | T-0201 | Encaje del parry al sprite del jugador (ajuste pedido por Ruben, cierre del trabajo de opencode): `SpriteFusionParry.size` 0.7, ancla `PARRY_FX_OFFSET (0, 2)` para parry/bloqueo/aviso y `PARRY!` a -26 del ancla; capturas con `tools/parry_shot.gd`. Sin F5 |
| 2026-12-18 | T-0209 | FX de veneno de Venom Bloom: `PoisonFan` reescrito al estilo de la receta `poison` de Sprite Fusion (gas tóxico como humo, burbujas pixel con aro/pop, gotas, motas; 8 tonos y Bayer), sin cuña ni arco marcador; alcance 9 m y veneno sin cambios. Rama `feat/fx-veneno-receta`, sin F5 |
| 2026-12-18 | T-0207 | Ajustes de objetos boss: Venom Bloom sale siempre al iniciar la estocada (acierte o falle) con 9 m de alcance (20 % menos); Storm Capacitor dispara cada 1 s sin apuntar a enemigos con carga ni a objetivos ya reservados, y la cadena pulsa cada 1 s. Rama `feat/objetos-boss-ajustes`, sin F5 |
| 2026-12-18 | T-0205 | Dificultad lineal con topes: enemigos por trozo desde ×0.5, +0.05/trozo, tope ×2.0 (sin `1.06^km`); salud/daño `min(1+0.02×km, 2.0) × min(1+0.06×días, 1.40) × 1.15 noche`, tope total ×2.5. Probe y docs al día. Rama `feat/dificultad-lineal-topes`, sin F5 |
| 2026-12-18 | T-0204 | Ajustes del boss de hielo y arena nevada: un solo orbe lento (60 px/s), nova con 1,8 s de carga, aviso del cristal con partículas de hielo (sin círculo), `ArenaSnow` + nevada fuerte (170 copos) en la arena del castillo de nieve. Rama `feat/hielo-ajustes-ruben`, sin F5 |
| 2026-12-18 | T-0203 | Lluvia siempre en el cementerio con `SpriteFusionRain` (receta `rain` MIT): tres profundidades, anillos y gotitas en el suelo, niebla baja y densidad de bioma `rain_density` 1.0 mezclada en la transición; capa `rain` en `BiomeParticles`, oculta en castillo y reducida en calidad Baja. Sin F5 |
| 2026-12-18 | T-0202 | Venom Bloom, pasiva exclusiva `Boss` del Wizard of the Rot: la estocada que daña a un enemigo lanza una vez por estocada un abanico de veneno de 11,25 m y ±65° (11 partículas); los enemigos del cono reciben 4 dps / 4 s, sin daño directo. Gancho melee nuevo, `PoisonFan`, drop 100 %, debug KP2 y textos EN/ES. Rama `feat/objeto-boss-veneno`, sin F5 |
| 2026-12-18 | T-0201 | Parry direccional con `SpriteFusionParry` + `ParryCue`: ventana de 0.2 s visible, bloqueo normal apagado, `PARRY!` con pop, destello/retroceso del jugador y hitstop de 2 frames solo en jugador; enemigo cian más ligero. Revisado con `tools/parry_shot.gd`. Sin F5 |
| 2026-12-18 | T-0199 | Storm Capacitor, pasiva exclusiva `Boss` del Wizard of the Storm: cargas especiales que disparan proyectiles a enemigos cercanos y cadenas al nacer; calidad `Boss` con color cian en inventario/tooltip y drop 100 %. Rama `feat/objeto-boss-electricidad`, sin F5 |
| 2026-12-18 | T-0200 | Arena del boss con nubes de fondo: `ArenaClouds` (`arena_clouds.gd`) dibuja `cloud.png` en 3 filas deslizando a la izquierda sobre `ArenaSky` (z = -5, bajo `Back`), sin montañas ni bosques del parallax del mundo. Sin F5 |
| 2026-12-18 | T-0198 | Hielo: orbe lento azul con estela y trayectoria (recolor del orbe brillante de veneno), congela al impactar y vuelve a la rotación del mago. Rama `fix/boss-hielo-ajustes`, sin F5 |
| 2026-12-18 | T-0196 | Hielo: cristales en el mapa como el charco de veneno; congelan al salir y después solo hacen daño. Rama `fix/boss-hielo-ajustes`, sin F5 |
| 2026-12-18 | T-0195 | Hielo: fuera proyectil `frost_wave`, pinchos solo daño, freeze bloquea ataque y reduce el salto un 95 %; la nova congela en su radio. Rama `fix/boss-hielo-ajustes`, sin F5 |
| 2026-12-18 | T-0196 | Dificultad y cantidad de enemigos sin tope; Teleport a 500 m con salto al suelo del destino. Sin F5 |
| 2026-12-18 | T-0194 | Dificultad exponencial (`1.06^km × 1.25^días × 1.15 noche`, tope 4×) y enemigos por chunk escalados con la dificultad de distancia (tope ×3). Sin F5 |
| 2026-12-18 | T-0193 | Contador `DAY 1` / `DÍA 1` en el HUD (`UILayer/DayLabel`) con `DayNightCycle.current_day()` y señal `day_changed`. Sin F5 |
| 2026-12-18 | T-0198 | Nubes visibles otra vez: `_draw_storm_backing()` usa `CLOUD_DEEP` casi negro en vez de `CLOUD_BACK` (el tono de los puffs), que hacía que la nube pareciera desaparecer. Sin F5 |
| 2026-12-18 | T-0197 | Rayos del *Wizard of the Storm*: `strike_telegraph` 0.35 s (posición guardada más tarde, rayos siguen a 1.0/1.5/2.0 s) y cada rayo deja una carga en `ChainNodes` live que se conecta en cadena al caer el tercero (`setup_live/add_charge/connect_chain`). Sin F5 |
| 2026-12-18 | T-0195 | Dash del *Wizard of the Storm* sin daño: fuera `dash_damage` y el golpe directo; `is_harmless_contact()` evita el daño de contacto del cuerpo mientras desliza (`player._update_body_contact()`). Sin F5 |
| 2026-12-18 | T-0194 | Nube del *Wizard of the Storm*: medio ancho de sala + 700 px (cubre todo el eje horizontal) y masa `CLOUD_BACK` opaca detrás/encima de los puffs (`_draw_storm_backing()`) para que no se vea nada arriba ni por los huecos. Sin F5 |
| 2026-12-18 | T-0192 | La cadena eléctrica del *Wizard of the Storm* daña también por los arcos: pies a ≤8 px de la línea entre puntos = 9 de daño, un golpe por descarga y sin doble golpe si pisa un punto (`chain_nodes.gd`). Sin F5 |
| 2026-12-18 | T-0191 | El césped animado (`swaying_grass.gd`) se oculta en Calidad gráfica Baja y vuelve en Alta, sin gastar `_draw()`. Sin F5 |
| 2026-12-18 | T-0190 | Efectos opcionales atados a Calidad gráfica: veneno, luciérnagas de noche, eléctricos y jefes elementales se dibujan solo en Alta y se ocultan en Baja; se quitan sus 4 casillas, claves de VfxSettings, traducciones y setters. Sin F5 |
| 2026-12-18 | T-0189 | Rendimiento del mundo abierto: `WorldBiomes._biome_counts_at_tile()` cachea los conteos por tile (`_counts_cache`); el tinte del césped pasa de 34 ms a casi nada por frame. Sonda: 20 -> ~90 fps en Nieve. Sin F5 manual |
| 2026-12-18 | T-0188 | Césped animado con el color del bioma (`WorldGenerator.biome_color_at_world_x` + `GRASS_SHADES` en `swaying_grass.gd`) y rata de Forest's Might en `CharacterBody2D` con gravedad y salto automático de escalones de 16 px, apoyada en el suelo y sin volar (`FEET_OFFSET` 16). Sin F5 |
| 2026-12-17 | T-0187 | Mago eléctrico: `CAST_STRIKE` arranca en el cast pick (0.5 s antes) y guarda la posición del jugador a 0.0, 0.5 y 1.0 s; tira un rayo (14 de daño, 1.0 s de aviso por aro) en cada posición guardada a 1.0, 1.5 y 2.0 s; cada rayo con un solo trazo y sin nube local. Redibujado acotado a 30 fps (nube en reposo a 10 fps), nube con menos arcos y sin Dictionary por puff, estelas de plasma con `draw_line`. Sin F5 |
| 2026-12-17 | T-0186 | Mago eléctrico: dash del recipe `movement` de Sprite Fusion (`SpriteFusionMovement`, `CAST_DASH` 12 de daño con aviso cian y línea fijada) y nube de tormenta persistente en todo el cielo de la sala (`Mode.CLOUD`, aviso luminoso antes de cada rayo del cielo y destello al caer). Sin F5 |
| 2026-12-16 | T-0183 | Césped de la receta `fireflies` movido a `swaying_grass.gd` (`SwayingGrass`): en todo el mapa, día y noche, z 0, se aparta/aplasta al pasar el jugador; `fireflies.gd` limpio. Sin F5 |
| 2026-12-16 | T-0184 | Mago eléctrico: portado `lightning.strike` (nubes, líder, triple rayo, chispas, quemadura) en `SpriteFusionLightning` y nuevo `LightningStrike`; fuera el beam horizontal (`electric_beam.gd` borrado y `SpriteFusionEnergy` solo `charge`). Pulido: nube centrada a escala de la receta, rayos con horquillas y trazo grueso, partículas propias, `impact` en cada rayo, aviso de 0.2 s con el rayo visual naciendo con el aro y flash de ceguera reforzado (strike y shock); cadena visible durante el aviso antes del daño y nube en 4 capas sin cortes. Sin F5 |
| 2026-12-16 | T-0182 | Césped animado de la receta `fireflies` portado a `fireflies.gd`, en capa de fondo (z 0) y con la misma noche/bosque/toggle. Sin F5 |
| 2026-12-16 | T-0181 | Cajas: al romper, moneda al aire 50/50 entre 1–3 monedas o un consumible aleatorio (nunca ambos). Sin F5 |
| 2026-12-16 | T-0180 | Inventario: fuera la línea amarilla de stats del panel derecho (`ItemStats`, `_stats_text`, tema y claves `inv.stat_*`). Sin F5 |
| 2026-12-16 | T-0179 | Arena: laterales como muros sólidos con borde continuando la esquina y base oscura; ladrillo rosa solo en torreones de puertas. Sin F5 |
| 2026-12-16 | T-0178 | Veneno: burbujas de telegraph/explosión a la mitad, nube grande 20 % menor con más puffs y opacidad más baja y variada. Sin F5 |
| 2026-12-16 | T-0177 | Veneno: burbujas del recipe `poison` de Sprite Fusion en telegraph y `PoisonBurst` (sin cuadros de `poison_tick`) y orbe que apunta al suelo bajo el jugador. Sin F5 |
| 2026-12-16 | T-0176 | Veneno: burbujas redondas en el telegraph del charco, `PoisonBurst` expansivo en cada explosión de orbe y nube grande de 6 s y 72 px (doble) sin recortes de canvas. Sin F5 |
| 2026-12-12 | T-0163 · T-0164 · T-0165 | *Wizard of the Embers/Frost/Void*: boss de desierto, nieve y cementerio, con sus kits de columna/charco, pinchos/onda y agujero negro/runa; toggle elemental en Ajustes |
| 2026-12-12 | T-0082 | F5 en bloque: 54 tickets en `revision` y 32 en `resuelto` pasan a `cerrado`; roadmap, changelog y estado sincronizados |
| 2026-12-11 | T-0139 | Los pickups del mundo miden todos 32 px: `_fit_icon_to_world_size()` en `item_pickup.gd` baja los iconos de 32×32 (collar de huesos de *Wolf Fang*, Wolf Claws, Mucus Potion, Sanguine Ruby) que salían al doble de grande. Docs y vault al día. Rama `enemy-changes`, sin F5 |
| 2026-12-11 | T-0138 | Icono final de Mucus Potion (`slime potion.png`) y *Forest's Might* reescrito: la rata corre al enemigo con los sprites de *force of nature*, un mordisco por enemigo, daño 5 % del ATK + 3 y rata blanca con 1 % de soltar una moneda. Tras el F5 #1: patas sobre el suelo (`FEET_OFFSET`), ciclo de animación a mano, cadencia de **7 s** independiente de la vida de la rata y oro blanco confirmado en 1 % por el usuario. Docs y vault al día. Rama `enemy-changes`, **F5 #2 pendiente** |
| 2026-12-10 | — | Shatter para enemigos sin sangre (`SpriteFusionShatter`), sangre azul en el fantasma, chispas eliminadas del slash y fix de aterrizaje del toad. Docs `enemies`/`fx` al día |
| 2026-12-04 | T-0152 | *Wizard of the Rot*, boss de veneno del castillo de pradera: bioma de la puerta en `start()` y en `save_state()`, `BOSS_BY_BIOME`, orbe que estalla en nube, charco telegrafiado con veneno y 20 % de slow, 2 slimes sin fuego oscuro y portal verde. Sin texturas nuevas. Sin F5 |
| 2026-12-04 | T-0153 | Choque del parry con el VFX `impact` de Sprite Fusion: `SpriteFusionParry` (estrella de 8 púas, esquirlas, anillo y chispas con estela), tinte dorado o cian, `PARRY!` y sacudida intactos. Estrella de 4 frames y anillo de 1 px sobre la receta. Capturas a 1×, cian y 2×. Sin F5 |
| 2026-12-04 | T-0147 | Luciérnagas de noche en los bosques: `Fireflies` (receta `fireflies`, MIT) con pool fijo de 26 puntos, encendido por `night_factor()` y sólo en `Red Forest`/`Meadow`, reciclaje por rect visible y casilla en Ajustes. Captura de la escena real. Sin F5 |
| 2026-12-04 | T-0145 | Veneno y estar envenenado: estado que renueva en vez de acumular, tic de 1 s directo a `health`, charco y aura de la receta `poison` (MIT), nube de *Skin Tubercles* y mordisco del slime como fuentes, aviso `POISONED` y casilla **Poison effects**. Probe con capturas. Sin F5 |
| 2026-12-04 | T-0146 | Niebla baja en el cementerio con `SpriteFusionFog`: 9 bancos de textura generada que siguen el suelo, se reciclan alrededor de la cámara y leen `Biome.fog_density` (0.55) mezclado en la transición; las hojas moradas siguen. La calidad la reduce y en baja la apaga. Probe y capturas a 1× y 2×. Sin F5 |
| 2026-12-04 | T-0144 | Curación con el VFX `heal` de Sprite Fusion: charco de luz, columnas, bandas que suben por el cuerpo y 18 cruces, sin texturas. `fx.heal()` instancia `SpriteFusionHeal` y pasa los pies; el `+N` se queda. Probe de autoliberación y capturas a 1× y 2×. Sin F5 |
| 2026-12-04 | T-0151 | `show_stats_panel` vuelve a `true`: las seis filas del panel de stats se ven otra vez a la izquierda (5, 82), bajo las monedas, translúcidas y con `HudStats`. Captura a 768×432. Sin F5 |
| 2026-12-04 | T-0143 | Un tema único (`game_theme.tres`) para HUD, inventario, menú, pausa, ajustes, muerte, tienda, tooltip, toast y prompts; fuera estilos inline y `slot_*.tres`. Variaciones tipadas, estados vacíos explicados y capturas reales a 768×432. Probe headless. Sin F5 |
| 2026-12-04 | T-0149 | Slash con forma propia por ataque (1 sube, 2 baja, 3 estocada), geometría calcada de la estela del art y barrido por frame; `tools/slash_shot.gd` para revisarlo. Comprobado con Godot en xvfb, captura por frame |
| 2026-12-04 | T-0142 | Spawn sin invisibilidad ni fundido: la copia del arbusto tapa al jugador y, al aterrizar, corre solo a la derecha (`spawn_auto_walk`) hasta salir; ahí vuelve el control y la cámara ya lo acompañaba. Sustituye a T-0141, descartado el mismo día. Docs de `player`/`world`/`decor` corregidas. Sin F5 |
| 2026-12-04 | T-0140 | Imán de objetos de 44 a 24 px y cheats `KP 1`/`KP 2`/`KP /` de vuelta detrás de **Ajustes → Debug tools** (`GameSettings.debug_tools`), sin constante aparte. Rutas muertas avisadas con `push_warning`. Sin F5 |
| 2026-12-04 | T-0139 | `slash` de Sprite Fusion en los tres ataques del jugador, inscrito en la hitbox activa (centro, ancho, alto y duración de la animación), con chispas, virutas y destello. Sólo el jugador. Sin F5 |
| 2026-12-04 | T-0138 | Efecto `pickup` de Sprite Fusion para monedas y objetos: imán a 40/44 px, arco al pecho con ease 2.2, motas en órbita, destello, sombra que respira, estela y pop con anillo y chispas absorbidas. Sin pago doble y sin spam con el inventario lleno. `docs/fx`, `loot` e `items` al día. Sin F5 |
| 2026-12-04 | — (fusión) | Docs al día tras la fusión: `fx` (granos de arena nuevos y sangre por enemigo), `world`/`biomes` (viking, spawns por estructura, castillos al 4 %), `player` (panel de stats apagado), `ui` (paleta pizarra y theme), `dungeon` (arena y huecos), `enemies` (fantasma/demon ya no están «disabled»), `passives` (catálogo real de 46), `items`, `loot`, `shop`, `historial`. Vault: tickets T-0074/75 → T-0135/136, T-0103…T-0106 y T-0130 a `resueltos/`, T-0137 abierto. Sin F5 |
| 2026-12-04 | — (fusión) | `fusion-ruben-forge` a `main` por squash: la cadena de Ruben (63 commits, T-0110…T-0134) y el trabajo de Jorge (boss, viking, guerrero, loadout T-0054), más arena del boss, spawns exclusivos, sangre por tipo, granos de arena y paleta de UI |
| 2026-12-04 | — (fusión) | `opencode`: fusión de las dos cadenas con criterio «código de Ruben donde ya hay refactor, lo de Jorge que aporta». 5 docs y `inventory.gd`, `debug_tools.gd`, `fx.gd`, `player.gd` resueltos a mano; 0 marcadores, 0 rutas rotas, 0 `class_name` duplicados |
| 2026-12-03 | T-0133 | Fuera el sistema de granos de arena (volvió el 2026-12-04 acotado a la destrucción de columna) |
| 2026-12-03 | T-0134 | Un castillo solo deja entrar una vez (`_used_doors` por seed) |
| 2026-12-03 | T-0132 | Los arqueros y el fantasma ya no barren las hojas con el radio de puntería |
| 2026-12-03 | T-0131 | Enemigos que hunden nieve y arena (`is_on_floor()` en `_footprint_of()`) |
| 2026-12-03 | T-0130 | Castillos del 100 % al 4 % por chunk y a 512 tiles del spawn |
| 2026-12-03 | T-0129 | Enemigos congelados (conexiones tras un `return`) y aparición corriendo |
| 2026-12-03 | T-0123 | Biomas por temperatura; nieve y desierto no se tocan |
| 2026-12-03 | T-0124 · T-0125 | Aviso de inventario lleno y flechas verificadas sin ataque |
| 2026-12-03 | T-0126 · T-0127 · T-0128 | Noche a 0.18, metros restaurados y dificultad por metros/días/noche |
| 2026-12-03 | T-0121 · T-0122 | Step-up con `recovery_as_collision` y 16 px por eje en frames largos |
| 2026-12-03 | T-0118 | Arena del desierto: manto, columna comprimida y granos acotados |
| 2026-12-03 | T-0120 | Tienda a 64 px, arbusto frontal en el spawn y salida con fundido |
| 2026-12-02 | T-0116 · T-0117 | Torre diagonal, 34 filas entre plantas y enemigos al cargar |
| 2026-12-01 | T-0110 · T-0112 · T-0114 · T-0115 | Superficie real, `world_generator` en módulos, filtro de pantalla y sangre del castillo |
| 2026-11-27 | T-0078 · T-0100 · T-0101 · T-0102 · T-0104 · T-0107 · T-0108 · T-0109 | Tienda, puertas, ajustes, vuelta del castillo, debug, hojas del arbusto |
| 2026-11-25 | T-0080 · T-0093 · T-0094 | Guardado por piso, VFX ambientales y sangre de Sprite Fusion |
## Riesgos vivos
- **Toda la interfaz lee `resources/ui/game_theme.tres`**: un color o margen nuevo se toca
  ahí, no en la escena. Las variaciones no pueden llamarse como una clase nativa de Godot
  (`MenuButton` ya obligó a renombrar `MenuAction`). Si se añade una pantalla, se le asigna
  `theme` + `theme_type_variation`; `tools/ui_probe.gd` avisa si una variación no resuelve o
  si una pantalla fija no cabe a 768×432.
- El proyecto no tiene tests: cada cambio se verifica con F5 o un script headless desechable.
  Los `tools/*_probe.gd` son la red de seguridad; no hay CI. El F5 en bloque del 2026-12-12
  da por buenos los efectos y la interfaz, pero las sensaciones siguen siendo juicio de Ruben.
- `tools/golden/*.json` es una foto del mundo de tres seeds: **cualquier ajuste de datos de
  bioma o de estructura la invalida** (T-0154 ya lo hizo con `Test Tower`). Se reescribe con
  `godot --headless --path . -s tools/world_golden_test.gd -- --write`, sólo cuando se pida
  abrir Godot; hasta entonces esos tres seeds dan FAIL.
- `PlayerSlash` se inscribe en la hitbox del ataque, así que **si se mueve o se redimensiona
  una hitbox en `player.tscn` el arco la sigue**: no hace falta tocar el efecto. Si se añade
  un ataque nuevo, `_ATTACK_ANIMS` y `hitbox_shapes` tienen que crecer a la vez.
- `AGENTS.md` llama legacy a `item_pickup.gd/.tscn`, pero es el pickup **vivo**
  (`scripts/enemies/enemy_base.gd`). No borrar (T-0004). Además ahora lleva el imán y los
  destellos, así que no es código muerto de ninguna manera.
- `SpriteFusionFog` no tiene casilla propia: depende de la calidad gráfica (menos bancos a media, ninguno en baja) y de `Biome.fog_density`. Si se quiere apagar sin bajar la calidad, hay que añadir el ajuste a `VfxSettings` y Ajustes.
- `SpriteFusionHeal` aproxima el cuerpo del jugador con un rectángulo 24×54 que se estrecha a 12 px en la cabeza: si cambia el sprite o el hitbox, ajustar `BODY_HALF_WIDTH`/`BODY_HEIGHT` o la banda se saldrá de la silueta. Solo lo dispara el jugador.
- `PickupSparkles` dibuja con `_draw()` a píxel de mundo: un `Camera2D.zoom` distinto de 1
  escalaría el efecto con el mundo. El hijo cancela la escala del recogible (moneda 0.72×),
  no la de la cámara.
- **Ningún bioma puede subir `terrain_amplitude_multiplier` ni `terrain_frequency_multiplier`
  por encima de 1.0**: con el tope de ±1 salen rampas de un escalón por columna (T-0051).
  Un bioma solo aplana.
- El tope de pendiente encadena alturas desde la columna 0: no recalcular una columna suelta
  sin su predecesora. `_clamped_last` es la semilla de la cadena.
- La montaña de la izquierda (T-0052) no pasa por `_build_clamped_heights()`.
- El editor abierto reserializa escenas: borra `node_paths` y añade `unique_id`. Revisar
  `git status` antes de commitear.
- Los iconos son definitivos, pero el arte puede cambiar: `docs/items.md` los marca
  `assigned icon` y `vault/items.md` `icono asignado`.
- Las estructuras son placeholders: el bioma las elige por `display_name`, así que renombrar
  una en su `.tres` rompe el `structure_kinds`.
- La mazmorra está separada en `CastleLayout`, `CastleTiles`, `CastlePainter` y
  `DungeonGenerator`. `Walls` lleva colisión completa y `Platforms` fina one-way: no mezclar.
- El púrpura `#423a51` es el fondo original del atlas del castillo: no recortarlo. `DungeonVoid`
  y `ArenaSky` van en z = -5, por encima del parallax y por debajo de `Back` (-4).
- 16 enemigos por chunk maduro: si baja el rendimiento, `enemy_ramp_max_multiplier` y
  `decor_per_chunk` son las palancas. La fusión añade invocaciones del boss y VFX extra: medir.
  T-0138 añade un nodo por recogible con `_draw()` (motas y sombra): barato, pero sin medir.
- Volver a meter un enemigo en un bioma exige tocar a la vez `enemy_scenes` y
  `enemy_counts` (mismo orden); ya no existe `DISABLED_ENEMY_SCENES`.
- La mazmorra es autónoma: `DungeonLayer` vacía los chunks y pausa `map`. Guardar dentro
  funciona (T-0080) salvo el estado del boss (T-0137). Entrar por una puerta siempre empieza
  en la planta 0; solo cargar una partida restaura otra planta. Un castillo se abre una vez
  por run (T-0134).
- La mazmorra usa celdas de **32 px** (atlas del castillo), no de 16.
- `WorldGenerator._update_chunks()` ignora la cámara si está lejos del jugador: sin esa
  guarda, salir de la mazmorra o un teletransporte generan todos los chunks intermedios.
- **El boss del castillo depende del bioma de la puerta**, así que una partida guardada antes de T-0152 (sin `biome` en `save_state()`) entra con el mago morado aunque el castillo esté en pradera: sólo afecta a saves viejos dentro de un castillo.
- Ids de ticket: no reciclar. T-0074/T-0075 se reutilizaron por error en la fusión y ya
  están renumerados como T-0135/T-0136.
