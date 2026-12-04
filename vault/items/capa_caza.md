# Hunter's Cloak

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Hunter's Cloak** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item240.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/capa_caza.tres` |
| Script | `res://scripts/collectables/StatBonusPassive.gd` |
| Lo suelta | [Arquero](../enemies/arquero.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Increases maximum health by 10 and maximum stamina by 5.

Se equipa al tocarla y sube los máximos al instante. No cura: la vida actual no cambia, solo el techo.

## Valores del recurso

| Campo | Valor |
|---|---|
| `bonus_max_health` | `10` |
| `bonus_max_stamina` | `5.0` |

## Cómo conseguirlo

- **Drop**: Arquero, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 de que los máximos suben sin curar.
