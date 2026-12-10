# Guard's Brew

_Item · consumible · `Normal` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Guard's Brew** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion20.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/bebida_guardia.tres` |
| Script | `res://scripts/collectables/consumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Restores 15 health and 45 stamina.

Mezcla de vida y stamina sesgada a la stamina (tienda, 15 monedas): para quien vive del guard y del esprint.

## Valores del recurso

| Campo | Valor |
|---|---|
| `heal_amount` | `15` |
| `stamina_amount` | `45` |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: comprarlo, usarlo con `1`/`2`/`3` y ver el icono en el HUD y en el inventario.
