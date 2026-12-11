# Forest's Might

_Item · pasiva · `Normal` · 2026-12-04 · efecto reescrito 2026-12-11_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Forest's Might** |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Normal` |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/item541.png` — aplicada, puede cambiar el arte |
| Recurso | `res://resources/fuerza_bosque.tres` |
| Script | `res://scripts/collectables/ForestForcePassive.gd` · rata: `res://scripts/collectables/forest_rat.gd` |
| Lo suelta | [Arquero](../enemies/arquero.md) · 10 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Releases a rat every 15 seconds. It runs to the nearest enemy and bites it once for 5% of your attack + 3 damage, then goes for the next one. White rats have a 1% chance to drop a coin.

Cada `interval` sale **una rata** (solo hay una viva a la vez) desde el jugador. Corre
hasta el enemigo vivo más cercano del grupo `enemies`, le pega **una vez**, lo apunta
como ya mordido y sigue hacia el siguiente hasta agotar su vida. No se puede dañar y ya
no bloquea proyectiles.

- **Daño por mordisco**: `hitbox_damage * attack_ratio + base_damage` = 5 % del ATK del
  jugador + 3, leído en cada golpe para que los buffos de ataque cuenten.
- **Pelaje**: uno de los 6 de `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/`
  (hoja `*-Walk.png`, 128×32 = 4 frames de 32 px), elegido al azar; `forest_rat.gd`
  monta el `SpriteFrames` con un `AtlasTexture` por frame y voltea el sprite según el
  sentido de la marcha. **Todos los pelajes hacen exactamente lo mismo.**
- **Rata blanca**: al salir, `gold_chance` (1 %) de soltar una moneda (`coin.tscn`) en el
  suelo. Es la única diferencia entre pelajes.

## Valores del recurso

| Campo | Valor |
|---|---|
| `interval` | `15.0` s |
| `lifetime` | `8.0` s |
| `attack_ratio` | `0.05` (5 % del ATK) |
| `base_damage` | `3.0` |
| `speed` | `180.0` px/s |
| `gold_chance` | `0.01` (1 %, solo rata blanca) |

## Cómo conseguirlo

- **Drop**: Arquero, 10 %.
- **Debug**: KP2 (pasiva aleatoria).
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono definitivo asignado en el `.tres` (el arte aún puede cambiar).
- [x] Sprites de la rata con los pelajes de *force of nature* (2026-12-11).
- [ ] F5: la rata corre al enemigo, un mordisco por enemigo, daño 5 % ATK + 3,
      moneda de la rata blanca y orientación del sprite.
