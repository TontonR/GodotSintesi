# T-0184 — Mago eléctrico: relámpago del cielo y fuera el rayo horizontal

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/mago-electrico-relampago`
- **Fecha:** 2026-12-16
- **Relacionado:** T-0161 (Wizard of the Storm), T-0172 (FX de bosses), T-0150

## Objetivo

Ruben: completar el mago eléctrico con todos los efectos de Sprite Fusion. Faltaba el
relámpago (`lightning.ts`, kind `strike`) y sobraba el rayo ondulado horizontal
(`energy.beam`, `electric_beam.gd`), que se borra.

## Cambios

- `scripts/fx/spritefusion_lightning.gd`: nuevo `Mode.STRIKE` y
  `play_strike(at, hit_delay = 0.62, seed = 0)`. Dibuja el techo de nubes de tormenta
  (24 nubes, cuerpo oscuro, borde e infrailuminación a 120 px de la columna), el líder
  que baja 0.42 s antes del primer rayo, tres rayos desde `suelo - 408 px` (tronco con
  horquillas, parpadeo de la receta, siguientes a +0.4 s y +0.74 s), chispas y humo en
  el suelo, óvalo quemado que se enfría a hollín en 2.2 s y arcos reptantes. El primer
  rayo cae en `hit_delay`, el mismo instante en que cierra el aro de aviso. Respeta el
  toggle **Lightning effects** y sacude la cámara con un flash frío vía `fx`.
- `scripts/fx/spritefusion_energy.gd`: fuera el modo `beam`, `play_beam()` y
  `_draw_beam()`; queda solo `charge`.
- `scripts/enemies/lightning_strike.gd` (`LightningStrike`, nuevo): aro de aviso con
  chispas que suben (0.7 s, 0.6 s en fase 2), daño 14 una vez si los pies del jugador
  están en el radio de 22 px (+4 de tolerancia, con `take_damage_from`), señal
  `struck` y lanzamiento del nodo `SpriteFusionLightning.play_strike()`.
- `scripts/enemies/electric_wizard.gd`: `CAST_STRIKE` sustituye a `CAST_BEAM`;
  exports `strike_damage` 14, `strike_telegraph` 0.7/0.6, `strike_radius` 22,
  `strike_second_gap` 0.9 y `strike_twice_in_phase_two`; `_spawn_strike()` /
  `_second_strike()` en lugar de `_spawn_beam()` / `_second_beam()`.
- Borrado `scripts/enemies/electric_beam.gd` y su `.uid`.
- Docs: `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y
  `assets/vfx/spritefusion/README.md`.

## Resultado

- El mago eléctrico usa los cuatro kinds de `lightning.ts` (strike, arc/chain, impact
  y crackle) más `charge` de `energy.ts`; ya no queda ningún rayo horizontal.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
- Pendiente de F5 en un castillo de bosque rojo: aspecto del cielo de nubes, del rayo
  triple, de la marca quemada y del aro de aviso a 1× y 2×.
