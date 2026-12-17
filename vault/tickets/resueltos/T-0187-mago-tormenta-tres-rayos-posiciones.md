# T-0187 — Mago de tormenta: tres rayos en posiciones guardadas del jugador

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/rayo-dash-nube`
- **Fecha:** 2026-12-17
- **Relacionado:** T-0184 (rayo del cielo), T-0186 (nube persistente y dash)

## Objetivo

Ruben: los tres rayos del golpe del cielo no deben caer en el mismo sitio. El casteo
debe guardar la posición del jugador tres veces y tirar cada rayo en la posición
guardada:

- segundo 0.0: se mira la posición del jugador y se guarda (1)
- segundo 0.5: se mira y se guarda (2)
- segundo 1.0: se tira un rayo en la posición guardada (1) y se guarda la (3)
- segundo 1.5: se tira un rayo en la posición guardada (2)
- segundo 2.0: se tira un rayo en la posición guardada (3)

Cada punto guardado se marca con el aro de aviso desde que se guarda (1.0 s de aviso)
para poder salir de él.

## Cambios

- `scripts/enemies/electric_wizard.gd`:
  - `_spawn_strike()` ahora guarda la X del jugador (clamp a la sala y suelo) tres veces,
    con `strike_bolt_gap` 0.5 s entre guardados, creando un `LightningStrike` por punto.
    Con `strike_telegraph` 1.0 s (ambas fases) los rayos caen a 1.0, 1.5 y 2.0 s en las
    posiciones guardadas a 0.0, 0.5 y 1.0 s. `_spawn_strike_spot()` hace el guardado.
  - Fuera `_second_strike()`, los exports `strike_second_gap` y
    `strike_twice_in_phase_two` (el casteo ya es de tres rayos en ambas fases; la fase 2
    conserva la segunda papeleta de `CAST_STRIKE` en el pool). Nuevo export
    `strike_bolt_gap`; `strike_telegraph` y `strike_telegraph_phase_two` pasan de 0.2 s
    a 1.0 s. Constante `STRIKE_BOLTS` 3.
  - Cada guardado refresca `_warn_sky()` y cada `struck` llama a `flash_sky()`.
- `scripts/enemies/lightning_strike.gd`: el VFX del rayo pide un solo trazo
  (`strokes = 1`) y sin nube local (`with_clouds = false`); la nube persistente del jefe
  ya cubre toda la sala y cada rayo ya no superpone su nube opaca local.
- `scripts/fx/spritefusion_lightning.gd`: `play_strike(at, hit_delay, seed, strokes = 3,
  with_clouds = true)`; `_build_strike()` limita los trazos de la receta a `_strike_bolts`
  y la nube local se construye en `play_strike()` solo si `with_clouds` es true.
- Docs: `docs/enemies.md` y `docs/fx.md`.

## Resultado

- Tres rayos por casteo en tres posiciones distintas (las del jugador a 0.0, 0.5 y 1.0 s),
  con 1.0 s de aviso por aro y caídas a 1.0, 1.5 y 2.0 s.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
- Pendiente de F5 en un castillo de bosque rojo: confirmar cadencia de 0.5 s, aviso de
  1.0 s y aspecto de los tres rayos/nubes.

## Seguimiento (2026-12-17, misma rama)

- Petición de Ruben: adelantar medio segundo el guardado de cada posición y optimizar los
  efectos de relámpago, sobre todo la nube persistente, que bajaban el rendimiento.
- `electric_wizard.gd`: `_spawn_strike()` arranca en `_pick_cast()` al elegir
  `CAST_STRIKE` (0.5 s antes del fotograma de impacto); `_perform_attack()` deja ese caso
  como no-op. Desde el pick: guardados a 0.0, 0.5 y 1.0 s; rayos a 1.0, 1.5 y 2.0 s.
- `spritefusion_lightning.gd`:
  - Redibujado acotado: `_redraw_wait` limita `queue_redraw()` a 1/30 s (`REDRAW`); la
    nube en reposo a 0.1 s (`CLOUD_IDLE_REDRAW`), a 30 fps con aviso/destello/arcos y
    redibujado inmediato en `warn_sky()` / `flash_sky()`.
  - Nube: `_draw_storm_clouds()` sin Dictionary por puff, `_cloud_base_y(x)` sobre la
    geometría base y arcos por puff ~17 -> ~11 (rim trasero 4->3, rim 5->4, interior 2->1).
  - Partículas: estelas de plasma/chispa con `draw_line` en vez de `_line` píxel a píxel.
- Docs `docs/enemies.md` y `docs/fx.md` actualizadas. Sin F5.
