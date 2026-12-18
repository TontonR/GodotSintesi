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

- **Suelo**: `forest_rat.gd` es un `CharacterBody2D` con gravedad y colisión solo contra
  el mundo (capa 1): nunca vuela hacia la Y del enemigo. Corre en horizontal hacia la
  posición X del objetivo, se apoya en el suelo real y sube escalones de 1 tile (16 px)
  con `_try_step_up()`, igual que el jugador y los enemigos de suelo; los muros más altos
  lo paran. El sprite se desplaza `FEET_OFFSET` (16 px = media hoja de 32 px) hacia
  arriba: las patas tocan la última fila (y 31) y caen sobre el origen del nodo, que es
  el suelo. El área de mordisco es un `Area2D` hijo (máscara 12: enemigos y fantasmas) y
no se puede dañar.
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
- [x] Petición 2026-12-18 (T-0188): rata apoyada en el suelo (sin volar) con gravedad,
      `CharacterBody2D` y salto automático de escalones de 16 px como el jugador.
- [ ] F5 #2: la rata camina sobre el suelo, sube escalones, corre de verdad, varias ratas
      seguidas y el mordisco único por enemigo.
