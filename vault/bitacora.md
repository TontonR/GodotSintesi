# BitÃ¡cora â€” sesiones y acuerdos

_Append-only. Se aÃ±ade al final, con fecha, firma y quÃ© se tocÃ³._

Formato de entrada:

```
## AAAA-MM-DD Â· `<firma>` Â· <tÃ­tulo corto>
- QuÃ© se ha hecho / quÃ© se va a hacer.
- Ficheros o tickets afectados.
- Acuerdos, dudas o bloqueos.
```

---

## 2026-11-03 Â· `buffy` Â· Montaje del vault

- Creada la infraestructura `vault/` (contrato, estado, roadmap, changelog, bitÃ¡cora, tickets).
- TraÃ­do al vault el trabajo del compaÃ±ero desde `origin/feat/enemigos-demon-toad-werewolf` (`685bc30`, 2026-10-27): demonio volador, sapo mutante y lobo, con su `player.gd` (knockback/knockup) y `world_generator.gd` (zonas).
- **No se ha mergeado ni modificado cÃ³digo**: su rama sale de `58c4a0f`, antes del mundo por chunks y de los arreglos de cÃ¡mara/escala. La integraciÃ³n queda como T-0001 con plan de port.
- Abiertos T-0001â€¦T-0008 y registrados los cierres recientes en T-0009â€¦T-0013.
- AÃ±adido el vault al Ã­ndice de `AGENTS.md` para que ambos agentes lo vean al arrancar.
- Pendiente de confirmar por `opencode-jorge`: quÃ© estÃ¡ tocando ahora y si su rama es la definitiva de los tres enemigos.

## 2026-11-03 Â· `buffy` Â· Ciclo dÃ­a/noche (T-0014)

- Nuevo `scripts/world/day_night.gd` (`DayNightCycle`) y nodo `day_night` en `scenes/game.tscn`: dÃ­a 300 s, noche 180 s, fundido de 12 s.
- La noche solo cambia el color del cielo vÃ­a `RenderingServer.set_default_clear_color`; **no** se oscurece el juego.
- Afectados: `scenes/game.tscn`, `docs/world.md`. Ticket T-0014, cerrado el mismo dÃ­a. Sin commit.

## 2026-11-03 Â· `buffy` Â· Debug de velocidad y viaje rÃ¡pido (T-0015)

- Nuevo `scripts/debug_tools.gd` (`DebugTools`, nodo `debug_tools` en `game.tscn`): KP7/KP8/KP9 = x1/x2/x4 (`Engine.time_scale`), KP4/KP6 = viaje de 64 tiles con 10 de subida.
- `player.debug_teleport()` nuevo: corta inercia, limpia desfase de escalÃ³n y reinicia la cÃ¡mara.
- Los Ã­tems de prueba KP0-KP3 siguen en `scenes/inventory/inventory.gd`, sin tocar.
- Afectados: `scenes/game.tscn`, `scripts/player.gd`, `README.md`, `docs/player.md`. Ticket T-0015. Sin commit.

## 2026-11-03 Â· `buffy` Â· Noche con estrellas, montaÃ±as oscuras y velo (T-0016)

- `day_night.gd`: `_night_factor_at()` da el 0Ã¢â€ â€™1 de la noche con el mismo fundido de 12 s que el cielo; de ese factor cuelgan los tres efectos.
- Estrellas: `StarField` interno en `CanvasLayer` `layer = -1` (detrÃ¡s del parallax), 110 puntos de 2 px con semilla fija.
- MontaÃ±as: `modulate` de `../mountains` de blanco a `Color(0.33, 0.36, 0.52)`.
- Velo: `ColorRect` negro al 10% en `layer = 11`, encima del HUD, con `mouse_filter = IGNORE`.
- Sigue sin `CanvasModulate`: tiles y sprites no se oscurecen.
- Afectados: `docs/world.md`. Ticket T-0016. Sin commit.

## 2026-11-03 Â· `buffy` Â· Velocidades de debug x5 y x20 (T-0015)

- Ajuste del debug de T-0015: `SPEEDS` pasa a `[1.0, 5.0, 20.0]` y las etiquetas a `x1/x5/x20`; KP7/KP8/KP9 igual.
- Afectados: `scripts/debug_tools.gd`, `README.md`, `docs/player.md`. Ticket T-0015. Sin commit.

## 2026-11-03 Â· `buffy` Â· Pasivas de ogro y lobo (T-0017)

- Jorge pasÃ³ la tabla de 9 pasivas (5 de ogro, 4 de lobo) con efecto, enemigo y calidad; queda copiada en el ticket T-0017.
- Cuatro scripts nuevos: `StatBonusPassive`, `CoinDropBonusPassive`, `LowHealthAttackPassive`, `NightBonusPassive`; un `.tres` por objeto.
- `player.gd`: `add_max_health`, `add_max_stamina`, `add_attack_bonus`, `add_speed_bonus`. `day_night.gd`: `is_night()`. `Items`: campo `quality`. `EnemyBase._drop_loot()`: bonus de moneda de las pasivas.
- Iconos provisionales buscados en `assets/19+ icons` y `assets/coins` (la tabla no traÃ­a rutas). Los 9 aÃ±adidos a `_DEBUG_PASSIVES` (KP2). Drops por enemigo pendientes.
- Afectados: `docs/items.md`. Ticket T-0017 (en curso). Sin commit.

## 2026-11-03 Â· `buffy` Â· Errores de parse al abrir el proyecto (T-0017)

- `day_night.gd`: una ediciÃ³n previa habÃ­a comido dos saltos de lÃ­nea, asÃ­ que `func _night_factor_at` y `func _apply_state` quedaron pegados a la lÃ­nea anterior (el primero dentro de un `##`, de ahÃ­ el `cycle` duplicado). Rehechas las dos lÃ­neas.
- `_apply_state`: el local `is_night` pasa a `show_night` para no tapar el mÃ©todo pÃºblico `is_night()`.
- `NightBonusPassive._refresh()`: `bool(_night.call("is_night"))` con `is_instance_valid`, en vez de encadenar `and` sobre Variant.
- `scenes/enemies/ghost_projectile.tscn`: fuera el `uid` del PNG del proyectil (apuntaba a uno viejo); se resuelve por ruta de texto. Cero UIDs desajustados en el resto de escenas.
- El aviso de `NaN` en `JSON.stringify()` no sale de cÃ³digo del proyecto (no hay ninguna llamada); es del editor.

## 2026-11-03 Â· `buffy` Â· MenÃº principal y caÃ­da inicial (T-0018)

- Juego renombrado a **OffBeaten Path** (`config/name`) y `run/main_scene` pasa a `scenes/main_menu.tscn`.
- MenÃº: mismo parallax que la partida (nubes con autoscroll, montaÃ±as, dos capas de pinos) + tÃ­tulo 44 px y botÃ³n Jugar; fundido a negro antes de `change_scene_to_file`.
- `scripts/world/fall_intro.gd`: al entrar en la partida sube al jugador 2800 px, lo deja caer a 700 px/s sin control, aparca la cÃ¡mara (entra por arriba), la engancha a los 340 px y devuelve el control al aterrizar. Negro inicial que se funde en 1.2 s.
- `player.gd` gana `control_enabled`, `camera_follow_enabled` y `fall_speed_cap` (por defecto = comportamiento normal). `WorldGenerator.is_ready_at(x)` evita aterrizar sin mundo cargado.
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `scenes/game.tscn`, `scripts/player.gd`, `scripts/world_generator.gd`, `project.godot`, `README.md`, `docs/ui.md`, `docs/player.md`, `docs/world.md`. Ticket T-0018. Sin commit.

## 2026-11-03 Â· `buffy` Â· Enemigos del compaÃ±ero y loot por enemigo (T-0019)

- TraÃ­dos con `git checkout` (sin merge): demonio, sapo mutante, lobo, slime, esqueleto y arquero (9 scripts, 9 escenas, 3 `SpriteFrames`, 18 assets) y 11 objetos del compaÃ±ero con sus 10 scripts + `player_projectile`.
- API nueva para que esos scripts funcionen: `take_damage_from` con knockback/knockup/bloqueo, `is_guarding()`, `multiply_move_speed()`, hooks `on_player_attack_started` / `on_player_blocked` / `on_enemy_killed` / `on_player_take_damage(amount, attacker)`, `EnemyBase.apply_slow()` y `WorldGenerator.add_to_group("world_generator")`.
- Loot: `loot_preset` en la escena (`Ogro`, `Lobo`, `Rana`, `Slime`) + `PRESET_POOLS` en `EnemyBase`; los `Raro` pesan 0.35. El arquero se queda con el pool genÃ©rico porque su tabla venÃ­a vacÃ­a.
- 8 objetos nuevos: saliva, lengua, burbuja y tÃºberculos (rana); moco, pociÃ³n de mocos, moco compacto y corazÃ³n mucosil (slime), con `MocoEmitter` de partÃ­culas generadas por cÃ³digo y nube de veneno dibujada por cÃ³digo.
- SecciÃ³n nueva `vault/pasivas/`: `README.md` + `ogro.md`, `lobo.md`, `rana.md`, `arquero.md` y `slime.md`.
- Afectados: `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `scripts/world_generator.gd`, `scripts/collectables/*`, `resources/*.tres`, `scenes/inventory/inventory.gd`, `docs/items.md`, `docs/enemies.md`. Sin commit.

## 2026-11-03 Â· `buffy` Â· Seis arreglos de la primera prueba (T-0018/T-0019)

- MenÃº: `MountainBase`, `ColorRect` hijo de `mountains` con el color base de `mountain2.png` (`#2D5052`), para tapar el cielo por debajo de la cordillera.
- Fuera el negro de transiciÃ³n: borrados el `CanvasLayer` `Fade` del menÃº y el `ColorRect` de `FallIntro`; Jugar hace `change_scene_to_file` directo.
- CaÃ­da: 2800 â†’ 2200 px de altura y 700 â†’ 300 px/s (~7 s), cÃ¡mara enganchando a los 200 px.
- Enemigos del compaÃ±ero al doble: `scale = Vector2(2, 2)` en la raÃ­z de demon, mutant_toad, werewolf, slime, skeleton y archer.
- Objetos enormes: los iconos eran de 380Ã—380; recortados los 15 usados a 16Ã—16 en `assets/items/iconos/` y los 16 `.tres` reapuntados (tambiÃ©n los 9 de T-0017).
- Spawn: `enemy_safe_gap_tiles` 20 y el chunk 0 ya genera enemigos a partir de `safe_start_tiles + 20` (antes el chunk entero era zona segura).
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/world/fall_intro.gd`, `scripts/world_generator.gd`, `scenes/enemies/*.tscn`, `resources/*.tres`, `docs/ui.md`, `docs/world.md`, `docs/items.md`, `docs/enemies.md`. Sin commit.

## 2026-11-03 Â· `buffy` Â· Arranque, drops raros y dificultad (T-0020)

- CaÃ­da: el "bugeo" era la cÃ¡mara. `_park_camera()` movÃ­a la `Camera2D`, pero es **hija del jugador**: el parqueo viajaba con Ã©l (el jugador se quedaba clavado cerca del borde superior) y al activar `camera_follow_enabled` a los 200 px la vista saltaba ~270 px, que es lo que se veÃ­a como tirÃ³n. Fuera parqueo, fuera `follow_after_px`: la cÃ¡mara sigue desde el primer frame. Altura 2200 â†’ 520 px (~1,7 s) porque eran 7 s de cielo vacÃ­o; `max_seconds` 6 s evita dejar el control bloqueado.
- Drops: `coin_drop_chance` 45 % (1 moneda), `item_drop_chance` 30 %, `rare_loot_weight` 0.25 y `coins_per_chunk` 2. `loot_table` se construye entera en `_build_loot_table()` (moneda + pool del preset si lo hay).
- Objetos originales: `DROP_ITEMS` eliminado (era lo Ãºnico que los usaba en el loot), fuera del debug de `inventory.gd` y borrados los nodos `drop_pocion_cura`/`drop_pocion_stamina` de `game.tscn` con sus `ext_resource`. Los `.tres` siguen en `resources/`, sin referencias.
- Dificultad: `health_multiplier` 1.35 y `attack_multiplier` 1.25 en `EnemyBase._ready()`, despuÃ©s de que los hijos y las escenas hayan fijado sus stats. Cubre tambiÃ©n proyectiles porque usan `base_attack`.
- Densidad: base `[3, 2, 2, 1, 1, 1, 1, 1]` Ã— `_enemy_count_multiplier()` (chunks 0â€“1 al 50 %, +20 %/chunk, tope Ã—1.8). `floori` por tipo: 3 en los primeros, hasta 16 en los maduros.
- Slime a Ã—1.2 (el resto de los nuevos sigue a Ã—2).
- Bug encontrado por el barrido de rutas: los 11 `.tres` del compaÃ±ero cargaban iconos de `res://assets/icons/`, que no existe en el repo; reapuntados a los recortes de 16Ã—16 de `assets/items/iconos/` (moneda_oro para `codicia`). Ahora `grep assets/icons` en `resources/` da 0.
- Afectados: `scripts/world/fall_intro.gd`, `scripts/world_generator.gd`, `scripts/enemies/enemy_base.gd`, `scenes/enemies/slime.tscn`, `scenes/game.tscn`, `scenes/inventory/inventory.gd`, `resources/*.tres`, `docs/world.md`, `docs/enemies.md`, `docs/items.md`.

## 2026-11-03 Â· `buffy` Â· Voladores fuera, reparto y banda bajo montaÃ±as (T-0021)

- Fantasma y demonio fuera de `enemy_scenes` (escenas y scripts intactos) y anotados en `WorldGenerator.DISABLED_ENEMY_SCENES` para que la vuelta sea copiar dos lÃ­neas. Recuento base a `[4, 2, 1, 2, 2, 2]`: 13 por chunk, 6 en los chunks 0â€“1 y 16 con el tope Ã—1.8.
- Reparto: `_generate_chunk` ya no tira un `randi_range(min_x, max_x)` por enemigo. Monta `spawn_scenes` (un tipo por enemigo), calcula `slot_width = (max_x - min_x + 1) / total` y coloca al enÃ©simo en el centro de su hueco Â±25 %. El RNG se sigue consumiendo una vez por enemigo (aunque estÃ© muerto), asÃ­ que la semilla da las mismas posiciones.
- `MountainBase` en `scenes/game.tscn` (hijo de `mountains`, local y 62â†’400, `mouse_filter` IGNORE) con `#283D43` (`Color(0.157, 0.239, 0.263)`), y el del menÃº cambia de `#2D5052` a ese mismo color: la banda es la misma en menÃº y partida y `day_night.gd` la oscurece con el resto del nodo `mountains`.
- Documentados T-0020 y T-0021 en `docs/` y en el vault, y commit de toda la tanda (dÃ­a/noche, menÃº, caÃ­da, 27 objetos, enemigos y ajustes de balance) sin push.
- Afectados: `scripts/world_generator.gd`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `docs/ui.md`, `docs/world.md`, `docs/enemies.md`, `vault/`.

## 2026-11-05 Â· `buffy` Â· KP5 inmortal, pasivas sin stack y caducidad de pickups (T-0022)

- Pedido por `humano-ruben`: KP5 alterna inmortalidad; pasivas que no se apilen ni se
  vuelvan a soltar una vez equipadas; pickups que parpadean a los 25 s vistos y se van
  a los 30 s, con borrado de seguridad a los 60 s desde el spawn; monedas excluidas.
- Afectados: `scripts/debug_tools.gd`, `scripts/player.gd`,
  `scripts/collectables/player_passive.gd`, `scripts/collectables/passive_items.gd`,
  `scripts/enemies/enemy_base.gd`, `item_pickup.gd`, `docs/items.md`, `docs/player.md`.
- Sin commit y sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente en el editor.

## 2026-11-05 Â· `buffy` Â· Biomas por bloque y mÃ¡s bosque rojo (T-0023)

- Pedido por `humano-ruben`: la transiciÃ³n de biomas pasa de chunks a bloques, con la
  transiciÃ³n tan ancha como un chunk; hay muy poco bosque rojo.
- `world_generator.gd`: bioma por bloque, ventana deslizante de 256 bloques para el
  color, bosques de fondo teÃ±idos al cambiar de bloque, `biome_frequency` 0.12 y
  `biome_transition_tiles` (0 = un chunk). Pesos 0.6/0.4 en los `.tres`.
- `chunk.gd`/`chunk.tscn`: el cÃ©sped ya no es un `TileMapLayer` teÃ±ido entero; se
  dibuja columna a columna con `GrassPaint`.
- Afectados: `scripts/world_generator.gd`, `scripts/world/chunk.gd`,
  `scenes/world/chunk.tscn`, `resources/world/biomes/pradera.tres`,
  `resources/world/biomes/bosque_rojo.tres`, `docs/world.md`.
- Sin commit y sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente en el editor.

## 2026-11-05 Â· `buffy` Â· Fondos tintables y terreno por bioma (T-0024)

- Pedido por `humano-ruben`: el bosque rojo se veÃ­a negro de fondo; regenerar pinos y
  montaÃ±a con solo la vegetaciÃ³n en gris claro y la punta de la montaÃ±a sin pintar; y
  que el bioma module el ruido Perlin (bosque rojo con alturas mÃ¡s marcadas).
- Assets: `pine1_gray.png`/`pine2_gray.png` regenerados y `mountain2_gray.png` nuevo
  (solo bosque teal, transparente en piedra/punta). Script de Python temporal, sin
  ficheros extra en el repo.
- `game.tscn`: pinos grises y `mountains/Sprite2DGreen`; `forest_tint_paths` incluye ese
  overlay. La piedra de la montaÃ±a sigue sin teÃ±irse por bioma.
- `world_generator.gd`/`biome.gd`: modificadores de amplitud y frecuencia por bioma
  (bosque rojo 1.7/1.25) mezclados en la ventana de 256 bloques, con alturas float64
  deterministas en las costuras.
- Afectados: `assets/map/background/`, `scenes/game.tscn`, `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/biomes/bosque_rojo.tres`, `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit de la tanda al cerrar.

## 2026-11-05 Â· `buffy` Â· Gris medio y verde original en la pradera (T-0025)

- `humano-ruben`: el gris claro de T-0024 fue un error; bajarlo y que el bosque
  normal (pradera) recupere el verde de antes.
- Assets regenerados con gris `100 + 0.35 Ã— max(R,G,B)` (~113â€“129).
- Nuevo `Biome.forest_color` (solo fondos): pradera `(0.233,0.388,0.388)` = verde
  original `(27,45,45)` sobre el gris 116; bosque rojo `(1,0.32,0.28)`.
- `_biome_tint_at_tile()` usa `forest_color`; el cÃ©sped sigue con `grass_color`.
- Afectados: `assets/map/background/*_gray.png`, `scripts/world/biome.gd`,
  `scripts/world_generator.gd`, `resources/world/biomes/*.tres`, `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 Â· `buffy` Â· Un tono por capa de fondo (T-0026)

- `humano-ruben`: los tres fondos salÃ­an del mismo color con T-0025; antes cada
  capa era mÃ¡s oscura que la siguiente. Que se diferencien en todos los colores.
- Gris calibrado por capa: pino cercano 92, pino lejano 116, montaÃ±a 172/211.
  Con `forest_color` de pradera devuelven los tonos originales de cada capa.
- Bosque rojo: mismos escalones, `(92,29,26)` < `(116,37,32)` < `(172,55,48)` <
  `(211,68,59)`.
- Sin cambios de cÃ³digo: solo assets y `docs/world.md`.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 Â· `buffy` Â· Nieve separada, bioma de nieve y ambiente (T-0027)

- `humano-ruben`: la punta de nieve salÃ­a teÃ±ida; separarla y ponerla encima,
  aÃ±adir bioma de nieve, suavizar el relieve rojo, aplanar un poco la pradera y
  meter hojas rojas / copos de nieve.
- Causa: `mountain2_gray.png` se regenerÃ³ con toda la montaÃ±a; el overlay estÃ¡
  en `forest_tint_paths` y teÃ±Ã­a piedra y nieve. Ahora solo el bosque.
- `mountain2_snow.png` + `Sprite2DSnow` encima; `Biome.rock_color` +
  `rock_tint_paths` para la piedra (gris solo en nieve).
- `nieve.tres`: cÃ©sped (0.93,0.96,1), bosque (0.82,0.88,0.96), 2 esqueletos +
  2 arqueros + 1 lobo, peso 0.2. Pesos 0.55/0.3/0.2.
- Terreno: rojo 1.35/1.1; pradera 0.95.
- `biome_particles.gd`: hojas (28) y copos (220) con texturas generadas en cÃ³digo.
- Sin ejecutar Godot (regla de `AGENTS.md`): F5 pendiente. Commit al cerrar.

## 2026-11-05 Â· `buffy` Â· FX de combate y feedback de HUD (T-0028)

- `humano-ruben`: aÃ±adir muchas mejoras de partÃ­culas y UX.
- `scripts/fx.gd` + nodo `fx` (grupo `fx`): chispas de golpe, estallido de
  muerte, polvo al saltar/aterrizar/correr, chispas de moneda/objeto/curaciÃ³n,
  nÃºmeros flotantes, sacudida de cÃ¡mara y flash rojo.
- HUD: pop del contador de monedas y latido de la barra bajo el 30 % de vida.
- Biome particles: fundido de 0,4 s al entrar/salir y viento lateral.
- Enganches en player, enemy_base, coin, item_pickup y biome_particles.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 Â· `buffy` Â· Polvo a los pies, sangre y moco (T-0029)

- `humano-ruben`: el polvo de correr/saltar salÃ­a del ombligo, el moco solo del
  centro y la muerte de los enemigos se quedaba corta.
- `scripts/player.gd`: `_feet_offset()` toma la mitad inferior de
  `CollisionShape2D` (16Ã—54 px) y las tres llamadas de polvo emiten a ras de
  suelo; `dust()` baja a gravedad 240 y radio 4.
- `scripts/collectables/moco_emitter.gd`: emisiÃ³n en caja de 14Ã—48 px que cubre
  la hitbox, en vez de esfera de radio 8 en el centro.
- `scripts/fx.gd`: `_burst()` acepta gravedad, radio, spread y alineaciÃ³n a la
  velocidad; `enemy_death()` lanza 4 capas de sangre (32+26+14+8 partÃ­culas,
  gota 2Ã—5 con estela) y `shake(1.4, 0.12)`.
- F5 pendiente; commit al cerrar.

## 2026-11-05 Â· `buffy` Â· Polvo del bioma, parry y fÃ­sica de pickups (T-0030)

- `humano-ruben`: el polvo no reflejaba el color del cÃ©sped, faltaban efectos al
  parrear y las monedas/objetos no tenÃ­an fÃ­sica visible.
- `scripts/fx.gd`: `dust()` consulta `WorldGenerator.biome_at_world_x()` y usa
  `grass_color.lightened(0.35)`; nuevo `parry()` con chispas blancas/doradas,
  `Â¡PARRY!`, `shake(1.2, 0.1)` y `damage_flash()` con color/alfa opcionales.
- `scripts/player.gd`: `parry_window` 0,18 s al levantar la guardia; el golpe
  frontal dentro de la ventana se para con `fx.parry()` y consume la ventana.
- `scripts/collectables/coin.gd`: gravedad 900, raycast al suelo con reintentos,
  rebote 0,4 y vaivÃ©n de 1 px. `world_generator`: `coin_spawn_height` 40 px.
- `item_pickup.gd`: `drop_hop` 150 px/s al aparecer.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 Â· `buffy` Â· Parry retocado y estadÃ­sticas (T-0031)

- `humano-ruben`: el parry iba raro, habÃ­a que cambiar su stamina y faltaban
  stats (velocidad de ataque, daÃ±o/prob. crÃ­tico, velocidad, suerte) que se
  vieran siempre a la izquierda sin molestar.
- `scripts/player.gd`: `parry_window` 0,2 s + `parry_cooldown` 0,3 s (no se
  rearma spameando), `parry_stamina_refund` 30 al acertar, `fx.parry_ready()`
  al abrir la ventana y `_apply_damage()` devuelve si el golpe llegÃ³ para no
  empujar nunca con la guardia puesta.
- Stats nuevas: `attack_speed` (escala la animaciÃ³n de ataque), `crit_chance`
  0,05, `crit_damage` 2.0 y `luck` 0, con mÃ©todos `add_*` y crÃ­tico base en
  `_deal_damage()`. `enemy_base.take_damage()` reenvÃ­a `critical` a
  `fx.enemy_hit()` y `_luck_drop_bonus()` mete la suerte en el loot.
- Panel `UILayer/StatsPanel`: `GridContainer` de 2 columnas en (5, 26), fuente 9,
  alpha 0,6, refresco por `_stats_dirty` (no cada frame).
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-05 Â· `buffy` Â· DaÃ±o en el panel y ambiente horizontal (T-0032)

- `humano-ruben`: faltaba la stat de daÃ±o, el panel chocaba con las monedas y
  las partÃ­culas de ambiente dejaban huecos al derivar de lado.
- `scripts/player.gd`: fila `DaÃ±o` (`hitbox_damage`) y panel movido a (5, 82),
  por debajo de la lÃ­nea de monedas (yâ‰ˆ63); 6 filas y refresco por `_stats_dirty`.
- `scripts/world/biome_particles.gd`: `emission_rect_extents.x` de `view.x Ã— 0,6`
  a `Ã— 1,2` y cantidad al doble (56 hojas, 440 copos) para mantener densidad.
- F5 pendiente (regla de `AGENTS.md`); commit al cerrar.

## 2026-11-06 Â· `buffy` Â· BÃ³veda de ideas

- Creado `vault/ideas.md` a partir de las notas de `humano-ruben`: personaje,
  enemigos, DOT/estados, objetos, tienda y biomas, con estado
  (`hecho`/`parcial`/`idea`/`por definir`) y las dudas abiertas agrupadas.
- 17 pasivas ya estÃ¡n implementadas y en `EnemyBase.PRESET_POOLS`; los biomas
  existentes son pradera, bosque rojo y nieve; no hay tienda ni sistema de efectos.
- Detectado que `DISABLED_ENEMY_SCENES` no se usa y los biomas aÃºn listan fantasma
  y demonio: conviene comprobarlo en F5.
- Registrado en el Ã­ndice de `vault/README.md` y enlazado desde `roadmap.md`.
  Sin cambios de cÃ³digo ni tickets nuevos.

## 2026-11-06 Â· `buffy` Â· Entrega 2

- Creado `vault/entrega-2.md` (catalÃ¡n, para Google Docs): resumen, cambios
  desde la entrega 1, explicaciÃ³n del cambio de herramientas (OpenCode â†’
  FreeBuff y Gemini Chat Ã¢â€ â€™ OpenCode) y funcionamiento del vault entre IAs.
- Recalca los tres prÃ³ximos objetivos (texturas de objetos, estructuras y
  boses, objetos y mecÃ¡nicas) y justifica la reestructuraciÃ³n como causa del
  menor progreso visible. Sin cambios de cÃ³digo.

## 2026-11-06 Â· `buffy` Â· Sacudida de cÃ¡mara y encuadre (T-0033)

- `humano-ruben`: tras el primer golpe la cÃ¡mara se centraba en el jugador y no
  volvÃ­a al encuadre del arranque.
- Causa: `scripts/fx.gd` escribÃ­a `camera.offset` para la sacudida y al acabar
  lo ponÃ­a a `Vector2.ZERO`, borrando el `(60, -70)` de `scenes/player.tscn`.
- `scripts/fx.gd`: `_camera_base_offset` se captura al iniciar la sacudida (solo
  si no hay otra activa) y se restaura al expirar; el temblor va sumado encima.
- `docs/fx.md` actualizado. F5 pendiente (regla de `AGENTS.md`).

## 2026-11-06 Â· `buffy` Â· Inventario al doble (T-0034)

- `humano-ruben`: la GUI del inventario quedÃ³ pequeÃ±a tras el gran cambio de
  tamaÃ±os; pide el doble solo en el inventario.
- Causa: el viewport pasÃ³ a 768Ã—432 (T-0010) y la pantalla conservÃ³ las medidas
  de 384Ã—216.
- `scenes/inventory/inventory_screen.tscn`: todo duplicado (ventana 744Ã—380,
  mÃ¡rgenes, radios, bordes, separaciones, paneles, retrato, preview y fuentes).
- `scenes/inventory/inventory_screen.gd`: huecos 40Ã—40, coleccionables 32Ã—32 y
  `expand_icon`; el HUD sigue a 18Ã—18.
- `docs/ui.md` actualizado. F5 pendiente.

## 2026-11-09 Â· `opencode-jorge` Â· Lobo menos agresivo (T-0035)

- PeticiÃ³n de Ruben: el lobo corre demasiado y no deja pelear.
- `scripts/enemies/werewolf.gd`: `charge_speed` 150, `charge_distance_scale` 0.4, `attack_recovery` 1.5 y recuperaciÃ³n quieto (sin persecuciÃ³n).
- F5 pendiente; ticket en `revision`.

## 2026-11-09 Â· `opencode-jorge` Â· Slime y lobo en el bosque (T-0036)

- PeticiÃ³n de Ruben: slime en el bosque y menos lobos.
- `resources/world/biomes/bosque_rojo.tres`: `enemy_counts` [1 lobo, 1 sapo, 1 demonio, 2 slimes].
- F5 pendiente; ticket en `revision`.

## 2026-11-09 Â· `opencode-jorge` Â· Loot por enemigo (T-0037)

- Ruben rechaza los presets compartidos: quiere tabla y probabilidad por objeto en cada enemigo.
- `LootEntry` nuevo y `item_drops` en `EnemyBase`; fuera `PRESET_POOLS`, `loot_preset`, `item_drop_chance` y `rare_loot_weight`.
- Cuatro escenas migradas (ogro, lobo, rana y slime). F5 pendiente; ticket en `revision`.

## 2026-11-09 Â· `opencode-jorge` Â· CorrecciÃ³n del loot (T-0037)

- Ruben aclara: una sola tirada para todos los coleccionables (probabilidades sumadas) y monedas siempre aparte, pudiendo soltar varias.
- `_drop_loot` separado en `_drop_coins` y `_drop_item`; elecciÃ³n del objeto ponderada por `drop_chance`.
- Docs y ticket actualizados. F5 pendiente.

## 2026-11-10 Â· `opencode-jorge` Â· Fuera skills (T-0038)

- Ruben quita las skills: el inventario queda con 3 consumibles y teclas 1/2/3.
- `Skills.gd` borrado; `SKILL_SLOTS`, `SkillsFlow` y `use_slot_4/5` fuera.
- `docs/items.md` pasa a catÃ¡logo completo (9 consumibles + 35 pasivas), todas en `falta textura`.
- F5 pendiente; ticket en `revision`.

## 2026-11-12 Â· `opencode-jorge` Â· Tope de pendiente en el terreno (T-0049)

- Reclamo T-0049 (peticiÃ³n de Ruben): paredes de 4 tiles en la seed 775344231 (tile 28227).
- `max_step_tiles` (1) en `world_generator.gd`: cada columna a Ã‚Â±1 fila de la anterior, cadena cacheada por chunk; la columna compartida se hereda del vecino para no romper la costura. Fuera `_terrain_at_tile()`.
- Verificado con script headless desechable (seed 775344231, 28k tiles): escalÃ³n mÃ¡ximo 1 y costuras exactas; `game.tscn` arranca sin errores.
- `docs/world.md` y `changelog.md` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-12 Â· `buffy` Â· Terreno redondeado en vez de escalera (T-0050)

- PeticiÃ³n de `humano-ruben`: el tope de Â±1 de T-0049 convirtiÃ³ las laderas en una escalera
  antinatural (diagonales de un escalÃ³n por columna, tramos de hasta 51 columnas). Que se
  vean redondeadas, con paredes de 2 tiles y de 3 muy de vez en cuando.
- `scripts/world_generator.gd`: fuera `clampi(h, prev Ã‚Â± max_step_tiles)`.
  `_build_shaped_heights()` + `_shaped_step()` sostienen la losa con
  `tread_hold_chance` (0.65, mitad a 2 tiles de desvÃ­o) y pegan pared de
  `max_step_tiles` (ahora 2), con 3 cuando sale `rare_step_chance` (0.06). La tirada es
  `_terrain_roll()` (hash de seed + columna), sin RNG que arrastrar entre chunks.
  `_clamped_*` renombrados a `_shaped_*`.
- Verificado con script headless desechable (seeds 12345 y 775344231, 28 200 tiles):
  mÃ¡ximo 3, 74â€“76 % de columnas planas, 14 % de 1 tile, 10â€“11 % de 2 y 0.2 % de 3;
  costuras exactas en 110 chunks y spawn plano. `game.tscn` arranca sin errores.
- `docs/world.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-12 Â· `buffy` Â· Elevaciones exageradas del bosque rojo (T-0051)

- `humano-ruben`: prefiere la generaciÃ³n anterior a la de T-0050 (demasiados suelos de 2
  tiles) y siguen saliendo elevaciones exageradas en algunos sitios.
- `scripts/world_generator.gd` revertido a T-0049 (`git checkout`): vuelve el tope de Ã‚Â±1,
  sin `_shaped_step()`. T-0050 queda `cerrado` como revertido.
- Causa de las zonas raras: no era el ruido ni las costuras, sino los modificadores del
  bosque rojo (`terrain_amplitude_multiplier` 1.35 y `terrain_frequency_multiplier` 1.1).
  Con el tope de Â±1 el suelo no puede seguir al ruido y fabrica rampas de un escalÃ³n por
  columna: 30â€“40 tiles de montaÃ±a y hasta 123 escalones seguidos.
- Medido en el generador real (40 000 tiles, seeds 12345/775344231/777): la frecuencia era
  la de las rampas (123 â†’ 21â€“22 al bajarla) y la amplitud la de las montaÃ±as (relieve
  37â€“39 â†’ 28â€“29). Con el bosque rojo en 0.95/1.0: peor ventana de 300 tiles 26 y tramos
  de 11â€“14 escalones.
- `bosque_rojo.tres` a 0.95/1.0 y `docs/world.md` actualizado con la regla "un bioma solo
  aplana". F5 pendiente; ticket en `revision`.

## 2026-11-12 Â· `buffy` Â· Barrera izquierda como montaÃ±a y debug de velocidad (T-0052, T-0053)

- `humano-ruben`: a la izquierda se veÃ­a el vacÃ­o; querÃ­a una gran montaÃ±a, escalable un
  poco al principio pero imposible de subir, para camuflar la barrera. Y el numpad
  cambia: KP7 mitad, KP9 doble sin lÃ­mite y KP8 reset.
- `scripts/world/chunk.gd`: `paint()` acepta `left_heights` y pinta columnas en X local
  negativo (el `TileMapLayer` no tiene lÃ­mites), con el tono de hierba de la columna 0.
- `scripts/world_generator.gd`: grupo `Left wall` (`left_wall_tiles` 56,
  `left_wall_climb_tiles` 2, `left_wall_step_rows` 4), `_left_wall_heights()` cacheado y
  solo en chunk 0. Empieza en `base_height`, sube 1 tile por columna dos veces y despuÃ©s
  4 filas por columna hasta `min_height`, donde se queda. Fuera de la cadena con tope.
- `_keep_player_inside_world()` pasa de parar en `TILE_SIZE` a parar en la Ãºltima columna
  pintada (`-880 px`).
- Medido con script headless sobre `game.tscn`: 56 columnas de -56 a -1, la de -1 en fila
  49, subida mÃ¡xima 4 filas, 10 tramos de 4, cresta plana en fila 5 desde -37; jugador
  forzado a -5000 px acaba en -880. 4 filas = 64 px > 41 px de salto.
- `scripts/debug_tools.gd`: fuera `SPEEDS`; `_speed` float con KP9 Ã—2, KP7 Ã—0.5 y KP8 a
  1.0, suelo `MIN_SPEED` 0.001; `game_speed` pasa a `start_speed`. Verificado enviando
  teclas al nodo: x1 Ã¢â€ â€™ x2 Ã¢â€ â€™ x4 Ã¢â€ â€™ x2 Ã¢â€ â€™ x1 Ã¢â€ â€™ x0.5 Ã¢â€ â€™ x0.25 y etiqueta `x0.25`.
- `docs/world.md`, `docs/player.md`, `README.md`, `changelog.md` y `estado.md`
  actualizados. F5 pendiente; ambos tickets en `revision`.

## 2026-11-12 Â· `buffy` Â· Viaje rÃ¡pido sobre el terreno (T-0054)

- `humano-ruben`: KP4/KP6 no deben subir un nÃºmero fijo de tiles respecto a la posiciÃ³n
  actual, sino dejar al jugador un poco por encima del terreno del destino.
- `scripts/world_generator.gd`: `ground_y_at(world_x)` devuelve la fila superior de la
  columna en pÃ­xeles; `_height_at()` ya resuelve los tiles negativos con
  `_left_wall_height_at()` (la cresta de T-0052 en la fila 5).
- `scripts/debug_tools.gd`: `teleport_lift_tiles` (10) fuera, entra
  `teleport_above_ground_tiles` (4); `_teleport()` calcula X destino, pone Y en
  suelo Ã¢Ë†â€™ 4 tiles y llama a `refresh_chunks()` para que el terreno exista en el frame.
- Medido en `game.tscn` enviando teclas: hueco de 4.00 tiles tras KP6 desde el spawn
  (tile 50 Ã¢â€ â€™ 114.5) y otra vez (Ã¢â€ â€™ 178.5), 3.96 al volver con KP4 y 3.92 al caer sobre la
  cresta de la barrera izquierda (tile Ã¢Ë†â€™52, fila 5).
- `README.md`, `docs/player.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente;
  ticket en `revision`.

## 2026-11-12 Â· `buffy` Â· Monedas arriba a la izquierda con icono (T-0055)

- `humano-ruben`: el contador de monedas sale debajo de las stats; lo quiere arriba a la
  izquierda con un icono de moneda.
- Causa: `UILayer/coins` tenÃ­a `anchors_preset = 15` (pantalla completa) con el texto
  centrado. En 768Ã—432 caÃ­a en (10, 63), pero en un viewport mayor (pantalla completa
  adaptativa) baja con la pantalla y acaba sobre el panel de stats.
- `scenes/game.tscn`: `coins` a rect fijo (26, 26)â€“(120, 42), alineado a la izquierda y
  12 px; nodo nuevo `coin_icon` (TextureRect 16Ã—16 en (6, 26)) con un `AtlasTexture` del
  primer frame de `assets/coins/MonedaD.png`. Se mantiene la ruta `UILayer/coins` porque
  `player.gd::_ensure_coins_ui()` la busca; el fallback de cÃ³digo usa el mismo rect.
- Medido con script headless en 768Ã—432 y 960Ã—540: label en (26, 26) 94Ã—17 e icono en
  (6, 26) 16Ã—16 en ambos; consumibles (4, 4)â€“(108, 22) y stats (5, 82) intactos; con
  `add_coin(7)` el texto pasa a "7" y el pop sigue.
- `docs/ui.md`, `changelog.md` y `estado.md` actualizados. F5 pendiente; ticket en
  `revision`.

## 2026-11-12 Â· `buffy` Â· AuditorÃ­a de documentaciÃ³n (T-0056)

- `humano-ruben` pide actualizar toda la documentaciÃ³n y crear en el vault lo que falte
  (enemigos, drops, biomas, itemsâ€¦).
- AuditorÃ­a contra cÃ³digo: sets de enemigos por bioma (`pradera` 3 orcos + 3 slimes + 1
  sapo, `bosque_rojo` 1 lobo + 1 sapo, `nieve` 2 esqueletos + 2 arqueros + 1 lobo), 44
  `.tres` con icono, estadÃ­sticas de enemigos en `_init()` con Ã—1.35/Ã—1.25, `item_drops`
  reales (orco 42 %, lobo/rana/slime 32 %) y caÃ­da de 260 px a 620 px/s.
- Reescritos `docs/enemies.md` y `docs/items.md`; nuevos `docs/biomes.md`,
  `docs/loot.md` y `docs/passives.md`; corregidos `docs/world.md` (ventana, biomas,
  caÃ­da), `docs/ui.md` (`DebugHint`), `docs/player.md` (stats 5, 82),
  `docs/historial.md` y `README.md` (controles 1-3, New Game, sin KP3).
- Vault: nuevo `vault/documentacion.md` (mapa + auditorÃ­a + huecos: audio, muerte,
  skills, progresiÃ³n, jefe), Ã­ndice en `vault/README.md`, totales y correcciones en
  `vault/pasivas/` (Maza +2, Colmillo +3, Piedra de oro +10 %).
- Verificado con grep/sed sobre escenas, `.tres` y scripts; sin tocar cÃ³digo, no hace
  falta F5. Ticket en `revision`.

## 2026-11-12 Â· `buffy` Â· Decoraciones de bioma (T-0057) y ramas por feature

- `humano-ruben` pide que cada feature vaya en su propia rama y se integre con PR, y que
  el mundo spawee `assets/map/decor` (2 arbustos, 2 Ã¡rboles, 2 rocas) detrÃ¡s del suelo, sin
  colisiÃ³n, escala ni parallax, con el verde tintado por bioma.
- Vault: `README.md` estrena el flujo de ramas/PR (`feat/<slug>`, merge squash, `main` solo
  recibe merges); `AGENTS.md` recoge la regla y `estado.md` apunta a `feat/decor`.
- CÃ³digo: `Biome.decor_colors` (array) y grupo **Decor** en `WorldGenerator`; cada sprite
  es el primer hijo del chunk (detrÃ¡s de `Solid`/`GrassPaint`) y las copias grises
  `bush_1_gray.png`, `bush_2_gray.png` y `tree_gray.png` se generan dejando los troncos.
- Tres tintes por bioma: verdes en pradera, rojos/naranjas en bosque rojo y verdes frÃ­os en
  nieve; rocas y Ã¡rbol muerto no se tintan.
- Verificado con script headless; queda el F5 visual y el push/PR de la rama.

## 2026-11-12 Â· `buffy` Â· Decoraciones, segunda pasada (T-0057)

- Feedback de Ruben: todo mÃ¡s grande y muchos mÃ¡s Ã¡rboles, con densidad y tipos por bioma; pradera con bastantes Ã¡rboles y bosque rojo con muchÃ­simos mÃ¡s (rojos, con naranjas y amarillos en menor cantidad); rocas al fondo; arbustos que se mueven y sueltan partÃ­culas al pasar.
- `Biome` gana `decor_per_chunk`, `decor_kinds`, `decor_weights` y `decor_color_weights`; el generador conserva sus arrays como fallback y resuelve los nombres (`decor_lookup`).
- Escalas 1.7â€“1.9 con `offset` en la base; rocas `z_index` âˆ’1 y orden de dibujo rocas â†’ Ã¡rboles â†’ arbustos; nuevo `scripts/world/decor_prop.gd` para el bamboleo y las hojas, con `fx.leaves()` reutilizando el nodo `fx`.
- Comprobado headless: pradera 32 decorados (13 Ã¡rboles), bosque rojo 52 (35 Ã¡rboles; tintes 29/15/5), nieve 24, bases alineadas, 0 colisiones, rocas al fondo y bamboleo con 1 estallido de hojas. F5 pendiente.
- `feat/decor` publicada y [PR #1](https://github.com/TontonR/GodotSintesi/pull/1) abierta contra `main`, sin mergear. La PR incluye ademÃ¡s los 3 commits locales de `main` que aÃºn no estÃ¡n en `origin`.
- Afectados: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/decor_prop.gd`, `scripts/fx.gd`, `resources/world/biomes/*.tres`, `docs/decor.md`, `docs/biomes.md`, `docs/world.md`, `docs/fx.md`, ticket T-0057, `changelog.md`, `estado.md`, `roadmap.md`.

## 2026-11-12 Â· `buffy` Â· Decoraciones, tercera pasada (T-0057)

- Ruben: los troncos salÃ­an teÃ±idos aunque el gris estaba bien; zonas vacÃ­as y zonas sobrecargadas; nieve con poca generaciÃ³n y 40% de Ã¡rboles muertos; subir todo a git.
- Causa: `tree_gray.png` conserva el tronco marrÃ³n, pero el `modulate` del bioma multiplica el sprite entero. Ahora `_decor_texture()` genera y cachea una copia por textura + color y `_tint_foliage()` solo recolorea los pÃ­xeles verdes (hojas), dejando tronco, contorno y marrones intactos; `modulate` queda en blanco y `DecorProp.tint_color` da color a las hojas.
- Reparto: slots estratificados (un prop por slot, Â±30% de jitter) y `decor_min_gap_tiles` = 3; densidades 20/26/10 por chunk y `Biome.decor_dead_tree_ratio` (nieve 0.4) convierte el 40% exacto de los Ã¡rboles del chunk en muertos.
- Verificado headless: tronco idÃ©ntico al original con tinte rojo, hojas teÃ±idas, rocas y Ã¡rbol muerto sin tocar, cachÃ© reutilizada; separaciones mÃ­nimas 9/5/21 tiles; 20/26/10 props por chunk; nieve 15 vivos / 10 muertos = 0.40. F5 pendiente.
- Afectados: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/decor_prop.gd`, `resources/world/biomes/{pradera,bosque_rojo,nieve}.tres`, `docs/decor.md`, ticket T-0057, `changelog.md`, `estado.md`.

## 2026-11-13 Â· `buffy` Â· Nieve casi blanca y atravesar enemigos (T-0057 cuarta pasada, T-0058)

- Ruben: la vegetaciÃ³n de la nieve sale gris y, andando, se empuja a los enemigos; prefiere atravesarlos pero que atravesarlos duela.
- `resources/world/biomes/nieve.tres`: `decor_colors` pasa a `(0.98, 1, 1)`, `(0.88, 0.94, 0.99)` y `(0.78, 0.86, 0.94)` con los mismos pesos 3/3/2.
- Empuje: `slime.tscn`, `skeleton.tscn` y `archer.tscn` tenÃ­an `collision_mask = 3` (mundo + jugador) y su `move_and_slide()` los sacaba del solape; bajan a 1 como el resto.
- DaÃ±o de contacto en `scripts/player.gd`: `body_contact_damage` (5) y `body_contact_cooldown` (1 s por enemigo) con `intersect_shape` sobre la mÃ¡scara 4 y `take_damage_from()` sin knockback (guardia/parry frontal y KP5 siguen valiendo).
- Afectados: `resources/world/biomes/nieve.tres`, `scripts/player.gd`, `scenes/enemies/{slime,skeleton,archer}.tscn`, `docs/decor.md`, `docs/biomes.md`, `docs/player.md`, `docs/enemies.md`, tickets T-0057 y T-0058, `changelog.md`, `estado.md`, `roadmap.md`.
- Verificado solo por inspecciÃ³n: F5 pendiente de empuje, daÃ±o de contacto y tono de la nieve.

## 2026-11-13 Â· `buffy` Â· Muerte definitiva y tres slots de guardado (T-0059, T-0060)

- Ruben: al morir no se debe revivir; pantalla de muerte y la run se acaba. Guardado en hasta 3 runs (slots) sobrescribibles. Recuerda fusionar las PR a `main`.
- `scripts/save_game.gd` pasa de un `user://savegame.cfg` a `user://run_slot_N.cfg` con `current_slot`, `slot_summary()`, `start_new_run()` y `delete_slot()`; se van `SAVE_PATH` y `has_save()`.
- MenÃº principal: fuera New Game/Continue; `Menu/Layout/Slots/Slot1â€¦3` con `Play` (continÃºa o empieza run nueva con semilla) y `Erase`.
- Muerte: `Player.died` + `is_dead()`, `Game._on_player_died()` borra el slot, espera 1.4 s y abre `DeathScreen` (CanvasLayer 30) sin revivir; `save_run()` rechaza salud 0 y la pausa no guarda una run muerta.
- Afectados: `scripts/save_game.gd`, `scripts/game.gd`, `scripts/player.gd`, `scripts/ui/{main_menu,pause_menu,death_screen}.gd`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/ui/death_screen.tscn`, `docs/ui.md`, `docs/player.md`, tickets T-0059/T-0060, `changelog.md`, `estado.md`, `roadmap.md`.
- `gh` no estÃ¡ instalado en esta mÃ¡quina: la PR #1 sigue abierta y hay que mergearla desde GitHub (o instalando `gh`) antes de que `main` reciba estas features.

## 2026-11-13 Â· `buffy` Â· MenÃº New Game / Continue / Load (T-0060, revisiÃ³n de UX)

- Ruben: querÃ­a el menÃº anterior (New Game + Continue) y un botÃ³n Load que despliegue las partidas guardadas; Continue carga la Ãºltima run cerrada.
- `scenes/main_menu.tscn`: vuelven `NewGame` y `Continue`, se aÃ±ade `Load` y las tres filas de slot (Play/Erase) se mueven a `Menu/LoadDialog` con `Back` y Esc.
- `scripts/save_game.gd`: `latest_slot()` (mtime mÃ¡s reciente = Ãºltima run cerrada) y `slot_for_new_run()` (primer slot libre o el mÃ¡s antiguo si los tres estÃ¡n llenos).
- `scripts/ui/main_menu.gd`: New Game â†’ semilla â†’ slot automÃ¡tico; Continue â†’ `latest_slot()`; Load â†’ diÃ¡logo con los tres slots, filas vacÃ­as deshabilitadas y Erase.
- Afectados: `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `scripts/save_game.gd`, `docs/ui.md`, ticket T-0060, `changelog.md`, `estado.md`.
- Verificado por inspecciÃ³n; F5 pendiente (crear 3 runs, borrar una, Continue y cargar cada slot).

## 2026-11-13 Â· `buffy` Â· Arreglo de la pantalla de muerte (T-0059)

- Ruben: la pantalla de muerte no aparecÃ­a. Causa: el editor abierto reserializÃ³ `scenes/game.tscn` y se llevÃ³ el nodo `DeathScreen` y su `ext_resource`; `Game._on_player_died()` no lo encontraba y no mostraba nada.
- Arreglo: nodo devuelto a `game.tscn` y `Game._ensure_death_screen()` instancia `res://scenes/ui/death_screen.tscn` si la escena no lo trae (protege ante futuras reserializaciones del editor).
- Verificado con script headless desechable (`res://_death_check.gd`, borrado despuÃ©s): `dead=true`, `health=0`, `screen_visible=true`, `paused=true`, Godot exit 0 sin errores de script.
- Afectados: `scenes/game.tscn`, `scripts/game.gd`, `docs/ui.md`, ticket T-0059, `changelog.md`, `estado.md`.

## 2026-11-13 Â· `buffy` Â· Aviso de sobrescritura + contador de metros (T-0060, T-0061)

- Ruben: querÃ­a que al guardar sin hueco el juego avisara y pidiera quÃ© run sobrescribir; contador de metros (bloques) arriba al centro; y que Load muestre monedas y metros en vez de la semilla.
- `SaveGame`: `has_free_slot()` y `first_free_slot()` (devuelve -1 si no queda hueco) sustituyen a `slot_for_new_run()`; `[run] meters` nuevo, con `SPAWN_X` (808) como fallback para slots viejos; `slot_summary()` expone `meters`.
- `WorldGenerator.meters_at(world_x)` (spawn 50Ã—16+8); `UILayer/Meters` en `game.tscn`; `Game._process()` refresca el label solo al cambiar de bloque.
- MenÃº: Start arranca en el primer hueco o abre `LoadDialog` en modo sobrescritura (todo habilitado, `Erase` oculto, `Back` vuelve al diÃ¡logo de semilla); las filas muestran `M m Â· C coins`.
- Verificado: `--check-only` en world_generator/save_game/game/main_menu (exit 0) y script headless desechable (borrado) Ã¢â€ â€™ `start_m=0 label=0 m`, tras +160 px `10 m`. F5 pendiente.
- Afectados: `scripts/world_generator.gd`, `scripts/save_game.gd`, `scripts/game.gd`, `scripts/ui/main_menu.gd`, `scenes/game.tscn`, `docs/ui.md`, tickets T-0060/T-0061, `changelog.md`, `estado.md`, `roadmap.md`.

## 2026-11-13 Â· `buffy` Â· El parry perfecto aturde al lobo (T-0062)

- Ruben: el lobo quedÃ³ OP con el daÃ±o de contacto (atraviesa, golpea por la espalda donde no llega el escudo, corre mÃ¡s que tÃº y el contacto te desintegra). Pide aturdimiento de 0.5â€“1 s al pararle perfecto y que sea un poco mÃ¡s lento.
- Causa real: el lobo ya pega con su propio hitbox y el jugador le sumaba encima los 5 px de contacto genÃ©rico (13 + 5 cada 0.5 s).
- `EnemyBase.uses_custom_contact_damage()` (false por defecto); el lobo lo pone a `true` y `player._update_body_contact()` lo salta.
- `Player.parried(attacker)`: se emite al consumir la ventana de parry; el lobo se conecta una sola vez (grupo `player`, `_parry_connected`) y, si el atacante es Ã©l, entra en `STUN` con `parry_stun_time` 0.8 s, destello azulado y sin daÃ±o de contacto; en el aire espera a aterrizar y luego vuelve al aviso.
- `charge_speed` 150 Ã¢â€ â€™ 140: sigue superando el paseo (130) y queda por debajo del sprint (221).
- Verificado headless (script desechable borrado): parry de otro atacante no aturde, parry propio â†’ `state=5` (STUN) 0.8 s, luego vuelve a embestir, `_contact_cooldowns` del jugador vacÃ­o con el lobo encima y `charge_speed=140`. `--check-only` en player/enemy_base/werewolf con exit 0. F5 pendiente.

## 2026-11-13 Â· `buffy` Â· Cimas blancas en la montaÃ±a nevada (T-0063)

- Ruben: en el bioma nevado la cima del fondo se oscurece en vez de verse blanca.
- Causa: `mountains/Sprite2DSnow` (`mountain2_snow.png`, la capa de nieve) no estaba en ninguna lista de tinte y su textura es blanco sucio (â‰ˆ 184, 172, 171) sobre un risco teÃ±ido de `rock_color` 0.75; el modulate solo multiplica, asÃ­ que ningÃºn tinte normal la aclaraba.
- Nuevo canal `Biome.snow_color` (blanco por defecto) + `snow_tint_paths` (`../mountains/Sprite2DSnow`) aplicado en `_update_biome_tint()` junto a forest/rock/base.
- `nieve.tres`: `snow_color = (1.55, 1.6, 1.65)` (por encima de 1, empuja la capa a blanco puro) y `rock_color` 0.75 Ã¢â€ â€™ `(0.92, 0.94, 0.98)`.
- Antes de tocar cÃ³digo compuse las tres capas en PIL para comparar variantes (actual / roca clara + nieve al 150 % / todo a blanco); se eligiÃ³ la intermedia.
- Verificado headless (script desechable borrado): `snow_color=(1.55, 1.6, 1.65)`, `Sprite2DSnow` dentro de `_snow_tint_nodes` y el canal `"snow"` devolviÃ©ndolo; `--check-only` en world_generator/biome exit 0. F5 pendiente.

## 2026-11-13 Â· `buffy` Â· La capa de nieve no era la cima entera (T-0063, 2.Âª pasada)

- Ruben: `mountain2_snow.png` estaba mal; la cima tiene dos colores y la imagen solo recogÃ­a el brillo (el mÃ¡s pequeÃ±o).
- Paleta real de `mountain2.png`: roca en tres tonos â€” brillo `184, 172, 171` (5.944 px), cara iluminada `161, 148, 147` (20.474 px) y cara de sombra `107, 108, 122` (13.136 px) â€” mÃ¡s dos teales de vegetaciÃ³n (`45, 80, 82`, `40, 61, 67`).
- La nieve antigua solo tenÃ­a el brillo. Regenerada con los tres tonos: blanco puro, `222, 230, 242` y `150, 162, 180`; la vegetaciÃ³n queda fuera (alpha 0). 39.554 px frente a 5.944.
- Con tres tonos, subir el modulate por encima de 1 los aplasta a blanco: `nieve.tres` pasa a `snow_color = (1, 1, 1, 1)` y el valor por defecto de `Biome.snow_color` es `(1, 1, 1, 0)` para que solo el bioma nevado muestre la capa (antes el prado y el bosque rojo tenÃ­an manchas blancas sueltas).
- Comparadas dos variantes compuestas en PIL (dejar la cara de sombra como roca vs. cubrirla); se elige cubrirla: es la lectura de "la cima entera" y la que pedÃ­a Ruben.
- Verificado: asset con los tres tonos en el PNG y en la textura importada, `--check-only` en `world_generator.gd`/`biome.gd`. F5 pendiente.

## 2026-11-13 Â· `buffy` Â· La cima conserva su color fuera de la nieve (T-0063, 3.Âª pasada)

- Ruben: en los biomas no nevados la cima debe parecerse al color original de la imagen, con un mini toque del color de cada bioma.
- La capa de nieve se pintÃ³ blanca, asÃ­ que hay que devolverle el tono del arte con el modulate: `Biome.snow_color` por defecto `(0.72, 0.66, 0.65)` multiplica los tres blancos y deja â‰ˆ `184, 168, 166` donde el arte tenÃ­a `184, 172, 171`.
- `pradera.tres` `(0.715, 0.675, 0.625)` (verde tenue) y `bosque_rojo.tres` `(0.74, 0.65, 0.625)` (cÃ¡lido tenue); `nieve.tres` sigue en `(1, 1, 1)`.
- Medido sobre los tres tonos con PIL: peor delta en prado y bosque rojo 12/255 (4,7 %); en nieve 98/255 (38 %), que es justo el salto a blanco.
- Verificado headless con script desechable (canal `snow` de los tres `.tres`) y `--check-only` en world_generator/biome. F5 pendiente.
- Confirmado con un probe que renderiza de verdad (captura del viewport, no `--headless`): el brillo del blanco con `snow_color = (0.72, 0.66, 0.65)` sale `184, 168, 166` en pantalla. El modulate multiplica en sRGB, asÃ­ que la reconstrucciÃ³n del tono original es exacta en la prÃ¡ctica y no hay que corregir por espacio de color.

## 2026-11-13 Â· `buffy` Â· El lobo se congela y siempre repite embestida (T-0064)

- Ruben: el lobo se queda quieto para siempre tras perseguirte; y al salir del stun deberÃ­a poder correr o saltar.
- Causa: el `match _state` de `_update_behavior()` no tenÃ­a rama `RECOVER`; `_process_recovery()` existÃ­a pero nunca se llamaba, asÃ­ que tras la primera embestida o salto el estado se quedaba congelado y su temporizador (el que devuelve a `WINDUP` o a vagar) no corrÃ­a nunca.
- Arreglo: rama `State.RECOVER` aÃ±adida al `match`.
- Stun: `stun_jump_chance` 0.5 y `_stun_next_attack` (-1 ciclo normal, 1 embestida, 2 salto) que `_launch_attack()` consume una vez; se limpia al volver a vagar. Antes el final del stun siempre reembestÃ­a porque el contador 2 + 1 no cuenta el stun.
- Verificado headless: `RECOVER` a 0 pasa a `WINDUP`, 40 stuns reparten 16 embestidas / 24 saltos, y la intenciÃ³n forzada acaba en `CHARGE`/`JUMP`. `--check-only` sin errores; F5 pendiente.

## 2026-11-13 Â· `buffy` Â· CatÃ¡logo de enemigos e items con estado y skills (T-0065)

- Ruben: faltaba una vista de conjunto de enemigos (drops con probabilidad, stats, mecÃ¡nicas)
  y de objetos, con una casilla de estado y fichas detalladas conectadas entre sÃ­.
- Nuevo `vault/enemies.md` (lista de los 8) + `vault/enemies/<slug>.md` (stats base Ã¢â€ â€™ finales,
  IA, tabla de drops con enlace al objeto, spawn y checklist de F5). Todos en `por revisar`;
  fantasma y demonio marcados como inalcanzables.
- Nuevo `vault/items.md` (44 objetos) + `vault/items/<slug>.md`, generados desde `resources/*.tres`
  y los `item_drops` de las escenas: 9 consumibles, 35 pasivas, 17 con drop. Todos en
  `por asignar textura` (el icono existe, es provisional). Totales: orco 42 %, lobo/rana/slime 32 %.
- Skills `estado-enemigos` y `estado-items` en `.opencode/skills/` con el vocabulario de estados,
  dÃ³nde mirar, cuÃ¡ndo actualizar y trampas; `.agents/skills/` tiene la entrada para Freebuff.
- Trampa del generador: en `[ext_resource ... uid="uid://..." path="..." id="..."]`, el regex
  `id="..."` casa tambiÃ©n dentro de `uid="..."`; hay que anclar con `\bid=`. Con eso se resolvieron
  los 44 iconos y las 4 tablas de loot (antes salÃ­an `1_tex` y faltaba Wolf Fang).
- Sin cambios de cÃ³digo ni de escenas; verificaciÃ³n de enlaces y conteos, sin F5.

## 2026-11-13 Â· `buffy` Â· Biomas mÃ¡s cortos, estamina y monedas (T-0066)

- Ruben: biomas demasiado largos, estamina que se agota enseguida y monedas que
  aparecen bajo el suelo.
- Biomas: `min_biome_tiles` 1024 â†’ 512 y `max_biome_tiles` 4096 â†’ 2048 (de 4â€“16 a
  2â€“8 chunks); la transiciÃ³n de 256 tiles sigue cabiendo en el tramo mÃ­nimo.
- Estamina: carrera 7 + 6/s y guardia 10 + 12/s (antes 10 + 10/s y 15 + 20/s).
- Monedas: `coin.gd` lanza el rayo de suelo desde 64 px arriba, asÃ­ un drop nacido
  dentro del tile detecta la superficie y sale; antes se asentaba enterrado.
- Docs `world`/`biomes`/`player`/`loot` actualizados. Sin Godot ni commit; F5 pendiente.

## 2026-11-13 Â· `buffy` Â· El salto no corta la carrera (T-0067)

- Ruben: saltar corriendo frenaba y al aterrizar se pagaba otra vez la entrada de carrera.
- `_update_stamina()` apagaba `_is_running` al despegar; sin el multiplicador, `move_toward`
  bajaba la X a 130 en el aire, y la rama de entrada volvÃ­a a cobrar `run_initial_cost`.
- Ahora la carrera solo se corta al soltar Shift, guardar, atacar o quedarse sin estamina;
  el drenaje sigue en el aire. Docs de player al dÃ­a. Sin Godot; F5 pendiente.

## 2026-11-13 Â· `opencode-jorge` Â· Iconos de consumibles y tiers de pociones (T-0069)

- Ruben confirma el mapa de sprites y pide aplicar el rework: vida/estamina en 20/50/100.
- 9 `.tres` de consumibles actualizados (nombre, efecto, icono, `id`); `Vital Essence` pasa a `Vigorizing Pie` y `Mucus Heart` a `Mucus Essence`.
- Rutas de `.tres` intactas para no romper saves; `pocion_mocos` usa `assets/items/Icon19.png` (aun sin `.import`).
- `docs/items.md` y preview `docs/pociones-antes-despues.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-13 Â· `opencode-jorge` Â· Iconos de pasivas pendientes (T-0070)

- Ruben pide asignar sprites parecidos a las 34 pasivas que seguian con iconos provisionales o genericos.
- Cada pasiva usa un `assets/items/item###.png` distinto: amuletos con colgante, anillo, armaduras, botas, garras, etc.
- `Focus` no existe y no se crea; `Third-Hit Projectile` no estaba en la lista y conserva `magicW`.
- `docs/items.md` y preview `docs/pasivas-antes-despues.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-13 Â· `opencode-jorge` Â· Correcciones de iconos de pasivas (T-0071)

- Ruben corrige T-0070: Light Armor `item221`, Heavy Armor `item226`, Greed `item169`, Wolf Fang `Icon34`, Iron Heart `item199`, Wolf Claws `Icon12`, Mucus `item310`, Wolf Pelt `item202`, Light Feet `item276`.
- `cazador` pasa a `Hunter's Faith`; `pulso_vampirico` pasa a `Sanguine Ruby` con `Icon29` copiado a `sanguine_ruby.png`.
- `docs/items.md` y preview `docs/pasivas-cambios-2026-11-13.png` actualizados. F5 pendiente; ticket en `revision`.

## 2026-11-17 Â· `opencode-jorge` Â· Sincronizar el vault tras el F5 (T-0068)

- Ruben probÃ³ durante dÃ­as todo lo que estaba en `revision` y funciona. Cierro los 52
  tickets verificados, T-0001 como absorbido y T-0002 como descartado (no hay skills).
- CorrecciÃ³n de diseÃ±o: inventario = consumibles (1/2/3, ampliables) + coleccionables con
  pasiva siempre activa o condicional; **no hay armas ni las habrÃ¡**.
- `ideas.md`, `docs/items.md`, `roadmap.md` y `estado.md` al dÃ­a. `mutant_toad.tscn`
  revertido y `.obsidian/` ignorado.
- Sin Godot ni commit: solo docs y `.gitignore`. T-0068 queda en `revision`.

## 2026-11-17 Â· `opencode-jorge` Â· Inventario legible y slots fijos (T-0072)

- Ruben: el inventario es feo, el texto del objeto es enorme y con textos largos el HUD
  se estira; los slots de consumibles se adaptan a la textura y deberÃ­a ser al revÃ©s.
- `inventory_screen.tscn`: fuentes 20/18/18 -> 15/12/12, cabeceras 13, pÃ¡gina 11, icono
  de preview 128 -> 96 y `clip_text` en la descripciÃ³n (su altura mÃ­nima empujaba la
  ventana de 248 a 404 px).
- `inventory_slot.tscn`: `expand_icon = true`; fuera el `expand_icon` que ponÃ­a
  `inventory_screen.gd` a mano. Comprobado headless: 32Ã—32 y 16Ã—16 dan slot 18Ã—18 (HUD) y
  40Ã—40 (inventario).
- `vault/items/*.md`: tabla de valores regenerada desde los `.tres` (habÃ­a fichas con los
  valores viejos de pociÃ³n) y el pendiente de textura pasa a icono asignado + F5.
- `docs/ui.md` y `vault/items.md` al dÃ­a. Sin F5.

## 2026-11-17 Â· `opencode-jorge` Â· Editor web de objetos (T-0073)

- Ruben: programa HTML para ver y editar `vault/items`; landing con los 44, editor de
  nombre/habilidades/textura y filtro por estado; al guardar debe quedar claro que el
  cambio no estÃ¡ en el juego.
- Servidor local `vault/items-editor/server.py` (stdlib, 127.0.0.1) con `/api/items`,
  `/api/items/<slug>` (GET/POST) y `/assets/` para los iconos; front en HTML/CSS/JS sin
  dependencias.
- Guardar reescribe ficha y catÃ¡logo, pone el estado `en proceso` y aÃ±ade el pendiente
  "Aplicar los cambios de esta ficha en el `.tres` y en el juego"; el `.tres` no se toca.
- Probado con `--root` sobre una copia: carga de 44 objetos, 6 estados, guardado y
  formateo del pendiente. UI sin abrir en navegador.

## 2026-11-17 Â· `opencode-jorge` Â· Editor de objetos arreglado (T-0073)

- Ruben: el editor "parece que el CSS no carga" y no se ven las imÃ¡genes. Causa real: el
  servidor mandaba `style.css` y `app.js` como `text/plain` (el navegador descarta la hoja
  de estilos) y las filas del catÃ¡logo pedÃ­an `/items/x.png` en lugar de `/assets/items/x.png`.
- Servidor: MIME por extensiÃ³n, rutas relativas en `index.html`, `/style.css` y `/app.js`
  tambiÃ©n en la raÃ­z (asÃ­ se ve algo aunque se abra el fichero a pelo).
- Datos: la landing ahora sale de `vault/items/*.md`, con el catÃ¡logo solo como respaldo
  para filas sin ficha; `?slug=` y visor del `.md` guardado; el selector de estado arranca
  en `en proceso`.
- Comprobado con Chrome headless sobre el repo real: 44 objetos, 44 iconos a 200 y CSS
  `text/css; charset=utf-8`.

## 2026-11-17 Â· `opencode-jorge` Â· Editor: estado real y valores avanzados (T-0073)

- Ruben: el estado aparece siempre "en proceso" y no tiene sentido editar valores del
  `.tres` en el editor (los `.tres` son del juego).
- Estado: fuera el desplegable que arrancaba en `en proceso`; ahora se pinta el estado
  real de la ficha y el servidor fuerza `en proceso` al guardar.
- Valores del recurso: dentro de "Opciones avanzadas" (cerrado), con nota de que son la
  tabla copiada de la ficha y que el editor no lee el `.tres`.

## 2026-11-17 Â· `opencode-jorge` Â· Editor: alta/borrado, estado y pendientes (T-0073)

- Ruben: poder aÃ±adir y borrar objetos; el estado tenÃ­a que cargarse bien, no
  desaparecer; y un script de pendientes para que el agente sepa quÃ© tocar en Godot.
- Estado: desplegable con el estado real de la ficha. Regla: si el contenido cambia y el
  estado no, se guarda `en proceso` (lo decide el cliente, el servidor obedece).
- Alta: plantilla de ficha (tipo consumible/pasiva, calidad, textura) + fila insertada en
  orden alfabÃ©tico en `vault/items.md`. Borrado: ficha + fila; el `.tres` nunca se toca.
- `pendientes.py`: sin dependencias, importa el parseo del `server.py`, compara ficha y
  `.tres` y lista solo diferencias; probado con un `.tres` cambiado y con uno que falta.
- Descubierto y arreglado: `colgante_hierro.md` tiene la tabla alineada con espacios y el
  parser la dejaba vacÃ­a (el objeto no se podÃ­a editar).

## 2026-11-17 Â· `opencode-jorge` Â· Nuevos objetos de ideas.md (T-0054)

- Ruben aprueba las 4 tandas y los valores propuestos; `Fragmento` queda fuera.
- Se crean los 14 objetos de arquero, esqueleto, fantasma y demonio, con sistemas nuevos para arco, invulnerabilidad, teleport, saltos, rata y DOT.
- Se aÃ±aden al `item_drops` de `archer.tscn`, `skeleton.tscn`, `ghost.tscn` y `demon.tscn`.
- Ficheros: `scripts/collectables/*.gd`, `scripts/player.gd`, `scripts/enemies/enemy_base.gd`, `resources/*.tres`, `scenes/collectables/player_arrow.tscn`, escenas de enemigos y docs.

## 2026-11-17 Â· `buffy` Â· Abierto T-0074: estructuras por chunk

- Abierto [T-0074](tickets/resueltos/T-0074-estructuras-por-chunk.md) a peticiÃ³n de Ruben: que se
  puedan **aÃ±adir estructuras** (como recurso `.tres` o escena) a un bioma y que el
  generador decida por chunk si salen, **con la semilla** como fuente del reparto.
- Rama `feat/estructuras-chunk` sale de `main`; de momento **solo el ticket**, sin cÃ³digo
  ni arte: el prototipo usarÃ¡ un placeholder cantoso.
- Ficheros previstos: `scripts/world/structure.gd` (nuevo), `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/structures/`, `docs/world.md`, `docs/biomes.md`.
- Dudas en el ticket: colisiÃ³n (no en el prototipo), textura vs escena y estructuras que
  crucen chunks (fuera de alcance).

---

## 2026-11-18 Â· `opencode-jorge` Â· T-0074: estructuras por chunk implementadas

- ContinÃºo el [T-0074](tickets/resueltos/T-0074-estructuras-por-chunk.md) abierto por `buffy` a
  peticiÃ³n de Ruben: `WorldStructure` + 2 `.tres` de prueba con placeholder, roll por chunk
  con la semilla, colocaciÃ³n con mÃ¡rgenes/separaciÃ³n y el bioma decidiendo cuÃ¡ntas y cuÃ¡les.
- Ficheros: `scripts/world/structure.gd` (nuevo), `scripts/world_generator.gd`,
  `scripts/world/biome.gd`, `resources/world/structures/*.tres`,
  `assets/map/structures/*.png`, `resources/world/biomes/pradera.tres` y `bosque_rojo.tres`,
  `docs/world.md`, `docs/biomes.md`.
- DesvÃ­o: el nÃºmero por chunk vive solo en el bioma (no en el recurso). Ticket en `revision`,
  pendiente de F5; sin commit todavÃ­a.

## 2026-11-18 Â· `opencode-jorge` Â· T-0074: una tirada por estructura (decisiÃ³n de Ruben)

- Ruben cambia el modelo: **no** una estructura por chunk, sino una tirada
  independiente por estructura y chunk, con probabilidad por bioma. Un chunk puede no
  tener ninguna o tener todas, nunca dos de la misma.
- `Biome`: fuera `structures_per_chunk` y `structure_weights`, entra `structure_chances`.
  `WorldStructure` pierde `weight` (el bioma es la Ãºnica fuente de probabilidades).
- Pradera torre 15 % / ruina 25 %, bosque rojo ruina 30 %, nieve nada.
- Se documentan en `vault/ideas.md` Â§ 5.1 los tres tipos de estructura (sprite Ãºnico,
  generaciÃ³n a bloques y explorable) con dificultad y estimaciÃ³n en horas.
- Ficheros: `scripts/world_generator.gd`, `scripts/world/biome.gd`, `scripts/world/structure.gd`,
  `resources/world/biomes/{pradera,bosque_rojo}.tres`, `resources/world/structures/*.tres`,
  `docs/world.md`, `docs/biomes.md`, ticket T-0074.

## 2026-11-18 Â· `opencode-jorge` Â· Super planning de estructuras y tienda al 2026-12-11

- Ruben recalibra estimaciones (sprite ~1 h, bloques 4â€“8 h, explorable 15â€“30 h) y fija el
  orden prÃ¡ctico: **tipo 2 (bloques) primero**, el tipo 1 cae de paso y el 3 se apoya en el 2.
- Reparto: **RubÃ©n** estructuras y tienda; **Jorge** enemigos/objetos nuevos y arte
  (texturas y sonidos); agentes por ticket.
- Nuevo [`planning-estructuras.md`](planning-estructuras.md): tipos, calendario con hitos
  24 nov / 1 dic / 8 dic / 11 dic, backlog T-0075â€¦T-0085 con estimaciones, ruta crÃ­tica,
  decisiones pendientes (tienda), recortes y definiciÃ³n de "hecho".
- Roadmap P1 lista los tickets previstos sin abrir; se crean al arrancar cada fase.

## 2026-11-19 Â· `opencode-jorge` Â· Debug: loadout T-0054 y muÃ±eco inmortal (T-0074)

- Ruben pide un botÃ³n para aplicarse los 14 objetos nuevos y un enemigo inmortal al
  inicio que no haga nada, para poder probarlos sin depender del loot.
- Se aÃ±ade un botÃ³n de debug que limpia inventario/pasivas y equipa las 11 pasivas y
  los 3 consumibles de T-0054.
- Se aÃ±ade `TrainingDummy`, instanciado cerca del spawn: inmortal, sin IA, sin ataque,
  sin daÃ±o de contacto y sin loot.
- Ficheros: `scripts/debug_tools.gd`, `scenes/inventory/inventory.gd`,
  `scripts/enemies/training_dummy.gd`, `scenes/enemies/training_dummy.tscn`, docs.

## 2026-11-19 Â· `opencode-jorge` Â· Quemaduras visibles y arco periÃ³dico (T-0075)

- Ruben: las quemaduras no se notan y la flecha del arco casi no se ve ni acierta; prefiere
  que el arco dispare cada cierto tiempo.
- Quemaduras: 20 % del golpe/s con mÃ­nimo 1 dps, tick naranja + brasas y DOT activo en el
  muÃ±eco de pruebas.
- Arco: 0.25 s hasta la primera flecha y luego una cada 0.6 s mientras se mantiene; toque
  corto sigue siendo melee.
- Flecha: sprite a 1.25, orientaciÃ³n corregida, hitbox 26Ã—10 y barrido por raycast.
- Ficheros: `scripts/player.gd`, `scripts/fx.gd`, `scripts/enemies/enemy_base.gd`,
  `scripts/collectables/{BowPassive,AshesPassive,PenaPassive,player_projectile}.gd`,
  `scenes/collectables/player_arrow.tscn`, `resources/{arco_basico,cenizas_sufrimiento,pena}.tres`, docs.

## 2026-11-19 Â· `opencode-jorge` Â· Arco con lock-on y CÃ³dice con velocidad (T-0075)

- Ruben: fuera el ataque mantenido; el primer enemigo golpeado queda fijado y el arco le
  dispara solo. El CÃ³dice del bromista cambia el knockback por velocidad apilable.
- Arco: `_deal_damage()` llama a `BowPassive.lock_target()`; `on_update()` dispara cada
  0.6 s al objetivo. Golpear a otro enemigo reapunta y el clic izquierdo siempre es melee.
- CÃ³dice: `PlayerProjectile` emite `hit_enemy`; cada impacto da +5 % de velocidad 3 s,
  mÃ¡ximo 3 stacks (+15 %). `player.gd` aplica el bonus temporal en `_physics_process`.
- Ficheros: `scripts/player.gd`, `scripts/collectables/{BowPassive,TricksterCodexPassive,player_projectile}.gd`,
  `resources/{arco_basico,codice_bromista}.tres`, docs y T-0054/T-0075.
---

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: estructuras por bloques (tipo 2)

- Primera prueba del tipo 2: `WorldStructure.pattern` (rejilla de `#`) pintada como
  bloques grises de prueba de 16 px, sin colisiÃ³n, detrÃ¡s del decor.
- `ruin_test.tres` pasa a patrÃ³n 8Ã—5; cada columna apoya en su propio suelo, asÃ­ que la
  ruina sigue el relieve en vez de flotar.
- Ficheros: `scripts/world/structure.gd`, `scripts/world/block_structure.gd` (nuevo),
  `scripts/world_generator.gd`, `resources/world/structures/ruin_test.tres`,
  `docs/world.md`. Ticket T-0075 en `revision`, sin commit.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: atlas claro/oscuro y bloques sÃ³lidos

- Arte propio en `assets/map/structures/ruin_tiles.png` (claro) y `ruin_tiles_dark.png`
  (oscuro, derivado Ã—0.38/0.44/0.52): 8Ã—2 tiles de 16 px con variedad de tono y musgo.
- La ruina son dos capas: muro oscuro de fondo (`back_texture`, z âˆ’1, Ã­ndice 0 del chunk)
  y pocos bloques claros delante (`tile_texture`, z 0, `front_chance` 0.12 en las 2 filas
  bajas) con `StaticBody2D` en la capa 1, una caja por tramo horizontal.
- `BlockStructure` pinta del atlas con Ã­ndice por hash de celda (mismo en cada recarga) y
  usa tiles con musgo cuando no hay bloque encima. `block_color` queda de reserva.
- Generador: `vault/estructuras/make_tiles.py` (escribe los dos PNG y el preview).
- Sin commit; falta F5.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: texturas mate y sÃ³lidos solo en el suelo

- Texturas rehechas: mismo estilo de bloques + ladrillos que funcionaba, pero **mate**
  (fuera la lÃ­nea de brillo) y con mÃ¡s color (piedra gris/frÃ­a/cÃ¡lida/verde, ladrillo
  gris/cÃ¡lido/frÃ­o/oscuro/con musgo, coronaciÃ³n de ladrillo con musgo). La pared usa
  sobre todo ladrillo; la piedra queda de acento.
- GeneraciÃ³n: los bloques con hitbox ya no estÃ¡n en las 2 filas bajas al azar. Solo hay
  dos casos, ambos en la fila de suelo: piedras sueltas sobre un bloque de pared
  (`front_chance` 0.25) y vigas de soporte que rellenan los huecos bajo el muro
  (`support_chance` 0.6). Nada flota y todo se puede saltar.
- `BlockStructure.cell_tiles` permite fijar el tile por celda (la capa de delante elige
  entre piedra y viga); el muro sigue con hash de la celda y coronaciÃ³n con musgo.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: texturas segÃºn la referencia

- Atlases rehechos al estilo de la referencia: ladrillo teal muy oscuro con junta verde
  (dos variantes) y bloques de pizarra chunky en grande/largo/pequeÃ±o, claro/oscuro y con
  musgo. Sigue siendo mate.
- La pared es solo ladrillo; la fila de suelo del muro pinta piedra con musgo
  (`FOUNDATION_TILES`), como la franja de la referencia. Los sÃ³lidos de delante usan
  `STONE_TILES` y los soportes `SUPPORT_TILES`.
- `BlockStructure.cell_tiles` acepta -1 = elegir ladrillo por hash.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: fondo solo de ladrillo

- La pared de fondo ya no pinta piedra: todas las celdas son ladrillo (`WALL_TILES`);
  los bloques 8-13 (piedra grande/larga/pequeÃ±a, clara y oscura, con musgo) se quedan en
  el atlas y solo los usa la capa de delante con colisiÃ³n.
- `_blocks_cells()` deja de devolver `cell_tiles` para el fondo; `FOUNDATION_TILES`
  eliminado. `BlockStructure.cell_tiles` sigue para la capa sÃ³lida.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: fuera decor dentro de ruinas y musgo por bioma

- `_decor_outside_structures()` descarta el decor que cae dentro de `x Ã‚Â± half` de
  cualquier estructura del chunk (se aplica despuÃ©s de tirar las estructuras).
- Cada estructura guarda un `tint` de `_decor_tint_at()` y pinta sus atlas con
  `_tinted_texture(source, tint, 24, 12)`; `_tint_foliage()` gana umbrales opcionales
  para no teÃ±ir la junta teal del ladrillo y dejar el musgo con el color del bioma.
  Resultado cacheado en `_decor_tint_cache`.

## 2026-11-19 Â· `opencode-jorge` Â· crash al abrir el mundo (game.tscn con exports null)

- `scenes/game.tscn` habÃ­a quedado reserializado por el editor con **todas** las
  propiedades del `map` (y de los demÃ¡s nodos con script) a `null`, incluido
  `chunk_scene = null`, asÃ­ que `_load_chunk()` llamaba `instantiate()` sobre null.
  El diff era solo lÃ­neas `= null`: restaurado con `git checkout -- scenes/game.tscn`.
- Comprobado en headless (`godot --headless --path . res://scenes/game.tscn`) sin
  errores, y otra pasada forzando `pradera` a 100 % de ruina (despuÃ©s revertido) para
  ejecutar el camino de estructuras y el tintado del musgo.

## 2026-11-19 Â· `opencode-jorge` Â· T-0075: ruinas como TileSet editable

- `BlockStructure` pasa de `Node2D` con `_draw()` a **`TileMapLayer`**: la textura y la
  colisiÃ³n ya no se calculan por cÃ³digo, se editan en el editor.
- Nuevo `resources/world/structures/ruin_tileset.tres` con dos fuentes: 0 = atlas oscuro
  (muro, sin fÃ­sica) y 1 = atlas claro (piedras del suelo). La fÃ­sica de la fuente 1 estÃ¡
  en los tiles 8, 9, 11 y 12 (capa 1); el resto no tiene hitbox.
- `WorldStructure` cambia `tile_texture`/`back_texture`/`block_color` por un Ãºnico
  `tileset`; `ruin_test.tres` apunta al nuevo recurso.
- El tintado del musgo se aplica duplicando el TileSet (`_structure_tileset()`), asÃ­ que
  los polÃ­gonos de colisiÃ³n se conservan.

## 2026-11-24 Â· `opencode-jorge` Â· Reparto de agentes y T-0076 (cajas rompibles)

- Ruben reparte el trabajo: opencode (planning + testeo + cajas rompibles), Freebuff
  (estructura explorable, T-0079) y PixelForge (arte, T-0086). Yo dirijo a PixelForge.
- Reclamo **T-0076** (fase A del planning): cajas de madera dentro de las ruinas con
  vida, drop de monedas y estado "ya roto" persistido.
- Ficheros: `scripts/world/breakable_block.gd` (nuevo),
  `scenes/world/breakable_block.tscn` (nuevo), `scripts/world_generator.gd`,
  `docs/world.md`.
- Arte definitivo: PixelForge (T-0086); de momento un placeholder de 16Ã—16.

## 2026-11-24 Â· `opencode-jorge` Â· T-0076 hecho (revision) y prompt para PixelForge

- Cajas rompibles en las ruinas: `BreakableBlock` (40 de vida, 1â€“3 monedas, seÃ±al
  `broken`), colocadas por `_crate_tiles()` (chunk 0 fuera) y persistidas en
  `world/broken` (`save_game.gd` guarda y carga la clave).
- Comprobado en headless (semilla 775344231, chunks 1â€“40): 18 cajas en 10 ruinas, 0 mal
  colocadas; la ruta real de spawn monta la caja en su fila de suelo (chunk 4);
  `scenes/game.tscn` arranca 180 frames sin errores.
- Abierto **T-0086** para las texturas de caja de PixelForge; el prompt va aparte y el PNG
  entra por mÃ­. F5 pendiente.

## 2026-11-24 Â· `buffy` Â· T-0079 interior explorable (MVP)

- Abierto T-0079 y rama `feat/estructura-explorable` desde `main` `ccbae38` en un worktree
  aparte: el checkout compartido tiene T-0076 de `opencode-jorge` sin commitear y no se ha
  tocado.
- Mazmorra autÃ³noma nueva: 2 pisos con semilla, salas de anchos variables separadas por
  muros con puerta,
  `spawn_point`, `exit_requested` y `save_state()`/`load_state()` puros (`{seed, floor}`).
- Ficheros: `scripts/world/dungeon_generator.gd`, `scripts/world/dungeon_test.gd`,
  `scenes/structures/dungeon.tscn`, `scenes/structures/dungeon_test.tscn`,
  `docs/dungeon.md`, `AGENTS.md`, `vault/tickets/resueltos/T-0079-interior-explorable.md`.
- Pendiente: la puerta mundoÃ¢â€ â€™mazmorra (hija + mundo oculto, o `change_scene` + autoload) y
  el estado por piso, para T-0080. F6 de Ruben sobre `dungeon_test.tscn`.

## 2026-11-24 Â· `buffy` Â· Entrada a la mazmorra desde el mundo (T-0087)

- Puerta negra placeholder (`scenes/structures/dungeon_entrance.tscn`) repartida por
  `WorldGenerator`: una fija junto al spawn del chunk 0 y una tirada por chunk (0.2),
  despuÃ©s de enemigos, monedas y decor para no mover sus posiciones.
- F sobre el Ã¡rea entra: `DungeonLayer` (`scenes/game.tscn`) oculta y pausa `map`,
  instancia `dungeon.tscn` y la salida devuelve al jugador al mismo punto, sin recargar
  la escena (vida, monedas, inventario y semilla se conservan).
- Ficheros: `scripts/world/dungeon_entrance.gd`, `scripts/world/dungeon_layer.gd`,
  `scenes/structures/dungeon_entrance.tscn`, `scripts/world_generator.gd`,
  `scenes/game.tscn`, `docs/dungeon.md`, `vault/tickets/resueltos/T-0087-entrada-mazmorra.md`.
- Pendiente F5/F6 de Ruben; guardar dentro de la mazmorra sigue siendo T-0080.

## 2026-11-24 Â· `buffy` Â· FusiÃ³n de estructuras y arte de la mazmorra (T-0088)

- Creada `test/fusion-structure` desde `main`: merge `--no-ff` de `feat/bloques-rompibles`
  (T-0074/T-0075/T-0076) y `feat/estructura-explorable` (T-0079/T-0087); conflictos en
  `world_generator.gd` (se conservan estructuras, cajas y puertas) y en bitÃ¡cora/changelog/estado.
- La mazmorra abandona `ground_tile.png`: fondo, techo y muros con ladrillo de ruinas
  (`ruin_tiles_dark.png`) y suelo de piedra (`ruin_tiles.png`), del mismo atlas 8Ã—2 que las
  estructuras; fÃ­sica de cuadro completo en suelo/muros y `Back` sin colisiÃ³n.
- Pendiente F5 de Ruben; no hay Godot CLI en la sesiÃ³n.

## 2026-11-24 Â· `buffy` Â· Bugs de la fusiÃ³n (T-0088)

- `DungeonLayer` solo ocultaba/pausaba `map`, pero la colisiÃ³n de los `TileMapLayer` sigue
  activa; la mazmorra pasa a `WORLD_OFFSET` (y âˆ’10000) y el jugador se teletransporta allÃ­.
- `ruin_tileset.tres`: la piedra clara 8 (0:1) ya tiene cuadro completo de colisiÃ³n, asÃ­ que
  las piedras del frente son sÃ³lidas. `_structure_allowed()` descarta patrones sin `tileset`
  y las piedras del frente se mueven al Ã­ndice 0 (detrÃ¡s del decor).
- `docs/world.md`/`docs/dungeon.md` corregidos; F5 pendiente (sin Godot CLI).

## 2026-11-24 Â· `buffy` Â· Interior de castillo y salida de la mazmorra (T-0089, T-0090)

- T-0090: `assets/map/structures/castle_tiles.png` (atlas 8Ã—6 de 32 px del `map.zip`)
  repinta el interior: piedra en `Back`, ladrillo en `Walls`/techo, piedra en `Floor` y
  ventanas/estandartes en la capa nueva `Decor`. `TILE_SIZE` 32, 75Ã—6 tiles, puerta de 4
  tiles y pad de 32Ã—64 px. El `.tres` del pack no trae colisiÃ³n: el TileSet se sigue
  construyendo en cÃ³digo y todas las celdas sÃ³lidas la reciben.
- T-0089: la salida calculaba los chunks con la cÃ¡mara suavizada, que sigue en la
  mazmorra tras el teletransporte. `_update_chunks()` pasa a usar la X del jugador en ese
  caso. Medido en headless a 200 000 px: 49 chunks (0..48) Ã¢â€ â€™ 5 (140 ms).
- Comprobado en headless: 0 tiles de muro/suelo sin colisiÃ³n, 42 celdas de decor y 9 ms
  por las dos plantas. Falta F5/F6 de Ruben: aspecto del castillo y salida lejana.

## 2026-11-24 Â· `buffy` Â· Mazmorra del castillo como hall de plataformas (T-0093)

- `scripts/world/dungeon_generator.gd`: sala plana sustituida por hall de 7/9 tramos en
  filas 32â€“34, huecos de 2â€“3 tiles con repisa y escalÃ³n, losas sobre huecos anchos y ruta
  alta en la sala central; fondo de piedra hasta el marco con fosas de vacÃ­o recortadas.
- El remate del suelo pasa del tile de techo `24` al `18` para que la superficie no
  muestre la franja de vacÃ­o. Ventanas cada 5 tiles y estandartes al 25/50/75 %.
- Verificado con harness de renderizado (KP3 Ã¢â€ â€™ F, semilla `20261124`, plantas 0/1) y
  capturas `vault/estructuras/platform_f0_*.png` / `platform_f1_*.png`; falta F5/F6.

## 2026-11-24 Â· `buffy` Â· T-0093 segunda pasada: sala de referencia y responsabilidades

- Rehecha la mazmorra como una sola sala de 34 Ã— 22 (tres bloques de suelo, dos fosas,
  8 ventanas, 2 estandartes y 3 plataformas de madera), con el fondo de piedra claro.
- `scripts/structures/castle/`: `CastleLayout` (datos), `CastleTiles` (atlas/colisiÃ³n),
  `CastlePainter` (capas) y `DungeonGenerator` (ciclo); `WorldGenerator`/`WorldStructure`
  intactos. La capa de madera pasa de `Floor` a `Platforms` con colisiÃ³n fina one-way.
- Probe headless KP3 Ã¢â€ â€™ F, semilla `20261124`, plantas 0/1, sin errores de script; capturas
  `hall_spawn`, `hall_overview`, `hall_left_platform`, `hall_center_floor`, `hall_f1_spawn`.
  Falta F5/F6 de Ruben.

## 2026-11-24 Â· `buffy` Â· T-0093 paredes/suelo del castillo

- Corregidas las esquinas con las piezas reales del atlas: marco y suelo
  comparten borde `20/24/19/22` y esquinas `18/21/26/23`; el canto claro queda
  fuera del ladrillo, como en la referencia.
- `resources/shaders/castle_cutout.gdshader` descarta el pÃºrpura `#423a51`;
  `Back` deja de pintar el tile `25` y `DungeonVoid` da el negro exterior y de
  las fosas.
- Chequeo headless del castillo: marco/esquinas, fosas/exterior y materiales
  correctos; captura visual del hall completo revisada. F5/F6 pendientes.

## 2026-11-24 Â· `buffy` Â· T-0093 correcciÃ³n de orientaciÃ³n y fondo

- Solo el marco que rodea la sala vuelve al canto interior: borde `24/20/22/19`
  y esquinas `28/29/27/30`. Los bloques de suelo conservan `20/24/19/22` y
  `18/21/26/23`.
- El fondo normal era el `Parallax2D` del mundo (`z = -100`), no generaciÃ³n de
  chunks: `DungeonLayer` ya los descarga. `DungeonVoid` pasa de CanvasLayer a
  `Polygon2D` en `z = -5`, encima del parallax y debajo de `Back`.
- Probe con un fondo falso magenta en `z = -100`: el hall sale con negro y no se
  ve magenta. Frame IDs y `VOID_BACKDROP` correctos; exit 0. F5/F6 pendientes.

## 2026-11-24 Â· `buffy` Â· T-0093 fondo original, sin shader

- El PNG de `castle_tiles.png` no se ha modificado. El degradado/segundo negro
  venÃ­a de `castle_cutout.gdshader`, que convertÃ­a el pÃºrpura del atlas en
  transparencia y dejaba ver otro fondo; se elimina el shader y sus materiales.
- `DungeonVoid` usa el pÃºrpura original `#423a51` en un `Polygon2D` z=-5. Los
  bordes de suelo y marco conservan su interior original, como el borde del mapa.
- Probe con parallax falso magenta: el fondo no se cuela. Sin material en las
  capas; frame IDs correctos; exit 0. F5/F6 pendientes.

## 2026-11-25 Â· `opencode-jorge` Â· RevisiÃ³n de T-0093 y T-0080 persistencia por piso

- T-0093 (de `buffy`): revisada y verificada en headless con Godot 4.7.2 (semilla
  `20261124`, plantas 0/1): colisiÃ³n completa en `Walls`, `Platforms` one-way, layout
  determinista y distinto por planta, `game.tscn`/`dungeon_test.tscn` sin errores.
  Corregidos el comentario muerto del shader y el F6 (`UILayer` en `dungeon_test.tscn`).
- T-0080 abierto y hecho: `DungeonLayer.save_state()/restore_from_save()`, secciÃ³n
  `[dungeon] state` en `save_game.gd` y llamada en `game.gd`. Guardar dentro del
  castillo conserva planta, posiciÃ³n y punto de vuelta; `run/position` y metros pasan a
  ser del mundo. Verificado headless con un probe desechable (slot 3 borrado al acabar).
  Ficheros: `scripts/world/dungeon_layer.gd`, `scripts/save_game.gd`, `scripts/game.gd`,
  `scenes/structures/dungeon_test.tscn`, `scripts/structures/castle/castle_tiles.gd`,
  `docs/dungeon.md` y `vault/`.

## 2026-11-25 Â· ContinuaciÃ³n de testeo y rediseÃ±o procedural del castillo (T-0093)

- Detectado y corregido en `dungeon_generator.gd` el error de `flushing queries` al pisar `Exit` (`exit_requested.emit.call_deferred()`), dejando `_probe_flow` con 0 errores.
- `castle_tiles.gd` / `castle_painter.gd`: aÃ±adido `SOLID_FILL` (`25`) y autotiling por 8 vecinos sobre un grid booleano `solid[x, y]` para fusionar marco, bloques adyacentes y esquinas sin huecos ni cortes negros.
- `castle_layout.gd` / `dungeon_generator.gd`: hall ampliado a 64 tiles, techo bajado a `TOP_ROW = 6` con ventanas/estandartes en `y = 8`, suelo continuo escalonado sin fosas (alternando escalones de piedra de 1 tile y subidas de 2â€“3 tiles con plataformas mÃ­nimas) y verificador BFS (`20/20` layouts alcanzables, 0 errores en Godot 4.7.2).
- Ficheros: `scripts/structures/castle/{castle_layout,castle_painter,castle_tiles,dungeon_generator}.gd`, `docs/dungeon.md`, `vault/{changelog,bitacora,estado}.md`.

## 2026-11-25 Â· `buffy` Â· VFX ambientales de Sprite Fusion (T-0093)

- Rama nueva `feat/vfx-ambiente-spritefusion` desde `test/fusion-structure` (la fusiÃ³n
  no se toca). Ficheros: `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome_particles.gd`, `assets/vfx/spritefusion/`, `docs/fx.md`,
  `docs/biomes.md`.
- Canal: el MCP de Sprite Fusion pide OAuth y la API bearer token; sin cuenta se usan
  los ZIP pÃºblicos (MIT) de `falling-leaves` y `snow`, que traen la receta en un `.ts`.
- Port a `Sprite2D` en pantalla: 80 hojas y 440 copos, fundido de 0,4 s y precarga al
  activar. Headless: ambos emisores se mueven y generan texturas vÃ¡lidas. Falta F5.

## 2026-11-25 Â· `buffy` Â· VFX: suelo, tamaÃ±o y crossfade (T-0093)

- Ruben vio tres fallos: no se posaban en el suelo, eran grandes y no habÃ­a transiciÃ³n.
  Se aÃ±ade `WorldGenerator.ambient_weight_at_world_x()` (ventana de Â±32 tiles) y
  `SpriteFusionAmbient.set_strength()`; `pixel_scale` baja a 1.
- El suelo se muestrea con `ground_y_at()` a travÃ©s de `get_canvas_transform()` cada
  0,1 s; hojas y capas cercanas de nieve descansan 1â€“5 s con fundido. Sin generador
  (mazmorra) el fondo de pantalla hace de suelo.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `scripts/world/biome_particles.gd`,
  `scripts/world_generator.gd`, `docs/fx.md`, `docs/biomes.md`, `docs/world.md`.
  Headless: reposo medido a la altura de un stub de suelo y pesos 0..1. Falta F5.

## 2026-11-25 Â· `buffy` Â· VFX anclados al mundo (T-0093, ronda 3)

- Ruben: el reposo no era como la web y las partÃ­culas debÃ­an cargarse del mundo, no del
  jugador. `biome_particles.gd` copia la transformada de cÃ¡mara en `CanvasLayer.transform`
  y el efecto usa coordenadas de mundo, generando/reciclando en el rect visible.
- Portados los suelos de las recetas: litter determinista de hojas (18 px) y ventisquero
  de nieve por ruido; `_draw()` para el drift.
- Headless: 80 hojas + litter y 440 copos, reposo/litter sobre el stub, 0 bajo el suelo.

## 2026-11-26 Â· `buffy` Â· Suelo por tile, transiciÃ³n por densidad y sangre de Sprite Fusion

- Pedido de Ruben: la nieve entre alturas no puede formar diagonales, los VFX no se
  transparentan en la frontera de biomas y falta la sangre de Sprite Fusion.
- `spritefusion_ambient.gd`: el suelo se muestrea por tile de 16 px, el ventisquero pinta
  bandas completas de 1â€“3 px y hojas/copos se posan en la fila del bloque; fuera el tween
  de alfa.
- `WorldGenerator.ambient_share_at_world_x()`: cuota 0..1 por tile con la ventana de
  transiciÃ³n del terreno (cacheada). Es la probabilidad de que salga cada partÃ­cula; el
  litter y la deriva usan la misma tirada, asÃ­ que el clima se aclara bloque a bloque.
- `scripts/fx/spritefusion_blood.gd`: port de la receta MIT `blood` (hebras, chorro, niebla,
  goteo y costras de 6 s) sobre `blood_color`; `fx.enemy_death()` mantiene su firma.
- Sin Godot en esta sesiÃ³n: F5 pendiente de diagonales, frontera y sangre.

## 2026-11-26 Â· `buffy` Â· Hojas: tamaÃ±o, precarga y lluvia bajo los Ã¡rboles (T-0093 ronda 5)

- Ruben: hojas demasiado grandes; al correr no veÃ­a hojas delante y aparecÃ­an de golpe.
- `spritefusion_ambient.gd`: 108 hojas a 0,75 px, margen de generaciÃ³n/reciclado de
  Â±260 px con `GROUND_MARGIN` 360 (suelo y cuota de bioma tambiÃ©n fuera de vista),
  deriva propia por hoja y 55 % de las hojas bajo copas de Ã¡rboles vivos.
- `world_generator.gd`: los `tree` vivos entran en el grupo `decor_tree` (el muerto no);
  el ambiente lee corona y `tint_color` para teÃ±ir esas hojas como el Ã¡rbol.
- Sin Godot en esta sesiÃ³n: F5 pendiente de tamaÃ±o, precarga y lluvia bajo copas.

## 2026-11-26 Â· `buffy` Â· Castillo de 3 a 10 plantas y subida por la puerta (T-0095)

- Ruben: los castillos van de 3 a 10 plantas y se sube al pasar la puerta, con 50 % por
  planta desde la 3 mientras exista la anterior.
- `dungeon_generator.gd`: `max_floors` 10 y `_step_forward()` diferido; la puerta
  reconstruye la planta siguiente y emite `floor_changed(floor)`; en la Ãºltima emite
  `exit_requested` y deja el castillo.
- `dungeon_layer.gd`: funde a negro, teletransporta al nuevo `spawn_point` y vuelve;
  `dungeon_test.gd` sube con la puerta en F6. El guardado por planta no cambia.
- Sin Godot en esta sesiÃ³n: F5/F6 pendientes de recorrer el castillo completo.

## 2026-11-26 Â· `buffy` Â· Vuelta al hall de tres bloques, sangre radial y hojas estables (T-0093 ronda 6, T-0094)

- Ruben: los bloques escalonados tipo Minecraft hicieron mÃ¡s mal que bien. `CastleLayout`
  vuelve a 34Ã—22 con tres bloques (filas 12â€“17) y dos fosas de 3 tiles con repisas de
  madera, 8 ventanas y 2 estandartes. `CastlePainter` pinta de forma explÃ­cita, sin
  autotiling de 8 vecinos, y el ladrillo queda solo en la cara superior de los bloques
  (`20/24/19/22`, esquinas `18/21`); laterales y fondo son piedra `41`.
  `DungeonGenerator.width_tiles` vuelve a 34.
- Sangre: `fx.enemy_death()` pasa direcciÃ³n `0` a `SpriteFusionBlood`; la muerte usa una
  explosiÃ³n radial (72 gotas base Ã—1,6, 20 de anillo y 10 puffs, 360Â° y mÃ¡s lenta) en vez
  del chorro lateral aleatorio.
- Hojas: `_pick_spawn_x()` hace una tirada uniforme y una sola comprobaciÃ³n de cuota por
  partÃ­cula (el 0..1 es la probabilidad; si falla queda oculta 5â€“9 s, un ciclo). Al
  detectar un salto de cÃ¡mara,
  `_scatter()` rellena la vista a alturas aleatorias y sin copas, en vez de dejar caer
  todas desde arriba; `_pick_canopy()` reparte las copas por turnos.
- Docs: `docs/dungeon.md`, `docs/fx.md`, `docs/world.md`, `docs/decor.md`.
  Tickets T-0093 (ronda 6) y T-0094, changelog y estado. Sin Godot en esta sesiÃ³n: F5
  pendiente del hall, la sangre y las hojas.

## 2026-11-26 Â· `buffy` Â· Hojas interactivas y ajustes VFX (T-0096)

- Ruben: todas las copas deben soltar hojas, los ajustes deben poder quitarlas, las hojas
  se mueven al pasar/correr/golpear, el litter gana vida al tocarlo, la retirada es pÃ­xel a
  pÃ­xel y las fÃ­sicas VFX se pueden desactivar.
- `spritefusion_ambient.gd`: fuera el 55 % de copas (turnos tambiÃ©n en la siembra y el
  re-scatter), impulsos por `hurt_rect()` de jugador/enemigos, `attack_rects()` levanta las
  hojas de la hitbox, litter de 18â€“34 s +5 s al tocarlo y `leaf_dissolve.gdshader` por
  texel. `scripts/vfx_settings.gd` (autoload) + filas del `SettingsPanel`.
- `player.gd`/`enemy_base.gd`: `hurt_rect()`, `attack_rects()`, `is_attacking_now()` y
  grupo `enemies`. Docs: `docs/fx.md`, `docs/decor.md`, `docs/world.md`, `docs/ui.md`.
- Sin Godot en esta sesiÃ³n: F5 pendiente de interacciones, disoluciÃ³n y ajustes.

## 2026-11-26 Â· `buffy` Â· Subida automÃ¡tica y borde del manto (T-0097)

- Ruben: la subida automÃ¡tica funciona casi siempre pero a veces se rompe; las partÃ­culas
  deben tener transiciÃ³n de cantidad y el manto de nieve no debe cortarse en vertical.
- `player.gd`: el sondeo de escalÃ³n usa la distancia real del frame (mÃ­nimo 3 px) y exige
  2 px de apoyo bajo los pies elevados; asÃ­ no falla al correr ni sube a salientes vacÃ­os.
- `world_generator.gd`: `ambient_amount_at_world_x()` da la cuota gradual de partÃ­culas y
  `ambient_density_at_world_x()` mezcla la densidad del bioma; `ambient_share_at_world_x()`
  queda como borde duro del manto. `spritefusion_ambient.gd` guarda `_cover_world` y
  `_snow_cover_columns()` prolonga cada borde por terreno llano hasta un cambio de altura.
- Docs: `docs/player.md`, `docs/world.md`, `docs/fx.md`, `docs/biomes.md`; T-0097,
  changelog, estado y roadmap. Sin Godot en esta sesiÃ³n: F5 pendiente. Sin commit.

## 2026-11-26 Â· `buffy` Â· RectÃ¡ngulos de ataque espejados (T-0098)

- Ruben pasÃ³ 3974 errores del debugger: `spritefusion_ambient.gd:895 @ _lift_rect()`
  rechazaba `Rect2` con tamaÃ±o negativo. Los puntos 881/895 son los `has_point()` de hojas
  y litter, no el manto de nieve.
- Causa: `EnemyBase._collision_rect()` multiplicaba el tamaÃ±o por
  `global_transform.get_scale()`; `attack_range` cuelga de `flip_pivot`, que vale
  `scale.x = -1` al mirar a la izquierda. `Player._shape_rect()` tenÃ­a el mismo patrÃ³n
  latente.
- Fix: tamaÃ±o/radio con `absf` en ambos lados y `Rect2.abs()` defensivo al entrar en
  `_lift_rect()`. Docs: `docs/fx.md`; ticket T-0098, changelog, estado y roadmap. Sin
  Godot en esta sesiÃ³n: F5 pendiente de repetir el combate y ver el contador a cero.

## 2026-11-26 Â· `buffy` Â· ConsolidaciÃ³n de ramas y worktree (T-0098)

- El trabajo de VFX, castillo, subida automÃ¡tica y rectÃ¡ngulos queda en
  `feat/castillo-plantas-3-10`; el commit de cÃ³digo `694e6d2` se subiÃ³ a `origin` y `main`
  se actualizÃ³ a `origin/main`.
- Limpieza local: borradas 13 ramas ya fusionadas. Limpieza remota: borradas 6 ramas ya
  contenidas en `origin/main`. Se conservan `refactor/world-split` y
  `feat/enemigos-demon-toad-werewolf` porque no estÃ¡n fusionadas, y `origin/feat/vfx-suelo`
  porque su PR #12 sigue abierto.
- El worktree `GodotSintesi-vfx` tenÃ­a cambios antiguos sin commitear; se guardaron en
  `stash@{0}` y luego se retirÃ³ el worktree. No se descartÃ³ nada.
- Push verificado: `ff2d986..694e6d2` en `origin/feat/castillo-plantas-3-10`; el credential
  manager necesitÃ³ `GCM_INTERACTIVE=Never` porque el modo interactivo se quedaba colgado.

## 2026-11-26 Â· `buffy` Â· Subida automÃ¡tica: primera colisiÃ³n y apoyo en destino (T-0097)

- Ruben: la subida automÃ¡tica funciona cada vez menos; probar con KP5, KP9 y D mantenida.
- El arnÃ©s headless reprodujo el fallo a 1Ã—: la comprobaciÃ³n de apoyo miraba bajo la
  posiciÃ³n actual, donde el suelo ya no estÃ¡ al elevar el cuerpo. A 16Ã—/32Ã— el sondeo
  ademÃ¡s veÃ­a el segundo escalÃ³n de una escalera y rechazaba el primero.
- `scripts/player.gd:_try_step_up()` ahora busca la primera colisiÃ³n del recorrido, sube
  solo ese escalÃ³n, comprueba hueco y apoyo en el destino, anula `velocity.y` y, si el
  contacto cae en el lÃ­mite del frame, espera al siguiente para no quedar nivelado con
  la cara del escalÃ³n.
- VerificaciÃ³n: 60/60 casos sintÃ©ticos (8/16 px, anchos/estrechos/encadenados, 1Ã—â€“64Ã—) y
  `game.tscn` real (semilla 12345) avanzando 898/2.739/3.328/3.579 px a 1Ã—/16Ã—/32Ã—/64Ã—
  sin errores de fÃ­sica. Arneses temporales retirados; F5 visual pendiente.
- Docs: `docs/player.md`, `docs/world.md`; ticket T-0097, changelog y estado.

## 2026-11-27 Â· `buffy` Â· Estructuras de sprite al fondo y castillo a 8 tiles

- Abierto T-0099 en `feat/estructuras-detras-castillo-grande`, sacada de `main` tras fusionar los PR #12 y #13.
- `WorldStructure.z_index` pasa a `-1` por defecto: tiendas y puerta del castillo detrÃ¡s del suelo y del jugador (el `player` va antes que `map` en `game.tscn`, asÃ­ que a `z_index` 0 se pintaban encima de Ã©l).
- Las estructuras `scene` escalan con `size_tiles`/`pixel_size`; tienda hundida 6 px; castillo de 4 a 8 tiles (128 px) con `flatten_ground`.
- Ficheros: `scripts/world/structure.gd`, `scripts/world_generator.gd`, `resources/world/structures/{tent_test,tower_test}.tres`, `docs/world.md`, `docs/dungeon.md`.
- F5 pendiente: orden de dibujo y escala nuevos.

## 2026-11-27 Â· `buffy` Â· Puertas negras y contenido del castillo (T-0100)

- ContinuaciÃ³n de T-0099 en la misma rama. `dungeon.tscn` gana `Leave` (detrÃ¡s del spawn) y las dos puertas pasan a negro; el generador ya no escucha `body_entered`, se usa F dentro de 56 px con prompt `F: enter` / `F: exit`.
- Cada planta trae 3 cajas rompibles Ã—2, 6 monedas y 3 arqueros con RNG derivado de semilla y planta; todo cuelga de `Contents`, que se vacÃ­a en cada `start()`.
- Ficheros: `scenes/structures/dungeon.tscn`, `scripts/structures/castle/dungeon_generator.gd`, `docs/dungeon.md`.
- F5 pendiente: puertas, prompt y contenido sin ver.

## 2026-11-27 Â· `buffy` Â· Tienda del mercader (T-0078)

- T-0078 sale de `bloqueado` tomando el recorte que el planning ya preveÃ­a: moneda = `current_coins`, stock fijo de 3 consumibles distintos, precio derivado de las stats y sin recompra. La zona segura queda fuera.
- Arte nuevo: `assets/map/structures/merchant_stall.png` (96Ã—96 con alfa) generado a partir de la referencia de RubÃ©n, con clave de magenta, recorte, downscale y cuantizaciÃ³n.
- Ficheros: `scenes/shop/merchant.tscn`, `scripts/world/merchant.gd`, `scripts/ui/shop_screen.gd`, `resources/world/structures/shop_test.tres`, `scripts/world_generator.gd`, `resources/world/biomes/{pradera,bosque_rojo}.tres`, `docs/shop.md`, `docs/world.md`, `AGENTS.md`.
- F5 pendiente: el PNG necesita importarse en el editor antes de que la escena cargue la textura.

## 2026-11-27 Â· `buffy` Â· HUD de debug fuera, hojas del arbusto con profundidad y puertas del castillo (T-0107, T-0108, T-0109)

- Ruben manda una captura con la lÃ­nea de debug abajo y con el arbusto demasiado cargado. El
  interruptor de T-0005 solo apagaba los Ã­tems de prueba: `DebugTools` seguÃ­a montando el
  `DebugHint` y leyendo el numpad. Ahora `enabled` (default `false`, fijado en `game.tscn`) no
  crea label, no escucha input y deja `Engine.time_scale` en 1.
- Hojas: 4 al entrar y 9 al salir (antes 7/18), reparto del 45 % detrÃ¡s vÃ­a `map/behind_leaves`
  (ambiente sin lluvia, `burst_z = 0`, dibujado tras el terreno y antes de los chunks), la parte
  de detrÃ¡s nace en el jugador y `burst_force` sube a 112 con mÃ¡s recorrido lateral.
- Puertas: el bucle de bloques del hall podÃ­a dejar 6 columnas sin suelo antes del marco
  derecho y la puerta de salida (columna 59) quedaba sobre el hueco, con `_top_at()` cayendo al
  respaldo `MAX_BLOCK_TOP`. `_cover_interior()` estira el Ãºltimo bloque hasta `interior_end + 1`.
- Ficheros: `scripts/debug_tools.gd`, `scripts/world/decor_prop.gd`,
  `scripts/world/spritefusion_ambient.gd`, `scripts/structures/castle/castle_layout.gd`,
  `scenes/game.tscn`, `README.md`, `docs/fx.md`, `docs/decor.md`, `docs/player.md`,
  `docs/dungeon.md`.
- F5 pendiente: no se ha visto ninguna de las tres cosas en el editor.

## 2026-11-27 Â· `buffy` Â· Ajustes de verdad, idioma y debug desde el panel (T-0101, T-0107, T-0102)

- Ruben: "acaba los tickets 101-104, aÃºn no he visto los ajustes", y despuÃ©s: "no borres las
  herramientas de debugging, devuÃ©lvemelas; que se activen o desactiven en los ajustes".
- Nuevo `scripts/game_settings.gd` (`class_name GameSettings`, singleton perezoso sin
  autoload para que el editor abierto no rompa el parseo): `[video]` (VSync, FPS, calidad),
  `[language]` (diccionario EN/ES + `locale_key`/`localize_tree`), `[input]` (remapeo de
  `movement`, `interact`, `inventory` y `use_slot_1..3`, con `Reset keys`) y `[debug]`.
- `SettingsPanel` reescrito a dos columnas (vÃ­deo / idioma+controles) con fila **Debug
  tools**; `DebugTools._set_active()` engancha `debug_tools_changed` para encender y apagar
  el aviso y el numpad en caliente. Sin ticket de borrado.
- T-0102: `_close_dungeon()` saca el castillo del Ã¡rbol antes de liberarlo y
  `_restore_world_view()` devuelve al jugador al suelo si la vuelta quedÃ³ en el cielo, quita
  el smoothing de cÃ¡mara y repite `refresh_chunks()` si el chunk falta.
- Verificado con `--check-only` en los 15 scripts tocados y un probe headless desechable:
  panel, traducciones ES/EN, remapeo/reset contra `InputMap`, `particle_scale` 0.5/1.0 y
  `DebugHint` creado/eliminado con la casilla. `user://settings.cfg` restaurado (solo quedÃ³
  `locale` devuelto a `en`). **F5 pendiente** de todo lo visual.
- Afectados: `scripts/game_settings.gd`, `scripts/ui/settings_panel.gd`,
  `scenes/ui/settings_panel.tscn`, `scripts/debug_tools.gd`, `scripts/world/dungeon_layer.gd`,
  `scripts/world/{biome_particles,spritefusion_ambient,merchant}.gd`, `scripts/fx.gd`,
  `scripts/player.gd`, `scripts/passive_ui.gd`, `scripts/structures/castle/dungeon_generator.gd`,
  `scripts/ui/{main_menu,pause_menu,death_screen,shop_screen}.gd`, escenas de menÃº/pausa/
  muerte/inventario, `README.md`, `docs/ui.md`, `docs/player.md`, `docs/dungeon.md`.

## 2026-11-27 Â· `buffy` Â· El castillo, escena vacÃ­a de verdad (T-0102) y su sangre (T-0110)

- Ruben: al teletransportarse con el debug dentro del castillo se seguÃ­a viendo el mundo
  anterior paralizado, y la sangre atravesaba o desaparecÃ­a en los tiles del hall.
- **Mundo congelado**: KP4/KP6 llamaban a `WorldGenerator.refresh_chunks()`. `process_mode`
  desactivado no frena una llamada directa, asÃ­ que los chunks se reconstruÃ­an alrededor del
  origen y, a `z = 0` frente a las capas `-1..-4` del hall, se pintaban encima. Cerrojo
  `_unloaded` + `resume_streaming()` en `WorldGenerator`, grupo `dungeon` en el generador y
  `DebugTools` tomando la altura de `DungeonGenerator.ground_y_at()`; KP3/KP0 mudos dentro.
- **Sangre**: `SpriteFusionBlood._ground_y()` usaba la altura analÃ­tica del mundo ya
  descargado. Ahora lanza un rayo en la capa de fÃ­sica 1 (512 px abajo, cacheado por columna de
  16 px) y solo cae en `ground_y_at()` fuera del castillo.
- Probe headless desechable (borrado): semilla 12345, `ground_y_at(300) = 512`, primera costra
  en `y = 512`. `--check-only` verde en los cinco scripts tocados. **F5 pendiente.**
- Afectados: `scripts/world_generator.gd`, `scripts/world/dungeon_layer.gd`,
  `scripts/structures/castle/dungeon_generator.gd`, `scripts/debug_tools.gd`,
  `scripts/fx/spritefusion_blood.gd`, `docs/dungeon.md`, `docs/fx.md`, T-0102 y T-0110.

## 2026-11-27 Â· `buffy` Â· Atlas del desierto (T-0111)

- Ruben pasa `~/Baixades/tileset dessert.png` (1398 Ã— 705) y pide aÃ±adirlo adaptando la textura
  a la resoluciÃ³n del juego, sin tocar jamÃ¡s el original.
- Medido: 4 columnas Ã— 2 filas de piezas de ~290 px (marco hueco, marco con repisa, medio
  marco, cruz y barra de 98 px), exportadas a ~9Ã— y con bordes suaves. La fila 2 no es copia
  exacta: es otro sombreado, asÃ­ que se queda.
- Nuevo `assets/map/structures/dessert_tiles.png`: 416 Ã— 192 (13 Ã— 6 tiles de 32), cada pieza
  reescalada por altura a 96 px con LANCZOS y apoyada en el borde inferior de su celda (3 Ã— 3
  tiles, la barra 1 Ã— 3). Es la misma unidad que `castle_tiles.png` y `merchant_stall.png`.
- `--headless --import` genera el `.import` sin tocar escenas; probe desechable: la textura
  carga a 416 Ã— 192. **Sin conectar**: falta destino (estructura del desierto, variante del
  castillo o prop).
- Afectados: `assets/map/structures/dessert_tiles.png(.import)`, `docs/world.md`, T-0111.

## 2026-11-27 Â· `buffy` Â· Suelo sÃ³lido, hojas y transiciÃ³n de New Game (T-0112)

- Ruben: cajas del castillo demasiado grandes; altura/ruido afectando a sangre, monedas y
  objetos (volando o enterrados); hojas/nieve amontonadas arriba al correr; nada debe quedarse
  dentro del suelo; primeros frames de New Game raros; arbustos solo al entrar y menos; las
  hojas no se borran, agotan su vida.
- Causa raÃ­z de los drops enterrados: `EnemyBase._spawn_pickup` usaba Â±15 px alrededor de los
  pies (que es el origen del enemigo) y la caja soltaba dentro de su propio collider;
  `ItemPickup` se rendÃ­a y se quedaba flotando.
- Nuevo `GroundProbe` (capa 1) con `rest_surface()`: si el rayo desde el punto nace dentro de un
  sÃ³lido, se busca la superficie desde arriba y el cuerpo se teletransporta encima.
- `FallIntro` pasa a cÃ¡mara fija en el punto de aterrizaje y arranque por encima del encuadre;
  menÃº con el offset real del jugador; sin nieve en el prado desde el primer frame.
- Ficheros: los del ticket T-0112. F5 de Ruben pendiente.

## 2026-12-01 Â· `buffy` Â· Atlas del desierto a pixel-art (T-0111)

- Ruben: el atlas del desierto se ve medio borroso, quiere propiedades de pixel-art (misma
  altura/ancho, que encaje con el cÃ©sped) y que siga pareciendo el original. Mantener el
  original por si acaso.
- Medido: 14 175 colores opacos y 11 836 pÃ­xeles semitransparentes en 416 Ã— 192. El borroso es
  del propio reescalado LANCZOS del paso anterior, no del `.import` (el proyecto ya usa
  `default_texture_filter=0`, nearest).
- Arreglo sin reescalar, para no mover una geometrÃ­a ya validada: alfa con corte en 128 (cero
  antialias) y paleta de 22 tonos por frecuencia con distancia Manhattan mÃ­nima de 13 y mapeo
  al tono mÃ¡s cercano, sin tramado.
- Comprobado: mismos 416 Ã— 192 (13 Ã— 6 tiles de 32), los mismos 62 547 pÃ­xeles opacos y cada
  pieza sigue a tope del borde inferior de su celda. Comparativa a 2Ã— original/limpio revisada
  a ojo; el original de `~/Baixades` no se toca y la versiÃ³n suave se recupera de `d42df1e`.
- Afectados: `assets/map/structures/dessert_tiles.png`, `docs/world.md`, T-0111.

## 2026-12-01 Â· `buffy` Â· Atlas del desierto a resoluciÃ³n de terreno (T-0111)

- Ruben aclara que no son estructuras: reemplazarÃ¡n el cÃ©sped/tierra del bioma del desierto, y
  quiere los bloques a la misma resoluciÃ³n que el terreno. El suelo se pinta a 16 px
  (`TILE_SIZE = 16`, `ground_tile.png` 48 Ã— 64 = 3 Ã— 4 tiles de 16), asÃ­ que las celdas de
  32 px eran justo el doble.
- Nueva variante `assets/map/tile/desert_ground_tiles.png`: 208 Ã— 96 (13 Ã— 6 celdas de 16),
  piezas de 48 Ã— 48 (3 Ã— 3 tiles) y barra de 16 Ã— 48, misma paleta de 22 tonos y alfa binario.
  Se obtiene partiendo cada bloque de 2 Ã— 2 (opaco con 2 de 4 pÃ­xeles, color = tono de paleta
  mÃ¡s cercano a la media).
- El de 32 px se queda intacto en `assets/map/structures/dessert_tiles.png` porque a Ruben le
  gusta; el `.import` nuevo lo generÃ³ el editor al importar. Revisado a 8Ã— junto a
  `ground_tile.png`: repisas doradas y marcos siguen legibles. Falta decidir cuÃ¡l entra en el
  `TileSet` del desierto.
- Afectados: `assets/map/tile/desert_ground_tiles.png(.import)`, `docs/world.md`, T-0111.

## 2026-12-01 Â· `buffy` Â· Segunda pasada del atlas de suelo del desierto (T-0111)

- Ruben: la variante de 16 px "se ve como medio borroso", quiere el mismo tipo de limpieza que
  se hizo con la lÃ¡mina grande.
- Causa: cortar los bloques de 2 Ã— 2 por media inventa tonos intermedios y, a 16 px, la veta de
  piedra del original se queda en ruido de un pÃ­xel: 22 tonos en rampa continua (23,9 % de los
  vecinos con diferencia pequeÃ±a).
- Ahora se toma el tono **dominante** de cada bloque de 2 Ã— 2 (opaco con 2 de 4; empates al mÃ¡s
  cercano a la media) y la paleta se colapsa a tonos separados â‰¥ 45, con dos pasadas de
  despeckle: **9 tonos planos**, alfa binario y misma geometrÃ­a (208 Ã— 96, 15 768 pÃ­xeles
  opacos, cada pieza a tope de su celda).
- Revisado a 20Ã— en la esquina de la primera pieza junto a la versiÃ³n promediada. Queda al lado
  de `ground_tile.png` (11 tonos) y `grass_tile_gray.png` (6). El de 32 px sigue intacto.

## 2026-12-01 Â· `buffy` Â· Bioma del desierto y cielo por bioma (T-0113)

- Ruben: haz el tilemap del desierto y crea el bioma. El desierto no tendrÃ¡ cÃ©sped que cambie de
  color, pero con color igualmente para conectar la transiciÃ³n; cielo propio por bioma (nueva
  propiedad global, se pueden tocar los anteriores); las montaÃ±as de fondo ya las colorea Ã©l.
- Medido sobre la lÃ¡mina de 16 px: la **fila 0** (repisa dorada) y la **fila 2** (base de roca)
  son las Ãºnicas sÃ³lidas de lado a lado; la fila 1 lleva el hueco del marco. De ahÃ­ que el
  desierto use `ground_surface_row = 0` y `ground_fill_row = 2` en su propio TileSet.
- Nuevos campos en `Biome` (`sky_color`, `ground_tile_set`, `ground_surface_row`,
  `ground_fill_row`, `has_grass`), filas por parÃ¡metro en `WorldChunk.paint()`,
  `WorldGenerator.sky_color_at_world_x()` con canal `"sky"` y `DayNightCycle._biome_sky()`.
- El TileSet del desierto copia los polÃ­gonos de fÃ­sica del suelo actual, asÃ­ que la colisiÃ³n no
  cambia; el arte sÃ­ cambia por chunk (un `TileMapLayer` tiene un solo `TileSet`).
- Aviso: el nodo del generador se llama `map`, no `world`; `world_path` apunta a `../map` y hay
  respaldo que busca el nodo por mÃ©todo.
- Comprobado: `--check-only` verde en los cuatro scripts y probe headless de pintado (21 celdas,
  filas 0/2, 0 rects de cÃ©sped). F5 pendiente.

## 2026-12-01 Â· `buffy` Â· Trampa: el editor deja `game.tscn` con `= null`

- Al probar el desierto en F5: `Cannot call method 'instantiate' on a null value` en
  `WorldGenerator._load_chunk`. Causa: el editor, con `game.tscn` abierto, guardÃ³ la escena
  mientras `world_generator.gd` cambiaba en disco y escribiÃ³ **57 lÃ­neas `= null`** en el nodo
  `map` (`chunk_scene = null`, `biomes = null`, `tile_atlas_origin = null`â€¦): el generador se
  quedaba sin escena de chunk.
- Arreglo: `git checkout -- scenes/game.tscn`. Verificado con un probe que instancia la escena
  sin ejecutar `_ready`: `chunk_scene` resuelto y `biomes` con los cuatro, el desierto incluido
  (sin cÃ©sped, filas 0/2, cielo de arena). `solid_tile_set`/`grass_tile_set` vacÃ­os en ese punto
  es normal: los rellena en `_ready` desde `solid_map_layer`/`grass_map_layer`.
- Regla prÃ¡ctica: tras tocar `world_generator.gd`, **recargar el proyecto en el editor** antes de
  guardar `game.tscn`; si aparece con `= null`, revertirlo y no commitearlo (mirar
  `grep -c "= null" scenes/game.tscn`).

## 2026-12-01 Â· `buffy` Â· LÃ­neas horizontales en el suelo del desierto (T-0113)

- Ruben: el suelo del desierto tiene "lÃ­neas extraÃ±as que lo separan horizontalmente" (su
  captura mostraba una lÃ­nea dorada con punteado cada 16 px).
- Causa: la fila 2 de la lÃ¡mina es la **base del marco**, asÃ­ que al usarla como relleno se
  repetÃ­a su borde inferior en cada tile, y ademÃ¡s metÃ­a pÃ­xeles transparentes (el punteado).
- Arreglo solo de arte, sin tocar cÃ³digo: la fila 2 de `assets/map/tile/desert_ground_tiles.png`
  pasa a ser relleno macizo con el propio material â€” izquierda = muro de ladrillo + cuerpo,
  centro = cuerpo liso, derecha = cuerpo + muro, con los huecos rellenados desde el pÃ­xel opaco
  mÃ¡s cercano. Mapa de pÃ­xeles comprobado antes y despuÃ©s: 0 transparentes y 0 dorados en esa
  fila; montaje de superficie + 3 filas de relleno revisado sin lÃ­neas.
- La lÃ¡mina de 32 px de `structures/` no se toca. El cuerpo queda liso (negro de la paleta): si
  se quiere veta de ladrillo dentro, es otro paso.

## 2026-12-01 Â· `buffy` Â· Reclamo el refactor de `world_generator.gd` (T-0114)

- Ticket `vault/tickets/pendientes/T-0114-refactor-world-generator-en-modulos.md`, estado
  `en-curso`, dueÃ±o `buffy`. **Nadie mÃ¡s toca** `scripts/world_generator.gd` ni los `world_*.gd`
  nuevos mientras estÃ© asÃ­; al acabar lo paso a `revision`.
- Inventario de usos externos (regla 3): el generador se busca con
  `get_first_node_in_group("world_generator")` desde `debug_tools`, `fx`, `spritefusion_ambient`,
  `spritefusion_blood`, `dungeon_layer` y `werewolf`. Casi todo entra por `call`/`has_method`, con
  dos excepciones: `day_night` llama `sky_color_at_world_x` directo y `dungeon_layer` escribe
  `process_mode`. NingÃºn miembro privado se usa desde fuera.
- Plan por fases en el ticket: Fase 0 golden headless (seeds 1, 12345, 987654) y despuÃ©s
  Biomes â†’ Terrain â†’ Persistence â†’ Spawns/Decor/Structures/ChunkBuilder â†’ Streamer â†’ limpieza,
  un commit por fase y golden en verde antes de seguir.

## 2026-12-01 Â· `buffy` Â· Refactor del generador en mÃ³dulos (T-0114)

- `scripts/world_generator.gd` pasa de 1834 a ~500 lÃ­neas: fachada con los exports, `_ready`,
  spawn, `ground_y_at`, `chunk_at_world_x`, `next_structure_x`, `_keep_player_inside_world`,
  `_update_biome_tint` y la API pÃºblica delegando. Ocho mÃ³dulos `RefCounted` en `scripts/world/`:
  `WorldBiomes`, `WorldTerrain`, `WorldPersistence`, `WorldDecor`, `WorldSpawns`,
  `WorldStructures`, `WorldChunkBuilder` y `WorldChunkStreamer`, con dependencias por constructor.
- Refactor puro comprobado, no "a ojo": `tools/world_golden_test.gd` congela las seeds 1, 12345
  y 987654 (chunks 0..30 y muestreo del mundo) en `tools/golden/` y quedÃ³ en verde tras cada fase;
  al cerrar, un digest de `game.tscn` headless comparado contra `94c95bd` en un worktree saliÃ³
  **idÃ©ntico**.
- Sorpresa del proceso: `DayNightCycle` pide `sky_color_at_world_x()` en **su** `_ready`, antes
  del generador, asÃ­ que `WorldBiomes` se construye de forma perezosa y `_ready` solo re-siembra
  el ruido. Eso dejÃ³ a la vista un bug **previo**: el primer run de bioma se decide con seed 0
  porque en ese momento `_seed` aÃºn no existe. Se conserva tal cual (refactor puro) y queda
  apuntado en `REFACTOR_NOTES.md` para tratarlo aparte.
- TambiÃ©n anotado y sin tocar, a peticiÃ³n: `edge_right_next` usa la altura analÃ­tica sin clamp.

## 2026-12-01 Â· `buffy` Â· Filtro de pantalla, montaÃ±as de arena y clima de arena (T-0115)

- Ruben: filtro amarillo y ondulaciÃ³n de calor en el desierto ("menos HUD"), frÃ­o azulado y
  borde mÃ¡s azul en la nieve, montaÃ±as del desierto en tonos arena y un FX de arena copiado del
  de nieve, siempre por encima de los tiles de arena.
- DiseÃ±o: tres propiedades nuevas en `Biome` (`screen_tint`, `screen_edge_color`,
  `screen_wobble`), mezcladas en `WorldBiomes.screen_filter_at_world_x()` con la misma ventana
  que el tinte del suelo y cacheadas por tile. `biome_screen_filter.gd` es un `CanvasLayer` 7
  con un `ColorRect` a pantalla completa y shader de textura de pantalla (multiply, halo radial
  y ondulaciÃ³n de 1 px entera). EstÃ¡ por debajo de `UILayer` (10) a propÃ³sito y se esconde con
  el castillo abierto para que la sala no herede la bruma del desierto.
- Arena: `SpriteFusionAmbient.effect = "sand"` reutiliza la receta de nieve (mismos 260/150/30
  y velocidades) con `_weather_colors()` y `SAND_DRIFT_HEX`; `biome_particles.gd` crea el
  tercer emisor y lo engancha a calidad y a Enhanced VFX physics. La capa 5 ya dibuja sobre el
  terreno, asÃ­ que la capa de arena queda encima de los tiles del desierto.
- Sorpresa del probe: `ambient_amount_at_world_x()` cacheaba `snow` en el slot 1 y **todo lo
  demÃ¡s en el 0**, asÃ­ que `leaves` y `sand` compartÃ­an entrada y se respondÃ­an la una a la
  otra. Con el emisor de arena eso habrÃ­a puesto arena en el prado y apagado las hojas. Ahora
  `_ambient_key()` da un slot por nombre. Medido tras el arreglo: capa de arena 95/95 columnas
  en el desierto, 0 en prado y nieve, `max_share` 0,4.
- Comprobado: `--check-only` verde en los seis scripts; probe headless con `xvfb-run` y
  `--rendering-driver opengl3` (compila el shader de verdad) que instancia `game.tscn`, mueve al
  jugador al desierto y lee los parÃ¡metros del material: `tint (1, 0.92, 0.66, 0.5)`,
  `wobble 0,6`, nodo en capa 7 y visible; en el prado, identidad. Golden del generador PASS en
  las tres seeds. **F5 pendiente**: no se ha visto el filtro ni la arena renderizados a ojo.
- Afectados: `scripts/world/biome.gd`, `scripts/world/world_biomes.gd`,
  `scripts/world_generator.gd`, `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome_particles.gd`, `scripts/world/biome_screen_filter.gd`,
  `scenes/game.tscn`, `resources/world/biomes/{desierto,nieve}.tres`, `docs/biomes.md`,
  `docs/fx.md`, `docs/world.md`.

## 2026-12-01 Â· `buffy` Â· Segunda pasada de colores del desierto (T-0115)

- Ruben: "no me convencen los colores de prÃ¡cticamente nada, el cielo es demasiado amarillento,
  quiero que no haya nieve y la arena esta no se regenere, que tenga exactamente el mismo color
  que el de las tiles... las montaÃ±as que se parezcan muchÃ­simo mÃ¡s a la arena". DejÃ³ una
  captura en la raÃ­z del proyecto: cielo mostaza tupido, montaÃ±a marrÃ³n con manchas verde-oliva,
  pinos casi negros y motas blancas de arena que parecÃ­an nieve.
- MÃ©todo: medir el arte en vez de inventar tintes. `desert_ground_tiles.png` (filas 0â€“2 de la
  superficie) usa `#f0b858` 60 %, `#ffd57c` 17 %, `#985a24` 10 %, `#be8347` 6,5 % y `#a96f37` 5 %,
  y eso es exactamente lo que pinta ahora la franja de arena. La piedra de la montaÃ±a
  (`#a19493`/`#b8acab`/`#6b6c7a`) con `rock_color` `(1.35, 1.12, 0.78)` da
  `#d9a673`/`#f8c185`/`#90795f`; los pinos (`#747474`/`#5c5c5c`) con `forest_color`
  `(1.45, 1.18, 0.72)` dan `#a88851`/`#856c41` (dunas).
- Problema encontrado al medir el frame: la capa de vegetaciÃ³n de la montaÃ±a (`Sprite2DGreen`,
  grises 211/172) comparte tinte con los pinos, asÃ­ que con `forest_color` alto salÃ­a en crema
  `#fff794` (34 % de una fila): parecÃ­a nieve. Nuevo canal `Biome.vegetation_color` +
  `vegetation_tint_paths` en el generador, con alfa 0 = usa `forest_color` (prado y bosque rojo
  intactos). El desierto la deja en `(0.95, 0.72, 0.44)` â†’ `#c8975a`.
- La arena ya no cae ni se recicla: `effect = "sand"` no construye ningÃºn sprite; solo la franja
  estÃ¡tica sobre el suelo (1â€“3 px, huecos y granos por hash, motas sueltas), sin huellas del
  jugador. Determinista por columna, asÃ­ que caminar no la "regenera".
- Verificado con el frame de verdad (xvfb + `--rendering-driver opengl3`) muestreando bandas:
  cielo `#9ec5e5`, montaÃ±a `#d9a570`/`#91785d`/`#f9bf82`, dunas `#a88851`/`#856c41`, vegetaciÃ³n
  `#c8975a`, suelo con los dorados `#f0b756`/`#985923`. Golden: el diff contra la base anterior
  son **solo** 1.056 valores `samples/sky` (comparado por JSON, ninguna altura ni spawn cambia);
  base regenerada y PASS en las tres seeds. `--check-only` verde. **F5 pendiente.**
- Afectados: `resources/world/biomes/desierto.tres`, `scripts/world/spritefusion_ambient.gd`,
  `scripts/world/biome.gd`, `scripts/world/world_biomes.gd`, `scripts/world_generator.gd`,
  `tools/golden/*.json`, `docs/biomes.md`, `docs/fx.md`, `docs/world.md`.

## 2026-12-01 Â· `buffy` Â· Torre del castillo y transiciÃ³n de puerta (T-0116, en curso)

- Ruben: cada puerta debe aparecer en la misma X que la subida de la planta anterior, todo el
  castillo generado de golpe y una transiciÃ³n de cÃ¡mara en Y hasta la puerta siguiente, con el
  jugador caminando en el sitio y fundiÃ©ndose al entrar/salir de la puerta.
- Cambio de arquitectura: `CastleLayout` alterna los extremos por paridad (par: entrada 4 y
  subida 59; impar al revÃ©s), `CastlePainter.paint()` acepta `row_shift` y `DungeonGenerator`
  pinta la torre entera (22 filas por planta) una sola vez. Las puertas pasan a construirse en
  cÃ³digo por planta (`Doors/EntryÂ·ExitÂ·LeaveÂ°N`) y `dungeon.tscn` se queda sin `Exit`/`Leave`.
  `_step_forward()` ya no reconstruye: cambia `_floor_index` y `spawn_point`.
- `Player.door_transition` congela fÃ­sica/input y deja `run_right` en bucle; `DungeonLayer`
  encadena fundido â†’ subida â†’ fundido con un tween.
- Verificado en headless (seed 12345): 3 plantas, 1679 celdas en `Walls`, 2/2 puertas alineadas
  (exit_x == next entry_x), spawn de cada planta en la X de la puerta de la anterior y
  `ground_y_at` 30 px bajo el spawn correcto.
- **Pendiente y roto**: la transiciÃ³n no arranca en el probe (planta 1, jugador quieto,
  `door_transition` false, alpha 1). Sospecha: `_on_floor_changed` sale por `_player == null` o
  la seÃ±al no estÃ¡ conectada al abrir con `_open_dungeon`. Primer paso al retomar: trazar
  `_player` e `is_connected`. Ya no se puede subir de planta hasta arreglarlo.
- Afectados: `scripts/structures/castle/{castle_layout,castle_painter,dungeon_generator}.gd`,
  `scenes/structures/dungeon.tscn`, `scripts/world/dungeon_layer.gd`, `scripts/player.gd`,
  `docs/dungeon.md` (pendiente), T-0116.

## 2026-12-02 Â· `buffy` Â· T-0116 cerrado: la transiciÃ³n sÃ­ arranca

- El "no arranca" del WIP era del probe, no del juego: `start()` bloquea F `INTERACT_LOCK_SECONDS`
  (0,35 s) y abrir el castillo durante la caÃ­da deja a `FallIntro` reescribiendo la Y del jugador.
  Con el intro terminado y el bloqueo vencido, `floor_changed` â†’ `DungeonLayer._on_floor_changed`
  funde al jugador, sube la cÃ¡mara con el cuerpo y lo vuelve a fundir en el `spawn_point`.
- `FLOOR_ROWS` pasa a 16 filas (la altura pintada del hall): sin hueco morado entre plantas. Con
  512 px de recorrido se mantiene `floor_transition_seconds` = 0,9 s.
- Probe del juego completo (seed 12345): entrar, subir 0â†’1â†’2, salir, volver a entrar, guardar en
  la planta 1, salir y `restore_from_save()` â†’ planta 1 y misma posiciÃ³n. Todo verde.
- Afectados: `scripts/structures/castle/dungeon_generator.gd`, `docs/dungeon.md`, T-0116. F5
  pendiente con Ruben.

## 2026-12-02 Â· `buffy` Â· T-0117: torre en diagonal

- Ruben: fuera la puerta de salir a partir del segundo piso, fuera la puerta fantasma del
  primero, mÃ¡s separaciÃ³n vertical entre pisos y los pisos pares salÃ­an invertidos.
- DecisiÃ³n: opciÃ³n diagonal. `CastleLayout` ya no mira la paridad (spawn 4 / subida 59 en todas)
  y `CastlePainter.paint()` recibe `col_shift`; `DungeonGenerator` desplaza cada planta
  `floor * 55` tiles a la derecha en pintura, puertas, spawn, contenido y `ground_y_at()`.
- `FLOOR_ROWS` = 34 filas (1088 px) para que la cÃ¡mara no vea la planta de arriba. `Leave` solo
  en la planta 0, `Entry` solo en 1+. Arcos con `_spawn_floor_archers()` al cargar el piso.
- Probe (seed 12345): spawn X 144 â†’ 1904 â†’ 3664, cada uno en la X de la subida anterior; 3
  arcos solo de la planta cargada. F5 pendiente.

## 2026-12-02 Â· `buffy` Â· T-0118: desierto menos amarillo y arena con la forma de la nieve

- Ruben: el fondo del desierto sigue demasiado amarillo (quiere punto medio entre el seco y el
  arenoso) y el FX de arena cambiÃ³ de forma (huecos, granos y motas); querÃ­a la forma de la nieve
  con pÃ­xeles de distintos dorados.
- `desierto.tres`: `forest_color` 1.085/0.89/0.55, `rock_color` 1.145/0.94/0.62,
  `vegetation_color` 0.835/0.66/0.41 (media entre antes de T-0115 y la 2.Âª pasada).
- `SpriteFusionAmbient`: `_draw_sand*()` fuera; `sand` usa el manto de nieve con `SAND_TONES` y
  `SAND_BODY` (tres dorados por pÃ­xel), sin huellas.
- Captura real (`xvfb-run` + OpenGL) del desierto y `--check-only` verdes. F5 pendiente.

## 2026-12-02 Â· `buffy` Â· T-0118 3.Âª pasada: arena mÃ¡s clara e integrada

- Ruben: se nota el corte entre FX y suelo. Quiere 50 % mÃ¡s de pÃ­xeles claros, el manto por
  delante y 1â€“2 px mÃ¡s abajo para tapar el borde del tile, y recuperar el hundimiento al pasar.
- `spritefusion_ambient.gd`: mitad del cuerpo con el dorado claro; `sand` dibuja 1 px mÃ¡s abajo
  (cuerpo desde la fila del suelo, lÃ­nea oscura en la siguiente); `sand` vuelve a entrar en
  `_update_snow_prints()` y en la compresiÃ³n de la huella.
- Docs, ticket y changelog actualizados; captura real del desierto y `--check-only` verdes.

## 2026-12-02 Â· `buffy` Â· T-0118 4.Âª pasada: borde disimulado, arena lenta y enemigos

- Ruben: aÃºn se nota el borde; menos contraste. RegeneraciÃ³n mÃ¡s lenta y que los enemigos
  tambiÃ©n hundan la arena.
- `SAND_BODY` = los dos dorados claros; el manto baja 3 px + caÃ­da de 0â€“1 px por columna y
  pierde la lÃ­nea oscura base (el borde recto). `SAND_PRINT_LIFE` 9 s / `SAND_PRINT_FADE` 3 s.
- `_footprints()`: jugador siempre; para `sand`, todo el grupo `enemies` apoyado en el suelo.
  LÃ­mite de marcas 192.
- Captura real y `--check-only` verdes. F5 pendiente.

## 2026-12-02 Â· `buffy` Â· T-0118 5.Âª pasada: FPS del desierto

- Ruben: con Enhanced VFX el desierto hunde el rendimiento; apagado va bien. No es el dibujo, es
  calcular el hundimiento.
- Causa: `_draw()` recorrÃ­a todas las marcas por cada columna visible; la arena guarda 192 de 9 s
  frente a 32 de 3,5 s de la nieve.
- Arreglo: `_stamp_press()` estampa cada huella una vez en un array por columna (solo su tramo) y
  el bucle de dibujo lee el mÃ¡ximo ya calculado. Nieve y arena.
- `--check-only` verde. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0118 6.Âª pasada: manto mÃ¡s alto y granos al pisar

- Ruben: ampliar la Y del manto un 50 % hacia arriba (el pÃ­xel mÃ¡s bajo quieto) y que al pisar
  salgan muchas partÃ­culas del color del FX con Enhanced activo.
- `_draw()`: altura Ã— 1,5 solo para `sand` (crece hacia arriba; `top` no cambia).
- Nuevo `SandGrain` + `_sand_grains`: 12 granos por huella con gravedad y 0,6 s, actualizados en
  `_process` y dibujados sobre el manto. Solo Enhanced VFX y solo en la zona visible.
- `--check-only` y captura real con granos verdes. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0120: tienda pequeÃ±a y arbusto de spawn

- Tienda `shop_test` de 6 a 4 tiles (96 â†’ 64 px) y arbusto fijo `bush_1` Ã—2.6 en el tile del spawn (chunk 0, `z_index` âˆ’1), con decor y estructuras a 4 tiles despejados.
- Ficheros: `resources/world/structures/shop_test.tres`, `scripts/world/world_decor.gd`, `scripts/world/world_chunk_builder.gd`, `scripts/world/world_structures.gd`, `docs/shop.md`, `docs/decor.md`, `docs/world.md`.
- VerificaciÃ³n estÃ¡tica; F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0118 8.Âª pasada: granos al borrarse la huella

- Ruben: los granos de arena siguen saliendo al correr siempre, incluso recargando. El chequeo de "arena nueva" no servÃ­a: a 0,12 s por huella el jugador avanza mÃ¡s que el ancho de la marca anterior, asÃ­ que cada paso contaba como nueva.
- Arreglo: los granos se lanzan al caducar la marca (cuando el FX se borra), no al crearla, y solo si ninguna huella actual (jugador o enemigo) sigue cubriendo esa columna. El polvo normal de caminar no se toca.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `docs/fx.md`, `docs/biomes.md`. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0120 2.Âª pasada: salir desde el arbusto

- Ruben: el arbusto gigante debe tapar al jugador y bloquear el control durante la caÃ­da; al aterrizar el jugador se hace invisible, el arbusto pasa detrÃ¡s y el jugador aparece con la animaciÃ³n de las puertas del castillo.
- `FallIntro`: oculta el arbusto del grupo `spawn_cushion`, clona una copia estÃ¡tica delante (`z_index` 11, el jugador es 10), y al aterrizar quita la copia, muestra el arbusto real y hace un tween de `modulate:a` 0 â†’ 1 (`reveal_seconds` 1 s). El control vuelve al terminar.
- Ficheros: `scripts/world/fall_intro.gd`, `scripts/world/world_decor.gd`, `docs/world.md`, `docs/decor.md`. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0121 / T-0122: step-up a x64 y caÃ­da a travÃ©s del suelo

- Ruben: a x64 el jugador se queda pillado al subir ciertos bloques; avanzando mucho,
  se rompe. InvestigaciÃ³n con `game.tscn`, KP5, D pulsada, `time_scale = 64` y seed
  fija `map.world_seed = 12345` (las sondas `_walk.gd`/`_far.gd` son de usar y tirar).
- T-0121: `_try_step_up()` elige lift 15 para un escalÃ³n de 16 porque
  `test_move(destination, DOWN*2)` devuelve `true` tambiÃ©n cuando el cuerpo solapa el
  escalÃ³n. Resultado: cuerpo 1 px dentro, parado y rebotando. Reproducido en x â‰ˆ 32856
  (seed aleatoria). El parÃ³n de seed 12345 en x = 21015 es un techo real de
  `Structure_1_front`, no este bug.
- T-0122: `delta = 1,067 s` â†’ gravedad 1493 px/frame â†’ `move_and_slide` atraviesa el
  suelo. Desde x = 1M cae al frame â‰ˆ17; desde 10M, al â‰ˆ145; a x8/x16 y a x1 no cae (no
  es precisiÃ³n de float32). MitigaciÃ³n parcial: `MAX_FALL_PX_PER_FRAME = 16` en
  `player.gd` solo si el frame dura mÃ¡s de 1/30 s. 1M x64 arreglado, 10M x64 sigue.
- Tickets T-0121 y T-0122 abiertos con el repro, el plan y lo que queda.

## 2026-12-03 Â· `buffy` Â· T-0118 9.Âª pasada: destrucciÃ³n al pisar y enemigos en nieve

- Ruben: las partÃ­culas deben salir cuando la entidad destruye el FX al pasar, no al caducar; con la octava no se generaba nada. AdemÃ¡s, los enemigos habÃ­an dejado de afectar a la nieve.
- Vuelve el burst al estampar una huella sobre una columna aÃºn no comprimida; `_print_covers()` evita las columnas ya pisadas. `_footprints()` incluye enemigos para nieve y arena.
- Ficheros: `scripts/world/spritefusion_ambient.gd`, `docs/fx.md`, `docs/biomes.md`, `docs/world.md`. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0120 3.Âª pasada: pausa y fundido lento

- Ruben: 1 s desde que toca el suelo hasta que empieza la animaciÃ³n, y que esta sea bastante mÃ¡s lenta.
- `reveal_delay_seconds = 1.0` + `reveal_seconds = 2.5`; el tween encadena `tween_interval(1 s)` y `modulate:a` 0 â†’ 1. Control y HUD bloqueados hasta el final.
- Ficheros: `scripts/world/fall_intro.gd`, `docs/world.md`, `docs/decor.md`. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· Tickets nuevos del backlog de Ruben

- Abiertos T-0123 (biomas por temperatura: desierto no junto a nieve), T-0124 (UX y
  HUD general), T-0125 (las flechas alteran los FX de hojas, sospecha `attack_range`),
  T-0126 (noche mÃ¡s oscura), T-0127 (contador de metros arriba en el centro) y T-0128
  (enemigos escalan con metros, dÃ­as y noche). Sin reclamar; cada uno lleva contexto,
  plan y criterios.

## 2026-12-03 Â· `buffy` Â· T-0121/T-0122: step-up y x64

- Causa T-0121: el test de apoyo con `test_move` daba `true` cuando el cuerpo solapaba el escalÃ³n, aceptando lifts de 15 px para 16 y dejando el pie dentro.
- Arreglo: `recovery_as_collision = true` en horizontal/headroom/apoyo; lookahead limitado a 16 px.
- Causa T-0122: a x64 el avance horizontal de ~139 px/frame entraba en el terreno; el clamp solo cubrÃ­a la caÃ­da.
- Arreglo: con frames > 1/30 s se limitan ambos ejes a 16 px por `move_and_slide` y se restaura la velocidad real; 60/120 FPS intactos.
- Probe `tools/player_physics_probe.gd`: PASS en escalÃ³n 16 px a x64 y 600 frames desde 10M sin caer (holgura 27.2 px). F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0126/T-0127/T-0128

- Noche: velo a 0.18, `CanvasLayer` 9 para no oscurecer el HUD.
- Metros: el cÃ¡lculo existÃ­a desde T-0061, pero el nodo `Meters` habÃ­a desaparecido de `game.tscn`; restaurado.
- Dificultad: `difficulty_for()` + `_spawn_difficulty()` en `EnemyBase`, dÃ­as en `DayNightCycle`; solo enemigos nuevos, tope 2.5Ã—.
- Probe `tools/progression_probe.gd`: noche/metros/dificultad PASS. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· T-0124/T-0125

- T-0125: no hay ruta de flechas a ataque; `tools/input_probe.gd` deja claro que no mueven, no atacan y no llenan `attack_rects`, mientras un ataque real sÃ­. Sin cambio de cÃ³digo.
- T-0124: primer hueco de feedback cerrado con `UILayer/Toast` (`Inventory full` / `Cannot pick it up`), reutilizable y con EN/ES. Queda revisiÃ³n visual de conjunto para F5.

## 2026-12-03 Â· `buffy` Â· T-0123

- Temperatura por bioma + segundo ruido lento; pesos por cercanÃ­a y veto directo nieveâ†”desierto.
- Probe de 1M tiles: 787 runs, 0 repeticiones, 0 empalmes polares/tropicales, longitudes vÃ¡lidas y reconstrucciÃ³n idÃ©ntica. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· Castillos menos frecuentes (T-0130)

- Ruben: los castillos salen demasiado. `Test Tower` (puerta del dungeon,
  `dungeon_entrance.tscn`) estaba a 1.0 por chunk en bosque rojo y pradera, herencia de
  las pruebas de T-0116/T-0117.
- Cambio: 0.04 (1 cada ~25 chunks) en `resources/world/biomes/bosque_rojo.tres` y
  `pradera.tres`, y `min_distance_tiles = 512` en `tower_test.tres` para no tener uno en
  el spawn. `docs/world.md` al dÃ­a. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· Enemigos en nieve/arena solo hundÃ­an en las esquinas (T-0131)

- Ruben: en la nieve y la arena los enemigos deberÃ­an borrar el manto donde estÃ¡n pero
  solo lo hacen en las esquinas; su sospecha era la velocidad. No es la velocidad:
  `_footprint_of()` no la usa.
- Causa: el test era `absf(hurt_rect().end.y - ground) > 14`, y `EnemyBase.hurt_rect()`
  fusiona una caja por defecto de 56 px de alto que cuelga 28 px por debajo de los pies;
  medido en un slime apoyado: `rect.end.y - ground = 28`. Solo cuadraba cuando la muestra
  de suelo de esa columna caÃ­a 1 tile mÃ¡s abajo (bordes = "esquinas").
- Arreglo en `scripts/world/spritefusion_ambient.gd`: `is_on_floor()` + aceptar el suelo
  dentro del rectÃ¡ngulo vertical del actor. Sonda headless en nieve (seed 12345): antes
  `fp=(inf, inf)`, despuÃ©s `fp=(x, 14)` y marcas creadas. `docs/fx.md` actualizado.

## 2026-12-03 Â· `buffy` Â· Arqueros y hojas: radio de punterÃ­a como caja de golpe (T-0132)

- Ruben: los arqueros al disparar levantan las hojas sin tocarlas. No era la flecha
  (`archer_projectile.gd` no toca FX): `EnemyBase.attack_rects()` devolvÃ­a las formas de
  `attack_range`, que en los enemigos a distancia es solo el radio de punterÃ­a (arquero:
  cÃ­rculo 180 Ã— escala 2 â†’ caja de 720Ã—720). El FX de hojas levantaba todo lo de dentro
  mientras duraba la animaciÃ³n (1,1 s).
- Arreglo: `attack_rects()` devuelve vacÃ­o si `ranged_enemy`; el fantasma tambiÃ©n deja de
  barrer hojas. Orco y demÃ¡s cuerpo a cuerpo conservan su rectÃ¡ngulo (63Ã—60 en la sonda).
  `docs/fx.md` al dÃ­a. F5 pendiente.

## 2026-12-03 Â· `buffy` Â· Un castillo solo deja entrar una vez (T-0134)

- Ruben: tras pasarse un castillo no deberÃ­a dejar volver a entrar a ese.
- `DungeonLayer` guarda en `_used_doors` el seed de cada castillo abierto (se marca al
  arrancar el dungeon, tambiÃ©n al restaurar partida). `_nearest_door()` ignora los usados
  (sin prompt) y `enter()` los rechaza. Vive con la run, no con el chunk.
- Sonda headless: entrar â†’ `_leave()` â†’ `nearest=null`, prompt oculto, segundo `enter()`
  bloqueado. `docs/dungeon.md` al dÃ­a. F5 pendiente.

## 2026-12-04 Â· `opencode` Â· FusiÃ³n de la cadena de Ruben y del trabajo de Jorge

- main recibe la cadena de Ruben por el PR #17 (`feat/ruben-consolidado`): desierto,
  cementerio, torre, paso a x64, noche/metros y T-0110â€¦T-0134. Rama nueva
  `fusion-ruben-forge` encima de `main` con `BOSSCODING+NEWITEMS` (Jorge, commit
  `aef4620`) ya fusionado.
- Conflictos resueltos a mano: 5 `docs/*`, `inventory.gd`, `debug_tools.gd`, `fx.gd`,
  `player.gd` y los 4 ficheros del vault. Criterio: se queda el cÃ³digo y la documentaciÃ³n
  de Ruben donde ya hay refactor (stats panel con `show_stats_panel`, sangre de
  `SpriteFusionBlood`, debug apagado por defecto) y se conserva lo de Jorge que aporta
  (`burn_tick`, maldiciÃ³n del viking, loadout T-0054 + muÃ±eco, enemigos nuevos).
- Ojo, Jorge: su base es `ccbae38` (2026-11-17), 113 commits por detrÃ¡s. Su boss y sus
  enemigos nuevos estÃ¡n en `enemy_scenes`/`enemy_counts` de pradera, bosque rojo y nieve
  (2 + 2 + 2 por chunk, boss de 750 HP incluido). Su versiÃ³n del panel de stats quedÃ³
  sustituida por la de Ruben (i18n, `show_stats_panel` y crit en rojo) sin perder sus
  multiplicadores, y sus docs tocaban un `world_generator` de antes de T-0114.
- Comprobado en estÃ¡tico: 0 marcadores, 0 rutas `res://` rotas (345), 0 `class_name`
  duplicados (101), 0 funciones duplicadas por fichero, 0 `.uid` duplicados. Sin F5.

## 2026-12-04 Â· `opencode` (continuado) Â· Arena del boss en la Ãºltima planta del castillo

- El `BadFaithWizard` deja de spawnear en el mundo abierto (`world_generator.gd`,
  `pradera.tres`, `bosque_rojo.tres`, `nieve.tres`) y pasa a ser el jefe exclusivo de la
  Ãºltima planta de cada castillo.
- `CastleLayout.build_arena()` crea una sala plana de 28Ã—22 (`arena = true`),
  `CastlePainter` deja libre su fondo y `DungeonGenerator` aÃ±ade `ArenaSky` (`z_index = -5`
  siguiendo `RenderingServer.get_default_clear_color()`, o azul diurno en `dungeon_test`),
  bloquea el portal violeta (`PORTAL_COLOR`) hasta `died` y evita cajas/monedas/arqueros allÃ­.
- Rematado antes de commitear: `DungeonGenerator.clamp_x_to_hall()` para que las
  invocaciones del mago no nazcan dentro de las paredes o en el vacÃ­o cuando pelea en un
  borde, y guardia contra `NAN` en `bad_faith_wizard._ground_y_at()`. Sin F5.

## 2026-12-04 Â· `fusion-ruben-forge` Â· PartÃ­culas de arena por destrucciÃ³n de columna (T-0118)

- `SpriteFusionAmbient` detecta la transiciÃ³n intacta â†’ aplastada (`_sand_destroyed`) por columna donde `_cover_at()` es verdadero y genera `SandGrain` (mÃ¡x. 40) justo en la columna destruida. Sin emitir desde entidades ni fuera del desierto. Sin F5.

## 2026-12-04 Â· `fusion-ruben-forge` Â· Arena mÃ¡s densa/lenta, spawns y sangre por enemigo

- Arena FX: 3 granos por columna (`SAND_GRAIN_MAX = 180`), `SAND_PRINT_LIFE = 18.0` y `SAND_PRINT_FADE = 8.0`.
- TamaÃ±os y spawns: `no_honour_warrior` a `1.3` solo en castillos y ruinas; `viking` a `1.6` solo en `nieve.tres`.
- Sangre: `EnemyBase.has_blood` (`false` en esqueleto y fantasma) y `blood_color` verde en slime/sapo, violeta en demonio/mago. Sin F5.

## 2026-12-04 Â· `buffy` Â· AuditorÃ­a de documentaciÃ³n y fusiÃ³n a `main`

- Ruben pide dejar toda la doc al dÃ­a y fusionar la rama. AuditorÃ­a completa de `docs/`
  contra el cÃ³digo de `fusion-ruben-forge`: 12 ficheros corregidos (arena de granos, nieve con
  viking, castillos al 4 %, panel de stats apagado, paleta de UI, arena del boss, catÃ¡logo de
  pasivas a 46, 12 consumibles + 46 pasivas, tablas de loot vacÃ­as, tienda y historial).
- Vault: `items.md` a 58 objetos con 14 fichas nuevas, `enemies.md` con los 4 enemigos que
  faltaban y spawns corregidos, `documentacion.md` con `dungeon`/`shop`/`decor` y sin la fila
  falsa de "morir respawnea". Tickets T-0074/T-0075 â†’ T-0135/T-0136 (ids ya usados por
  estructuras), T-0103â€¦T-0106 y T-0130 a `resueltos/`, T-0137 abierto para el boss que no se
  guarda.
- `fusion-ruben-forge` fusionada en `main` por squash tras el commit de docs; sin F5.
- Ficheros: `docs/*`, `vault/{estado,changelog,bitacora,roadmap,items,enemies,documentacion,planning-estructuras}.md`,
  `vault/items/*.md`, `vault/tickets/**`.

## 2026-12-04 Â· `buffy` Â· Efecto de recogida de Sprite Fusion (T-0138)

- Ruben pasa la pÃ¡gina del efecto `pickup` de Sprite Fusion y pide implementarlo para
  recoger objetos y monedas. Portado sin arte nuevo: `PickupMagnet` para el salto y el arco
  (0.1 + 0.34 s, ease 2.2) y `PickupSparkles` para las motas, la sombra, la estela y el pop,
  todo dibujado en `_draw()` a un pÃ­xel de mundo por pÃ­xel de arte.
- `coin.gd` (`magnet_radius` 40) y `item_pickup.gd` (`magnet_radius` 44) se enganchan al
  imÃ¡n; el pago sigue en `add_coin()` / `on_pickup()` y ahora ocurre al llegar. El rechazo
  por inventario lleno devuelve el objeto a su sitio y desarma el imÃ¡n hasta que el jugador
  se aleja.
- Fuente de la receta en `assets/vfx/spritefusion/pickup.ts` (MIT) y fila en el README de
  esa carpeta. `docs/fx.md`, `docs/loot.md` y `docs/items.md` actualizados.
- Rama `feat/pickup-vfx`; no se ha abierto Godot: F5 pendiente de sensaciones (radio, arco y
  pop).

## 2026-12-04 Â· `buffy` Â· Slash del jugador con Sprite Fusion (T-0139)

- Ruben pasa la pÃ¡gina del efecto `slash` y pide encuadrarlo con los ataques del jugador,
  sÃ³lo para Ã©l. `PlayerSlash` (`scripts/fx/player_slash.gd`) inscribe el creciente en la
  hitbox del ataque activo: centro `_hitbox_offsets` espejado, radio = mitad del ancho y
  `squash` = mitad del alto / radio; la duraciÃ³n sale de la animaciÃ³n
  (`frames / fps / speed_scale`), asÃ­ que la velocidad de ataque tambiÃ©n acorta el barrido.
- `player.gd`: `_spawn_slash()` en `_try_attack()` y `_attack_seconds()`. El nodo cuelga del
  jugador (lo acompaÃ±a mientras se mueve atacando) y se libera solo al acabar las partÃ­culas.
- Fuente de la receta en `assets/vfx/spritefusion/slash.ts` (MIT) y fila en el README de esa
  carpeta. `docs/fx.md` y `docs/player.md` actualizados. Sin Godot: F5 pendiente del encuadre
  exacto en los tres ataques y en las dos direcciones.

## 2026-12-04 Â· `buffy` Â· ImÃ¡n de objetos mÃ¡s corto y cheats de Ã­tems (T-0140)

- Ruben: el efecto de recoger objetos salta desde demasiado lejos y quiere de vuelta los
  cheats del numpad. `item_pickup.gd:magnet_radius` baja de 44 a **24 px** (el contacto son
  16); la moneda sigue en 40.
- `scenes/inventory/inventory.gd`: se retira `DEBUG_TOOLS = false` (T-0005) y los cheats
  (`KP 1`, `KP 2`, `KP /`) pasan a colgar de `GameSettings.debug_tools`, el interruptor de
  **Ajustes â†’ Debug tools** que ya enciende el resto del numpad. Ruta inexistente â†’
  `push_warning` y nada mÃ¡s.
- Comprobadas las 53 rutas de las listas de debug; docs `items`/`player`/`ui`, README y la
  skill `estado-items` actualizados. F5 pendiente de la tecla y del radio nuevo.

## 2026-12-04 Â· `buffy` Â· Spawn invisible y monedas desde lejos (T-0141, T-0138)

- Ruben: el jugador no deberÃ­a verse caer, tiene que ir apareciendo; y recuerda que las
  monedas se recogen desde lejos.
- `fall_intro.gd`: `modulate.a = 0` al arrancar y `_start_reveal()` encadena espera
  (`reveal_delay_seconds` 0.4) + fundido (`reveal_seconds` 1.4) + `_finish`. El fundido lo
  habÃ­a quitado T-0129; vuelve.
- `coin.gd`: `magnet_radius` 40 â†’ 64 (los objetos siguen en 24 desde T-0140).
- Docs `player`/`world`/`decor` corregidos (decÃ­an que el fundido ya no existÃ­a y seguÃ­an en
  1 s / 2.5 s), `fx`/`loot` con el radio. F5 pendiente del fundido y del imÃ¡n.

## 2026-12-04 Â· `buffy` Â· Spawn: el arbusto tapa y el jugador sale andando (T-0142)

- Ruben da marcha atrÃ¡s a T-0141: nada de invisibilidad. El arbusto tiene que tapar siempre y
  el jugador salir andando solo hacia la derecha; luego se juega.
- `fall_intro.gd` reescrito: sin `modulate` ni fundidos; al aterrizar `spawn_auto_walk` y el
  cuerpo corre hasta pasarse del borde derecho de la copia del arbusto (+24 px), momento en
  que se retira la copia, vuelve el arbusto real y se entrega el control. `max_walk_seconds`
  2.5 de red. La cÃ¡mara sigue la X durante la salida para no saltar al cambiar de mando.
- `player.gd`: `spawn_auto_walk` hace que la rama sin control tienda a `effective_move_speed()`
  en el suelo en vez de frenar.
- T-0141 movido a `resueltos/` como descartado (no llegÃ³ a fusionarse) y T-0142 abierto en su
  lugar. Docs `player`/`world`/`decor` reescritos. F5 pendiente de la salida y del encuadre.

## 2026-12-04 Â· `buffy` Â· Slash por ataque, comprobado frame a frame (T-0149)

- Ruben: el slash estÃ¡ mal colocado; el ataque 1 sube, el 2 baja y el 3 es una estocada.
  Pide comprobarlo captura a captura, asÃ­ que esta vez **sÃ­ se abre Godot** (4.7.2 en xvfb).
- Primer hallazgo con las capturas: el creciente inscrito en la caja era enorme y flotaba
  delante de la espada. Segundo: el artista ya dibuja la estela del golpe en `Attack 1 f4` y
  `Attack 2 f2` (art x 36..55, y âˆ’24..+17), asÃ­ que el efecto se calca de ahÃ­: radio 21 y
  centro 34 px delante. Tercero: el barrido al 17 % ocurrÃ­a antes de que saliera la hoja; la
  ventana ahora es propia de cada ataque.
- Tool nuevo `tools/slash_shot.gd` (jugador solo, suelo plano, caja en magenta, un PNG por
  frame) y cuatro iteraciones: la estocada salÃ­a 34 px adelantada porque el nodo estÃ¡ sobre el
  centro del creciente y se dibujaba en su espacio; corregido restando el offset. LÃ­neas de
  velocidad sin puntear y eje de la estocada a la altura de la hoja (+4.5).
- Al final la punta blanca cae en x â‰ˆ 46..54, la punta real de la espada (`Attack 3 f2` marca
  x â‰ˆ 50) y el creciente se solapa con la estela rosa del sheet. Ticket abierto (renumerado
  a T-0149 porque el T-0143 lo ocupÃ³ el pase de interfaz mientras trabajaba).

## 2026-12-04 Â· `buffy` Â· Skill de UI y tickets de interfaz, curaciÃ³n y veneno

- Instalada la skill `godot-ui-polish` (`~/.config/opencode/skills/godot-ui-polish/`):
  tema Ãºnico, panel 9-slice, ritmo de espaciado, estados hover/focus/disabled, contraste
  y capturas por pantalla.
- Abiertos T-0143 (pase grande de interfaz: todo al nivel del menÃº de pausa, incluido el
  viewport nuevo de 768Ã—432), T-0144 (curaciÃ³n con el VFX de Sprite Fusion) y T-0145
  (estado de veneno + VFX de veneno). Sin reclamar; cada uno con contexto, plan y
  criterios.

## 2026-12-04 Â· `buffy` Â· Tickets de FX ambientales (niebla, luciÃ©rnagas, lluvia)

- Abiertos T-0146 (niebla en el cementerio), T-0147 (luciÃ©rnagas de noche en los bosques)
  y T-0148 (lluvia ocasional en todo menos desierto y nieve), con las referencias de
  Sprite Fusion. Cada uno lleva contexto del sistema de ambiente (`biome_particles.gd`,
  `spritefusion_ambient.gd`, `DayNightCycle`), plan, decisiones abiertas y criterios.

## 2026-12-04 Â· `buffy` Â· Tickets de quemadura visual y boss elemental

- Abiertos T-0149 (el actor quemado arde con el VFX `fire` de Sprite Fusion, enganchado al
  estado y no al tick) y T-0150 (una variante del Bad Faith Wizard por bioma: veneno,
  electricidad, fuego, hielo y agujeros negros/explosiones, con ropa y ataques propios).
- T-0150 queda con preguntas abiertas para ampliarlo con Ruben: ubicaciÃ³n, convivencia con
  el mago actual, kit por variante, elecciÃ³n de variante, arte, estados elementales y loot.

### T-0150 Â· decisiones de Ruben (2026-12-04)

- Variante en la arena del castillo segÃºn el bioma donde estÃ¡ el castillo; nada de bosses
  de mundo abierto. El mago morado actual pasa a ser la variante de cementerio.
- Moveset personalizado por variante (no un kit recoloreado), usando todo lo posible los
  VFX de Sprite Fusion; cada una con al menos un proyectil o un ataque telegrafiado en el
  mapa. Tinte de ropa + FX nuevos, sin sprite nuevo. Estados elementales sÃ­; loot fuera
  del ticket.
- El detalle de ataque/colores/valores de cada elemento lo darÃ¡ Ruben; queda anotado en el
  ticket como preguntas pendientes.

## 2026-12-04 Â· `buffy` Â· T-0143 reclamado y entregado (pase grande de interfaz)

- Reclamo T-0143 (`ui`): un tema Ãºnico para HUD, inventario, menÃºs, tienda, muerte, toast y
  prompts. Ficheros: `resources/ui/game_theme.tres`, `scenes/ui/*`, `scenes/inventory/*`,
  `scenes/game.tscn`, `scenes/main_menu.tscn`, `item_pickup.tscn`, `scripts/player.gd`,
  `scripts/world/{merchant,dungeon_layer}.gd`, `scripts/structures/castle/dungeon_generator.gd`,
  `scripts/ui/*`, `scripts/debug_tools.gd`, docs y vault.
- Entregado en `revision`: se borraron los estilos inline y los tres `slot_*.tres`; cada
  pantalla usa variaciones del tema. Verificado con `tools/ui_probe.gd` y capturas reales de
  `tools/ui_shot.gd` a 768Ã—432 (en `docs/ui.md`). Falta el F5 de Ruben.

## 2026-12-04 Â· `buffy` Â· T-0151: el panel de stats vuelve a la izquierda

- Ruben lo pide de vuelta: `Player.show_stats_panel` pasa de `false` a `true` por defecto
  (T-0133 lo habÃ­a apagado). Mismo panel, misma posiciÃ³n (5, 82), mismo alpha 0.6 y
  `HudStats` del tema Ãºnico. Docs `ui`/`player` corregidos y captura nueva del HUD.

## 2026-12-04 Â· `buffy` Â· Ficha del boss de veneno de pradera (T-0152)

- Abierto T-0152 (*Wizard of the Rot*) con la ficha completa: orbes verdes que explotan en
  nube de veneno corto, charcos telegrafiados con slow, nova de empuje conservada, fuego
  oscuro eliminado y **2 slimes normales** en vez de caballeros, sin fuego oscuro encima.
  Efectos verdes de Sprite Fusion (aura de esporas, estela, anillos, burbujas) y plan
  tÃ©cnico con el prerrequisito del bioma del castillo.
- T-0150 queda como paraguas con la tabla de variantes enlazando su ticket; las otras
  cuatro siguen pendientes de detallar.

## 2026-12-04 Â· `buffy` Â· T-0145: veneno y estar envenenado

- Estado Ãºnico que **renueva** en vez de acumular, para no duplicar el sistema de quemaduras:
  `apply_poison(dps, seconds)` guarda la dosis mÃ¡xima y el tiempo mÃ¡ximo, tica cada segundo y
  escribe `health` saltÃ¡ndose guardia, defensa e i-frames. `has_dot()` cuenta veneno y
  quemaduras.
- **VFX**: port de la receta `poison` de Sprite Fusion en dos nodos world-space â€”
  `SpriteFusionPoison` (charco) y `PoisonAura` (banda verde sobre la silueta muestreada del
  frame del sprite). La primera pasada llenaba la pantalla de gas y dejaba al slime como un
  blob iluminado: charco a 14 px de medio ancho, gas tope 18 bocanadas y banda a 0.38.
- **Fuentes**: la nube de *Skin Tubercles* aplica veneno y el slime lo deja al morder; el resto
  de enemigos puede activarlo con `poison_dps` / `poison_seconds` sin tocar cÃ³digo.
- **HUD y ajustes**: `UILayer/Poison` (`POISONED Ns`) y casilla **Poison effects** en Ajustes â†’
  vÃ­deo, con la clave EN/ES en `game_settings.gd`; apagada, el estado sigue hiriendo.
- Verificado con `tools/poison_shot.gd` (jugador 96/100 tras el primer tic de 4 dps, slime
  27 â†’ 3). Falta el F5 de Ruben.

## 2026-12-04 Â· `buffy` Â· T-0144: curaciÃ³n con el VFX de Sprite Fusion

- Portada la receta `heal` (MIT) a `SpriteFusionHeal` (`scripts/fx/spritefusion_heal.gd`),
  dibujada pÃ­xel a pÃ­xel con dither Bayer: charco de luz, columnas que suben, tres bandas
  por el cuerpo y cruces con contorno. Sin texturas ni dependencias.
- `fx.heal()` deja de ser un `_burst` y pasa a instanciar el nodo; conserva el `+N`.
  `Player.heal()` pasa los pies (`+27`) en vez del punto del pecho.
- Dos pasadas de ajuste con capturas: la banda era una barra blanca que sobresalÃ­a del
  cuerpo y el halo se derramaba bajo la plataforma; ahora el cuerpo se estrecha hacia la
  cabeza (24 â†’ 12 px) y el charco se aplana (26Ã—7).
- Verificado con `tools/heal_probe.gd` (dos heals solapados se liberan a los 2.8 s) y
  `tools/heal_shot.gd` a 1Ã— y 2Ã—. Docs `fx`, ticket y vault al dÃ­a. Falta el F5.

## 2026-12-04 Â· `buffy` Â· T-0147: luciÃ©rnagas de noche en los bosques

- Port de la receta `fireflies` (MIT) como **nodo propio** `Fireflies` en vez de un `ambient`
  mÃ¡s: es un efecto nocturno con encendido y apagado, no clima de bioma permanente. Pool fijo
  de 26 puntos, un solo `_draw()`, sin partÃ­culas ni nodos por luciÃ©rnaga.
- **SeÃ±al de noche**: `DayNightCycle.night_factor()` pasa a ser pÃºblico (0..1, el mismo fade
  que cielo, estrellas y velo). Se multiplica por la parte del bioma y se limita a `Red Forest`
  y `Meadow`; el cementerio conserva la niebla de T-0146 y desierto/nieve no lo ven.
- **Reciclaje por rect visible** con el zoom dividido: en la primera prueba con la cÃ¡mara a
  zoom 4 las luciÃ©rnagas nacÃ­an fuera de cuadro; el rect se calcula desde la cÃ¡mara y sirve
  igual en juego y en las sondas.
- Ajustes: `VfxSettings.fireflies_enabled` (`[vfx] fireflies`) + casilla **Fireflies at night**
  en Ajustes â†’ vÃ­deo, EN/ES, y la cantidad escala con la calidad (`particle_scale()`).
- Verificado con `tools/fireflies_shot.gd` (noche, toggle off, dÃ­a) y una captura de
  `game.tscn` de noche en Meadow. Falta el F5 de Ruben.

## 2026-12-04 Â· `buffy` Â· T-0146: niebla de ambiente en el cementerio

- `SpriteFusionFog` (`scripts/world/spritefusion_fog.gd`): 9 bancos bajos con una textura
  300Ã—44 generada una vez (Perlin, densa abajo, irregular arriba y difuminada en los
  extremos), en world space, siguiendo el suelo y reciclÃ¡ndose alrededor de la cÃ¡mara.
- No se toca el `ambient`: el bioma estrena `fog_density` (cementerio 0.55), mezclado en
  `WorldGenerator.fog_density_at_world_x()`, asÃ­ que las hojas moradas siguen y la niebla
  se apaga en la transiciÃ³n. En la mazmorra la capa ya se oculta.
- Calidad: menos bancos y mÃ¡s tenues a media; en baja desaparece. TranslÃºcida y baja, no
  tapa al jugador ni al HUD.
- Verificado con `tools/fog_probe.gd` y `tools/fog_shot.gd` (1Ã— y 2Ã—). Dos correcciones tras
  las capturas: el mundo se resolvÃ­a antes de existir (niebla invisible) y los bancos se
  veÃ­an como cajas (textura repetida â†’ parches con extremos difuminados).

## 2026-12-04 Â· `buffy` Â· Los slimes ya no envenenan (ajuste de T-0145)

- A peticiÃ³n de Ruben: el mordisco del slime vuelve a ser melee puro. Se quitan de
  `scripts/enemies/slime.gd` los `poison_dps` / `poison_seconds` que le puso T-0145, asÃ­ que
  ningÃºn enemigo aplica veneno; el estado, el HUD y los VFX siguen para la nube de
  *Skin Tubercles* y para quien active los exports de `EnemyBase`.
- Docs `enemies` y `player` corregidos, nota en el ticket T-0145, changelog y estado al dÃ­a.

## 2026-12-04 Â· `buffy` Â· La apariciÃ³n espera 1 s antes de correr

- PeticiÃ³n de Ruben: al empezar la partida la apariciÃ³n se espera un segundo antes de
  correr, en vez de caer ya con el ciclo de carrera.
- `fall_intro.gd`: nuevo export `run_delay_seconds` (1 s) con contador `_run_delay_left`;
  `spawn_run_animation` se enciende al agotarlo y `_start_walk()` no arranca la salida del
  arbusto hasta entonces. Con 0 se comporta como antes.
- Docs `player` y `world` actualizados.

## 2026-12-04 Â· `buffy` Â· Consumibles sueltos por el mapa

- PeticiÃ³n de Ruben: que de vez en cuando aparezcan consumibles por el mapa.
- `WorldGenerator`: grupo Consumables con escena, probabilidad por chunk (0.4), pool y
  altura. `WorldSpawns.roll_consumables()` usa un RNG propio (seed + chunk + sal `i:`) para
  no mover los rolls de decor ni de estructuras, y como mucho pone uno por chunk (chunks 1+).
- `ItemPickup`: nueva seÃ±al `picked_up` y export `expires` (por defecto true, como estaban
  los drops); los del mapa van con false para que no se desvanezcan. El id `i:x:y` se marca
  como recogido en la persistencia, asÃ­ que no reaparece ni al recargar el chunk ni al cargar
  la partida.
- Docs `loot` y `world` actualizados.

## 2026-12-04 Â· `buffy` Â· Rotura de cajas mÃ¡s vistosa y coleccionables

- PeticiÃ³n de Ruben: que romper una caja luzca estilo Sprite Fusion y que pueda soltar
  consumible y, a veces, coleccionables aleatorios de su propia loot table.
- `scripts/fx/spritefusion_crate.gd` (`SpriteFusionCrate`): destello, tablas que voltean y
  rebotan en el suelo de la caja, polvo y destellos, todo a pÃ­xel con dither y la paleta del
  `crate.png`. `fx.crate_break()` lo crea; el nodo se libera a los 1.1 s y baja sus counts
  con la calidad.
- `BreakableBlock`: `collectible_drops` (`Array[LootEntry]`) con tirada propia, suma de
  probabilidades y elecciÃ³n ponderada, igual que los enemigos; `_spawn_item()` centraliza
  el pickup para consumible y coleccionable. Tabla de 5 pasivas genÃ©ricas en la escena de
  la caja (13 % total).
- Docs `fx` y `loot` actualizados.

## 2026-12-04 Â· `buffy` Â· Parry con el VFX `impact` de Sprite Fusion (T-0153)

- PeticiÃ³n de Ruben: un efecto con estilo Sprite Fusion para el parry.
- `SpriteFusionParry` (`scripts/fx/spritefusion_parry.gd`): receta `impact` (MIT,
  `assets/vfx/spritefusion/impact.ts`) variante `hit` â€” estrella de 8 pÃºas, 4 esquirlas
  curvas, anillo, chispas con estela y pop caliente â€” dibujada pÃ­xel a pÃ­xel con dither.
- `fx.parry()` la instancia con su `tint` (dorado, cian en el guerrero) y mantiene `PARRY!`,
  sacudida y destello; `parry_ready()` sigue con su `_burst` pequeÃ±o.
- Ajustes sobre la receta, vistos en las capturas: la estrella dura 4 frames (2 era un
  parpadeo a 60 fps) y el anillo pasa a 1 px y ascua, porque a 1:1 se leÃ­a como una
  burbuja alrededor del jugador.
- Verificado con `tools/parry_shot.gd` (dorado 1Ã—, cian y 2Ã—, `/tmp/parry_*.png`). Sin F5.

## 2026-12-04 Â· `buffy` Â· Castillos al 6 % y en cualquier bioma (T-0154)

- PeticiÃ³n de Ruben: subir un poco la frecuencia del castillo y que salga en cualquier bioma.
- `pradera.tres` y `bosque_rojo.tres`: `Test Tower` 0.04 â†’ 0.06.
- `cementerio.tres`, `nieve.tres` y `desierto.tres`: `structure_kinds` con sÃ³lo `Test Tower`
  al 0.06; eran los tres biomas sin ninguna estructura.
- Sin tocar `tower_test.tres` (`biomes` vacÃ­o = todos) ni el resto de estructuras.
- Docs `world` y `biomes` actualizados. `tools/golden/*.json` desfasado hasta el prÃ³ximo
  `--write`. Sin F5.

## 2026-12-04 Â· `buffy` Â· FX de ataque un 15 % mÃ¡s grandes (T-0155)

- PeticiÃ³n de Ruben: subir un poco el tamaÃ±o de los efectos de ataque.
- `scripts/fx/player_slash.gd`: `SIZE_SCALE` 1.15 aplicado al radio del arco (21 â†’ 24), al
  grosor de banda y eco y al alcance de la estocada (~60 px desde la empuÃ±adura).
- Sin tocar forma, centro ni tiempos; partÃ­culas y destello escalan con `radius`.
- Docs `fx` actualizados. Sin F5.

## 2026-12-04 Â· `buffy` Â· Wizard of the Rot, boss de veneno de pradera (T-0152)

- Ruben: "hazlo, de momento ignora texturas pero haz todo el resto". T-0152 completo sin
  arte nuevo (la ropa verde es un tinte del sprite morado).
- **Bioma del castillo**: `DungeonLayer` resuelve `biome_at_world_x()` antes de descargar el
  mundo y lo pasa a `DungeonGenerator.start(seed, floor, biome_name)`; viaja tambiÃ©n en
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
- **Aviso para el otro agente**: el commit `fa68356` (T-0157) se llevÃ³ dentro
  `scripts/world/dungeon_layer.gd`, `scripts/structures/castle/dungeon_generator.gd` y media
  entrada de `changelog.md` de este ticket, porque el Ã¡rbol se estaba compartiendo mientras
  se editaba. El cÃ³digo estÃ¡ correcto, pero el histÃ³rico queda mezclado; el resto va en el
  commit de T-0152.

## 2026-12-10 Â· `buffy` Â· Ficha del boss de electricidad de bosque rojo (T-0161)

- LeÃ­das las recetas MIT de Sprite Fusion `lightning` (strike/impact/arc/crackle) y
  `energy` (charge/bolt/orb/beam) y abierto T-0161 (*Wizard of the Storm*): rayo
  telegrafiado de 0,8 s, proyectil de energÃ­a con aviso y shock que ralentiza sin DOT,
  nova de empuje conservada, orbe de plasma limitado a 1 en fase 2 y 2 storm wisps
  propuestos. Todo el daÃ±o es evitable y con nÃºmeros para 100 hp de jugador.
- T-0150 actualiza su tabla de variantes con el enlace a T-0161; quedan fuego, hielo y
  cementerio. A la espera de que Ruben confirme nombre, invocaciones y alcance.

### T-0161 Â· decisiones de Ruben (2026-12-10)

- Nombre *Wizard of the Storm*; **sin invocaciones** (ni slimes ni ghosts): el ataque
  identitario es una cadena de hasta 3 puntos de electricidad (4 en fase 2).
- Shock = un frame congelado + brillo alto 0,2 s + fundido de ~1 s, sin DOT.
- El `impact` de Sprite Fusion se usa en cadena, beam, bolt y muerte; el boss invoca
  rayos con el **beam**; ropa **amarilla** (necesita shader de tono, el multiply no vale).
- Ticket reescrito sin orbe ni invocaciones; el 75 % de reducciÃ³n desaparece con ellas.

## 2026-12-10 Â· `buffy` Â· Salto al siguiente castillo y fichas de los tres bosses que faltan

- Ruben da la OST **por buena**: T-0158 y T-0160 pasan el F5 y sÃ³lo esperan el merge de
  `feat/audio-ost`.
- Debug nuevo: **`KP .` / `Ctrl+.`** salta a la siguiente puerta de castillo a la derecha.
  `WorldGenerator.next_castle_door_x()` reutiliza el recorrido de 64 chunks de
  `next_structure_x()` filtrando por `CASTLE_DOOR_STRUCTURE_PATH`; `DebugTools` gana
  `_teleport_to_castle()` y aterriza con `_travel_to_x()`. No entra en el castillo (la
  puerta sigue su regla de una visita, T-0134) y dentro no hace nada. Docs `player` y
  `world` y el README al dÃ­a; sin abrir Godot.
- Tickets **T-0163** (fuego/desierto), **T-0164** (hielo/nieve) y **T-0165**
  (vacÃ­o/cementerio) abiertos con propuesta de nombre, ataques, valores, FX y preguntas
  para Ruben. T-0150 actualiza su tabla. **No se empiezan** hasta su repaso. Ficheros
  previstos: `scripts/enemies/*wizard*`, `scripts/structures/castle/dungeon_generator.gd`,
  `assets/vfx/spritefusion/`, `docs/enemies.md`, `docs/dungeon.md`, `docs/fx.md`.

## 2026-12-11 Â· `buffy` Â· EspaÃ±ol en todos los textos (T-0166)

- Ruben pide que poner el juego en espaÃ±ol traduzca absolutamente todo, incluidas las
  descripciones de objetos. AÃ±adidas 116 claves `item.<id>.name`/`.desc` a
  `GameSettings.TRANSLATIONS` y ayudantes `Items.localized_name()` /
  `localized_description()` con `tr_key_or()` (reserva al inglÃ©s del `.tres`).
- Inventario (nombre, stats `inv.stat_*`, descripciÃ³n), tooltip del `ItemPickup`, tienda
  y `Bought %s`, `POISONED`, `Floor`/`Boss` del castillo y overlay de debug localizados.
  `InventoryScreen`, `ItemPickup`, `DungeonLayer` y `DebugTools` escuchan
  `language_changed` para relabelar en caliente.
- Docs `ui.md` e `items.md` con la nota del 2026-12-11; ticket **T-0166**. Sin abrir Godot:
  comprobaciÃ³n estÃ¡tica y cruce de los 58 ids contra el diccionario. Falta F5 en espaÃ±ol.

## 2026-12-11 Â· `buffy` Â· Fuera el checkout de ACE-Step 1.5 (T-0167)

- Ruben pide borrar el proyecto de ACE-Step 1.5 para recuperar GB, salvo que haya algo valioso.
  El disco estaba al 95 % (53 GB libres) y el checkout pesaba 29 GB, casi todo pesos (14 GB),
  `.venv` (6,4 GB) y `.cache` (8 GB).
- **SÃ­ habÃ­a algo valioso y no versionado**: `ost_gen.py` (captions, 64 pasos, SFT) y
  `make_loops.py` (compases, fade, denoise, ganancia estÃ¡tica). Se copian tal cual a
  `tools/ace-step/` y se borra el checkout entero, con sus logs y `ost_out/`.
- Hizo falta parar `acestep-api.exe` y su Ã¡rbol de procesos: mantenÃ­an bloqueados `.venv` y el
  Redis local. Resultado: **29 GB recuperados**, 82 GB libres.
- Reponerlo es clonar `github.com/ACE-Step/ACE-Step-1.5`, copiar los dos scripts junto a
  `cli.py` y dejar que baje los pesos otra vez; queda escrito en `docs/audio.md`. No merece
  repo propio.

## 2026-12-11 Â· `opencode-jorge` Â· Icono de Mucus Potion y ratas de Forest's Might (T-0138)

- PeticiÃ³n del usuario: icono nuevo para "slime potion" (el arte ya estaba en
  `assets/items/slime potion.png`) y efecto nuevo para *Fuerza de la naturaleza*
  (`Forest's Might` / `fuerza_bosque`).
- `resources/pocion_mocos.tres`: `icon` â†’ `res://assets/items/slime potion.png`.
- `forest_rat.gd` reescrito: `AnimatedSprite2D` + `SpriteFrames` desde la hoja de
  `assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/` (6 pelajes, 4 frames de
  32 px), pelaje al azar, corre al enemigo vivo mÃ¡s cercano, **un mordisco por enemigo**
  (`_bitten`) y `hit_damage() = hitbox_damage * 0.05 + 3` leÃ­do en cada golpe. La rata
  blanca tiene 1 % de soltar una moneda; el resto de pelajes no tiene ningÃºn efecto propio.
- `ForestForcePassive.gd` + `resources/fuerza_bosque.tres`: fuera `damage_per_tick`,
  `tick_seconds` y `block_projectiles`; entran `attack_ratio`, `base_damage` y
  `gold_chance`. Cadencia intacta (15 s, 8 s de vida, 180 px/s).
- Docs: `docs/passives.md`, `docs/items.md`, `vault/items/fuerza_bosque.md`,
  `vault/items/pocion_mocos.md`, `vault/items.md`, `vault/pasivas/arquero.md`,
  `vault/ideas.md`, `vault/roadmap.md`. Rama `enemy-changes`, sin F5.

## 2026-12-11 Â· `opencode-jorge` Â· Iconos de pickup al mismo tamaÃ±o en el mundo (T-0139)

- PeticiÃ³n del usuario: el **collar de huesos** (pickup de *Wolf Fang*,
  `resources/colmillo_lobo.tres` â†’ `assets/items/iconos/Icon34.png`) se ve demasiado
  grande en el mundo; debe verse como el resto de objetos soltados.
- Causa: `item_pickup.tscn` tiene `Sprite2D.scale = (2, 2)` para dibujar a 32 px los
  iconos de 16Ã—16; los cuatro iconos de 32Ã—32 (`Icon12`, `Icon34`, `slime potion.png`,
  `sanguine_ruby` â€” los mismos de `docs/ui.md`) salÃ­an a 64 px. En el HUD/inventario ya
  estaba resuelto con `expand_icon` (T-0072).
- `item_pickup.gd`: const `WORLD_ICON_SIZE` (32) y `_fit_icon_to_world_size()`, llamado
  en `_ready()` al pintar el icono (`sprite.scale = 32 / max(textura)`). Los de 16Ã—16
  siguen a Ã—2, sin cambio visual; alto del pickup, tooltip y colisiÃ³n intactos.
- Docs: `docs/loot.md` (bullet en *Pickup physics*). Rama `enemy-changes`, sin F5.

## 2026-12-11 Â· `opencode-jorge` Â· F5 #1 de las ratas de Forest's Might (T-0138)

- PeticiÃ³n del usuario tras probar: las ratas deben **ir por el suelo**, **hacer su animaciÃ³n
  de correr** y **spamear cada 7 s**; ademÃ¡s duda de que la rata blanca suelte oro.
- Causas encontradas: las patas caÃ­an 23 px bajo el suelo (`offset -8` frente a la fila 31 de
  la hoja) y la cadencia real era `interval + lifetime` = 23 s porque el temporizador no corrÃ­a
  mientras la rata vivÃ­a.
- `forest_rat.gd`: `FEET_OFFSET = 31`, `_hug_floor()` con `GroundProbe.rest_surface()` (Â±20 px),
  ciclo de animaciÃ³n avanzado a mano desde `_physics_process` (`_advance_walk`, 8 fps, solo
  mientras corre). `ForestForcePassive.gd`: `interval = 7`, temporizador siempre corriendo,
  `_rats` para limpiar en `on_unequip` y `SPAWN_OFFSET` a la altura del suelo.
- **Acuerdo**: el 1 % de oro de la rata blanca **se mantiene** (con 1 de cada 6 ratas blancas
  serÃ­an ~600 ratas para ver una moneda; el usuario prefiere dejarlo asÃ­).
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

- T-0170: `DebugTools._info_text()` aÃ±ade `N fps` con `Engine.get_frames_per_second()` y las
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

## 2026-12-15 - opencode-jorge - integraciÃ³n de `enemy-changes`

- TraÃ­dos todos los cambios de Jorge (`bf6ccb6`..`0e6ef44`) a `feat/tickets-abiertos` y fusionados a `main` sin perder T-0169/T-0170/T-0171 ni los jefes elementales.
- Conflictos resueltos a mano en `bad_faith_wizard.gd` (agujero negro + shuttle + teletransporte), `wizard_black_hole.gd/.tscn` (renombrado para no chocar con el `black_hole.gd` del mago de vacÃ­o), `dungeon_generator.gd`, `dungeon_layer.gd`, `debug_tools.gd`, `dark_fire_column.gd`, docs y vault.
- Ficheros: `scripts/enemies/`, `scenes/enemies/`, `scripts/structures/castle/dungeon_generator.gd`, `scripts/world/dungeon_layer.gd`, `scripts/debug_tools.gd`, `scripts/player.gd`, `scripts/collectables/`, `resources/`, `assets/items/`, `assets/vfx/spritefusion/`, `docs/*`, `vault/*`.
- Verificado con `--check-only`; sin F5 (el `.png` nuevo de Mucus Potion se importa al abrir el editor).

## 2026-12-15 â€” `buffy` â€” T-0172 FX de bosses con Sprite Fusion
Toca `scripts/fx/spritefusion_{ice,fire,embers}.gd`, `scripts/enemies/{ice_spikes,ice_nova,ice_wizard,fire_wizard,ember_puddle,ember_orb,basic_wizard,poison_wizard,poison_puddle,void_wizard}.gd`, `scripts/player_freeze.gd`, `assets/vfx/spritefusion/*.ts`, `docs/{fx,boss-fx-audit}.md` y vault. Commit en `fix/boss-vacio-agujero-jorge`.

## 2026-12-15 â€” `buffy` â€” T-0173 Hielo: pinchos que daÃ±an, FX al suelo y freeze infinito
Toca `scripts/enemies/{ice_spikes,ice_nova,ice_wizard,frost_wave}.gd`, `scripts/player_freeze.gd`, `scripts/fx/spritefusion_ice.gd`, `scripts/player.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0174 Orbe de veneno en parÃ¡bola

Toca `scripts/enemies/poison_orb.gd`, `scripts/collectables/poison_cloud.gd`, `scripts/enemies/poison_wizard.gd`, `docs/enemies.md`, `docs/fx.md` y vault. Rama `fix/boss-veneno-parabola`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0175 Orbe grande y nube de veneno

Toca `scripts/fx/spritefusion_poison.gd`, `scripts/fx.gd`, `scripts/collectables/poison_cloud.gd`, `scripts/enemies/poison_orb.gd`, `scripts/enemies/poison_puddle.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-orbe-grande-nube`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0176 Burbujas del telegraph, explosiÃ³n expansiva y nube de 6 s

Toca `scripts/fx/{poison_bubble_tex,poison_burst,spritefusion_poison}.gd`, `scripts/fx.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-burbujas-nube`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0177 Burbujas de Sprite Fusion y orbe al suelo

Toca `scripts/fx/{poison_bubble_tex,poison_burst}.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx,boss-fx-audit}.md` y vault. Rama `fix/veneno-burbujas-sf-y-suelo`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0178 Pulir burbujas y nube grande

Toca `scripts/fx/{poison_burst,spritefusion_poison}.gd`, `scripts/enemies/{poison_orb,poison_puddle}.gd`, `docs/{enemies,fx}.md` y vault. Rama `fix/veneno-pulido-burbujas-nube`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0179 Arena: laterales como muros sÃ³lidos

Toca `scripts/structures/castle/{castle_painter,castle_layout,castle_tiles}.gd`, `docs/dungeon.md` y vault. Rama `fix/arena-laterales-muros`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0180 Inventario sin lÃ­nea amarilla de stats

Toca `scenes/inventory/inventory_screen.{tscn,gd}`, `resources/ui/game_theme.tres`, `scripts/game_settings.gd`, `docs/ui.md` y vault. Rama `fix/inventario-quitar-stats-amarillos`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0181 Cajas: o monedas o consumible aleatorio

Toca `scripts/world/breakable_block.gd`, `docs/{loot,world}.md` y vault. Rama `feat/cajas-monedas-o-consumibles`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0182 CÃ©sped animado de luciÃ©rnagas

Toca `scripts/world/fireflies.gd`, `docs/{fx,world}.md` y vault. Rama `feat/cesped-animado-luciernagas`. Sin F5.

## 2026-12-16 â€” `opencode-jorge` â€” T-0183 CÃ©sped en todo el mundo con fÃ­sicas

- CÃ©sped de `fireflies.gd` (T-0182) movido a `scripts/world/swaying_grass.gd` (`SwayingGrass`) y nodo `swaying_grass` en `scenes/game.tscn`: visible en todo el sobremundo, dÃ­a y noche y en todos los biomas, en z 0 detrÃ¡s del jugador, con empuje y aplastado por resorte al pasar.
- `fireflies.gd` limpio de constantes, funciones y comentarios del cÃ©sped.
- Docs `docs/fx.md`, `docs/world.md`, ticket T-0183 (resuelto), changelog y estado al dÃ­a. Rama `feat/cesped-todo-mundo-fisicas`. Sin F5.

## 2026-12-16 Â· `buffy` Â· Mago elÃ©ctrico: relÃ¡mpago del cielo y fuera el rayo horizontal (T-0184)

- Rama `feat/mago-electrico-relampago` desde `main`. A peticiÃ³n de Ruben: completar el
  mago elÃ©ctrico con todos los efectos de Sprite Fusion; faltaba el `strike` de
  `lightning.ts` y el beam horizontal (`energy.beam`) se borra.
- `scripts/fx/spritefusion_lightning.gd`: modo `STRIKE` + `play_strike(at, hit_delay, seed)`
  con nube de tormenta, lÃ­der, triple rayo, chispas, humo, marca quemada y arcos reptantes.
- `scripts/enemies/lightning_strike.gd` (`LightningStrike`): aviso 0.7 s (0.6 en fase 2),
  14 de daÃ±o en radio 22 px a los pies, seÃ±al `struck` y lanzamiento del rayo.
- `scripts/enemies/electric_wizard.gd`: `CAST_STRIKE` en vez de `CAST_BEAM`; exports
  `strike_*` y dos pasadas en fase 2. Borrados `electric_beam.gd/.uid`.
- `scripts/fx/spritefusion_energy.gd`: solo `charge`; fuera `play_beam`.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al dÃ­a. Sin F5.

## 2026-12-16 Â· `buffy` Â· Pulido de FX elÃ©ctricos del mago de tormenta (T-0184)

- PeticiÃ³n de Ruben: nube mucho mejor, rayos en la posiciÃ³n del jugador con 0.2 s de
  aviso, FX elÃ©ctricos menos tiesos (como en la web), `impact` en los impactos de los
  rayos y mÃ¡s ceguera (flash).
- `scripts/fx/spritefusion_lightning.gd`: reescrito con rayos de horquillas recursivas y
  trazo grueso de 3 pasadas + glow, partÃ­culas propias con rebote/estelas/humo/polvo,
  `impact` de 1.6 s, `chain` con saltos entre puntos del suelo y `crackle` con arcos
  cortos; nube del `strike` a escala real de la receta, centrada y en 3 capas iluminadas;
  `play_impact()` con `ground_y` opcional.
- `scripts/enemies/lightning_strike.gd`: aviso 0.2 s y rayo visual en `_ready()`; el
  primer rayo cae con el daÃ±o. `electric_wizard.gd`: `strike_telegraph` 0.2 s en ambas
  fases. `chain_nodes.gd`: impactos con rebote en el suelo.
- `scripts/fx.gd`: flash del `strike` a alfa 0.6Â·k con 0.06 s de hold y 0.55 s de fade;
  `shock_screen()` a alfa 0.8, 0.3 s de hold y 1.3 s de fade; `damage_flash()` acepta
  `hold`/`fade`.
- Docs (`fx`, `enemies`) y vault al dÃ­a. Rama `feat/mago-electrico-relampago`. Sin F5.

## 2026-12-16 Â· `buffy` Â· Cadena visible antes del daÃ±o y nube sin cortes (T-0184)

- `scripts/enemies/chain_nodes.gd`: los arcos de la cadena se crean en `_ready()` junto
  a los aros y se ven saltar entre los puntos durante el aviso de 0.7 s (como las
  burbujas del charco de veneno); al golpear se relanzan 0.45 s con los impactos.
- `scripts/fx/spritefusion_lightning.gd`: nube rehecha en 4 capas de puffs redondos
  (20/26/34/30, Â±620 px) con culling de lo que queda fuera de cÃ¡mara; fuera el
  rectÃ¡ngulo plano que la cortaba en vertical.
- Docs (`fx`, `enemies`) y vault al dÃ­a. Rama `feat/mago-electrico-relampago`. Sin F5.

## 2026-12-18 Â· `buffy` Â· Contador de dÃ­a en el HUD (T-0193)
- AÃ±adido `UILayer/DayLabel` (`DAY 1` / `DÃ�A 1`) con `DayNightCycle.current_day()` y seÃ±al `day_changed`.
- Ficheros: `scripts/world/day_night.gd`, `scripts/game.gd`, `scripts/game_settings.gd`, `docs/ui.md`, `docs/world.md`, `vault/`.

## 2026-12-18 Â· `opencode` Â· Hielo: sin proyectil, pinchos sin freeze y salto reducido (T-0195)

- PeticiÃ³n de Ruben: quitar la onda de escarcha del mago de hielo; los pinchos no deben
  congelar; el freeze debe bloquear tambiÃ©n el ataque y, mientras dura, el salto conserva
  solo un 5 % de fuerza (se sigue rompiendo el bloque con 2-5 saltos); la nova sigue
  congelando si su radio alcanza al jugador.
- `ice_wizard.gd/.tscn`: fuera `projectile` y el cast de rÃ¡faga; borrados
  `frost_wave.gd/.uid` y `frost_wave.tscn`. RotaciÃ³n: nova (~30 %), pinchos, repel.
- `ice_spikes.gd`: solo daÃ±o; fuera `apply_freeze()`.
- `player.gd`: `_frozen` bloquea `_try_attack()`; salto con `FREEZE_JUMP_FACTOR` 0.05;
  `is_frozen_now()`. `BowPassive.gd`: no dispara congelado.
- Docs (`enemies`, `player`, `fx`, `boss-fx-audit`) y vault al dÃ­a. Rama
  `fix/boss-hielo-ajustes`. Sin F5.

## 2026-12-18 Â· `opencode` Â· Hielo: cristales en el mapa con congelaciÃ³n al salir (T-0196)

- PeticiÃ³n de Ruben: que el mago de hielo siembre cristales por el mapa como el charco de
  veneno; la congelaciÃ³n se da al salir y, si luego te chocas, solo hace daÃ±o.
- `scripts/enemies/ice_crystal.gd`: runa 1.1 s, `SpriteFusionIce.setup_crystals` 3 s,
  mÃ¡ximo 3 (el mÃ¡s viejo se rompe antes), parry y muerte lo rompen. Al abrir congela si el
  jugador estÃ¡ dentro; despuÃ©s ticks de 2 cada 0.5 s solo con daÃ±o.
- `scripts/enemies/ice_wizard.gd`: `CAST_CRYSTAL` (~40 %), nova (~30 %), pinchos; crÃ­a en
  el suelo bajo el jugador con `_ground_y_at()`.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al dÃ­a. Rama `fix/boss-hielo-ajustes`.
  Sin F5.

## 2026-12-18 Â· `opencode` Â· Hielo: orbe lento azul con estela y trayectoria (T-0198)

- PeticiÃ³n de Ruben: cambiar el proyectil lento que congela para que deje trayectoria y
  sea prÃ¡cticamente un recolor del proyectil brillante del mago de veneno, pero azul y lento.
- `scripts/enemies/frost_orb.gd` + `scenes/enemies/frost_orb.tscn`: `FrostOrb`, recolor
  azul del orbe de pÃ­xeles con halo de `poison_orb` (`CORE`/`BODY`/`RIM`), estela
  `CPUParticles2D` azul y `Line2D` de trayectoria; vuelo recto lento (140 px/s), 4 de daÃ±o
  + `apply_freeze()` al impactar, se destruye con golpes/guardia/parry y caduca a los 3,5 s.
- `scripts/enemies/ice_wizard.gd` + `scenes/enemies/ice_wizard.tscn`: vuelve `projectile`
  (un orbe, `burst_count = 1`, `burst_spread_deg = 0`) a la rotaciÃ³n (~20 %; cristales ~35 %,
  nova ~25 %, pinchos resto); `frost_wave` sigue borrado.
- Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al dÃ­a. Rama `fix/boss-hielo-ajustes`. Sin F5.
## 2026-12-18 Â· `buffy` Â· Dificultad exponencial y mÃ¡s enemigos (T-0194)
- `EnemyBase.difficulty_for()`: `1.06^(km) Ã— 1.25^dÃ­as Ã— 1.15 noche`, tope 4Ã—.
- `WorldSpawns.enemy_count_multiplier()`: ramp Ã— dificultad de distancia, tope Ã—3.
- Ficheros: `scripts/enemies/enemy_base.gd`, `scripts/world/world_spawns.gd`, `scripts/world_generator.gd`, `tools/progression_probe.gd`, `docs/`, `vault/`.

## 2026-12-18 Â· `buffy` Â· Sin topes y teleport a 500 m (T-0196)
- Dificultad y enemigos sin tope; Teleport a 8000 px con salto al suelo del destino.
- Ficheros: `scripts/enemies/enemy_base.gd`, `scripts/world/world_spawns.gd`, `scripts/world_generator.gd`, `scripts/player.gd`, `scripts/collectables/TeleportConsumable.gd`, `resources/teleport.tres`, `scripts/game_settings.gd`, `tools/progression_probe.gd`, `docs/`, `vault/`.
## 2026-12-17 Â· `opencode` Â· Dash y nube fija del mago de tormenta (T-0186)

- PeticiÃ³n de Ruben: aÃ±adir el dash del recipe `movement` de Sprite Fusion al boss de
  rayo, hacer que la nube ocupe todo el cielo de la arena y que se ilumine como aviso
  antes de un rayo del cielo.
- `assets/vfx/spritefusion/movement.ts` (MIT) y `scripts/fx/spritefusion_movement.gd`:
  portado solo `dash` con `play_dash(from_x, to_x, ground_y, seconds)`; fantasmas 12Ã—30,
  lÃ­neas de fricciÃ³n, polvo/humo/chispas, marca de suelo, aro de salida y glow azul.
- `scripts/enemies/electric_wizard.gd`: `CAST_DASH` (no repite seguido) con `dash_damage`
  12, `dash_distance` 400, `dash_time` 0.2, tinte cian `DASH_TELL` y lÃ­nea fijada al
  elegir cast; nube persistente en `_ready()` y liberada en `_on_death()`.
- `scripts/fx/spritefusion_lightning.gd`: `Mode.CLOUD`, `play_storm_sky()`, `warn_sky()`
  y `flash_sky()`; capas de puffs escaladas al ancho de la sala y luz con foco.
- Docs (`enemies`, `fx`, `boss-fx-audit`, README de recetas) y vault al dÃ­a.
  Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 Â· `opencode` Â· Tres rayos en posiciones guardadas (T-0187)

- PeticiÃ³n de Ruben: los tres rayos del rayo del cielo no deben caer en el mismo sitio;
  guardar la posiciÃ³n del jugador a 0.0, 0.5 y 1.0 s y tirar cada rayo en su posiciÃ³n
  guardada a 1.0, 1.5 y 2.0 s.
- `electric_wizard.gd`: `_spawn_strike()` guarda la X tres veces cada `strike_bolt_gap`
  0.5 s y crea un `LightningStrike` por punto con `strike_telegraph` 1.0 s en ambas
  fases; fuera `_second_strike()`, `strike_second_gap` y `strike_twice_in_phase_two`.
- `lightning_strike.gd` / `spritefusion_lightning.gd`: cada rayo usa un solo trazo
  (`strokes = 1`) y omite su nube local (`with_clouds = false`) para no tapar la nube
  persistente; el aviso luminoso se refresca en cada guardado y destella en cada caÃ­da.
- Docs (`enemies`, `fx`) y vault al dÃ­a. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-17 Â· `opencode` Â· Guardado 0.5 s antes y rendimiento de rayos/nube (T-0187)

- PeticiÃ³n de Ruben: adelantar medio segundo el guardado de cada posiciÃ³n y optimizar los
  efectos de relÃ¡mpago, sobre todo la nube persistente, que bajaban el rendimiento.
- `electric_wizard.gd`: `_spawn_strike()` arranca en `_pick_cast()` (0.5 s antes del
  fotograma de impacto); `_perform_attack()` deja el caso como no-op.
- `spritefusion_lightning.gd`: redibujado acotado con `_redraw_wait` a 1/30 s y nube en
  reposo a 10 fps (`CLOUD_IDLE_REDRAW`), 30 fps con aviso/destello/arcos; nube sin
  Dictionary por puff y con menos arcos (~17 -> ~11 por puff); estelas de plasma/chispa
  con `draw_line` en vez de `_line` pixel a pixel.
- Docs (`enemies`, `fx`) y vault al dÃ­a. Rama `feat/rayo-dash-nube`. Sin F5.

## 2026-12-18 â€” `opencode` â€” CÃ©sped con color de bioma y rata pegada al suelo (T-0188)

- PeticiÃ³n de Ruben: el cÃ©sped animado sigue sin cambiar de color segÃºn el bioma y la
  rata de Forest's Might vuela en vez de ir por el suelo con el salto automÃ¡tico.
- `world_generator.gd` / `swaying_grass.gd`: se trae el tinte de T-0185 (no estaba en
  esta rama); cada tile consulta `biome_color_at_world_x(x, "grass")` y aplica la rampa
  `GRASS_SHADES` sobre el color del bioma.
- `forest_rat.gd`: `CharacterBody2D` con gravedad, mÃ¡scara solo contra el mundo y
  `Area2D` hija para morder; corre hacia la X del enemigo y sube escalones de 16 px con
  `_try_step_up()` como el jugador. `FEET_OFFSET` corregido a 16 para que las patas
  queden en el suelo.
- `ForestForcePassive.gd`: la instancia se castea a `Node2D`; docs y vault al dÃ­a.
  Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 â€” `opencode` â€” Rendimiento del mundo abierto: cachÃ© de conteos de bioma (T-0189)

- PeticiÃ³n de Ruben: el mundo abierto va a ~15 fps y el castillo a 240; mirar quÃ©
  consume tanto y probarlo en el juego real.
- Sonda cargando la ranura 0 (Nieve, jugador inmortal): el `_draw()` del cÃ©sped costaba
  36 ms de 48; 34 ms eran `WorldBiomes._biome_counts_at_tile()` (257 casillas por
  consulta Ã— 48 tiles visibles Ã— cada frame).
- `world_biomes.gd`: cachÃ© `_counts_cache` por tile (tope 8192). MediciÃ³n tras el
  cambio: 20 -> ~90 fps (11 ms); el cÃ©sped baja a ~2,4 ms. Resto: partÃ­culas de nieve
  ~3 ms, filtro ~0,4 ms, `day_night` ~0,4 ms. Sonda temporal borrada.
  Rama `feat/cesped-bioma-rata-suelo`. Sin F5 manual.

## 2026-12-18 â€” `opencode` â€” Efectos opcionales atados a la calidad grÃ¡fica (T-0190)

- PeticiÃ³n de Ruben: efectos de veneno, luciÃ©rnagas de noche, elÃ©ctricos y de jefes
  elementales sin casillas propias; todos a la vez con Calidad grÃ¡fica.
- `vfx_settings.gd`: fuera las 4 claves y setters. `fx.gd`: `_high_quality_fx()`
  (HIGH) para veneno, rayos y kits elementales. `fireflies.gd`: sÃ³lo en calidad alta.
- `settings_panel.gd/.tscn`: fuera las 4 filas; `game_settings.gd`: fuera sus textos.
  `tools/fireflies_shot.gd`: alterna calidad baja/alta. Docs (`ui`, `fx`, `enemies`)
  y vault al dÃ­a. Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 â€” `opencode` â€” CÃ©sped animado oculto en calidad baja (T-0191)

- PeticiÃ³n de Ruben: que el cÃ©sped animado tambiÃ©n desaparezca con los grÃ¡ficos en Bajo.
- `swaying_grass.gd`: `_process()` consulta `GameSettings.quality` y oculta el nodo en
  LOW; limpia `_bend` y sale antes de `queue_redraw()`. En Alta vuelve solo.
- `docs/fx.md` y vault al dÃ­a. Rama `feat/cesped-bioma-rata-suelo`. Sin F5.

## 2026-12-18 â€” `buffy` â€” La cadena elÃ©ctrica daÃ±a por la lÃ­nea (T-0192)

- PeticiÃ³n de Ruben: en la cadena del boss elÃ©ctrico, no solo los puntos, tambiÃ©n la
  electricidad que los une debe hacer daÃ±o.
- `chain_nodes.gd`: `arc_half_width` 8 px; en `_hit_player()` un golpe extra de
  `damage` si los pies cruzan un segmento y ningÃºn punto los alcanzÃ³. Sin doble golpe.
- `electric_wizard.gd` y `docs/enemies.md` al dÃ­a. Rama `feat/cadena-electrica-dana`.
  Sin F5.

## 2026-12-18 â€” `buffy` â€” La nube de tormenta cubre todo el ancho y tapa lo de encima (T-0194)

- PeticiÃ³n de Ruben: que la nube cubra absolutamente todo en horizontal y que arriba
  de ella no se vea nada.
- `electric_wizard.gd`: medio ancho de la nube = medio ancho de sala + 700 px.
- `spritefusion_lightning.gd`: `_draw_storm_backing()`, masa `CLOUD_BACK` opaca detrÃ¡s
  y por encima de los puffs en `Mode.CLOUD`.
- `docs/fx.md`, `docs/enemies.md` y vault al dÃ­a. Rama `feat/nube-todo-ancho`.
  Sin F5.

## 2026-12-18 â€” `buffy` â€” El dash del mago elÃ©ctrico no hace daÃ±o (T-0195)

- PeticiÃ³n de Ruben: el dash del boss elÃ©ctrico es solo reposicionamiento; sin daÃ±o
  directo ni de contacto.
- `electric_wizard.gd`: fuera `dash_damage` y `_hit_player_with_dash()`; aÃ±ade
  `is_harmless_contact()` con `_dash_active`. `enemy_base.gd` + `player.gd`: el
  contacto genÃ©rico salta cuerpos inofensivos ahora mismo.
- Docs (`enemies`, `fx`, `player`) y vault al dÃ­a. Rama `feat/dash-sin-dano`.
  Sin F5.

## 2026-12-18 â€” `buffy` â€” Rayos mÃ¡s difÃ­ciles y cadena de cargas (T-0197)

- PeticiÃ³n de Ruben: los 3 rayos son demasiado fÃ¡ciles de esquivar (guardar posiciÃ³n
  bastante mÃ¡s posterior) y cada rayo debe dejar una carga que se conecte en cadena
  cuando acaben los rayos.
- `electric_wizard.gd`: `strike_telegraph` 0.35 s (ambas fases), primer aro retrasado
  para mantener 1.0/1.5/2.0 s; `_on_strike_struck()` aÃ±ade carga y conecta al tercer rayo.
- `chain_nodes.gd`: modo live `setup_live/add_charge/connect_chain`; sin arcos hasta
  conectar, luego aviso y descarga normales. T-0195/T-0196 ya estaban cogidos en otra
  rama, por eso este es T-0197.
- Docs (`enemies`, `fx`) y vault al dÃ­a. Rama `feat/rayos-cadena`. Sin F5.

## 2026-12-18 â€” `buffy` â€” Las nubes vuelven a verse (T-0198)

- Ruben: ya no hay nubes. Causa: `_draw_storm_backing()` de T-0194 usaba `CLOUD_BACK`,
  el mismo tono que el cuerpo de las capas 0 y 1 de puffs; sobre fondo oscuro los puffs
  se fundÃ­an con el fondo.
- `spritefusion_lightning.gd`: nuevo `CLOUD_DEEP` (0.008, 0.006, 0.02) en el fondo.
- Docs (`fx`) y vault al dÃ­a. Rama `fix/nubes-visibles`. Sin F5.

## 2026-12-18 â€” `buffy` â€” Rama de fusiÃ³n para pruebas de Ruben

- Nueva rama `fusion/test-ruben` (sin tocar `main`) que une `fix/boss-hielo-ajustes`,
  `feat/dia-hud` y `fix/nubes-visibles`; conflictos resueltos a favor de los cambios
  nuevos de hielo en `docs/enemies.md`, y con ambos lados en `docs/fx.md` y vault.
- Acuerdo: cada agente sigue desarrollando en su rama y, cuando un cambio estÃ©
  acabado, lo mergea en `fusion/test-ruben` (nunca commit directo a `main`).

## 2026-12-18 Â· `buffy` Â· Objeto exclusivo del boss elÃ©ctrico: Storm Capacitor (T-0199)

- Nueva pasiva `StormChargePassive` + `StormCharge` + `StormChargeBolt` y recurso
  `resources/condensador_tormenta.tres`: cargas especiales que se pegan al enemigo
  golpeado, buscan al enemigo sin carga mÃ¡s cercano a 12 m, disparan un proyectil a
  30 m/s (50 % del ataque) que deja otra carga y forman una cadena al nacer cerca de
  otras cargas (20 % del ataque una vez, el doble con carga). Medidas en metros (16 px).
- Calidad nueva `Boss` en `Items.quality` con color cian en inventario y tooltip;
  `electric_wizard.tscn` suelta Storm Capacitor al 100 %; debug KP2; textos EN/ES.
- Docs (`passives`, `items`, `enemies`, `loot`, `ui`) y vault al dÃ­a. Rama
  `feat/objeto-boss-electricidad` (commit `aee8059`) mergeada en `fusion/test-ruben`
  (conflictos de docs/vault resueltos conservando ambos lados). Sin F5.
## 2026-12-18 â€” `buffy` â€” Nubes pasando de fondo en la arena del boss (T-0200)

- PeticiÃ³n de Ruben: en las bossfights (cima del castillo) que se vean nubes pasar de
  fondo, sin las montaÃ±as, para dar sensaciÃ³n de subida rÃ¡pida.
- `scripts/structures/castle/arena_clouds.gd`: `ArenaClouds` dibuja `cloud.png` en 3
  filas con deriva izquierda (24/42/64 px/s) sobre `ArenaSky`, z = -5, bajo `Back`.
- `dungeon_generator.gd`: `_update_arena_sky()` crea y configura el nodo. Docs
  (`dungeon`) y vault al dÃ­a. Rama `feat/nubes-fondo-arena`, mergeada en
  `fusion/test-ruben`. Sin F5.

## 2026-12-18 Â· `opencode` Â· Parry con impacto direccional, aviso y bloqueo (T-0201)

- PeticiÃ³n de Ruben: el FX del parry es soso; investigaciÃ³n exhaustiva y plan completo +
  hitstop de 2 frames. El id T-0199 ya estaba cogido en `fusion/test-ruben` (Storm
  Capacitor), asÃ­ que el ticket es **T-0201**.
- Implementado: `SpriteFusionParry` direccional, `ParryCue` (ventana de 0.2 s y bloqueo
  normal), `fx.parry/parry_ready/block`, reacciÃ³n del jugador (destello dorado y
  retroceso de 2-3 px) y aviso cian del guerrero apuntado al jugador.
- Revisado con `tools/parry_shot.gd` (capturas 1Ã—/2Ã—/cian/ventana/bloqueo y comprobaciÃ³n
  de la ruta real de guardia). Contratos intactos: daÃ±o, 0.2 s de ventana, 0.3 s de
  cooldown, 30 de estamina y seÃ±al `parried`. Sin F5.
- Rama `feat/parry-vfx` (commit `7a647ae`) mergeada en `fusion/test-ruben`; conflictos de
  docs/vault resueltos conservando ambos lados y `resources/teleport.tres` conserva el
  teleport de 500 m de la rama de fusiÃ³n.

## 2026-12-18 â€” `buffy` â€” El checkout principal se queda fijo en `fusion/test-ruben`

- PeticiÃ³n de Ruben: en su carpeta del proyecto siempre la rama de integraciÃ³n
  (`fusion/test-ruben`) para poder testear; los agentes desarrollan aparte y mergean.
- Regla escrita en `AGENTS.md` y `vault/README.md`: los agentes trabajan en worktrees
  enlazados (`.worktree-<slug>/`, aÃ±adido a `.gitignore`) y nunca cambian la rama ni
  dejan cambios en la carpeta principal; lo acabado se mergea en `fusion/test-ruben`.
- `vault/estado.md` actualizado con la norma. Sin F5.

## 2026-12-18 Â· `opencode` Â· Fix parser de StormChargePassive (T-0199)

- Error reportado: `Function "get_tree()" not found in base self` en
  `StormChargePassive.gd`. La pasiva extiende `Collectable` â†’ `Items` â†’ `Resource`, donde
  `get_tree()` no existe.
- AÃ±adido `_scene_tree()` desde `_player.get_tree()` y usado en `_find_target()`,
  `_world_parent()` y `_vfx_enabled()`, con salida segura si `_player` no es vÃ¡lido.
- Rama `fix/storm-passive-parser` en worktree enlazado `.worktree-fix-storm-parser`,
  mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 Â· `buffy` Â· Objeto exclusivo del boss de veneno: Venom Bloom (T-0202)

- Pasiva `Boss` del Wizard of the Rot (`resources/venom_bloom.tres`, drop 100 %):
  la estocada que daÃ±a a un enemigo lanza una vez por estocada un abanico de veneno
  de 11,25 m y Â±65Â° (11 partÃ­culas); los enemigos del cono reciben 4 dps / 4 s, sin
  daÃ±o directo. Medidas en metros.
- `VenomBloomPassive.gd`, `PoisonFan` en `scripts/fx/poison_fan.gd`, gancho
  `on_player_melee_hit` en `PassiveItems`/`PlayerPassives` + `player.gd`, drop en
  `poison_wizard.tscn`, debug KP2 y textos EN/ES.
- Docs y vault al dÃ­a; sin F5.

## 2026-12-18 â€” `buffy` â€” Lluvia siempre en el cementerio (T-0203)

- PeticiÃ³n de Ruben: que en el cementerio llueva siempre con la receta `rain` de Sprite
  Fusion (https://www.spritefusion.com/pixel-art-vfx/rain). T-0202 ya estaba cogido por
  Venom Bloom, asÃ­ que el ticket es **T-0203**.
- `assets/vfx/spritefusion/rain.ts` (MIT) guardada y portada a
  `scripts/world/spritefusion_rain.gd` (`SpriteFusionRain`): gotas inclinadas en tres
  profundidades, coronas/anillos en el suelo, gotitas y niebla baja, en world space y
  siguiendo `ground_y_at()` por tile.
- `Biome.rain_density` nuevo (cementerio 1.0, resto 0), mezclado en la transiciÃ³n en
  `WorldBiomes.rain_density_at_world_x()` y `WorldGenerator.rain_density_at_world_x()`.
- `BiomeParticles` crea el quinto emisor `rain`; se oculta con el clima en el castillo y
  la calidad Baja reduce gotas y niebla sin apagarlo.
- Docs (`fx`, `biomes`, `world`), README de recetas y vault al dÃ­a. Rama
  `feat/lluvia-cementerio`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 Â· `buffy` Â· Ajustes del boss de hielo y arena nevada (T-0204)

- Orbe de hielo: uno solo por ataque (`burst_count = 1` forzado en `_shoot_burst()` y en
  `ice_wizard.tscn`) y mucho mÃ¡s lento (140 â†’ 60 px/s; `frost_orb.gd` dura 6 s).
- Nova de hielo: carga de 0.8 â†’ 1.8 s (`nova_charge` / `charge_time`).
- Cristal: fuera el cÃ­rculo de aviso; `TelegraphSparkles` (30 estrellas de hielo) marca
  la zona durante 1.1 s, se apaga al erupcionar o con parry y respeta Calidad grÃ¡fica.
- Arena del boss de hielo: `ArenaSnow` (manta de nieve en suelo, masas laterales y
  almenas de puertas) y nevada fuerte en `_spawn_arena_atmosphere()` (170 copos).
- Docs (`enemies`, `fx`, `dungeon`) y vault al dÃ­a; sin F5.

## 2026-12-18 â€” `buffy` â€” Cierre del ajuste de parry de opencode (T-0201)

- Se continÃºa el trabajo exportado de opencode en `fix/parry-fx-fit`: el efecto de parry
  estaba demasiado subido y grande respecto al sprite del jugador.
- `SpriteFusionParry.size` 1.0 â†’ 0.7 (rango 0.4â€“2.0) y `fx.parry()` lo fija en 0.7.
- `player.gd`: `PARRY_FX_OFFSET = (0, 2)` para parry, bloqueo y aviso de ventana (antes
  -26 px, por encima del sprite); `PARRY!` pasa a -26 px desde el ancla para quedar sobre
  la cabeza. `tools/parry_shot.gd` alineado con el nuevo ancla.
- Capturas de opencode con `tools/parry_shot.gd` (1Ã—/2Ã—, cian, ventana, bloqueo y ruta
  real) revisadas. Docs (`fx`, `player`), ticket T-0201, changelog y estado al dÃ­a. Rama
  `fix/parry-fx-fit`, mergeada en `fusion/test-ruben`. Sin F5.

## 2026-12-18 â€” `buffy` â€” `fusion/test-ruben` a `main`

- PeticiÃ³n de Ruben: traer primero `origin/main` (PR #19, movimiento y agarres) a
  `fusion/test-ruben` y despuÃ©s fusionar todo en `main`.
- Conflictos en `scripts/player.gd` y `scripts/fx.gd` resueltos conservando ambos lados:
  `_apply_damage` con `attacker_position` y bloqueo por agarre; `fx.parry()` direccional
  con `text` opcional y hitstop del jugador. `enemy_grab.gd` adapta su llamada a `parry`.
- Merge en `main` publicado. Sin F5.

## 2026-12-18 Â· `buffy` Â· Dificultad lineal con topes (T-0205)

- Elegidas por Ruben: cantidad de enemigos "Suave" (desde Ã—0.5, +0.05/trozo, tope Ã—2.0
  en el trozo 31) y stats "A" (distancia `1+0.02/km` mÃ¡x Ã—2.0; dÃ­as `1+0.06/dÃ­a` mÃ¡x
  Ã—1.40; noche Ã—1.15; tope total Ã—2.5).
- `EnemyBase.difficulty_for()` lineal con topes; `WorldSpawns.enemy_count_multiplier()`
  solo rampa lineal (fuera `1.06^km`); exports y `world_spawner.gd` al dÃ­a; probe
  `progression_probe.gd` actualizado; docs (`enemies`, `world`) y vault.
- Sin F5.

## 2026-12-18 Â· `buffy` Â· Selector de objetos debug en KP . (T-0206)

- PeticiÃ³n de Ruben: que `KP .` abra un inventario para coger los objetos que quiera en
  vez de uno aleatorio.
- Nuevo `DebugItemPicker` (`scenes/inventory/debug_item_picker.gd`) con todos los objetos
  de `resources/` en rejilla, pausa, clic para dar y Esc/`KP .` para cerrar.
- `DebugTools` abre el selector con `KP .`; `Ctrl+.` sigue saltando al castillo.
  `Inventory.debug_give_item()` sustituye a `_give_debug_item()` y se borran las claves
  aleatorias `KP 1` / `KP 2`.
- Docs (`items`, `player`, `ui`, `passives`, `README`), ticket T-0206, changelog y estado.
  Rama `feat/debug-item-picker`, sin F5.

## 2026-12-18 Â· `buffy` Â· Ajustes de Venom Bloom y Storm Capacitor (T-0207)

- PeticiÃ³n de Ruben: Venom Bloom se activa siempre (no al golpear) con 20 % menos de
  Ã¡rea; Storm Capacitor lanza proyectiles cada segundo sin apuntar a enemigos con carga,
  y la cadena aparece cada segundo (prÃ¡cticamente permanente).
- `VenomBloomPassive`: abanico en `on_player_attack_started()` (toda estocada, acierte o
  falle), alcance 11,25 â†’ 9 m; fuera `_fan_used` y `on_player_melee_hit()`.
- `StormChargePassive`: `fire_interval_seconds` 1.0; `chain_interval_seconds` 1.0 con
  `_trigger_chains()` por grupos conexos; `_is_target_reserved()` con `bolt.target` para
  no repetir objetivo en vuelo; impacto sin renovar carga si el objetivo ya la tiene.
- Recursos, `game_settings.gd` EN/ES, docs (`passives`, `items`, `enemies`, `fx`) y vault.
- Sin F5.

## 2026-12-18 Â· `buffy` Â· QTE de agarre raro (T-0208)

- PeticiÃ³n de Ruben: que los enemigos activen el QTE de agarre solo de vez en cuando
  (10-20 %).
- `orc.gd` 0.35 â†’ 0.15; `skeleton.gd`, `slime.gd`, `viking.gd` 0.3 â†’ 0.15.
- Flujo de `EnemyGrab`, enfriamiento de 8 s y bloqueo inicial de 3.2 s sin cambios.
  `docs/enemies.md`, ticket T-0208, changelog y estado. Rama `feat/qte-raro`, sin F5.

## 2026-12-18 Â· `buffy` Â· FX de veneno de Venom Bloom segÃºn Sprite Fusion (T-0209)

- PeticiÃ³n de Ruben: los FX de veneno son solo burbujas; acercarlos al de la pÃ¡gina de
  Sprite Fusion (sobre todo Venom Bloom) y quitar el marcador que indica adÃ³nde va el veneno.
- Analizada la pÃ¡gina y la receta MIT `assets/vfx/spritefusion/poison.ts`: gas tÃ³xico
  como humo (puffs en capas con ruido, crecimiento y oscurecimiento), burbujas con aro,
  brillo y pop, gotas con gravedad, motas; 8 tonos y Bayer.
- `PoisonFan` reescrito como canvas RGBA8 con esos elementos; fuera cuÃ±a, arco y
  `PoisonBubbleTexture`. Sigue con 9 m, Â±65Â°, 11 burbujas, 4 dps / 4 s y toggles de VFX.
- Docs (`fx`, `passives`), vault (`items/venom_bloom`, ticket T-0209, changelog, estado).
- Sin F5.

## 2026-12-24 - `opencode` - Pantalla de muerte: salir al tÃ­tulo (T-0211)

- PeticiÃ³n de Ruben: el botÃ³n de salir al morir debe volver al tÃ­tulo, no cerrar el juego.
- `scripts/ui/death_screen.gd`: fuera el botÃ³n y handler de salir del juego; queda
  `_back_to_menu()` (despausa y carga `scenes/main_menu.tscn`).
- `scenes/ui/death_screen.tscn` y `scripts/game_settings.gd`: Ãºnico botÃ³n
  `Exit to title` / Â«Salir al tÃ­tuloÂ»; fuera la clave `death.quit`.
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

- PeticiÃ³n de Ruben: el FX de parry aparecÃ­a demasiado a la derecha; compararlo con
  capturas propias y dejarlo un poco por delante del personaje.
- `scripts/player.gd`: `PARRY_FX_OFFSET` `(0, 2)` â†’ `(-5, 2)` y nuevo
  `_parry_fx_position()` que espeja la X con `_facing_right`; parry, bloqueo y aviso de
  ventana de guardia lo usan.
- `tools/parry_shot.gd`: ancla real y capturas en la cachÃ© del sistema
  (`godotsintesi_parry/`), vÃ¡lido en Windows y Linux.
- Capturas 1Ã—/2Ã—, derecha e izquierda y comprobaciÃ³n de guardia revisadas (parry
  100 â†’ 100; bloqueo 100 â†’ 100, estamina 100 â†’ 60). Docs (`fx`), ticket T-0213,
  changelog y estado. Rama `fix/parry-posicion`, mergeada en `fusion/test-ruben`.
  Sin F5 manual.

## 2026-12-24 - `opencode` - Parry al frente de la pose de guardia y controles remapeables (T-0214)

- PeticiÃ³n de Ruben: el FX de parry seguÃ­a demasiado a la izquierda con `(-5, 2)`;
  compararlo con la animaciÃ³n de parry y permitir cambiar los controles de atacar y
  defenderse en Ajustes.
- `scripts/player.gd`: `PARRY_FX_OFFSET` a `(4, 2)`, alineado con el frente del escudo de
  la animaciÃ³n `defend`; ataque y defensa leen las acciones `attack` y `guard`.
- `project.godot`: acciones `attack` (clic izquierdo) y `guard` (clic derecho y E).
- `scripts/game_settings.gd`: `attack` y `guard` en `ACTION_SLOTS` y remapeo de botones de
  ratÃ³n con cÃ³digos negativos (-1/-2/-3), textos EN/ES.
- `scripts/ui/settings_panel.gd`: captura de teclas o botones de ratÃ³n en `_input`, Esc
  cancela. `tools/parry_shot.gd`: pose `defend` y ancla real.
- Verificado con capturas propias contra `Defend.png`, panel con 11 filas y remapeo en
  memoria; docs (`fx`, `player`, `ui`), ticket T-0214, changelog y estado. Rama
  `fix/parry-controls`, mergeada en `fusion/test-ruben`. Sin F5 manual.


- **2026-12-27 — opencode**: reclamo T-0215 (SFX y ambientes CC0) en rama/worktree eat/audio-sfx. Ficheros: scripts/audio/sfx.gd, scripts/audio/ambience.gd, scripts/fx.gd, scripts/player.gd, scripts/enemies/**, scripts/game.gd, scripts/ui/**, scripts/world/dungeon_layer.gd, scenes/inventory/inventory_screen.gd, scripts/collectables/consumable.gd, ssets/audio/sfx/**, docs/sfx.md, docs/audio.md, AGENTS.md, project.godot.

## 2027-01-01 Â· `buffy` Â· Apertura de tickets T-0216â€¦T-0219

- PeticiÃ³n de Ruben: abrir tickets para (1) boss de vacÃ­o (fantasmas en vez de caballeros, arreglar el agujero negro de Sprite Fusion y aÃ±adir el rayo `holy-light` recolorido), (2) arreglar y acabar el boss de fuego, (3) rendimiento de FX y juego con prueba de fuego (todos los objetos, inmortal, teletransporte lejano y muchos enemigos) y (4) botÃ³n de ayuda/guÃ­a en el menÃº principal.
- Creados `vault/tickets/pendientes/T-0216-boss-vacio-fantasmas-agujero-negro-holy-light.md`, `T-0217-boss-fuego-arreglar-y-acabar.md`, `T-0218-rendimiento-fx-prueba-de-fuego.md` y `T-0219-menu-principal-boton-ayuda-guia.md`.
- Actualizados `vault/roadmap.md` y `vault/estado.md`; sin cambios de cÃ³digo ni de docs de sistemas.
- Rama `docs/tickets-boss-fx-perf-help`, worktree `.worktree-tickets`, mergeada en `fusion/test-ruben`.


## 2027-01-01 · `fusion/test-ruben` · T-0216 y T-0217 (boss de vacío y boss de fuego)

- **T-0216 (`void_wizard.gd`, `spritefusion_holy_light.gd`)**: `void_wizard._summon_wave()` invoca dos fantasmas (`ghost.tscn`) con escala `0.75` y tinte oscuro manteniendo el corte de daño del 75 % y `_living_summons()`; añadido `SpriteFusionHolyLight` (versión smite con paleta violeta del vacío) como cast telegrafiado en `_spawn_fire_column()`.
- **T-0217 (`fire_wizard.tscn`)**: limpiadas las referencias muertas a `ember_orb.tscn` y `dark_fire_column.tscn` que no usa la rotación de `fire_wizard.gd`; verificada la guarda de invulnerabilidad en `_physics_process()`. Pendiente de F5.

## 2027-01-01 · `buffy` · T-0218 rendimiento FX y T-0219 Ayuda del menú

- **T-0218** (`fix/perf-fx`, `.worktree-perf-fx`): presupuestos de nodos vivos en `fx.gd` escalados por calidad para sangre/veneno/números/ráfagas; redibujado 30 fps en `SpriteFusionBlood` (10 fps en reposo), `PoisonFan`, `PoisonAura`, `SpriteFusionPoison`, `SpriteFusionEmbers`, `PickupSparkles` y `StormCharge`; crackle eléctrico a 15 fps; límites de auras de veneno enemigas y nodos `lightning_fx`/estrellas de cadena; caché de densidad de lluvia por columna en `SpriteFusionRain`; `docs/performance.md` y fila en el índice de `AGENTS.md`.
- **T-0219** (`feat/menu-help`, `.worktree-menu-help`): `HelpPanel` (`scenes/ui/help_panel.tscn`, `scripts/ui/help_panel.gd`) con guía EN/ES en scroll, botón Help/Ayuda en `main_menu.tscn`, apertura/cierre con Back/Esc y foco de vuelta en Help, claves `help.*` y `menu.help`, comprobación en `tools/ui_probe.gd`, `docs/ui.md` al día.
- Tickets T-0218/T-0219 movidos a `vault/tickets/resueltos/`; roadmap, changelog y estado actualizados. Ambas ramas mergeadas en `fusion/test-ruben` y pusheadas.
- **Limitación:** sin binario de Godot en el entorno del agente; solo revisión estática y `git diff --check`. Queda pendiente F5: medir FPS reales de T-0218 y probar visualmente Help (EN/ES, scroll, Esc/Back, foco) de T-0219.


## 2027-01-01 · `buffy` · Reclamo T-0220 (ayuda visual con GIFs)

- Feedback de Ruben tras F5: los títulos de sección de `HelpPanel` salen más pequeños que el cuerpo y la guía es un muro de texto. Pide mejorarla mucho y añadir un GIF de ejemplo por sección.
- Reclamo T-0220 en rama `feat/help-visual` / worktree `.worktree-help-visual`: variaciones de tema para la ayuda, tarjetas con vista animada (`HelpPreview` sobre spritesheets), seis GIFs generados con PIL desde sprites del juego y docs/probe al día.
- Ficheros previstos: `resources/ui/game_theme.tres`, `scenes/ui/help_panel.tscn`, `scripts/ui/help_panel.gd`, `scripts/ui/help_preview.gd`, `assets/ui/help/**`, `tools/help_gifs.py`, `tools/ui_probe.gd`, `scripts/game_settings.gd`, `docs/ui.md`, `vault/**`.


## 2027-01-01 · `buffy` · T-0220 cerrado (ayuda visual con GIFs)

- **Tema**: `HelpPanelTitle` (28 px), `HelpSectionTitle` (20 px dorado), `HelpBody` (14 px) y `HelpCard`; los títulos de sección ya son mayores que el cuerpo (antes `SectionTitle` 13 px < `DialogBody` 16 px).
- **Panel**: `HelpPanel` 744×408 con cabecera, subtítulo `help.subtitle` EN/ES, scroll y seis tarjetas con vista animada 176×96 (`HelpPreview`, 24 frames a 12 fps con `AtlasTexture`).
- **Assets**: `tools/help_gifs.py` genera los seis spritesheets `assets/ui/help/help_*_sheet.png` (con `.import`) y los GIF `docs/ui-help-*.gif` desde sprites del juego; revisados con PIL.
- **Docs/probe**: `docs/ui.md`, `tools/ui_probe.gd` (variaciones y tamaño 744×408), ticket T-0220 movido a `resueltos/`, roadmap/changelog/estado al día. Rama `feat/help-visual`, mergeada en `fusion/test-ruben`.
- **Limitación:** sin Godot/F5 en el entorno del agente; pendiente comprobar en F5 el panel a 768×432, scroll, animaciones, EN/ES, Back/Esc y foco.


## 2027-01-01 · `buffy` · Reclamo T-0221 (GIFs más suaves y nuevas secciones)

- Feedback de Ruben: los GIFs a veces se ven raros, con cosas que desaparecen de golpe o transiciones bruscas, pero le gustan; faltan Estructuras, Bosses, Objetos y Días.
- Reclamo T-0221 en rama `feat/help-visual-2` / worktree `.worktree-help-visual-2`: pulir bucles/transiciones de los 6 GIFs existentes (fundidos, entradas/salidas por borde, muertes suaves, cruces) y añadir `help_days`, `help_structures`, `help_bosses` y rehacer `help_items` (objetos sin tienda; la tienda pasa a Estructuras).
- Ficheros previstos: `tools/help_gifs.py`, assets `assets/ui/help/**`, GIFs `docs/ui-help-*.gif`, `scenes/ui/help_panel.tscn`, `scripts/game_settings.gd`, `docs/ui.md`, `vault/**`.


## 2027-01-01 · `buffy` · T-0221 cerrado (GIFs suavizados y nuevas secciones de ayuda)

- **Animaciones**: `tools/help_gifs.py` regenerado con bucles suavizados (`loop_fade`, easing, movimiento periódico, partículas) para los 6 GIFs existentes; `help_items` rehecho sin tienda y nuevas `help_days`, `help_structures` y `help_bosses` (30 frames). Spritesheets e `.import` nuevos en `assets/ui/help/` y GIFs en `docs/`.
- **Ayuda**: `HelpPanel` con 9 tarjetas (Goal, Controls, World, Days, Structures, Combat, Bosses, Items, Saves); claves EN/ES nuevas en `scripts/game_settings.gd` (`days_*`, `structures_*`, `bosses_*`) y textos de mundo/objetos/jefes corregidos (solo se garantiza el drop de pasivas exclusivas confirmadas).
- **Verificación**: revisión visual de frames con PIL (sin temporales), validación estática de escena/claves/sheets/GIFs/imports, `py_compile` y `git diff --check`. Ticket movido a `resueltos/`, roadmap/estado/changelog al día. Rama `feat/help-visual-2`, mergeada en `fusion/test-ruben`.
- **Limitación:** sin Godot/F5 en el entorno; queda abrir Help/Ayuda en EN/ES y revisar las 9 tarjetas, scroll, animaciones y Back/Esc/foco.

## 2027-01-02 · `buffy` · Barra de ciclo y spawn atrás (T-0222, T-0223)

- Añadida `UILayer/CycleBar` con `DayNightCycle.cycle_progress()`/`in_night_half()` y variaciones de tema dorada/azul; el jugador, el arbusto y el 0 m pasan a la columna 42 para que la salida automática corra en llano sin tocar la generación.
- Ficheros: `scripts/game.gd`, `scripts/world/day_night.gd`, `scripts/world_generator.gd`, `scripts/world/world_decor.gd`, `resources/ui/game_theme.tres`, `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`, `tools/ui_probe.gd`, docs y vault. Rama `feat/hud-ciclo-spawn`.
- Comprobado con Godot 4.7.2 (probe y capturas).

## 2027-01-02 · `buffy` · Auditoría visual de los bosses de vacío y fuego (T-0216, T-0217)

- Investigación con capturas reales de los 5 bosses con `tools/boss_shot.gd` (Godot 4.7.2, 1920×1080) y comparación contra hielo/electricidad/veneno; resumen en `docs/boss-audit/` (antes/después) y `docs/boss-fx-audit.md`.
- **Fuego** (`feat/bosses-void-fire-audit`): `flame_wave.gd` y `flame_pillars.gd` nuevos con telegrafía clara y sprites en capas; `ember_orb.gd` (halo/estela/guía, charco al suelo y `land()` diferido), `ember_puddle.gd` (sello y parche de 38 px), `fire_wizard.gd` (ráfagas con parche de fuego), `spritefusion_fire_fx.gd` (frames más grandes), `dungeon_generator.gd` (fuera la tira `heat` de la arena).
- **Vacío**: `spritefusion_holy_light.gd` reescrito (sello/columna guía visibles; haz pixel-art con dither, anillo, púas, chispas y quemadura), sin tocar `void_wizard.gd` ni `wizard_black_hole.gd` (tienen WIP ajeno sin commitear en la carpeta principal; el brillo del agujero por debajo del suelo queda pendiente).
- Verificado con capturas `firefinal_*` y `voidv_*` y logs sin errores de script; sin F5 manual. Docs `enemies.md`, `fx.md`, `boss-fx-audit.md`; tickets movidos a `resueltos/`, roadmap/changelog/estado al día. Worktree `.worktree-boss-audit`, rama `feat/bosses-void-fire-audit`.

## 2027-01-02 · `buffy` · Limpieza de assets (T-0224)

- Auditoria de `assets/` contra referencias de scripts, escenas, recursos, tools y tablas de audio; borrados 1640 archivos sin uso (packs `19+ icons`, `mystic_woods_free_2.2`, `Tiny RPG...`, `old_map`; 1211 de `items/`, 246 de `potions/`; frames, tiles y `.DS_Store`). Se conservan `map/structures/dessert_tiles.png` (T-0111), `vfx/spritefusion/` (fuentes y licencia) y `assets/downloads/` (ignorado).
- Docs: `docs/assets.md`; `AGENTS.md` indexado; `.local/` anadido a `.gitignore` para capturas locales de los bosses (galeria local en `.local/boss-audit/`, no versionada). Rama `feat/assets-cleanup`; verificado sin rutas `res://assets/` rotas, sin Godot/foto.

## 2027-01-02 · `buffy` · Fuego: pilares, ola, charco y quema del jugador (T-0225)

- Feedback de Ruben sobre las capturas de T-0217: pilares atravesando el suelo, aviso de ola con bloques, charco flotando y quema invisible. Fixes en `flame_pillars.gd` (ancla por borde inferior), `flame_wave.gd` (carril y muro con `SpriteFusionFire`), `ember_puddle.gd` (banda plana de 4 px), `spritefusion_fire.gd` (modo actor `play_on_actor`, lean y `release_follow`) y `player.gd` (`show_burn_fx`); llamadas en `ember_orb.gd`, `flame_pillars.gd`, `flame_wave.gd`, `ember_puddle.gd` y `dark_fire_column.gd`.
- Capturas nuevas con `tools/boss_shot.gd -- Desert` (Godot 4.7.2, sin errores): `desert_after_pillars_3.png`, `desert_after_wave_0.png`, `desert_after_wave_2.png`, `desert_after_orbs_3.png` y `desert_after_burn.png`; docs `enemies.md`, `fx.md` y `boss-audit/README.md`; ticket T-0225 en `resueltos/`. Rama `feat/fire-boss-fx-fixes`. Sin F5.
