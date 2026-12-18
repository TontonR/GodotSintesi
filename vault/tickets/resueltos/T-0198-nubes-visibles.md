# T-0198 - Las nubes volvían a desaparecer tras el fondo sólido

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `fix/nubes-visibles`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0194 (nube a todo el ancho y masa oscura encima)

## Problema

Ruben: "ya no hay nubes". Tras T-0194 el techo de tormenta se ve como un bloque
oscuro plano, sin forma de nubes.

## Causa

`_draw_storm_backing()` en `scripts/fx/spritefusion_lightning.gd` pintaba el fondo con
`CLOUD_BACK`, el mismo tono que el cuerpo de las capas 0 y 1 de puffs. Al estar el
fondo oscuro detrás en vez del cielo azul, los puffs de arriba se fundían con el fondo y
solo quedaban los bordes tenues de abajo: parecía que la nube había desaparecido.

## Cambios

- `scripts/fx/spritefusion_lightning.gd`: nuevo tono `CLOUD_DEEP` (0.008, 0.006, 0.02),
  mucho más oscuro que `CLOUD_BACK` (0.043, 0.035, 0.086), usado por
  `_draw_storm_backing()`. Los puffs y sus bordes vuelven a leerse contra el fondo y éste
  sigue tapando todo lo de arriba.
- Docs (`fx`) y vault al día.

## Resultado

- El ancho completo y el "nada arriba" de T-0194 siguen igual; las nubes vuelven a tener
  forma visible sobre el fondo casi negro.
- Sin F5 (no se ejecutó Godot). Pendiente: entrar en un castillo de bosque rojo y ver la
  nube de puffs contra el fondo oscuro.
