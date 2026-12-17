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

## Seguimiento 2026-12-16 (pulido de FX eléctricos)

Petición de Ruben: mejorar mucho la nube, los rayos en la posición del jugador con
0.2 s de aviso para esquivar, revisar todos los FX eléctricos (se veían más tiesos que
en la web), añadir `impact` a los impactos de los rayos y aumentar la ceguera (flash).

- `scripts/fx/spritefusion_lightning.gd`: reescritura cercana a la receta web: rayos con
  horquillas recursivas y trazo grueso de tres pasadas (halo, cuerpo, núcleo) + glow;
  partículas propias con gravedad, rozamiento, rebote en el suelo, estelas, humo y polvo;
  `impact` de 1.6 s (estrella de 7 rayos con pop de dos frames, anillo, esquirlas, puntos
  persistentes, arcos, plasma y humo); `chain` con saltos entre puntos del suelo, discos
  en los extremos, chispas, arcos y marcas quemadas; `crackle` con 2-3 arcos cortos a
  15 fps y pulsos de glow. `play_impact()` acepta `ground_y` opcional para el rebote.
- Nube del `strike`: escala corregida a la receta (`STRIKE_TOP` -204, antes -408 y fuera
  de cámara), centrada en el punto de impacto (±300 px, 30 puffs en 3 capas), con borde e
  infraarcos iluminados cerca de la columna, arcos internos y rayos cortos parpadeando
  dentro de la nube; techo sólido y glow suave.
- `scripts/enemies/lightning_strike.gd`: aviso de **0.2 s** en ambas fases; el rayo visual
  nace en `_ready()` junto al aro (antes nacía al golpear y caía un aviso tarde). El
  primer rayo cae con el cierre del aro y el daño.
- `scripts/enemies/electric_wizard.gd`: `strike_telegraph` y
  `strike_telegraph_phase_two` a 0.2 s; comentario de fase 2 al día.
- `scripts/enemies/chain_nodes.gd`: `play_impact(point, 0.9, 0.0)` para que las chispas
  reboten en el suelo.
- `scripts/fx.gd`: `damage_flash()` acepta `hold` y `fade`; el `strike` usa alfa 0.6·k,
  hold 0.06 s y fade 0.55 s (antes 0.16·k). `shock_screen()` sube a alfa 0.8, hold 0.3 s
  y fade 1.3 s (antes 0.55, 0.2 s y 1.0 s).
- Docs (`fx`, `enemies`) y vault al día. Sin F5.

### Segunda pasada 2026-12-16

- `scripts/enemies/chain_nodes.gd`: la cadena de arcos se lanza en `_ready()` con los
  aros, así que se ve saltar entre los puntos durante todo el aviso de 0.7 s (como las
  burbujas del charco de veneno); al cerrar el aro se relanza 0.45 s junto a los
  impactos y el daño. `_burst_spots()` solo crea los impactos.
- `scripts/fx/spritefusion_lightning.gd`: fuera el rectángulo plano de techo que cortaba
  la nube en vertical; ahora 4 capas de puffs redondos (20/26/34/30) en ±620 px con
  culling de los que quedan fuera de cámara (`_view_rect_local`), cubriendo toda la
  pantalla con bordes redondeados.

## Resultado

- El mago eléctrico usa los cuatro kinds de `lightning.ts` (strike, arc/chain, impact
  y crackle) más `charge` de `energy.ts`; ya no queda ningún rayo horizontal.
- El rayo del cielo apunta a la posición del jugador en el lanzamiento, la nube y el aro
  aparecen juntos y el impacto llega 0.2 s después, con `impact` en el suelo y flash
  frío reforzado; el shock al recibir un golpe también es más fuerte y largo.
- La cadena de puntos enseña sus arcos durante el aviso antes de hacer daño y la nube
  cubre todo el ancho sin cortarse.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
- Pendiente de F5 en un castillo de bosque rojo: aspecto de la nube centrada, del rayo
  triple con impactos, del flash frío y del aviso de 0.2 s a 1× y 2×.
