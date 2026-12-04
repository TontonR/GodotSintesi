# Ranged Mastery

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Ranged Mastery** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item8.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/maestria_distancia.tres` |
| Script | `res://scripts/collectables/RangedMasteryPassive.gd` |
| Lo suelta | [Arquero](../enemies/arquero.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Projectiles deal 15% more damage when you hit from outside the enemy's reach.

Usa el hook `on_projectile_attack()` (solo proyectiles, nunca melee). El bonus se aplica si el jugador está **fuera del `attack_range`** del enemigo (`Area2D.overlaps_body`); `min_distance` es el respaldo cuando el enemigo no expone esa área.

## Valores del recurso

| Campo | Valor |
|---|---|
| `damage_bonus` | `0.15` |
| `min_distance` | `24.0` px |

## Cómo conseguirlo

- **Drop**: Arquero, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del bonus dentro/fuera del alcance y de que el melee no lo recibe.
