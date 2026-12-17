# T-0186 — Mago de tormenta: dash y nube de tormenta en todo el cielo

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/rayo-dash-nube`
- **Fecha:** 2026-12-17
- **Relacionado:** T-0184 (mago eléctrico), T-0172 (FX de bosses), T-0185

## Objetivo

Petición de Ruben: añadir el dash del recipe `movement` de Sprite Fusion
(`https://www.spritefusion.com/pixel-art-vfx/movement`) al boss de rayo, hacer que la
nube de tormenta ocupe todo el mapa en el cielo y se vea siempre, y que la nube se
ilumine como aviso cuando el jefe va a lanzar un rayo del cielo.

## Cambios

- `assets/vfx/spritefusion/movement.ts`: receta MIT descargada y archivada; fila
  Movement (página y ZIP) en `assets/vfx/spritefusion/README.md`. Portado solo `dash`
  (`blink` queda sin usar).
- `scripts/fx/spritefusion_movement.gd` (`SpriteFusionMovement`, nuevo):
  `play_dash(from_x, to_x, ground_y, seconds)`. Traza en píxeles de mundo (`PX` 2,
  `top_level` para no heredar el ×2 del jefe): espera 0.12 s (`D0`), desliza con la curva
  `1 - (1-u)^1.6`, fantasmas de la silueta 12×30 de la receta (cada 44 px, 0.4 s),
  4 líneas de fricción cada 1/30 s (0.2 s), polvo y humo al salir y al frenar, chispas
  de derrape, marca en el suelo, elipse + aro de salida (D0..D0+0.08 s) y glow azul de
  movimiento; sacudida suave al parar. Se libera 1.2 s después del final y respeta el
  toggle **Lightning effects**.
- `scripts/enemies/electric_wizard.gd`:
  - `CAST_DASH` (9) en el pool de casts (no repite seguido) con exports
    `dash_damage` 12, `dash_distance` 400 y `dash_time` 0.2 en `@export_group("Dash")`.
  - Al elegir `CAST_DASH` (`_lock_dash`) fija la línea hacia el jugador (o al revés si la
    pared deja menos de 64 px), mira hacia ella y aplica el tinte cian `DASH_TELL`
    durante el wind-up de 0.4 s.
  - En `_spawn_dash()` arranca el deslizamiento y el VFX `SpriteFusionMovement`; el
    override de `_physics_process` mueve el cuerpo con la misma curva, con clamp a la
    sala, y daña **12 una vez** si `hurt_rect()` cruza al jugador (`take_damage_from`,
    knockback 0). Al terminar vuelve al tinte blanco.
  - Nube persistente: `_ensure_sky_cloud()` crea en `_ready()` un
    `SpriteFusionLightning.play_storm_sky()` bajo el padre de la arena, centrado en la
    sala y apoyado en el suelo, con el ancho de la sala (bounds de
    `DungeonGenerator.clamp_x_to_hall`) + 80 px de margen; se libera en `_on_death()`.
  - `_warn_sky()` se llama al elegir `CAST_STRIKE` (inicio del wind-up, sumando wind-up
    + aviso) y de nuevo en cada `_spawn_strike()`; la señal `struck` del
    `LightningStrike` llama a `flash_sky(x)` para destellar la nube al caer el rayo.
- `scripts/fx/spritefusion_lightning.gd`:
  - `Mode.CLOUD` + `play_storm_sky(half_width)`, `warn_sky(world_x, seconds)` y
    `flash_sky(world_x)`; `_build_clouds(half_span)` y `_build_cloud_layer(n)` escalan
    las 4 capas de puffs con el ancho (misma densidad, base mínima 620 px).
  - `_draw_storm_cloud()` dibuja siempre la nube, hace pulsar todo el cuerpo hacia el
    violeta del rayo con `warn_sky` y lo destella con `flash_sky`; el foco de luz
    (`_light_cx`, `_light_reach`, `_light_base`) ilumina los bordes/arcos internos en
    toda la nube con más intensidad cerca del objetivo y genera arcos internos allí.
  - `play_strike()` conserva su nube local superpuesta; el resto de modos no cambia.
- Docs: `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y
  `assets/vfx/spritefusion/README.md`.

## Resultado

- El boss de rayo tiene dash esquivable (salir de la línea o saltarlo) y su nube de
  tormenta cubre toda la sala durante todo el combate, avisando con luz antes de cada
  rayo del cielo y destellando al caer.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
- **Seguimiento 2026-12-17 (T-0187)**: el `play_strike()` de cada rayo ya no lleva
  nube local superpuesta (`with_clouds = false` desde `LightningStrike`) ni triple
  trazo (`strokes = 1`): la nube persistente es la única nube y cada rayo cae en su
  propia posición guardada.
- Pendiente de F5 en un castillo de bosque rojo: ajustar brillo/velocidad del dash y de
  la nube, y confirmar que la nube ancha no pesa en el combate.
