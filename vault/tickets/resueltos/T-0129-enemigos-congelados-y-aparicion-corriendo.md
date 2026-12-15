# T-0129 · Enemigos congelados y aparición corriendo

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies, player |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0120, T-0128 |

## Problema

Ruben: todas las entidades se quedan quietas/congeladas, y la animación de
aparición del jugador debería ser la de correr en vez del fundido.

## Causa / contexto

- T-0128 (`8d4086d`) insertó `difficulty_for()` y `_spawn_difficulty()` en medio de
  `EnemyBase._ready()` (`scripts/enemies/enemy_base.gd`). El bloque que conecta
  `detection_area`, `attack_range`, `flee_area` y `projectile_spawn` quedó **detrás
  del `return` de `_spawn_difficulty()`**, es decir inalcanzable: ningún enemigo
  recibía `_player`, así que `_update_behavior()` salía por el `if not
  is_instance_valid(_player)` y se quedaban en idle. No era un problema de FPS ni de
  `time_scale`: el probe medía 11 enemigos con la misma X durante 600 frames.
- La aparición de T-0120 era un tween de `modulate:a` (1 s invisible + 2,5 s de
  fundido) con el ciclo de idle debajo.

## Plan

1. Devolver el bloque de señales a `_ready()`, antes de los helpers de dificultad.
2. `Player.spawn_run_animation`: `_update_animation()` fuerza `run_right` mientras
   esté activo, aunque el jugador esté en el aire o sin control.
3. `FallIntro` lo activa al empezar el intro y lo apaga en `_finish()`; la caída y la
   revelación se ven corriendo, sin fundido.

## Criterios de aceptación

- [x] Los enemigos vuelven a ver, perseguir y atacar al jugador.
- [x] Caída y revelación del spawn con `run_right`.
- [x] El control vuelve al terminar la revelación y la animación normal se reanuda.
- [x] `docs/player.md`, `docs/enemies.md`, changelog y estado actualizados.

## Resultado

Resuelto el 2026-12-03. Las señales vuelven a conectarse en `_ready()` y la
dificultad de T-0128 queda en sus propios métodos, después del `return`, sin código
inalcanzable. `spawn_run_animation` mantiene el ciclo de carrera durante el intro y
`_start_reveal()` ya no pone `modulate:a` a 0: el jugador aparece corriendo en el
sitio detrás del arbusto y el control vuelve tras `reveal_delay_seconds` +
`reveal_seconds`.

Probe `tools/spawn_intro_probe.gd`: `intro_run=PASS` (5 muestras en `run_right`) y
`enemies=PASS` (orc a 220 px cierra 112,5 px a 75 px/s). Antes del arreglo el mismo
probe daba 0 px de movimiento en 600 frames.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
