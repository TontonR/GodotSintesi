# Warrior's Draught

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Warrior's Draught** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion33.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pocion_guerrero.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Restores 25 health and deals 25 % more damage for 10 s.

Stat + buff: `heal_amount = 25` lo cura el `Consumable` de base y `attack_factor = 1.25` durante `duration = 10` s lo aplica `apply_attack_buff()`. Precio 20 (el mínimo de los buffs; la cura sola costaría 6).

## Valores del recurso

| Campo | Valor |
|---|---|
| `heal_amount` | `25` |
| `duration` | `10.0` s |
| `attack_factor` | `1.25` (+25 %) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20.
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: cura al beberlo, daño subido durante 10 s y que acabe solo.
