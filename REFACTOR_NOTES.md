# REFACTOR_NOTES · `world_generator.gd` (T-0114)

Notas del split del generador en módulos. Refactor puro: **cero cambios de
comportamiento**. Lo que sigue son las decisiones que se tomaron, las rarezas
que se encontraron y **no** se arreglaron (por contrato), y los accesos externos
que hay que respetar la próxima vez.

Verificación usada en cada fase:

```bash
godot --headless --path . -s tools/world_golden_test.gd            # PASS/FAIL
godot --headless --path . -s tools/world_golden_test.gd -- --write # nueva base
```

- Seeds 1, 12345 y 987654; chunks 0..30 y una muestra del mundo cada 8 tiles
  (altura, bioma, ambiente, cielo, `next_structure_x`, `next_biome_start_x`,
  `meters_at`, `chunk_at_world_x`). Golden en verde en todas las fases.
- Además, un digest en juego (escena `game.tscn` headless) comparado contra el
  código anterior (`94c95bd`) en un worktree: **idéntico**.

## Mapa de módulos

| Antes en `world_generator.gd` | Ahora |
|---|---|
| `_biome_noise`, `_biome_runs`, cachés `_ambient_*`, `_biome_index_at_tile`, `_ensure_biome_runs`, `_make_biome_run`, `_roll_biome_at`, `_biome_counts_at_tile`, `_add/_remove_biome_count`, `_mixed_biome_color`, `_mixed_terrain`, `_chunk_biome_data`, `_transition_*`, `_biome_color_at_tile`, `_biome_for_chunk`, `biome_at_world_x`, `ambient_*`, `sky_color_at_world_x`, `next_biome_start_x` | `scripts/world/world_biomes.gd` |
| `_noise`, `_clamped_heights`, `_clamped_last`, `_left_wall`, `_height_at`, `_clamped_heights_for`, `_build_clamped_heights`, `_height_at_with`, `_noise_height`, `_left_wall_height_at`, `_left_wall_heights` | `scripts/world/world_terrain.gd` |
| `_defeated_spawns`, `_collected_spawns`, `_broken_blocks`, `_sold_spawns`, `_restore_persistent_state`, `save_persistent_state`, `is_item_sold`, `mark_item_sold` | `scripts/world/world_persistence.gd` |
| `_decor_lookup`, `_decor_tint_cache`, `_pick_decor_*`, `_decor_kind_weight`, `_decor_index_of`, `_decor_draw_*`, `_decor_scale/_z_index/_sways`, `_decor_tint_at`, `_decor_color_weight`, `_apply_dead_tree_ratio`, `_decor_outside_structures`, `_decor_texture`, `_tinted_texture`, `_tint_foliage`, `_structure_tileset` y el spawn de decor | `scripts/world/world_decor.gd` |
| Tirada de enemigos y monedas, `_enemy_count_multiplier`, `_level_entities`, `_body_bottom` y sus nodos | `scripts/world/world_spawns.gd` |
| `_structure_lookup`, `_roll_structures`, `_blocks_cells`, `_crate_tiles`, `_pattern_at`, `_pick_tile`, `_structure_allowed`, `_structure_x_free`, `_structure_index_of` y los nodos de estructura | `scripts/world/world_structures.gd` |
| `_generate_chunk` (orden de las tiradas + allanado de huellas) | `scripts/world/world_chunk_builder.gd` |
| `_update_chunks`, `_load_chunk`, `_unload_chunk`, `_spawn_chunk_entities`, `_loaded_chunks`, `_chunk_data`, `_last_first/_last_last`, `_unloaded`, `KEEP_CHUNKS_SIDE`, `is_ready_at`, `refresh_chunks`, `resume_streaming`, `is_unloaded`, `unload_chunks` | `scripts/world/world_chunk_streamer.gd` |
| Exports, `_ready`, `_process`, spawn inicial, `_keep_player_inside_world`, `ground_y_at`, `chunk_at_world_x`, `next_structure_x`, `meters_at`, `current_seed`, `_update_biome_tint`, señales | siguen en `world_generator.gd` (fachada) |

## Decisiones

1. **`class_name WorldGenerator`.** Los módulos necesitan un tipo estático para
   el generador; sin él habría que acceder a los `@export` por `get()`. Sigue
   siendo un `Node` y sigue en el grupo `world_generator`.
2. **Los módulos leen los `@export` del generador** en vez de recibir copias:
   el inspector y `game.tscn` siguen siendo la única fuente de verdad y no hay
   que resincronizar nada si cambia un valor.
3. **Caché de tintes compartida** entre `WorldDecor` y `WorldStructures`
   (`tinted_texture`/`structure_tileset` viven en decor): antes era un solo
   diccionario `_decor_tint_cache` y las estructuras ya usaban la textura de
   decor para su musgo.
4. **Señales y `restore_sold`.** Los `Callable` de `_on_enemy_died`,
   `_on_coin_collected` y `_on_crate_broken` se pasan al streamer/spawns en el
   constructor: las conexiones siguen en el generador, con `bind(spawn_id)`.
5. **Dos envoltorios nuevos que no cambian nada**: `camera_node()` (el streamer
   necesita la cámara que sigue el generador) y `_biomes_or_create()`. Las consultas
   que colgaban de campos ya inicializados (`is_ready_at`, `ground_y_at`, `refresh_chunks`,
   `unload_chunks`...) llevan un `_streamer != null` para seguir respondiendo si alguien
   pregunta antes del `_ready`, como hacían antes.
6. **Golden y comparador en el mismo script** (`--write` escribe la base, sin
   flags compara). Así no hay dos formatos de volcado que mantener en sintonía.
7. **`WorldPersistence` es hoja**: no conoce al generador ni a `SaveGame`. El
   formato del save vive en la fachada, que sigue leyendo `SaveGame.data`.
8. **`next_structure_x` usa `_streamer.ensure_data()`**: genera el chunk que
   mira exactamente como antes, pero por la misma puerta que el streaming.

## Rarezas encontradas y **NO** arregladas

- **`edge_right_next` sin clamp**: sigue usando la altura analítica
  (`_terrain.height_at`) de la primera columna del chunk siguiente, sin pasar
  por la cadena limitada. Se conserva tal cual, como pidió el contrato.
- **Orden de `_ready` y el primer run de bioma**: `day_night.gd` pide
  `sky_color_at_world_x()` en **su** `_ready`, que corre antes del `_ready` del
  generador. En ese momento `_seed` todavía es 0, así que el primer run
  (`start 0`, la zona segura) se decide con `hash("0:biome:0")` y se queda
  cacheado. Con el refactor esto seguía reventando (`_biomes` era null), así
  que la construcción de `WorldBiomes` pasó a ser **perezosa** y `_ready` solo
  re-siembra el ruido (`configure_noise()`), **sin** borrar los runs: el
  comportamiento es el mismo que antes del split (verificado con el digest
  contra `94c95bd`), pero el primer bioma no depende de la seed. Es un bug
  previo: merece ticket propio (decidir si el run 0 debe recalcularse).
- **Comentario mal colocado en `current_seed`**: el `##` que describe
  `meters_at` ("Blocks (tiles) traveled...") sigue encima de `current_seed`.
  Se dejó igual para no tocar documentación de código en un refactor puro.
- **`_update_biome_tint` sigue en la fachada**: toca nodos de `game.tscn` por
  `NodePath` y los `@export` que los apuntan son del generador; sacarlo habría
  obligado a duplicar esa lista.

## Accesos externos a respetar

- Grupo `world_generator` buscado desde `debug_tools`, `fx`, `world/spritefusion_ambient`,
  `fx/spritefusion_blood`, `world/dungeon_layer` y `enemies/werewolf`.
- `dungeon_layer.gd:182` escribe `process_mode` y llama `call_deferred("refresh_chunks")`:
  el generador tiene que seguir siendo `Node` con el streaming colgado de `_process`.
- `day_night.gd:133` llama `sky_color_at_world_x` **directo** (sin `call`).
- Ningún miembro privado del generador se usa desde fuera.
