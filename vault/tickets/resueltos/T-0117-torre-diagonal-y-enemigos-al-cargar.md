# T-0117 · Torre diagonal, menos puertas y enemigos al cargar el piso

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-02 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0116 · T-0100 |

## Problema

1. Los pisos impares se generan con las puertas al revés: la entrada queda a la derecha y la
   subida a la izquierda, así que el hall se juega de derecha a izquierda aunque todo el juego
   va hacia la derecha.
2. El castillo deja ver la planta de arriba desde abajo y las plantas quedan pegadas.
3. La puerta de salir al mundo existe en todas las plantas, y la planta 0 tiene una puerta
   negra (`Entry`) delante del spawn que no hace nada.
4. Los arcos de todas las plantas se crean al abrir el castillo, no cuando se carga su piso.

## Causa / contexto

- `CastleLayout.build()` ponía `spawn_cell`/`exit_cell` según la paridad (`floor % 2`) para que la
  torre subiera recta sin desplazamiento en X. Consecuencia: plantas pares al derecho e impares
  al revés.
- `FLOOR_ROWS = 16` (altura pintada) dejaba la base de una planta encima del techo de la
  anterior.
- `_build_doors()` creaba `Entry` en todas las plantas y `Leave` en todas.
- `_spawn_floor_contents()` creaba los arcos de toda la torre en `start()`.

## Plan

1. Opción elegida por el usuario: **pisos en diagonal**. Todas las plantas se generan igual
   (spawn a la izquierda, subida a la derecha) y cada planta se desplaza en X
   `floor * (exit_x - spawn_x)` al pintar, en las puertas y en el contenido. La subida del piso N
   cae en la X del spawn del N+1.
2. `FLOOR_ROWS = HALL_HEIGHT + 12` (34 filas, 1088 px): 12 filas de hueco para que la cámara no
   vea nunca la planta de arriba.
3. `Leave` solo en la planta 0; `Entry` solo en las plantas 1+.
4. `_spawn_floor_archers(floor)` al cargar el piso (en `start()` el actual y en `_step_forward()`
   al empezar la subida), con `_archers_spawned` para no duplicar tras recargar.

## Criterios de aceptación

- [x] Todas las plantas van de izquierda a derecha y la subida del piso N cae en la X del spawn
      del N+1 (probe seed 12345: 3 plantas, spawn 144 → 1904 → 3664).
- [x] Separación vertical de 34 filas (1088 px) entre plantas; no se ve la de arriba.
- [x] `Leave` solo en la planta 0 y `Entry` solo en las plantas 1+.
- [x] Los arcos de un piso aparecen al cargarlo (probe: 3 arcos por piso cargado, no 9 al abrir).
- [x] Guardar/cargar y salir del castillo siguen funcionando.
- [x] `docs/dungeon.md`, changelog y estado actualizados; F5 con Ruben.

## Resultado

Terminado el 2026-12-02. `CastleLayout` ya no usa la paridad: spawn 4 / subida 59 en todas las
plantas y `CastlePainter.paint()` acepta `col_shift`; `DungeonGenerator` desplaza cada planta
`floor * 55` tiles a la derecha al pintar, en puertas, spawn, contenido y `ground_y_at()`.
`FLOOR_ROWS` = 34 filas. `Leave` solo en la planta 0, `Entry` solo en 1+, y los arcos se crean
con `_spawn_floor_archers()` al cargar cada piso. Probe del juego completo (seed 12345): subir
0→1→2 con spawn y cámara en la X/Z correctas. F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
