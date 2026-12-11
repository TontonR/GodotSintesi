# Estado del proyecto

_Actualizado 2026-12-04 por `buffy`_

## Ahora mismo

| Campo | Valor |
|---|---|
| Rama | `fusion-ruben-forge` **fusionada en `main`** (squash, 2026-12-04): cadena de Ruben (T-0110…T-0134) + trabajo de Jorge (`BOSSCODING+NEWITEMS`: boss, viking, guerrero, loadout T-0054) + arena del boss en la cima del castillo + paleta pizarra de la UI |
| Árbol | `revision`: documentación completa auditada contra el código (12 docs corregidos, catálogo de pasivas reescrito a 46), tickets duplicados renumerados y carpetas ordenadas. Sigue pendiente el F5 de Ruben de todo lo marcado `revision` |
| Fase | Ruben en F5; `buffy` cerró documentación, vault y la fusión. PixelForge sigue con el arte de T-0086. Planning de estructuras y tienda al **2026-12-11** |
| Siguiente paso | F5 de Ruben sobre la fusión: arena del boss (matar, portal, guardar/cargar), viking y no-honour warrior en sus nuevos spawns, sangre por enemigo, paleta de la UI, más los 29 tickets en `revision` (cementerio, tienda, noche/metros/dificultad, x64, ajustes…). Después T-0137 (el boss no se guarda), T-0081 (loot del boss), T-0086 (arte de cajas) y T-0003 (inventario lleno) |
| Ramas | `main` actualizado con la fusión. `refactor/world-split` está descartada (T-0114 ya partió el generador): se puede borrar. Las ramas locales de Ruben y Jorge ya están dentro |
| Bloqueos | Ninguno: las tres ramas de trabajo están en `main`; todo lo pendiente depende del F5 |

> **T-0137 en `revision` (`buffy`)**: la arena del boss no guarda `boss_defeated`. `save_state()`
> es `{seed, floor}` y `_generate()` resetea `_boss_spawned`/`_boss_defeated`/`_portal_pad`, así
> que cargar dentro de la arena revive al mago y rebloquea el portal. Documentado en
> `docs/dungeon.md`; falta el arreglo y el probe.
>
> **T-0135 · T-0136 en `revision` (Jorge)**: renumerados el 2026-12-04 porque sus ids chocaban
> con `T-0074`/`T-0075` (estructuras por chunk y por bloques, ya resueltos). Loadout T-0054 +
> muñeco inmortal, y quemaduras/arco con lock-on/Códice.
>
> **Fusión 2026-12-04**: arena del boss en la última planta (`build_arena()`, `ArenaSky`,
> portal bloqueado hasta `died`), `viking` solo en nieve, `no_honour_warrior` en castillos y
> ruinas, `bad_faith_wizard` fuera del mundo abierto, sangre por enemigo (`has_blood`,
> `blood_color`), granos de arena solo al destruir columna y paleta pizarra en HUD/inventario
> con `resources/ui/game_theme.tres` para los menús.

## Foco por agente

| Agente | Trabajando en | Ficheros que toca |
|---|---|---|
| `humano-ruben` | F5 de la fusión y del castillo; decisiones de diseño y merge | — |
| `opencode-jorge` | T-0135 y T-0136 (F5 pendiente) + T-0138 (icono de Mucus Potion y ratas de Forest's Might) + T-0139 (tamaño de los pickups en el mundo); su base sigue 113 commits por detrás | `scripts/enemies/`, `scripts/collectables/`, `scenes/inventory/`, `item_pickup.gd` |
| `buffy` | Auditoría de documentación y fusión a `main` (2026-12-04). Siguiente: T-0137 | `docs/*`, `vault/*`, `scripts/structures/castle/dungeon_generator.gd` |
| `pixelforge` | T-0086 texturas de caja rompible | `assets/map/structures/crate_*.png` |

> Al reclamar un ticket, añade aquí tu firma y los ficheros. Al soltarlo, bórralo.

## Últimos cierres

| Fecha | Ticket | Qué |
|---|---|---|
| 2026-12-11 | T-0139 | Los pickups del mundo miden todos 32 px: `_fit_icon_to_world_size()` en `item_pickup.gd` baja los iconos de 32×32 (collar de huesos de *Wolf Fang*, Wolf Claws, Mucus Potion, Sanguine Ruby) que salían al doble de grande. Docs y vault al día. Rama `enemy-changes`, sin F5 |
| 2026-12-11 | T-0138 | Icono final de Mucus Potion (`slime potion.png`) y *Forest's Might* reescrito: la rata corre al enemigo con los sprites de *force of nature*, un mordisco por enemigo, daño 5 % del ATK + 3 y rata blanca con 1 % de soltar una moneda. Tras el F5 #1: patas sobre el suelo (`FEET_OFFSET`), ciclo de animación a mano, cadencia de **7 s** independiente de la vida de la rata y oro blanco confirmado en 1 % por el usuario. Docs y vault al día. Rama `enemy-changes`, **F5 #2 pendiente** |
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

- El proyecto no tiene tests: cada cambio se verifica con F5 o un script headless desechable.
  Los `tools/*_probe.gd` son la red de seguridad; no hay CI.
- `AGENTS.md` llama legacy a `item_pickup.gd/.tscn`, pero es el pickup **vivo**
  (`scripts/enemies/enemy_base.gd`). No borrar (T-0004).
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
- Volver a meter un enemigo en un bioma exige tocar a la vez `enemy_scenes` y
  `enemy_counts` (mismo orden); ya no existe `DISABLED_ENEMY_SCENES`.
- La mazmorra es autónoma: `DungeonLayer` vacía los chunks y pausa `map`. Guardar dentro
  funciona (T-0080) salvo el estado del boss (T-0137). Entrar por una puerta siempre empieza
  en la planta 0; solo cargar una partida restaura otra planta. Un castillo se abre una vez
  por run (T-0134).
- La mazmorra usa celdas de **32 px** (atlas del castillo), no de 16.
- `WorldGenerator._update_chunks()` ignora la cámara si está lejos del jugador: sin esa
  guarda, salir de la mazmorra o un teletransporte generan todos los chunks intermedios.
- Ids de ticket: no reciclar. T-0074/T-0075 se reutilizaron por error en la fusión y ya
  están renumerados como T-0135/T-0136.
