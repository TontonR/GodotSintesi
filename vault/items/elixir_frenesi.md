# Frenzy Elixir

_Item · consumible · `Rare` · 2026-12-10 · T-0158_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Frenzy Elixir** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Rare` |
| Estado | `por revisar` |
| Textura en el juego | `res://assets/potions/potion75.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/elixir_frenesi.tres` |
| Script | `res://scripts/collectables/BuffConsumable.gd` |
| Lo suelta | — (sin drop; solo la tienda) |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/player.md`](../../docs/player.md) · [`docs/shop.md`](../../docs/shop.md) |

## Qué hace

> Deals 30 % more damage for 12 s.

`attack_factor = 1.3` durante `duration = 12` s: multiplica el daño cuerpo a cuerpo (`_deal_damage`) y el de los proyectiles (`modify_projectile_damage`) **antes** de las pasivas, así que ambas multiplican la misma base. El jugador guarda el factor y el timer (`apply_attack_buff`); al acabar vuelve a 1.0 y volver a usarlo reinicia la ventana, no apila.

## Valores del recurso

| Campo | Valor |
|---|---|
| `duration` | `12.0` s |
| `attack_factor` | `1.3` (+30 %) |

## Cómo conseguirlo

- **Tienda**: en el `Merchant.CATALOG` (1 de 22 por puesto, 3 salen por puesto), precio 20 (mínimo de los buffs).
- **Drop**: sin drop; los enemigos y las cajas no lo sueltan.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5: subir el daño de un golpe, comprobar que el arco también pega más y que el buff acaba solo.
