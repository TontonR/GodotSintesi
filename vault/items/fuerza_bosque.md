# Forest's Might

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Forest's Might** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item541.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/fuerza_bosque.tres` |
| Script | `res://scripts/collectables/ForestForcePassive.gd` |
| Lo suelta | [Arquero](../enemies/arquero.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Summons an invulnerable rat every 15 seconds. It follows you for 8 seconds, deals 3 damage every 0.5 seconds and blocks enemy projectiles.

La rata no se puede matar, sigue al jugador, golpea por tick y bloquea proyectiles enemigos mientras dura.

## Valores del recurso

| Campo | Valor |
|---|---|
| `interval` | `15.0` s |
| `lifetime` | `8.0` s |
| `damage_per_tick` | `3.0` |
| `tick_seconds` | `0.5` s |
| `speed` | `180.0` px/s |
| `block_projectiles` | `true` |

## Cómo conseguirlo

- **Drop**: Arquero, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 de la invocación, el daño por tick y el bloqueo de flechas.
