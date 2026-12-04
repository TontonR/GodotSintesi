# Trickster's Codex

_Item · pasiva · `Normal` · 2026-12-04_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Trickster's Codex** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item663.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/codice_bromista.tres` |
| Script | `res://scripts/collectables/TricksterCodexPassive.gd` |
| Lo suelta | [Fantasma](../enemies/fantasma.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Up to 3 jumps charge projectiles for the next attack: each projectile deals 5% of your attack and grants +5% movement speed for 3 seconds (max +15%).

Los saltos cargan proyectiles para el siguiente ataque. **Ya no empuja** a los enemigos: el premio es velocidad temporal, acumulable hasta 3 stacks (el knockback se quitó el 2026-11-19).

## Valores del recurso

| Campo | Valor |
|---|---|
| `damage_ratio` | `0.05` |
| `projectile_speed` | `320.0` px/s |
| `speed_bonus_per_stack` | `0.05` |
| `max_speed_stacks` | `3` |
| `speed_stack_seconds` | `3.0` s |

## Cómo conseguirlo

- **Drop**: Fantasma, 10 % (el fantasma solo aparece en el cementerio).
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [ ] F5 de los stacks de velocidad y de que no hay knockback.
