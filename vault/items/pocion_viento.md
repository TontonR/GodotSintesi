# Gust Tonic

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Gust Tonic** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion56.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pocion_viento.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Moves 25 % faster for 15 s.

`speed_factor = 1.25` durante `duration = 15` s en `effective_move_speed()`, así que afecta a caminar, correr y al avance del ataque. Va por su propio par `_buff_speed_factor` / `_buff_speed_timer`, **no** por `set_temporary_speed_bonus()` (que es de la pasiva `codice_bromista` y sigue mandando ahí).

## Valores del recurso

| Campo | Valor |
|---|---|
| `duration` | `15.0` s |
| `speed_factor` | `1.25` (+25 %) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20 (mínimo de los buffs).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: velocidad a pie y corriendo, y que el buff acabe solo sin dejar velocidad fantasma.
