# T-0126 · La noche oscurece más el fondo

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `baja` |
| Dueño | `sin asignar` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0115 |

## Problema

Ruben: de noche el fondo se oscurece poco; quiere que se note más.

## Causa / contexto

- `scripts/world/day_night.gd`: la noche se aplica sin `CanvasModulate` ("sprites,
  tiles y el HUD no se oscurecen"): montañas con `mountain_night_tint`
  (`0.33, 0.36, 0.52`) y un velo negro de `night_veil_alpha = 0.1` sobre la pantalla.
- El cielo cambia con `night_color` (`0.043, 0.063, 0.165`), pero el suelo/tiles, el
  decor y los FX no se tiñen.
- `docs/fx.md`/`docs/world.md` describen el ciclo.

## Plan

1. Subir el oscurecido del fondo: o más alfa del velo (p. ej. 0.15–0.2) o un tinte de
   noche sobre decor/montañas además de las montañas actuales.
2. Mantener el HUD legible (no debe oscurecerse con el velo si hoy no lo hace).
3. Comparar captura día/noche en bosque, nieve y desierto; elegir el valor con Ruben.

## Criterios de aceptación

- [ ] De noche el fondo se ve claramente más oscuro que ahora sin perder legibilidad.
- [ ] El HUD y la UI mantienen el brillo actual.
- [ ] `docs/world.md`/`docs/fx.md` actualizados; changelog y estado al cerrar.

## Resultado

Resuelto el 2026-12-03. El velo nocturno pasa de `0.1` a `0.18` y su `CanvasLayer` baja de 11 a 9: sigue cubriendo mundo, decor, clima y filtro de bioma, pero queda **por debajo del HUD** (10), que conserva el brillo. El cielo y las montañas mantienen su tinte.

Probe `tools/progression_probe.gd`: `alpha=0.18`, `layer=9`, `days=1` tras simular un ciclo. Comparación visual día/noche pendiente (F5).

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
