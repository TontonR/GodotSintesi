# Roadmap — lo que queda por hacer

_2026-11-03 · reescrito 2026-11-17 sobre `main` `3001492` · limpieza 2026-11-27: `main` `69814d9` y los resueltos separados_

Estados: `abierto` · `en-curso` · `bloqueado` · `revision` (código hecho, sin commit o sin PR) · `cerrado` (código en `main`, falta F5 y cierre) · `cerrado` (va al `changelog.md`).

## P1 — Huecos funcionales del juego

**Estructuras y tienda al 2026-12-11**: calendario, tipos, estimaciones y reparto en
[`planning-estructuras.md`](planning-estructuras.md). Quedan T-0077 y T-0081…T-0085 de ese plan.

**F5 en bloque del 2026-12-12 (T-0082)**: cerrados `T-0101`, `T-0102`, `T-0107`, `T-0108`, `T-0109`, `T-0110`, `T-0112`, `T-0113`, `T-0114`, `T-0115`, `T-0116`, `T-0117`, `T-0118`, `T-0119`, `T-0120`, `T-0121`, `T-0122`, `T-0123`, `T-0124`, `T-0125`, `T-0126`, `T-0127`, `T-0128`, `T-0129`, `T-0131`, `T-0132`, `T-0133`, `T-0134`, `T-0135`, `T-0136`, `T-0138`, `T-0139`, `T-0140`, `T-0142`, `T-0143`, `T-0144`, `T-0145`, `T-0146`, `T-0147`, `T-0149-slash`, `T-0151`, `T-0152`, `T-0153`, `T-0154`, `T-0155`, `T-0156`, `T-0157`, `T-0158`, `T-0159`, `T-0160`, `T-0161`, `T-0162`, `T-0166`, `T-0168`. Ya no quedan tickets de la fusión esperando F5; ver `changelog.md`.

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0103](tickets/resueltos/T-0103-mas-vfx.md) | fx | Hojas nuevas al entrar y salir del arbusto, con más partículas al salir | `cerrado` |
| [T-0104](tickets/resueltos/T-0104-tienda-zona-segura-y-stock-persistente.md) | mundo/UI | Tienda: zona segura alrededor del puesto y stock vendido persistido por `spawn_id` | `cerrado` |
| [T-0105](tickets/resueltos/T-0105-shop-screen-error-parseo.md) | ui | Error de parseo en `shop_screen.gd` que dejaba la tienda sin abrir | `cerrado` |
| [T-0078](tickets/resueltos/T-0078-tienda-stock-precios-y-ui.md) | mundo/UI | Tienda: puesto de mercader con stock de 3, precios derivados de stats y ventana de compra con F | `cerrado` |
| [T-0099](tickets/resueltos/T-0099-estructuras-detras-y-castillo-grande.md) | mundo | Estructuras de sprite detrás del jugador (`z_index` −1), tienda hundida y castillo a 8 tiles | `cerrado` |
| [T-0100](tickets/resueltos/T-0100-puertas-negras-y-contenido-mazmorra.md) | mundo | Puertas negras del castillo usadas con F (`enter`/`exit`) y cajas, monedas y arqueros por planta | `cerrado` |
| [T-0092](tickets/pendientes/T-0092-investigar-sprite-fusion.md) | docs | Investigar Sprite Fusion: export a Godot, MCP/API de pixel art, coste y claves | `abierto` |
| [T-0137](tickets/pendientes/T-0137-boss-derrotado-no-se-guarda.md) | mundo/guardado | La arena del boss no guarda que el mago esté muerto: al cargar revive y el portal se bloquea | `revision` |
| [T-0141](tickets/resueltos/T-0141-spawn-invisible-y-fundido.md) | world / player | El spawn cae invisible y aparece con el fundido tras aterrizar (descartado: lo sustituye T-0142) | `cerrado` |
| [T-0163](tickets/resueltos/T-0163-boss-fuego-desierto.md) | enemies / fx | *Wizard of the Embers*: boss de fuego del castillo de desierto (implementado, falta F5) | `resuelto` |
| [T-0164](tickets/resueltos/T-0164-boss-hielo-nieve.md) | enemies / fx | *Wizard of the Frost*: boss de hielo del castillo de nieve (implementado, falta F5) | `resuelto` |
| [T-0165](tickets/resueltos/T-0165-boss-vacio-cementerio.md) | enemies / fx | *Wizard of the Void*: boss de agujeros negros del castillo de cementerio (implementado, falta F5) | `resuelto` |
| [T-0169](tickets/resueltos/T-0169-debug-kp-puerta-castillo-dentro.md) | mundo / debug | `KP .` dentro de un castillo salta a la puerta de escaleras del piso actual | `resuelto` |
| [T-0170](tickets/resueltos/T-0170-debug-contador-fps.md) | mundo / debug | Contador de FPS en el aviso de debug mientras las debug tools están activas | `resuelto` |
| [T-0171](tickets/resueltos/T-0171-regeneracion-nieve-guardia-y-bloqueo.md) | fx / player | Nieve al 60 % de recuperación más rápida que arena; guardia +20 % de drenaje; bloqueo normal -40 % estamina | `resuelto` |
| [T-0138](tickets/pendientes/T-0138-icono-slime-potion-y-ratas-fuerza-bosque.md) | inventory | Icono final de Mucus Potion y Forest's Might reescrito: ratas que corren al enemigo (5 % ATK + 3, rata blanca con 1 % de oro) | `revision` |
| [T-0139](tickets/pendientes/T-0139-pickup-icono-tamano-mundo.md) | inventory | Los iconos de pickup del mundo miden todos 32 px (el collar de huesos salía al doble) | `revision` |
| `T-0077` | mundo | Enemigos exclusivos y loot table por estructura simple (previsto) | `abierto` |
| `T-0081` | enemigos | Boss, arena y loot exclusivo (previsto) | `abierto` |
| `T-0082` | docs | F5 en bloque y documentación (hecho el 2026-12-12) | `cerrado` |
| `T-0083` | enemigos | Enemigos exclusivos de estructura y boss (Jorge; previsto) | `abierto` |
| `T-0084` | objetos | Objetos exclusivos/rotos de estructuras (Jorge; previsto) | `abierto` |
| `T-0085` | assets | Texturas de estructuras y sonidos (Jorge; previsto) | `abierto` |
| [T-0216](tickets/resueltos/T-0216-boss-vacio-fantasmas-agujero-negro-holy-light.md) | enemies / fx | Boss de vacío: fantasmas, agujero negro de Sprite Fusion y rayo `holy-light` violeta; auditoría visual y holy light pixel-art | `resuelto` (F5 pendiente) |
| [T-0217](tickets/resueltos/T-0217-boss-fuego-arreglar-y-acabar.md) | enemies / fx | Boss de fuego: auditoría con capturas y ataques de fuego al nivel de hielo/electricidad/veneno (ola, columnas, orbes, charco) | `resuelto` (F5 pendiente) |
| [T-0218](tickets/resueltos/T-0218-rendimiento-fx-prueba-de-fuego.md) | fx / world / enemies / player | Rendimiento: optimizar FX y juego general midiendo la prueba de fuego con todos los objetos, inmortal, teletransporte lejano y muchos enemigos | `resuelto` (F5 y medición FPS pendientes) |
| [T-0219](tickets/resueltos/T-0219-menu-principal-boton-ayuda-guia.md) | ui / docs | Menú principal: botón de ayuda / guía del juego con textos EN/ES | `resuelto` (F5 pendiente) |
| [T-0220](tickets/resueltos/T-0220-ayuda-visual-jerarquia-y-gifs.md) | ui / docs | Ayuda del menú: jerarquía visual corregida (títulos > cuerpo), tarjetas por sección y GIF de ejemplo en cada una | `resuelto` (F5 pendiente) |
| [T-0221](tickets/resueltos/T-0221-ayuda-mas-gifs-y-suavidad.md) | ui / docs | Ayuda: suavizar los GIF existentes y añadir secciones de Estructuras, Bosses, Objetos y Días | `resuelto` (F5 pendiente) |
| [T-0222](tickets/resueltos/T-0222-barra-ciclo-dia-hud.md) | ui / world | Barra del ciclo día/noche en el HUD (`UILayer/CycleBar`), dorada de día y azul de noche | `resuelto` (F5 pendiente) |
| [T-0223](tickets/resueltos/T-0223-spawn-detras-zona-llana.md) | world / player | Spawn y arbusto 8 tiles atrás para que la salida automática no choque con el terreno | `resuelto` |
| [T-0003](tickets/pendientes/T-0003-inventario-lleno-intercambio.md) | inventario | Intercambio/rechazo cuando la barra está llena (hoy el drop se queda en el suelo) | `abierto` |
| [T-0007](tickets/pendientes/T-0007-pulido-enemigos-nuevos.md) | enemigos | Balance, capas y muerte de los enemigos integrados | `abierto` |

## P2 — Deuda y limpieza

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0004](tickets/pendientes/T-0004-legado-raiz-y-docs-obsoletos.md) | repo | Borrar legado real (`player.tscn`, `orc.tscn`, `coin` de `game.tscn`) y corregir docs falsos | `abierto` |
| [T-0005](tickets/resueltos/T-0005-quitar-debug-numpad.md) | inventario | Retirar el debug del numpad cuando acabe la fase de pruebas | `cerrado` |
| [T-0006](tickets/resueltos/T-0006-converger-docs-enemigos.md) | docs | Converger los docs del compañero con `docs/enemies.md` (la rama se portó a mano en T-0019) | `cerrado` |

## P3 — Contenido

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0008](tickets/pendientes/T-0008-mundo-biomas-y-densidad.md) | mundo | Biomas/zonas y densidad con 5 tipos de enemigo | `abierto` |

- **Coleccionables del arquero, esqueleto, fantasma y demonio**: implementados con sus
  tablas de drop en T-0054; falta F5 y decidir si la calidad final cambia.

## Cerrados el 2026-12-12 en el F5 en bloque (T-0082)

Código en `main` desde antes y F5 dado por bueno el 2026-12-12. Si alguno falla en el
juego, se reabre en P1 con el motivo.

| Id | Sistema | Qué |
|---|---|---|
| [T-0069](tickets/resueltos/T-0069-iconos-consumibles-y-pociones.md) | inventario | Iconos de consumibles y tiers de poción 20/50/100 |
| [T-0070](tickets/resueltos/T-0070-iconos-pasivas-pendientes.md) | inventario | Iconos de las 34 pasivas que seguían provisionales |
| [T-0071](tickets/resueltos/T-0071-ajustes-iconos-pasivas.md) | inventario | Correcciones de iconos y renombres (`Hunter's Faith`, `Sanguine Ruby`) |
| [T-0072](tickets/resueltos/T-0072-inventario-texto-y-slots.md) | inventario | Texto del inventario más pequeño, slots de tamaño fijo y fichas de items al día |
| [T-0073](tickets/resueltos/T-0073-editor-web-de-objetos.md) | vault | Editor web local de objetos: lista, filtros por estado y edición de fichas |
| [T-0074](tickets/resueltos/T-0074-estructuras-por-chunk.md) | mundo | Estructuras por chunk: un `.tres` por tipo y una tirada independiente por estructura |
| [T-0075](tickets/resueltos/T-0075-estructuras-bloques.md) | mundo | Estructuras por bloques (tipo 2): patrón en el `.tres` y ruina de prueba |
| [T-0076](tickets/resueltos/T-0076-bloques-rompibles.md) | mundo | Bloques rompibles con drop y estado persistido |
| [T-0079](tickets/resueltos/T-0079-interior-explorable.md) | mundo | Interior explorable del castillo: entrada, pisos y salida |
| [T-0080](tickets/resueltos/T-0080-persistencia-por-piso.md) | guardado | Guardar y cargar dentro de la mazmorra: planta, posición y punto de vuelta |
| [T-0087](tickets/resueltos/T-0087-entrada-mazmorra.md) | mundo | Entrada a la mazmorra desde el mundo: bloque negro de la puerta y F |
| [T-0088](tickets/resueltos/T-0088-fusion-estructuras.md) | repo | Fusión de las ramas de estructuras y del arte de la mazmorra |
| [T-0089](tickets/resueltos/T-0089-salida-mazmorra-lenta.md) | mundo | Salida de la mazmorra sin regenerar el mapa entero (49 → 5 chunks medidos) |
| [T-0090](tickets/resueltos/T-0090-interior-castillo-tileset.md) | mundo | Interior del castillo con el tileset de `map.zip`: piedra, ladrillo, ventanas y estandartes |
| [T-0091](tickets/resueltos/T-0091-arreglar-tilemap-castillo.md) | mundo | Arreglar el tilemap del interior del castillo: remates, salas, ventanas y vigas |
| [T-0093](tickets/resueltos/T-0093-rediseno-plataformas-castillo.md) | mundo | Mazmorra del castillo como sala de referencia: tres bloques, fosas y plataformas |
| [T-0093 (VFX)](tickets/resueltos/T-0093-vfx-ambiente-spritefusion.md) | fx | VFX ambientales de Sprite Fusion (hojas y nieve) anclados al mundo |
| [T-0094](tickets/resueltos/T-0094-vfx-sangre-spritefusion.md) | fx | Sangre de Sprite Fusion: hebras, gotas, niebla y costras en la muerte |
| [T-0095](tickets/resueltos/T-0095-castillo-plantas-y-subida.md) | mundo | Castillo de 3 a 10 plantas: la puerta sube una planta y la última vuelve al mundo |
| [T-0096](tickets/resueltos/T-0096-hojas-interactivas-y-ajustes-vfx.md) | fx / UI | Hojas interactivas, disolución por píxeles y ajustes de partículas/físicas VFX |
| [T-0097](tickets/resueltos/T-0097-subida-automatica-y-borde-nieve.md) | player / mundo | Subida automática fiable y borde del manto de nieve por terreno llano |
| [T-0098](tickets/resueltos/T-0098-rects-negativos-ataque.md) | player / enemigos / fx | Rectángulos de ataque espejados sin tamaño negativo y sin errores de `_lift_rect` |

## Ideas sin ticket

El catálogo completo, con estado y dudas abiertas, está en [ideas.md](ideas.md).
No empezar ninguna sin abrir ticket y acordarlo en la bitácora:

- Coleccionables pendientes (arquero, esqueleto, fantasma, demonio).
- Sistema común de efectos: veneno, quemadura, pena, sangrado, blind, cadena eléctrica…
- Huecos de inventario obtenibles más allá de los 3 de serie.
- Desierto (momia) y ampliar el cementerio (momia, tumbas y otras variantes).
- Jefe de zona y salas especiales.
- Progresión: nivel, subida de stats, elección de coleccionables.
- Sonido y música.
