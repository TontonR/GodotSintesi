# Bitácora — sesiones y acuerdos

_Append-only. Se añade al final, con fecha, firma y qué se tocó._

Formato de entrada:

```
## AAAA-MM-DD · `<firma>` · <título corto>
- Qué se ha hecho / qué se va a hacer.
- Ficheros o tickets afectados.
- Acuerdos, dudas o bloqueos.
```

---

## 2026-11-03 · `buffy` · Montaje del vault

- Creada la infraestructura `vault/` (contrato, estado, roadmap, changelog, bitácora, tickets).
- Traído al vault el trabajo del compañero desde `origin/feat/enemigos-demon-toad-werewolf` (`685bc30`, 2026-10-27): demonio volador, sapo mutante y lobo, con su `player.gd` (knockback/knockup) y `world_generator.gd` (zonas).
- **No se ha mergeado ni modificado código**: su rama sale de `58c4a0f`, antes del mundo por chunks y de los arreglos de cámara/escala. La integración queda como T-0001 con plan de port.
- Abiertos T-0001…T-0008 y registrados los cierres recientes en T-0009…T-0013.
- Añadido el vault al índice de `AGENTS.md` para que ambos agentes lo vean al arrancar.
- Pendiente de confirmar por `opencode-jorge`: qué está tocando ahora y si su rama es la definitiva de los tres enemigos.

## 2026-11-03 · `buffy` · Ciclo día/noche (T-0014)

- Nuevo `scripts/world/day_night.gd` (`DayNightCycle`) y nodo `day_night` en `scenes/game.tscn`: día 300 s, noche 180 s, fundido de 12 s.
- La noche solo cambia el color del cielo vía `RenderingServer.set_default_clear_color`; **no** se oscurece el juego.
- Afectados: `scenes/game.tscn`, `docs/world.md`. Ticket T-0014, cerrado el mismo día. Sin commit.

## 2026-11-03 · `buffy` · Debug de velocidad y viaje rápido (T-0015)

- Nuevo `scripts/debug_tools.gd` (`DebugTools`, nodo `debug_tools` en `game.tscn`): KP7/KP8/KP9 = x1/x2/x4 (`Engine.time_scale`), KP4/KP6 = viaje de 64 tiles con 10 de subida.
- `player.debug_teleport()` nuevo: corta inercia, limpia desfase de escalón y reinicia la cámara.
- Los ítems de prueba KP0-KP3 siguen en `scenes/inventory/inventory.gd`, sin tocar.
- Afectados: `scenes/game.tscn`, `scripts/player.gd`, `README.md`, `docs/player.md`. Ticket T-0015. Sin commit.

## 2026-11-03 · `buffy` · Noche con estrellas, montañas oscuras y velo (T-0016)

- `day_night.gd`: `_night_factor_at()` da el 0â†’1 de la noche con el mismo fundido de 12 s que el cielo; de ese factor cuelgan los tres efectos.
- Estrellas: `StarField` interno en `CanvasLayer` `layer = -1` (detrás del parallax), 110 puntos de 2 px con semilla fija.
- Montañas: `modulate` de `../mountains` de blanco a `Color(0.33, 0.36, 0.52)`.
- Velo: `ColorRect` negro al 10% en `layer = 11`, encima del HUD, con `mouse_filter = IGNORE`.
- Sigue sin `CanvasModulate`: tiles y sprites no se oscurecen.
- Afectados: `docs/world.md`. Ticket T-0016. Sin commit.

## 2026-11-03 · `buffy` · Velocidades de debug x5 y x20 (T-0015)

- Ajuste del debug de T-0015: `SPEEDS` pasa a `[1.0, 5.0, 20.0]` y las etiquetas a `x1/x5/x20`; KP7/KP8/KP9 igual.
- Afectados: `scripts/debug_tools.gd`, `README.md`, `docs/player.md`. Ticket T-0015. Sin commit.

## 2026-11-03 · `buffy` · Pasivas de ogro y lobo (T-0017)

- Jorge pasó la tabla de 9 pasivas (5 de ogro, 4 de lobo) con efecto, enemigo y calidad; queda copiada en el ticket T-0017.
- Cuatro scripts nuevos: `StatBonusPassive`, `CoinDropBonusPassive`, `LowHealthAttackPassive`, `NightBonusPassive`; un `.tres` por objeto.
- `player.gd`: `add_max_health`, `add_max_stamina`, `add_attack_bonus`, `add_speed_bonus`. `day_night.gd`: `is_night()`. `Items`: campo `quality`. `EnemyBase._drop_loot()`: bonus de moneda de las pasivas.
- Iconos provisionales buscados en `assets/19+ icons` y `assets/coins` (la tabla no traía rutas). Los 9 añadidos a `_DEBUG_PASSIVES` (KP2). Drops por enemigo pendientes.
- Afectados: `docs/items.md`. Ticket T-0017 (en curso). Sin commit.

## 2026-11-03 · `buffy` · Errores de parse al abrir el proyecto (T-0017)

- `day_night.gd`: una edición previa había comido dos saltos de línea, así que `func _night_factor_at` y `func _apply_state` quedaron pegados a la línea anterior (el primero dentro de un `##`, de ahí el `cycle` duplicado). Rehechas las dos líneas.
- `_apply_state`: el local `is_night` pasa a `show_night` para no tapar el método público `is_night()`.
- `NightBonusPassive._refresh()`: `bool(_night.call("is_night"))` con `is_instance_valid`, en vez de encadenar `and` sobre Variant.
- `scenes/enemies/ghost_projectile.tscn`: fuera el `uid` del PNG del proyectil (apuntaba a uno viejo); se resuelve por ruta de texto. Cero UIDs desajustados en el resto de escenas.
- El aviso de `NaN` en `JSON.stringify()` no sale de código del proyecto (no hay ninguna llamada); es del editor.

## 2026-11-03 · `buffy` · Menú principal y caída inicial (T-0018)

- Juego renombrado a **OffBeaten Path** (`config/name`) y `run/main_scene` pasa a `scenes/main_menu.tscn`.
- Menú: mismo parallax que la partida (nubes con autoscroll, montañas, dos capas de pinos) + título 44 px y botón Jugar; fundido a negro antes de `change_scene_to_file`.
- `scripts/world/fall_intro.gd`: al entrar en la partida sube al jugador 2800 px, lo deja caer a 700 px/s sin control, aparca la cámara (entra por arriba), la engancha a los 340 px y devuelve el control al aterrizar. Negro inicial que se funde en 1.2 s.
- `player.gd` gana `control_enabled`, `camera_follow_enabled` y `fall_speed_cap` (por defecto = comportamiento normal). `WorldGenerator.is_ready_at(x)` evita aterrizar sin mundo cargado.
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `scenes/game.tscn`, `scripts/player.gd`, `scripts/world_generator.gd`, `project.godot`, `README.md`, `docs/ui.md`, `docs/player.md`, `docs/world.md`. Ticket T-0018. Sin commit.

## 2026-11-03 · `buffy` · Enemigos del compañero y loot por enemigo (T-0019)

- Traídos con `git checkout` (sin merge): demonio, sapo mutante, lobo, slime, esqueleto y arquero (9 scripts, 9 escenas, 3 `SpriteFrames`, 18 assets) y 11 objetos del compañero con sus 10 scripts + `player_projectile`.
- API nueva para que esos scripts funcionen: `take_damage_from` con knockback/knockup/bloqueo, `is_guarding()`, `multiply_move_speed()`, hooks `on_player_attack_started` / `on_player_blocked` / `on_enemy_killed` / `on_player_take_damage(amount, attacker)`, `EnemyBase.apply_slow()` y `WorldGenerator.add_to_group("world_generator")`.
- Loot: `loot_preset` en la escena (`Ogro`, `Lobo`, `Rana`, `Slime`) + `PRESET_POOLS` en `EnemyBase`; los `Raro` pesan 0.35. El arquero se queda con el pool genérico porque su tabla venía vacía.
- 8 objetos nuevos: saliva, lengua, burbuja y túberculos (rana); moco, poción de mocos, moco compacto y corazón mucosil (slime), con `MocoEmitter` de partículas generadas por código y nube de veneno dibujada por código.
- Sección nueva `vault/pasivas/`: `README.md` + `ogro.md`, `lobo.md`, `rana.md`, `arquero.md` y `slime.md`.
- Afectados: `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/world_generator.gd`, `scripts/collectables/*`, `resources/*.tres`, `scenes/inventory/inventory.gd`, `docs/items.md`, `docs/enemies.md`. Sin commit.

## 2026-11-03 · `buffy` · Seis arreglos de la primera prueba (T-0018/T-0019)

- Menú: `MountainBase`, `ColorRect` hijo de `mountains` con el color base de `mountain2.png` (`#2D5052`), para tapar el cielo por debajo de la cordillera.
- Fuera el negro de transición: borrados el `CanvasLayer` `Fade` del menú y el `ColorRect` de `FallIntro`; Jugar hace `change_scene_to_file` directo.
- Caída: 2800 → 2200 px de altura y 700 → 300 px/s (~7 s), cámara enganchando a los 200 px.
- Enemigos del compañero al doble: `scale = Vector2(2, 2)` en la raíz de demon, mutant_toad, werewolf, slime, skeleton y archer.
- Objetos enormes: los iconos eran de 380×380; recortados los 15 usados a 16×16 en `assets/items/iconos/` y los 16 `.tres` reapuntados (también los 9 de T-0017).
- Spawn: `enemy_safe_gap_tiles` 20 y el chunk 0 ya genera enemigos a partir de `safe_start_tiles + 20` (antes el chunk entero era zona segura).
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `scripts/world_generator.gd`, `scenes/enemies/*.tscn`, `resources/*.tres`, `docs/ui.md`, `docs/world.md`, `docs/items.md`, `docs/enemies.md`. Sin commit.

## 2026-11-03 · `buffy` · Arranque, drops raros y dificultad (T-0020)

- Caída: el "bugeo" era la cámara. `_park_camera()` movía la `Camera2D`, pero es **hija del jugador**: el parqueo viajaba con él (el jugador se quedaba clavado cerca del borde superior) y al activar `camera_follow_enabled` a los 200 px la vista saltaba ~270 px, que es lo que se veía como tirón. Fuera parqueo, fuera `follow_after_px`: la cámara sigue desde el primer frame. Altura 2200 → 520 px (~1,7 s) porque eran 7 s de cielo vacío; `max_seconds` 6 s evita dejar el control bloqueado.
- Drops: `coin_drop_chance` 45 % (1 moneda), `item_drop_chance` 30 %, `rare_loot_weight` 0.25 y `coins_per_chunk` 2. `loot_table` se construye entera en `_build_loot_table()` (moneda + pool del preset si lo hay).
- Objetos originales: `DROP_ITEMS` eliminado (era lo único que los usaba en el loot), fuera del debug de `inventory.gd` y borrados los nodos `drop_pocion_cura`/`drop_pocion_stamina` de `game.tscn` con sus `ext_resource`. Los `.tres` siguen en `resources/`, sin referencias.
- Dificultad: `health_multiplier` 1.35 y `attack_multiplier` 1.25 en `EnemyBase._ready()`, después de que los hijos y las escenas hayan fijado sus stats. Cubre también proyectiles porque usan `base_attack`.
- Densidad: base `[3, 2, 2, 1, 1, 1, 1, 1]` × `_enemy_count_multiplier()` (chunks 0–1 al 50 %, +20 %/chunk, tope ×1.8). `floori` por tipo: 3 en los primeros, hasta 16 en los maduros.
- Slime a ×1.2 (el resto de los nuevos sigue a ×2).
- Bug encontrado por el barrido de rutas: los 11 `.tres` del compañero cargaban iconos de `res://assets/icons/`, que no existe en el repo; reapuntados a los recortes de 16×16 de `assets/items/iconos/` (moneda_oro para `codicia`). Ahora `grep assets/icons` en `resources/` da 0.
- Afectados: `scripts/world/fall_intro.gd`, `scripts/world_generator.gd`, `scripts/enemies/enemy_base.gd`, `scenes/enemies/slime.tscn`, `scenes/game.tscn`, `scenes/inventory/inventory.gd`, `resources/*.tres`, `docs/world.md`, `docs/enemies.md`, `docs/items.md`.

## 2026-11-03 · `buffy` · Voladores fuera, reparto y banda bajo montañas (T-0021)

- Fantasma y demonio fuera de `enemy_scenes` (escenas y scripts intactos) y anotados en `WorldGenerator.DISABLED_ENEMY_SCENES` para que la vuelta sea copiar dos líneas. Recuento base a `[4, 2, 1, 2, 2, 2]`: 13 por chunk, 6 en los chunks 0–1 y 16 con el tope ×1.8.
- Reparto: `_generate_chunk` ya no tira un `randi_range(min_x, max_x)` por enemigo. Monta `spawn_scenes` (un tipo por enemigo), calcula `slot_width = (max_x - min_x + 1) / total` y coloca al enésimo en el centro de su hueco ±25 %. El RNG se sigue consumiendo una vez por enemigo (aunque esté muerto), así que la semilla da las mismas posiciones.
- `MountainBase` en `scenes/game.tscn` (hijo de `mountains`, local y 62→400, `mouse_filter` IGNORE) con `#283D43` (`Color(0.157, 0.239, 0.263)`), y el del menú cambia de `#2D5052` a ese mismo color: la banda es la misma en menú y partida y `day_night.gd` la oscurece con el resto del nodo `mountains`.
- Documentados T-0020 y T-0021 en `docs/` y en el vault, y commit de toda la tanda (día/noche, menú, caída, 27 objetos, enemigos y ajustes de balance) sin push.
- Afectados: `scripts/world_generator.gd`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `docs/ui.md`, `docs/world.md`, `docs/enemies.md`, `vault/`.

## 2026-11-05 · `buffy` · KP5 inmortal, pasivas sin stack y caducidad de pickups (T-0022)

- Pedido por `humano-ruben`: KP5 alterna inmortalidad; pasivas que no se apilen ni se
  vuelvan a soltar una vez equipadas; pickups que parpadean a los 25 s vistos y se van
  a los 30 s, con borrado de seguridad a los 60 s desde el spawn; monedas excluidas.
- Afectados: `scripts/debug_tools.gd`, `scripts/player.gd`,
  `scripts/collectables/player_passive.gd`, `scripts/collectables/passive_items.gd`,
  `scripts/enemies/enemy_base.gd`, `item_pickup.gd`, `docs/items.md`, `docs/player.md`.
- Sin commit y sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente en el editor.

## 2026-11-05 · `buffy` · Biomas por bloque y más bosque rojo (T-0023)

- Pedido por `humano-ruben`: la transición de biomas pasa de chunks a bloques, con la
  transición tan ancha como un chunk; hay muy poco bosque rojo.
- `world_generator.gd`: bioma por bloque, ventana deslizante de 256 bloques para el
  color, bosques de fondo teñidos al cambiar de bloque, `biome_frequency` 0.12 y
  `biome_transition_tiles` (0 = un chunk). Pesos 0.6/0.4 en los `.tres`.
- `chunk.gd`/`chunk.tscn`: el césped ya no es un `TileMapLayer` teñido entero; se
  dibuja columna a columna con `GrassPaint`.
- Afectados: `scripts/world_generator.gd`, `scripts/world/chunk.gd`,
  `scenes/world/chunk.tscn`, `resources/world/biomes/pradera.tres`,
  `resources/world/biomes/bosque_rojo.tres`, `docs/world.md`.
- Sin commit y sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente en el editor.

## 2026-11-05 · `buffy` · Fondos tintables y terreno por bioma (T-0024)

- Pedido por `humano-ruben`: el bosque rojo se veía negro de fondo; regenerar pinos y
  montaña con solo la vegetación en gris claro y la punta de la montaña sin pintar; y
  que el bioma module el ruido Perlin (bosque rojo con alturas más marcadas).
- Assets: `pine1_gray.png`/`pine2_gray.png` regenerados y `mountain2_gray.png` nuevo
  (solo bosque teal, transparente en piedra/punta). Script de Python temporal, sin
  ficheros extra en el repo.
- `game.tscn`: pinos grises y `mountains/Sprite2DGreen`; `forest_tint_paths` incluye ese
  overlay. La piedra de la montaña sigue sin teñirse por bioma.
- `world_generator.gd`/`biome.gd`: modificadores de amplitud y frecuencia por bioma
  (bosque rojo 1.7/1.25) mezclados en la ventana de 256 bloques, con alturas float64
  deterministas en las costuras.
- Afectados: `assets/map/background/`, `scenes/game.tscn`, `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/biomes/bosque_rojo.tres`, `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit de la tanda al cerrar.

## 2026-11-05 · `buffy` · Gris medio y verde original en la pradera (T-0025)

- `humano-ruben`: el gris claro de T-0024 fue un error; bajarlo y que el bosque
  normal (pradera) recupere el verde de antes.
- Assets regenerados con gris `100 + 0.35 × max(R,G,B)` (~113–129).
- Nuevo `Biome.forest_color` (solo fondos): pradera `(0.233,0.388,0.388)` = verde
  original `(27,45,45)` sobre el gris 116; bosque rojo `(1,0.32,0.28)`.
- `_biome_tint_at_tile()` usa `forest_color`; el césped sigue con `grass_color`.
- Afectados: `assets/map/background/*_gray.png`, `scripts/world/biome.gd`,
  `scripts/world_generator.gd`, `resources/world/biomes/*.tres`, `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 · `buffy` · Un tono por capa de fondo (T-0026)

- `humano-ruben`: los tres fondos salían del mismo color con T-0025; antes cada
  capa era más oscura que la siguiente. Que se diferencien en todos los colores.
- Gris calibrado por capa: pino cercano 92, pino lejano 116, montaña 172/211.
  Con `forest_color` de pradera devuelven los tonos originales de cada capa.
- Bosque rojo: mismos escalones, `(92,29,26)` < `(116,37,32)` < `(172,55,48)` <
  `(211,68,59)`.
- Sin cambios de código: solo assets y `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 · `buffy` · Nieve separada, bioma de nieve y ambiente (T-0027)

- `humano-ruben`: la punta de nieve salía teñida; separarla y ponerla encima,
  añadir bioma de nieve, suavizar el relieve rojo, aplanar un poco la pradera y
  meter hojas rojas / copos de nieve.
- Causa: `mountain2_gray.png` se regeneró con toda la montaña; el overlay está
  en `forest_tint_paths` y teñía piedra y nieve. Ahora solo el bosque.
- `mountain2_snow.png` + `Sprite2DSnow` encima; `Biome.rock_color` +
  `rock_tint_paths` para la piedra (gris solo en nieve).
- `nieve.tres`: césped (0.93,0.96,1), bosque (0.82,0.88,0.96), 2 esqueletos +
  2 arqueros + 1 lobo, peso 0.2. Pesos 0.55/0.3/0.2.
- Terreno: rojo 1.35/1.1; pradera 0.95.
- `biome_particles.gd`: hojas (28) y copos (220) con texturas generadas en código.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 · `buffy` · FX de combate y feedback de HUD (T-0028)

- `humano-ruben`: añadir muchas mejoras de partículas y UX.
- `scripts/fx.gd` + nodo `fx` (grupo `fx`): chispas de golpe, estallido de
  muerte, polvo al saltar/aterrizar/correr, chispas de moneda/objeto/curación,
  números flotantes, sacudida de cámara y flash rojo.
- HUD: pop del contador de monedas y latido de la barra bajo el 30 % de vida.
- Biome particles: fundido de 0,4 s al entrar/salir y viento lateral.
- Enganches en player, enemy_base, coin, item_pickup y biome_particles.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 · `buffy` · Polvo a los pies, sangre y moco (T-0029)

- `humano-ruben`: el polvo de correr/saltar salía del ombligo, el moco solo del
  centro y la muerte de los enemigos se quedaba corta.
- `scripts/player.gd`: `_feet_offset()` toma la mitad inferior de
  `CollisionShape2D` (16×54 px) y las tres llamadas de polvo emiten a ras de
  suelo; `dust()` baja a gravedad 240 y radio 4.
- `scripts/collectables/moco_emitter.gd`: emisión en caja de 14×48 px que cubre
  la hitbox, en vez de esfera de radio 8 en el centro.
- `scripts/fx.gd`: `_burst()` acepta gravedad, radio, spread y alineación a la
  velocidad; `enemy_death()` lanza 4 capas de sangre (32+26+14+8 partículas,
  gota 2×5 con estela) y `shake(1.4, 0.12)`.
- F5 pendiente; commit al cerrar.

## 2026-11-05 · `buffy` · Polvo del bioma, parry y física de pickups (T-0030)

- `humano-ruben`: el polvo no reflejaba el color del césped, faltaban efectos al
  parrear y las monedas/objetos no tenían física visible.
- `scripts/fx.gd`: `dust()` consulta `WorldGenerator.biome_at_world_x()` y usa
  `grass_color.lightened(0.35)`; nuevo `parry()` con chispas blancas/doradas,
  `¡PARRY!`, `shake(1.2, 0.1)` y `damage_flash()` con color/alfa opcionales.
- `scripts/player.gd`: `parry_window` 0,18 s al levantar la guardia; el golpe
  frontal dentro de la ventana se para con `fx.parry()` y consume la ventana.
- `scripts/collectables/coin.gd`: gravedad 900, raycast al suelo con reintentos,
  rebote 0,4 y vaivén de 1 px. `world_generator`: `coin_spawn_height` 40 px.
- `item_pickup.gd`: `drop_hop` 150 px/s al aparecer.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 · `buffy` · Parry retocado y estadísticas (T-0031)

- `humano-ruben`: el parry iba raro, había que cambiar su stamina y faltaban
  stats (velocidad de ataque, daño/prob. crítico, velocidad, suerte) que se
  vieran siempre a la izquierda sin molestar.
- `scripts/player.gd`: `parry_window` 0,2 s + `parry_cooldown` 0,3 s (no se
  rearma spameando), `parry_stamina_refund` 30 al acertar, `fx.parry_ready()`
  al abrir la ventana y `_apply_damage()` devuelve si el golpe llegó para no
  empujar nunca con la guardia puesta.
- Stats nuevas: `attack_speed` (escala la animación de ataque), `crit_chance`
  0,05, `crit_damage` 2.0 y `luck` 0, con métodos `add_*` y crítico base en
  `_deal_damage()`. `enemy_base.take_damage()` reenvía `critical` a
  `fx.enemy_hit()` y `_luck_drop_bonus()` mete la suerte en el loot.
- Panel `UILayer/StatsPanel`: `GridContainer` de 2 columnas en (5, 26), fuente 9,
  alpha 0,6, refresco por `_stats_dirty` (no cada frame).
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 · `buffy` · Daño en el panel y ambiente horizontal (T-0032)

- `humano-ruben`: faltaba la stat de daño, el panel chocaba con las monedas y
  las partículas de ambiente dejaban huecos al derivar de lado.
- `scripts/player.gd`: fila `Daño` (`hitbox_damage`) y panel movido a (5, 82),
  por debajo de la línea de monedas (y≈63); 6 filas y refresco por `_stats_dirty`.
- `scripts/world/biome_particles.gd`: `emission_rect_extents.x` de `view.x × 0,6`
  a `× 1,2` y cantidad al doble (56 hojas, 440 copos) para mantener densidad.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-06 · `buffy` · Bóveda de ideas

- Creado `vault/ideas.md` a partir de las notas de `humano-ruben`: personaje,
  enemigos, DOT/estados, objetos, tienda y biomas, con estado
  (`hecho`/`parcial`/`idea`/`por definir`) y las dudas abiertas agrupadas.
- 17 pasivas ya están implementadas y en `EnemyBase.PRESET_POOLS`; los biomas
  existentes son pradera, bosque rojo y nieve; no hay tienda ni sistema de efectos.
- Detectado que `DISABLED_ENEMY_SCENES` no se usa y los biomas aún listan fantasma
  y demonio: conviene comprobarlo en F5.
- Registrado en el índice de `vault/README.md` y enlazado desde `roadmap.md`.
  Sin cambios de código ni tickets nuevos.

## 2026-11-06 · `buffy` · Entrega 2

- Creado `vault/entrega-2.md` (catalán, para Google Docs): resumen, cambios
  desde la entrega 1, explicación del cambio de herramientas (OpenCode →
  FreeBuff y Gemini Chat â†’ OpenCode) y funcionamiento del vault entre IAs.
- Recalca los tres próximos objetivos (texturas de objetos, estructuras y
  boses, objetos y mecánicas) y justifica la reestructuración como causa del
  menor progreso visible. Sin cambios de código.

## 2026-11-06 · `buffy` · Sacudida de cámara y encuadre (T-0033)

- `humano-ruben`: tras el primer golpe la cámara se centraba en el jugador y no
  volvía al encuadre del arranque.
- Causa: `scripts/fx.gd` escribía `camera.offset` para la sacudida y al acabar
  lo ponía a `Vector2.ZERO`, borrando el `(60, -70)` de `scenes/player.tscn`.
- `scripts/fx.gd`: `_camera_base_offset` se captura al iniciar la sacudida (solo
  si no hay otra activa) y se restaura al expirar; el temblor va sumado encima.
- `docs/fx.md` actualizado. F5 pendiente (regla de `AGENTS.md`).

## 2026-11-06 · `buffy` · Inventario al doble (T-0034)

- `humano-ruben`: la GUI del inventario quedó pequeña tras el gran cambio de
  tamaños; pide el doble solo en el inventario.
- Causa: el viewport pasó a 768×432 (T-0010) y la pantalla conservó las medidas
  de 384×216.
- `scenes/inventory/inventory_screen.tscn`: todo duplicado (ventana 744×380,
  márgenes, radios, bordes, separaciones, paneles, retrato, preview y fuentes).
- `scenes/inventory/inventory_screen.gd`: huecos 40×40, coleccionables 32×32 y
  `expand_icon`; el HUD sigue a 18×18.
- `docs/ui.md` actualizado. F5 pendiente.

## 2026-11-09 · `opencode-jorge` · Lobo menos agresivo (T-0035)

- Petición de Ruben: el lobo corre demasiado y no deja pelear.
- `scripts/enemies/werewolf.gd`: `charge_speed` 150, `charge_distance_scale` 0.4, `attack_recovery` 1.5 y recuperación quieto (sin persecución).
- F5 pendiente; ticket en `revision`.

## 2026-11-09 · `opencode-jorge` · Slime y lobo en el bosque (T-0036)

- Petición de Ruben: slime en el bosque y menos lobos.
- `resources/world/biomes/bosque_rojo.tres`: `enemy_counts` [1 lobo, 1 sapo, 1 demonio, 2 slimes].
- F5 pendiente; ticket en `revision`.

## 2026-11-09 · `opencode-jorge` · Loot por enemigo (T-0037)

- Ruben rechaza los presets compartidos: quiere tabla y probabilidad por objeto en cada enemigo.
- `LootEntry` nuevo y `item_drops` en `EnemyBase`; fuera `PRESET_POOLS`, `loot_preset`, `item_drop_chance` y `rare_loot_weight`.
- Cuatro escenas migradas (ogro, lobo, rana y slime). F5 pendiente; ticket en `revision`.

## 2026-11-09 · `opencode-jorge` · Corrección del loot (T-0037)

- Ruben aclara: una sola tirada para todos los coleccionables (probabilidades sumadas) y monedas siempre aparte, pudiendo soltar varias.
- `_drop_loot` separado en `_drop_coins` y `_drop_item`; elección del objeto ponderada por `drop_chance`.
- Docs y ticket actualizados. F5 pendiente.

## 2026-11-10 · `opencode-jorge` · Fuera skills (T-0038)

- Ruben quita las skills: el inventario queda con 3 consumibles y teclas 1/2/3.
- `Skills.gd` borrado; `SKILL_SLOTS`, `SkillsFlow` y `use_slot_4/5` fuera.
- `docs/items.md` pasa a catálogo completo (9 consumibles + 35 pasivas), todas en `falta textura`.
- F5 pendiente; ticket en `revision`.

## 2026-11-12 · `opencode-jorge` · Tope de pendiente en el terreno (T-0049)

- Reclamo T-0049 (petición de Ruben): paredes de 4 tiles en la seed 775344231 (tile 28227).
- `max_step_tiles` (1) en `world_generator.gd`: cada columna a Â±1 fila de la anterior, cadena cacheada por chunk; la columna compartida se hereda del vecino para no romper la costura. Fuera `_terrain_at_tile()`.
- Verificado con script headless desechable (seed 775344231, 28k tiles): escalón máximo 1 y costuras exactas; `game.tscn` arranca sin errores.
- `docs/world.md` y `changelog.md` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-12 · `buffy` · Terreno redondeado en vez de escalera (T-0050)

- Petición de `humano-ruben`: el tope de ±1 de T-0049 convirtió las laderas en una escalera
  antinatural (diagonales de un escalón por columna, tramos de hasta 51 columnas). Que se
  vean redondeadas, con paredes de 2 tiles y de 3 muy de vez en cuando.
- `scripts/world_generator.gd`: fuera `clampi(h, prev Â± max_step_tiles)`.
  `_build_shaped_heights()` + `_shaped_step()` sostienen la losa con
  `tread_hold_chance` (0.65, mitad a 2 tiles de desvío) y pegan pared de
  `max_step_tiles` (ahora 2), con 3 cuando sale `rare_step_chance` (0.06). La tirada es
  `_terrain_roll()` (hash de seed + columna), sin RNG que arrastrar entre chunks.
  `_clamped_*` renombrados a `_shaped_*`.
- Verificado con script headless desechable (seeds 12345 y 775344231, 28 200 tiles):
  máximo 3, 74–76 % de columnas planas, 14 % de 1 tile, 10–11 % de 2 y 0.2 % de 3;
  costuras exactas en 110 chunks y spawn plano. `game.tscn` arranca sin errores.
- `docs/world.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-12 · `buffy` · Elevaciones exageradas del bosque rojo (T-0051)

- `humano-ruben`: prefiere la generación anterior a la de T-0050 (demasiados suelos de 2
  tiles) y siguen saliendo elevaciones exageradas en algunos sitios.
- `scripts/world_generator.gd` revertido a T-0049 (`git checkout`): vuelve el tope de Â±1,
  sin `_shaped_step()`. T-0050 queda `cerrado` como revertido.
- Causa de las zonas raras: no era el ruido ni las costuras, sino los modificadores del
  bosque rojo (`terrain_amplitude_multiplier` 1.35 y `terrain_frequency_multiplier` 1.1).
  Con el tope de ±1 el suelo no puede seguir al ruido y fabrica rampas de un escalón por
  columna: 30–40 tiles de montaña y hasta 123 escalones seguidos.
- Medido en el generador real (40 000 tiles, seeds 12345/775344231/777): la frecuencia era
  la de las rampas (123 → 21–22 al bajarla) y la amplitud la de las montañas (relieve
  37–39 → 28–29). Con el bosque rojo en 0.95/1.0: peor ventana de 300 tiles 26 y tramos
  de 11–14 escalones.
- `bosque_rojo.tres` a 0.95/1.0 y `docs/world.md` actualizado con la regla "un bioma solo
  aplana". F5 pendiente; ticket en `revision`.

## 2026-11-12 · `buffy` · Barrera izquierda como montaña y debug de velocidad (T-0052, T-0053)

- `humano-ruben`: a la izquierda se veía el vacío; quería una gran montaña, escalable un
  poco al principio pero imposible de subir, para camuflar la barrera. Y el numpad
  cambia: KP7 mitad, KP9 doble sin límite y KP8 reset.
- `scripts/world/chunk.gd`: `paint()` acepta `left_heights` y pinta columnas en X local
  negativo (el `TileMapLayer` no tiene límites), con el tono de hierba de la columna 0.
- `scripts/world_generator.gd`: grupo `Left wall` (`left_wall_tiles` 56,
  `left_wall_climb_tiles` 2, `left_wall_step_rows` 4), `_left_wall_heights()` cacheado y
  solo en chunk 0. Empieza en `base_height`, sube 1 tile por columna dos veces y después
  4 filas por columna hasta `min_height`, donde se queda. Fuera de la cadena con tope.
- `_keep_player_inside_world()` pasa de parar en `TILE_SIZE` a parar en la última columna
  pintada (`-880 px`).
- Medido con script headless sobre `game.tscn`: 56 columnas de -56 a -1, la de -1 en fila
  49, subida máxima 4 filas, 10 tramos de 4, cresta plana en fila 5 desde -37; jugador
  forzado a -5000 px acaba en -880. 4 filas = 64 px > 41 px de salto.
- `scripts/debug_tools.gd`: fuera `SPEEDS`; `_speed` float con KP9 ×2, KP7 ×0.5 y KP8 a
  1.0, suelo `MIN_SPEED` 0.001; `game_speed` pasa a `start_speed`. Verificado enviando
  teclas al nodo: x1 â†’ x2 â†’ x4 â†’ x2 â†’ x1 â†’ x0.5 â†’ x0.25 y etiqueta `x0.25`.
- `docs/world.md`, `docs/player.md`, `README.md`, `changelog.md` y `estado.md`
  actualizados. F5 pendiente; ambos tickets en `revision`.

## 2026-11-12 · `buffy` · Viaje rápido sobre el terreno (T-0054)

- `humano-ruben`: KP4/KP6 no deben subir un número fijo de tiles respecto a la posición
  actual, sino dejar al jugador un poco por encima del terreno del destino.
- `scripts/world_generator.gd`: `ground_y_at(world_x)` devuelve la fila superior de la
  columna en píxeles; `_height_at()` ya resuelve los tiles negativos con
  `_left_wall_height_at()` (la cresta de T-0052 en la fila 5).
- `scripts/debug_tools.gd`: `teleport_lift_tiles` (10) fuera, entra
  `teleport_above_ground_tiles` (4); `_teleport()` calcula X destino, pone Y en
  suelo âˆ’ 4 tiles y llama a `refresh_chunks()` para que el terreno exista en el frame.
- Medido en `game.tscn` enviando teclas: hueco de 4.00 tiles tras KP6 desde el spawn
  (tile 50 â†’ 114.5) y otra vez (â†’ 178.5), 3.96 al volver con KP4 y 3.92 al caer sobre la
  cresta de la barrera izquierda (tile âˆ’52, fila 5).
- `README.md`, `docs/player.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente;
  ticket en `revision`.

## 2026-11-12 · `buffy` · Monedas arriba a la izquierda con icono (T-0055)

- `humano-ruben`: el contador de monedas sale debajo de las stats; lo quiere arriba a la
  izquierda con un icono de moneda.
- Causa: `UILayer/coins` tenía `anchors_preset = 15` (pantalla completa) con el texto
  centrado. En 768×432 caía en (10, 63), pero en un viewport mayor (pantalla completa
  adaptativa) baja con la pantalla y acaba sobre el panel de stats.
- `scenes/game.tscn`: `coins` a rect fijo (26, 26)–(120, 42), alineado a la izquierda y
  12 px; nodo nuevo `coin_icon` (TextureRect 16×16 en (6, 26)) con un `AtlasTexture` del
  primer frame de `assets/coins/MonedaD.png`. Se mantiene la ruta `UILayer/coins` porque
  `player.gd::_ensure_coins_ui()` la busca; el fallback de código usa el mismo rect.
- Medido con script headless en 768×432 y 960×540: label en (26, 26) 94×17 e icono en
  (6, 26) 16×16 en ambos; consumibles (4, 4)–(108, 22) y stats (5, 82) intactos; con
  `add_coin(7)` el texto pasa a "7" y el pop sigue.
- `docs/ui.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente; ticket en
  `revision`.

## 2026-11-12 · `buffy` · Auditoría de documentación (T-0056)

- `humano-ruben` pide actualizar toda la documentación y crear en el vault lo que falte
  (enemigos, drops, biomas, items…).
- Auditoría contra código: sets de enemigos por bioma (`pradera` 3 orcos + 3 slimes + 1
  sapo, `bosque_rojo` 1 lobo + 1 sapo, `nieve` 2 esqueletos + 2 arqueros + 1 lobo), 44
  `.tres` con icono, estadísticas de enemigos en `_init()` con ×1.35/×1.25, `item_drops`
  reales (orco 42 %, lobo/rana/slime 32 %) y caída de 260 px a 620 px/s.
- Reescritos `docs/enemies.md` y `docs/items.md`; nuevos `docs/biomes.md`,
  `docs/loot.md` y `docs/passives.md`; corregidos `docs/world.md` (ventana, biomas,
  caída), `docs/ui.md` (`DebugHint`), `docs/player.md` (stats 5, 82),
  `docs/historial.md` y `README.md` (controles 1-3, New Game, sin KP3).
- Vault: nuevo `vault/documentacion.md` (mapa + auditoría + huecos: audio, muerte,
  skills, progresión, jefe), índice en `vault/README.md`, totales y correcciones en
  `vault/pasivas/` (Maza +2, Colmillo +3, Piedra de oro +10 %).
- Verificado con grep/sed sobre escenas, `.tres` y scripts; sin tocar código, no hace
  falta F5. Ticket en `revision`.

## 2026-11-12 · `buffy` · Decoraciones de bioma (T-0057) y ramas por feature

- `humano-ruben` pide que cada feature vaya en su propia rama y se integre con PR, y que
  el mundo spawee `assets/map/decor` (2 arbustos, 2 árboles, 2 rocas) detrás del suelo, sin
  colisión, escala ni parallax, con el verde tintado por bioma.
- Vault: `README.md` estrena el flujo de ramas/PR (`feat/<slug>`, merge squash, `main` solo
  recibe merges); `AGENTS.md` recoge la regla y `estado.md` apunta a `feat/decor`.
- Código: `Biome.decor_colors` (array) y grupo **Decor** en `WorldGenerator`; cada sprite
  es el primer hijo del chunk (detrás de `Solid`/`GrassPaint`) y las copias grises
  `bush_1_gray.png`, `bush_2_gray.png` y `tree_gray.png` se generan dejando los troncos.
- Tres tintes por bioma: verdes en pradera, rojos/naranjas en bosque rojo y verdes fríos en
  nieve; rocas y árbol muerto no se tintan.
- Verificado con script headless; queda el F5 visual y el push/PR de la rama.

## 2026-11-12 · `buffy` · Decoraciones, segunda pasada (T-0057)

- Feedback de Ruben: todo más grande y muchos más árboles, con densidad y tipos por bioma; pradera con bastantes árboles y bosque rojo con muchísimos más (rojos, con naranjas y amarillos en menor cantidad); rocas al fondo; arbustos que se mueven y sueltan partículas al pasar.
- `Biome` gana `decor_per_chunk`, `decor_kinds`, `decor_weights` y `decor_color_weights`; el generador conserva sus arrays como fallback y resuelve los nombres (`decor_lookup`).
- Escalas 1.7–1.9 con `offset` en la base; rocas `z_index` −1 y orden de dibujo rocas → árboles → arbustos; nuevo `scripts/world/decor_prop.gd` para el bamboleo y las hojas, con `fx.leaves()` reutilizando el nodo `fx`.
- Comprobado headless: pradera 32 decorados (13 árboles), bosque rojo 52 (35 árboles; tintes 29/15/5), nieve 24, bases alineadas, 0 colisiones, rocas al fondo y bamboleo con 1 estallido de hojas. F5 pendiente.
- `feat/decor` publicada y [PR #1](https://github.com/TontonR/GodotSintesi/pull/1) abierta contra `main`, sin mergear. La PR incluye además los 3 commits locales de `main` que aún no están en `origin`.
- Afectados: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/decor_prop.gd`, `scripts/fx.gd`, `resources/world/biomes/*.tres`, `docs/decor.md`, `docs/biomes.md`, `docs/world.md`, `docs/fx.md`, ticket T-0057, `changelog.md`, `estado.md`, `roadmap.md`.

## 2026-11-12 · `buffy` · Decoraciones, tercera pasada (T-0057)

- Ruben: los troncos salían teñidos aunque el gris estaba bien; zonas vacías y zonas sobrecargadas; nieve con poca generación y 40% de árboles muertos; subir todo a git.
- Causa: `tree_gray.png` conserva el tronco marrón, pero el `modulate` del bioma multiplica el sprite entero. Ahora `_decor_texture()` genera y cachea una copia por textura + color y `_tint_foliage()` solo recolorea los píxeles verdes (hojas), dejando tronco, contorno y marrones intactos; `modulate` queda en blanco y `DecorProp.tint_color` da color a las hojas.
- Reparto: slots estratificados (un prop por slot, ±30% de jitter) y `decor_min_gap_tiles` = 3; densidades 20/26/10 por chunk y `Biome.decor_dead_tree_ratio` (nieve 0.4) convierte el 40% exacto de los árboles del chunk en muertos.
- Verificado headless: tronco idéntico al original con tinte rojo, hojas teñidas, rocas y árbol muerto sin tocar, caché reutilizada; separaciones mínimas 9/5/21 tiles; 20/26/10 props por chunk; nieve 15 vivos / 10 muertos = 0.40. F5 pendiente.
- Afectados: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/decor_prop.gd`, `resources/world/biomes/{pradera,bosque_rojo,nieve}.tres`, `docs/decor.md`, ticket T-0057, `changelog.md`, `estado.md`.

## 2026-11-13 · `buffy` · Nieve casi blanca y atravesar enemigos (T-0057 cuarta pasada, T-0058)

- Ruben: la vegetación de la nieve sale gris y, andando, se empuja a los enemigos; prefiere atravesarlos pero que atravesarlos duela.
- `resources/world/biomes/nieve.tres`: `decor_colors` pasa a `(0.98, 1, 1)`, `(0.88, 0.94, 0.99)` y `(0.78, 0.86, 0.94)` con los mismos pesos 3/3/2.
- Empuje: `slime.tscn`, `skeleton.tscn` y `archer.tscn` tenían `collision_mask = 3` (mundo + jugador) y su `move_and_slide()` los sacaba del solape; bajan a 1 como el resto.
- Daño de contacto en `scripts/player.gd`: `body_contact_damage` (5) y `body_contact_cooldown` (1 s por enemigo) con `intersect_shape` sobre la máscara 4 y `take_damage_from()` sin knockback (guardia/parry frontal y KP5 siguen valiendo).
- Afectados: `resources/world/biomes/nieve.tres`, `scripts/player.gd`, `scenes/enemies/{slime,skeleton,archer}.tscn`, `docs/decor.md`, `docs/biomes.md`, `docs/player.md`, `docs/enemies.md`, tickets T-0057 y T-0058, `changelog.md`, `estado.md`, `roadmap.md`.
- Verificado solo por inspección: F5 pendiente de empuje, daño de contacto y tono de la nieve.

## 2026-11-13 · `buffy` · Muerte definitiva y tres slots de guardado (T-0059, T-0060)

- Ruben: al morir no se debe revivir; pantalla de muerte y la run se acaba. Guardado en hasta 3 runs (slots) sobrescribibles. Recuerda fusionar las PR a `main`.
- `scripts/save_game.gd` pasa de un `user://savegame.cfg` a `user://run_slot_N.cfg` con `current_slot`, `slot_summary()`, `start_new_run()` y `delete_slot()`; se van `SAVE_PATH` y `has_save()`.
- Menú principal: fuera New Game/Continue; `Menu/Layout/Slots/Slot1…3` con `Play` (continúa o empieza run nueva con semilla) y `Erase`.
- Muerte: `Player.died` + `is_dead()`, `Game._on_player_died()` borra el slot, espera 1.4 s y abre `DeathScreen` (CanvasLayer 30) sin revivir; `save_run()` rechaza salud 0 y la pausa no guarda una run muerta.
- Afectados: `scripts/save_game.gd`, `scripts/game.gd`, `scripts/player.gd`, `scripts/ui/{main_menu,pause_menu,death_screen}.gd`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/ui/death_screen.tscn`, `docs/ui.md`, `docs/player.md`, tickets T-0059/T-0060, `changelog.md`, `estado.md`, `roadmap.md`.
- `gh` no está instalado en esta máquina: la PR #1 sigue abierta y hay que mergearla desde GitHub (o instalando `gh`) antes de que `main` reciba estas features.

## 2026-11-13 · `buffy` · Menú New Game / Continue / Load (T-0060, revisión de UX)

- Ruben: quería el menú anterior (New Game + Continue) y un botón Load que despliegue las partidas guardadas; Continue carga la última run cerrada.
- `scenes/main_menu.tscn`: vuelven `NewGame` y `Continue`, se añade `Load` y las tres filas de slot (Play/Erase) se mueven a `Menu/LoadDialog` con `Back` y Esc.
- `scripts/save_game.gd`: `latest_slot()` (mtime más reciente = última run cerrada) y `slot_for_new_run()` (primer slot libre o el más antiguo si los tres están llenos).
- `scripts/ui/main_menu.gd`: New Game → semilla → slot automático; Continue → `latest_slot()`; Load → diálogo con los tres slots, filas vacías deshabilitadas y Erase.
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/save_game.gd`, `docs/ui.md`, ticket T-0060, `changelog.md`, `estado.md`.
- Verificado por inspección; F5 pendiente (crear 3 runs, borrar una, Continue y cargar cada slot).

## 2026-11-13 · `buffy` · Arreglo de la pantalla de muerte (T-0059)

- Ruben: la pantalla de muerte no aparecía. Causa: el editor abierto reserializó `scenes/game.tscn` y se llevó el nodo `DeathScreen` y su `ext_resource`; `Game._on_player_died()` no lo encontraba y no mostraba nada.
- Arreglo: nodo devuelto a `game.tscn` y `Game._ensure_death_screen()` instancia `res://scenes/ui/death_screen.tscn` si la escena no lo trae (protege ante futuras reserializaciones del editor).
- Verificado con script headless desechable (`res://_death_check.gd`, borrado después): `dead=true`, `health=0`, `screen_visible=true`, `paused=true`, Godot exit 0 sin errores de script.
- Afectados: `scenes/game.tscn`, `scripts/game.gd`, `docs/ui.md`, ticket T-0059, `changelog.md`, `estado.md`.

## 2026-11-13 · `buffy` · Aviso de sobrescritura + contador de metros (T-0060, T-0061)

- Ruben: quería que al guardar sin hueco el juego avisara y pidiera qué run sobrescribir; contador de metros (bloques) arriba al centro; y que Load muestre monedas y metros en vez de la semilla.
- `SaveGame`: `has_free_slot()` y `first_free_slot()` (devuelve -1 si no queda hueco) sustituyen a `slot_for_new_run()`; `[run] meters` nuevo, con `SPAWN_X` (808) como fallback para slots viejos; `slot_summary()` expone `meters`.
- `WorldGenerator.meters_at(world_x)` (spawn 50×16+8); `UILayer/Meters` en `game.tscn`; `Game._process()` refresca el label solo al cambiar de bloque.
- Menú: Start arranca en el primer hueco o abre `LoadDialog` en modo sobrescritura (todo habilitado, `Erase` oculto, `Back` vuelve al diálogo de semilla); las filas muestran `M m · C coins`.
- Verificado: `--check-only` en world_generator/save_game/game/main_menu (exit 0) y script headless desechable (borrado) â†’ `start_m=0 label=0 m`, tras +160 px `10 m`. F5 pendiente.
- Afectados: `scripts/world_generator.gd`, `scripts/save_game.gd`, `scripts/game.gd`, `scripts/ui/main_menu.gd`, `scenes/game.tscn`, `docs/ui.md`, tickets T-0060/T-0061, `changelog.md`, `estado.md`, `roadmap.md`.

## 2026-11-13 · `buffy` · El parry perfecto aturde al lobo (T-0062)

- Ruben: el lobo quedó OP con el daño de contacto (atraviesa, golpea por la espalda donde no llega el escudo, corre más que tú y el contacto te desintegra). Pide aturdimiento de 0.5–1 s al pararle perfecto y que sea un poco más lento.
- Causa real: el lobo ya pega con su propio hitbox y el jugador le sumaba encima los 5 px de contacto genérico (13 + 5 cada 0.5 s).
- `EnemyBase.uses_custom_contact_damage()` (false por defecto); el lobo lo pone a `true` y `player._update_body_contact()` lo salta.
- `Player.parried(attacker)`: se emite al consumir la ventana de parry; el lobo se conecta una sola vez (grupo `player`, `_parry_connected`) y, si el atacante es él, entra en `STUN` con `parry_stun_time` 0.8 s, destello azulado y sin daño de contacto; en el aire espera a aterrizar y luego vuelve al aviso.
- `charge_speed` 150 â†’ 140: sigue superando el paseo (130) y queda por debajo del sprint (221).
- Verificado headless (script desechable borrado): parry de otro atacante no aturde, parry propio → `state=5` (STUN) 0.8 s, luego vuelve a embestir, `_contact_cooldowns` del jugador vacío con el lobo encima y `charge_speed=140`. `--check-only` en player/enemy_base/werewolf con exit 0. F5 pendiente.

## 2026-11-13 · `buffy` · Cimas blancas en la montaña nevada (T-0063)

- Ruben: en el bioma nevado la cima del fondo se oscurece en vez de verse blanca.
- Causa: `mountains/Sprite2DSnow` (`mountain2_snow.png`, la capa de nieve) no estaba en ninguna lista de tinte y su textura es blanco sucio (≈ 184, 172, 171) sobre un risco teñido de `rock_color` 0.75; el modulate solo multiplica, así que ningún tinte normal la aclaraba.
- Nuevo canal `Biome.snow_color` (blanco por defecto) + `snow_tint_paths` (`../mountains/Sprite2DSnow`) aplicado en `_update_biome_tint()` junto a forest/rock/base.
- `nieve.tres`: `snow_color = (1.55, 1.6, 1.65)` (por encima de 1, empuja la capa a blanco puro) y `rock_color` 0.75 â†’ `(0.92, 0.94, 0.98)`.
- Antes de tocar código compuse las tres capas en PIL para comparar variantes (actual / roca clara + nieve al 150 % / todo a blanco); se eligió la intermedia.
- Verificado headless (script desechable borrado): `snow_color=(1.55, 1.6, 1.65)`, `Sprite2DSnow` dentro de `_snow_tint_nodes` y el canal `"snow"` devolviéndolo; `--check-only` en world_generator/biome exit 0. F5 pendiente.

## 2026-11-13 · `buffy` · La capa de nieve no era la cima entera (T-0063, 2.ª pasada)

- Ruben: `mountain2_snow.png` estaba mal; la cima tiene dos colores y la imagen solo recogía el brillo (el más pequeño).
- Paleta real de `mountain2.png`: roca en tres tonos — brillo `184, 172, 171` (5.944 px), cara iluminada `161, 148, 147` (20.474 px) y cara de sombra `107, 108, 122` (13.136 px) — más dos teales de vegetación (`45, 80, 82`, `40, 61, 67`).
- La nieve antigua solo tenía el brillo. Regenerada con los tres tonos: blanco puro, `222, 230, 242` y `150, 162, 180`; la vegetación queda fuera (alpha 0). 39.554 px frente a 5.944.
- Con tres tonos, subir el modulate por encima de 1 los aplasta a blanco: `nieve.tres` pasa a `snow_color = (1, 1, 1, 1)` y el valor por defecto de `Biome.snow_color` es `(1, 1, 1, 0)` para que solo el bioma nevado muestre la capa (antes el prado y el bosque rojo tenían manchas blancas sueltas).
- Comparadas dos variantes compuestas en PIL (dejar la cara de sombra como roca vs. cubrirla); se elige cubrirla: es la lectura de "la cima entera" y la que pedía Ruben.
- Verificado: asset con los tres tonos en el PNG y en la textura importada, `--check-only` en `world_generator.gd`/`biome.gd`. F5 pendiente.

## 2026-11-13 · `buffy` · La cima conserva su color fuera de la nieve (T-0063, 3.ª pasada)

- Ruben: en los biomas no nevados la cima debe parecerse al color original de la imagen, con un mini toque del color de cada bioma.
- La capa de nieve se pintó blanca, así que hay que devolverle el tono del arte con el modulate: `Biome.snow_color` por defecto `(0.72, 0.66, 0.65)` multiplica los tres blancos y deja ≈ `184, 168, 166` donde el arte tenía `184, 172, 171`.
- `pradera.tres` `(0.715, 0.675, 0.625)` (verde tenue) y `bosque_rojo.tres` `(0.74, 0.65, 0.625)` (cálido tenue); `nieve.tres` sigue en `(1, 1, 1)`.
- Medido sobre los tres tonos con PIL: peor delta en prado y bosque rojo 12/255 (4,7 %); en nieve 98/255 (38 %), que es justo el salto a blanco.
- Verificado headless con script desechable (canal `snow` de los tres `.tres`) y `--check-only` en world_generator/biome. F5 pendiente.
- Confirmado con un probe que renderiza de verdad (captura del viewport, no `--headless`): el brillo del blanco con `snow_color = (0.72, 0.66, 0.65)` sale `184, 168, 166` en pantalla. El modulate multiplica en sRGB, así que la reconstrucción del tono original es exacta en la práctica y no hay que corregir por espacio de color.

## 2026-11-13 · `buffy` · El lobo se congela y siempre repite embestida (T-0064)

- Ruben: el lobo se queda quieto para siempre tras perseguirte; y al salir del stun debería poder correr o saltar.
- Causa: el `match _state` de `_update_behavior()` no tenía rama `RECOVER`; `_process_recovery()` existía pero nunca se llamaba, así que tras la primera embestida o salto el estado se quedaba congelado y su temporizador (el que devuelve a `WINDUP` o a vagar) no corría nunca.
- Arreglo: rama `State.RECOVER` añadida al `match`.
- Stun: `stun_jump_chance` 0.5 y `_stun_next_attack` (-1 ciclo normal, 1 embestida, 2 salto) que `_launch_attack()` consume una vez; se limpia al volver a vagar. Antes el final del stun siempre reembestía porque el contador 2 + 1 no cuenta el stun.
- Verificado headless: `RECOVER` a 0 pasa a `WINDUP`, 40 stuns reparten 16 embestidas / 24 saltos, y la intención forzada acaba en `CHARGE`/`JUMP`. `--check-only` sin errores; F5 pendiente.

## 2026-11-13 · `buffy` · Catálogo de enemigos e items con estado y skills (T-0065)

- Ruben: faltaba una vista de conjunto de enemigos (drops con probabilidad, stats, mecánicas)
  y de objetos, con una casilla de estado y fichas detalladas conectadas entre sí.
- Nuevo `vault/enemies.md` (lista de los 8) + `vault/enemies/<slug>.md` (stats base â†’ finales,
  IA, tabla de drops con enlace al objeto, spawn y checklist de F5). Todos en `por revisar`;
  fantasma y demonio marcados como inalcanzables.
- Nuevo `vault/items.md` (44 objetos) + `vault/items/<slug>.md`, generados desde `resources/*.tres`
  y los `item_drops` de las escenas: 9 consumibles, 35 pasivas, 17 con drop. Todos en
  `por asignar textura` (el icono existe, es provisional). Totales: orco 42 %, lobo/rana/slime 32 %.
- Skills `estado-enemigos` y `estado-items` en `.opencode/skills/` con el vocabulario de estados,
  dónde mirar, cuándo actualizar y trampas; `.agents/skills/` tiene la entrada para Freebuff.
- Trampa del generador: en `[ext_resource ... uid="uid://..." path="..." id="..."]`, el regex
  `id="..."` casa también dentro de `uid="..."`; hay que anclar con `\bid=`. Con eso se resolvieron
  los 44 iconos y las 4 tablas de loot (antes salían `1_tex` y faltaba Wolf Fang).
- Sin cambios de código ni de escenas; verificación de enlaces y conteos, sin F5.

## 2026-11-13 · `buffy` · Biomas más cortos, estamina y monedas (T-0066)

- Ruben: biomas demasiado largos, estamina que se agota enseguida y monedas que
  aparecen bajo el suelo.
- Biomas: `min_biome_tiles` 1024 → 512 y `max_biome_tiles` 4096 → 2048 (de 4–16 a
  2–8 chunks); la transición de 256 tiles sigue cabiendo en el tramo mínimo.
- Estamina: carrera 7 + 6/s y guardia 10 + 12/s (antes 10 + 10/s y 15 + 20/s).
- Monedas: `coin.gd` lanza el rayo de suelo desde 64 px arriba, así un drop nacido
  dentro del tile detecta la superficie y sale; antes se asentaba enterrado.
- Docs `world`/`biomes`/`player`/`loot` actualizados. Sin Godot ni commit; F5 pendiente.

## 2026-11-13 · `buffy` · El salto no corta la carrera (T-0067)

- Ruben: saltar corriendo frenaba y al aterrizar se pagaba otra vez la entrada de carrera.
- `_update_stamina()` apagaba `_is_running` al despegar; sin el multiplicador, `move_toward`
  bajaba la X a 130 en el aire, y la rama de entrada volvía a cobrar `run_initial_cost`.
- Ahora la carrera solo se corta al soltar Shift, guardar, atacar o quedarse sin estamina;
  el drenaje sigue en el aire. Docs de player al día. Sin Godot; F5 pendiente.

## 2026-11-13 · `opencode-jorge` · Iconos de consumibles y tiers de pociones (T-0069)

- Ruben confirma el mapa de sprites y pide aplicar el rework: vida/estamina en 20/50/100.
- 9 `.tres` de consumibles actualizados (nombre, efecto, icono, `id`); `Vital Essence` pasa a `Vigorizing Pie` y `Mucus Heart` a `Mucus Essence`.
- Rutas de `.tres` intactas para no romper saves; `pocion_mocos` usa `assets/items/Icon19.png` (aun sin `.import`).
- `docs/items.md` y preview `docs/pociones-antes-despues.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-13 · `opencode-jorge` · Iconos de pasivas pendientes (T-0070)

- Ruben pide asignar sprites parecidos a las 34 pasivas que seguian con iconos provisionales o genericos.
- Cada pasiva usa un `assets/items/item###.png` distinto: amuletos con colgante, anillo, armaduras, botas, garras, etc.
- `Focus` no existe y no se crea; `Third-Hit Projectile` no estaba en la lista y conserva `magicW`.
- `docs/items.md` y preview `docs/pasivas-antes-despues.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-13 · `opencode-jorge` · Correcciones de iconos de pasivas (T-0071)

- Ruben corrige T-0070: Light Armor `item221`, Heavy Armor `item226`, Greed `item169`, Wolf Fang `Icon34`, Iron Heart `item199`, Wolf Claws `Icon12`, Mucus `item310`, Wolf Pelt `item202`, Light Feet `item276`.
- `cazador` pasa a `Hunter's Faith`; `pulso_vampirico` pasa a `Sanguine Ruby` con `Icon29` copiado a `sanguine_ruby.png`.
- `docs/items.md` y preview `docs/pasivas-cambios-2026-11-13.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-17 · `opencode-jorge` · Sincronizar el vault tras el F5 (T-0068)

- Ruben probó durante días todo lo que estaba en `revision` y funciona. Cierro los 52
  tickets verificados, T-0001 como absorbido y T-0002 como descartado (no hay skills).
- Corrección de diseño: inventario = consumibles (1/2/3, ampliables) + coleccionables con
  pasiva siempre activa o condicional; **no hay armas ni las habrá**.
- `ideas.md`, `docs/items.md`, `roadmap.md` y `estado.md` al día. `mutant_toad.tscn`
  revertido y `.obsidian/` ignorado.
- Sin Godot ni commit: solo docs y `.gitignore`. T-0068 queda en `revision`.

## 2026-11-17 · `opencode-jorge` · Inventario legible y slots fijos (T-0072)

- Ruben: el inventario es feo, el texto del objeto es enorme y con textos largos el HUD
  se estira; los slots de consumibles se adaptan a la textura y debería ser al revés.
- `inventory_screen.tscn`: fuentes 20/18/18 -> 15/12/12, cabeceras 13, página 11, icono
  de preview 128 -> 96 y `clip_text` en la descripción (su altura mínima empujaba la
  ventana de 248 a 404 px).
- `inventory_slot.tscn`: `expand_icon = true`; fuera el `expand_icon` que ponía
  `inventory_screen.gd` a mano. Comprobado headless: 32×32 y 16×16 dan slot 18×18 (HUD) y
  40×40 (inventario).
- `vault/items/*.md`: tabla de valores regenerada desde los `.tres` (había fichas con los
  valores viejos de poción) y el pendiente de textura pasa a icono asignado + F5.
- `docs/ui.md` y `vault/items.md` al día. Sin F5.

## 2026-11-17 · `opencode-jorge` · Editor web de objetos (T-0073)

- Ruben: programa HTML para ver y editar `vault/items`; landing con los 44, editor de
  nombre/habilidades/textura y filtro por estado; al guardar debe quedar claro que el
  cambio no está en el juego.
- Servidor local `vault/items-editor/server.py` (stdlib, 127.0.0.1) con `/api/items`,
  `/api/items/<slug>` (GET/POST) y `/assets/` para los iconos; front en HTML/CSS/JS sin
  dependencias.
- Guardar reescribe ficha y catálogo, pone el estado `en proceso` y añade el pendiente
  "Aplicar los cambios de esta ficha en el `.tres` y en el juego"; el `.tres` no se toca.
- Probado con `--root` sobre una copia: carga de 44 objetos, 6 estados, guardado y
  formateo del pendiente. UI sin abrir en navegador.

## 2026-11-17 · `opencode-jorge` · Editor de objetos arreglado (T-0073)

- Ruben: el editor "parece que el CSS no carga" y no se ven las imágenes. Causa real: el
  servidor mandaba `style.css` y `app.js` como `text/plain` (el navegador descarta la hoja
  de estilos) y las filas del catálogo pedían `/items/x.png` en lugar de `/assets/items/x.png`.
- Servidor: MIME por extensión, rutas relativas en `index.html`, `/style.css` y `/app.js`
  también en la raíz (así se ve algo aunque se abra el fichero a pelo).
- Datos: la landing ahora sale de `vault/items/*.md`, con el catálogo solo como respaldo
  para filas sin ficha; `?slug=` y visor del `.md` guardado; el selector de estado arranca
  en `en proceso`.
- Comprobado con Chrome headless sobre el repo real: 44 objetos, 44 iconos a 200 y CSS
  `text/css; charset=utf-8`.

## 2026-11-17 · `opencode-jorge` · Editor: estado real y valores avanzados (T-0073)

- Ruben: el estado aparece siempre "en proceso" y no tiene sentido editar valores del
  `.tres` en el editor (los `.tres` son del juego).
- Estado: fuera el desplegable que arrancaba en `en proceso`; ahora se pinta el estado
  real de la ficha y el servidor fuerza `en proceso` al guardar.
- Valores del recurso: dentro de "Opciones avanzadas" (cerrado), con nota de que son la
  tabla copiada de la ficha y que el editor no lee el `.tres`.

## 2026-11-17 · `opencode-jorge` · Editor: alta/borrado, estado y pendientes (T-0073)

- Ruben: poder añadir y borrar objetos; el estado tenía que cargarse bien, no
  desaparecer; y un script de pendientes para que el agente sepa qué tocar en Godot.
- Estado: desplegable con el estado real de la ficha. Regla: si el contenido cambia y el
  estado no, se guarda `en proceso` (lo decide el cliente, el servidor obedece).
- Alta: plantilla de ficha (tipo consumible/pasiva, calidad, textura) + fila insertada en
  orden alfabético en `vault/items.md`. Borrado: ficha + fila; el `.tres` nunca se toca.
- `pendientes.py`: sin dependencias, importa el parseo del `server.py`, compara ficha y
  `.tres` y lista solo diferencias; probado con un `.tres` cambiado y con uno que falta.
- Descubierto y arreglado: `colgante_hierro.md` tiene la tabla alineada con espacios y el
  parser la dejaba vacía (el objeto no se podía editar).

## 2026-11-17 · `opencode-jorge` · Nuevos objetos de ideas.md (T-0054)

- Ruben aprueba las 4 tandas y los valores propuestos; `Fragmento` queda fuera.
- Se crean los 14 objetos de arquero, esqueleto, fantasma y demonio, con sistemas nuevos para arco, invulnerabilidad, teleport, saltos, rata y DOT.
- Se añaden al `item_drops` de `archer.tscn`, `skeleton.tscn`, `ghost.tscn` y `demon.tscn`.
- Ficheros: `scripts/collectables/*.gd`, `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `resources/*.tres`, `scenes/collectables/player_arrow.tscn`, escenas de enemigos y docs.

## 2026-11-17 · `buffy` · Abierto T-0074: estructuras por chunk

- Abierto [T-0074](tickets/resueltos/T-0074-estructuras-por-chunk.md) a petición de Ruben: que se
  puedan **añadir estructuras** (como recurso `.tres` o escena) a un bioma y que el
  generador decida por chunk si salen, **con la semilla** como fuente del reparto.
- Rama `feat/estructuras-chunk` sale de `main`; de momento **solo el ticket**, sin código
  ni arte: el prototipo usará un placeholder cantoso.
- Ficheros previstos: `scripts/world/structure.gd` (nuevo), `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/structures/`, `docs/world.md`, `docs/biomes.md`.
- Dudas en el ticket: colisión (no en el prototipo), textura vs escena y estructuras que
  crucen chunks (fuera de alcance).

---

## 2026-11-18 · `opencode-jorge` · T-0074: estructuras por chunk implementadas

- Continúo el [T-0074](tickets/resueltos/T-0074-estructuras-por-chunk.md) abierto por `buffy` a
  petición de Ruben: `WorldStructure` + 2 `.tres` de prueba con placeholder, roll por chunk
  con la semilla, colocación con márgenes/separación y el bioma decidiendo cuántas y cuáles.
- Ficheros: `scripts/world/structure.gd` (nuevo), `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/structures/*.tres`,
  `assets/map/structures/*.png`, `resources/world/biomes/pradera.tres` y `bosque_rojo.tres`,
  `docs/world.md`, `docs/biomes.md`.
- Desvío: el número por chunk vive solo en el bioma (no en el recurso). Ticket en `revision`,
  pendiente de F5; sin commit todavía.

## 2026-11-18 · `opencode-jorge` · T-0074: una tirada por estructura (decisión de Ruben)

- Ruben cambia el modelo: **no** una estructura por chunk, sino una tirada
  independiente por estructura y chunk, con probabilidad por bioma. Un chunk puede no
  tener ninguna o tener todas, nunca dos de la misma.
- `Biome`: fuera `structures_per_chunk` y `structure_weights`, entra `structure_chances`.
  `WorldStructure` pierde `weight` (el bioma es la única fuente de probabilidades).
- Pradera torre 15 % / ruina 25 %, bosque rojo ruina 30 %, nieve nada.
- Se documentan en `vault/ideas.md` § 5.1 los tres tipos de estructura (sprite único,
  generación a bloques y explorable) con dificultad y estimación en horas.
- Ficheros: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/structure.gd`,
  `resources/world/biomes/{pradera,bosque_rojo}.tres`, `resources/world/structures/*.tres`,
  `docs/world.md`, `docs/biomes.md`, ticket T-0074.

## 2026-11-18 · `opencode-jorge` · Super planning de estructuras y tienda al 2026-12-11

- Ruben recalibra estimaciones (sprite ~1 h, bloques 4–8 h, explorable 15–30 h) y fija el
  orden práctico: **tipo 2 (bloques) primero**, el tipo 1 cae de paso y el 3 se apoya en el 2.
- Reparto: **Rubén** estructuras y tienda; **Jorge** enemigos/objetos nuevos y arte
  (texturas y sonidos); agentes por ticket.
- Nuevo [`planning-estructuras.md`](planning-estructuras.md): tipos, calendario con hitos
  24 nov / 1 dic / 8 dic / 11 dic, backlog T-0075…T-0085 con estimaciones, ruta crítica,
  decisiones pendientes (tienda), recortes y definición de "hecho".
- Roadmap P1 lista los tickets previstos sin abrir; se crean al arrancar cada fase.

## 2026-11-19 · `opencode-jorge` · Debug: loadout T-0054 y muñeco inmortal (T-0074)

- Ruben pide un botón para aplicarse los 14 objetos nuevos y un enemigo inmortal al
  inicio que no haga nada, para poder probarlos sin depender del loot.
- Se añade un botón de debug que limpia inventario/pasivas y equipa las 11 pasivas y
  los 3 consumibles de T-0054.
- Se añade `TrainingDummy`, instanciado cerca del spawn: inmortal, sin IA, sin ataque,
  sin daño de contacto y sin loot.
- Ficheros: `scripts/debug_tools.gd`, `scenes/inventory/inventory.gd`,
  `scripts/enemies/training_dummy.gd`, `scenes/enemies/training_dummy.tscn`, docs.

## 2026-11-19 · `opencode-jorge` · Quemaduras visibles y arco periódico (T-0075)

- Ruben: las quemaduras no se notan y la flecha del arco casi no se ve ni acierta; prefiere
  que el arco dispare cada cierto tiempo.
- Quemaduras: 20 % del golpe/s con mínimo 1 dps, tick naranja + brasas y DOT activo en el
  muñeco de pruebas.
- Arco: 0.25 s hasta la primera flecha y luego una cada 0.6 s mientras se mantiene; toque
  corto sigue siendo melee.
- Flecha: sprite a 1.25, orientación corregida, hitbox 26×10 y barrido por raycast.
- Ficheros: `scripts/player.gd`, `scripts/fx.gd`, `scripts/enemies/enemy_base.gd`,
  `scripts/collectables/{BowPassive,AshesPassive,PenaPassive,player_projectile}.gd`,
  `scenes/collectables/player_arrow.tscn`, `resources/{arco_basico,cenizas_sufrimiento,pena}.tres`, docs.

## 2026-11-19 · `opencode-jorge` · Arco con lock-on y Códice con velocidad (T-0075)

- Ruben: fuera el ataque mantenido; el primer enemigo golpeado queda fijado y el arco le
  dispara solo. El Códice del bromista cambia el knockback por velocidad apilable.
- Arco: `_deal_damage()` llama a `BowPassive.lock_target()`; `on_update()` dispara cada
  0.6 s al objetivo. Golpear a otro enemigo reapunta y el clic izquierdo siempre es melee.
- Códice: `PlayerProjectile` emite `hit_enemy`; cada impacto da +5 % de velocidad 3 s,
  máximo 3 stacks (+15 %). `player.gd` aplica el bonus temporal en `_physics_process`.
- Ficheros: `scripts/player.gd`, `scripts/collectables/{BowPassive,TricksterCodexPassive,player_projectile}.gd`,
  `resources/{arco_basico,codice_bromista}.tres`, docs y T-0054/T-0075.
---

## 2026-11-19 · `opencode-jorge` · T-0075: estructuras por bloques (tipo 2)

- Primera prueba del tipo 2: `WorldStructure.pattern` (rejilla de `#`) pintada como
  bloques grises de prueba de 16 px, sin colisión, detrás del decor.
- `ruin_test.tres` pasa a patrón 8×5; cada columna apoya en su propio suelo, así que la
  ruina sigue el relieve en vez de flotar.
- Ficheros: `scripts/world/structure.gd`, `scripts/world/block_structure.gd` (nuevo),
  `scripts/world_generator.gd`, `resources/world/structures/ruin_test.tres`,
  `docs/world.md`. Ticket T-0075 en `revision`, sin commit.

## 2026-11-19 · `opencode-jorge` · T-0075: atlas claro/oscuro y bloques sólidos

- Arte propio en `assets/map/structures/ruin_tiles.png` (claro) y `ruin_tiles_dark.png`
  (oscuro, derivado ×0.38/0.44/0.52): 8×2 tiles de 16 px con variedad de tono y musgo.
- La ruina son dos capas: muro oscuro de fondo (`back_texture`, z −1, índice 0 del chunk)
  y pocos bloques claros delante (`tile_texture`, z 0, `front_chance` 0.12 en las 2 filas
  bajas) con `StaticBody2D` en la capa 1, una caja por tramo horizontal.
- `BlockStructure` pinta del atlas con índice por hash de celda (mismo en cada recarga) y
  usa tiles con musgo cuando no hay bloque encima. `block_color` queda de reserva.
- Generador: `vault/estructuras/make_tiles.py` (escribe los dos PNG y el preview).
- Sin commit; falta F5.

## 2026-11-19 · `opencode-jorge` · T-0075: texturas mate y sólidos solo en el suelo

- Texturas rehechas: mismo estilo de bloques + ladrillos que funcionaba, pero **mate**
  (fuera la línea de brillo) y con más color (piedra gris/fría/cálida/verde, ladrillo
  gris/cálido/frío/oscuro/con musgo, coronación de ladrillo con musgo). La pared usa
  sobre todo ladrillo; la piedra queda de acento.
- Generación: los bloques con hitbox ya no están en las 2 filas bajas al azar. Solo hay
  dos casos, ambos en la fila de suelo: piedras sueltas sobre un bloque de pared
  (`front_chance` 0.25) y vigas de soporte que rellenan los huecos bajo el muro
  (`support_chance` 0.6). Nada flota y todo se puede saltar.
- `BlockStructure.cell_tiles` permite fijar el tile por celda (la capa de delante elige
  entre piedra y viga); el muro sigue con hash de la celda y coronación con musgo.

## 2026-11-19 · `opencode-jorge` · T-0075: texturas según la referencia

- Atlases rehechos al estilo de la referencia: ladrillo teal muy oscuro con junta verde
  (dos variantes) y bloques de pizarra chunky en grande/largo/pequeño, claro/oscuro y con
  musgo. Sigue siendo mate.
- La pared es solo ladrillo; la fila de suelo del muro pinta piedra con musgo
  (`FOUNDATION_TILES`), como la franja de la referencia. Los sólidos de delante usan
  `STONE_TILES` y los soportes `SUPPORT_TILES`.
- `BlockStructure.cell_tiles` acepta -1 = elegir ladrillo por hash.

## 2026-11-19 · `opencode-jorge` · T-0075: fondo solo de ladrillo

- La pared de fondo ya no pinta piedra: todas las celdas son ladrillo (`WALL_TILES`);
  los bloques 8-13 (piedra grande/larga/pequeña, clara y oscura, con musgo) se quedan en
  el atlas y solo los usa la capa de delante con colisión.
- `_blocks_cells()` deja de devolver `cell_tiles` para el fondo; `FOUNDATION_TILES`
  eliminado. `BlockStructure.cell_tiles` sigue para la capa sólida.

## 2026-11-19 · `opencode-jorge` · T-0075: fuera decor dentro de ruinas y musgo por bioma

- `_decor_outside_structures()` descarta el decor que cae dentro de `x Â± half` de
  cualquier estructura del chunk (se aplica después de tirar las estructuras).
- Cada estructura guarda un `tint` de `_decor_tint_at()` y pinta sus atlas con
  `_tinted_texture(source, tint, 24, 12)`; `_tint_foliage()` gana umbrales opcionales
  para no teñir la junta teal del ladrillo y dejar el musgo con el color del bioma.
  Resultado cacheado en `_decor_tint_cache`.

## 2026-11-19 · `opencode-jorge` · crash al abrir el mundo (game.tscn con exports null)

- `scenes/game.tscn` había quedado reserializado por el editor con **todas** las
  propiedades del `map` (y de los demás nodos con script) a `null`, incluido
  `chunk_scene = null`, así que `_load_chunk()` llamaba `instantiate()` sobre null.
  El diff era solo líneas `= null`: restaurado con `git checkout -- scenes/game.tscn`.
- Comprobado en headless (`godot --headless --path . res://scenes/game.tscn`) sin
  errores, y otra pasada forzando `pradera` a 100 % de ruina (después revertido) para
  ejecutar el camino de estructuras y el tintado del musgo.

## 2026-11-19 · `opencode-jorge` · T-0075: ruinas como TileSet editable

- `BlockStructure` pasa de `Node2D` con `_draw()` a **`TileMapLayer`**: la textura y la
  colisión ya no se calculan por código, se editan en el editor.
- Nuevo `resources/world/structures/ruin_tileset.tres` con dos fuentes: 0 = atlas oscuro
  (muro, sin física) y 1 = atlas claro (piedras del suelo). La física de la fuente 1 está
  en los tiles 8, 9, 11 y 12 (capa 1); el resto no tiene hitbox.
- `WorldStructure` cambia `tile_texture`/`back_texture`/`block_color` por un único
  `tileset`; `ruin_test.tres` apunta al nuevo recurso.
- El tintado del musgo se aplica duplicando el TileSet (`_structure_tileset()`), así que
  los polígonos de colisión se conservan.

## 2026-11-24 · `opencode-jorge` · Reparto de agentes y T-0076 (cajas rompibles)

- Ruben reparte el trabajo: opencode (planning + testeo + cajas rompibles), Freebuff
  (estructura explorable, T-0079) y PixelForge (arte, T-0086). Yo dirijo a PixelForge.
- Reclamo **T-0076** (fase A del planning): cajas de madera dentro de las ruinas con
  vida, drop de monedas y estado "ya roto" persistido.
- Ficheros: `scripts/world/breakable_block.gd` (nuevo),
  `scenes/world/breakable_block.tscn` (nuevo), `scripts/world_generator.gd`,
  `docs/world.md`.
- Arte definitivo: PixelForge (T-0086); de momento un placeholder de 16×16.

## 2026-11-24 · `opencode-jorge` · T-0076 hecho (revision) y prompt para PixelForge

- Cajas rompibles en las ruinas: `BreakableBlock` (40 de vida, 1–3 monedas, señal
  `broken`), colocadas por `_crate_tiles()` (chunk 0 fuera) y persistidas en
  `world/broken` (`save_game.gd` guarda y carga la clave).
- Comprobado en headless (semilla 775344231, chunks 1–40): 18 cajas en 10 ruinas, 0 mal
  colocadas; la ruta real de spawn monta la caja en su fila de suelo (chunk 4);
  `scenes/game.tscn` arranca 180 frames sin errores.
- Abierto **T-0086** para las texturas de caja de PixelForge; el prompt va aparte y el PNG
  entra por mí. F5 pendiente.

## 2026-11-24 · `buffy` · T-0079 interior explorable (MVP)

- Abierto T-0079 y rama `feat/estructura-explorable` desde `main` `ccbae38` en un worktree
  aparte: el checkout compartido tiene T-0076 de `opencode-jorge` sin commitear y no se ha
  tocado.
- Mazmorra autónoma nueva: 2 pisos con semilla, salas de anchos variables separadas por
  muros con puerta,
  `spawn_point`, `exit_requested` y `save_state()`/`load_state()` puros (`{seed, floor}`).
- Ficheros: `scripts/world/dungeon_generator.gd`, `scripts/world/dungeon_test.gd`,
  `scenes/structures/dungeon.tscn`, `scenes/structures/dungeon_test.tscn`,
  `docs/dungeon.md`, `AGENTS.md`, `vault/tickets/resueltos/T-0079-interior-explorable.md`.
- Pendiente: la puerta mundoâ†’mazmorra (hija + mundo oculto, o `change_scene` + autoload) y
  el estado por piso, para T-0080. F6 de Ruben sobre `dungeon_test.tscn`.

## 2026-11-24 · `buffy` · Entrada a la mazmorra desde el mundo (T-0087)

- Puerta negra placeholder (`scenes/structures/dungeon_entrance.tscn`) repartida por
  `WorldGenerator`: una fija junto al spawn del chunk 0 y una tirada por chunk (0.2),
  después de enemigos, monedas y decor para no mover sus posiciones.
- F sobre el área entra: `DungeonLayer` (`scenes/game.tscn`) oculta y pausa `map`,
  instancia `dungeon.tscn` y la salida devuelve al jugador al mismo punto, sin recargar
  la escena (vida, monedas, inventario y semilla se conservan).
- Ficheros: `scripts/world/dungeon_entrance.gd`, `scripts/world/dungeon_layer.gd`,
  `scenes/structures/dungeon_entrance.tscn`, `scripts/world_generator.gd`,
  `scenes/game.tscn`, `docs/dungeon.md`, `vault/tickets/resueltos/T-0087-entrada-mazmorra.md`.
- Pendiente F5/F6 de Ruben; guardar dentro de la mazmorra sigue siendo T-0080.

## 2026-11-24 · `buffy` · Fusión de estructuras y arte de la mazmorra (T-0088)

- Creada `test/fusion-structure` desde `main`: merge `--no-ff` de `feat/bloques-rompibles`
  (T-0074/T-0075/T-0076) y `feat/estructura-explorable` (T-0079/T-0087); conflictos en
  `world_generator.gd` (se conservan estructuras, cajas y puertas) y en bitácora/changelog/estado.
- La mazmorra abandona `ground_tile.png`: fondo, techo y muros con ladrillo de ruinas
  (`ruin_tiles_dark.png`) y suelo de piedra (`ruin_tiles.png`), del mismo atlas 8×2 que las
  estructuras; física de cuadro completo en suelo/muros y `Back` sin colisión.
- Pendiente F5 de Ruben; no hay Godot CLI en la sesión.

## 2026-11-24 · `buffy` · Bugs de la fusión (T-0088)

- `DungeonLayer` solo ocultaba/pausaba `map`, pero la colisión de los `TileMapLayer` sigue
  activa; la mazmorra pasa a `WORLD_OFFSET` (y −10000) y el jugador se teletransporta allí.
- `ruin_tileset.tres`: la piedra clara 8 (0:1) ya tiene cuadro completo de colisión, así que
  las piedras del frente son sólidas. `_structure_allowed()` descarta patrones sin `tileset`
  y las piedras del frente se mueven al índice 0 (detrás del decor).
- `docs/world.md`/`docs/dungeon.md` corregidos; F5 pendiente (sin Godot CLI).

## 2026-11-24 · `buffy` · Interior de castillo y salida de la mazmorra (T-0089, T-0090)

- T-0090: `assets/map/structures/castle_tiles.png` (atlas 8×6 de 32 px del `map.zip`)
  repinta el interior: piedra en `Back`, ladrillo en `Walls`/techo, piedra en `Floor` y
  ventanas/estandartes en la capa nueva `Decor`. `TILE_SIZE` 32, 75×6 tiles, puerta de 4
  tiles y pad de 32×64 px. El `.tres` del pack no trae colisión: el TileSet se sigue
  construyendo en código y todas las celdas sólidas la reciben.
- T-0089: la salida calculaba los chunks con la cámara suavizada, que sigue en la
  mazmorra tras el teletransporte. `_update_chunks()` pasa a usar la X del jugador en ese
  caso. Medido en headless a 200 000 px: 49 chunks (0..48) â†’ 5 (140 ms).
- Comprobado en headless: 0 tiles de muro/suelo sin colisión, 42 celdas de decor y 9 ms
  por las dos plantas. Falta F5/F6 de Ruben: aspecto del castillo y salida lejana.

## 2026-11-24 · `buffy` · Mazmorra del castillo como hall de plataformas (T-0093)

- `scripts/world/dungeon_generator.gd`: sala plana sustituida por hall de 7/9 tramos en
  filas 32–34, huecos de 2–3 tiles con repisa y escalón, losas sobre huecos anchos y ruta
  alta en la sala central; fondo de piedra hasta el marco con fosas de vacío recortadas.
- El remate del suelo pasa del tile de techo `24` al `18` para que la superficie no
  muestre la franja de vacío. Ventanas cada 5 tiles y estandartes al 25/50/75 %.
- Verificado con harness de renderizado (KP3 â†’ F, semilla `20261124`, plantas 0/1) y
  capturas `vault/estructuras/platform_f0_*.png` / `platform_f1_*.png`; falta F5/F6.

## 2026-11-24 · `buffy` · T-0093 segunda pasada: sala de referencia y responsabilidades

- Rehecha la mazmorra como una sola sala de 34 × 22 (tres bloques de suelo, dos fosas,
  8 ventanas, 2 estandartes y 3 plataformas de madera), con el fondo de piedra claro.
- `scripts/structures/castle/`: `CastleLayout` (datos), `CastleTiles` (atlas/colisión),
  `CastlePainter` (capas) y `DungeonGenerator` (ciclo); `WorldGenerator`/`WorldStructure`
  intactos. La capa de madera pasa de `Floor` a `Platforms` con colisión fina one-way.
- Probe headless KP3 â†’ F, semilla `20261124`, plantas 0/1, sin errores de script; capturas
  `hall_spawn`, `hall_overview`, `hall_left_platform`, `hall_center_floor`, `hall_f1_spawn`.
  Falta F5/F6 de Ruben.

## 2026-11-24 · `buffy` · T-0093 paredes/suelo del castillo

- Corregidas las esquinas con las piezas reales del atlas: marco y suelo
  comparten borde `20/24/19/22` y esquinas `18/21/26/23`; el canto claro queda
  fuera del ladrillo, como en la referencia.
- `resources/shaders/castle_cutout.gdshader` descarta el púrpura `#423a51`;
  `Back` deja de pintar el tile `25` y `DungeonVoid` da el negro exterior y de
  las fosas.
- Chequeo headless del castillo: marco/esquinas, fosas/exterior y materiales
  correctos; captura visual del hall completo revisada. F5/F6 pendientes.

## 2026-11-24 · `buffy` · T-0093 corrección de orientación y fondo

- Solo el marco que rodea la sala vuelve al canto interior: borde `24/20/22/19`
  y esquinas `28/29/27/30`. Los bloques de suelo conservan `20/24/19/22` y
  `18/21/26/23`.
- El fondo normal era el `Parallax2D` del mundo (`z = -100`), no generación de
  chunks: `DungeonLayer` ya los descarga. `DungeonVoid` pasa de CanvasLayer a
  `Polygon2D` en `z = -5`, encima del parallax y debajo de `Back`.
- Probe con un fondo falso magenta en `z = -100`: el hall sale con negro y no se
  ve magenta. Frame IDs y `VOID_BACKDROP` correctos; exit 0. F5/F6 pendientes.

## 2026-11-24 · `buffy` · T-0093 fondo original, sin shader

- El PNG de `castle_tiles.png` no se ha modificado. El degradado/segundo negro
  venía de `castle_cutout.gdshader`, que convertía el púrpura del atlas en
  transparencia y dejaba ver otro fondo; se elimina el shader y sus materiales.
- `DungeonVoid` usa el púrpura original `#423a51` en un `Polygon2D` z=-5. Los
  bordes de suelo y marco conservan su interior original, como el borde del mapa.
- Probe con parallax falso magenta: el fondo no se cuela. Sin material en las
  capas; frame IDs correctos; exit 0. F5/F6 pendientes.

## 2026-11-25 · `opencode-jorge` · Revisión de T-0093 y T-0080 persistencia por piso

- T-0093 (de `buffy`): revisada y verificada en headless con Godot 4.7.2 (semilla
  `20261124`, plantas 0/1): colisión completa en `Walls`, `Platforms` one-way, layout
  determinista y distinto por planta, `game.tscn`/`dungeon_test.tscn` sin errores.
  Corregidos el comentario muerto del shader y el F6 (`UILayer` en `dungeon_test.tscn`).
- T-0080 abierto y hecho: `DungeonLayer.save_state()/restore_from_save()`, sección
  `[dungeon] state` en `save_game.gd` y llamada en `game.gd`. Guardar dentro del
  castillo conserva planta, posición y punto de vuelta; `run/position` y metros pasan a
  ser del mundo. Verificado headless con un probe desechable (slot 3 borrado al acabar).
  Ficheros: `scripts/world/dungeon_layer.gd`, `scripts/save_game.gd`, `scripts/game.gd`,
  `scenes/structures/dungeon_test.tscn`, `scripts/structures/castle/castle_tiles.gd`,
  `docs/dungeon.md` y `vault/`.

## 2026-11-25 · Continuación de testeo y rediseño procedural del castillo (T-0093)

- Detectado y corregido en `dungeon_generator.gd` el error de `flushing queries` al pisar `Exit` (`exit_requested.emit.call_deferred()`), dejando `_probe_flow` con 0 errores.
- `castle_tiles.gd` / `castle_painter.gd`: añadido `SOLID_FILL` (`25`) y autotiling por 8 vecinos sobre un grid booleano `solid[x, y]` para fusionar marco, bloques adyacentes y esquinas sin huecos ni cortes negros.
- `castle_layout.gd` / `dungeon_generator.gd`: hall ampliado a 64 tiles, techo bajado a `TOP_ROW = 6` con ventanas/estandartes en `y = 8`, suelo continuo escalonado sin fosas (alternando escalones de piedra de 1 tile y subidas de 2–3 tiles con plataformas mínimas) y verificador BFS (`20/20` layouts alcanzables, 0 errores en Godot 4.7.2).
- Ficheros: `scripts/structures/castle/{castle_layout,castle_painter,castle_tiles,dungeon_generator}.gd`, `docs/dungeon.md`, `vault/{changelog,bitacora,estado}.md`.

## 2026-11-25 · `buffy` · VFX ambientales de Sprite Fusion (T-0093)

- Rama nueva `feat/vfx-ambiente-spritefusion` desde `test/fusion-structure` (la fusión
  no se toca). Ficheros: `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome_particles.gd`, `assets/vfx/spritefusion/`, `docs/fx.md`,
  `docs/biomes.md`.
- Canal: el MCP de Sprite Fusion pide OAuth y la API bearer token; sin cuenta se usan
  los ZIP públicos (MIT) de `falling-leaves` y `snow`, que traen la receta en un `.ts`.
- Port a `Sprite2D` en pantalla: 80 hojas y 440 copos, fundido de 0,4 s y precarga al
  activar. Headless: ambos emisores se mueven y generan texturas válidas. Falta F5.

## 2026-11-25 · `buffy` · VFX: suelo, tamaño y crossfade (T-0093)

- Ruben vio tres fallos: no se posaban en el suelo, eran grandes y no había transición.
  Se añade `WorldGenerator.ambient_weight_at_world_x()` (ventana de ±32 tiles) y
  `SpriteFusionAmbient.set_strength()`; `pixel_scale` baja a 1.
- El suelo se muestrea con `ground_y_at()` a través de `get_canvas_transform()` cada
  0,1 s; hojas y capas cercanas de nieve descansan 1–5 s con fundido. Sin generador
  (mazmorra) el fondo de pantalla hace de suelo.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `scripts/world/biome_particles.gd`,
  `scripts/world_generator.gd`, `docs/fx.md`, `docs/biomes.md`, `docs/world.md`.
  Headless: reposo medido a la altura de un stub de suelo y pesos 0..1. Falta F5.

## 2026-11-25 · `buffy` · VFX anclados al mundo (T-0093, ronda 3)

- Ruben: el reposo no era como la web y las partículas debían cargarse del mundo, no del
  jugador. `biome_particles.gd` copia la transformada de cámara en `CanvasLayer.transform`
  y el efecto usa coordenadas de mundo, generando/reciclando en el rect visible.
- Portados los suelos de las recetas: litter determinista de hojas (18 px) y ventisquero
  de nieve por ruido; `_draw()` para el drift.
- Headless: 80 hojas + litter y 440 copos, reposo/litter sobre el stub, 0 bajo el suelo.

## 2026-11-26 · `buffy` · Suelo por tile, transición por densidad y sangre de Sprite Fusion

- Pedido de Ruben: la nieve entre alturas no puede formar diagonales, los VFX no se
  transparentan en la frontera de biomas y falta la sangre de Sprite Fusion.
- `spritefusion_ambient.gd`: el suelo se muestrea por tile de 16 px, el ventisquero pinta
  bandas completas de 1–3 px y hojas/copos se posan en la fila del bloque; fuera el tween
  de alfa.
- `WorldGenerator.ambient_share_at_world_x()`: cuota 0..1 por tile con la ventana de
  transición del terreno (cacheada). Es la probabilidad de que salga cada partícula; el
  litter y la deriva usan la misma tirada, así que el clima se aclara bloque a bloque.
- `scripts/fx/spritefusion_blood.gd`: port de la receta MIT `blood` (hebras, chorro, niebla,
  goteo y costras de 6 s) sobre `blood_color`; `fx.enemy_death()` mantiene su firma.
- Sin Godot en esta sesión: F5 pendiente de diagonales, frontera y sangre.

## 2026-11-26 · `buffy` · Hojas: tamaño, precarga y lluvia bajo los árboles (T-0093 ronda 5)

- Ruben: hojas demasiado grandes; al correr no veía hojas delante y aparecían de golpe.
- `spritefusion_ambient.gd`: 108 hojas a 0,75 px, margen de generación/reciclado de
  ±260 px con `GROUND_MARGIN` 360 (suelo y cuota de bioma también fuera de vista),
  deriva propia por hoja y 55 % de las hojas bajo copas de árboles vivos.
- `world_generator.gd`: los `tree` vivos entran en el grupo `decor_tree` (el muerto no);
  el ambiente lee corona y `tint_color` para teñir esas hojas como el árbol.
- Sin Godot en esta sesión: F5 pendiente de tamaño, precarga y lluvia bajo copas.

## 2026-11-26 · `buffy` · Castillo de 3 a 10 plantas y subida por la puerta (T-0095)

- Ruben: los castillos van de 3 a 10 plantas y se sube al pasar la puerta, con 50 % por
  planta desde la 3 mientras exista la anterior.
- `dungeon_generator.gd`: `max_floors` 10 y `_step_forward()` diferido; la puerta
  reconstruye la planta siguiente y emite `floor_changed(floor)`; en la última emite
  `exit_requested` y deja el castillo.
- `dungeon_layer.gd`: funde a negro, teletransporta al nuevo `spawn_point` y vuelve;
  `dungeon_test.gd` sube con la puerta en F6. El guardado por planta no cambia.
- Sin Godot en esta sesión: F5/F6 pendientes de recorrer el castillo completo.

## 2026-11-26 · `buffy` · Vuelta al hall de tres bloques, sangre radial y hojas estables (T-0093 ronda 6, T-0094)

- Ruben: los bloques escalonados tipo Minecraft hicieron más mal que bien. `CastleLayout`
  vuelve a 34×22 con tres bloques (filas 12–17) y dos fosas de 3 tiles con repisas de
  madera, 8 ventanas y 2 estandartes. `CastlePainter` pinta de forma explícita, sin
  autotiling de 8 vecinos, y el ladrillo queda solo en la cara superior de los bloques
  (`20/24/19/22`, esquinas `18/21`); laterales y fondo son piedra `41`.
  `DungeonGenerator.width_tiles` vuelve a 34.
- Sangre: `fx.enemy_death()` pasa dirección `0` a `SpriteFusionBlood`; la muerte usa una
  explosión radial (72 gotas base ×1,6, 20 de anillo y 10 puffs, 360° y más lenta) en vez
  del chorro lateral aleatorio.
- Hojas: `_pick_spawn_x()` hace una tirada uniforme y una sola comprobación de cuota por
  partícula (el 0..1 es la probabilidad; si falla queda oculta 5–9 s, un ciclo). Al
  detectar un salto de cámara,
  `_scatter()` rellena la vista a alturas aleatorias y sin copas, en vez de dejar caer
  todas desde arriba; `_pick_canopy()` reparte las copas por turnos.
- Docs: `docs/dungeon.md`, `docs/fx.md`, `docs/world.md`, `docs/decor.md`.
  Tickets T-0093 (ronda 6) y T-0094, changelog y estado. Sin Godot en esta sesión: F5
  pendiente del hall, la sangre y las hojas.

## 2026-11-26 · `buffy` · Hojas interactivas y ajustes VFX (T-0096)

- Ruben: todas las copas deben soltar hojas, los ajustes deben poder quitarlas, las hojas
  se mueven al pasar/correr/golpear, el litter gana vida al tocarlo, la retirada es píxel a
  píxel y las físicas VFX se pueden desactivar.
- `spritefusion_ambient.gd`: fuera el 55 % de copas (turnos también en la siembra y el
  re-scatter), impulsos por `hurt_rect()` de jugador/enemigos, `attack_rects()` levanta las
  hojas de la hitbox, litter de 18–34 s +5 s al tocarlo y `leaf_dissolve.gdshader` por
  texel. `scripts/vfx_settings.gd` (autoload) + filas del `SettingsPanel`.
- `player.gd`/`enemy_base.gd`: `hurt_rect()`, `attack_rects()`, `is_attacking_now()` y
  grupo `enemies`. Docs: `docs/fx.md`, `docs/decor.md`, `docs/world.md`, `docs/ui.md`.
- Sin Godot en esta sesión: F5 pendiente de interacciones, disolución y ajustes.

## 2026-11-26 · `buffy` · Subida automática y borde del manto (T-0097)

- Ruben: la subida automática funciona casi siempre pero a veces se rompe; las partículas
  deben tener transición de cantidad y el manto de nieve no debe cortarse en vertical.
- `player.gd`: el sondeo de escalón usa la distancia real del frame (mínimo 3 px) y exige
  2 px de apoyo bajo los pies elevados; así no falla al correr ni sube a salientes vacíos.
- `world_generator.gd`: `ambient_amount_at_world_x()` da la cuota gradual de partículas y
  `ambient_density_at_world_x()` mezcla la densidad del bioma; `ambient_share_at_world_x()`
  queda como borde duro del manto. `spritefusion_ambient.gd` guarda `_cover_world` y
  `_snow_cover_columns()` prolonga cada borde por terreno llano hasta un cambio de altura.
- Docs: `docs/player.md`, `docs/world.md`, `docs/fx.md`, `docs/biomes.md`; T-0097,
  changelog, estado y roadmap. Sin Godot en esta sesión: F5 pendiente. Sin commit.

## 2026-11-26 · `buffy` · Rectángulos de ataque espejados (T-0098)

- Ruben pasó 3974 errores del debugger: `spritefusion_ambient.gd:895 @ _lift_rect()`
  rechazaba `Rect2` con tamaño negativo. Los puntos 881/895 son los `has_point()` de hojas
  y litter, no el manto de nieve.
- Causa: `EnemyBase._collision_rect()` multiplicaba el tamaño por
  `global_transform.get_scale()`; `attack_range` cuelga de `flip_pivot`, que vale
  `scale.x = -1` al mirar a la izquierda. `Player._shape_rect()` tenía el mismo patrón
  latente.
- Fix: tamaño/radio con `absf` en ambos lados y `Rect2.abs()` defensivo al entrar en
  `_lift_rect()`. Docs: `docs/fx.md`; ticket T-0098, changelog, estado y roadmap. Sin
  Godot en esta sesión: F5 pendiente de repetir el combate y ver el contador a cero.

## 2026-11-26 · `buffy` · Consolidación de ramas y worktree (T-0098)

- El trabajo de VFX, castillo, subida automática y rectángulos queda en
  `feat/castillo-plantas-3-10`; el commit de código `694e6d2` se subió a `origin` y `main`
  se actualizó a `origin/main`.
- Limpieza local: borradas 13 ramas ya fusionadas. Limpieza remota: borradas 6 ramas ya
  contenidas en `origin/main`. Se conservan `refactor/world-split` y
  `feat/enemigos-demon-toad-werewolf` porque no están fusionadas, y `origin/feat/vfx-suelo`
  porque su PR #12 sigue abierto.
- El worktree `GodotSintesi-vfx` tenía cambios antiguos sin commitear; se guardaron en
  `stash@{0}` y luego se retiró el worktree. No se descartó nada.
- Push verificado: `ff2d986..694e6d2` en `origin/feat/castillo-plantas-3-10`; el credential
  manager necesitó `GCM_INTERACTIVE=Never` porque el modo interactivo se quedaba colgado.

## 2026-11-26 · `buffy` · Subida automática: primera colisión y apoyo en destino (T-0097)

- Ruben: la subida automática funciona cada vez menos; probar con KP5, KP9 y D mantenida.
- El arnés headless reprodujo el fallo a 1×: la comprobación de apoyo miraba bajo la
  posición actual, donde el suelo ya no está al elevar el cuerpo. A 16×/32× el sondeo
  además veía el segundo escalón de una escalera y rechazaba el primero.
- `scripts/player.gd:_try_step_up()` ahora busca la primera colisión del recorrido, sube
  solo ese escalón, comprueba hueco y apoyo en el destino, anula `velocity.y` y, si el
  contacto cae en el límite del frame, espera al siguiente para no quedar nivelado con
  la cara del escalón.
- Verificación: 60/60 casos sintéticos (8/16 px, anchos/estrechos/encadenados, 1×–64×) y
  `game.tscn` real (semilla 12345) avanzando 898/2.739/3.328/3.579 px a 1×/16×/32×/64×
  sin errores de física. Arneses temporales retirados; F5 visual pendiente.
- Docs: `docs/player.md`, `docs/world.md`; ticket T-0097, changelog y estado.

## 2026-11-27 · `buffy` · Estructuras de sprite al fondo y castillo a 8 tiles

- Abierto T-0099 en `feat/estructuras-detras-castillo-grande`, sacada de `main` tras fusionar los PR #12 y #13.
- `WorldStructure.z_index` pasa a `-1` por defecto: tiendas y puerta del castillo detrás del suelo y del jugador (el `player` va antes que `map` en `game.tscn`, así que a `z_index` 0 se pintaban encima de él).
- Las estructuras `scene` escalan con `size_tiles`/`pixel_size`; tienda hundida 6 px; castillo de 4 a 8 tiles (128 px) con `flatten_ground`.
- Ficheros: `scripts/world/structure.gd`, `scripts/world_generator.gd`, `resources/world/structures/{tent_test,tower_test}.tres`, `docs/world.md`, `docs/dungeon.md`.
- F5 pendiente: orden de dibujo y escala nuevos.

## 2026-11-27 · `buffy` · Puertas negras y contenido del castillo (T-0100)

- Continuación de T-0099 en la misma rama. `dungeon.tscn` gana `Leave` (detrás del spawn) y las dos puertas pasan a negro; el generador ya no escucha `body_entered`, se usa F dentro de 56 px con prompt `F: enter` / `F: exit`.
- Cada planta trae 3 cajas rompibles ×2, 6 monedas y 3 arqueros con RNG derivado de semilla y planta; todo cuelga de `Contents`, que se vacía en cada `start()`.
- Ficheros: `scenes/structures/dungeon.tscn`, `scripts/structures/castle/dungeon_generator.gd`, `docs/dungeon.md`.
- F5 pendiente: puertas, prompt y contenido sin ver.

## 2026-11-27 · `buffy` · Tienda del mercader (T-0078)

- T-0078 sale de `bloqueado` tomando el recorte que el planning ya preveía: moneda = `current_coins`, stock fijo de 3 consumibles distintos, precio derivado de las stats y sin recompra. La zona segura queda fuera.
- Arte nuevo: `assets/map/structures/merchant_stall.png` (96×96 con alfa) generado a partir de la referencia de Rubén, con clave de magenta, recorte, downscale y cuantización.
- Ficheros: `scenes/shop/merchant.tscn`, `scripts/world/merchant.gd`, `scripts/ui/shop_screen.gd`, `resources/world/structures/shop_test.tres`, `scripts/world_generator.gd`, `resources/world/biomes/{pradera,bosque_rojo}.tres`, `docs/shop.md`, `docs/world.md`, `AGENTS.md`.
- F5 pendiente: el PNG necesita importarse en el editor antes de que la escena cargue la textura.

## 2026-11-27 · `buffy` · HUD de debug fuera, hojas del arbusto con profundidad y puertas del castillo (T-0107, T-0108, T-0109)

- Ruben manda una captura con la línea de debug abajo y con el arbusto demasiado cargado. El
  interruptor de T-0005 solo apagaba los ítems de prueba: `DebugTools` seguía montando el
  `DebugHint` y leyendo el numpad. Ahora `enabled` (default `false`, fijado en `game.tscn`) no
  crea label, no escucha input y deja `Engine.time_scale` en 1.
- Hojas: 4 al entrar y 9 al salir (antes 7/18), reparto del 45 % detrás vía `map/behind_leaves`
  (ambiente sin lluvia, `burst_z = 0`, dibujado tras el terreno y antes de los chunks), la parte
  de detrás nace en el jugador y `burst_force` sube a 112 con más recorrido lateral.
- Puertas: el bucle de bloques del hall podía dejar 6 columnas sin suelo antes del marco
  derecho y la puerta de salida (columna 59) quedaba sobre el hueco, con `_top_at()` cayendo al
  respaldo `MAX_BLOCK_TOP`. `_cover_interior()` estira el último bloque hasta `interior_end + 1`.
- Ficheros: `scripts/debug_tools.gd`, `scripts/world/decor_prop.gd`,
  `scripts/world/spritefusion_ambient.gd`, `scripts/structures/castle/castle_layout.gd`,
  `scenes/game.tscn`, `README.md`, `docs/fx.md`, `docs/decor.md`, `docs/player.md`,
  `docs/dungeon.md`.
- F5 pendiente: no se ha visto ninguna de las tres cosas en el editor.

## 2026-11-27 · `buffy` · Ajustes de verdad, idioma y debug desde el panel (T-0101, T-0107, T-0102)

- Ruben: "acaba los tickets 101-104, aún no he visto los ajustes", y después: "no borres las
  herramientas de debugging, devuélvemelas; que se activen o desactiven en los ajustes".
- Nuevo `scripts/game_settings.gd` (`class_name GameSettings`, singleton perezoso sin
  autoload para que el editor abierto no rompa el parseo): `[video]` (VSync, FPS, calidad),
  `[language]` (diccionario EN/ES + `locale_key`/`localize_tree`), `[input]` (remapeo de
  `movement`, `interact`, `inventory` y `use_slot_1..3`, con `Reset keys`) y `[debug]`.
- `SettingsPanel` reescrito a dos columnas (vídeo / idioma+controles) con fila **Debug
  tools**; `DebugTools._set_active()` engancha `debug_tools_changed` para encender y apagar
  el aviso y el numpad en caliente. Sin ticket de borrado.
- T-0102: `_close_dungeon()` saca el castillo del árbol antes de liberarlo y
  `_restore_world_view()` devuelve al jugador al suelo si la vuelta quedó en el cielo, quita
  el smoothing de cámara y repite `refresh_chunks()` si el chunk falta.
- Verificado con `--check-only` en los 15 scripts tocados y un probe headless desechable:
  panel, traducciones ES/EN, remapeo/reset contra `InputMap`, `particle_scale` 0.5/1.0 y
  `DebugHint` creado/eliminado con la casilla. `user://settings.cfg` restaurado (solo quedó
  `locale` devuelto a `en`). **F5 pendiente** de todo lo visual.
- Afectados: `scripts/game_settings.gd`, `scripts/ui/settings_panel.gd`,
  `scenes/ui/settings_panel.tscn`, `scripts/debug_tools.gd`, `scripts/world/dungeon_layer.gd`,
  `scripts/world/{biome_particles,spritefusion_ambient,merchant}.gd`, `scripts/fx.gd`,
  `scripts/player.gd`, `scripts/passive_ui.gd`, `scripts/structures/castle/dungeon_generator.gd`,
  `scripts/ui/{main_menu,pause_menu,death_screen,shop_screen}.gd`, escenas de menú/pausa/
  muerte/inventario, `README.md`, `docs/ui.md`, `docs/player.md`, `docs/dungeon.md`.

## 2026-11-27 · `buffy` · El castillo, escena vacía de verdad (T-0102) y su sangre (T-0110)

- Ruben: al teletransportarse con el debug dentro del castillo se seguía viendo el mundo
  anterior paralizado, y la sangre atravesaba o desaparecía en los tiles del hall.
- **Mundo congelado**: KP4/KP6 llamaban a `WorldGenerator.refresh_chunks()`. `process_mode`
  desactivado no frena una llamada directa, así que los chunks se reconstruían alrededor del
  origen y, a `z = 0` frente a las capas `-1..-4` del hall, se pintaban encima. Cerrojo
  `_unloaded` + `resume_streaming()` en `WorldGenerator`, grupo `dungeon` en el generador y
  `DebugTools` tomando la altura de `DungeonGenerator.ground_y_at()`; KP3/KP0 mudos dentro.
- **Sangre**: `SpriteFusionBlood._ground_y()` usaba la altura analítica del mundo ya
  descargado. Ahora lanza un rayo en la capa de física 1 (512 px abajo, cacheado por columna de
  16 px) y solo cae en `ground_y_at()` fuera del castillo.
- Probe headless desechable (borrado): semilla 12345, `ground_y_at(300) = 512`, primera costra
  en `y = 512`. `--check-only` verde en los cinco scripts tocados. **F5 pendiente.**
- Afectados: `scripts/world_generator.gd`, `scripts/world/dungeon_layer.gd`,
  `scripts/structures/castle/dungeon_generator.gd`, `scripts/debug_tools.gd`,
  `scripts/fx/spritefusion_blood.gd`, `docs/dungeon.md`, `docs/fx.md`, T-0102 y T-0110.

## 2026-11-27 · `buffy` · Atlas del desierto (T-0111)

- Ruben pasa `~/Baixades/tileset dessert.png` (1398 × 705) y pide añadirlo adaptando la textura
  a la resolución del juego, sin tocar jamás el original.
- Medido: 4 columnas × 2 filas de piezas de ~290 px (marco hueco, marco con repisa, medio
  marco, cruz y barra de 98 px), exportadas a ~9× y con bordes suaves. La fila 2 no es copia
  exacta: es otro sombreado, así que se queda.
- Nuevo `assets/map/structures/dessert_tiles.png`: 416 × 192 (13 × 6 tiles de 32), cada pieza
  reescalada por altura a 96 px con LANCZOS y apoyada en el borde inferior de su celda (3 × 3
  tiles, la barra 1 × 3). Es la misma unidad que `castle_tiles.png` y `merchant_stall.png`.
- `--headless --import` genera el `.import` sin tocar escenas; probe desechable: la textura
  carga a 416 × 192. **Sin conectar**: falta destino (estructura del desierto, variante del
  castillo o prop).
- Afectados: `assets/map/structures/dessert_tiles.png(.import)`, `docs/world.md`, T-0111.

## 2026-11-27 · `buffy` · Suelo sólido, hojas y transición de New Game (T-0112)

- Ruben: cajas del castillo demasiado grandes; altura/ruido afectando a sangre, monedas y
  objetos (volando o enterrados); hojas/nieve amontonadas arriba al correr; nada debe quedarse
  dentro del suelo; primeros frames de New Game raros; arbustos solo al entrar y menos; las
  hojas no se borran, agotan su vida.
- Causa raíz de los drops enterrados: `EnemyBase._spawn_pickup` usaba ±15 px alrededor de los
  pies (que es el origen del enemigo) y la caja soltaba dentro de su propio collider;
  `ItemPickup` se rendía y se quedaba flotando.
- Nuevo `GroundProbe` (capa 1) con `rest_surface()`: si el rayo desde el punto nace dentro de un
  sólido, se busca la superficie desde arriba y el cuerpo se teletransporta encima.
- `FallIntro` pasa a cámara fija en el punto de aterrizaje y arranque por encima del encuadre;
  menú con el offset real del jugador; sin nieve en el prado desde el primer frame.
- Ficheros: los del ticket T-0112. F5 de Ruben pendiente.

## 2026-12-01 · `buffy` · Atlas del desierto a pixel-art (T-0111)

- Ruben: el atlas del desierto se ve medio borroso, quiere propiedades de pixel-art (misma
  altura/ancho, que encaje con el césped) y que siga pareciendo el original. Mantener el
  original por si acaso.
- Medido: 14 175 colores opacos y 11 836 píxeles semitransparentes en 416 × 192. El borroso es
  del propio reescalado LANCZOS del paso anterior, no del `.import` (el proyecto ya usa
  `default_texture_filter=0`, nearest).
- Arreglo sin reescalar, para no mover una geometría ya validada: alfa con corte en 128 (cero
  antialias) y paleta de 22 tonos por frecuencia con distancia Manhattan mínima de 13 y mapeo
  al tono más cercano, sin tramado.
- Comprobado: mismos 416 × 192 (13 × 6 tiles de 32), los mismos 62 547 píxeles opacos y cada
  pieza sigue a tope del borde inferior de su celda. Comparativa a 2× original/limpio revisada
  a ojo; el original de `~/Baixades` no se toca y la versión suave se recupera de `d42df1e`.
- Afectados: `assets/map/structures/dessert_tiles.png`, `docs/world.md`, T-0111.

## 2026-12-01 · `buffy` · Atlas del desierto a resolución de terreno (T-0111)

- Ruben aclara que no son estructuras: reemplazarán el césped/tierra del bioma del desierto, y
  quiere los bloques a la misma resolución que el terreno. El suelo se pinta a 16 px
  (`TILE_SIZE = 16`, `ground_tile.png` 48 × 64 = 3 × 4 tiles de 16), así que las celdas de
  32 px eran justo el doble.
- Nueva variante `assets/map/tile/desert_ground_tiles.png`: 208 × 96 (13 × 6 celdas de 16),
  piezas de 48 × 48 (3 × 3 tiles) y barra de 16 × 48, misma paleta de 22 tonos y alfa binario.
  Se obtiene partiendo cada bloque de 2 × 2 (opaco con 2 de 4 píxeles, color = tono de paleta
  más cercano a la media).
- El de 32 px se queda intacto en `assets/map/structures/dessert_tiles.png` porque a Ruben le
  gusta; el `.import` nuevo lo generó el editor al importar. Revisado a 8× junto a
  `ground_tile.png`: repisas doradas y marcos siguen legibles. Falta decidir cuál entra en el
  `TileSet` del desierto.
- Afectados: `assets/map/tile/desert_ground_tiles.png(.import)`, `docs/world.md`, T-0111.

## 2026-12-01 · `buffy` · Segunda pasada del atlas de suelo del desierto (T-0111)

- Ruben: la variante de 16 px "se ve como medio borroso", quiere el mismo tipo de limpieza que
  se hizo con la lámina grande.
- Causa: cortar los bloques de 2 × 2 por media inventa tonos intermedios y, a 16 px, la veta de
  piedra del original se queda en ruido de un píxel: 22 tonos en rampa continua (23,9 % de los
  vecinos con diferencia pequeña).
- Ahora se toma el tono **dominante** de cada bloque de 2 × 2 (opaco con 2 de 4; empates al más
  cercano a la media) y la paleta se colapsa a tonos separados ≥ 45, con dos pasadas de
  despeckle: **9 tonos planos**, alfa binario y misma geometría (208 × 96, 15 768 píxeles
  opacos, cada pieza a tope de su celda).
- Revisado a 20× en la esquina de la primera pieza junto a la versión promediada. Queda al lado
  de `ground_tile.png` (11 tonos) y `grass_tile_gray.png` (6). El de 32 px sigue intacto.

## 2026-12-01 · `buffy` · Bioma del desierto y cielo por bioma (T-0113)

- Ruben: haz el tilemap del desierto y crea el bioma. El desierto no tendrá césped que cambie de
  color, pero con color igualmente para conectar la transición; cielo propio por bioma (nueva
  propiedad global, se pueden tocar los anteriores); las montañas de fondo ya las colorea él.
- Medido sobre la lámina de 16 px: la **fila 0** (repisa dorada) y la **fila 2** (base de roca)
  son las únicas sólidas de lado a lado; la fila 1 lleva el hueco del marco. De ahí que el
  desierto use `ground_surface_row = 0` y `ground_fill_row = 2` en su propio TileSet.
- Nuevos campos en `Biome` (`sky_color`, `ground_tile_set`, `ground_surface_row`,
  `ground_fill_row`, `has_grass`), filas por parámetro en `WorldChunk.paint()`,
  `WorldGenerator.sky_color_at_world_x()` con canal `"sky"` y `DayNightCycle._biome_sky()`.
- El TileSet del desierto copia los polígonos de física del suelo actual, así que la colisión no
  cambia; el arte sí cambia por chunk (un `TileMapLayer` tiene un solo `TileSet`).
- Aviso: el nodo del generador se llama `map`, no `world`; `world_path` apunta a `../map` y hay
  respaldo que busca el nodo por método.
- Comprobado: `--check-only` verde en los cuatro scripts y probe headless de pintado (21 celdas,
  filas 0/2, 0 rects de césped). F5 pendiente.

## 2026-12-01 · `buffy` · Trampa: el editor deja `game.tscn` con `= null`

- Al probar el desierto en F5: `Cannot call method 'instantiate' on a null value` en
  `WorldGenerator._load_chunk`. Causa: el editor, con `game.tscn` abierto, guardó la escena
  mientras `world_generator.gd` cambiaba en disco y escribió **57 líneas `= null`** en el nodo
  `map` (`chunk_scene = null`, `biomes = null`, `tile_atlas_origin = null`…): el generador se
  quedaba sin escena de chunk.
- Arreglo: `git checkout -- scenes/game.tscn`. Verificado con un probe que instancia la escena
  sin ejecutar `_ready`: `chunk_scene` resuelto y `biomes` con los cuatro, el desierto incluido
  (sin césped, filas 0/2, cielo de arena). `solid_tile_set`/`grass_tile_set` vacíos en ese punto
  es normal: los rellena en `_ready` desde `solid_map_layer`/`grass_map_layer`.
- Regla práctica: tras tocar `world_generator.gd`, **recargar el proyecto en el editor** antes de
  guardar `game.tscn`; si aparece con `= null`, revertirlo y no commitearlo (mirar
  `grep -c "= null" scenes/game.tscn`).

## 2026-12-01 · `buffy` · Líneas horizontales en el suelo del desierto (T-0113)

- Ruben: el suelo del desierto tiene "líneas extrañas que lo separan horizontalmente" (su
  captura mostraba una línea dorada con punteado cada 16 px).
- Causa: la fila 2 de la lámina es la **base del marco**, así que al usarla como relleno se
  repetía su borde inferior en cada tile, y además metía píxeles transparentes (el punteado).
- Arreglo solo de arte, sin tocar código: la fila 2 de `assets/map/tile/desert_ground_tiles.png`
  pasa a ser relleno macizo con el propio material — izquierda = muro de ladrillo + cuerpo,
  centro = cuerpo liso, derecha = cuerpo + muro, con los huecos rellenados desde el píxel opaco
  más cercano. Mapa de píxeles comprobado antes y después: 0 transparentes y 0 dorados en esa
  fila; montaje de superficie + 3 filas de relleno revisado sin líneas.
- La lámina de 32 px de `structures/` no se toca. El cuerpo queda liso (negro de la paleta): si
  se quiere veta de ladrillo dentro, es otro paso.

## 2026-12-01 · `buffy` · Reclamo el refactor de `world_generator.gd` (T-0114)

- Ticket `vault/tickets/pendientes/T-0114-refactor-world-generator-en-modulos.md`, estado
  `en-curso`, dueño `buffy`. **Nadie más toca** `scripts/world_generator.gd` ni los `world_*.gd`
  nuevos mientras esté así; al acabar lo paso a `revision`.
- Inventario de usos externos (regla 3): el generador se busca con
  `get_first_node_in_group("world_generator")` desde `debug_tools`, `fx`, `spritefusion_ambient`,
  `spritefusion_blood`, `dungeon_layer` y `werewolf`. Casi todo entra por `call`/`has_method`, con
  dos excepciones: `day_night` llama `sky_color_at_world_x` directo y `dungeon_layer` escribe
  `process_mode`. Ningún miembro privado se usa desde fuera.
- Plan por fases en el ticket: Fase 0 golden headless (seeds 1, 12345, 987654) y después
  Biomes → Terrain → Persistence → Spawns/Decor/Structures/ChunkBuilder → Streamer → limpieza,
  un commit por fase y golden en verde antes de seguir.

## 2026-12-01 · `buffy` · Refactor del generador en módulos (T-0114)

- `scripts/world_generator.gd` pasa de 1834 a ~500 líneas: fachada con los exports, `_ready`,
  spawn, `ground_y_at`, `chunk_at_world_x`, `next_structure_x`, `_keep_player_inside_world`,
  `_update_biome_tint` y la API pública delegando. Ocho módulos `RefCounted` en `scripts/world/`:
  `WorldBiomes`, `WorldTerrain`, `WorldPersistence`, `WorldDecor`, `WorldSpawns`,
  `WorldStructures`, `WorldChunkBuilder` y `WorldChunkStreamer`, con dependencias por constructor.
- Refactor puro comprobado, no "a ojo": `tools/world_golden_test.gd` congela las seeds 1, 12345
  y 987654 (chunks 0..30 y muestreo del mundo) en `tools/golden/` y quedó en verde tras cada fase;
  al cerrar, un digest de `game.tscn` headless comparado contra `94c95bd` en un worktree salió
  **idéntico**.
- Sorpresa del proceso: `DayNightCycle` pide `sky_color_at_world_x()` en **su** `_ready`, antes
  del generador, así que `WorldBiomes` se construye de forma perezosa y `_ready` solo re-siembra
  el ruido. Eso dejó a la vista un bug **previo**: el primer run de bioma se decide con seed 0
  porque en ese momento `_seed` aún no existe. Se conserva tal cual (refactor puro) y queda
  apuntado en `REFACTOR_NOTES.md` para tratarlo aparte.
- También anotado y sin tocar, a petición: `edge_right_next` usa la altura analítica sin clamp.

## 2026-12-01 · `buffy` · Filtro de pantalla, montañas de arena y clima de arena (T-0115)

- Ruben: filtro amarillo y ondulación de calor en el desierto ("menos HUD"), frío azulado y
  borde más azul en la nieve, montañas del desierto en tonos arena y un FX de arena copiado del
  de nieve, siempre por encima de los tiles de arena.
- Diseño: tres propiedades nuevas en `Biome` (`screen_tint`, `screen_edge_color`,
  `screen_wobble`), mezcladas en `WorldBiomes.screen_filter_at_world_x()` con la misma ventana
  que el tinte del suelo y cacheadas por tile. `biome_screen_filter.gd` es un `CanvasLayer` 7
  con un `ColorRect` a pantalla completa y shader de textura de pantalla (multiply, halo radial
  y ondulación de 1 px entera). Está por debajo de `UILayer` (10) a propósito y se esconde con
  el castillo abierto para que la sala no herede la bruma del desierto.
- Arena: `SpriteFusionAmbient.effect = "sand"` reutiliza la receta de nieve (mismos 260/150/30
  y velocidades) con `_weather_colors()` y `SAND_DRIFT_HEX`; `biome_particles.gd` crea el
  tercer emisor y lo engancha a calidad y a Enhanced VFX physics. La capa 5 ya dibuja sobre el
  terreno, así que la capa de arena queda encima de los tiles del desierto.
- Sorpresa del probe: `ambient_amount_at_world_x()` cacheaba `snow` en el slot 1 y **todo lo
  demás en el 0**, así que `leaves` y `sand` compartían entrada y se respondían la una a la
  otra. Con el emisor de arena eso habría puesto arena en el prado y apagado las hojas. Ahora
  `_ambient_key()` da un slot por nombre. Medido tras el arreglo: capa de arena 95/95 columnas
  en el desierto, 0 en prado y nieve, `max_share` 0,4.
- Comprobado: `--check-only` verde en los seis scripts; probe headless con `xvfb-run` y
  `--rendering-driver opengl3` (compila el shader de verdad) que instancia `game.tscn`, mueve al
  jugador al desierto y lee los parámetros del material: `tint (1, 0.92, 0.66, 0.5)`,
  `wobble 0,6`, nodo en capa 7 y visible; en el prado, identidad. Golden del generador PASS en
  las tres seeds. **F5 pendiente**: no se ha visto el filtro ni la arena renderizados a ojo.
- Afectados: `scripts/world/biome.gd`, `scripts/world/world_biomes.gd`,
  `scripts/world_generator.gd`, `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome_particles.gd`, `scripts/world/biome_screen_filter.gd`,
  `scenes/game.tscn`, `resources/world/biomes/{desierto,nieve}.tres`, `docs/biomes.md`,
  `docs/fx.md`, `docs/world.md`.

## 2026-12-01 · `buffy` · Segunda pasada de colores del desierto (T-0115)

- Ruben: "no me convencen los colores de prácticamente nada, el cielo es demasiado amarillento,
  quiero que no haya nieve y la arena esta no se regenere, que tenga exactamente el mismo color
  que el de las tiles... las montañas que se parezcan muchísimo más a la arena". Dejó una
  captura en la raíz del proyecto: cielo mostaza tupido, montaña marrón con manchas verde-oliva,
  pinos casi negros y motas blancas de arena que parecían nieve.
- Método: medir el arte en vez de inventar tintes. `desert_ground_tiles.png` (filas 0–2 de la
  superficie) usa `#f0b858` 60 %, `#ffd57c` 17 %, `#985a24` 10 %, `#be8347` 6,5 % y `#a96f37` 5 %,
  y eso es exactamente lo que pinta ahora la franja de arena. La piedra de la montaña
  (`#a19493`/`#b8acab`/`#6b6c7a`) con `rock_color` `(1.35, 1.12, 0.78)` da
  `#d9a673`/`#f8c185`/`#90795f`; los pinos (`#747474`/`#5c5c5c`) con `forest_color`
  `(1.45, 1.18, 0.72)` dan `#a88851`/`#856c41` (dunas).
- Problema encontrado al medir el frame: la capa de vegetación de la montaña (`Sprite2DGreen`,
  grises 211/172) comparte tinte con los pinos, así que con `forest_color` alto salía en crema
  `#fff794` (34 % de una fila): parecía nieve. Nuevo canal `Biome.vegetation_color` +
  `vegetation_tint_paths` en el generador, con alfa 0 = usa `forest_color` (prado y bosque rojo
  intactos). El desierto la deja en `(0.95, 0.72, 0.44)` → `#c8975a`.
- La arena ya no cae ni se recicla: `effect = "sand"` no construye ningún sprite; solo la franja
  estática sobre el suelo (1–3 px, huecos y granos por hash, motas sueltas), sin huellas del
  jugador. Determinista por columna, así que caminar no la "regenera".
- Verificado con el frame de verdad (xvfb + `--rendering-driver opengl3`) muestreando bandas:
  cielo `#9ec5e5`, montaña `#d9a570`/`#91785d`/`#f9bf82`, dunas `#a88851`/`#856c41`, vegetación
  `#c8975a`, suelo con los dorados `#f0b756`/`#985923`. Golden: el diff contra la base anterior
  son **solo** 1.056 valores `samples/sky` (comparado por JSON, ninguna altura ni spawn cambia);
  base regenerada y PASS en las tres seeds. `--check-only` verde. **F5 pendiente.**
- Afectados: `resources/world/biomes/desierto.tres`, `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome.gd`, `scripts/world/world_biomes.gd`, `scripts/world_generator.gd`,
  `tools/golden/*.json`, `docs/biomes.md`, `docs/fx.md`, `docs/world.md`.

## 2026-12-01 · `buffy` · Torre del castillo y transición de puerta (T-0116, en curso)

- Ruben: cada puerta debe aparecer en la misma X que la subida de la planta anterior, todo el
  castillo generado de golpe y una transición de cámara en Y hasta la puerta siguiente, con el
  jugador caminando en el sitio y fundiéndose al entrar/salir de la puerta.
- Cambio de arquitectura: `CastleLayout` alterna los extremos por paridad (par: entrada 4 y
  subida 59; impar al revés), `CastlePainter.paint()` acepta `row_shift` y `DungeonGenerator`
  pinta la torre entera (22 filas por planta) una sola vez. Las puertas pasan a construirse en
  código por planta (`Doors/Entry·Exit·Leave°N`) y `dungeon.tscn` se queda sin `Exit`/`Leave`.
  `_step_forward()` ya no reconstruye: cambia `_floor_index` y `spawn_point`.
- `Player.door_transition` congela física/input y deja `run_right` en bucle; `DungeonLayer`
  encadena fundido → subida → fundido con un tween.
- Verificado en headless (seed 12345): 3 plantas, 1679 celdas en `Walls`, 2/2 puertas alineadas
  (exit_x == next entry_x), spawn de cada planta en la X de la puerta de la anterior y
  `ground_y_at` 30 px bajo el spawn correcto.
- **Pendiente y roto**: la transición no arranca en el probe (planta 1, jugador quieto,
  `door_transition` false, alpha 1). Sospecha: `_on_floor_changed` sale por `_player == null` o
  la señal no está conectada al abrir con `_open_dungeon`. Primer paso al retomar: trazar
  `_player` e `is_connected`. Ya no se puede subir de planta hasta arreglarlo.
- Afectados: `scripts/structures/castle/{castle_layout,castle_painter,dungeon_generator}.gd`,
  `scenes/structures/dungeon.tscn`, `scripts/world/dungeon_layer.gd`, `scripts/player.gd`,
  `docs/dungeon.md` (pendiente), T-0116.

## 2026-12-02 · `buffy` · T-0116 cerrado: la transición sí arranca

- El "no arranca" del WIP era del probe, no del juego: `start()` bloquea F `INTERACT_LOCK_SECONDS`
  (0,35 s) y abrir el castillo durante la caída deja a `FallIntro` reescribiendo la Y del jugador.
  Con el intro terminado y el bloqueo vencido, `floor_changed` → `DungeonLayer._on_floor_changed`
  funde al jugador, sube la cámara con el cuerpo y lo vuelve a fundir en el `spawn_point`.
- `FLOOR_ROWS` pasa a 16 filas (la altura pintada del hall): sin hueco morado entre plantas. Con
  512 px de recorrido se mantiene `floor_transition_seconds` = 0,9 s.
- Probe del juego completo (seed 12345): entrar, subir 0→1→2, salir, volver a entrar, guardar en
  la planta 1, salir y `restore_from_save()` → planta 1 y misma posición. Todo verde.
- Afectados: `scripts/structures/castle/dungeon_generator.gd`, `docs/dungeon.md`, T-0116. F5
  pendiente con Ruben.

## 2026-12-02 · `buffy` · T-0117: torre en diagonal

- Ruben: fuera la puerta de salir a partir del segundo piso, fuera la puerta fantasma del
  primero, más separación vertical entre pisos y los pisos pares salían invertidos.
- Decisión: opción diagonal. `CastleLayout` ya no mira la paridad (spawn 4 / subida 59 en todas)
  y `CastlePainter.paint()` recibe `col_shift`; `DungeonGenerator` desplaza cada planta
  `floor * 55` tiles a la derecha en pintura, puertas, spawn, contenido y `ground_y_at()`.
- `FLOOR_ROWS` = 34 filas (1088 px) para que la cámara no vea la planta de arriba. `Leave` solo
  en la planta 0, `Entry` solo en 1+. Arcos con `_spawn_floor_archers()` al cargar el piso.
- Probe (seed 12345): spawn X 144 → 1904 → 3664, cada uno en la X de la subida anterior; 3
  arcos solo de la planta cargada. F5 pendiente.

## 2026-12-02 · `buffy` · T-0118: desierto menos amarillo y arena con la forma de la nieve

- Ruben: el fondo del desierto sigue demasiado amarillo (quiere punto medio entre el seco y el
  arenoso) y el FX de arena cambió de forma (huecos, granos y motas); quería la forma de la nieve
  con píxeles de distintos dorados.
- `desierto.tres`: `forest_color` 1.085/0.89/0.55, `rock_color` 1.145/0.94/0.62,
  `vegetation_color` 0.835/0.66/0.41 (media entre antes de T-0115 y la 2.ª pasada).
- `SpriteFusionAmbient`: `_draw_sand*()` fuera; `sand` usa el manto de nieve con `SAND_TONES` y
  `SAND_BODY` (tres dorados por píxel), sin huellas.
- Captura real (`xvfb-run` + OpenGL) del desierto y `--check-only` verdes. F5 pendiente.

## 2026-12-02 · `buffy` · T-0118 3.ª pasada: arena más clara e integrada

- Ruben: se nota el corte entre FX y suelo. Quiere 50 % más de píxeles claros, el manto por
  delante y 1–2 px más abajo para tapar el borde del tile, y recuperar el hundimiento al pasar.
- `spritefusion_ambient.gd`: mitad del cuerpo con el dorado claro; `sand` dibuja 1 px más abajo
  (cuerpo desde la fila del suelo, línea oscura en la siguiente); `sand` vuelve a entrar en
  `_update_snow_prints()` y en la compresión de la huella.
- Docs, ticket y changelog actualizados; captura real del desierto y `--check-only` verdes.

## 2026-12-02 · `buffy` · T-0118 4.ª pasada: borde disimulado, arena lenta y enemigos

- Ruben: aún se nota el borde; menos contraste. Regeneración más lenta y que los enemigos
  también hundan la arena.
- `SAND_BODY` = los dos dorados claros; el manto baja 3 px + caída de 0–1 px por columna y
  pierde la línea oscura base (el borde recto). `SAND_PRINT_LIFE` 9 s / `SAND_PRINT_FADE` 3 s.
- `_footprints()`: jugador siempre; para `sand`, todo el grupo `enemies` apoyado en el suelo.
  Límite de marcas 192.
- Captura real y `--check-only` verdes. F5 pendiente.

## 2026-12-02 · `buffy` · T-0118 5.ª pasada: FPS del desierto

- Ruben: con Enhanced VFX el desierto hunde el rendimiento; apagado va bien. No es el dibujo, es
  calcular el hundimiento.
- Causa: `_draw()` recorría todas las marcas por cada columna visible; la arena guarda 192 de 9 s
  frente a 32 de 3,5 s de la nieve.
- Arreglo: `_stamp_press()` estampa cada huella una vez en un array por columna (solo su tramo) y
  el bucle de dibujo lee el máximo ya calculado. Nieve y arena.
- `--check-only` verde. F5 pendiente.

## 2026-12-03 · `buffy` · T-0118 6.ª pasada: manto más alto y granos al pisar

- Ruben: ampliar la Y del manto un 50 % hacia arriba (el píxel más bajo quieto) y que al pisar
  salgan muchas partículas del color del FX con Enhanced activo.
- `_draw()`: altura × 1,5 solo para `sand` (crece hacia arriba; `top` no cambia).
- Nuevo `SandGrain` + `_sand_grains`: 12 granos por huella con gravedad y 0,6 s, actualizados en
  `_process` y dibujados sobre el manto. Solo Enhanced VFX y solo en la zona visible.
- `--check-only` y captura real con granos verdes. F5 pendiente.

## 2026-12-03 · `buffy` · T-0120: tienda pequeña y arbusto de spawn

- Tienda `shop_test` de 6 a 4 tiles (96 → 64 px) y arbusto fijo `bush_1` ×2.6 en el tile del spawn (chunk 0, `z_index` −1), con decor y estructuras a 4 tiles despejados.
- Ficheros: `resources/world/structures/shop_test.tres`, `scripts/world/world_decor.gd`, `scripts/world/world_chunk_builder.gd`, `scripts/world/world_structures.gd`, `docs/shop.md`, `docs/decor.md`, `docs/world.md`.
- Verificación estática; F5 pendiente.

## 2026-12-03 · `buffy` · T-0118 8.ª pasada: granos al borrarse la huella

- Ruben: los granos de arena siguen saliendo al correr siempre, incluso recargando. El chequeo de "arena nueva" no servía: a 0,12 s por huella el jugador avanza más que el ancho de la marca anterior, así que cada paso contaba como nueva.
- Arreglo: los granos se lanzan al caducar la marca (cuando el FX se borra), no al crearla, y solo si ninguna huella actual (jugador o enemigo) sigue cubriendo esa columna. El polvo normal de caminar no se toca.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `docs/fx.md`, `docs/biomes.md`. F5 pendiente.

## 2026-12-03 · `buffy` · T-0120 2.ª pasada: salir desde el arbusto

- Ruben: el arbusto gigante debe tapar al jugador y bloquear el control durante la caída; al aterrizar el jugador se hace invisible, el arbusto pasa detrás y el jugador aparece con la animación de las puertas del castillo.
- `FallIntro`: oculta el arbusto del grupo `spawn_cushion`, clona una copia estática delante (`z_index` 11, el jugador es 10), y al aterrizar quita la copia, muestra el arbusto real y hace un tween de `modulate:a` 0 → 1 (`reveal_seconds` 1 s). El control vuelve al terminar.
- Ficheros: `scripts/world/fall_intro.gd`, `scripts/world/world_decor.gd`, `docs/world.md`, `docs/decor.md`. F5 pendiente.

## 2026-12-03 · `buffy` · T-0121 / T-0122: step-up a x64 y caída a través del suelo

- Ruben: a x64 el jugador se queda pillado al subir ciertos bloques; avanzando mucho,
  se rompe. Investigación con `game.tscn`, KP5, D pulsada, `time_scale = 64` y seed
  fija `map.world_seed = 12345` (las sondas `_walk.gd`/`_far.gd` son de usar y tirar).
- T-0121: `_try_step_up()` elige lift 15 para un escalón de 16 porque
  `test_move(destination, DOWN*2)` devuelve `true` también cuando el cuerpo solapa el
  escalón. Resultado: cuerpo 1 px dentro, parado y rebotando. Reproducido en x ≈ 32856
  (seed aleatoria). El parón de seed 12345 en x = 21015 es un techo real de
  `Structure_1_front`, no este bug.
- T-0122: `delta = 1,067 s` → gravedad 1493 px/frame → `move_and_slide` atraviesa el
  suelo. Desde x = 1M cae al frame ≈17; desde 10M, al ≈145; a x8/x16 y a x1 no cae (no
  es precisión de float32). Mitigación parcial: `MAX_FALL_PX_PER_FRAME = 16` en
  `player.gd` solo si el frame dura más de 1/30 s. 1M x64 arreglado, 10M x64 sigue.
- Tickets T-0121 y T-0122 abiertos con el repro, el plan y lo que queda.

## 2026-12-03 · `buffy` · T-0118 9.ª pasada: destrucción al pisar y enemigos en nieve

- Ruben: las partículas deben salir cuando la entidad destruye el FX al pasar, no al caducar; con la octava no se generaba nada. Además, los enemigos habían dejado de afectar a la nieve.
- Vuelve el burst al estampar una huella sobre una columna aún no comprimida; `_print_covers()` evita las columnas ya pisadas. `_footprints()` incluye enemigos para nieve y arena.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `docs/fx.md`, `docs/biomes.md`, `docs/world.md`. F5 pendiente.

## 2026-12-03 · `buffy` · T-0120 3.ª pasada: pausa y fundido lento

- Ruben: 1 s desde que toca el suelo hasta que empieza la animación, y que esta sea bastante más lenta.
- `reveal_delay_seconds = 1.0` + `reveal_seconds = 2.5`; el tween encadena `tween_interval(1 s)` y `modulate:a` 0 → 1. Control y HUD bloqueados hasta el final.
- Ficheros: `scripts/world/fall_intro.gd`, `docs/world.md`, `docs/decor.md`. F5 pendiente.

## 2026-12-03 · `buffy` · Tickets nuevos del backlog de Ruben

- Abiertos T-0123 (biomas por temperatura: desierto no junto a nieve), T-0124 (UX y
  HUD general), T-0125 (las flechas alteran los FX de hojas, sospecha `attack_range`),
  T-0126 (noche más oscura), T-0127 (contador de metros arriba en el centro) y T-0128
  (enemigos escalan con metros, días y noche). Sin reclamar; cada uno lleva contexto,
  plan y criterios.

## 2026-12-03 · `buffy` · T-0121/T-0122: step-up y x64

- Causa T-0121: el test de apoyo con `test_move` daba `true` cuando el cuerpo solapaba el escalón, aceptando lifts de 15 px para 16 y dejando el pie dentro.
- Arreglo: `recovery_as_collision = true` en horizontal/headroom/apoyo; lookahead limitado a 16 px.
- Causa T-0122: a x64 el avance horizontal de ~139 px/frame entraba en el terreno; el clamp solo cubría la caída.
- Arreglo: con frames > 1/30 s se limitan ambos ejes a 16 px por `move_and_slide` y se restaura la velocidad real; 60/120 FPS intactos.
- Probe `tools/player_physics_probe.gd`: PASS en escalón 16 px a x64 y 600 frames desde 10M sin caer (holgura 27.2 px). F5 pendiente.

## 2026-12-03 · `buffy` · T-0126/T-0127/T-0128

- Noche: velo a 0.18, `CanvasLayer` 9 para no oscurecer el HUD.
- Metros: el cálculo existía desde T-0061, pero el nodo `Meters` había desaparecido de `game.tscn`; restaurado.
- Dificultad: `difficulty_for()` + `_spawn_difficulty()` en `EnemyBase`, días en `DayNightCycle`; solo enemigos nuevos, tope 2.5×.
- Probe `tools/progression_probe.gd`: noche/metros/dificultad PASS. F5 pendiente.

## 2026-12-03 · `buffy` · T-0124/T-0125

- T-0125: no hay ruta de flechas a ataque; `tools/input_probe.gd` deja claro que no mueven, no atacan y no llenan `attack_rects`, mientras un ataque real sí. Sin cambio de código.
- T-0124: primer hueco de feedback cerrado con `UILayer/Toast` (`Inventory full` / `Cannot pick it up`), reutilizable y con EN/ES. Queda revisión visual de conjunto para F5.

## 2026-12-03 · `buffy` · T-0123

- Temperatura por bioma + segundo ruido lento; pesos por cercanía y veto directo nieve↔desierto.
- Probe de 1M tiles: 787 runs, 0 repeticiones, 0 empalmes polares/tropicales, longitudes válidas y reconstrucción idéntica. F5 pendiente.

## 2026-12-03 · `buffy` · Castillos menos frecuentes (T-0130)

- Ruben: los castillos salen demasiado. `Test Tower` (puerta del dungeon,
  `dungeon_entrance.tscn`) estaba a 1.0 por chunk en bosque rojo y pradera, herencia de
  las pruebas de T-0116/T-0117.
- Cambio: 0.04 (1 cada ~25 chunks) en `resources/world/biomes/bosque_rojo.tres` y
  `pradera.tres`, y `min_distance_tiles = 512` en `tower_test.tres` para no tener uno en
  el spawn. `docs/world.md` al día. F5 pendiente.

## 2026-12-03 · `buffy` · Enemigos en nieve/arena solo hundían en las esquinas (T-0131)

- Ruben: en la nieve y la arena los enemigos deberían borrar el manto donde están pero
  solo lo hacen en las esquinas; su sospecha era la velocidad. No es la velocidad:
  `_footprint_of()` no la usa.
- Causa: el test era `absf(hurt_rect().end.y - ground) > 14`, y `EnemyBase.hurt_rect()`
  fusiona una caja por defecto de 56 px de alto que cuelga 28 px por debajo de los pies;
  medido en un slime apoyado: `rect.end.y - ground = 28`. Solo cuadraba cuando la muestra
  de suelo de esa columna caía 1 tile más abajo (bordes = "esquinas").
- Arreglo en `scripts/world/spritefusion_ambient.gd`: `is_on_floor()` + aceptar el suelo
  dentro del rectángulo vertical del actor. Sonda headless en nieve (seed 12345): antes
  `fp=(inf, inf)`, después `fp=(x, 14)` y marcas creadas. `docs/fx.md` actualizado.

## 2026-12-03 · `buffy` · Arqueros y hojas: radio de puntería como caja de golpe (T-0132)

- Ruben: los arqueros al disparar levantan las hojas sin tocarlas. No era la flecha
  (`archer_projectile.gd` no toca FX): `EnemyBase.attack_rects()` devolvía las formas de
  `attack_range`, que en los enemigos a distancia es solo el radio de puntería (arquero:
  círculo 180 × escala 2 → caja de 720×720). El FX de hojas levantaba todo lo de dentro
  mientras duraba la animación (1,1 s).
- Arreglo: `attack_rects()` devuelve vacío si `ranged_enemy`; el fantasma también deja de
  barrer hojas. Orco y demás cuerpo a cuerpo conservan su rectángulo (63×60 en la sonda).
  `docs/fx.md` al día. F5 pendiente.

## 2026-12-03 · `buffy` · Un castillo solo deja entrar una vez (T-0134)

- Ruben: tras pasarse un castillo no debería dejar volver a entrar a ese.
- `DungeonLayer` guarda en `_used_doors` el seed de cada castillo abierto (se marca al
  arrancar el dungeon, también al restaurar partida). `_nearest_door()` ignora los usados
  (sin prompt) y `enter()` los rechaza. Vive con la run, no con el chunk.
- Sonda headless: entrar → `_leave()` → `nearest=null`, prompt oculto, segundo `enter()`
  bloqueado. `docs/dungeon.md` al día. F5 pendiente.

## 2026-12-04 · `opencode` · Fusión de la cadena de Ruben y del trabajo de Jorge

- main recibe la cadena de Ruben por el PR #17 (`feat/ruben-consolidado`): desierto,
  cementerio, torre, paso a x64, noche/metros y T-0110…T-0134. Rama nueva
  `fusion-ruben-forge` encima de `main` con `BOSSCODING+NEWITEMS` (Jorge, commit
  `aef4620`) ya fusionado.
- Conflictos resueltos a mano: 5 `docs/*`, `inventory.gd`, `debug_tools.gd`, `fx.gd`,
  `player.gd` y los 4 ficheros del vault. Criterio: se queda el código y la documentación
  de Ruben donde ya hay refactor (stats panel con `show_stats_panel`, sangre de
  `SpriteFusionBlood`, debug apagado por defecto) y se conserva lo de Jorge que aporta
  (`burn_tick`, maldición del viking, loadout T-0054 + muñeco, enemigos nuevos).
- Ojo, Jorge: su base es `ccbae38` (2026-11-17), 113 commits por detrás. Su boss y sus
  enemigos nuevos están en `enemy_scenes`/`enemy_counts` de pradera, bosque rojo y nieve
  (2 + 2 + 2 por chunk, boss de 750 HP incluido). Su versión del panel de stats quedó
  sustituida por la de Ruben (i18n, `show_stats_panel` y crit en rojo) sin perder sus
  multiplicadores, y sus docs tocaban un `world_generator` de antes de T-0114.
- Comprobado en estático: 0 marcadores, 0 rutas `res://` rotas (345), 0 `class_name`
  duplicados (101), 0 funciones duplicadas por fichero, 0 `.uid` duplicados. Sin F5.

## 2026-12-04 · `opencode` (continuado) · Arena del boss en la última planta del castillo

- El `BadFaithWizard` deja de spawnear en el mundo abierto (`world_generator.gd`,
  `pradera.tres`, `bosque_rojo.tres`, `nieve.tres`) y pasa a ser el jefe exclusivo de la
  última planta de cada castillo.
- `CastleLayout.build_arena()` crea una sala plana de 28×22 (`arena = true`),
  `CastlePainter` deja libre su fondo y `DungeonGenerator` añade `ArenaSky` (`z_index = -5`
  siguiendo `RenderingServer.get_default_clear_color()`, o azul diurno en `dungeon_test`),
  bloquea el portal violeta (`PORTAL_COLOR`) hasta `died` y evita cajas/monedas/arqueros allí.
- Rematado antes de commitear: `DungeonGenerator.clamp_x_to_hall()` para que las
  invocaciones del mago no nazcan dentro de las paredes o en el vacío cuando pelea en un
  borde, y guardia contra `NAN` en `bad_faith_wizard._ground_y_at()`. Sin F5.

## 2026-12-04 · `fusion-ruben-forge` · Partículas de arena por destrucción de columna (T-0118)

- `SpriteFusionAmbient` detecta la transición intacta → aplastada (`_sand_destroyed`) por columna donde `_cover_at()` es verdadero y genera `SandGrain` (máx. 40) justo en la columna destruida. Sin emitir desde entidades ni fuera del desierto. Sin F5.

## 2026-12-04 · `fusion-ruben-forge` · Arena más densa/lenta, spawns y sangre por enemigo

- Arena FX: 3 granos por columna (`SAND_GRAIN_MAX = 180`), `SAND_PRINT_LIFE = 18.0` y `SAND_PRINT_FADE = 8.0`.
- Tamaños y spawns: `no_honour_warrior` a `1.3` solo en castillos y ruinas; `viking` a `1.6` solo en `nieve.tres`.
- Sangre: `EnemyBase.has_blood` (`false` en esqueleto y fantasma) y `blood_color` verde en slime/sapo, violeta en demonio/mago. Sin F5.

## 2026-12-04 · `buffy` · Auditoría de documentación y fusión a `main`

- Ruben pide dejar toda la doc al día y fusionar la rama. Auditoría completa de `docs/`
  contra el código de `fusion-ruben-forge`: 12 ficheros corregidos (arena de granos, nieve con
  viking, castillos al 4 %, panel de stats apagado, paleta de UI, arena del boss, catálogo de
  pasivas a 46, 12 consumibles + 46 pasivas, tablas de loot vacías, tienda y historial).
- Vault: `items.md` a 58 objetos con 14 fichas nuevas, `enemies.md` con los 4 enemigos que
  faltaban y spawns corregidos, `documentacion.md` con `dungeon`/`shop`/`decor` y sin la fila
  falsa de "morir respawnea". Tickets T-0074/T-0075 → T-0135/T-0136 (ids ya usados por
  estructuras), T-0103…T-0106 y T-0130 a `resueltos/`, T-0137 abierto para el boss que no se
  guarda.
- `fusion-ruben-forge` fusionada en `main` por squash tras el commit de docs; sin F5.
- Ficheros: `docs/*`, `vault/{estado,changelog,bitacora,roadmap,items,enemies,documentacion,planning-estructuras}.md`,
  `vault/items/*.md`, `vault/tickets/**`.

## 2026-12-04 · `buffy` · Efecto de recogida de Sprite Fusion (T-0138)

- Ruben pasa la página del efecto `pickup` de Sprite Fusion y pide implementarlo para
  recoger objetos y monedas. Portado sin arte nuevo: `PickupMagnet` para el salto y el arco
  (0.1 + 0.34 s, ease 2.2) y `PickupSparkles` para las motas, la sombra, la estela y el pop,
  todo dibujado en `_draw()` a un píxel de mundo por píxel de arte.
- `coin.gd` (`magnet_radius` 40) y `item_pickup.gd` (`magnet_radius` 44) se enganchan al
  imán; el pago sigue en `add_coin()` / `on_pickup()` y ahora ocurre al llegar. El rechazo
  por inventario lleno devuelve el objeto a su sitio y desarma el imán hasta que el jugador
  se aleja.
- Fuente de la receta en `assets/vfx/spritefusion/pickup.ts` (MIT) y fila en el README de
  esa carpeta. `docs/fx.md`, `docs/loot.md` y `docs/items.md` actualizados.
- Rama `feat/pickup-vfx`; no se ha abierto Godot: F5 pendiente de sensaciones (radio, arco y
  pop).

## 2026-12-04 · `buffy` · Slash del jugador con Sprite Fusion (T-0139)

- Ruben pasa la página del efecto `slash` y pide encuadrarlo con los ataques del jugador,
  sólo para él. `PlayerSlash` (`scripts/fx/player_slash.gd`) inscribe el creciente en la
  hitbox del ataque activo: centro `_hitbox_offsets` espejado, radio = mitad del ancho y
  `squash` = mitad del alto / radio; la duración sale de la animación
  (`frames / fps / speed_scale`), así que la velocidad de ataque también acorta el barrido.
- `player.gd`: `_spawn_slash()` en `_try_attack()` y `_attack_seconds()`. El nodo cuelga del
  jugador (lo acompaña mientras se mueve atacando) y se libera solo al acabar las partículas.
- Fuente de la receta en `assets/vfx/spritefusion/slash.ts` (MIT) y fila en el README de esa
  carpeta. `docs/fx.md` y `docs/player.md` actualizados. Sin Godot: F5 pendiente del encuadre
  exacto en los tres ataques y en las dos direcciones.

## 2026-12-04 · `buffy` · Imán de objetos más corto y cheats de ítems (T-0140)

- Ruben: el efecto de recoger objetos salta desde demasiado lejos y quiere de vuelta los
  cheats del numpad. `item_pickup.gd:magnet_radius` baja de 44 a **24 px** (el contacto son
  16); la moneda sigue en 40.
- `scenes/inventory/inventory.gd`: se retira `DEBUG_TOOLS = false` (T-0005) y los cheats
  (`KP 1`, `KP 2`, `KP /`) pasan a colgar de `GameSettings.debug_tools`, el interruptor de
  **Ajustes → Debug tools** que ya enciende el resto del numpad. Ruta inexistente →
  `push_warning` y nada más.
- Comprobadas las 53 rutas de las listas de debug; docs `items`/`player`/`ui`, README y la
  skill `estado-items` actualizados. F5 pendiente de la tecla y del radio nuevo.

## 2026-12-04 · `buffy` · Spawn invisible y monedas desde lejos (T-0141, T-0138)

- Ruben: el jugador no debería verse caer, tiene que ir apareciendo; y recuerda que las
  monedas se recogen desde lejos.
- `fall_intro.gd`: `modulate.a = 0` al arrancar y `_start_reveal()` encadena espera
  (`reveal_delay_seconds` 0.4) + fundido (`reveal_seconds` 1.4) + `_finish`. El fundido lo
  había quitado T-0129; vuelve.
- `coin.gd`: `magnet_radius` 40 → 64 (los objetos siguen en 24 desde T-0140).
- Docs `player`/`world`/`decor` corregidos (decían que el fundido ya no existía y seguían en
  1 s / 2.5 s), `fx`/`loot` con el radio. F5 pendiente del fundido y del imán.

## 2026-12-04 · `buffy` · Spawn: el arbusto tapa y el jugador sale andando (T-0142)

- Ruben da marcha atrás a T-0141: nada de invisibilidad. El arbusto tiene que tapar siempre y
  el jugador salir andando solo hacia la derecha; luego se juega.
- `fall_intro.gd` reescrito: sin `modulate` ni fundidos; al aterrizar `spawn_auto_walk` y el
  cuerpo corre hasta pasarse del borde derecho de la copia del arbusto (+24 px), momento en
  que se retira la copia, vuelve el arbusto real y se entrega el control. `max_walk_seconds`
  2.5 de red. La cámara sigue la X durante la salida para no saltar al cambiar de mando.
- `player.gd`: `spawn_auto_walk` hace que la rama sin control tienda a `effective_move_speed()`
  en el suelo en vez de frenar.
- T-0141 movido a `resueltos/` como descartado (no llegó a fusionarse) y T-0142 abierto en su
  lugar. Docs `player`/`world`/`decor` reescritos. F5 pendiente de la salida y del encuadre.

## 2026-12-04 · `buffy` · Slash por ataque, comprobado frame a frame (T-0149)

- Ruben: el slash está mal colocado; el ataque 1 sube, el 2 baja y el 3 es una estocada.
  Pide comprobarlo captura a captura, así que esta vez **sí se abre Godot** (4.7.2 en xvfb).
- Primer hallazgo con las capturas: el creciente inscrito en la caja era enorme y flotaba
  delante de la espada. Segundo: el artista ya dibuja la estela del golpe en `Attack 1 f4` y
  `Attack 2 f2` (art x 36..55, y −24..+17), así que el efecto se calca de ahí: radio 21 y
  centro 34 px delante. Tercero: el barrido al 17 % ocurría antes de que saliera la hoja; la
  ventana ahora es propia de cada ataque.
- Tool nuevo `tools/slash_shot.gd` (jugador solo, suelo plano, caja en magenta, un PNG por
  frame) y cuatro iteraciones: la estocada salía 34 px adelantada porque el nodo está sobre el
  centro del creciente y se dibujaba en su espacio; corregido restando el offset. Líneas de
  velocidad sin puntear y eje de la estocada a la altura de la hoja (+4.5).
- Al final la punta blanca cae en x ≈ 46..54, la punta real de la espada (`Attack 3 f2` marca
  x ≈ 50) y el creciente se solapa con la estela rosa del sheet. Ticket abierto (renumerado
  a T-0149 porque el T-0143 lo ocupó el pase de interfaz mientras trabajaba).

## 2026-12-04 · `buffy` · Skill de UI y tickets de interfaz, curación y veneno

- Instalada la skill `godot-ui-polish` (`~/.config/opencode/skills/godot-ui-polish/`):
  tema único, panel 9-slice, ritmo de espaciado, estados hover/focus/disabled, contraste
  y capturas por pantalla.
- Abiertos T-0143 (pase grande de interfaz: todo al nivel del menú de pausa, incluido el
  viewport nuevo de 768×432), T-0144 (curación con el VFX de Sprite Fusion) y T-0145
  (estado de veneno + VFX de veneno). Sin reclamar; cada uno con contexto, plan y
  criterios.

## 2026-12-04 · `buffy` · Tickets de FX ambientales (niebla, luciérnagas, lluvia)

- Abiertos T-0146 (niebla en el cementerio), T-0147 (luciérnagas de noche en los bosques)
  y T-0148 (lluvia ocasional en todo menos desierto y nieve), con las referencias de
  Sprite Fusion. Cada uno lleva contexto del sistema de ambiente (`biome_particles.gd`,
  `spritefusion_ambient.gd`, `DayNightCycle`), plan, decisiones abiertas y criterios.

## 2026-12-04 · `buffy` · Tickets de quemadura visual y boss elemental

- Abiertos T-0149 (el actor quemado arde con el VFX `fire` de Sprite Fusion, enganchado al
  estado y no al tick) y T-0150 (una variante del Bad Faith Wizard por bioma: veneno,
  electricidad, fuego, hielo y agujeros negros/explosiones, con ropa y ataques propios).
- T-0150 queda con preguntas abiertas para ampliarlo con Ruben: ubicación, convivencia con
  el mago actual, kit por variante, elección de variante, arte, estados elementales y loot.

### T-0150 · decisiones de Ruben (2026-12-04)

- Variante en la arena del castillo según el bioma donde está el castillo; nada de bosses
  de mundo abierto. El mago morado actual pasa a ser la variante de cementerio.
- Moveset personalizado por variante (no un kit recoloreado), usando todo lo posible los
  VFX de Sprite Fusion; cada una con al menos un proyectil o un ataque telegrafiado en el
  mapa. Tinte de ropa + FX nuevos, sin sprite nuevo. Estados elementales sí; loot fuera
  del ticket.
- El detalle de ataque/colores/valores de cada elemento lo dará Ruben; queda anotado en el
  ticket como preguntas pendientes.

## 2026-12-04 · `buffy` · T-0143 reclamado y entregado (pase grande de interfaz)

- Reclamo T-0143 (`ui`): un tema único para HUD, inventario, menús, tienda, muerte, toast y
  prompts. Ficheros: `resources/ui/game_theme.tres`, `scenes/ui/*`, `scenes/inventory/*`,
  `scenes/game.tscn`, `scenes/main_menu.tscn`, `item_pickup.tscn`, `scripts/player.gd`,
  `scripts/world/{merchant,dungeon_layer}.gd`, `scripts/structures/castle/dungeon_generator.gd`,
  `scripts/ui/*`, `scripts/debug_tools.gd`, docs y vault.
- Entregado en `revision`: se borraron los estilos inline y los tres `slot_*.tres`; cada
  pantalla usa variaciones del tema. Verificado con `tools/ui_probe.gd` y capturas reales de
  `tools/ui_shot.gd` a 768×432 (en `docs/ui.md`). Falta el F5 de Ruben.

## 2026-12-04 · `buffy` · T-0151: el panel de stats vuelve a la izquierda

- Ruben lo pide de vuelta: `Player.show_stats_panel` pasa de `false` a `true` por defecto
  (T-0133 lo había apagado). Mismo panel, misma posición (5, 82), mismo alpha 0.6 y
  `HudStats` del tema único. Docs `ui`/`player` corregidos y captura nueva del HUD.

## 2026-12-04 · `buffy` · Ficha del boss de veneno de pradera (T-0152)

- Abierto T-0152 (*Wizard of the Rot*) con la ficha completa: orbes verdes que explotan en
  nube de veneno corto, charcos telegrafiados con slow, nova de empuje conservada, fuego
  oscuro eliminado y **2 slimes normales** en vez de caballeros, sin fuego oscuro encima.
  Efectos verdes de Sprite Fusion (aura de esporas, estela, anillos, burbujas) y plan
  técnico con el prerrequisito del bioma del castillo.
- T-0150 queda como paraguas con la tabla de variantes enlazando su ticket; las otras
  cuatro siguen pendientes de detallar.

## 2026-12-04 · `buffy` · T-0145: veneno y estar envenenado

- Estado único que **renueva** en vez de acumular, para no duplicar el sistema de quemaduras:
  `apply_poison(dps, seconds)` guarda la dosis máxima y el tiempo máximo, tica cada segundo y
  escribe `health` saltándose guardia, defensa e i-frames. `has_dot()` cuenta veneno y
  quemaduras.
- **VFX**: port de la receta `poison` de Sprite Fusion en dos nodos world-space —
  `SpriteFusionPoison` (charco) y `PoisonAura` (banda verde sobre la silueta muestreada del
  frame del sprite). La primera pasada llenaba la pantalla de gas y dejaba al slime como un
  blob iluminado: charco a 14 px de medio ancho, gas tope 18 bocanadas y banda a 0.38.
- **Fuentes**: la nube de *Skin Tubercles* aplica veneno y el slime lo deja al morder; el resto
  de enemigos puede activarlo con `poison_dps` / `poison_seconds` sin tocar código.
- **HUD y ajustes**: `UILayer/Poison` (`POISONED Ns`) y casilla **Poison effects** en Ajustes →
  vídeo, con la clave EN/ES en `game_settings.gd`; apagada, el estado sigue hiriendo.
- Verificado con `tools/poison_shot.gd` (jugador 96/100 tras el primer tic de 4 dps, slime
  27 → 3). Falta el F5 de Ruben.

## 2026-12-04 · `buffy` · T-0144: curación con el VFX de Sprite Fusion

- Portada la receta `heal` (MIT) a `SpriteFusionHeal` (`scripts/fx/spritefusion_heal.gd`),
  dibujada píxel a píxel con dither Bayer: charco de luz, columnas que suben, tres bandas
  por el cuerpo y cruces con contorno. Sin texturas ni dependencias.
- `fx.heal()` deja de ser un `_burst` y pasa a instanciar el nodo; conserva el `+N`.
  `Player.heal()` pasa los pies (`+27`) en vez del punto del pecho.
- Dos pasadas de ajuste con capturas: la banda era una barra blanca que sobresalía del
  cuerpo y el halo se derramaba bajo la plataforma; ahora el cuerpo se estrecha hacia la
  cabeza (24 → 12 px) y el charco se aplana (26×7).
- Verificado con `tools/heal_probe.gd` (dos heals solapados se liberan a los 2.8 s) y
  `tools/heal_shot.gd` a 1× y 2×. Docs `fx`, ticket y vault al día. Falta el F5.

## 2026-12-04 · `buffy` · T-0147: luciérnagas de noche en los bosques

- Port de la receta `fireflies` (MIT) como **nodo propio** `Fireflies` en vez de un `ambient`
  más: es un efecto nocturno con encendido y apagado, no clima de bioma permanente. Pool fijo
  de 26 puntos, un solo `_draw()`, sin partículas ni nodos por luciérnaga.
- **Señal de noche**: `DayNightCycle.night_factor()` pasa a ser público (0..1, el mismo fade
  que cielo, estrellas y velo). Se multiplica por la parte del bioma y se limita a `Red Forest`
  y `Meadow`; el cementerio conserva la niebla de T-0146 y desierto/nieve no lo ven.
- **Reciclaje por rect visible** con el zoom dividido: en la primera prueba con la cámara a
  zoom 4 las luciérnagas nacían fuera de cuadro; el rect se calcula desde la cámara y sirve
  igual en juego y en las sondas.
- Ajustes: `VfxSettings.fireflies_enabled` (`[vfx] fireflies`) + casilla **Fireflies at night**
  en Ajustes → vídeo, EN/ES, y la cantidad escala con la calidad (`particle_scale()`).
- Verificado con `tools/fireflies_shot.gd` (noche, toggle off, día) y una captura de
  `game.tscn` de noche en Meadow. Falta el F5 de Ruben.

## 2026-12-04 · `buffy` · T-0146: niebla de ambiente en el cementerio

- `SpriteFusionFog` (`scripts/world/spritefusion_fog.gd`): 9 bancos bajos con una textura
  300×44 generada una vez (Perlin, densa abajo, irregular arriba y difuminada en los
  extremos), en world space, siguiendo el suelo y reciclándose alrededor de la cámara.
- No se toca el `ambient`: el bioma estrena `fog_density` (cementerio 0.55), mezclado en
  `WorldGenerator.fog_density_at_world_x()`, así que las hojas moradas siguen y la niebla
  se apaga en la transición. En la mazmorra la capa ya se oculta.
- Calidad: menos bancos y más tenues a media; en baja desaparece. Translúcida y baja, no
  tapa al jugador ni al HUD.
- Verificado con `tools/fog_probe.gd` y `tools/fog_shot.gd` (1× y 2×). Dos correcciones tras
  las capturas: el mundo se resolvía antes de existir (niebla invisible) y los bancos se
  veían como cajas (textura repetida → parches con extremos difuminados).

## 2026-12-04 · `buffy` · Los slimes ya no envenenan (ajuste de T-0145)

- A petición de Ruben: el mordisco del slime vuelve a ser melee puro. Se quitan de
  `scripts/enemies/slime.gd` los `poison_dps` / `poison_seconds` que le puso T-0145, así que
  ningún enemigo aplica veneno; el estado, el HUD y los VFX siguen para la nube de
  *Skin Tubercles* y para quien active los exports de `EnemyBase`.
- Docs `enemies` y `player` corregidos, nota en el ticket T-0145, changelog y estado al día.

## 2026-12-04 · `buffy` · La aparición espera 1 s antes de correr

- Petición de Ruben: al empezar la partida la aparición se espera un segundo antes de
  correr, en vez de caer ya con el ciclo de carrera.
- `fall_intro.gd`: nuevo export `run_delay_seconds` (1 s) con contador `_run_delay_left`;
  `spawn_run_animation` se enciende al agotarlo y `_start_walk()` no arranca la salida del
  arbusto hasta entonces. Con 0 se comporta como antes.
- Docs `player` y `world` actualizados.

## 2026-12-04 · `buffy` · Consumibles sueltos por el mapa

- Petición de Ruben: que de vez en cuando aparezcan consumibles por el mapa.
- `WorldGenerator`: grupo Consumables con escena, probabilidad por chunk (0.4), pool y
  altura. `WorldSpawns.roll_consumables()` usa un RNG propio (seed + chunk + sal `i:`) para
  no mover los rolls de decor ni de estructuras, y como mucho pone uno por chunk (chunks 1+).
- `ItemPickup`: nueva señal `picked_up` y export `expires` (por defecto true, como estaban
  los drops); los del mapa van con false para que no se desvanezcan. El id `i:x:y` se marca
  como recogido en la persistencia, así que no reaparece ni al recargar el chunk ni al cargar
  la partida.
- Docs `loot` y `world` actualizados.

## 2026-12-04 · `buffy` · Rotura de cajas más vistosa y coleccionables

- Petición de Ruben: que romper una caja luzca estilo Sprite Fusion y que pueda soltar
  consumible y, a veces, coleccionables aleatorios de su propia loot table.
- `scripts/fx/spritefusion_crate.gd` (`SpriteFusionCrate`): destello, tablas que voltean y
  rebotan en el suelo de la caja, polvo y destellos, todo a píxel con dither y la paleta del
  `crate.png`. `fx.crate_break()` lo crea; el nodo se libera a los 1.1 s y baja sus counts
  con la calidad.
- `BreakableBlock`: `collectible_drops` (`Array[LootEntry]`) con tirada propia, suma de
  probabilidades y elección ponderada, igual que los enemigos; `_spawn_item()` centraliza
  el pickup para consumible y coleccionable. Tabla de 5 pasivas genéricas en la escena de
  la caja (13 % total).
- Docs `fx` y `loot` actualizados.

## 2026-12-04 · `buffy` · Parry con el VFX `impact` de Sprite Fusion (T-0153)

- Petición de Ruben: un efecto con estilo Sprite Fusion para el parry.
- `SpriteFusionParry` (`scripts/fx/spritefusion_parry.gd`): receta `impact` (MIT,
  `assets/vfx/spritefusion/impact.ts`) variante `hit` — estrella de 8 púas, 4 esquirlas
  curvas, anillo, chispas con estela y pop caliente — dibujada píxel a píxel con dither.
- `fx.parry()` la instancia con su `tint` (dorado, cian en el guerrero) y mantiene `PARRY!`,
  sacudida y destello; `parry_ready()` sigue con su `_burst` pequeño.
- Ajustes sobre la receta, vistos en las capturas: la estrella dura 4 frames (2 era un
  parpadeo a 60 fps) y el anillo pasa a 1 px y ascua, porque a 1:1 se leía como una
  burbuja alrededor del jugador.
- Verificado con `tools/parry_shot.gd` (dorado 1×, cian y 2×, `/tmp/parry_*.png`). Sin F5.

## 2026-12-04 · `buffy` · Castillos al 6 % y en cualquier bioma (T-0154)

- Petición de Ruben: subir un poco la frecuencia del castillo y que salga en cualquier bioma.
- `pradera.tres` y `bosque_rojo.tres`: `Test Tower` 0.04 → 0.06.
- `cementerio.tres`, `nieve.tres` y `desierto.tres`: `structure_kinds` con sólo `Test Tower`
  al 0.06; eran los tres biomas sin ninguna estructura.
- Sin tocar `tower_test.tres` (`biomes` vacío = todos) ni el resto de estructuras.
- Docs `world` y `biomes` actualizados. `tools/golden/*.json` desfasado hasta el próximo
  `--write`. Sin F5.

## 2026-12-04 · `buffy` · FX de ataque un 15 % más grandes (T-0155)

- Petición de Ruben: subir un poco el tamaño de los efectos de ataque.
- `scripts/fx/player_slash.gd`: `SIZE_SCALE` 1.15 aplicado al radio del arco (21 → 24), al
  grosor de banda y eco y al alcance de la estocada (~60 px desde la empuñadura).
- Sin tocar forma, centro ni tiempos; partículas y destello escalan con `radius`.
- Docs `fx` actualizados. Sin F5.

## 2026-12-04 · `buffy` · Wizard of the Rot, boss de veneno de pradera (T-0152)

- Ruben: "hazlo, de momento ignora texturas pero haz todo el resto". T-0152 completo sin
  arte nuevo (la ropa verde es un tinte del sprite morado).
- **Bioma del castillo**: `DungeonLayer` resuelve `biome_at_world_x()` antes de descargar el
  mundo y lo pasa a `DungeonGenerator.start(seed, floor, biome_name)`; viaja también en
  `save_state()`. `_boss_scene_for()` elige escena de boss; el portal de la arena cambia a
  verde.
- **`scripts/enemies/poison_wizard.gd` + `scenes/enemies/poison_wizard.tscn`** (heredan del
  mago): orbe en vez de abanico, charco telegrafiado en vez de columna oscura, nova igual y
  2 slimes sin fuego oscuro.
- **`scripts/enemies/poison_orb.gd`/`.tscn` y `scripts/enemies/poison_puddle.gd`**: orbe que
  estalla en nube y charco con runa, veneno y 20 % de slow. `poison_cloud.gd` pasa a
  `setup()` + `hits_player`/`hits_enemies`; `Player.apply_slow()` nuevo.
- Docs `enemies`, `dungeon`, `fx` y `player`; T-0150 marca pradera como hecha. Sin F5 y sin
  haber abierto Godot: parseo y aspecto pendientes de revisar.
- **Aviso para el otro agente**: el commit `fa68356` (T-0157) se llevó dentro
  `scripts/world/dungeon_layer.gd`, `scripts/structures/castle/dungeon_generator.gd` y media
  entrada de `changelog.md` de este ticket, porque el árbol se estaba compartiendo mientras
  se editaba. El código está correcto, pero el histórico queda mezclado; el resto va en el
  commit de T-0152.

## 2026-12-10 · `buffy` · Ficha del boss de electricidad de bosque rojo (T-0161)

- Leídas las recetas MIT de Sprite Fusion `lightning` (strike/impact/arc/crackle) y
  `energy` (charge/bolt/orb/beam) y abierto T-0161 (*Wizard of the Storm*): rayo
  telegrafiado de 0,8 s, proyectil de energía con aviso y shock que ralentiza sin DOT,
  nova de empuje conservada, orbe de plasma limitado a 1 en fase 2 y 2 storm wisps
  propuestos. Todo el daño es evitable y con números para 100 hp de jugador.
- T-0150 actualiza su tabla de variantes con el enlace a T-0161; quedan fuego, hielo y
  cementerio. A la espera de que Ruben confirme nombre, invocaciones y alcance.

### T-0161 · decisiones de Ruben (2026-12-10)

- Nombre *Wizard of the Storm*; **sin invocaciones** (ni slimes ni ghosts): el ataque
  identitario es una cadena de hasta 3 puntos de electricidad (4 en fase 2).
- Shock = un frame congelado + brillo alto 0,2 s + fundido de ~1 s, sin DOT.
- El `impact` de Sprite Fusion se usa en cadena, beam, bolt y muerte; el boss invoca
  rayos con el **beam**; ropa **amarilla** (necesita shader de tono, el multiply no vale).
- Ticket reescrito sin orbe ni invocaciones; el 75 % de reducción desaparece con ellas.

## 2026-12-10 · `buffy` · Salto al siguiente castillo y fichas de los tres bosses que faltan

- Ruben da la OST **por buena**: T-0158 y T-0160 pasan el F5 y sólo esperan el merge de
  `feat/audio-ost`.
- Debug nuevo: **`KP .` / `Ctrl+.`** salta a la siguiente puerta de castillo a la derecha.
  `WorldGenerator.next_castle_door_x()` reutiliza el recorrido de 64 chunks de
  `next_structure_x()` filtrando por `CASTLE_DOOR_STRUCTURE_PATH`; `DebugTools` gana
  `_teleport_to_castle()` y aterriza con `_travel_to_x()`. No entra en el castillo (la
  puerta sigue su regla de una visita, T-0134) y dentro no hace nada. Docs `player` y
  `world` y el README al día; sin abrir Godot.
- Tickets **T-0163** (fuego/desierto), **T-0164** (hielo/nieve) y **T-0165**
  (vacío/cementerio) abiertos con propuesta de nombre, ataques, valores, FX y preguntas
  para Ruben. T-0150 actualiza su tabla. **No se empiezan** hasta su repaso. Ficheros
  previstos: `scripts/enemies/*wizard*`, `scripts/structures/castle/dungeon_generator.gd`,
  `assets/vfx/spritefusion/`, `docs/enemies.md`, `docs/dungeon.md`, `docs/fx.md`.

## 2026-12-11 · `buffy` · Español en todos los textos (T-0166)

- Ruben pide que poner el juego en español traduzca absolutamente todo, incluidas las
  descripciones de objetos. Añadidas 116 claves `item.<id>.name`/`.desc` a
  `GameSettings.TRANSLATIONS` y ayudantes `Items.localized_name()` /
  `localized_description()` con `tr_key_or()` (reserva al inglés del `.tres`).
- Inventario (nombre, stats `inv.stat_*`, descripción), tooltip del `ItemPickup`, tienda
  y `Bought %s`, `POISONED`, `Floor`/`Boss` del castillo y overlay de debug localizados.
  `InventoryScreen`, `ItemPickup`, `DungeonLayer` y `DebugTools` escuchan
  `language_changed` para relabelar en caliente.
- Docs `ui.md` e `items.md` con la nota del 2026-12-11; ticket **T-0166**. Sin abrir Godot:
  comprobación estática y cruce de los 58 ids contra el diccionario. Falta F5 en español.

## 2026-12-11 · `buffy` · Fuera el checkout de ACE-Step 1.5 (T-0167)

- Ruben pide borrar el proyecto de ACE-Step 1.5 para recuperar GB, salvo que haya algo valioso.
  El disco estaba al 95 % (53 GB libres) y el checkout pesaba 29 GB, casi todo pesos (14 GB),
  `.venv` (6,4 GB) y `.cache` (8 GB).
- **Sí había algo valioso y no versionado**: `ost_gen.py` (captions, 64 pasos, SFT) y
  `make_loops.py` (compases, fade, denoise, ganancia estática). Se copian tal cual a
  `tools/ace-step/` y se borra el checkout entero, con sus logs y `ost_out/`.
- Hizo falta parar `acestep-api.exe` y su árbol de procesos: mantenían bloqueados `.venv` y el
  Redis local. Resultado: **29 GB recuperados**, 82 GB libres.
- Reponerlo es clonar `github.com/ACE-Step/ACE-Step-1.5`, copiar los dos scripts junto a
  `cli.py` y dejar que baje los pesos otra vez; queda escrito en `docs/audio.md`. No merece
  repo propio.

## 2026-12-11 · `opencode-jorge` · Icono de Mucus Potion y ratas de Forest's Might (T-0138)

- Petición del usuario: icono nuevo para "slime potion" (el arte ya estaba en
  `assets/items/slime potion.png`) y efecto nuevo para *Fuerza de la naturaleza*
  (`Forest's Might` / `fuerza_bosque`).
- `resources/pocion_mocos.tres`: `icon` → `res://assets/items/slime potion.png`.
- `forest_rat.gd` reescrito: `AnimatedSprite2D` + `SpriteFrames` desde la hoja de
  `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/` (6 pelajes, 4 frames de
  32 px), pelaje al azar, corre al enemigo vivo más cercano, **un mordisco por enemigo**
  (`_bitten`) y `hit_damage() = hitbox_damage * 0.05 + 3` leído en cada golpe. La rata
  blanca tiene 1 % de soltar una moneda; el resto de pelajes no tiene ningún efecto propio.
- `ForestForcePassive.gd` + `resources/fuerza_bosque.tres`: fuera `damage_per_tick`,
  `tick_seconds` y `block_projectiles`; entran `attack_ratio`, `base_damage` y
  `gold_chance`. Cadencia intacta (15 s, 8 s de vida, 180 px/s).
- Docs: `docs/passives.md`, `docs/items.md`, `vault/items/fuerza_bosque.md`,
  `vault/items/pocion_mocos.md`, `vault/items.md`, `vault/pasivas/arquero.md`,
  `vault/ideas.md`, `vault/roadmap.md`. Rama `enemy-changes`, sin F5.

## 2026-12-11 · `opencode-jorge` · Iconos de pickup al mismo tamaño en el mundo (T-0139)

- Petición del usuario: el **collar de huesos** (pickup de *Wolf Fang*,
  `resources/colmillo_lobo.tres` → `assets/items/iconos/Icon34.png`) se ve demasiado
  grande en el mundo; debe verse como el resto de objetos soltados.
- Causa: `item_pickup.tscn` tiene `Sprite2D.scale = (2, 2)` para dibujar a 32 px los
  iconos de 16×16; los cuatro iconos de 32×32 (`Icon12`, `Icon34`, `slime potion.png`,
  `sanguine_ruby` — los mismos de `docs/ui.md`) salían a 64 px. En el HUD/inventario ya
  estaba resuelto con `expand_icon` (T-0072).
- `item_pickup.gd`: const `WORLD_ICON_SIZE` (32) y `_fit_icon_to_world_size()`, llamado
  en `_ready()` al pintar el icono (`sprite.scale = 32 / max(textura)`). Los de 16×16
  siguen a ×2, sin cambio visual; alto del pickup, tooltip y colisión intactos.
- Docs: `docs/loot.md` (bullet en *Pickup physics*). Rama `enemy-changes`, sin F5.

## 2026-12-11 · `opencode-jorge` · F5 #1 de las ratas de Forest's Might (T-0138)

- Petición del usuario tras probar: las ratas deben **ir por el suelo**, **hacer su animación
  de correr** y **spamear cada 7 s**; además duda de que la rata blanca suelte oro.
- Causas encontradas: las patas caían 23 px bajo el suelo (`offset -8` frente a la fila 31 de
  la hoja) y la cadencia real era `interval + lifetime` = 23 s porque el temporizador no corría
  mientras la rata vivía.
- `forest_rat.gd`: `FEET_OFFSET = 31`, `_hug_floor()` con `GroundProbe.rest_surface()` (±20 px),
  ciclo de animación avanzado a mano desde `_physics_process` (`_advance_walk`, 8 fps, solo
  mientras corre). `ForestForcePassive.gd`: `interval = 7`, temporizador siempre corriendo,
  `_rats` para limpiar en `on_unequip` y `SPAWN_OFFSET` a la altura del suelo.
- **Acuerdo**: el 1 % de oro de la rata blanca **se mantiene** (con 1 de cada 6 ratas blancas
  serían ~600 ratas para ver una moneda; el usuario prefiere dejarlo así).
- Docs: `docs/{passives,items}.md`, `vault/items/fuerza_bosque.md`, `vault/pasivas/arquero.md`,
  `vault/ideas.md`, changelog, T-0138. Rama `enemy-changes`, **F5 #2 pendiente**.
## 2026-12-12 - opencode-jorge - bosses de desierto, nieve y cementerio

- Reclama T-0163, T-0164 y T-0165 desde eat/tickets-abiertos y las implementa sin esperar
  repaso: el desierto tambien pesa ya en main y los tickets dejan las dudas como opciones.
- Decisiones: fuego sin invocaciones y sin estado de quemadura (columna clara + charco);
  hielo sin invocaciones, solo pply_slow; vacio con los 2 caballeros y el 75 %.
- Ficheros: scripts/enemies/{fire,ice,void}_wizard.gd, ember_orb.gd, ember_puddle.gd,
  rost_wave.gd, ice_spikes.gd, lack_hole.gd, dark_fire_column.gd (paleta),
  scenes/enemies/*, scripts/structures/castle/dungeon_generator.gd, scripts/player.gd
  (pull_towards), scripts/vfx_settings.gd, scripts/fx.gd, scripts/ui/settings_panel.gd,
  scenes/ui/settings_panel.tscn, scripts/game_settings.gd, docs/*, ault/*.
- Verificado con --check-only y un probe headless de carga de las escenas. Sin F5.

## 2026-12-15 - opencode-jorge - KP . dentro del castillo

- T-0169: `DungeonGenerator.next_door_x()` devuelve la X de la puerta de salida/escaleras
  del piso actual; `DebugTools._teleport_to_castle()` la usa cuando hay castillo abierto.
- Ficheros: `scripts/structures/castle/dungeon_generator.gd`, `scripts/debug_tools.gd`,
  `docs/player.md`, `README.md`, `vault/*`.
- Verificado con `--check-only`. Sin F5.

## 2026-12-15 - opencode-jorge - contador de FPS en debug

- T-0170: `DebugTools._info_text()` añade `N fps` con `Engine.get_frames_per_second()` y las
  claves `debug.info` / `debug.info_unknown` de `game_settings.gd` llevan el nuevo campo.
- Ficheros: `scripts/debug_tools.gd`, `scripts/game_settings.gd`, `docs/player.md`, `README.md`,
  `vault/*`.
- Verificado con `--check-only`. Sin F5.

## 2026-12-15 - opencode-jorge - nieve, guardia y coste de bloqueo

- T-0171: `SpriteFusionAmbient` pasa la nieve a vida por columna independiente de arena y
  fija `SNOW_PRINT_LIFE` en 15 s (24 s de arena / 1.6). `Player`: guardia 14.4/s (+20 %) y
  `guard_block_stamina_fraction` 0.4 para bloqueos fuera de `parry_window`.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `scripts/player.gd`, `docs/fx.md`,
  `docs/player.md`, `vault/*`.
- Verificado con `--check-only`. Sin F5.

## 2026-12-15 - opencode-jorge - integración de `enemy-changes`

- Traídos todos los cambios de Jorge (`bf6ccb6`..`0e6ef44`) a `feat/tickets-abiertos` y fusionados a `main` sin perder T-0169/T-0170/T-0171 ni los jefes elementales.
- Conflictos resueltos a mano en `bad_faith_wizard.gd` (agujero negro + shuttle + teletransporte), `wizard_black_hole.gd/.tscn` (renombrado para no chocar con el `black_hole.gd` del mago de vacío), `dungeon_generator.gd`, `dungeon_layer.gd`, `debug_tools.gd`, `dark_fire_column.gd`, docs y vault.
- Ficheros: `scripts/enemies/`, `scenes/enemies/`, `scripts/structures/castle/dungeon_generator.gd`, `scripts/world/dungeon_layer.gd`, `scripts/debug_tools.gd`, `scripts/player.gd`, `scripts/collectables/`, `resources/`, `assets/items/`, `assets/vfx/spritefusion/`, `docs/*`, `vault/*`.
- Verificado con `--check-only`; sin F5 (el `.png` nuevo de Mucus Potion se importa al abrir el editor).

## 2026-12-15 — `buffy` — T-0172 FX de bosses con Sprite Fusion
Toca `scripts/fx/spritefusion_{ice,fire,embers}.gd`, `scripts/enemies/{ice_spikes,ice_nova,ice_wizard,fire_wizard,ember_puddle,ember_orb,basic_wizard,poison_wizard,poison_puddle,void_wizard}.gd`, `scripts/player_freeze.gd`, `assets/vfx/spritefusion/*.ts`, `docs/{fx,boss-fx-audit}.md` y vault. Commit en `fix/boss-vacio-agujero-jorge`.

## 2026-12-15 — `buffy` — T-0173 Hielo: pinchos que dañan, FX al suelo y freeze infinito
Toca `scripts/enemies/{ice_spikes,ice_nova,ice_wizard,frost_wave}.gd`, `scripts/player_freeze.gd`, `scripts/fx/spritefusion_ice.gd`, `scripts/player.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0174 Orbe de veneno en parábola

Toca `scripts/enemies/poison_orb.gd`, `scripts/collectables/poison_cloud.gd`, `scripts/enemies/poison_wizard.gd`, `docs/enemies.md`, `docs/fx.md` y vault. Rama `fix/boss-veneno-parabola`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0175 Orbe grande y nube de veneno

Toca `scripts/fx/spritefusion_poison.gd`, `scripts/fx.gd`, `scripts/collectables/poison_cloud.gd`, `scripts/enemies/poison_orb.gd`, `scripts/enemies/poison_puddle.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-orbe-grande-nube`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0176 Burbujas del telegraph, explosión expansiva y nube de 6 s

Toca `scripts/fx/{poison_bubble_tex,poison_burst,spritefusion_poison}.gd`, `scripts/fx.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-burbujas-nube`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0177 Burbujas de Sprite Fusion y orbe al suelo

Toca `scripts/fx/{poison_bubble_tex,poison_burst}.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-burbujas-sf-y-suelo`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0178 Pulir burbujas y nube grande

Toca `scripts/fx/{poison_burst,spritefusion_poison}.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx}.md` y vault. Rama `fix/veneno-pulido-burbujas-nube`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0179 Arena: laterales como muros sólidos

Toca `scripts/structures/castle/{castle_painter,castle_layout,castle_tiles}.gd`, `docs/dungeon.md` y vault. Rama `fix/arena-laterales-muros`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0180 Inventario sin línea amarilla de stats

Toca `scenes/inventory/inventory_screen.{tscn,gd}`, `resources/ui/game_theme.tres`, `scripts/game_settings.gd`, `docs/ui.md` y vault. Rama `fix/inventario-quitar-stats-amarillos`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0181 Cajas: o monedas o consumible aleatorio

Toca `scripts/world/breakable_block.gd`, `docs/{loot,world}.md` y vault. Rama `feat/cajas-monedas-o-consumibles`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0182 Césped animado de luciérnagas

Toca `scripts/world/fireflies.gd`, `docs/{fx,world}.md` y vault. Rama `feat/cesped-animado-luciernagas`. Sin F5.

## 2026-12-16 — `opencode-jorge` — T-0183 Césped en todo el mundo con físicas

- Césped de `fireflies.gd` (T-0182) movido a `scripts/world/swaying_grass.gd` (`SwayingGrass`) y nodo `swaying_grass` en `scenes/game.tscn`: visible en todo el sobremundo, día y noche y en todos los biomas, en z 0 detrás del jugador, con empuje y aplastado por resorte al pasar.
- `fireflies.gd` limpio de constantes, funciones y comentarios del césped.
- Docs `docs/fx.md`, `docs/world.md`, ticket T-0183 (resuelto), changelog y estado al día. Rama `feat/cesped-todo-mundo-fisicas`. Sin F5.

## 2026-12-16 · `buffy` · Mago eléctrico: relámpago del cielo y fuera el rayo horizontal (T-0184)

- Rama `feat/mago-electrico-relampago` desde `main`. A petición de Ruben: completar el
  mago eléctrico con todos los efectos de Sprite Fusion; faltaba el `strike` de
  `lightning.ts` y el beam horizontal (`energy.beam`) se borra.
- `scripts/fx/spritefusion_lightning.gd`: modo `STRIKE` + `play_strike(at, hit_delay, seed)`
  con nube de tormenta, líder, triple rayo, chispas, humo, marca quemada y arcos reptantes.
- `scripts/enemies/lightning_strike.gd` (`LightningStrike`): aviso 0.7 s (0.6 en fase 2),
  14 de daño en radio 22 px a los pies, señal `struck` y lanzamiento del rayo.
- `scripts/enemies/electric_wizard.gd`: `CAST_STRIKE` en vez de `CAST_BEAM`; exports
  `strike_*` y dos pasadas en fase 2. Borrados `electric_beam.gd/.uid`.
- `scripts/fx/spritefusion_energy.gd`: solo `charge`; fuera `play_beam`.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al día. Sin F5.

## 2026-12-16 · `buffy` · Pulido de FX eléctricos del mago de tormenta (T-0184)

- Petición de Ruben: nube mucho mejor, rayos en la posición del jugador con 0.2 s de
  aviso, FX eléctricos menos tiesos (como en la web), `impact` en los impactos de los
  rayos y más ceguera (flash).
- `scripts/fx/spritefusion_lightning.gd`: reescrito con rayos de horquillas recursivas y
  trazo grueso de 3 pasadas + glow, partículas propias con rebote/estelas/humo/polvo,
  `impact` de 1.6 s, `chain` con saltos entre puntos del suelo y `crackle` con arcos
  cortos; nube del `strike` a escala real de la receta, centrada y en 3 capas iluminadas;
  `play_impact()` con `ground_y` opcional.
- `scripts/enemies/lightning_strike.gd`: aviso 0.2 s y rayo visual en `_ready()`; el
  primer rayo cae con el daño. `electric_wizard.gd`: `strike_telegraph` 0.2 s en ambas
  fases. `chain_nodes.gd`: impactos con rebote en el suelo.
- `scripts/fx.gd`: flash del `strike` a alfa 0.6·k con 0.06 s de hold y 0.55 s de fade;
  `shock_screen()` a alfa 0.8, 0.3 s de hold y 1.3 s de fade; `damage_flash()` acepta
  `hold`/`fade`.
- Docs (`fx`, `enemies`) y vault al día. Rama `feat/mago-electrico-relampago`. Sin F5.

## 2026-12-16 · `buffy` · Cadena visible antes del daño y nube sin cortes (T-0184)

- `scripts/enemies/chain_nodes.gd`: los arcos de la cadena se crean en `_ready()` junto
  a los aros y se ven saltar entre los puntos durante el aviso de 0.7 s (como las
  burbujas del charco de veneno); al golpear se relanzan 0.45 s con los impactos.
- `scripts/fx/spritefusion_lightning.gd`: nube rehecha en 4 capas de puffs redondos
  (20/26/34/30, ±620 px) con culling de lo que queda fuera de cámara; fuera el
  rectángulo plano que la cortaba en vertical.
- Docs (`fx`, `enemies`) y vault al día. Rama `feat/mago-electrico-relampago`. Sin F5.

## 2026-12-18 · `buffy` · Contador de día en el HUD (T-0193)
- Añadido `UILayer/DayLabel` (`DAY 1` / `DÍA 1`) con `DayNightCycle.current_day()` y señal `day_changed`.
- Ficheros: `scripts/world/day_night.gd`, `scripts/game.gd`, `scripts/game_settings.gd`, `docs/ui.md`, `docs/world.md`, `vault/`.

## 2026-12-18 · `opencode` · Hielo: sin proyectil, pinchos sin freeze y salto reducido (T-0195)

- Petición de Ruben: quitar la onda de escarcha del mago de hielo; los pinchos no deben
  congelar; el freeze debe bloquear también el ataque y, mientras dura, el salto conserva
  solo un 5 % de fuerza (se sigue rompiendo el bloque con 2-5 saltos); la nova sigue
  congelando si su radio alcanza al jugador.
- `ice_wizard.gd/.tscn`: fuera `projectile` y el cast de ráfaga; borrados
  `frost_wave.gd/.uid` y `frost_wave.tscn`. Rotación: nova (~30 %), pinchos, repel.
- `ice_spikes.gd`: solo daño; fuera `apply_freeze()`.
- `player.gd`: `_frozen` bloquea `_try_attack()`; salto con `FREEZE_JUMP_FACTOR` 0.05;
  `is_frozen_now()`. `BowPassive.gd`: no dispara congelado.
- Docs (`enemies`, `player`, `fx`, `boss-fx-audit`) y vault al día. Rama
  `fix/boss-hielo-ajustes`. Sin F5.

## 2026-12-18 · `opencode` · Hielo: cristales en el mapa con congelación al salir (T-0196)

- Petición de Ruben: que el mago de hielo siembre cristales por el mapa como el charco de
  veneno; la congelación se da al salir y, si luego te chocas, solo hace daño.
- `scripts/enemies/ice_crystal.gd`: runa 1.1 s, `SpriteFusionIce.setup_crystals` 3 s,
  máximo 3 (el más viejo se rompe antes), parry y muerte lo rompen. Al abrir congela si el
  jugador está dentro; después ticks de 2 cada 0.5 s solo con daño.
- `scripts/enemies/ice_wizard.gd`: `CAST_CRYSTAL` (~40 %), nova (~30 %), pinchos; cría en
  el suelo bajo el jugador con `_ground_y_at()`.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día. Rama `fix/boss-hielo-ajustes`.
  Sin F5.

## 2026-12-18 · `opencode` · Hielo: orbe lento azul con estela y trayectoria (T-0198)

- Petición de Ruben: cambiar el proyectil lento que congela para que deje trayectoria y
  sea prácticamente un recolor del proyectil brillante del mago de veneno, pero azul y lento.
- `scripts/enemies/frost_orb.gd` + `scenes/enemies/frost_orb.tscn`: `FrostOrb`, recolor
  azul del orbe de píxeles con halo de `poison_orb` (`CORE`/`BODY`/`RIM`), estela
  `CPUParticles2D` azul y `Line2D` de trayectoria; vuelo recto lento (140 px/s), 4 de daño
  + `apply_freeze()` al impactar, se destruye con golpes/guardia/parry y caduca a los 3,5 s.
- `scripts/enemies/ice_wizard.gd` + `scenes/enemies/ice_wizard.tscn`: vuelve `projectile`
  (un orbe, `burst_count = 1`, `burst_spread_deg = 0`) a la rotación (~20 %; cristales ~35 %,
  nova ~25 %, pinchos resto); `frost_wave` sigue borrado.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día. Rama `fix/boss-hielo-ajustes`. Sin F5.
## 2026-12-18 · `buffy` · Dificultad exponencial y más enemigos (T-0194)
- `EnemyBase.difficulty_for()`: `1.06^(km) × 1.25^días × 1.15 noche`, tope 4×.
- `WorldSpawns.enemy_count_multiplier()`: ramp × dificultad de distancia, tope ×3.
- Ficheros: `scripts/enemies/enemy_base.gd`, `scripts/world/world_spawns.gd`, `scripts/world_generator.gd`, `tools/progression_probe.gd`, `docs/`, `vault/`.

## 2026-12-18 · `buffy` · Sin topes y teleport a 500 m (T-0196)
- Dificultad y enemigos sin tope; Teleport a 8000 px con salto al suelo del destino.
- Ficheros: `scripts/enemies/enemy_base.gd`, `scripts/world/world_spawns.gd`, `scripts/world_generator.gd`, `scripts/player.gd`, `scripts/collectables/TeleportConsumable.gd`, `resources/teleport.tres`, `scripts/game_settings.gd`, `tools/progression_probe.gd`, `docs/`, `vault/`.
## 2026-12-17 · `opencode` · Dash y nube fija del mago de tormenta (T-0186)

- Petición de Ruben: añadir el dash del recipe `movement` de Sprite Fusion al boss de
  rayo, hacer que la nube ocupe todo el cielo de la arena y que se ilumine como aviso
  antes de un rayo del cielo.
- `assets/vfx/spritefusion/movement.ts` (MIT) y `scripts/fx/spritefusion_movement.gd`:
  portado solo `dash` con `play_dash(from_x, to_x, ground_y, seconds)`; fantasmas 12×30,
  líneas de fricción, polvo/humo/chispas, marca de suelo, aro de salida y glow azul.
- `scripts/enemies/electric_wizard.gd`: `CAST_DASH` (no repite seguido) con `dash_damage`
  12, `dash_distance` 400, `dash_time` 0.2, tinte cian `DASH_TELL` y línea fijada al
  elegir cast; nube persistente en `_ready()` y liberada en `_on_death()`.
- `scripts/fx/spritefusion_lightning.gd`: `Mode.CLOUD`, `play_storm_sky()`, `warn_sky()`
  y `flash_sky()`; capas de puffs escaladas al ancho de la sala y luz con foco.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al día.
  Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 · `opencode` · Tres rayos en posiciones guardadas (T-0187)

- Petición de Ruben: los tres rayos del rayo del cielo no deben caer en el mismo sitio;
  guardar la posición del jugador a 0.0, 0.5 y 1.0 s y tirar cada rayo en su posición
  guardada a 1.0, 1.5 y 2.0 s.
- `electric_wizard.gd`: `_spawn_strike()` guarda la X tres veces cada `strike_bolt_gap`
  0.5 s y crea un `LightningStrike` por punto con `strike_telegraph` 1.0 s en ambas
  fases; fuera `_second_strike()`, `strike_second_gap` y `strike_twice_in_phase_two`.
- `lightning_strike.gd` / `spritefusion_lightning.gd`: cada rayo usa un solo trazo
  (`strokes = 1`) y omite su nube local (`with_clouds = false`) para no tapar la nube
  persistente; el aviso luminoso se refresca en cada guardado y destella en cada caída.
- Docs (`enemies`, `fx`) y vault al día. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 · `opencode` · Guardado 0.5 s antes y rendimiento de rayos/nube (T-0187)

- Petición de Ruben: adelantar medio segundo el guardado de cada posición y optimizar los
  efectos de relámpago, sobre todo la nube persistente, que bajaban el rendimiento.
- `electric_wizard.gd`: `_spawn_strike()` arranca en `_pick_cast()` (0.5 s antes del
  fotograma de impacto); `_perform_attack()` deja el caso como no-op.
- `spritefusion_lightning.gd`: redibujado acotado con `_redraw_wait` a 1/30 s y nube en
  reposo a 10 fps (`CLOUD_IDLE_REDRAW`), 30 fps con aviso/destello/arcos; nube sin
  Dictionary por puff y con menos arcos (~17 -> ~11 por puff); estelas de plasma/chispa
  con `draw_line` en vez de `_line` pixel a pixel.
- Docs (`enemies`, `fx`) y vault al día. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-18 — `opencode` — Césped con color de bioma y rata pegada al suelo (T-0188)

- Petición de Ruben: el césped animado sigue sin cambiar de color según el bioma y la
  rata de Forest's Might vuela en vez de ir por el suelo con el salto automático.
- `world_generator.gd` / `swaying_grass.gd`: se trae el tinte de T-0185 (no estaba en
  esta rama); cada tile consulta `biome_color_at_world_x(x, "grass")` y aplica la rampa
  `GRASS_SHADES` sobre el color del bioma.
- `forest_rat.gd`: `CharacterBody2D` con gravedad, máscara solo contra el mundo y
  `Area2D` hija para morder; corre hacia la X del enemigo y sube escalones de 16 px con
  `_try_step_up()` como el jugador. `FEET_OFFSET` corregido a 16 para que las patas
  queden en el suelo.
- `ForestForcePassive.gd`: la instancia se castea a `Node2D`; docs y vault al día.
  Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 — `opencode` — Rendimiento del mundo abierto: caché de conteos de bioma (T-0189)

- Petición de Ruben: el mundo abierto va a ~15 fps y el castillo a 240; mirar qué
  consume tanto y probarlo en el juego real.
- Sonda cargando la ranura 0 (Nieve, jugador inmortal): el `_draw()` del césped costaba
  36 ms de 48; 34 ms eran `WorldBiomes._biome_counts_at_tile()` (257 casillas por
  consulta × 48 tiles visibles × cada frame).
- `world_biomes.gd`: caché `_counts_cache` por tile (tope 8192). Medición tras el
  cambio: 20 -> ~90 fps (11 ms); el césped baja a ~2,4 ms. Resto: partículas de nieve
  ~3 ms, filtro ~0,4 ms, `day_night` ~0,4 ms. Sonda temporal borrada.
  Rama `feat/cesped-bioma-rata-suelo`. Sin F5 manual.

## 2026-12-18 — `opencode` — Efectos opcionales atados a la calidad gráfica (T-0190)

- Petición de Ruben: efectos de veneno, luciérnagas de noche, eléctricos y de jefes
  elementales sin casillas propias; todos a la vez con Calidad gráfica.
- `vfx_settings.gd`: fuera las 4 claves y setters. `fx.gd`: `_high_quality_fx()`
  (HIGH) para veneno, rayos y kits elementales. `fireflies.gd`: sólo en calidad alta.
- `settings_panel.gd/.tscn`: fuera las 4 filas; `game_settings.gd`: fuera sus textos.
  `tools/fireflies_shot.gd`: alterna calidad baja/alta. Docs (`ui`, `fx`, `enemies`)
  y vault al día. Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 — `opencode` — Césped animado oculto en calidad baja (T-0191)

- Petición de Ruben: que el césped animado también desaparezca con los gráficos en Bajo.
- `swaying_grass.gd`: `_process()` consulta `GameSettings.quality` y oculta el nodo en
  LOW; limpia `_bend` y sale antes de `queue_redraw()`. En Alta vuelve solo.
- `docs/fx.md` y vault al día. Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 — `buffy` — La cadena eléctrica daña por la línea (T-0192)

- Petición de Ruben: en la cadena del boss eléctrico, no solo los puntos, también la
  electricidad que los une debe hacer daño.
- `chain_nodes.gd`: `arc_half_width` 8 px; en `_hit_player()` un golpe extra de
  `damage` si los pies cruzan un segmento y ningún punto los alcanzó. Sin doble golpe.
- `electric_wizard.gd` y `docs/enemies.md` al día. Rama `feat/cadena-electrica-dana`.
  Sin F5.

## 2026-12-18 — `buffy` — La nube de tormenta cubre todo el ancho y tapa lo de encima (T-0194)

- Petición de Ruben: que la nube cubra absolutamente todo en horizontal y que arriba
  de ella no se vea nada.
- `electric_wizard.gd`: medio ancho de la nube = medio ancho de sala + 700 px.
- `spritefusion_lightning.gd`: `_draw_storm_backing()`, masa `CLOUD_BACK` opaca detrás
  y por encima de los puffs en `Mode.CLOUD`.
- `docs/fx.md`, `docs/enemies.md` y vault al día. Rama `feat/nube-todo-ancho`.
  Sin F5.

## 2026-12-18 — `buffy` — El dash del mago eléctrico no hace daño (T-0195)

- Petición de Ruben: el dash del boss eléctrico es solo reposicionamiento; sin daño
  directo ni de contacto.
- `electric_wizard.gd`: fuera `dash_damage` y `_hit_player_with_dash()`; añade
  `is_harmless_contact()` con `_dash_active`. `enemy_base.gd` + `player.gd`: el
  contacto genérico salta cuerpos inofensivos ahora mismo.
- Docs (`enemies`, `fx`, `player`) y vault al día. Rama `feat/dash-sin-dano`.
  Sin F5.

## 2026-12-18 — `buffy` — Rayos más difíciles y cadena de cargas (T-0197)

- Petición de Ruben: los 3 rayos son demasiado fáciles de esquivar (guardar posición
  bastante más posterior) y cada rayo debe dejar una carga que se conecte en cadena
  cuando acaben los rayos.
- `electric_wizard.gd`: `strike_telegraph` 0.35 s (ambas fases), primer aro retrasado
  para mantener 1.0/1.5/2.0 s; `_on_strike_struck()` añade carga y conecta al tercer rayo.
- `chain_nodes.gd`: modo live `setup_live/add_charge/connect_chain`; sin arcos hasta
  conectar, luego aviso y descarga normales. T-0195/T-0196 ya estaban cogidos en otra
  rama, por eso este es T-0197.
- Docs (`enemies`, `fx`) y vault al día. Rama `feat/rayos-cadena`. Sin F5.

## 2026-12-18 — `buffy` — Las nubes vuelven a verse (T-0198)

- Ruben: ya no hay nubes. Causa: `_draw_storm_backing()` de T-0194 usaba `CLOUD_BACK`,
  el mismo tono que el cuerpo de las capas 0 y 1 de puffs; sobre fondo oscuro los puffs
  se fundían con el fondo.
- `spritefusion_lightning.gd`: nuevo `CLOUD_DEEP` (0.008, 0.006, 0.02) en el fondo.
- Docs (`fx`) y vault al día. Rama `fix/nubes-visibles`. Sin F5.

## 2026-12-18 — `buffy` — Rama de fusión para pruebas de Ruben

- Nueva rama `fusion/test-ruben` (sin tocar `main`) que une `fix/boss-hielo-ajustes`,
  `feat/dia-hud` y `fix/nubes-visibles`; conflictos resueltos a favor de los cambios
  nuevos de hielo en `docs/enemies.md`, y con ambos lados en `docs/fx.md` y vault.
- Acuerdo: cada agente sigue desarrollando en su rama y, cuando un cambio esté
  acabado, lo mergea en `fusion/test-ruben` (nunca commit directo a `main`).

## 2026-12-18 · `buffy` · Objeto exclusivo del boss eléctrico: Storm Capacitor (T-0199)

- Nueva pasiva `StormChargePassive` + `StormCharge` + `StormChargeBolt` y recurso
  `resources/condensador_tormenta.tres`: cargas especiales que se pegan al enemigo
  golpeado, buscan al enemigo sin carga más cercano a 12 m, disparan un proyectil a
  30 m/s (50 % del ataque) que deja otra carga y forman una cadena al nacer cerca de
  otras cargas (20 % del ataque una vez, el doble con carga). Medidas en metros (16 px).
- Calidad nueva `Boss` en `Items.quality` con color cian en inventario y tooltip;
  `electric_wizard.tscn` suelta Storm Capacitor al 100 %; debug KP2; textos EN/ES.
- Docs (`passives`, `items`, `enemies`, `loot`, `ui`) y vault al día. Rama
  `feat/objeto-boss-electricidad` (commit `aee8059`) mergeada en `fusion/test-ruben`
  (conflictos de docs/vault resueltos conservando ambos lados). Sin F5.
## 2026-12-18 — `buffy` — Nubes pasando de fondo en la arena del boss (T-0200)

- Petición de Ruben: en las bossfights (cima del castillo) que se vean nubes pasar de
  fondo, sin las montañas, para dar sensación de subida rápida.
- `scripts/structures/castle/arena_clouds.gd`: `ArenaClouds` dibuja `cloud.png` en 3
  filas con deriva izquierda (24/42/64 px/s) sobre `ArenaSky`, z = -5, bajo `Back`.
- `dungeon_generator.gd`: `_update_arena_sky()` crea y configura el nodo. Docs
  (`dungeon`) y vault al día. Rama `feat/nubes-fondo-arena`, mergeada en
  `fusion/test-ruben`. Sin F5.

## 2026-12-18 · `opencode` · Parry con impacto direccional, aviso y bloqueo (T-0201)

- Petición de Ruben: el FX del parry es soso; investigación exhaustiva y plan completo +
  hitstop de 2 frames. El id T-0199 ya estaba cogido en `fusion/test-ruben` (Storm
  Capacitor), así que el ticket es **T-0201**.
- Implementado: `SpriteFusionParry` direccional, `ParryCue` (ventana de 0.2 s y bloqueo
  normal), `fx.parry/parry_ready/block`, reacción del jugador (destello dorado y
  retroceso de 2-3 px) y aviso cian del guerrero apuntado al jugador.
- Revisado con `tools/parry_shot.gd` (capturas 1×/2×/cian/ventana/bloqueo y comprobación
  de la ruta real de guardia). Contratos intactos: daño, 0.2 s de ventana, 0.3 s de
  cooldown, 30 de estamina y señal `parried`. Sin F5.
- Rama `feat/parry-vfx` (commit `7a647ae`) mergeada en `fusion/test-ruben`; conflictos de
  docs/vault resueltos conservando ambos lados y `resources/teleport.tres` conserva el
  teleport de 500 m de la rama de fusión.

## 2026-12-18 — `buffy` — El checkout principal se queda fijo en `fusion/test-ruben`

- Petición de Ruben: en su carpeta del proyecto siempre la rama de integración
  (`fusion/test-ruben`) para poder testear; los agentes desarrollan aparte y mergean.
- Regla escrita en `AGENTS.md` y `vault/README.md`: los agentes trabajan en worktrees
  enlazados (`.worktree-<slug>/`, añadido a `.gitignore`) y nunca cambian la rama ni
  dejan cambios en la carpeta principal; lo acabado se mergea en `fusion/test-ruben`.
- `vault/estado.md` actualizado con la norma. Sin F5.

## 2026-12-18 · `opencode` · Fix parser de StormChargePassive (T-0199)

- Error reportado: `Function "get_tree()" not found in base self` en
  `StormChargePassive.gd`. La pasiva extiende `Collectable` → `Items` → `Resource`, donde
  `get_tree()` no existe.
- Añadido `_scene_tree()` desde `_player.get_tree()` y usado en `_find_target()`,
  `_world_parent()` y `_vfx_enabled()`, con salida segura si `_player` no es válido.
- Rama `fix/storm-passive-parser` en worktree enlazado `.worktree-fix-storm-parser`,
  mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 · `buffy` · Objeto exclusivo del boss de veneno: Venom Bloom (T-0202)

- Pasiva `Boss` del Wizard of the Rot (`resources/venom_bloom.tres`, drop 100 %):
  la estocada que daña a un enemigo lanza una vez por estocada un abanico de veneno
  de 11,25 m y ±65° (11 partículas); los enemigos del cono reciben 4 dps / 4 s, sin
  daño directo. Medidas en metros.
- `VenomBloomPassive.gd`, `PoisonFan` en `scripts/fx/poison_fan.gd`, gancho
  `on_player_melee_hit` en `PassiveItems`/`PlayerPassives` + `player.gd`, drop en
  `poison_wizard.tscn`, debug KP2 y textos EN/ES.
- Docs y vault al día; sin F5.

## 2026-12-18 — `buffy` — Lluvia siempre en el cementerio (T-0203)

- Petición de Ruben: que en el cementerio llueva siempre con la receta `rain` de Sprite
  Fusion (https://www.spritefusion.com/pixel-art-vfx/rain). T-0202 ya estaba cogido por
  Venom Bloom, así que el ticket es **T-0203**.
- `assets/vfx/spritefusion/rain.ts` (MIT) guardada y portada a
  `scripts/world/spritefusion_rain.gd` (`SpriteFusionRain`): gotas inclinadas en tres
  profundidades, coronas/anillos en el suelo, gotitas y niebla baja, en world space y
  siguiendo `ground_y_at()` por tile.
- `Biome.rain_density` nuevo (cementerio 1.0, resto 0), mezclado en la transición en
  `WorldBiomes.rain_density_at_world_x()` y `WorldGenerator.rain_density_at_world_x()`.
- `BiomeParticles` crea el quinto emisor `rain`; se oculta con el clima en el castillo y
  la calidad Baja reduce gotas y niebla sin apagarlo.
- Docs (`fx`, `biomes`, `world`), README de recetas y vault al día. Rama
  `feat/lluvia-cementerio`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 · `buffy` · Ajustes del boss de hielo y arena nevada (T-0204)

- Orbe de hielo: uno solo por ataque (`burst_count = 1` forzado en `_shoot_burst()` y en
  `ice_wizard.tscn`) y mucho más lento (140 → 60 px/s; `frost_orb.gd` dura 6 s).
- Nova de hielo: carga de 0.8 → 1.8 s (`nova_charge` / `charge_time`).
- Cristal: fuera el círculo de aviso; `TelegraphSparkles` (30 estrellas de hielo) marca
  la zona durante 1.1 s, se apaga al erupcionar o con parry y respeta Calidad gráfica.
- Arena del boss de hielo: `ArenaSnow` (manta de nieve en suelo, masas laterales y
  almenas de puertas) y nevada fuerte en `_spawn_arena_atmosphere()` (170 copos).
- Docs (`enemies`, `fx`, `dungeon`) y vault al día; sin F5.

## 2026-12-18 — `buffy` — Cierre del ajuste de parry de opencode (T-0201)

- Se continúa el trabajo exportado de opencode en `fix/parry-fx-fit`: el efecto de parry
  estaba demasiado subido y grande respecto al sprite del jugador.
- `SpriteFusionParry.size` 1.0 → 0.7 (rango 0.4–2.0) y `fx.parry()` lo fija en 0.7.
- `player.gd`: `PARRY_FX_OFFSET = (0, 2)` para parry, bloqueo y aviso de ventana (antes
  -26 px, por encima del sprite); `PARRY!` pasa a -26 px desde el ancla para quedar sobre
  la cabeza. `tools/parry_shot.gd` alineado con el nuevo ancla.
- Capturas de opencode con `tools/parry_shot.gd` (1×/2×, cian, ventana, bloqueo y ruta
  real) revisadas. Docs (`fx`, `player`), ticket T-0201, changelog y estado al día. Rama
  `fix/parry-fx-fit`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 — `buffy` — `fusion/test-ruben` a `main`

- Petición de Ruben: traer primero `origin/main` (PR #19, movimiento y agarres) a
  `fusion/test-ruben` y después fusionar todo en `main`.
- Conflictos en `scripts/player.gd` y `scripts/fx.gd` resueltos conservando ambos lados:
  `_apply_damage` con `attacker_position` y bloqueo por agarre; `fx.parry()` direccional
  con `text` opcional y hitstop del jugador. `enemy_grab.gd` adapta su llamada a `parry`.
- Merge en `main` publicado. Sin F5.

## 2026-12-18 · `buffy` · Dificultad lineal con topes (T-0205)

- Elegidas por Ruben: cantidad de enemigos "Suave" (desde ×0.5, +0.05/trozo, tope ×2.0
  en el trozo 31) y stats "A" (distancia `1+0.02/km` máx ×2.0; días `1+0.06/día` máx
  ×1.40; noche ×1.15; tope total ×2.5).
- `EnemyBase.difficulty_for()` lineal con topes; `WorldSpawns.enemy_count_multiplier()`
  solo rampa lineal (fuera `1.06^km`); exports y `world_spawner.gd` al día; probe
  `progression_probe.gd` actualizado; docs (`enemies`, `world`) y vault.
- Sin F5.

## 2026-12-18 · `buffy` · Selector de objetos debug en KP . (T-0206)

- Petición de Ruben: que `KP .` abra un inventario para coger los objetos que quiera en
  vez de uno aleatorio.
- Nuevo `DebugItemPicker` (`scenes/inventory/debug_item_picker.gd`) con todos los objetos
  de `resources/` en rejilla, pausa, clic para dar y Esc/`KP .` para cerrar.
- `DebugTools` abre el selector con `KP .`; `Ctrl+.` sigue saltando al castillo.
  `Inventory.debug_give_item()` sustituye a `_give_debug_item()` y se borran las claves
  aleatorias `KP 1` / `KP 2`.
- Docs (`items`, `player`, `ui`, `passives`, `README`), ticket T-0206, changelog y estado.
  Rama `feat/debug-item-picker`, sin F5.

## 2026-12-18 · `buffy` · Ajustes de Venom Bloom y Storm Capacitor (T-0207)

- Petición de Ruben: Venom Bloom se activa siempre (no al golpear) con 20 % menos de
  área; Storm Capacitor lanza proyectiles cada segundo sin apuntar a enemigos con carga,
  y la cadena aparece cada segundo (prácticamente permanente).
- `VenomBloomPassive`: abanico en `on_player_attack_started()` (toda estocada, acierte o
  falle), alcance 11,25 → 9 m; fuera `_fan_used` y `on_player_melee_hit()`.
- `StormChargePassive`: `fire_interval_seconds` 1.0; `chain_interval_seconds` 1.0 con
  `_trigger_chains()` por grupos conexos; `_is_target_reserved()` con `bolt.target` para
  no repetir objetivo en vuelo; impacto sin renovar carga si el objetivo ya la tiene.
- Recursos, `game_settings.gd` EN/ES, docs (`passives`, `items`, `enemies`, `fx`) y vault.
- Sin F5.

## 2026-12-18 · `buffy` · QTE de agarre raro (T-0208)

- Petición de Ruben: que los enemigos activen el QTE de agarre solo de vez en cuando
  (10-20 %).
- `orc.gd` 0.35 → 0.15; `skeleton.gd`, `slime.gd`, `viking.gd` 0.3 → 0.15.
- Flujo de `EnemyGrab`, enfriamiento de 8 s y bloqueo inicial de 3.2 s sin cambios.
  `docs/enemies.md`, ticket T-0208, changelog y estado. Rama `feat/qte-raro`, sin F5.

## 2026-12-18 · `buffy` · FX de veneno de Venom Bloom según Sprite Fusion (T-0209)

- Petición de Ruben: los FX de veneno son solo burbujas; acercarlos al de la página de
  Sprite Fusion (sobre todo Venom Bloom) y quitar el marcador que indica adónde va el veneno.
- Analizada la página y la receta MIT `assets/vfx/spritefusion/poison.ts`: gas tóxico
  como humo (puffs en capas con ruido, crecimiento y oscurecimiento), burbujas con aro,
  brillo y pop, gotas con gravedad, motas; 8 tonos y Bayer.
- `PoisonFan` reescrito como canvas RGBA8 con esos elementos; fuera cuña, arco y
  `PoisonBubbleTexture`. Sigue con 9 m, ±65°, 11 burbujas, 4 dps / 4 s y toggles de VFX.
- Docs (`fx`, `passives`), vault (`items/venom_bloom`, ticket T-0209, changelog, estado).
- Sin F5.

## 2026-12-24 - `opencode` - Pantalla de muerte: salir al título (T-0211)

- Petición de Ruben: el botón de salir al morir debe volver al título, no cerrar el juego.
- `scripts/ui/death_screen.gd`: fuera el botón y handler de salir del juego; queda
  `_back_to_menu()` (despausa y carga `scenes/main_menu.tscn`).
- `scenes/ui/death_screen.tscn` y `scripts/game_settings.gd`: único botón
  `Exit to title` / «Salir al título»; fuera la clave `death.quit`.
- Docs (`ui`), vault (ticket T-0211 en resueltos, changelog, estado). Rama
  `fix/muerte-salir-titulo`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-24 - `opencode` - Storm Capacitor: carga liberada sin error (T-0212)

- Error reportado: `StormChargePassive.on_update: Trying to assign invalid previously
  freed instance` en `StormChargePassive.gd:91`.
- Causa: `_charges` conserva una `StormCharge` ya liberada si su enemigo desaparece sin
  `died`; las lecturas tipadas `var charge: StormCharge = _charges.get(...)` fallaban
  antes de `is_instance_valid`.
- `scripts/collectables/StormChargePassive.gd`: lecturas de `_charges` sin tipar en
  `on_update`, `_apply_charge`, `_remove_charge` y `_has_charge`.
- Docs (`passives`), vault (ticket T-0212, changelog, estado). Rama
  `fix/storm-charge-freed`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-24 - `opencode` - Parry un poco por delante del personaje (T-0213)

- Petición de Ruben: el FX de parry aparecía demasiado a la derecha; compararlo con
  capturas propias y dejarlo un poco por delante del personaje.
- `scripts/player.gd`: `PARRY_FX_OFFSET` `(0, 2)` → `(-5, 2)` y nuevo
  `_parry_fx_position()` que espeja la X con `_facing_right`; parry, bloqueo y aviso de
  ventana de guardia lo usan.
- `tools/parry_shot.gd`: ancla real y capturas en la caché del sistema
  (`godotsintesi_parry/`), válido en Windows y Linux.
- Capturas 1×/2×, derecha e izquierda y comprobación de guardia revisadas (parry
  100 → 100; bloqueo 100 → 100, estamina 100 → 60). Docs (`fx`), ticket T-0213,
  changelog y estado. Rama `fix/parry-posicion`, mergeada en `fusion/test-ruben`.
  Sin F5 manual.

## 2026-12-24 - `opencode` - Parry al frente de la pose de guardia y controles remapeables (T-0214)

- Petición de Ruben: el FX de parry seguía demasiado a la izquierda con `(-5, 2)`;
  compararlo con la animación de parry y permitir cambiar los controles de atacar y
  defenderse en Ajustes.
- `scripts/player.gd`: `PARRY_FX_OFFSET` a `(4, 2)`, alineado con el frente del escudo de
  la animación `defend`; ataque y defensa leen las acciones `attack` y `guard`.
- `project.godot`: acciones `attack` (clic izquierdo) y `guard` (clic derecho y E).
- `scripts/game_settings.gd`: `attack` y `guard` en `ACTION_SLOTS` y remapeo de botones de
  ratón con códigos negativos (-1/-2/-3), textos EN/ES.
- `scripts/ui/settings_panel.gd`: captura de teclas o botones de ratón en `_input`, Esc
  cancela. `tools/parry_shot.gd`: pose `defend` y ancla real.
- Verificado con capturas propias contra `Defend.png`, panel con 11 filas y remapeo en
  memoria; docs (`fx`, `player`, `ui`), ticket T-0214, changelog y estado. Rama
  `fix/parry-controls`, mergeada en `fusion/test-ruben`. Sin F5 manual.


- **2026-12-27 � opencode**: reclamo T-0215 (SFX y ambientes CC0) en rama/worktree eat/audio-sfx. Ficheros: scripts/audio/sfx.gd, scripts/audio/ambience.gd, scripts/fx.gd, scripts/player.gd, scripts/enemies/**, scripts/game.gd, scripts/ui/**, scripts/world/dungeon_layer.gd, scenes/inventory/inventory_screen.gd, scripts/collectables/consumable.gd, ssets/audio/sfx/**, docs/sfx.md, docs/audio.md, AGENTS.md, project.godot.

## 2027-01-01 · `buffy` · Apertura de tickets T-0216…T-0219

- Petición de Ruben: abrir tickets para (1) boss de vacío (fantasmas en vez de caballeros, arreglar el agujero negro de Sprite Fusion y añadir el rayo `holy-light` recolorido), (2) arreglar y acabar el boss de fuego, (3) rendimiento de FX y juego con prueba de fuego (todos los objetos, inmortal, teletransporte lejano y muchos enemigos) y (4) botón de ayuda/guía en el menú principal.
- Creados `vault/tickets/pendientes/T-0216-boss-vacio-fantasmas-agujero-negro-holy-light.md`, `T-0217-boss-fuego-arreglar-y-acabar.md`, `T-0218-rendimiento-fx-prueba-de-fuego.md` y `T-0219-menu-principal-boton-ayuda-guia.md`.
- Actualizados `vault/roadmap.md` y `vault/estado.md`; sin cambios de código ni de docs de sistemas.
- Rama `docs/tickets-boss-fx-perf-help`, worktree `.worktree-tickets`, mergeada en `fusion/test-ruben`.
