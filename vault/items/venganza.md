# Vengeance

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Vengeance** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item688.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/venganza.tres` |
| Script | `res://scripts/collectables/VengeancePassive.gd` |
| Lo suelta | [Esqueleto](../enemies/esqueleto.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Reaching 0 stamina opens a 20-second window with 20% critical chance. It closes when stamina returns above 75%.

La ventana se abre al llegar a 0 de estamina y se cierra al superar el 75 %. Mientras está abierta el panel de stats pinta Crit. chance en **rojo**, porque el bonus no forma parte del valor base (`display_crit_chance()`).

## Valores del recurso

| Campo | Valor |
|---|---|
| `crit_chance` | `0.2` |
| `crit_multiplier` | `1.8` |
| `end_stamina_ratio` | `0.75` |

## Cómo conseguirlo

- **Drop**: Esqueleto, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 de la ventana, del crítico y del color rojo en el panel.
