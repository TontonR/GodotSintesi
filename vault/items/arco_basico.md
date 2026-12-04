# Basic Bow

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Basic Bow** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item1.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/arco_basico.tres` |
| Script | `res://scripts/collectables/BowPassive.gd` |
| Lo suelta | [Arquero](../enemies/arquero.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> The first enemy you hit in melee is locked on: the bow fires an arrow at it every 3 seconds until it dies.

Se equipa al tocarla y fija el objetivo con el **primer golpe cuerpo a cuerpo**; a partir de ahí dispara sola cada `fire_interval` hasta que el enemigo muere. Golpear a otro enemigo reapunta. Lanza `scenes/collectables/player_arrow.tscn`.

## Valores del recurso

| Campo | Valor |
|---|---|
| `base_damage` | `5.0` |
| `fire_interval` | `3.0` s |
| `projectile_speed` | `420.0` px/s |

## Cómo conseguirlo

- **Drop**: Arquero, 10 % (una sola tirada por enemigo, ponderada con el resto de su tabla).
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del lock-on, la cadencia de 3 s y la flecha visible.
