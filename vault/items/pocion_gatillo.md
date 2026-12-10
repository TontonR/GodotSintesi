# Quickdraw Tonic

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Quickdraw Tonic** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion196.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pocion_gatillo.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Attacks 30 % faster for 10 s.

`attack_speed_factor = 1.3` durante `duration = 10` s multiplicado dentro de `effective_attack_speed()`, así que sube la cadencia de la animación del combo. Se apila en multiplicar con el enfriamiento del vikingo (`viking_curse_attack_speed`), que puede bajarlo por debajo de 1.0.

## Valores del recurso

| Campo | Valor |
|---|---|
| `duration` | `10.0` s |
| `attack_speed_factor` | `1.3` (+30 %) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20 (mínimo de los buffs).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: cadencia del combo con y sin buff, y que acabe solo.
