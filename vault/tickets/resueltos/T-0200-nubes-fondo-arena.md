# T-0200 - Nubes pasando de fondo en la arena del boss

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/nubes-fondo-arena` (mergeada en `fusion/test-ruben`)
- **Fecha:** 2026-12-18
- **Relacionado:** T-0168 (arena sin tejado), T-0152 (arena por bioma), T-0199 (usa T-0200 porque T-0199 ya estaba cogido en `feat/objeto-boss-electricidad`)

## Objetivo

Ruben: en las bossfights (cimas del castillo) que se vean las nubes pasar de fondo,
pero no las montañas, para dar la impresión de haber subido rápidamente.

## Cambios

- `scripts/structures/castle/arena_clouds.gd`: nuevo `ArenaClouds` (Node2D). Dibuja
  `assets/map/background/cloud.png` en 3 filas por encima del suelo de la arena con
  desplazamiento horizontal a la izquierda (24, 42 y 64 px/s) y opacidades 0.5, 0.75 y
  1.0; margen lateral de 640 px sobre los bordes de la sala y `SIDE_MARGIN`; solo se
  redibuja cuando la cámara ve el cielo de la arena.
- `scripts/structures/castle/dungeon_generator.gd`: `_update_arena_sky()` crea y
  configura `ArenaClouds` después de `ArenaSky` (z = -5, dibujado encima del color de
  cielo y debajo de `Back` z = -4).
- `docs/dungeon.md`: nota de `ArenaClouds` en la sección del cielo de la arena.

## Resultado

- En la arena (último piso del castillo) se ven nubes pasar de fondo sobre el color de
  cielo del bioma/día-noche; el parallax del mundo (montañas y bosques) sigue oculto.
- Sin F5 (no se ejecutó Godot). Pendiente: entrar en un castillo de cualquier bioma y
  ver las nubes desplazándose en el cielo de la arena, sin montañas.
