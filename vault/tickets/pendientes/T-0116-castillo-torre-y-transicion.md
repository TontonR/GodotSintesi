# T-0116 · Castillo: torre apilada y transición de cámara entre puertas

| Campo | Valor |
|---|---|
| Estado | `en-curso` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-01 |
| Actualizado | 2026-12-01 |
| Relacionado | T-0095 · T-0102 · T-0109 |

## Petición

> Vale, quiero que hagas que el castillo como dije anteriormente, cada puerta en teoria spawnea
> en la misma x (X de puerta subida piso 1 = X de puerta aparición piso 2). Y todo estaba
> generado de golpe, la idea será hacer una transición de la camara que sube en el eje Y hasta
> la proxima puerta. El jugador caminara en bucle sin moverse mientra se hace transparente en
> medio de la puerta para desaparecer abajo y lo contrario arriba.

## Causa / contexto

- Hasta ahora `DungeonGenerator.start(seed, floor)` **reconstruía una sola sala en el sitio**:
  `_step_forward()` volvía a llamar a `start()` y `DungeonLayer` hacía negro → teletransporte →
  negro. No había nada encima que la cámara pudiera enseñar, así que no podía existir una
  transición vertical.
- Las dos puertas eran columnas fijas del mismo extremo en todas las plantas (`ENTRY_COLUMN` 4
  y `hall_width - EXIT_MARGIN` 59), así que la subida del piso N (x = 59) y la aparición del
  piso N+1 (x = 4) no coincidían nunca.
- Las puertas venían de `scenes/structures/dungeon.tscn` (`Exit`, `Leave`): una pareja para una
  sola sala.

## Hecho en la rama (WIP)

- `CastleLayout`: las puertas **alternan de extremo por paridad** de planta — par: entrada 4 y
  subida 59; impar: entrada 59 y subida 4. La subida del piso N y la aparición del piso N+1
  comparten columna, así que la torre sube recta sin deriva en X.
- `CastlePainter.paint(..., row_shift)` pinta cada sala desplazada en filas.
- `DungeonGenerator`: pinta **todas las plantas de golpe** (`FLOOR_ROWS = 22` filas = 704 px por
  planta), guarda `_layouts`, y crea en código las puertas de cada planta (`Entry` visual,
  `Exit` de subida y `Leave` al mundo) en un nodo `Doors`; `start()` deja la torre montada y
  `_step_forward()` solo cambia `_floor_index` y `spawn_point` (sin reconstruir).
  `dungeon.tscn` ya no lleva `Exit`/`Leave`: la escena queda con capas + `spawn_point`.
- `Player.door_transition`: congela física, colisiones e input, fija la cámara al cuerpo y deja
  el ciclo `run_right` en bucle (caminar en el sitio).
- `DungeonLayer._on_floor_changed`: tween de 25 % fundido → 50 % subida → 25 % fundido, con
  `_finish_door_transition()` devolviendo el cuerpo a la física. `_teleport()` limpia el estado.

## Pendiente (por aquí se sigue)

1. **La transición no arranca.** Probe con `game.tscn` + `_open_dungeon(12345, 0)`:
   `_step_forward()` cambia de planta y mueve `spawn_point`, pero el jugador no se mueve,
   `modulate.a` sigue 1 y `door_transition` sigue `false` a los 1 s. Pinta a que
   `_on_floor_changed` sale por `_player == null` o a que la señal no está conectada cuando se
   abre desde `_open_dungeon` en el probe: lo primero es imprimir `layer.get("_player")` y
   `floor_changed.is_connected(Callable(layer, "_on_floor_changed"))` (la pasada que lo hacía
   quedó cortada).
2. Rehacer el probe `tools/_probe_t0116.gd` (se borró) o probar en `scenes/structures/dungeon_test.tscn`.
3. Ajustar tiempos (1,4 s; ahora 0,9 s por defecto en `floor_transition_seconds`) y valorar el
   hueco morado de 6 filas entre el techo de una planta y los bloques de la siguiente.
4. Comprobar que entrar/salir al mundo, guardar dentro y `restore_from_save` siguen bien con la
   torre (el save es `{seed, floor}` + posición, que ahora es absoluta de la torre).
5. `docs/dungeon.md` (está describiendo las puertas viejas de la escena y el rebuild por planta),
   changelog y estado al cerrar. F5 con Ruben.

## Criterios de aceptación

- [x] La puerta de subida del piso N y la aparición del piso N+1 están en la misma X
      (probe seed 12345: 2/2 pares alineados).
- [x] Todas las plantas se pintan de golpe (seed 12345: 3 plantas, 1679 celdas en `Walls`).
- [ ] La cámara sube hasta la puerta siguiente; el jugador camina en el sitio, se desvanece y
      reaparece arriba.
- [ ] Entrar/salir del castillo, guardar y cargar siguen funcionando.
- [ ] `docs/dungeon.md`, changelog y estado actualizados; F5.

## Resultado

WIP del 2026-12-01. `--check-only` verde en los cinco scripts tocados y la torre verificada en
headless (3 plantas, 1679 celdas, 2/2 puertas alineadas, spawn de cada planta en la X de la
puerta de la anterior, `ground_y_at` coherente por planta). **La transición de cámara queda sin
arrancar** y el juego está roto en ese punto al subir de planta hasta que se arregle: la planta
cambia pero el jugador se queda abajo. No se toca nada más hasta retomarlo.
