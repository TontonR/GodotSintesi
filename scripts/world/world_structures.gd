class_name WorldStructures
extends RefCounted

## Towers, ruins, tents, stalls and dungeon doors of a chunk (T-0114).
##
## Structures are rolled last, after enemies, coins and decor, so tuning a
## chance never moves anything else. Their moss takes the same biome tint as the
## decor, which is why they share `WorldDecor`'s texture cache.

var _world: WorldGenerator
var _decor: WorldDecor
## Structure `display_name` → index in the generator's `structures`.
var _structure_lookup: Dictionary = {}


func _init(world: WorldGenerator, decor: WorldDecor) -> void:
	_world = world
	_decor = decor


# ==============================================================================
# ROLL
# ==============================================================================
## Structures of one chunk: one independent roll per structure the biome lists,
## so a chunk can get none or all of them, never two of the same. Deterministic
## with `rng`; each one lands on free ground away from the edges and enemies.
func roll(
		coord: Vector2i,
		biome: Biome,
		heights: PackedInt32Array,
		enemies: Array[Dictionary],
		rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var placed: Array[Dictionary] = []
	var structures := _world.structures
	if biome == null or biome.structure_kinds.is_empty() or structures.is_empty():
		return placed
	var last_x := _world.chunk_width_tiles - 1
	for i in range(biome.structure_kinds.size()):
		var chance := biome.structure_chances[i] if i < biome.structure_chances.size() else 0.0
		# Always consume the roll, so tuning one chance never shifts the rest.
		if rng.randf() >= chance:
			continue
		var index := _structure_index_of(biome.structure_kinds[i])
		if index < 0:
			continue
		var structure := structures[index]
		if not _structure_allowed(structure, biome, coord.x * _world.chunk_width_tiles):
			continue
		# Type 2 ruins get a random length by repeating their pattern.
		var width := structure.block_width()
		if not structure.pattern.is_empty() and structure.max_length_tiles > 0:
			width = rng.randi_range(
				maxi(structure.min_length_tiles, 1),
				maxi(structure.max_length_tiles, 1)
			)
		var half := maxi(floori(float(width) * 0.5), 0)
		var margin := maxi(structure.margin_tiles, half)
		if margin > last_x - margin:
			continue
		var local_x := -1
		# A few tries to dodge enemies and the previous structures; it is a
		# decoration, so giving up is better than searching forever.
		for _attempt in range(8):
			var candidate := rng.randi_range(margin, last_x - margin)
			# Long block ruins only dodging the enemies at their center: clearing
			# the whole 20–50 tiles span of X would almost never fit.
			var enemy_half := 1 if not structure.pattern.is_empty() else half + 1
			if _structure_x_free(candidate, half, enemy_half, placed, enemies):
				local_x = candidate
				break
		if local_x < 0:
			continue
		# The spawn tile is reserved for the fall cushion bush (T-0120).
		if (
			coord == Vector2i.ZERO
			and absi(local_x - _world.safe_start_tiles)
				<= half + WorldDecor.SPAWN_CUSHION_CLEAR_TILES
		):
			continue
		# Base on the lowest column of its span (the biggest row): sunk into a
		# hill it is hidden behind `Solid`, but it never floats.
		var bottom := heights[local_x]
		for dx in range(-half, half + 1):
			bottom = maxi(bottom, heights[clampi(local_x + dx, 0, last_x)])
		var entry := {
			"id": "s:%d:%d:%d" % [coord.x, coord.y, i],
			"structure": structure,
			"x": local_x,
			"y": bottom,
			"half": half,
			"cells": [],
			"front": [],
			"front_tiles": [],
			# Tents and houses level their footprint before the chunk is painted.
			"flatten": structure.flatten_ground,
			# Same palette as the decor: the moss takes the biome hue.
			"tint": _decor.tint_at(coord.x * _world.chunk_width_tiles + local_x, rng)
		}
		# Sprite structures can carry several textures (tents): a stable hash of
		# the position picks the same one on every rebuild without touching `rng`.
		if not structure.textures.is_empty():
			var global_tile := coord.x * _world.chunk_width_tiles + local_x
			entry["texture"] = structure.textures[absi(global_tile * 2654435761) % structure.textures.size()]
		if not structure.pattern.is_empty():
			var built := _blocks_cells(structure, local_x - half, width, heights, rng)
			entry["cells"] = built["cells"]
			entry["front"] = built["front"]
			entry["front_tiles"] = built["front_tiles"]
			entry["crates"] = _crate_tiles(
				coord, local_x - half, width, built["front"], enemies, rng
			)
		placed.append(entry)
	return placed


## Cells of a type 2 structure, in chunk-local px. The wall is the whole pattern
## repeated to `length` columns, each column on its own ground row. The `front`
## layer only ever sits on the ground (bottom pattern row): a few stones you can
## jump over, plus beams that fill the niches under the wall (supports).
func _blocks_cells(
		structure: WorldStructure,
		left: int,
		length: int,
		heights: PackedInt32Array,
		rng: RandomNumberGenerator
) -> Dictionary:
	var cells: Array[Vector2] = []
	var front: Array[Vector2] = []
	var front_tiles: Array[int] = []
	var rows := structure.pattern.size()
	var unit := maxi(structure.block_width(), 1)
	var bottom := rows - 1
	var tile_size := WorldGenerator.TILE_SIZE
	for col in length:
		var tile_x := left + col
		if tile_x < 0 or tile_x >= _world.chunk_width_tiles:
			continue
		var unit_col := col % unit
		var ground_row := int(heights[tile_x])
		for row in rows:
			if not _pattern_at(structure, row, unit_col, "#"):
				continue
			var pos := Vector2(
				tile_x * tile_size,
				(ground_row - (rows - row)) * tile_size
			)
			cells.append(pos)
			# Ground stones: the only thing with collision besides the supports.
			if row == bottom and rng.randf() < structure.front_chance:
				front.append(pos)
				front_tiles.append(_pick_tile(BlockStructure.STONE_TILES, rng))
		# Niche under the wall (empty bottom column): a beam carrying it.
		if bottom >= 1 and not _pattern_at(structure, bottom, unit_col, "#"):
			if _pattern_at(structure, bottom - 1, unit_col, "#"):
				if rng.randf() < structure.support_chance:
					front.append(Vector2(tile_x * tile_size, (ground_row - 1) * tile_size))
					front_tiles.append(_pick_tile(BlockStructure.SUPPORT_TILES, rng))
	return {"cells": cells, "front": front, "front_tiles": front_tiles}


## Free ground columns inside a ruin for the breakable crates: never on a solid
## front stone, right next to one (a crate would seal the gap) or on an enemy,
## and never in chunk 0, which holds the spawn.
func _crate_tiles(
		coord: Vector2i,
		left: int,
		length: int,
		front: Array,
		enemies: Array[Dictionary],
		rng: RandomNumberGenerator
) -> Array:
	var tiles: Array = []
	var tile_size := WorldGenerator.TILE_SIZE
	if _world.crates_per_ruin <= 0 or coord.x == 0 or length <= 0:
		return tiles
	var blocked := {}
	for cell in front:
		blocked[floori(cell.x / float(tile_size))] = true
	for enemy in enemies:
		blocked[roundi(float(enemy["position"].x) / float(tile_size))] = true
	var used := {}
	for _i in range(_world.crates_per_ruin):
		for _attempt in range(6):
			var tile_x := left + rng.randi_range(0, length - 1)
			if tile_x < 0 or tile_x >= _world.chunk_width_tiles:
				continue
			if used.has(tile_x) or blocked.has(tile_x):
				continue
			if blocked.has(tile_x - 1) or blocked.has(tile_x + 1):
				continue
			used[tile_x] = true
			tiles.append({"id": "b:%d:%d:%d" % [coord.x, coord.y, tile_x], "x": tile_x})
			break
	return tiles


func _pattern_at(structure: WorldStructure, row: int, col: int, mark: String) -> bool:
	if row < 0 or row >= structure.pattern.size():
		return false
	if col >= structure.pattern[row].length():
		return false
	return structure.pattern[row][col] == mark


func _pick_tile(pool: Array, rng: RandomNumberGenerator) -> int:
	return pool[rng.randi_range(0, pool.size() - 1)]


## Whether the structure can appear here: it has art, the chunk is far enough
## and the biome is in its `biomes` filter.
func _structure_allowed(structure: WorldStructure, biome: Biome, tile_x: int) -> bool:
	if structure.texture == null and structure.scene == null and structure.pattern.is_empty():
		return false
	# A pattern without a TileSet would instantiate a tilemap with no tiles and
	# no physics; drop the kind instead of failing at spawn time.
	if not structure.pattern.is_empty() and structure.tileset == null:
		return false
	if tile_x < structure.min_distance_tiles:
		return false
	return structure.biomes.is_empty() or structure.biomes.has(biome.display_name)


func _structure_x_free(
		local_x: int,
		half: int,
		enemy_half: int,
		placed: Array[Dictionary],
		enemies: Array[Dictionary]
) -> bool:
	for entry in placed:
		var gap := half + int(entry["half"]) + _world.structure_min_gap_tiles
		if absi(int(entry["x"]) - local_x) < gap:
			return false
	for enemy in enemies:
		var enemy_x := roundi(float(enemy["position"].x) / float(WorldGenerator.TILE_SIZE))
		if absi(enemy_x - local_x) <= enemy_half:
			return false
	return true


## Structure index by `display_name`; -1 for unknown names.
func _structure_index_of(structure_name: String) -> int:
	if _structure_lookup.is_empty():
		for i in _world.structures.size():
			_structure_lookup[_world.structures[i].display_name] = i
	return int(_structure_lookup.get(structure_name, -1))


# ==============================================================================
# SPAWN
# ==============================================================================
## Structure nodes of a chunk, behind the decor (each one is moved to index 0):
## big ruins that read as background. Type 2 ruins also put a few light, solid
## blocks in front of the dark wall, so the player can climb on the rubble.
func spawn(chunk: WorldChunk, data: Dictionary) -> void:
	var structures_here: Array = data.get("structures", [])
	var tile_size := WorldGenerator.TILE_SIZE
	for i in range(structures_here.size()):
		var entry: Dictionary = structures_here[i]
		var structure: WorldStructure = entry["structure"]
		var node: Node2D
		if structure.scene != null:
			node = structure.scene.instantiate() as Node2D
			# A scene structure scales like a sprite when it declares `pixel_size`
			# (the castle gate: 64 px of art over `size_tiles` 16 px tiles). The
			# scene keeps its anchor at the bottom center, so it never leaves the
			# ground while it grows.
			if node != null and structure.pixel_size > 0:
				node.scale = Vector2.ONE * (
					float(structure.size_tiles * tile_size) / float(structure.pixel_size)
				)
		elif not structure.pattern.is_empty():
			var tint: Color = entry["tint"]
			var tile_set := _decor.structure_tileset(structure.tileset, tint)
			var blocks := BlockStructure.new()
			blocks.tile_set = tile_set
			blocks.source_id = 0
			for cell in entry["cells"]:
				blocks.cells.append(cell)
			node = blocks
			# The few ground stones go in front of the wall and are solid; the node
			# is moved behind the decor so a tree can cover the rubble.
			var front_cells: Array = entry["front"]
			var front_tiles: Array = entry["front_tiles"]
			if not front_cells.is_empty():
				var light := BlockStructure.new()
				light.name = "Structure_%d_front" % i
				light.tile_set = tile_set
				light.source_id = 1
				light.position = Vector2.ZERO
				# z 0: in front of the dark wall (z_index -1), behind the big decor.
				light.z_index = 0
				for k in front_cells.size():
					light.cells.append(front_cells[k])
					if k < front_tiles.size():
						light.cell_tiles.append(front_tiles[k])
				chunk.add_child(light)
				chunk.move_child(light, 0)
		else:
			# One variant texture per placement when the resource lists several.
			var texture: Texture2D = entry.get("texture", structure.texture)
			if texture == null:
				continue
			var sprite := Sprite2D.new()
			sprite.texture = texture
			sprite.centered = false
			# The offset keeps the origin at the bottom center, like the decor.
			sprite.offset = Vector2(
				-texture.get_width() * 0.5,
				-texture.get_height()
			)
			var native := float(structure.pixel_size if structure.pixel_size > 0 else texture.get_width())
			var factor := float(structure.size_tiles * tile_size) / maxf(native, 1.0)
			sprite.scale = Vector2.ONE * factor
			node = sprite
		if node == null:
			continue
		node.name = "Structure_%d" % i
		node.z_index = structure.z_index
		# Pattern cells are already in chunk-local px; sprites/scenes use the anchor.
		if node is BlockStructure:
			node.position = Vector2.ZERO
		else:
			node.position = Vector2(
				int(entry["x"]) * tile_size + tile_size * 0.5,
				int(entry["y"]) * tile_size + float(structure.y_offset_px)
			)
		node.set_meta("spawn_id", entry["id"])
		# Merchants: the run remembers what this stall already sold (T-0104).
		if node.has_method("restore_sold"):
			node.call("restore_sold")
		chunk.add_child(node)
		chunk.move_child(node, 0)
