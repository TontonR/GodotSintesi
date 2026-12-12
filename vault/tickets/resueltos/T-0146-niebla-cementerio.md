# T-0146 · Niebla de ambiente en el cementerio

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0119, T-0093, T-0143 |

## Problema

Ruben: el cementerio debe tener niebla de ambiente como
<https://www.spritefusion.com/pixel-art-vfx/fog>.

## Causa / contexto

- El cementerio (`resources/world/biomes/cementerio.tres`, T-0119) usa hoy
  `ambient = "leaves"` con hojas moradas; no hay ninguna capa de niebla.
- Los FX de ambiente viven en `scripts/world/biome_particles.gd`, que crea un
  `SpriteFusionAmbient` por tipo (`leaves`, `snow`, `sand`) y copia la transformada de la
  cámara cada frame: las partículas son world-space y se reciclan sobre el rect visible.
  El bioma se consulta con `ambient_amount_at_world_x()`/`ambient_share_at_world_x()`, así
  que la transición ya está resuelta si la niebla se declara como un `ambient` más.
- La referencia: bancos de niebla bajos que se desplazan, semitransparentes, con bordes
  suaves y tono frío; sin texturas externas obligatorias (se puede generar por píxeles
  como el manto de nieve/arena).
- Decisión abierta: ¿la niebla sustituye las hojas del cementerio o convive con ellas?
  (Propuesta: convivir, con densidad baja para no tapar el combate.)

## Plan

1. Añadir un efecto `fog` (nuevo valor de `effect` en `SpriteFusionAmbient` o clase
   propia) con capas a varias alturas del suelo, deriva lateral lenta y alpha bajo.
2. Registrarlo en `BiomeParticles` como emisor más y dar al cementerio su propio
   `ambient`/densidad sin quitar las hojas si se decide que conviven.
3. Respetar el recorte por bioma (`ambient_share_at_world_x`) para que la niebla no
   invada el bosque vecino, y ocultarla dentro del dungeon como el resto.
4. Mantener el coste acotado (pool fijo, reciclado, sin nodos por partícula en cada
   frame) y que se apague con los ajustes de calidad/VFX.
5. Capturas de día y de noche (T-0126) para elegir densidad y contraste.

## Criterios de aceptación

- [x] El cementerio muestra niebla clara y reconocible, a 1× y a 2×.
- [x] La niebla no tapa al jugador, enemigos ni HUD y no se ve fuera del bioma.
- [x] Coste estable (sin nodos nuevos por frame) y desactivable por calidad/VFX.
- [x] `docs/fx.md`/`docs/biomes.md` actualizados; changelog y estado al cerrar.

## Resultado

`SpriteFusionFog` (`scripts/world/spritefusion_fog.gd`) añade bancos bajos de niebla al
cementerio: una textura 300×44 generada una vez con Perlin de dos octavas (densa abajo,
irregular arriba y difuminada en los extremos) dibujada por un pool fijo de 9 sprites. Los
bancos siguen el suelo (el más bajo de tres muestras de `ground_y_at()`), derivan a 3–8
px/s y se reciclan alrededor de la cámara con un módulo, sin crear nodos.

No es un `ambient`: el bioma estrena `fog_density` (cementerio 0.55) y
`WorldGenerator.fog_density_at_world_x()` lo mezcla en la misma ventana que el clima, así
que se apaga en la transición y no invade el bosque vecino; en la mazmorra la capa ya se
oculta. Las hojas moradas siguen. La niebla es translúcida y baja (no tapa al jugador ni el
HUD) y la calidad gráfica la reduce; en calidad baja desaparece.

Verificado con `tools/fog_probe.gd` (cementerio 0.52, pradera 0.00, 9 bancos) y
`tools/fog_shot.gd` a 1× y 2×. La primera pasada era invisible por resolver el mundo
antes de que existiera; después los bancos se veían como cajas y se cambiaron a parches
con extremos difuminados. Falta el F5 de Ruben.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
