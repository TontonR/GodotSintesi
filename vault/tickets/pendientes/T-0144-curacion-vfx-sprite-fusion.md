# T-0144 · Curación con el VFX de Sprite Fusion (`heal`)

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | world (fx) |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0103, T-0124 |

## Problema

Ruben: curarse debe parecerse a <https://www.spritefusion.com/pixel-art-vfx/heal>.

Hoy `fx.heal()` (`scripts/fx.gd:141`) es solo un `_burst` de 12 chispas verdes más el
número `+N`: no se lee como curación.

## Causa / contexto

- `FX` ya tiene la infraestructura de VFX de Sprite Fusion (`spritefusion_blood.gd`, el
  manto de arena/nieve de `spritefusion_ambient.gd`) y `scripts/fx.gd` es el punto de
  entrada único (`fx.heal(pos, amount)`) que usan consumibles y pasivas.
- El efecto de referencia: chispas/partículas verticales verdes y blancas que suben desde
  los pies con destellos y pequeños corazones/cruces, sensación de "subida" y brillo
  suave; sin depender de texturas externas, se puede portar a nodos propios como el
  resto.
- Requisito del proyecto: sin dependencias nuevas, dibujado por píxeles o partículas, y
  que funcione en todos los biomas y a 768×432.

## Plan

1. Mirar la receta de la referencia y anotar capas: base de luz, chispas que suben,
   destellos y número `+N`.
2. Implementar un nodo world-space (mismo patrón que `spritefusion_blood.gd`/
   `spritefusion_ambient.gd`) y llamarlo desde `fx.heal()`, respetando
   `enhanced_physics`/ajustes de calidad si toca.
3. Mantener el `+N` y el color de curación actuales para no romper el feedback numérico.
4. Probar con poción, curación por pasiva y curación al recoger ítem; comprobar que no se
   acumulan nodos ni se dispara en bucle.

## Criterios de aceptación

- [ ] Al curarse se ve un efecto claro de curación, similar a la referencia, a 1× y a 2×.
- [ ] No hay dependencias nuevas ni texturas externas obligatorias.
- [ ] Se puede desactivar con los ajustes de VFX/calidad como el resto de FX.
- [ ] `docs/fx.md` actualizado; changelog y estado al cerrar.

## Resultado

Pendiente.
