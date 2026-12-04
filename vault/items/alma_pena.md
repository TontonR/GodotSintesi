# Wandering Soul

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Wandering Soul** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item1169.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/alma_pena.tres` |
| Script | `res://scripts/collectables/AlmaPenaPassive.gd` |
| Lo suelta | [Fantasma](../enemies/fantasma.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Your hits deal 10% more damage to enemies affected by any damage-over-time.

Se apoya en `EnemyBase.has_dot()`: cualquier quemadura (Ashes of Suffering, Life Sentence) enciende el bonus.

## Valores del recurso

| Campo | Valor |
|---|---|
| `damage_bonus` | `0.10` |

## Cómo conseguirlo

- **Drop**: Fantasma, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 combinada con cenizas y con Cuerpo a la pena.
