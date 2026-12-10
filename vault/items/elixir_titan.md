# Titan's Elixir

_Item · consumible · `Normal` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Titan's Elixir** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion42.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/elixir_titan.tres` |
| Script | `res://scripts/collectables/consumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Restores 70 health and 30 stamina.

Tope de las mezclas (tienda, 25 monedas): la versión de vida+stamina de *Perfect Healing Potion*.

## Valores del recurso

| Campo | Valor |
|---|---|
| `heal_amount` | `70` |
| `stamina_amount` | `30` |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: comprarlo, usarlo con `1`/`2`/`3` y ver el icono en el HUD y en el inventario.
