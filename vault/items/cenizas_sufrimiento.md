# Ashes of Suffering

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Ashes of Suffering** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/iconos/fireW.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/cenizas_sufrimiento.tres` |
| Script | `res://scripts/collectables/AshesPassive.gd` |
| Lo suelta | [Demonio](../enemies/demonio.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Every hit applies a burn for 20% of the hit's damage per second during 5 seconds. It stacks up to 5 times.

Cada golpe aplica una quemadura independiente (máx. 5 normales) con un mínimo de 1 dps. El tick es de **1 s** y pinta número naranja + brasas (`fx.burn_tick()`).

## Valores del recurso

| Campo | Valor |
|---|---|
| `burn_ratio` | `0.2` |
| `burn_seconds` | `5.0` s |
| stacks | `5` (`EnemyBase.apply_burn`) |

## Cómo conseguirlo

- **Drop**: Demonio, 10 % (el demonio solo aparece en el cementerio).
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del daño, del número por tick y de los 5 stacks.
