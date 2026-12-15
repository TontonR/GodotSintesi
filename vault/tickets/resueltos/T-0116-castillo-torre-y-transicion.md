# T-0116 · Castillo: torre apilada y transición de cámara entre puertas

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-01 |
| Actualizado | 2026-12-12 |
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
- `DungeonGenerator`: pinta **todas las plantas de golpe** (`FLOOR_ROWS = 16` filas = 512 px por
  planta), guarda `_layouts`, y crea en código las puertas de cada planta (`Entry` visual,
  `Exit` de subida y `Leave` al mundo) en un nodo `Doors`; `start()` deja la torre montada y
  `_step_forward()` solo cambia `_floor_index` y `spawn_point` (sin reconstruir).
  `dungeon.tscn` ya no lleva `Exit`/`Leave`: la escena queda con capas + `spawn_point`.
- `Player.door_transition`: congela física, colisiones e input, fija la cámara al cuerpo y deja
  el ciclo `run_right` en bucle (caminar en el sitio).
- `DungeonLayer._on_floor_changed`: tween de 25 % fundido → 50 % subida → 25 % fundido, con
  `_finish_door_transition()` devolviendo el cuerpo a la física. `_teleport()` limpia el estado.

## Cómo se cerró (2026-12-02)

1. **La transición funciona.** El "no arranca" del WIP era un artefacto del probe: `start()`
   bloquea F 0,35 s (`INTERACT_LOCK_SECONDS`) y abrir el castillo durante la caída inicial deja a
   `FallIntro` reescribiendo la Y del jugador cada frame. Con el intro terminado y el bloqueo
   vencido, el probe del juego completo da `door_transition = true`, `modulate.a` 1 → 0 → 1, el
   jugador aparece en el `spawn_point` de la planta nueva y la cámara sube con él.
2. **Sin hueco morado**: `FLOOR_ROWS` pasa de `HALL_HEIGHT` (22) a la altura pintada del hall
   (`BOTTOM_ROW - TOP_ROW + 1` = 16 filas): la base de una planta queda pegada al techo de la de
   abajo en vez de dejar 6 filas de vacío que la cámara cruzaba.
3. **Probe completo** (seed 12345, `game.tscn`): entrar → subir 0→1→2 (X alterna 144/1904, cámara
   y jugador a la altura del spawn) → salir al mundo (chunks repintados en el punto de vuelta) →
   entrar → subir a la planta 1 → `save_state()` → salir → `restore_from_save()` → planta 1 y
   misma posición. Todo verde.
4. Sin F5: los tiempos se dejan en 0,9 s (fundido 0,225 + subida 0,45 + fundido 0,225), que con
   512 px de recorrido se ve bien en el probe; si en vivo se siente rápido, subir
   `floor_transition_seconds`.

## Criterios de aceptación

- [x] La puerta de subida del piso N y la aparición del piso N+1 están en la misma X
      (probe seed 12345: 2/2 pares alineados).
- [x] Todas las plantas se pintan de golpe (seed 12345: 3 plantas, 1679 celdas en `Walls`).
- [x] La cámara sube hasta la puerta siguiente; el jugador camina en el sitio, se desvanece y
      reaparece arriba.
- [x] Entrar/salir del castillo, guardar y cargar siguen funcionando.
- [x] `docs/dungeon.md`, changelog y estado actualizados; falta F5 con Ruben.

## Resultado

Terminado el 2026-12-02 sobre el WIP. `FLOOR_ROWS` = 16 filas (512 px, sin hueco morado), puertas
alternando extremos, torre pintada de una vez y transición de cámara con fundido del jugador.
Probe del juego completo: subir 2 plantas, salir, volver a entrar, guardar en la planta 1 y
restaurar en la misma posición. `docs/dungeon.md` reescrito para la torre; F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
