class_name WorldBiomes
extends RefCounted

## Biome runs, transition windows and the ambient/sky queries of the world
## (T-0114). The generator keeps the exports (`biomes`, `biome_frequency`,
## `min_biome_tiles`, ...) and the public API; this module decides the biome of
## every block and how two biomes blend at their seam.
##
## Its only state is the run list and the two ambient caches, so rebuilding the
## generator gives exactly the same answers.

## Ambient weather is on only when at least this share of the transition window
## belongs to the biome; below it, it is off. This makes the switch abrupt near
## the biome instead of a long density fade.
const AMBIENT_SHARE_CUTOFF := 0.8
## The temperature noise runs slower than the order noise, so climate zones are
## wider than one biome run (T-0123).
const TEMPERATURE_FREQUENCY_FACTOR := 0.35
## Below/above these values a biome is polar/tropical; the two never touch.
const COLD_BIOME_TEMPERATURE := 0.2
const HOT_BIOME_TEMPERATURE := 0.8

var _world: WorldGenerator
## Noise that decides the order of the biomes: own seed (+1000) and frequency
## per block instead of per chunk.
var _biome_noise := FastNoiseLite.new()
## Low-frequency climate noise (own seed +2000); its value is the target
## temperature of the run, not the run order.
var _temperature_noise := FastNoiseLite.new()
## Biome runs already decided, in order: {start, index, length} in tiles.
var _biome_runs: Array[Dictionary] = []
## Raw ambient amount per tile (`Vector2i(tile, 0 = leaves / 1 = snow)`), cached
## because the ambient VFX ask for every visible tile every 0.1 s.
var _ambient_amount_cache: Dictionary = {}
## Blended density per tile, cached with the same key as the amount.
var _ambient_density_cache: Dictionary = {}
## Blended `fog_density` per tile (T-0146): the fog banks ask once per sample and
## the answer only changes at the seam.
var _fog_density_cache: Dictionary = {}
## Blended `rain_density` per tile (T-0203), same cache pattern as the fog.
var _rain_density_cache: Dictionary = {}
## Screen filter per block, cached by tile: the filter asks once per frame and
## the answer only changes at the seam.
var _screen_cache: Dictionary = {}
## Biome counts per tile. Computing them walks the whole transition window
## (257 blocks), and the grass tint asks for every visible tile every frame
## (T-0189), so the window is only summed once per block.
var _counts_cache: Dictionary = {}


## Fog density of the biome at `world_x`, blended over the same transition
## window as the particles. 0 outside the biomes that set `fog_density`.
func fog_density_at_world_x(world_x: float) -> float:
	var biomes := _world.biomes
	if biomes.is_empty():
		return 0.0
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	if _fog_density_cache.has(tile_x):
		return float(_fog_density_cache[tile_x])
	var counts := _biome_counts_at_tile(tile_x)
	var samples := 0
	var weighted := 0.0
	for index in counts:
		var count := int(counts[index])
		samples += count
		if index >= 0 and index < biomes.size():
			weighted += float(count) * clampf(biomes[index].fog_density, 0.0, 1.0)
	var density := 0.0 if samples <= 0 else weighted / float(samples)
	if _fog_density_cache.size() > 8192:
		_fog_density_cache.clear()
	_fog_density_cache[tile_x] = density
	return density


## Rain density of the biome at `world_x`, blended over the same transition
## window as the particles. 0 outside the biomes that set `rain_density`.
func rain_density_at_world_x(world_x: float) -> float:
	var biomes := _world.biomes
	if biomes.is_empty():
		return 0.0
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	if _rain_density_cache.has(tile_x):
		return float(_rain_density_cache[tile_x])
	var counts := _biome_counts_at_tile(tile_x)
	var samples := 0
	var weighted := 0.0
	for index in counts:
		var count := int(counts[index])
		samples += count
		if index >= 0 and index < biomes.size():
			weighted += float(count) * clampf(biomes[index].rain_density, 0.0, 1.0)
	var density := 0.0 if samples <= 0 else weighted / float(samples)
	if _rain_density_cache.size() > 8192:
		_rain_density_cache.clear()
	_rain_density_cache[tile_x] = density
	return density


func _init(world: WorldGenerator) -> void:
	_world = world
	configure_noise()


## Reads the seed and the exports again. `_ready` calls this once the run seed is
## resolved; the run list is kept on purpose, so whatever was decided before
## that (a sky query from another node's `_ready`) stays as it was.
func configure_noise() -> void:
	_biome_noise.seed = _world.current_seed() + 1000
	_biome_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	# Biome is decided per block: the exported frequency is still per chunk.
	_biome_noise.frequency = _world.biome_frequency / float(maxi(_world.chunk_width_tiles, 1))
	_temperature_noise.seed = _world.current_seed() + 2000
	_temperature_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_temperature_noise.frequency = _biome_noise.frequency * TEMPERATURE_FREQUENCY_FACTOR


# ==============================================================================
# BIOME RUNS
# ==============================================================================
## Biome index of a block. The first run is the safe zone with the first biome.
## Runs are decided left to right and cached, so any block is cheap to query.
func biome_index_at_tile(tile_x: int) -> int:
	var biomes := _world.biomes
	if biomes.is_empty():
		return -1
	if tile_x < 0:
		tile_x = 0
	_ensure_biome_runs(tile_x)
	var index := int(_biome_runs[0]["index"])
	for run in _biome_runs:
		if tile_x < int(run["start"]):
			break
		index = int(run["index"])
	return index


## Decides new runs until the one containing `tile_x` exists.
func _ensure_biome_runs(tile_x: int) -> void:
	if _biome_runs.is_empty():
		_biome_runs.append(_make_biome_run(0, -1))
	while tile_x >= int(_biome_runs.back()["start"]) + int(_biome_runs.back()["length"]):
		var previous: Dictionary = _biome_runs.back()
		var start := int(previous["start"]) + int(previous["length"])
		_biome_runs.append(_make_biome_run(start, int(previous["index"])))


## A biome run: its biome never repeats the previous one and must already be
## unlocked at that distance. The length is rolled between `min_biome_tiles`
## and `max_biome_tiles`, so there are no micro-biomes and no endless stretches.
func _make_biome_run(start_tile: int, previous_index: int) -> Dictionary:
	var index := 0 if previous_index < 0 else _roll_biome_at(start_tile, previous_index)
	var sector := _world.biome_sector_tiles if _world.biome_sector_tiles > 0 else _world.chunk_width_tiles
	var shortest := maxi(_world.min_biome_tiles, sector)
	var longest := maxi(_world.max_biome_tiles, shortest)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:biome:%d" % [_world.current_seed(), start_tile])
	var length := shortest + rng.randi_range(0, (longest - shortest) / sector) * sector
	return {"start": start_tile, "index": index, "length": length}


## Weighted pick among the biomes unlocked at `tile_x`, never the previous one.
## The low-frequency temperature noise shifts the weights towards biomes of a
## similar climate; a polar and a tropical biome are never allowed to touch.
func _roll_biome_at(tile_x: int, previous_index: int) -> int:
	var biomes := _world.biomes
	var allowed: Array[int] = []
	var weights: Array[float] = []
	var total := 0.0
	var target := clampf(
		_temperature_noise.get_noise_1d(float(tile_x)) * 0.5 + 0.5, 0.0, 1.0
	)
	for i in biomes.size():
		if i == previous_index:
			continue
		if biomes[i].min_distance_tiles > tile_x:
			continue
		var weight := maxf(biomes[i].spawn_weight, 0.0)
		if weight <= 0.0:
			continue
		if previous_index >= 0 and _is_climate_seam(biomes[previous_index], biomes[i]):
			continue
		# Affinity 1 at the target temperature, 0 at the opposite end; the floor
		# keeps every climate reachable without turning the pick into a hard band.
		var affinity := 1.0 - clampf(absf(biomes[i].temperature - target), 0.0, 1.0)
		weight *= maxf(affinity, 0.05)
		allowed.append(i)
		weights.append(weight)
		total += weight
	if allowed.is_empty():
		return previous_index if previous_index >= 0 else 0
	var roll := clampf(
		_biome_noise.get_noise_1d(float(tile_x)) * _world.biome_contrast + 0.5, 0.0, 1.0
	) * total
	for i in allowed.size():
		roll -= weights[i]
		if roll <= 0.0:
			return allowed[i]
	return allowed.back()


## Polar and tropical biomes cannot share a seam: snow next to desert without a
## temperate biome between them breaks the climate continuity (T-0123).
static func _is_climate_seam(a: Biome, b: Biome) -> bool:
	return (
		(a.temperature <= COLD_BIOME_TEMPERATURE and b.temperature >= HOT_BIOME_TEMPERATURE)
		or (a.temperature >= HOT_BIOME_TEMPERATURE and b.temperature <= COLD_BIOME_TEMPERATURE)
	)


## Chunk biome for enemies and counts: the one at the central block.
func biome_for_chunk(chunk_x: int) -> Biome:
	var width := _world.chunk_width_tiles
	var index := biome_index_at_tile(chunk_x * width + width / 2)
	if index < 0:
		return null
	return _world.biomes[index]


## Start X (pixels) of the next biome run to the right of `world_x`, or -1 when
## there are no biomes.
func next_biome_start_x(world_x: float) -> float:
	if _world.biomes.is_empty():
		return -1.0
	var tile := maxi(floori(world_x / float(WorldGenerator.TILE_SIZE)), 0)
	_ensure_biome_runs(tile)
	var last: Dictionary = _biome_runs.back()
	# The runs only exist up to the player: append one more to have a next one.
	_ensure_biome_runs(int(last["start"]) + int(last["length"]))
	for run in _biome_runs:
		var start := int(run["start"]) * WorldGenerator.TILE_SIZE
		if start > world_x + 1.0:
			return float(start)
	return -1.0


# ==============================================================================
# WORLD QUERIES
# ==============================================================================
## Biome of the block containing `world_x`; used by ambient particles.
func biome_at_world_x(world_x: float) -> Biome:
	var index := biome_index_at_tile(floori(world_x / float(WorldGenerator.TILE_SIZE)))
	if index < 0:
		return null
	return _world.biomes[index]


## Cache slot of an ambient. One slot per name: `leaves` and `sand` used to
## share slot 0, so whichever asked first answered for the other one and the
## desert grains never saw their own share.
func _ambient_key(ambient: String) -> int:
	match ambient:
		"snow":
			return 1
		"sand":
			return 2
	return 0


## Raw share (0..1) of the transition window that belongs to `ambient`. This
## is the particle quantity: particles thin out gradually through the biome
## edge instead of switching on at one tile.
func ambient_amount_at_world_x(world_x: float, ambient: String) -> float:
	var biomes := _world.biomes
	if biomes.is_empty():
		return 0.0
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	var key := Vector2i(tile_x, _ambient_key(ambient))
	if _ambient_amount_cache.has(key):
		return float(_ambient_amount_cache[key])
	var counts := _biome_counts_at_tile(tile_x)
	var samples := 0
	var matching := 0
	for index in counts:
		var count := int(counts[index])
		samples += count
		if index >= 0 and index < biomes.size() and biomes[index].ambient == ambient:
			matching += count
	var amount := 0.0 if samples <= 0 else float(matching) / float(samples)
	if _ambient_amount_cache.size() > 8192:
		_ambient_amount_cache.clear()
	_ambient_amount_cache[key] = amount
	return amount


## Hard snow-cover edge: the blanket exists only once at least
## `AMBIENT_SHARE_CUTOFF` of the transition window belongs to `ambient`. The
## snow drawing extends this edge over flat ground, so the visible cap ends on
## a height change instead of in the middle of a flat run.
func ambient_share_at_world_x(world_x: float, ambient: String) -> float:
	return 1.0 if ambient_amount_at_world_x(world_x, ambient) >= AMBIENT_SHARE_CUTOFF else 0.0


## Density multiplier of the ambient, blended over the same transition window
## as the amount. The meadow's 0.2 therefore ramps into the red forest's 1.0
## instead of jumping at the block where the biome changes.
func ambient_density_at_world_x(world_x: float, ambient: String) -> float:
	var biomes := _world.biomes
	if biomes.is_empty():
		return 0.0
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	var key := Vector2i(tile_x, _ambient_key(ambient))
	if _ambient_density_cache.has(key):
		return float(_ambient_density_cache[key])
	var counts := _biome_counts_at_tile(tile_x)
	var matching := 0
	var weighted := 0.0
	for index in counts:
		var count := int(counts[index])
		if index >= 0 and index < biomes.size() and biomes[index].ambient == ambient:
			matching += count
			weighted += float(count) * clampf(biomes[index].ambient_density, 0.0, 1.0)
	var density := 0.0 if matching <= 0 else weighted / float(matching)
	if _ambient_density_cache.size() > 8192:
		_ambient_density_cache.clear()
	_ambient_density_cache[key] = density
	return density


## Open-sky leaf tint of the biome at `world_x`; transparent means the
## Sprite Fusion autumn palette. The canopy leaves use each tree's own tint.
func ambient_leaf_color_at_world_x(world_x: float) -> Color:
	var biome := biome_at_world_x(world_x)
	if biome == null:
		return Color(0, 0, 0, 0)
	return biome.ambient_leaf_color


## Sky colour of the biome at `world_x`, blended through the transition window
## like the ground tint. `DayNightCycle` uses it as its day colour, so every
## biome can have its own sky and the change fades at the seam.
func sky_color_at_world_x(world_x: float) -> Color:
	if _world.biomes.is_empty():
		return Color(0, 0, 0, 0)
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	return _mixed_biome_color(_biome_counts_at_tile(tile_x), "sky")


## Screen filter of the biome at `world_x`: tint (RGB + strength in alpha),
## edge halo and heat wobble, all blended over the transition window. One call
## per frame for the filter layer, so the counts are computed once.
func screen_filter_at_world_x(world_x: float) -> Dictionary:
	var empty := {
		"tint": Color(1, 1, 1, 0),
		"edge": Color(0, 0, 0, 0),
		"wobble": 0.0,
	}
	if _world.biomes.is_empty():
		return empty
	var tile_x := floori(world_x / float(WorldGenerator.TILE_SIZE))
	if _screen_cache.has(tile_x):
		return _screen_cache[tile_x]
	var counts := _biome_counts_at_tile(tile_x)
	var filter := {
		"tint": _mixed_biome_color(counts, "screen_tint"),
		"edge": _mixed_biome_color(counts, "screen_edge"),
		"wobble": _mixed_biome_wobble(counts),
	}
	if _screen_cache.size() > 512:
		_screen_cache.clear()
	_screen_cache[tile_x] = filter
	return filter


## Biome channel tint at a block ("grass", "forest", "rock", "snow", "sky",
## "screen_tint" or "screen_edge").
func biome_color_at_tile(tile_x: int, channel: String) -> Color:
	if _world.biomes.is_empty():
		return Color.WHITE
	return _mixed_biome_color(_biome_counts_at_tile(tile_x), channel)


# ==============================================================================
# TRANSITIONS
# ==============================================================================
## Blocks the transition between two biomes lasts (0 = one full chunk).
func _transition_tiles() -> int:
	return _world.biome_transition_tiles if _world.biome_transition_tiles > 0 else _world.chunk_width_tiles


func _transition_half_tiles() -> int:
	return maxi(_transition_tiles() / 2, 0)


## Biome counts in the transition window of a block.
func _biome_counts_at_tile(tile_x: int) -> Dictionary:
	if _counts_cache.has(tile_x):
		return _counts_cache[tile_x]
	var half := _transition_half_tiles()
	var counts: Dictionary = {}
	for i in range(-half, half + 1):
		_add_biome_count(counts, tile_x + i)
	if _counts_cache.size() > 8192:
		_counts_cache.clear()
	_counts_cache[tile_x] = counts
	return counts


func _add_biome_count(counts: Dictionary, tile_x: int) -> void:
	var index := biome_index_at_tile(tile_x)
	if index >= 0:
		counts[index] = int(counts.get(index, 0)) + 1


func _remove_biome_count(counts: Dictionary, tile_x: int) -> void:
	var index := biome_index_at_tile(tile_x)
	if index < 0:
		return
	var remaining := int(counts.get(index, 0)) - 1
	if remaining <= 0:
		counts.erase(index)
	else:
		counts[index] = remaining


## Average of the biome colors counted in the window. Each biome can
## give a different color for grass, forests and mountain rock.
func _mixed_biome_color(counts: Dictionary, channel: String = "grass") -> Color:
	var samples := 0
	for index in range(_world.biomes.size()):
		samples += int(counts.get(index, 0))
	if samples <= 0:
		return Color.WHITE
	var total := Color(0.0, 0.0, 0.0, 0.0)
	for index in range(_world.biomes.size()):
		var biome := _world.biomes[index]
		var color := biome.grass_color
		match channel:
			"forest":
				color = biome.forest_color
			"vegetation":
				# Alpha 0 keeps the forest tint, so old biomes stay as they were.
				color = biome.forest_color if biome.vegetation_color.a <= 0.0 else biome.vegetation_color
			"rock":
				color = biome.rock_color
			"snow":
				color = biome.snow_color
			"sky":
				color = biome.sky_color
			"screen_tint":
				color = biome.screen_tint
			"screen_edge":
				color = biome.screen_edge_color
		total += color * float(counts.get(index, 0))
	return total / float(samples)


## Average heat wobble of the window; same fixed order as the colours.
func _mixed_biome_wobble(counts: Dictionary) -> float:
	var samples := 0
	var total := 0.0
	for index in range(_world.biomes.size()):
		var weight := int(counts.get(index, 0))
		if weight <= 0:
			continue
		samples += weight
		total += _world.biomes[index].screen_wobble * float(weight)
	if samples <= 0:
		return 0.0
	return total / float(samples)


## Average of the window's terrain modifiers. Fixed order by index
## so two chunks compute exactly the same float at their seam.
func _mixed_terrain(counts: Dictionary) -> Dictionary:
	var samples := 0
	var amplitude := 0.0
	var frequency := 0.0
	for index in range(_world.biomes.size()):
		var weight := float(counts.get(index, 0))
		if weight <= 0.0:
			continue
		samples += int(weight)
		amplitude += _world.biomes[index].terrain_amplitude_multiplier * weight
		frequency += _world.biomes[index].terrain_frequency_multiplier * weight
	if samples <= 0:
		return {"amplitude": 1.0, "frequency": 1.0}
	return {
		"amplitude": amplitude / float(samples),
		"frequency": frequency / float(samples),
	}


## Chunk biome data (plus the extra column): grass colors and
## terrain modifiers in a single sliding-window pass.
func chunk_biome_data(chunk_x: int) -> Dictionary:
	var width := _world.chunk_width_tiles
	var tints := PackedColorArray()
	var amplitudes := PackedFloat64Array()
	var frequencies := PackedFloat64Array()
	tints.resize(width + 1)
	amplitudes.resize(width + 1)
	frequencies.resize(width + 1)
	if _world.biomes.is_empty():
		tints.fill(Color.WHITE)
		amplitudes.fill(1.0)
		frequencies.fill(1.0)
		return {"tints": tints, "amplitude": amplitudes, "frequency": frequencies}
	var half := _transition_half_tiles()
	var start_x := chunk_x * width
	var counts: Dictionary = {}
	for tile_x in range(start_x - half, start_x + half + 1):
		_add_biome_count(counts, tile_x)
	for i in range(width + 1):
		tints[i] = _mixed_biome_color(counts)
		var terrain := _mixed_terrain(counts)
		amplitudes[i] = float(terrain["amplitude"])
		frequencies[i] = float(terrain["frequency"])
		_remove_biome_count(counts, start_x + i - half)
		_add_biome_count(counts, start_x + i + half + 1)
	return {"tints": tints, "amplitude": amplitudes, "frequency": frequencies}
