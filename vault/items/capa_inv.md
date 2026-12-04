# Cloak of Invisibility

_Item · consumible · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Cloak of Invisibility** |
| Tipo | Consumible — ocupa uno de los 3 slots y se gasta al usarlo |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item241.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/capa_inv.tres` |
| Script | `res://scripts/collectables/InvulnerabilityConsumable.gd` |
| Lo suelta | [Fantasma](../enemies/fantasma.md) · 10 % |
| Doc técnica | [`docs/items.md`](../../docs/items.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> For 2 seconds, the next hit you receive is ignored.

Se usa con `1`/`2`/`3`. Durante 2 s anula el **siguiente** golpe recibido, no todos; el escudo se consume al primer impacto.

## Valores del recurso

| Campo | Valor |
|---|---|
| `invulnerability_seconds` | `2.0` s |

## Cómo conseguirlo

- **Drop**: Fantasma, 10 %.
- **Debug**: KP1 (consumible aleatorio).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 del ignorado de un golpe y de la ventana de 2 s.
