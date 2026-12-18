class_name WorldSpawns
extends RefCounted

## Enemies and coins of a chunk (T-0114): how many, where, and the nodes that
## carry them.
##
## Both rolls use the chunk's shared RNG, enemies first and coins right after.
## Changing that order or the number of calls would move every coin in the
## world, so the two functions are meant to be called in this order.

var _world: WorldGenerator
var _persistence: WorldPersistence
## Handlers of the facade: a kill or a coin is recorded where it always was.
var _on_enemy_died: Callable
var _on_coin_collected: Callable


func _init(
		world: WorldGenerator,
		persistence: WorldPersistence,
		on_enemy_died: Callable,
		on_coin_collected: Callable
) -> void:
	_world = world
	_persistence = persistence
	_on_enemy_died = on_enemy_died
	_on_coin_collected = on_coin_collected


## Fewer enemies in the first chunks and more as distance difficulty grows
## (T-0194). Uses only the distance part of the difficulty so the same seed
## keeps rolling the same chunk regardless of day/night.
func enemy_count_multiplier(chunk_x: int) -> float:
	var ramp := _world.enemy_ramp_first_multiplier
	if chunk_x >= _world.enemy_ramp_first_chunks:
		var steps := float(chunk_x - _world.enemy_ramp_first_chunks) + 1.0
		ramp = minf(1.0 + _world.enemy_ramp_per_chunk * steps, _world.enemy_ramp_max_multiplier)
	var center_tile := (float(chunk_x) + 0.5) * float(_world.chunk_width_tiles)
	var meters := _world.meters_at(center_tile * float(WorldGenerator.TILE_SIZE))
	var distance_difficulty := EnemyBase.difficulty_for(meters, 0, false)
	return minf(ramp * maxf(distance_difficulty, 1.0), _world.enemy_count_max_multiplier)


## Enemies of one chunk, in spawn order. Killed ones still consume the RNG and
## keep their slot, so the rest of the chunk never moves.
func roll_enemies(
		coord: Vector2i, biome: Biome, heights: PackedInt32Array, rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var min_x := _world.enemy_spawn_margin_tiles
	var max_x := _world.chunk_width_tiles - _world.enemy_spawn_margin_tiles - 1
	# In the spawn chunk enemies start a bit beyond the player,
	# not in the next chunk (before you had to walk over half a screen).
	var enemy_min_x := min_x
	if coord.x == 0:
		enemy_min_x = maxi(enemy_min_x, _world.safe_start_tiles + _world.enemy_safe_gap_tiles)

	# Biome enemies; if it does not define any, those from the general list.
	var scenes: Array[PackedScene] = _world.enemy_scenes
	var counts: Array[int] = _world.enemy_counts_per_chunk
	if biome and not biome.enemy_scenes.is_empty():
		scenes = biome.enemy_scenes
		counts = biome.enemy_counts

	# Chunk types before distributing X positions (one per enemy).
	var spawn_scenes: Array[PackedScene] = []
	# The first chunks go at 50% and from there each chunk adds more.
	var count_multiplier := enemy_count_multiplier(coord.x)
	for idx in range(scenes.size()):
		var count := 0
		if idx < counts.size():
			count = maxi(floori(float(counts[idx]) * count_multiplier), 0)
		for i in range(count):
			spawn_scenes.append(scenes[idx])

	# Uniform distribution: one slot per enemy across the chunk, with some
	# noise so they don't line up. Before, each enemy rolled its X at random and
	# they all bunched up in the same chunk area.
	var enemies: Array[Dictionary] = []
	var total := spawn_scenes.size()
	var slot_width := float(maxi(max_x - enemy_min_x + 1, 1)) / float(maxi(total, 1))
	var jitter := maxi(floori(slot_width * 0.25), 0)
	for k in range(total):
		var spawn_id := "e:%d:%d:%d" % [coord.x, coord.y, k]
		# Always consume the RNG so positions don't change when kills persist.
		var offset_px := rng.randi_range(-jitter, jitter) if jitter > 0 else 0
		var local_x := clampi(
			enemy_min_x + floori((float(k) + 0.5) * slot_width) + offset_px,
			enemy_min_x,
			max_x
		)
		if _persistence.is_defeated(spawn_id) or spawn_scenes[k] == null:
			continue
		enemies.append({
			"id": spawn_id,
			"scene": spawn_scenes[k],
			"position": Vector2(
				local_x * WorldGenerator.TILE_SIZE, heights[local_x] * WorldGenerator.TILE_SIZE
			)
		})
	return enemies


## Coins of one chunk. Taken ones keep consuming the RNG, like the enemies.
func roll_coins(
		coord: Vector2i, heights: PackedInt32Array, rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var min_x := _world.enemy_spawn_margin_tiles
	var max_x := _world.chunk_width_tiles - _world.enemy_spawn_margin_tiles - 1
	var coins: Array[Dictionary] = []
	for i in range(_world.coins_per_chunk):
		var spawn_id := "c:%d:%d:%d" % [coord.x, coord.y, i]
		# Same reason as with enemies: do not alter the RNG order.
		var local_x := rng.randi_range(min_x, max_x)
		if _persistence.is_collected(spawn_id):
			continue
		coins.append({
			"id": spawn_id,
			"position": Vector2(
				local_x * WorldGenerator.TILE_SIZE,
				heights[local_x] * WorldGenerator.TILE_SIZE - _world.coin_spawn_height
			)
		})
	return coins


## At most one consumable per chunk, on the ground. It rolls with its own RNG
## (seed + coords + salt) so the decor and the structures of the chunk do not
## move: adding world consumables leaves the rest of the world where it was.
func roll_consumables(coord: Vector2i, heights: PackedInt32Array) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if _world.consumable_scene == null or _world.consumable_chance_per_chunk <= 0.0:
		return items
	# Not in the spawn chunk: the first steps should not hand out potions.
	if coord.x <= 0:
		return items
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("i:%d:%d:%d" % [_world.current_seed(), coord.x, coord.y])
	# Every roll happens even when the chunk ends up empty, so the item of a
	# chunk never changes between loads.
	var roll := rng.randf()
	var pool := _consumable_pool()
	var pick := rng.randi_range(0, maxi(pool.size() - 1, 0))
	var min_x := _world.enemy_spawn_margin_tiles
	var max_x := _world.chunk_width_tiles - _world.enemy_spawn_margin_tiles - 1
	var local_x := rng.randi_range(min_x, max_x)
	if roll >= _world.consumable_chance_per_chunk or pool.is_empty():
		return items
	var spawn_id := "i:%d:%d" % [coord.x, coord.y]
	if _persistence.is_collected(spawn_id):
		return items
	items.append({
		"id": spawn_id,
		"item": pool[pick],
		"position": Vector2(
			local_x * WorldGenerator.TILE_SIZE,
			heights[local_x] * WorldGenerator.TILE_SIZE - _world.consumable_spawn_height
		)
	})
	return items


## Keeps the enemies, coins and consumables whose column a footprint leveled
## standing on the new surface instead of floating or sinking into it.
func level_entities(
		enemies: Array[Dictionary],
		coins: Array[Dictionary],
		consumables: Array[Dictionary],
		center: int,
		half: int,
		ground_row: int
) -> void:
	var tile_size := WorldGenerator.TILE_SIZE
	var ground_y := float(ground_row * tile_size)
	for enemy in enemies:
		var tile := floori(float(enemy["position"].x) / float(tile_size))
		if absi(tile - center) > half:
			continue
		var pos: Vector2 = enemy["position"]
		pos.y = ground_y
		enemy["position"] = pos
	for coin in coins:
		var tile := floori(float(coin["position"].x) / float(tile_size))
		if absi(tile - center) > half:
			continue
		var pos: Vector2 = coin["position"]
		pos.y = ground_y - float(_world.coin_spawn_height)
		coin["position"] = pos
	for consumable in consumables:
		var tile := floori(float(consumable["position"].x) / float(tile_size))
		if absi(tile - center) > half:
			continue
		var pos: Vector2 = consumable["position"]
		pos.y = ground_y - float(_world.consumable_spawn_height)
		consumable["position"] = pos


## Enemy nodes of a chunk; their `died` signal is connected with their spawn id
## so a kill survives the chunk being unloaded.
func spawn_enemies(chunk: WorldChunk, data: Dictionary) -> void:
	for entry in data["enemies"]:
		var spawn_id: String = entry["id"]
		if _persistence.is_defeated(spawn_id):
			continue
		var scene: PackedScene = entry["scene"]
		var enemy := scene.instantiate() as Node2D
		if enemy == null:
			continue
		# The collider base rests on the ground (the origin is usually higher).
		# `spawn_y_offset` corrects those whose drawing is lower than the collider.
		var spawn_pos: Vector2 = entry["position"]
		var offset: float = enemy.get("spawn_y_offset")
		enemy.position = spawn_pos - Vector2(0.0, body_bottom(enemy) + offset)
		chunk.entities.add_child(enemy)
		if enemy.has_signal("died"):
			enemy.connect("died", _on_enemy_died.bind(spawn_id))


## Coin nodes of a chunk; taken ones are skipped through their spawn id.
func spawn_coins(chunk: WorldChunk, data: Dictionary) -> void:
	for entry in data["coins"]:
		var spawn_id: String = entry["id"]
		if _persistence.is_collected(spawn_id):
			continue
		var coin := _world.coin_scene.instantiate() as Node2D
		if coin == null:
			continue
		coin.position = entry["position"]
		chunk.entities.add_child(coin)
		if coin.has_signal("collected"):
			coin.connect("collected", _on_coin_collected.bind(spawn_id))


## Consumable nodes of a chunk. Taken ones are skipped through their spawn id,
## so a potion cannot be farmed by walking away and coming back.
func spawn_consumables(chunk: WorldChunk, data: Dictionary) -> void:
	if _world.consumable_scene == null:
		return
	for entry in data.get("consumables", []):
		var spawn_id: String = entry["id"]
		if _persistence.is_collected(spawn_id):
			continue
		var item := entry["item"] as Items
		var pickup := _world.consumable_scene.instantiate() as ItemPickup
		if pickup == null or item == null:
			continue
		# World loot stays on the ground until somebody takes it, and the item
		# goes in before entering the tree so `_ready()` paints the icon.
		pickup.expires = false
		pickup.item = item
		pickup.position = entry["position"]
		chunk.entities.add_child(pickup)
		pickup.picked_up.connect(_on_consumable_picked.bind(spawn_id))


func _on_consumable_picked(spawn_id: String) -> void:
	_persistence.mark_collected(spawn_id)


## `consumable_pool` of the generator, or the same potions and tonics the
## crates drop when it is empty.
func _consumable_pool() -> Array[Items]:
	if not _world.consumable_pool.is_empty():
		return _world.consumable_pool
	var pool: Array[Items] = []
	for path in BreakableBlock.CONSUMABLE_PATHS:
		var item := load(path) as Items
		if item != null:
			pool.append(item)
	return pool


## Distance from the origin to the body collider base (to rest it on the ground).
func body_bottom(enemy: Node2D) -> float:
	# shortcut: only direct RectangleShape2D colliders; extend if the shape changes.
	var bottom := 0.0
	for child in enemy.get_children():
		var shape_node := child as CollisionShape2D
		if shape_node and shape_node.shape is RectangleShape2D:
			var rect := shape_node.shape as RectangleShape2D
			var local_bottom: float = shape_node.position.y + rect.size.y * 0.5 * shape_node.scale.y
			bottom = maxf(bottom, local_bottom * enemy.scale.y)
	return bottom
