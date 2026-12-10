# Vigor Tonic

_Item · consumible · `Normal` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Vigor Tonic** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion110.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pocion_vigor.tres` |
| Script | `res://scripts/collectables/consumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Restores 30 health and 15 stamina.

Mezcla de vida y stamina sesgada a la vida (tienda, 11 monedas): entre *Tonic Drink* y *Vigorizing Pie*.

## Valores del recurso

| Campo | Valor |
|---|---|
| `heal_amount` | `30` |
| `stamina_amount` | `15` |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: comprarlo, usarlo con `1`/`2`/`3` y ver el icono en el HUD y en el inventario.
