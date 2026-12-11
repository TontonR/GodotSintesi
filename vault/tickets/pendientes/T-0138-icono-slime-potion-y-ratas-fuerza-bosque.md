# T-0138 · Icono de Mucus Potion y ratas de Forest's Might

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode-jorge` |
| Sistema | inventory / docs |
| Creado | 2026-12-11 |
| Actualizado | 2026-12-11 |
| Relacionado | T-0054 |

## Problema

1. **Mucus Potion** sigue con el icono provisional del pack (`assets/items/Icon19.png`).
   El usuario ha metido el arte final: `assets/items/slime potion.png` (32×32).
2. **Forest's Might** (`resources/fuerza_bosque.tres` + `ForestForcePassive.gd` +
   `forest_rat.gd`) invoca una rata dibujada con `_draw()` que sigue al jugador, hace 3
   de daño por tick y bloquea proyectiles. El diseño nuevo: la rata **corre al enemigo**
   y usa los sprites de `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/`
   (6 pelajes, hoja de 4 frames de 32 px).

## Causa / contexto

Diseño pedido por el usuario (2026-12-11):

- La rata corre hasta el enemigo, le pega **una vez** y sigue hacia el siguiente hasta
  que acaba su vida (decisión tomada en la pregunta de implementación).
- Daño = **5 % del ATK del jugador + 3 de base** (se lee en cada golpe para que los
  buffos de atque cuenten).
- Se usan **todos los pelajes** y todos hacen exactamente lo mismo; la única diferencia
  es la **rata blanca**, con **1 % de probabilidad de soltar oro** (una moneda) al salir.
- Sin bloqueo de proyectiles y sin invulnerabilidad especial: efecto único, sencillo.

## Plan

1. `resources/pocion_mocos.tres`: `icon` → `res://assets/items/slime potion.png`.
2. Reescribir `scripts/collectables/forest_rat.gd`: `AnimatedSprite2D` con
   `SpriteFrames` montado en código desde la hoja (AtlasTexture por frame), pelaje al
   azar, target del grupo `enemies`, un golpe por enemigo (`_hit` por instance id),
   `hit_damage() = hitbox_damage * 0.05 + 3` y moneda si sale blanca.
3. `ForestForcePassive.gd`: mismos campos de cadencia (`interval`, `lifetime`,
   `speed`) + `attack_ratio`, `base_damage`, `gold_chance`; quita
   `damage_per_tick`/`tick_seconds`/`block_projectiles`.
4. `resources/fuerza_bosque.tres`: campos nuevos y descripción nueva.
5. Docs: `docs/passives.md`, `docs/items.md` (icono y efecto), fichas
   `vault/items/fuerza_bosque.md` y `vault/items/pocion_mocos.md`, fila de
   `vault/items.md`.

## Criterios de aceptación

- [ ] El icono de Mucus Potion en el HUD y en el inventario es `slime potion.png`.
- [ ] La rata sale con sprite de la carpeta *force of nature*, corre al enemigo más
      cercano, golpea una vez por enemigo y cambia de objetivo.
- [ ] Cada golpe hace `5 % del ATK + 3`; la rata blanca tiene 1 % de soltar una moneda.
- [ ] `docs/passives.md` y `docs/items.md` reflejan el efecto y el icono nuevos.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Hecho el 2026-12-11 en la rama `enemy-changes` (commit de T-0138):

- **Mucus Potion**: `resources/pocion_mocos.tres` → `icon = res://assets/items/slime potion.png`
  (32×32, ya importada por el editor). Icono del HUD/inventario sin tocar el `.tres` en nada más.
- **`scripts/collectables/forest_rat.gd` reescrito**: `AnimatedSprite2D` con `SpriteFrames`
  montado en código (un `AtlasTexture` de 32 px por frame sobre la hoja de 128×32, 8 fps,
  bucle), pelaje al azar de `COAT_PATHS` (los 6 de *force of nature*) y `flip_h` según el
  sentido de la marcha (la hoja mira a la derecha). Target: el enemigo vivo más cercano del
  grupo `enemies` (`_nearest_enemy()` con `_is_bitable()` = `take_damage` + no muerto); un
  mordisco por enemigo (`_bitten` por instance id) y cambio de objetivo. `hit_damage()` =
  `hitbox_damage * 0.05 + 3` leído en cada golpe. Al crear la rata blanca, `gold_chance` 1 %
  de instanciar `scenes/collectables/coin.tscn` a su lado. Fuera `_draw()` y el bloqueo de
  proyectiles.
- **`ForestForcePassive.gd`**: mismos `lifetime`/`speed`; nuevos `attack_ratio` (0.05),
  `base_damage` (3.0) y `gold_chance` (0.01); quitados `damage_per_tick`, `tick_seconds` y
  `block_projectiles`. La rata se configura por `setup()` antes de entrar en el árbol (la
  moneda y el pelaje salen con la posición ya puesta).
- **`resources/fuerza_bosque.tres`**: descripción y campos nuevos.
- **Docs**: `docs/passives.md`, `docs/items.md` (efecto e icono), `vault/items/fuerza_bosque.md`,
  `vault/items/pocion_mocos.md`, `vault/items.md`, `vault/pasivas/arquero.md`, `vault/ideas.md`.

### F5 #1 (2026-12-11) — tres correcciones

1. **Las patas caían bajo el suelo**: la hoja ocupa las filas 19-31 de un frame de 32 px y
   el sprite estaba a `-8 px`, así que las patas quedaban 23 px por debajo del origen (= el
   suelo del enemigo). Nuevo `FEET_OFFSET = 31` y `SPAWN_OFFSET` a la altura del suelo
   (`-18, 2`; los pies del jugador están a +2,5).
2. **Animación**: el ciclo pasa a avanzarse a mano desde `_physics_process` (`_advance_walk`,
   8 fps, solo mientras corre), con el mismo tick que mueve la rata: no puede quedarse
   congelado mientras el cuerpo se desliza. Además `_hug_floor()` con
   `GroundProbe.rest_surface()` (±20 px) mantiene al ratón sobre la superficie real.
3. **Cadencia**: `interval` pasa a **7 s** y el temporizador corre sin esperar a que muera la
   rata, así que sale una nueva cada 7 s aunque la anterior siga viva (antes el ciclo real era
   `interval + lifetime` = 23 s). `_rats` guarda las vivas para limpiarlas en `on_unequip`.
4. **Oro de la rata blanca**: la lógica está bien (tirada al crearla, `gold_chance` 0.01); a
   1 % y con 1 de cada 6 ratas blancas harían falta ~600 ratas para ver una moneda. El
   usuario ha decidido **mantener el 1 %**.

- **Comprobado**: estático (referencias a los campos viejos: 0 en código). **F5 #2 pendiente**:
  ver la rata sobre el suelo, la animación de correr, ratas cada 7 s y el mordisco único.
