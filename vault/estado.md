# Estado del proyecto

_Actualizado 2026-12-11 por `buffy`_

## Ahora mismo

| Campo | Valor |
|---|---|
| Rama | `feat/pickup-vfx` sobre `main` `c47efbf` (fusión de la cadena de Ruben + trabajo de Jorge, ya en `main`) |
| Árbol | `revision`: T-0138 (efecto de recogida, monedas a 64 px), T-0139 (slash del jugador), T-0140 (imán de objetos a 24 px + cheats de ítems) T-0142 (el arbusto tapa el spawn y el jugador sale andando; T-0141 descartado), T-0143 (tema único de interfaz), T-0151 (panel de stats de vuelta a la izquierda), T-0149 (slash por ataque, verificado frame a frame), T-0144 (curación con el VFX `heal` de Sprite Fusion), T-0146 (niebla baja en el cementerio) y T-0145 (veneno y estar envenenado con el VFX `poison` de Sprite Fusion), y T-0147 (luciérnagas de noche en los bosques) y T-0153 (choque del parry con el VFX `impact` de Sprite Fusion) y T-0154 (castillos al 6 % en los cinco biomas) y T-0155 (slash de ataque un 15 % más grande) y T-0152 (Wizard of the Rot, boss de veneno del castillo de pradera) y T-0161 (Wizard of the Storm, boss de tormenta del castillo de bosque rojo) implementados y documentados. La doc de la fusión sigue auditada y el vault al día |
| Fase | Ruben en F5 de la fusión; `buffy` acaba de cerrar T-0138 y T-0139. PixelForge sigue con el arte de T-0086. Planning de estructuras y tienda al **2026-12-11** |
| Siguiente paso | F5 de T-0138 (radio del imán, arco, pop y aviso de inventario lleno), de T-0139 (encuadre del slash en los tres ataques y en ambas direcciones), de T-0144 (curación: banda por el cuerpo y charco de luz a 1× y 2×), de T-0146 (niebla del cementerio a 1× y 2×) y de T-0143 (HUD, inventario, ajustes, menú, tienda, muerte y prompts con el tema nuevo) y de T-0151 (stats a la izquierda), de T-0154 (un castillo cada ~17 chunks y en cualquier bioma) de T-0155 (tamaño del slash) y de T-0162 (el mago verde con `boss_poison`) y de T-0152 (el mago verde en el castillo de pradera: orbe, charco y slimes), de T-0161 (el mago amarillo en un castillo de bosque rojo: cadena de puntos, beam, bolt, shock y ropa), luego F5 de Ruben sobre la fusión (arena del boss, viking, sangre, paleta), T-0137 (el boss no se guarda), T-0081 (loot del boss), T-0086 (arte de cajas) y T-0003 (inventario lleno) |
| Ramas | `main` con la fusión. `feat/audio-ost` integra T-0158, T-0159, T-0160 (ticket), el fix de niebla/arena (2026-12-10), shatter/sangre azul/slash sin chispas/toad landing (2026-12-10) y las ramas `enemy-changes`, `BOSSCODING+NEWITEMS`, `feat/boss-veneno-y-teleport`, `feat/arena-ultimo-piso`, `refactor/world-split` y `fusion-ruben-forge`. `feat/pickup-vfx` ya estaba en `main`. `refactor/world-split` integrada. |
| Bloqueos | Ninguno: lo pendiente depende del F5 |

> **T-0158 en `revision` (`buffy`)**: la OST son **15 temas, 29 bucles** en
> `assets/audio/music/` generados con **ACE-Step 1.5 SFT** (64 pasos; el turbo
> de 8 sonaba áspero) en local, fuera del repo
> (`~/Documents/programacion/personal/ACE-Step-1.5`). Pase del 2026-12-10: **los
> 15 temas regenerados** con tomas de 240 s y bucles de **3:54–3:57**, cada
> caption con arco (entrada, desarrollo, medio más fino, vuelta) para que cuatro
> minutos no se aplanen. Cada bioma tiene día y noche (`meadow`, `forest`,
> `cemetery`, `desert`, `snow`) y dos variantes que `Music` rota; `title` mantiene
> una. Autoload **`Music`** (`scripts/audio/music.gd`) con dos reproductores y
> crossfade; `game.gd::_update_music` elige el tema cada segundo. Volumen de
> música y SFX en Ajustes (buses `Music`/`SFX` de `GameSettings`, guardados en
> `[audio]`). **Ruben dio la OST por buena el 2026-12-10**, así que el F5 queda cerrado y sólo falta el merge de `feat/audio-ost`. Fuera: SFX, stingers y ducking. Ver `docs/audio.md`.
>
> **T-0160 en `revision` (`buffy`)**: cuatro pistas de **día** siguen como
> underscore de fondo (colchones, drones, sin melodía protagonista, tempo más
> lento); la **pradera** se rehizo el 2026-12-10 en D menor a 88 BPM (noche en
> A menor a 72) por demasiado alegre, y toda la OST se re-cortó con denoise y
> ganancia estática para quitar el ruido de fondo tipo radio; después se
> rehicieron los 15 temas sin ningún viento y con instrumentación fantástica
> (huesos, almas, hielo, órgano), captions archivadas en `docs/ost-prompts.md`. **El bosque rojo es la excepción**: se descartó su colchón y ahora es
> *ember folk* con un motivo de cinco notas de flauta sobre mandolina en 6/8 —
> 88 BPM en D dórico de día y el mismo motivo lento (66 BPM, D menor) de noche.
> Mismos nombres de archivo en las 15 pistas. **Aprobada por Ruben el 2026-12-10**
> igual que T-0158: F5 cerrado, sólo falta el merge.
>
> **T-0167 `resuelto` (`buffy`)**: el checkout de **ACE-Step 1.5** que vivía fuera del
> repo (`~/Documents/programacion/personal/ACE-Step-1.5`) se ha borrado el 2026-12-11 para
> recuperar disco: **29 GB** (53 → 82 GB libres). Antes se archivaron en el repo los dos
> scripts que sólo existían allí, `tools/ace-step/ost_gen.py` y `make_loops.py`, y las
> captions ya estaban en `docs/ost-prompts.md`. Reponer el generador es clonar el upstream
> y volver a bajar los pesos (~14 GB); ver `docs/audio.md`.
>
> **T-0162 en `revision` (`buffy`)**: cada boss tiene su tema y su **groove**:
> `boss` a 112 BPM (D menor) y `boss_poison` a 108 BPM (G menor), con percusión
> sincopada y silencios, motivo corto y arreglo con entrada, breakdown y
> vuelta; dos tomas por boss rotando entre peleas. El boss declara
> `music_theme` y `game.gd` lo lee. El de tormenta (T-0161) espera escena.
>
> **T-0168 en `revision` (`opencode-jorge`)**: la arena del último piso ya no tiene tejado
> (la fila de marco del techo solo se pinta en los pisos normales), los laterales cambian a
> `SOLID_FILL` por debajo de la línea del suelo para continuar la base oscura y los bloques de
> fondo de las dos puertas llegan hasta su pared lateral. Capturas del probe en
> `/tmp/arena_center.png`, `/tmp/arena_bottom_left.png` y `/tmp/arena_bottom_right.png`; falta
> el F5 de Ruben.
>
> **T-0163 · T-0164 · T-0165 en `abierto`**: los tres bosses que faltaban de T-0150 ya
> tienen ficha con una propuesta cerrada: **fuego** en desierto (*Wizard of the Embers*),
> **hielo** en nieve (*Wizard of the Frost*) y **agujeros negros y explosiones** en
> cementerio (*Wizard of the Void*, que reconvierte el mago morado). **No se empiezan**
> hasta que Ruben los repase (nombre, invocaciones, quemadura/congelación/atracción).
>
> **Debug (2026-12-10)**: `KP .` / `Ctrl+.` salta a la siguiente **puerta de castillo** a
> la derecha (`WorldGenerator.next_castle_door_x()`), saltándose ruinas, tiendas y
> campamentos; aterriza sobre el suelo al lado de la torre, así que aparece el prompt
> `F: enter`, pero no entra. Dentro del castillo no hace nada.
>
> **T-0166 en `revision` (`buffy`)**: cambiar a español ya cubre **todos** los textos.
> Los 58 objetos traducen nombre y descripción por `item.<id>.name`/`.desc` en
> `GameSettings.TRANSLATIONS` y las pantallas leen `Items.localized_name()` /
> `localized_description()` (inventario, tooltip del suelo, tienda y `Bought %s`); las
> stats del inventario, `POISONED`, `Floor N`, `Boss` y el overlay de debug también.
> `InventoryScreen`, `ItemPickup`, `DungeonLayer` y `DebugTools` escuchan
> `language_changed`, así que nada se queda en el idioma anterior. `tr_key_or()` cae al
> texto del `.tres` si a un objeto nuevo le falta la clave. Falta el F5 en español.
>
> **T-0159 en `revision` (`buffy`)**: romper una caja dentro de un callback de
> física ya no cae el juego: `breakable_block.gd` añade el pickup y las monedas
> en diferido, como `EnemyBase`. Falta el F5.

> **T-0153 en `revision` (`buffy`)**: `SpriteFusionParry` (`scripts/fx/spritefusion_parry.gd`)
> porta la receta `impact` (MIT) como choque del parry: estrella de 8 púas, 4 esquirlas,
> anillo y chispas con estela, todo dibujado en código. `fx.parry()` le pasa su `tint`
> (dorado; cian en el guerrero sin honor) y conserva `PARRY!`, sacudida y destello. Sobre la
> receta: la estrella dura 4 frames y el anillo es de 1 px y color ascua. Revisado con
> `tools/parry_shot.gd`; falta el F5.
>
> **T-0147 en `revision` (`buffy`)**: `Fireflies` (`scripts/world/fireflies.gd`, nodo
> `fireflies` de `game.tscn`) porta la receta `fireflies` (MIT): 26 puntos con núcleo, anillo
> y estela, parpadeo propio y deriva suave. Sólo de noche (`DayNightCycle.night_factor()`,
> nuevo) y en `Red Forest`/`Meadow`; castillo y dungeon fuera. Casilla **Fireflies at night**
> en Ajustes. Verificado con `tools/fireflies_shot.gd` y captura de la escena real. Falta el F5.
>
> **T-0145 en `revision` (`buffy`)**: estado `poisoned` en `EnemyBase` y `Player` que renueva
> (no acumula), tica 1 s directo a `health` y trae dos VFX world-space de la receta `poison`
> (MIT): `SpriteFusionPoison` (charco) y `PoisonAura` (banda verde sobre la silueta). Hoy sólo
> lo aplica la nube de *Skin Tubercles*: los **slimes ya no envenenan** (ajuste del 2026-12-04)
> y ningún enemigo lleva dosis, aunque `poison_dps`/`poison_seconds` siguen exportados.
> HUD `UILayer/Poison` y casilla **Poison effects** en Ajustes. Verificado con
> `tools/poison_shot.gd`; falta el F5.
>
> **T-0143 en `revision` (`buffy`)**: `resources/ui/game_theme.tres` es la única fuente de
> paneles, slots, botones y tipografías; HUD, inventario, menú, pausa, ajustes, muerte, tienda,
> tooltip, toast, prompts y aviso de debug leen sus variaciones. Se borraron los `StyleBoxFlat`
> inline y `resources/inventory/slot_*.tres`. Probe headless y capturas reales a 768×432 en
> `docs/ui.md`. Falta el F5.
>
> **T-0139 en `revision` (`buffy`)**: `PlayerSlash` (`scripts/fx/player_slash.gd`) porta la
> receta `slash` (MIT) y la inscribe en la hitbox del ataque activo: centro y mitad del tamaño
> de `player.tscn`, duración de la animación (con `speed_scale`). Sólo el jugador. Falta el F5.
>
> **T-0138 en `revision` (`buffy`)**: `PickupMagnet` (`scripts/collectables/pickup_magnet.gd`)
> y `PickupSparkles` (`scripts/fx/pickup_sparkles.gd`) portan la receta `pickup` (MIT) de
> Sprite Fusion (`assets/vfx/spritefusion/pickup.ts`). Monedas (40 px) y objetos (44 px) se
> recogen volando al pecho del jugador con destellos, sombra, estela y pop. Falta el F5.
>
> **T-0137 en `revision` (`buffy`)**: la arena del boss no guarda `boss_defeated`. `save_state()`
> es `{seed, floor}` y `_generate()` resetea `_boss_spawned`/`_boss_defeated`/`_portal_pad`, así
> que cargar dentro de la arena revive al mago y rebloquea el portal. Documentado en
> `docs/dungeon.md`; falta el arreglo y el probe.
>
> **T-0135 · T-0136 en `revision` (Jorge)**: renumerados el 2026-12-04 porque sus ids chocaban
> con `T-0074`/`T-0075` (estructuras por chunk y por bloques, ya resueltos). Loadout T-0054 +
> muñeco inmortal, y quemaduras/arco con lock-on/Códice.

## Foco por agente

| Agente | Trabajando en | Ficheros que toca |
|---|---|---|
| `humano-ruben` | F5 de la fusión y del castillo; decisiones de diseño y merge | — |
| `opencode-jorge` | T-0135 y T-0136 (F5 pendiente); su base sigue 113 commits por detrás | `scripts/enemies/`, `scripts/collectables/`, `scenes/inventory/` |
| `buffy` | T-0138…T-0147, T-0149, T-0151, T-0153, T-0154, T-0155 y T-0152 (efectos de Sprite Fusion, debug de ítems, salida del spawn, tema de interfaz, slash por ataque, curación, niebla, veneno, luciérnagas, panel de stats, choque del parry y castillos por bioma). Siguiente: T-0137 | `scripts/collectables/`, `scripts/fx/`, `scripts/player.gd`, `scripts/world/`, `scenes/inventory/`, `docs/*`, `vault/*` |
| `pixelforge` | T-0086 texturas de caja rompible | `assets/map/structures/crate_*.png` |

> Al reclamar un ticket, añade aquí tu firma y los ficheros. Al soltarlo, bórralo.

## Últimos cierres

| Fecha | Ticket | Qué |
| 2026-12-10 | — | Shatter para enemigos sin sangre (`SpriteFusionShatter`), sangre azul en el fantasma, chispas eliminadas del slash y fix de aterrizaje del toad. Docs `enemies`/`fx` al día |
|---|---|---|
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
  Los `tools/*_probe.gd` son la red de seguridad; no hay CI. **T-0138 y T-0139 no se han
  abierto en Godot**: el parseo y las sensaciones de los dos efectos están sin comprobar.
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
