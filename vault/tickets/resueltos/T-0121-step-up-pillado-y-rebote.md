# T-0121 · Step-up automático: se queda pillado o rebota en escalones de 16 px

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | player |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0115, T-0118 (contexto), T-0122 |

## Problema

Ruben: al ir hacia delante en línea recta, algunas veces el jugador se queda pillado
justo cuando el step-up automático intenta subir ciertos bloques. "Que no pare nunca."
Se ve sobre todo probando con `Engine.time_scale` x64 y KP5 (inmortalidad), es decir,
con `delta` de física ≈ 1,067 s por frame (60 * 64).

## Causa / contexto

`scripts/player.gd:221` `_try_step_up()`:

- Busca el primer contacto horizontal (`forward_distance`) y luego la subida mínima en
  pasos de 1 px (`lift`) que deje el cuerpo sin colisión horizontal, con headroom y con
  apoyo debajo del destino.
- El apoyo se comprueba con `test_move(destination, Vector2.DOWN * 2.0, null, 0.0)`.
  Ese test también devuelve `true` cuando el cuerpo **queda solapado** con el escalón
  (el suelo está *por encima* del pie), no solo cuando hay suelo justo debajo. Por eso
  acepta subidas 1 px cortas (p. ej. `lift = 15` para un escalón de 16).
- Con la subida corta el cuerpo queda 1 px dentro del escalón: en el frame siguiente
  `move_and_slide` no puede cruzar y el jugador se queda parado. Con `delta` grande
  además el ciclo se repite (sube 15, cae, vuelve a subir) y se ve el "rebote".

Reproducciones observadas (sonda `extends SceneTree`, `game.tscn`, KP5, D pulsada,
`Engine.time_scale = 64`, seed forzado `map.world_seed = 12345`):

- Mundo aleatorio, x ≈ 32856: escalón de 16 px (`ground 848 -> 832` en 4 px), el
  jugador se queda parado para siempre. El bucle de subida replica:
  `sup = false` en lift 1–14, `sup = true` en 15–17 → elige 15 y no cruza.
- Seed 12345, x = 21015: se queda parado, pero ahí hay un techo real
  (`Structure_1_front` en el `intersect_shape`), así que **ese** parón es geometría
  legítima (no se puede subir a un escalón que tiene techo encima). No confundir con
  el bug.

Zonas planas con muro de 32/48 px: pararse es correcto (`step_height = 16`).

## Plan

1. Cambiar la comprobación de apoyo para rechazar candidatos en los que el cuerpo
   quede solapado: usar `test_move(..., recovery_as_collision = true)` en los tres
   tests (`blocked`, `ceil/dceil`, `support`) o comparar la altura real del suelo
   bajo el destino con el pie del cuerpo (raycast) y exigir `suelo <= pie + 1`.
2. Si el bucle elige una subida que deja el cuerpo por debajo del suelo, seguir
   probando lifts mayores (no quedarse con el mínimo).
3. Probar con seed 12345 + `x64` caminando en recta: no debe haber parones en
   escalones ≤ `step_height` y no debe haber rebote vertical.
4. Repetir la prueba a 1M/10M px (ver T-0122, van juntos).

## Criterios de aceptación

- [ ] Caminando en recta a x64 no se queda parado en escalones de 16 px (ni 8).
- [ ] No se ve el rebote de subir/caer repetido al pie del escalón.
- [ ] Se sigue parando correctamente en muros > `step_height` y bajo techos.
- [ ] `docs/player.md` actualizado; entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Resuelto el 2026-12-03. Los tres probes de `_try_step_up()` (horizontal, headroom y apoyo) usan `recovery_as_collision = true`, así que un lift de 15 px para un escalón de 16 se rechaza al solapar el cuerpo en vez de aceptarse por el test de apoyo. El lookahead se limita a `MAX_MOVE_PX_PER_FRAME` (16 px) para seguir viendo el primer escalón cuando el frame es enorme.

Probe headless `tools/player_physics_probe.gd`: escalón sintético de 16 px, x64, D mantenida → sube (min_y -43.27 frente a reposo -27.25) y PASS. F5 visual pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
