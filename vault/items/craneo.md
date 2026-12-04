# Skull

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Skull** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item1167.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/craneo.tres` |
| Script | `res://scripts/collectables/SkullPassive.gd` |
| Lo suelta | [Esqueleto](../enemies/esqueleto.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Loses 20 maximum health. Every hit taken reflects 5% of your current health to the attacker.

Es la única pasiva con coste: baja el máximo de vida y devuelve daño al atacante en cada golpe recibido.

## Valores del recurso

| Campo | Valor |
|---|---|
| `max_health_penalty` | `20` |
| `reflect_ratio` | `0.05` |

## Cómo conseguirlo

- **Drop**: Esqueleto, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del reflejo y de que el máximo baja sin curar.
