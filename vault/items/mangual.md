# Flail

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Flail** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item195.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/mangual.tres` |
| Script | `res://scripts/collectables/StatBonusPassive.gd` |
| Lo suelta | [Esqueleto](../enemies/esqueleto.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Increases attack damage by 2.

Bonus plano de ataque, se aplica desde que se equipa y no se puede repetir.

## Valores del recurso

| Campo | Valor |
|---|---|
| `bonus_attack` | `2` |

## Cómo conseguirlo

- **Drop**: Esqueleto, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del daño en el panel de stats (con el panel encendido).
