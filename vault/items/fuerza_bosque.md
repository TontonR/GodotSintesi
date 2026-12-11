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

> Releases a rat every 7 seconds. It runs along the floor to the nearest enemy and bites it once for 5% of your attack + 3 damage, then goes for the next one. White rats have a 1% chance to drop a coin.

Cada `interval` sale **una rata** nueva (puede haber varias vivas a la vez: el
temporizador corre solo y no espera a que muera la anterior) desde el jugador, a la
altura del suelo. Corre hasta el enemigo vivo más cercano del grupo `enemies`, le pega
**una vez**, lo apunta como ya mordido y sigue hacia el siguiente hasta agotar su vida.
No se puede dañar y ya no bloquea proyectiles.

- **Suelo**: `forest_rat.gd` mantiene el ratón sobre la superficie real con
  `GroundProbe.rest_surface()` (±20 px), así abraza la pendiente en vez de cortar una
  colina o hundirse en ella; más lejos de 20 px (bordes, escalones, un enemigo arriba)
  sigue la línea recta al objetivo. El sprite se desplaza `FEET_OFFSET` (31 px) hacia
  arriba: en la hoja las patas tocan la última fila, así que caen sobre el origen del
  nodo, que es el suelo.
- **Animación**: ciclo de 4 frames a 8 fps (`WALK_FPS`) avanzado a mano desde
  `_physics_process` (el mismo tick que mueve la rata), solo mientras corre; `flip_h`
  según el sentido (la hoja mira a la derecha).
- **Daño por mordisco**: `hitbox_damage * attack_ratio + base_damage` = 5 % del ATK del
  jugador + 3, leído en cada golpe para que los buffos de atque cuenten.
- **Pelaje**: uno de los 6 de `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/`
  (hoja `*-Walk.png`, 128×32 = 4 frames de 32 px), elegido al azar. **Todos los pelajes
  hacen exactamente lo mismo.**
- **Rata blanca**: al salir, `gold_chance` (1 %) de soltar una moneda (`coin.tscn`) en el
  suelo. Es la única diferencia entre pelajes. A 1 % hace falta ~600 ratas para ver una
  moneda (1 de cada 6 ratas es blanca): decisión del usuario, mantenerlo así.

## Valores del recurso

| Campo | Valor |
|---|---|
| `interval` | `7.0` s |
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
- [x] F5 #1 (2026-12-11): las patas caían 31 px bajo el suelo y la cadencia real era
      `interval + lifetime`; corregido con `FEET_OFFSET`, `SPAWN_OFFSET` a la altura del
      suelo, cadencia independiente (`interval = 7`) y ciclos de animación a mano.
- [ ] F5 #2: la rata camina sobre el suelo, corre de verdad, varias ratas seguidas y el
      mordisco único por enemigo.
