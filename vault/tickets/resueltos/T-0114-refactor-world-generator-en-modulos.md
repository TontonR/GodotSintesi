# T-0114 · Refactor de `world_generator.gd` en módulos

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `refactor` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-01 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0093, T-0113 |

## Petición

> Dividir `world_generator.gd` (~1834 líneas) en módulos con una sola responsabilidad. Refactor
> **puro**: cero cambios de comportamiento. La misma seed genera exactamente el mismo mundo y los
> saves viejos cargan igual.

## Regla de oro

Refactor sin cambios de comportamiento. Si aparece un bug, rareza o mejora, **no se arregla**: se
anota en `REFACTOR_NOTES.md`. Caso conocido y aceptado: `edge_right_next` usa `_height_at` sin
clamp; se queda tal cual.

## Restricciones innegociables

1. **Ningún `@export` ni `@export_group` se mueve ni se renombra**: siguen en
   `world_generator.gd` (los usa `game.tscn`, el inspector y los valores guardados).
2. **La API pública no cambia de nombre ni de firma**; el generador delega en los módulos.
3. Antes de mover nada: inventario de usos externos (abajo).
4. El generador sigue siendo `Node` y sigue en el grupo `world_generator` (`add_to_group` en
   `_ready`, línea 244). Los módulos son `RefCounted`, con `class_name` y tipado estático.
5. Dependencias por constructor (`_init(generator)` o `setup(...)`); sin `get_node` ni globals
   nuevos en los módulos. El acceso a `SaveGame` se queda en el generador.
6. `_on_enemy_died`, `_on_coin_collected` y `_on_crate_broken` se siguen conectando con
   `bind(spawn_id)`.
7. **El RNG compartido es sagrado**: un solo `RandomNumberGenerator` por chunk con
   `seed = hash("%d:%d:%d" % [_seed, coord.x, coord.y])` y consumo en orden estricto
   **enemigos → monedas → decor (incluido `_apply_dead_tree_ratio`) → estructuras
   (`_roll_structures`: tints, `_blocks_cells`, `_crate_tiles`)**. Se pasa como parámetro; ningún
   módulo crea su propio RNG ni cambia el número/orden de llamadas. Los comentarios
   "Always consume the RNG" se respetan.
8. Cachés y ciclo de vida intactos: `_biome_runs`, `_ambient_amount_cache`,
   `_ambient_density_cache` (límite 8192 + `clear()`), `_decor_tint_cache`,
   `_clamped_heights`/`_clamped_last` (se borran fuera de `first..last+1`; `_clamped_last` nunca),
   `_chunk_data`, `_left_wall`, `_decor_lookup`, `_structure_lookup`.
9. **Formato de save intacto**: claves `defeated`, `collected`, `broken`, `sold`; ids
   `e:x:y:k`, `c:x:y:i`, `b:x:y:tile`, `s:x:y:i`; clave de ventas `spawn_id|resource_path`.
   `_restore_persistent_state` en `_ready` **antes** de configurar el ruido.

## Inventario de usos externos (regla 3)

Todos entran por `call("...")`/`has_method("...")` o por búsqueda en árbol/grupo, así que basta con
que el generador conserve el nombre y la firma:

| Miembro | Usado desde |
|---|---|
| `chunk_at_world_x` | `debug_tools.gd` |
| `next_structure_x`, `next_biome_start_x` | `debug_tools.gd` |
| `ground_y_at` | `spritefusion_blood.gd`, `dungeon_layer.gd`, `fall_intro.gd`, `spritefusion_ambient.gd` |
| `is_ready_at` | `dungeon_layer.gd`, `fall_intro.gd` |
| `refresh_chunks` | `debug_tools.gd`, `game.gd`, `dungeon_layer.gd` |
| `unload_chunks`, `resume_streaming` | `dungeon_layer.gd` |
| `is_unloaded` | `spritefusion_blood.gd` |
| `meters_at` | `game.gd`, `save_game.gd` |
| `current_seed` | `debug_tools.gd`, `game.gd`, `save_game.gd`, `dungeon_generator.gd`, `dungeon_test.gd` |
| `save_persistent_state` | `save_game.gd` |
| `is_item_sold`, `mark_item_sold` | `merchant.gd` |
| `biome_at_world_x` | `fx.gd` |
| `ambient_amount_at_world_x` | `biome_particles.gd`, `spritefusion_ambient.gd` |
| `ambient_share_at_world_x`, `ambient_density_at_world_x`, `ambient_leaf_color_at_world_x` | `spritefusion_ambient.gd` |
| `sky_color_at_world_x` | `day_night.gd` |

Ningún miembro privado del generador se toca desde fuera (los `_ready`/`_process`/`player` que salen
en el grep son de otras clases). `dungeon_generator.gd` tiene su propio `_body_bottom`.

Además:

- El generador se localiza con `get_tree().get_first_node_in_group("world_generator")` en
  `debug_tools.gd`, `fx.gd`, `world/spritefusion_ambient.gd`, `fx/spritefusion_blood.gd`,
  `world/dungeon_layer.gd` y `enemies/werewolf.gd`. El grupo no se puede perder.
- `world/dungeon_layer.gd:182` **escribe** `_world.process_mode = Node.PROCESS_MODE_DISABLED`:
  el generador tiene que seguir siendo `Node` y su streaming seguir colgando de `_process`.
  `dungeon_layer.gd:238` usa `_world.call_deferred("refresh_chunks")`.
- `world/day_night.gd:133` llama `sky_color_at_world_x` **directamente** (sin `call`): esa firma y
  su valor de retorno (`Color`) no se pueden tocar.

## Arquitectura objetivo

| Archivo | Responsabilidad |
|---|---|
| `world_generator.gd` (Node) | Fachada: exports, `_ready`, `_process`, API que delega, `_keep_player_inside_world`, `_update_biome_tint` |
| `world_biomes.gd` (`WorldBiomes`) | Runs, `_roll_biome_at`, ventanas de transición, conteos, mezcla de tintes (grass/forest/rock/snow/sky), `_mixed_terrain`, `_chunk_biome_data`, `ambient_*`, `biome_at_world_x`, `_biome_for_chunk`, `next_biome_start_x` |
| `world_terrain.gd` (`WorldTerrain`) | `FastNoiseLite`, `_height_at`, `_height_at_with`, `_noise_height`, `_clamped_heights_for`, `_build_clamped_heights`, muro izquierdo, datos de `ground_y_at` |
| `world_persistence.gd` (`WorldPersistence`) | `_defeated_spawns`, `_collected_spawns`, `_broken_blocks`, `_sold_spawns`, save/restore, `is_item_sold`, `mark_item_sold` |
| `world_decor.gd` (`WorldDecor`) | Kind, pesos, tints, `_apply_dead_tree_ratio`, capas, texturas tintadas y caché, `DecorProp` |
| `world_structures.gd` (`WorldStructures`) | `_roll_structures`, `_blocks_cells`, `_crate_tiles`, `_structure_allowed`, `_structure_x_free`, `_structure_index_of`, `_structure_tileset`, `next_structure_x`, instanciado |
| `world_spawns.gd` (`WorldSpawns`) | Datos e instanciado de enemigos y monedas, `_enemy_count_multiplier`, `_level_entities`, `_body_bottom` |
| `world_chunk_builder.gd` (`WorldChunkBuilder`) | `_generate_chunk`: solo orden y el mismo diccionario de claves |
| `world_chunk_streamer.gd` (`WorldChunkStreamer`) | `_update_chunks`, `_load_chunk`, `_unload_chunk`, `unload_chunks`, `resume_streaming`, `is_ready_at`, `refresh_chunks`, `_unloaded`, `_loaded_chunks`, `_chunk_data`, `_last_first/_last_last` |

Dependencias unidireccionales: `Terrain → Biomes`; `ChunkBuilder → Terrain, Biomes, Spawns, Decor,
Structures`; `Streamer → ChunkBuilder, Decor, Structures, Spawns, Terrain`; `Persistence` es hoja.
Sin ciclos. Sin `world_utils.gd`.

## Fases

0. **Red de seguridad**: `tools/world_golden_test.gd` (headless) que para las seeds **1, 12345 y
   987654** genera los chunks 0..30 y escribe `res://tools/golden/<seed>.json` con `heights`,
   `enemies`, `coins`, `decor`, `structures`, `edge_left/edge_right/edge_right_next`, `tints`, y
   muestreos cada 8 tiles de `biome_at_world_x`, `ambient_*`, `sky_color_at_world_x`,
   `ground_y_at`, `next_structure_x`, `next_biome_start_x`. Script de comparación con PASS/FAIL y
   primera diferencia. Commit `chore: golden test baseline` **antes** de refactorizar.
1. `WorldBiomes`. 2. `WorldTerrain`. 3. `WorldPersistence`. 4. `WorldSpawns` → `WorldDecor` →
   `WorldStructures` → `WorldChunkBuilder`. 5. `WorldChunkStreamer`. 6. Limpieza.

Golden en verde tras **cada** fase; si falla, se arregla antes de seguir. Un commit por fase.

## Criterios de aceptación

- [x] Golden idéntico en las 3 seeds tras cada fase y al final.
- [x] El proyecto corre sin errores: `game.tscn` headless (smoke) y el golden sin
      `SCRIPT ERROR`. Los warnings del editor no se han revisado.
- [ ] Guardar → cerrar → Continuar restaura mundo, enemigos muertos, monedas, cajas y compras.
      (El formato y `restore()` están intactos, pero la prueba manual con F5 no la he hecho.)
- [x] Ningún `@export` movido; ninguna firma pública cambiada.
- [ ] `world_generator.gd` en ~500 líneas, no por debajo de 400: ~200 son exports y su
      documentación. Sin duplicación de lógica.
- [x] `REFACTOR_NOTES.md` con decisiones, fusiones, rarezas sin arreglar y accesos externos.
- [x] `docs/world.md` actualizado con el mapa de módulos.

## Resultado

Hecho en 6 commits (uno por fase) sobre `feat/estructuras-detras-castillo-grande`:

| Fase | Commit | Qué |
|---|---|---|
| 0 | `94c95bd` | `tools/world_golden_test.gd` + `tools/golden/*.json` (seeds 1, 12345, 987654) |
| 1 | `da71e7a` | `WorldBiomes` |
| 2 | `0acd814` | `WorldTerrain` |
| 3 | `9b04bea` | `WorldPersistence` |
| 4a | `d44cb45` | `WorldDecor` |
| 4b | `f235a9c` | `WorldSpawns` |
| 4c | `733b73b` | `WorldStructures` |
| 4d | (misma tanda) | `WorldChunkBuilder` |
| 5 | `c927305` | `WorldChunkStreamer` y fachada final |

Verificación: golden en verde tras cada fase y, al cerrar, un digest de la escena real
(`game.tscn` headless) comparado contra `94c95bd` en un worktree: **idéntico**.

Lo que queda para quien revise:

- F5 en juego (moverse, teleport, entrar y salir del castillo, costuras de chunk).
- Guardar → Continuar con muertes, monedas, cajas y compras.
- Decidir qué hacer con el primer run de bioma, que aún se decide con seed 0 por el orden de
  `_ready` de `day_night` (bug previo, documentado en `REFACTOR_NOTES.md`; no se ha tocado).
- `edge_right_next` sigue usando la altura analítica sin clamp, a propósito.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
