# Roadmap — lo que queda por hacer

_2026-11-03 · reescrito 2026-11-17 sobre `main` `3001492` · limpieza 2026-11-27: `main` `69814d9` y los resueltos separados_

Estados: `abierto` · `en-curso` · `bloqueado` · `revision` (código hecho, sin commit o sin PR) · `resuelto` (código en `main`, falta F5 y cierre) · `cerrado` (va al `changelog.md`).

## P1 — Huecos funcionales del juego

**Estructuras y tienda al 2026-12-11**: calendario, tipos, estimaciones y reparto en
[`planning-estructuras.md`](planning-estructuras.md). Quedan T-0077 y T-0081…T-0085 de ese plan.

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0101](tickets/pendientes/T-0101-ajustes-de-verdad.md) | ui | Ajustes: remapeo de controles, VSync, tope de FPS, calidad gráfica, idioma y debug | `revision` |
| [T-0102](tickets/pendientes/T-0102-mundo-del-castillo.md) | mundo | Castillo como escena limpia: vuelta al mundo sin quedarse arriba, partículas de bioma dentro y puertas alineadas en la misma X | `revision` |
| [T-0103](tickets/resueltos/T-0103-mas-vfx.md) | fx | Hojas nuevas al entrar y salir del arbusto, con más partículas al salir | `resuelto` |
| [T-0107](tickets/pendientes/T-0107-debug-hud-nunca.md) | player | El aviso de debug no puede aparecer en una partida normal y las herramientas se encienden en Ajustes | `revision` |
| [T-0109](tickets/pendientes/T-0109-puertas-castillo-volando.md) | world | Puertas del castillo a veces en el aire: el suelo no llegaba al marco derecho | `revision` |
| [T-0108](tickets/pendientes/T-0108-arbusto-hojas-profundidad.md) | fx | Hojas del arbusto: menos, repartidas delante y detrás y desde el jugador, con más física | `revision` |
| [T-0104](tickets/resueltos/T-0104-tienda-zona-segura-y-stock-persistente.md) | mundo/UI | Tienda: zona segura alrededor del puesto y stock vendido persistido por `spawn_id` | `resuelto` |
| [T-0119](tickets/pendientes/T-0119-bioma-cementerio.md) | mundo/enemigos | Bioma cementerio (morado/negro/gris) con fantasma, demonio y esqueletos | `revision` |
| [T-0120](tickets/pendientes/T-0120-tienda-pequena-y-arbusto-spawn.md) | mundo | Tienda más pequeña (4 tiles), arbusto frontal en el spawn y salida con fundido | `revision` |
| [T-0121](tickets/pendientes/T-0121-step-up-pillado-y-rebote.md) | player | Step-up que se queda pillado/rebota en escalones de 16 px | `revision` |
| [T-0122](tickets/pendientes/T-0122-avanzar-lejos-x64-atraviesa-suelo.md) | player | Avanzar muy lejos a x64 atraviesa el suelo | `revision` |
| [T-0124](tickets/pendientes/T-0124-ux-y-hud-general.md) | ui | Pasada de UX/HUD y feedback | `revision` |
| [T-0125](tickets/pendientes/T-0125-flechas-y-fx-hojas.md) | world | Flechas y FX de hojas (no reproducible) | `revision` |
| [T-0123](tickets/pendientes/T-0123-biomas-por-temperatura.md) | world | Biomas por temperatura; evitar desierto junto a nieve | `revision` |
| [T-0126](tickets/pendientes/T-0126-noche-mas-oscura.md) | world | Noche más oscura sin tocar el HUD | `revision` |
| [T-0127](tickets/pendientes/T-0127-contador-metros-recorridos.md) | ui | Contador de metros arriba al centro | `revision` |
| [T-0128](tickets/pendientes/T-0128-enemigos-escalan-metros-dias-noche.md) | enemies | Enemigos escalan con metros, días y noche | `revision` |
| [T-0105](tickets/resueltos/T-0105-shop-screen-error-parseo.md) | ui | Error de parseo en `shop_screen.gd` que dejaba la tienda sin abrir | `resuelto` |
| [T-0078](tickets/resueltos/T-0078-tienda-stock-precios-y-ui.md) | mundo/UI | Tienda: puesto de mercader con stock de 3, precios derivados de stats y ventana de compra con F | `resuelto` |
| [T-0099](tickets/resueltos/T-0099-estructuras-detras-y-castillo-grande.md) | mundo | Estructuras de sprite detrás del jugador (`z_index` −1), tienda hundida y castillo a 8 tiles | `resuelto` |
| [T-0100](tickets/resueltos/T-0100-puertas-negras-y-contenido-mazmorra.md) | mundo | Puertas negras del castillo usadas con F (`enter`/`exit`) y cajas, monedas y arqueros por planta | `resuelto` |
| [T-0092](tickets/pendientes/T-0092-investigar-sprite-fusion.md) | docs | Investigar Sprite Fusion: export a Godot, MCP/API de pixel art, coste y claves | `abierto` |
| [T-0136](tickets/pendientes/T-0136-quemaduras-y-arco-periodico.md) | player / enemies | Quemaduras a 1 s, arco con lock-on, Códice con velocidad y flecha fiable (Jorge) | `revision` |
| [T-0135](tickets/pendientes/T-0135-debug-loadout-y-dummy.md) | debug | Botón de loadout T-0054 y muñeco inmortal para probar los objetos (Jorge) | `revision` |
| [T-0137](tickets/pendientes/T-0137-boss-derrotado-no-se-guarda.md) | mundo/guardado | La arena del boss no guarda que el mago esté muerto: al cargar revive y el portal se bloquea | `revision` |
| [T-0138](tickets/pendientes/T-0138-pickup-sprite-fusion.md) | fx / inventory | Efecto `pickup` de Sprite Fusion: imán al acercarse, arco al pecho, destellos y pop | `revision` |
| [T-0139](tickets/pendientes/T-0139-slash-jugador-sprite-fusion.md) | fx / player | `slash` de Sprite Fusion encuadrado en la hitbox de cada ataque del jugador | `revision` |
| [T-0140](tickets/pendientes/T-0140-debug-items-y-objetos-menos-imantados.md) | inventory / fx | Imán de objetos a 24 px y cheats de ítems detrás de Ajustes → Debug tools | `revision` |
| [T-0141](tickets/resueltos/T-0141-spawn-invisible-y-fundido.md) | world / player | El spawn cae invisible y aparece con el fundido tras aterrizar (descartado: lo sustituye T-0142) | `cerrado` |
| [T-0142](tickets/pendientes/T-0142-spawn-arbusto-tapa-y-salida-andando.md) | world / player | El arbusto tapa el spawn y el jugador sale andando solo a la derecha | `revision` |
| [T-0143](tickets/pendientes/T-0143-pase-grande-interfaz.md) | ui | Un tema único para HUD, inventario, menús, tienda, muerte, avisos y prompts | `revision` |
| [T-0151](tickets/pendientes/T-0151-stats-panel-izquierda.md) | player / ui | El panel de stats vuelve a la izquierda del HUD por defecto | `revision` |
| [T-0166](tickets/pendientes/T-0166-idioma-todos-los-textos.md) | ui / inventory | El español cubre todos los textos, incluidos nombres, descripciones y stats de los 58 objetos | `revision` |
| [T-0163](tickets/pendientes/T-0163-boss-fuego-desierto.md) | enemies / fx | *Wizard of the Embers*: boss de fuego del castillo de desierto (propuesta, espera repaso de Ruben) | `abierto` |
| [T-0164](tickets/pendientes/T-0164-boss-hielo-nieve.md) | enemies / fx | *Wizard of the Frost*: boss de hielo del castillo de nieve (propuesta, espera repaso de Ruben) | `abierto` |
| [T-0165](tickets/pendientes/T-0165-boss-vacio-cementerio.md) | enemies / fx | *Wizard of the Void*: boss de agujeros negros del castillo de cementerio (propuesta, espera repaso de Ruben) | `abierto` |
| [T-0144](tickets/pendientes/T-0144-curacion-vfx-sprite-fusion.md) | fx / player | Curación con el VFX `heal` de Sprite Fusion: charco, columnas, bandas y cruces | `revision` |
| [T-0146](tickets/pendientes/T-0146-niebla-cementerio.md) | world / fx | Niebla de ambiente en el cementerio: bancos bajos que siguen el suelo | `revision` |
| [T-0149](tickets/pendientes/T-0149-slash-por-ataque.md) | fx / player | El slash sube en el ataque 1, baja en el 2 y es una estocada en el 3, calcado del art | `revision` |
| `T-0077` | mundo | Enemigos exclusivos y loot table por estructura simple (previsto) | `abierto` |
| `T-0081` | enemigos | Boss, arena y loot exclusivo (previsto) | `abierto` |
| `T-0082` | docs | F5 en bloque y documentación (previsto) | `abierto` |
| `T-0083` | enemigos | Enemigos exclusivos de estructura y boss (Jorge; previsto) | `abierto` |
| `T-0084` | objetos | Objetos exclusivos/rotos de estructuras (Jorge; previsto) | `abierto` |
| `T-0085` | assets | Texturas de estructuras y sonidos (Jorge; previsto) | `abierto` |
| [T-0003](tickets/pendientes/T-0003-inventario-lleno-intercambio.md) | inventario | Intercambio/rechazo cuando la barra está llena (hoy el drop se queda en el suelo) | `abierto` |
| [T-0007](tickets/pendientes/T-0007-pulido-enemigos-nuevos.md) | enemigos | Balance, capas y muerte de los enemigos integrados | `abierto` |

## P2 — Deuda y limpieza

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0004](tickets/pendientes/T-0004-legado-raiz-y-docs-obsoletos.md) | repo | Borrar legado real (`player.tscn`, `orc.tscn`, `coin` de `game.tscn`) y corregir docs falsos | `abierto` |
| [T-0005](tickets/resueltos/T-0005-quitar-debug-numpad.md) | inventario | Retirar el debug del numpad cuando acabe la fase de pruebas | `resuelto` |
| [T-0006](tickets/resueltos/T-0006-converger-docs-enemigos.md) | docs | Converger los docs del compañero con `docs/enemies.md` (la rama se portó a mano en T-0019) | `resuelto` |

## P3 — Contenido

| Id | Sistema | Qué | Estado |
|---|---|---|---|
| [T-0008](tickets/pendientes/T-0008-mundo-biomas-y-densidad.md) | mundo | Biomas/zonas y densidad con 5 tipos de enemigo | `abierto` |

- **Coleccionables del arquero, esqueleto, fantasma y demonio**: implementados con sus
  tablas de drop en T-0054; falta F5 y decidir si la calidad final cambia.

## Resueltos — código en `main`, falta F5 y cierre

Nada de esta tabla sigue en juego: se cerrarán (y pasarán al `changelog.md`) cuando Rubén
haga el F5 en bloque de T-0082. Si uno falla ahí, vuelve a P1 con el motivo.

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
