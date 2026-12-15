# T-0136 · Quemaduras visibles, arco con lock-on y Códice con velocidad

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `opencode-jorge` |
| Sistema | player / enemies / fx |
| Creado | 2026-11-19 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0054, T-0135 · renumerado 2026-12-04 (nació como T-0075, id ya usado por «Estructuras por bloques») |

## Problema

- Los efectos de quemadura no se notan: el daño es muy bajo, no hay feedback visual y el
  muñeco de pruebas ignoraba el DOT.
- La flecha del arco es casi invisible (sprite a escala 0.5 y orientado al revés), su
  hitbox de 14×4 falla con frecuencia y el arco depende de mantener pulsado el ataque.
- El Códice del bromista empuja a los enemigos con sus proyectiles; se prefiere una
  recompensa de velocidad de movimiento apilable para el jugador.
- El panel de stats no reflejaba la velocidad temporal ni la probabilidad de crítico de
  los pasivos, así que parecía no actualizarse.

## Plan

1. Subir el daño de quemadura (20 % del golpe por segundo, mínimo 1 dps) y hacer que cada
   tick muestre un número naranja + chispas de brasa.
2. Quitar el no-op de DOT del `TrainingDummy` para que se pueda probar la quemadura.
3. Quitar el método de mantener pulsado. El primer golpe melee fija al enemigo y el arco
   le dispara cada `fire_interval` (3 s) hasta que muera; golpear a otro lo reapunta.
4. Códice del bromista: fuera el knockback. Cada proyectil que acierta da +5 % de velocidad
   de movimiento durante 3 s, acumulable hasta 3 veces (+15 %).
5. Flecha: sprite a escala 1.25, orientación correcta, hitbox 26×10 y detección barrida
   por raycast para que no se cuele entre frames.
6. Panel de stats: refresco con cambio de valor, velocidad efectiva con bonus temporal y
   crítico combinado con los pasivos (`display_crit_chance()`).
7. Actualizar `docs/player.md`, `docs/items.md`, `docs/ui.md`, `docs/enemies.md` y `docs/fx.md`.

## Criterios de aceptación

- [ ] Un enemigo normal (y el muñeco) pierde vida por quemadura y se ve el tick naranja (F5).
- [ ] El primer golpe melee fija al enemigo y el arco le dispara flechas visibles cada 3 s (F5).
- [ ] Golpear a otro enemigo cambia el objetivo; el clic izquierdo siempre hace melee (F5).
- [ ] Los proyectiles del Códice dan +5 % de velocidad por impacto, 3 s, máximo +15 % (F5).
- [ ] El panel de stats muestra la velocidad temporal y el crítico del amuleto/venganza (F5).
- [ ] La flecha acierta de forma fiable y no sale al revés (F5).
- [x] Docs, `changelog.md` y `estado.md` actualizados.

## Resultado

- Quemaduras: `AshesPassive` pasa a 20 % del golpe/s (mínimo 1 dps); `PenaPassive` usa
  la misma base. Cada tick de `EnemyBase._apply_dot_damage()` llama a `fx.burn_tick()`
  (número naranja + brasas). El `TrainingDummy` ya recibe DOT.
- Arco: se elimina el ataque mantenido. `player.gd` pasa el enemigo golpeado a
  `BowPassive.lock_target()` y el pasivo dispara cada `get_fire_interval()` (3 s); si el
  objetivo muere deja de disparar y el siguiente golpe melee fija otro.
- Códice del bromista: `PlayerProjectile` emite `hit_enemy`; cada impacto añade un stack de
  `set_temporary_speed_bonus()` (+5 %, 3 s, máximo 3 = +15 %). Sin knockback.
- Panel de stats: `_update_stats_ui()` corre cada frame y solo reescribe labels cambiados;
  Speed incluye el bonus temporal y Crit. chance combina la base con `CritPassive` y
  `VengeancePassive` activo.
- Flecha: sprite a 1.25, orientación corregida, hitbox 26×10 y barrido por raycast en
  `PlayerProjectile` para evitar túneles entre frames.
- Pendiente F5: comprobar daño/feedback de quemadura, cadencia del arco, stacks de velocidad
  y valores del panel.
- Ajustes posteriores (2026-11-19, misma rama): tick de quemadura de 0.5 s → **1 s** (el
  número por tick se dobla solo, `dps × elapsed`), y la ficha del objeto en el inventario
  pasa a leer también `crit_chance`, `speed_multiplier`, `bonus_speed`, etc., porque
  Crit. chance y Speed no se mostraban. `_update_stats_ui()` además reconstruye el panel si
  `UILayer` aún no existía en `_ready()`.
- Maestría a distancia (2026-11-19): deja de medir una distancia fija. Nuevo hook
  `PassiveItems.on_projectile_attack()` + `PlayerPassives.trigger_projectile_passives()`,
  llamados por `player.modify_projectile_damage()` **después** de los golpes normales, así
  solo aplica a proyectiles y nunca a melee. El bonus se da si el jugador está **fuera del
  `attack_range` del enemigo** (`Area2D.overlaps_body`); `min_distance` (24 px) queda como
  fallback si el enemigo no expone esa área.
- Panel de stats (2026-11-19): la fila **Crit. chance se pinta en rojo**
  (`_update_crit_color()`) mientras el valor mostrado supere el `crit_chance` base, para
  marcar que el bonus no forma parte del valor base.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
