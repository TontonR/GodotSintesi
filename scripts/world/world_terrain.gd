class_name WorldTerrain
extends RefCounted

## Ground heights of the world (T-0114): the noise, the slope-limited chain per
## chunk and the painted mountain left of tile 0.
##
## Heights are cached per chunk because every chunk needs its neighbor's last
## column: `build_clamped_heights` takes index 0 from the previous chunk instead
## of recomputing it, so a seam always matches.

var _world: WorldGenerator
var _biomes: WorldBiomes
var _noise := FastNoiseLite.new()
## Slope-limited heights per chunk: index 0 is the column before the chunk,
## 1..width its own and width+1 the first of the next.
var _clamped_heights: Dictionary = {}
## Clamped height of each chunk's last column, to chain the next chunk.
var _clamped_last: Dictionary = {}
## Mountain painted left of tile 0, left to right; chunk 0 only.
var _left_wall: PackedInt32Array = PackedInt32Array()


func _init(world: WorldGenerator, biomes: WorldBiomes) -> void:
	_world = world
	_biomes = biomes
	_noise.seed = world.current_seed()
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise.frequency = world.noise_frequency
	_noise.fractal_octaves = world.noise_octaves
	_noise.fractal_gain = world.noise_gain


## Ground row of a block. Left of tile 0 there is only the mountain painted by
## chunk 0; without it the ground the player came from stays flat.
func height_at(tile_x: int) -> int:
	if tile_x < 0:
		if _world.left_wall_tiles <= 0:
			return _world.base_height
		return _left_wall_height_at(clampi(tile_x, -_world.left_wall_tiles, -1))
	var chunk_x := floori(float(tile_x) / float(_world.chunk_width_tiles))
	var local := tile_x - chunk_x * _world.chunk_width_tiles
	return clamped_heights_for(chunk_x)[local + 1]


## Clamped heights of a chunk. A chunk needs the previous column, so the missing
## chunks to its left are built first (normally none: chunks load left to right).
func clamped_heights_for(chunk_x: int) -> PackedInt32Array:
	if _clamped_heights.has(chunk_x):
		return _clamped_heights[chunk_x]
	var chain: Array[int] = []
	var x := chunk_x
	while x > 0 and not _clamped_last.has(x - 1):
		chain.push_front(x)
		x -= 1
	chain.push_front(x)
	for cx in chain:
		if not _clamped_heights.has(cx):
			build_clamped_heights(cx)
	return _clamped_heights[chunk_x]


## Builds a chunk's heights limiting each column to `max_step_tiles` from the
## previous one. Same seed = same chain, so chunk seams keep matching.
func build_clamped_heights(chunk_x: int) -> void:
	var chunk_width := _world.chunk_width_tiles
	var start_x := chunk_x * chunk_width
	var biome_data := _biomes.chunk_biome_data(chunk_x)
	var amplitudes: PackedFloat64Array = biome_data["amplitude"]
	var frequencies: PackedFloat64Array = biome_data["frequency"]
	var heights := PackedInt32Array()
	heights.resize(chunk_width + 2)
	# Index 0 is the column before the chunk: take it from the previous chunk
	# instead of recomputing it, or a different biome modifier would break the seam.
	var prev := _world.base_height
	if chunk_x > 0:
		prev = int(_clamped_last[chunk_x - 1])
	heights[0] = prev
	for i in range(1, chunk_width + 2):
		# Biome modifiers are per column; the last one is the next chunk's first.
		var j := mini(i - 1, chunk_width)
		var h := height_at_with(start_x + i - 1, amplitudes[j], frequencies[j])
		h = clampi(h, prev - _world.max_step_tiles, prev + _world.max_step_tiles)
		heights[i] = h
		prev = h
	_clamped_heights[chunk_x] = heights
	_clamped_last[chunk_x] = heights[chunk_width]


## Height with biome modifiers already mixed (passed by the chunk).
func height_at_with(tile_x: int, amplitude: float, frequency: float) -> int:
	var base := _world.base_height
	# Nothing exists left of the start: flat ground, so chunk 0's left edge matches.
	if tile_x < _world.safe_start_tiles:
		return base
	var h := noise_height(tile_x, amplitude, frequency)
	if tile_x >= _world.safe_start_tiles and tile_x < _world.safe_start_tiles + _world.start_blend_tiles:
		var t := float(tile_x - _world.safe_start_tiles) / float(maxi(1, _world.start_blend_tiles))
		return roundi(lerpf(base, h, t))
	return h


func noise_height(tile_x: int, amplitude: float = 1.0, frequency: float = 1.0) -> int:
	# 3 samples for some smoothing without flattening too much.
	var value := 0.0
	for offset in range(-1, 2):
		value += _noise.get_noise_1d(float(tile_x + offset) * frequency)
	value /= 3.0
	return clampi(
		roundi(_world.base_height + value * _world.height_amplitude * amplitude),
		_world.min_height,
		_world.max_height
	)


## Drops the cached heights outside `first..last`. `_clamped_last` (one int per
## chunk) stays so the slope chain can be rebuilt without walking from the start.
func forget_heights_outside(first: int, last: int) -> void:
	for chunk_x in _clamped_heights.keys():
		if chunk_x < first or chunk_x > last:
			_clamped_heights.erase(chunk_x)


## Mountain of chunk 0 as heights per column, left to right (empty when off).
func left_wall() -> PackedInt32Array:
	if _left_wall.is_empty() and _world.left_wall_tiles > 0:
		_left_wall = left_wall_heights()
	return _left_wall


## Wall height at a negative tile (clamped to the painted range).
func _left_wall_height_at(tile_x: int) -> int:
	var count := maxi(_world.left_wall_tiles, 0)
	if count <= 0:
		return _world.base_height
	if _left_wall.is_empty():
		_left_wall = left_wall_heights()
	return _left_wall[clampi(tile_x + count, 0, count - 1)]


## Heights of the mountain left of tile 0, left to right. It starts at the
## ground the player reaches (one 1-tile step per column, climbable) and then
## rises `left_wall_step_rows` per column up to `min_height`, where it stays: a
## massif too tall to climb, so the barrier is hidden as terrain. Not part of
## the clamped chain, because it is a barrier, not generated ground.
func left_wall_heights() -> PackedInt32Array:
	var count := maxi(_world.left_wall_tiles, 0)
	var heights := PackedInt32Array()
	heights.resize(count)
	var row := _world.base_height
	for i in count:
		if i < _world.left_wall_climb_tiles:
			row = maxi(row - 1, _world.min_height)
		else:
			row = maxi(row - _world.left_wall_step_rows, _world.min_height)
		heights[count - 1 - i] = row
	return heights
