# Life Sentence

_Item · consumible · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Life Sentence** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item1197.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/cadena_perpetua.tres` |
| Script | `res://scripts/collectables/ChainPerpetualConsumable.gd` |
| Lo suelta | [Demonio](../enemies/demonio.md) · 10 % |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> For 20 seconds, the next enemy that hits you is burned. If it was already burning, it is immobilized for 2 seconds.

Se usa con `1`/`2`/`3` y arma al jugador 20 s. El siguiente enemigo que le acierte se quema; si ya estaba ardiendo, se queda inmóvil 2 s (`apply_immobilize()`), que no cancela un ataque ya empezado.

## Valores del recurso

| Campo | Valor |
|---|---|
| `arm_seconds` | `20.0` s |
| `burn_dps` | `5.0` |
| `burn_seconds` | `5.0` s |
| `immobilize_seconds` | `2.0` s |

## Cómo conseguirlo

- **Drop**: Demonio, 10 %.
- **Debug**: KP1 (consumible aleatorio).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 de la quemadura y de la inmovilización.
