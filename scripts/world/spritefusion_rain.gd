class_name SpriteFusionRain
extends Node2D

# ==============================================================================
# RAIN (SPRITE FUSION RECIPE, WORLD SPACE)
# ==============================================================================
# Port of the free (MIT) `rain` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/rain
# The original recipe lives in assets/vfx/spritefusion/rain.ts. Slanted drops
# fall in three depths, splash into short crowns and rings on the wet ground and
# leave a light mist along the floor. It is world space (the `biome_particles`
# layer copies the camera transform), draws in one `_draw()` and reads
# `WorldGenerator.rain_density_at_world_x()` per column, so the rain fades at
# the biome seam and only the cemetery (Biome.rain_density) shows it. The layer
# is hidden inside the castle/dungeon with the rest of the weather.

## Recipe palette (far, mid and near drops, mist).
const C_FAR := Color(0.21960784, 0.26666668, 0.43137255)
const C_FAR_H := Color(0.3372549, 0.39607844, 0.6039216)
const C_MID := Color(0.37254903, 0.454902, 0.67058825)
const C_MID_H := Color(0.6039216, 0.6901961, 0.8784314)
const C_NEAR := Color(0.43529412, 0.5254902, 0.7411765)
const C_NEAR_H := Color(0.8392157, 0.8980392, 1.0)
const C_MIST := Color(0.29411766, 0.3529412, 0.54901963)
## Speed (world px/s) and streak length per depth: far, mid, near.
const SPEED := [760.0, 1050.0, 1450.0]
const LEN := [3.0, 6.0, 12.0]
const BODY := [C_FAR, C_MID, C_NEAR]
const HEAD := [C_FAR_H, C_MID_H, C_NEAR_H]
## Recipe pool for its default area (680x370): far, mid, near.
const DROP_COUNTS := [230, 120, 34]
## Horizontal wind slope of the recipe (-0.22 = leftwards).
const SLANT := -0.22
## Extra spawn strip on the right, because drops drift left while falling.
const SPAWN_RIGHT := 180.0
## Drops are born up to this many px above the view top.
const SPAWN_ABOVE := 200.0
## Lifetime of a ground ring and gravity of the splash droplets.
const RING_LIFE := 0.4
const BITS_GRAVITY := 1900.0
const MIST_ROWS := 9
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Visible world rect is refreshed at this rate; ground is cached per tile.
const REFRESH_SECONDS := 0.1
const GROUND_STEP := 16.0
## Camera jump (teleport) that re-scatters the pool in the new view.
const JUMP_DISTANCE := 768.0

## Pool multiplier (1 = recipe density).
@export_range(0.2, 2.0, 0.05) var density: float = 1.0
## Fixed seed: the same area gets the same rain.
@export var rng_seed: int = 17

## Graphics quality (T-0101): low keeps half the drops and a thinner mist.
var density_scale := 1.0

var _drops: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []
var _bits: Array[Dictionary] = []
var _view := Rect2()
var _world: Node
var _rng := RandomNumberGenerator.new()
var _ground_cache: Dictionary = {}
## Biome rain density per 16 px column, refreshed with the ground cache (T-0218).
## Every drop and mist column asks for density each frame; caching turns hundreds
## of biome-blend queries per frame into a few lookups.
var _density_cache: Dictionary = {}
var _time := 0.0
var _ux := 0.0
var _uy := 1.0
var _refresh_timer := 0.0
var _active := false
var _clip_left := 0
var _clip_right := 0
var _clip_top := 0
var _clip_bottom := 0


func _ready() -> void:
	var dl := sqrt(SLANT * SLANT + 1.0)
	_ux = SLANT / dl
	_uy = 1.0 / dl
	_rng.seed = rng_seed
	_view = _compute_view()
	_build_pool()


## Graphics quality (T-0101): low keeps fewer drops and a thinner mist.
func set_quality(scale: float) -> void:
	density_scale = clampf(scale, 0.0, 1.0)
	if density_scale <= 0.0:
		_active = false
		_splashes.clear()
		_bits.clear()
	queue_redraw()


func _process(delta: float) -> void:
	# Hidden inside the castle/dungeon with the whole weather layer.
	if not is_visible_in_tree():
		return
	_time += delta
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = REFRESH_SECONDS
		_refresh_targets()
	if not _active:
		return
	_step(delta)
	queue_redraw()


## Creates the fixed pool. Positions are only provisional until the first active
## view scatters them on real ground; other biomes pay no ground queries.
func _build_pool() -> void:
	for layer in 3:
		var count := roundi(float(DROP_COUNTS[layer]) * density)
		for _i in count:
			var drop := {
				"x": _rng.randf_range(_view.position.x, _view.end.x + SPAWN_RIGHT),
				"y": _rng.randf_range(_view.position.y - SPAWN_ABOVE, _view.end.y),
				"layer": layer,
				"sp": float(SPEED[layer]) * _rng.randf_range(0.9, 1.1),
				"stop": _view.end.y,
				"keep": _rng.randf(),
				"on": false,
			}
			_drops.append(drop)


## Refreshes the visible world rect, the ground cache and whether any column in
## view belongs to a rainy biome. Re-scatters the pool on entering the rain or
## after a camera jump (teleport, load).
func _refresh_targets() -> void:
	var previous := _view
	_density_cache.clear()
	_view = _compute_view()
	if _view.size.x <= 0.0 or _view.size.y <= 0.0:
		_active = false
		return
	var jumped := previous.size.x > 0.0 and _view.position.distance_to(previous.position) > JUMP_DISTANCE
	var was_active := _active
	var peak := 0.0
	for i in 5:
		var sample_x := _view.position.x + _view.size.x * float(i) / 4.0
		peak = maxf(peak, _density_at(sample_x))
	_active = peak > 0.01 and density_scale > 0.0
	if not _active:
		if was_active:
			_splashes.clear()
			_bits.clear()
			queue_redraw()
		return
	_refresh_ground()
	if not was_active or jumped:
		_scatter_pool()


func _scatter_pool() -> void:
	_splashes.clear()
	_bits.clear()
	for drop in _drops:
		_reset_drop(drop, false)
		_update_on(drop)


func _reset_drop(drop: Dictionary, from_top: bool) -> void:
	var top := _view.position.y
	var x := _rng.randf_range(_view.position.x, _view.end.x + SPAWN_RIGHT)
	drop["x"] = x
	var ground := _ground_at(x)
	var y := top - _rng.randf_range(0.0, SPAWN_ABOVE) if from_top else _rng.randf_range(top - SPAWN_ABOVE, ground)
	drop["y"] = y
	var layer := int(drop["layer"])
	drop["sp"] = float(SPEED[layer]) * _rng.randf_range(0.9, 1.1)
	drop["stop"] = ground - _rng.randf_range(10.0, 140.0)


## Pool thinning at the biome seam and on low quality: every drop has a fixed
## roll in `keep` and only draws while the local rain density beats it.
func _update_on(drop: Dictionary) -> void:
	var threshold := _density_at(float(drop["x"])) * density_scale
	drop["on"] = float(drop["keep"]) < threshold


func _step(delta: float) -> void:
	var view_left := _view.position.x
	var view_right := _view.end.x
	var view_bottom := _view.end.y
	for drop in _drops:
		var x := float(drop["x"]) + _ux * float(drop["sp"]) * delta
		var y := float(drop["y"]) + _uy * float(drop["sp"]) * delta
		drop["x"] = x
		drop["y"] = y
		_update_on(drop)
		var layer := int(drop["layer"])
		if layer == 0 and y > float(drop["stop"]):
			_reset_drop(drop, true)
			_update_on(drop)
			continue
		var ground := _ground_at(x)
		if y >= ground:
			if bool(drop["on"]) and x > view_left - 40.0 and x < view_right + 40.0:
				if layer == 2 or _rng.randf() < 0.6:
					_splashes.append({"x": x, "t": _time})
				var bit_count := 3 if layer == 2 else _rng.randi_range(0, 2)
				for _k in bit_count:
					_bits.append({
						"x": x,
						"y": ground - 1.0,
						"vx": _rng.randf_range(-90.0, 70.0),
						"vy": -_rng.randf_range(110.0, 230.0),
						"life": _rng.randf_range(0.18, 0.32),
					})
			_reset_drop(drop, true)
			_update_on(drop)
			continue
		if x < view_left - 340.0 or x > view_right + 340.0 or y > view_bottom + 260.0:
			_reset_drop(drop, true)
			_update_on(drop)
	for i in range(_bits.size() - 1, -1, -1):
		var bit: Dictionary = _bits[i]
		var life := float(bit["life"]) - delta
		if life <= 0.0:
			_bits.remove_at(i)
			continue
		var vx := float(bit["vx"])
		var vy := float(bit["vy"]) + BITS_GRAVITY * delta
		var bx := float(bit["x"]) + vx * delta
		var by := float(bit["y"]) + vy * delta
		if by > _ground_at(bx):
			_bits.remove_at(i)
			continue
		bit["life"] = life
		bit["vx"] = vx
		bit["vy"] = vy
		bit["x"] = bx
		bit["y"] = by
	for i in range(_splashes.size() - 1, -1, -1):
		if _time - float(_splashes[i]["t"]) > RING_LIFE:
			_splashes.remove_at(i)


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	if not _active or _drops.is_empty():
		return
	_clip_left = floori(_view.position.x) - 2
	_clip_top = floori(_view.position.y) - 2
	_clip_right = ceili(_view.position.x + _view.size.x) + 2
	_clip_bottom = ceili(_view.position.y + _view.size.y) + 2
	_draw_layer(0)
	_draw_layer(1)
	_draw_mist()
	_draw_splashes()
	_draw_bits()
	_draw_layer(2)


func _draw_layer(layer: int) -> void:
	var length: float = LEN[layer]
	var body: Color = BODY[layer]
	var head: Color = HEAD[layer]
	for drop in _drops:
		if int(drop["layer"]) != layer or not bool(drop["on"]):
			continue
		var x := float(drop["x"])
		var y := float(drop["y"])
		if x < _clip_left - 32 or x > _clip_right + 32 or y < _clip_top - 32 or y > _clip_bottom + 32:
			continue
		var tx := x - _ux * length
		var ty := y - _uy * length
		var mx := x - _ux * length * 0.4
		var my := y - _uy * length * 0.4
		_line(tx, ty, mx, my, body)
		_line(mx, my, x, y, head)


func _draw_mist() -> void:
	var tick := floori(_time * 8.0)
	var from_x := floori(_view.position.x) - 30
	var to_x := ceili(_view.end.x) + 30
	for x in range(from_x, to_x + 1):
		var density_here := _density_at(float(x))
		if density_here <= 0.01:
			continue
		var strength := density_here * density_scale
		var fy := roundi(_ground_at(float(x)))
		if fy < _clip_top - MIST_ROWS or fy > _clip_bottom:
			continue
		var m := (
			_noise(float(x) * 0.06 + _time * 0.5, 3)
			+ _noise(float(x) * 0.15 - _time * 0.8, 4) * 0.5
			+ 1.0
		) / 2.5
		if _hash(float(x), tick) < 0.04:
			_dot(float(x), float(fy), C_MID_H, strength)
		for r in MIST_ROWS:
			var a := m * 0.32 * (1.0 - float(r) / float(MIST_ROWS)) * strength
			if a > 0.0:
				_dot(float(x), float(fy - r), C_MIST, a)


func _draw_splashes() -> void:
	for splash in _splashes:
		var u := (_time - float(splash["t"])) / RING_LIFE
		if u < 0.0 or u >= 1.0:
			continue
		var sx := float(splash["x"])
		var gy := _ground_at(sx)
		var rx := 1.0 + 5.0 * sqrt(u)
		var color := C_MID_H if u < 0.3 else C_MID
		_ring(sx, gy, rx, rx * 0.25, color, 1.0 - u)


func _draw_bits() -> void:
	for bit in _bits:
		_put_pixel(floori(float(bit["x"])), floori(float(bit["y"])), C_NEAR_H)


## Recipe `splash()`: front half of an ellipse drawn with Bayer dithering.
func _ring(cx: float, cy: float, rx: float, ry: float, color: Color, a: float) -> void:
	var n := ceili(maxf(rx, ry) * TAU * 1.3)
	var ratio := ry / maxf(1.0, rx)
	for j in n:
		var ang := float(j) / float(n) * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		if sa < -0.2:
			continue
		for oi in 3:
			var o := -0.5 + 0.5 * float(oi)
			_dot(cx + ca * (rx + o), cy + sa * (ry + o * ratio), color, a)


func _dot(x: float, y: float, color: Color, a: float = 1.0) -> void:
	if a <= 0.0:
		return
	var px := floori(x)
	var py := floori(y)
	if a < 1.0:
		var bayer := float(BAYER[((py & 3) << 2) | (px & 3)])
		if a <= (bayer + 0.5) / 16.0:
			return
	_put_pixel(px, py, color)


func _put_pixel(x: int, y: int, color: Color) -> void:
	if x < _clip_left or x > _clip_right or y < _clip_top or y > _clip_bottom:
		return
	draw_rect(Rect2(float(x), float(y), 1.0, 1.0), color)


## Recipe `Px.line()`: Bresenham between rounded endpoints, one world pixel.
func _line(x0: float, y0: float, x1: float, y1: float, color: Color) -> void:
	var px := roundi(x0)
	var py := roundi(y0)
	var ex := roundi(x1)
	var ey := roundi(y1)
	var dx := absi(ex - px)
	var dy := -absi(ey - py)
	var sx := 1 if px < ex else -1
	var sy := 1 if py < ey else -1
	var err := dx + dy
	for _n in 4096:
		_put_pixel(px, py, color)
		if px == ex and py == ey:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			px += sx
		if e2 <= dx:
			err += dx
			py += sy


# --- World queries ----------------------------------------------------------

func _refresh_ground() -> void:
	_resolve_world()
	_ground_cache.clear()
	var fallback := _view.end.y
	var from_x := floorf((_view.position.x - 340.0) / GROUND_STEP) * GROUND_STEP
	var to_x := _view.end.x + 380.0
	var x := from_x
	while x <= to_x:
		_ground_cache[floori(x / GROUND_STEP)] = _sample_ground(x, fallback)
		x += GROUND_STEP


func _ground_at(world_x: float) -> float:
	var key := floori(world_x / GROUND_STEP)
	if _ground_cache.has(key):
		return float(_ground_cache[key])
	var value := _sample_ground(float(key) * GROUND_STEP, _view.end.y)
	_ground_cache[key] = value
	return value


func _sample_ground(world_x: float, fallback: float) -> float:
	_resolve_world()
	if is_instance_valid(_world) and _world.has_method("ground_y_at"):
		return float(_world.call("ground_y_at", world_x))
	return fallback


## Rain density of the biome under `world_x`, blended at the seam.
func _density_at(world_x: float) -> float:
	var key := floori(world_x / GROUND_STEP)
	if _density_cache.has(key):
		return float(_density_cache[key])
	_resolve_world()
	var value := 0.0
	if is_instance_valid(_world) and _world.has_method("rain_density_at_world_x"):
		value = clampf(float(_world.call("rain_density_at_world_x", world_x)), 0.0, 1.0)
	_density_cache[key] = value
	return value


## The ambient layer is built before the generator in `game.tscn`, so the group
## lookup is retried until the world exists.
func _resolve_world() -> void:
	if is_instance_valid(_world):
		return
	if get_tree() != null:
		_world = get_tree().get_first_node_in_group("world_generator")


## Visible world rect, with the camera zoom divided out (same as `Fireflies`).
func _compute_view() -> Rect2:
	var size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return Rect2(Vector2.ZERO, size)
	var span := size
	if camera.zoom.x > 0.0 and camera.zoom.y > 0.0:
		span = size / camera.zoom
	return Rect2(camera.get_screen_center_position() - span * 0.5, span)


# --- Recipe hashes ----------------------------------------------------------

func _hash(n: float, k: int = 0) -> float:
	var v := int(n) + 1 + k * 7919
	var mixed := (v * 2654435761) & 0xffffffff
	return float(mixed % 100000) / 100000.0


func _noise(x: float, seed: int = 0) -> float:
	var i := floorf(x)
	var f := x - i
	var u := f * f * (3.0 - 2.0 * f)
	var a := _hash(i, seed)
	var b := _hash(i + 1.0, seed)
	return a * 2.0 - 1.0 + (b - a) * 2.0 * u
