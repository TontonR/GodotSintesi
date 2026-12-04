class_name WorldDecor
extends RefCounted

## Bushes, trees and rocks of a chunk (T-0114): which kind, which tint, and the
## sprite that carries them.
##
## The roll order is part of the world's seed: one roll for the kind and one for
## the jitter per prop, one more per tinted prop, and the dead-tree pass at the
## end. Foliage textures are recolored once per biome color and cached, so the
## trunk keeps its own browns.

## Big bush right under the player spawn, so the fall intro reads as broken by it.
const SPAWN_CUSHION_SCALE := 2.6
## Tiles cleared around the spawn tile so the cushion bush stands alone.
const SPAWN_CUSHION_CLEAR_TILES := 4

var _world: WorldGenerator
var _biomes: WorldBiomes
## Decor name → index in the generator's parallel arrays.
var _decor_lookup: Dictionary = {}
## Tinted foliage and structure textures, keyed by source path and tint.
var _decor_tint_cache: Dictionary = {}


func _init(world: WorldGenerator, biomes: WorldBiomes) -> void:
	_world = world
	_biomes = biomes


# ==============================================================================
# ROLL
# ==============================================================================
## Decor of one chunk, already ordered back to front. The biome decides how much
## and which kinds; the generator values are the fallback for biomes that do not
## configure decor.
func roll(coord: Vector2i, biome: Biome, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var width := _world.chunk_width_tiles
	var decor_min_x := clampi(_world.decor_margin_tiles, 0, width - 1)
	var decor_max_x := clampi(
		width - _world.decor_margin_tiles - 1, decor_min_x, width - 1
	)
	var decor_count := _world.decor_per_chunk
	if biome and biome.decor_per_chunk > 0:
		decor_count = biome.decor_per_chunk
	var decor: Array[Dictionary] = []
	var decor_span := decor_max_x - decor_min_x + 1
	# One prop per slot instead of a free roll: the chunk stays evenly covered
	# (no clumps, no long empty stretches) while `decor_min_gap_tiles` holds.
	var decor_slot := float(decor_span) / float(maxi(decor_count, 1))
	var decor_jitter := mini(
		floori(decor_slot * 0.3), maxi(_world.decor_min_gap_tiles - 1, 0)
	)
	var last_decor_x := -999999
	for i in range(maxi(decor_count, 0)):
		# Both rolls are consumed even if the kind fails, so tuning the weights
		# never shifts the positions of the rest of the decor.
		var kind := _pick_kind(biome, rng)
		var center := decor_min_x + floori((float(i) + 0.5) * decor_slot)
		var local_x := clampi(
			center + rng.randi_range(-decor_jitter, decor_jitter), decor_min_x, decor_max_x
		)
		if kind < 0:
			continue
		# Jitter can bring two neighbors too close: snap back to the slot.
		if local_x - last_decor_x < _world.decor_min_gap_tiles:
			local_x = center
			if local_x - last_decor_x < _world.decor_min_gap_tiles:
				continue
		var tint := Color.WHITE
		if kind < _world.decor_tinted.size() and _world.decor_tinted[kind]:
			tint = tint_at(coord.x * width + local_x, rng)
		decor.append({"kind": kind, "tint": tint, "x": local_x})
		last_decor_x = local_x
	_apply_dead_tree_ratio(biome, decor, rng)
	# Front to back: the spawn loop pushes each sprite to index 0, so the last
	# one processed ends up painted first (rocks), then trees, then bushes.
	decor.sort_custom(_draws_before)
	return decor


## Weighted random decor kind for the biome; -1 when there is nothing to spawn.
## A biome with `decor_kinds` but no weights gives every kind the same chance.
func _pick_kind(biome: Biome, rng: RandomNumberGenerator) -> int:
	if biome and not biome.decor_kinds.is_empty():
		return _pick_from(biome.decor_kinds, biome.decor_weights, rng)
	return _pick_from(_world.decor_names, _world.decor_weights, rng)


func _pick_from(names: Array[String], weights: Array[int], rng: RandomNumberGenerator) -> int:
	var total := 0
	for i in names.size():
		total += _kind_weight(weights, i)
	if total <= 0:
		return -1
	var roll := rng.randi_range(0, total - 1)
	for i in names.size():
		roll -= _kind_weight(weights, i)
		if roll < 0:
			return index_of(names[i])
	return -1


## Missing weights count as 1, so `decor_kinds` alone is a flat distribution.
func _kind_weight(weights: Array[int], index: int) -> int:
	return maxi(weights[index], 0) if index < weights.size() else 1


## Position of a decor name in the generator arrays; -1 for unknown names, so
## a biome that names a missing kind skips it instead of failing.
func index_of(kind_name: String) -> int:
	if _decor_lookup.is_empty():
		for i in _world.decor_names.size():
			if i < _world.decor_textures.size():
				_decor_lookup[_world.decor_names[i]] = i
	return int(_decor_lookup.get(kind_name, -1))


## Depth of a kind: 0 rocks (background), 1 trees, 2 bushes (foreground).
func _draw_layer(kind: int) -> int:
	if kind < 0 or kind >= _world.decor_names.size():
		return 2
	var kind_name := _world.decor_names[kind]
	if kind_name.begins_with("rock"):
		return 0
	if kind_name.begins_with("tree"):
		return 1
	return 2


func _draws_before(a: Dictionary, b: Dictionary) -> bool:
	return _draw_layer(int(a["kind"])) > _draw_layer(int(b["kind"]))


func _scale(kind: int) -> float:
	var scales := _world.decor_scales
	return scales[kind] if kind < scales.size() else 1.0


func _z_index(kind: int) -> int:
	var z_values := _world.decor_z_index
	return z_values[kind] if kind < z_values.size() else 0


func _sways(kind: int) -> bool:
	var sways := _world.decor_sways
	return sways[kind] if kind < sways.size() else false


## Random decoration tint of the biome at `tile_x`, weighted by
## `decor_color_weights`; white when it defines none.
func tint_at(tile_x: int, rng: RandomNumberGenerator) -> Color:
	var index := _biomes.biome_index_at_tile(tile_x)
	if index < 0:
		return Color.WHITE
	var biome := _world.biomes[index]
	if biome.decor_colors.is_empty():
		return Color.WHITE
	var total := 0.0
	for i in biome.decor_colors.size():
		total += _color_weight(biome, i)
	if total <= 0.0:
		return Color.WHITE
	var roll := rng.randf() * total
	for i in biome.decor_colors.size():
		roll -= _color_weight(biome, i)
		if roll <= 0.0:
			return biome.decor_colors[i]
	return biome.decor_colors.back()


## Missing color weights count as 1, so `decor_colors` alone is a flat pick.
func _color_weight(biome: Biome, index: int) -> float:
	if index < biome.decor_color_weights.size():
		return maxf(biome.decor_color_weights[index], 0.0)
	return 1.0


## Turns exactly `ratio` of the living trees of the chunk into dead ones, so a
## biome that wants a fixed share of dead trees gets it instead of drifting
## with the random weights. Runs after every roll, so positions do not change.
func _apply_dead_tree_ratio(
		biome: Biome, decor: Array[Dictionary], rng: RandomNumberGenerator
) -> void:
	if biome == null or biome.decor_dead_tree_ratio <= 0.0 or decor.is_empty():
		return
	var tree_kind := index_of("tree")
	var dead_kind := index_of("tree_dead")
	if tree_kind < 0 or dead_kind < 0:
		return
	var candidates: Array[int] = []
	for i in decor.size():
		if int(decor[i]["kind"]) == tree_kind:
			candidates.append(i)
	if candidates.is_empty():
		return
	var dead_count := roundi(float(candidates.size()) * clampf(biome.decor_dead_tree_ratio, 0.0, 1.0))
	# Fisher-Yates over the candidates only: no RNG needed for the rest of the chunk.
	for i in range(candidates.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = swap
	for i in range(dead_count):
		decor[candidates[i]]["kind"] = dead_kind
		# Dead trees are never tinted.
		decor[candidates[i]]["tint"] = Color.WHITE


## Adds the fixed cushion bush of chunk 0 at the player spawn, after structures
## have been filtered: nothing can drop it afterwards. Random decor within
## `SPAWN_CUSHION_CLEAR_TILES` is removed so the big bush is not covered. The
## tint is the biome's first decor color, with no RNG, so the rest of the
## chunk's seed does not move.
func with_spawn_cushion(
		decor: Array[Dictionary], biome: Biome
) -> Array[Dictionary]:
	var spawn_x := clampi(_world.safe_start_tiles, 0, _world.chunk_width_tiles - 1)
	var kept: Array[Dictionary] = []
	for entry in decor:
		if absi(int(entry["x"]) - spawn_x) > SPAWN_CUSHION_CLEAR_TILES:
			kept.append(entry)
	var kind := index_of("bush_1")
	if kind < 0:
		return kept
	var tint := Color.WHITE
	if biome != null and not biome.decor_colors.is_empty():
		tint = biome.decor_colors[0]
	kept.append({
		"kind": kind,
		"tint": tint,
		"x": spawn_x,
		"scale": SPAWN_CUSHION_SCALE,
		"z_index": -1,
		"cushion": true,
	})
	return kept


## Decor entries whose tile falls inside a structure span are dropped, so no
## bush or rock grows out of the ruins.
func outside_structures(
		decor: Array[Dictionary], structures_here: Array[Dictionary]
) -> Array[Dictionary]:
	var kept: Array[Dictionary] = []
	for entry in decor:
		var inside := false
		for structure in structures_here:
			if absi(int(structure["x"]) - int(entry["x"])) <= int(structure["half"]):
				inside = true
				break
		if not inside:
			kept.append(entry)
	return kept


# ==============================================================================
# TEXTURES
# ==============================================================================
## Texture for a decor kind and tint. Untinted kinds use the original; foliage
## gets a cached copy with only the leaf pixels recolored, so the brown trunk
## survives the biome tint.
func texture_for(kind: int, tint: Color) -> Texture2D:
	var source: Texture2D = _world.decor_textures[kind]
	if source == null or kind >= _world.decor_tinted.size() or not _world.decor_tinted[kind]:
		return source
	return tinted_texture(source, tint)


## Cached copy of `source` with its green pixels recolored to `tint`. The
## thresholds keep teal brick grout out of the structure tint.
func tinted_texture(
		source: Texture2D,
		tint: Color,
		green_over_red: int = 0,
		green_over_blue: int = 0
) -> Texture2D:
	if source == null or tint == Color.WHITE or source.resource_path.is_empty():
		return source
	var key := "%s|%s|%d|%d" % [
		source.resource_path, tint.to_html(false), green_over_red, green_over_blue
	]
	var cached: Texture2D = _decor_tint_cache.get(key)
	if cached:
		return cached
	var image := source.get_image()
	if image == null:
		return source
	var tinted := _tint_foliage(image, tint, green_over_red, green_over_blue)
	if tinted == null:
		return source
	var texture := ImageTexture.create_from_image(tinted)
	_decor_tint_cache[key] = texture
	return texture


## Cached copy of the structure TileSet with its moss recolored to `tint`: the
## atlas textures are tinted, the tile physics is untouched.
func structure_tileset(tile_set: TileSet, tint: Color) -> TileSet:
	if tile_set == null or tint == Color.WHITE or tile_set.resource_path.is_empty():
		return tile_set
	var key := "tileset|%s|%s" % [tile_set.resource_path, tint.to_html(false)]
	var cached: TileSet = _decor_tint_cache.get(key)
	if cached:
		return cached
	var copy := tile_set.duplicate(true) as TileSet
	for i in copy.get_source_count():
		var source := copy.get_source(copy.get_source_id(i)) as TileSetAtlasSource
		if source != null:
			source.texture = tinted_texture(source.texture, tint, 24, 12)
	_decor_tint_cache[key] = copy
	return copy


## Copy of `image` where only the green-dominant pixels (the leaves) take
## `tint * their own brightness`. Trunks, outlines and grey pixels are untouched.
func _tint_foliage(
		image: Image,
		tint: Color,
		green_over_red: int = 0,
		green_over_blue: int = 0
) -> Image:
	var out := image.duplicate() as Image
	if out.is_compressed():
		out.decompress()
	out.convert(Image.FORMAT_RGBA8)
	for y in out.get_height():
		for x in out.get_width():
			var pixel := out.get_pixel(x, y)
			if pixel.a <= 0.0:
				continue
			# Leaves are the only green-dominant pixels of these sprites.
			if (pixel.g - pixel.r) * 255.0 <= float(green_over_red):
				continue
			if (pixel.g - pixel.b) * 255.0 <= float(green_over_blue):
				continue
			var shade := maxf(pixel.r, maxf(pixel.g, pixel.b))
			out.set_pixel(x, y, Color(tint.r * shade, tint.g * shade, tint.b * shade, pixel.a))
	return out


# ==============================================================================
# SPAWN
# ==============================================================================
## Decor sprites of a chunk. The caller does this before everything else: each
## sprite is moved to index 0, so they stay behind Solid and GrassPaint. Their
## bottom edge rests on the surface row (same height as the grass) and they have
## no collision.
func spawn(chunk: WorldChunk, data: Dictionary) -> void:
	var heights: PackedInt32Array = data["heights"]
	var decor: Array = data.get("decor", [])
	var names := _world.decor_names
	for i in range(decor.size()):
		var kind: int = decor[i]["kind"]
		if kind < 0 or kind >= _world.decor_textures.size():
			continue
		var tint: Color = decor[i].get("tint", Color.WHITE)
		var texture: Texture2D = texture_for(kind, tint)
		if texture == null:
			continue
		var tile_x: int = decor[i]["x"]
		var sprite := DecorProp.new()
		if bool(decor[i].get("cushion", false)):
			sprite.name = "SpawnCushion"
			sprite.add_to_group("spawn_cushion")
		else:
			sprite.name = "Decor_%d" % i
		sprite.texture = texture
		sprite.centered = false
		# The offset centers the texture on the node and keeps the origin at the
		# bottom: scaling never lifts the base off the surface and the sway
		# rotates around the ground instead of the top-left corner.
		sprite.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
		sprite.scale = Vector2.ONE * float(decor[i].get("scale", _scale(kind)))
		sprite.z_index = int(decor[i].get("z_index", _z_index(kind)))
		# The tint is already baked into the foliage pixels, so the sprite itself
		# must stay white or the trunk would be tinted too.
		sprite.modulate = Color.WHITE
		sprite.tint_color = tint
		sprite.sways = _sways(kind)
		# Living trees feed the ambient leaf rain with their crown and tint. The
		# dead tree stays out, so it never drops foliage.
		if kind < names.size() and names[kind] == "tree":
			sprite.add_to_group("decor_tree")
		sprite.sway_radius_px = _world.decor_sway_radius_px
		sprite.position = Vector2(
			tile_x * WorldGenerator.TILE_SIZE + WorldGenerator.TILE_SIZE * 0.5,
			heights[tile_x] * WorldGenerator.TILE_SIZE
		)
		chunk.add_child(sprite)
		chunk.move_child(sprite, 0)
