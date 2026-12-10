# Iron Skin Tonic

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Iron Skin Tonic** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion145.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pocion_piel_hierro.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Takes 30 % less damage for 8 s.

`defense_factor = 0.7` durante `duration = 8` s: `_apply_damage()` multiplica lo que queda **después** de las pasivas y **antes** de la defensa plana del moco. No afecta al veneno (que entra directo a `health`) ni a la guarda, que ya anula el golpe frontal.

## Valores del recurso

| Campo | Valor |
|---|---|
| `duration` | `8.0` s |
| `defense_factor` | `0.7` (−30 % de daño recibido) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20 (mínimo de los buffs).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: daño recibido con y sin buff, y que acabe solo.
