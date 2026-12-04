# Sorrow

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Sorrow** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item1179.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/pena.tres` |
| Script | `res://scripts/collectables/PenaPassive.gd` |
| Lo suelta | [Demonio](../enemies/demonio.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> When a target has more than 3 normal burns, it receives a special burn 25% stronger that does not count towards the limit.

La quemadura especial es única (`has_special_burn()`) y va por fuera del tope de 5 normales; con Ashes of Suffering se enciende sola al pasar de 3.

## Valores del recurso

| Campo | Valor |
|---|---|
| `extra_ratio` | `0.25` |
| `burn_ratio` | `0.2` |
| `burn_seconds` | `5.0` s |

## Cómo conseguirlo

- **Drop**: Demonio, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del disparo por encima de 3 quemaduras normales.
