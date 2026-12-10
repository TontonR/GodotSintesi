# Adrenaline Brew

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Adrenaline Brew** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion93.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/bebida_adrenalina.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Restores 40 stamina and moves 20 % faster for 12 s.

Stat + buff en el mismo objeto: `stamina_amount = 40` lo restaura el `Consumable` de base y `speed_factor = 1.2` durante `duration = 12` s lo aplica `apply_speed_buff()`. Como es un `BuffConsumable`, el precio no baja de 20 (la stamina sola costaría 10).

## Valores del recurso

| Campo | Valor |
|---|---|
| `stamina_amount` | `40` |
| `duration` | `12.0` s |
| `speed_factor` | `1.2` (+20 %) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20.
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: stamina sube, velocidad sube, y las dos cosas acaban solas.
