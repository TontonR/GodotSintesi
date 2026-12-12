# T-0133 · Bugs de movimiento, arena y pase visual de HUD

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` + `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | player, enemies, fx, ui |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0118, T-0121, T-0122, T-0129 |

## Problema

Ruben: al acelerar mucho (debug x16–x64) el jugador casi no se mueve; el
auto-step-up vuelve a fallar por 7000 m; los enemigos se atascan a veces; los
granos de arena vuelven a salir sin control; y el HUD necesita un pase visual.

## Causa / contexto

- **Velocidad alta**: T-0122 limitaba la velocidad a 16 px por frame cuando el
  frame duraba más de 1/30 s. A x64 eso son 960 px/s en vez de ~8.300: el jugador
  parece congelado.
- **Step-up del jugador**: con el collider de 5 px de ancho, una subida de 15 px
  para un escalón de 16 pasaba `test_move` (el cuerpo queda 1 px dentro y se reporta
  como "recuperación"), así que el jugador subía medio píxel, caía y repetía. Probe:
  3 de 10 tramos atascados entre 112.000 y 115.240 px.
- **Enemigos**: `_try_step_up()` subía 17 px a ciegas, sin comprobar solape ni apoyo.
- **Arena**: `_update_snow_prints()` añadía una marca por huella y por intervalo aunque
  la columna ya estuviera cubierta; el historial de 192 marcas expulsaba marcas vivas,
  esas columnas volvían a contar como intactas y soltaban granos sin parar con
  cualquier enemigo cerca (se veía poco antes porque los enemigos estaban congelados,
  T-0129).
- **HUD**: el panel de stats (Damage/Speed/Luck) se dibujaba siempre encima del mundo,
  las barras no tenían marco y los contadores de monedas/metros flotaban sin fondo.

## Plan

1. `_move_and_slide_substepped()`: partir el frame en llamadas de 16 px como máximo.
2. Validar el lift del step-up con `intersect_shape` (jugador y enemigos).
3. Una sola marca viva por columna en el FX de arena.
4. HUD: paneles oscuros para metros y monedas, barras con marco y filo superior,
   contador de monedas dorado, panel de stats apagado por defecto, HUD visible en la
   revelación del spawn y revelación más corta (0,4 + 1,4 s).

## Criterios de aceptación

- [x] A x32 el jugador recorre `move_speed × time_scale` y no atraviesa el suelo.
- [x] El escalón de 16 px sube a x8 y a 1x; sin atascos entre 112.000 y 115.240 px.
- [x] Un orco sube un escalón de 16 px en el probe sintético.
- [x] La arena no genera granos en columnas ya comprimidas.
- [x] HUD legible sobre cualquier bioma y sin el panel de stats por defecto.

## Resultado

Resuelto el 2026-12-03.

- `scripts/player.gd`: `_move_and_slide_substepped()` (hasta 64 subpasos de 16 px) en
  el movimiento normal y en la caída del intro; `_shape_overlaps_solid()` valida el
  lift del step-up con `intersect_shape`; `spawn_run_animation`; `show_stats_panel`
  apagado por defecto.
- `scripts/enemies/enemy_base.gd`: step assist con escaneo del primer contacto, lift
  validado por forma y apoyo a 2 px.
- `scripts/world/spritefusion_ambient.gd`: una marca viva por columna.
- `scripts/world/fall_intro.gd`: revelación 0,4 + 1,4 s y HUD visible desde el
  aterrizaje.
- `scenes/game.tscn`: `CoinsPanel`, `MetersPanel`, barras con marco 2 px y filo claro,
  monedas doradas, página de pasivas con fondo.

Probes: `tools/speed_probe.gd` (x32 ratio 1,00), `tools/player_physics_probe.gd`
(escalón 16 px a frame largo + 600 frames a x64 desde 10M), `tools/step_up_probe.gd`
(0 atascos de 10), `tools/enemy_step_probe.gd` (orco sube y llega) y
`tools/spawn_intro_probe.gd` (intro en `run_right`, orco persigue 112,5 px).
Capturas del HUD con `tools/hud_shot.gd` (`xvfb-run`). F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
