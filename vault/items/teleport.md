# Teleport

_Item · consumible · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Teleport** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/iconos/swirlW.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/teleport.tres` |
| Script | `res://scripts/collectables/TeleportConsumable.gd` |
| Lo suelta | [Fantasma](../enemies/fantasma.md) · 10 % |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> After a 0.6-second cast, moves you 96 px forward, stopping before a wall.

Avanza en pasos de 4 px con `test_move`, así que se para antes de una pared o de un borde sólido. El casteo bloquea el control (`apply_control_lock`) mientras dura.

## Valores del recurso

| Campo | Valor |
|---|---|
| `cast_time` | `0.6` s |
| distancia | `96` px hacia delante |

## Cómo conseguirlo

- **Drop**: Fantasma, 10 %.
- **Debug**: KP1 (consumible aleatorio).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del casteo contra paredes y esquinas.
