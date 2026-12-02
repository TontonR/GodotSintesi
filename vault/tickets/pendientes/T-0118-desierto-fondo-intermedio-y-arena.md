# T-0118 · Desierto: fondo intermedio y arena con la forma de la nieve

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-02 |
| Actualizado | 2026-12-02 |
| Relacionado | T-0115 |

## Problema

Feedback de Ruben sobre T-0115:

1. El fondo del desierto es demasiado amarillo y monótono; quiere un punto medio entre el
   anterior (seco) y el actual (arenoso).
2. El FX de arena cambió de forma al añadir huecos, granos oscuros y motas sueltas. Lo que pedía
   era la receta de la nieve (la forma) con píxeles de distintos colores de arena, no una franja
   rara.

## Causa / contexto

- T-0115 (segunda pasada) midió los tintes del arte y los llevó a arena brillante:
  `forest_color (1.45, 1.18, 0.72)`, `rock_color (1.35, 1.12, 0.78)`,
  `vegetation_color (0.95, 0.72, 0.44)`. Con el filtro de pantalla, el conjunto queda amarillo.
- `_draw_sand()` no reutilizaba el manto de nieve: dibujaba 1–3 px con huecos por hash, granos y
  motas, así que la silueta era distinta y se leía como manchas.

## Plan

1. Tintes del desierto = media entre los de antes de T-0115 y los medidos:
   `forest_color (1.085, 0.89, 0.55)`, `rock_color (1.145, 0.94, 0.62)`,
   `vegetation_color (0.835, 0.66, 0.41)`.
2. Borrar `_draw_sand()`/`_draw_sand_grains()` y dibujar la arena con el mismo bucle que la
   nieve (`_draw()`, 3–7 px de ruido, corte en los escalones). Solo cambia la paleta y el color
   del cuerpo de cada píxel (`SAND_BODY`: tres dorados de los tiles); sin huellas.

## Criterios de aceptación

- [x] El fondo ya no es arena brillante: tintes intermedios, montañas y pinos menos amarillos.
- [x] La arena conserva la silueta de la nieve y varía el dorado por píxel, sin huecos ni motas.
- [x] `docs/biomes.md` y `docs/fx.md` actualizados; changelog y estado al cerrar.
- [ ] F5 con Ruben.

## Resultado

Hecho el 2026-12-02. `resources/world/biomes/desierto.tres` con los tres tintes intermedios y
`SpriteFusionAmbient._draw()` unificado: la rama `sand` usa el mismo manto que la nieve con
`SAND_TONES`/`SAND_BODY` y sin compresión del jugador. `_draw_sand*()` eliminados. Verificado con
`--check-only` y una captura real (`xvfb-run` + OpenGL) del desierto. F5 pendiente.
