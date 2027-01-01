class_name SpriteFusionPoison
extends Sprite2D

# ==============================================================================
# POISON POOL (SPRITE FUSION RECIPE, WORLD SPACE)
# ==============================================================================
# Port of the free (MIT) `poison` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/poison
# The recipe lives in assets/vfx/spritefusion/poison.ts and has three kinds
# (cloud, puddle, aura). This node ports `puddle` (a green pool that opens on
# the ground) and `cloud` (play_cloud: a smashed flask of gas, drops and
# bubbles over a damp ground stain, with no pool body). The body one is
# `PoisonAura`.
# Palette and pixel maths are the recipe's (8 acid tones, Bayer dithering for
# the faded edges), drawn into a small RGBA8 canvas anchored in the world so it
# never leaves a node tree behind.

const CANVAS_SIZE := Vector2i(360, 192)
## Canvas top-left relative to the pool's ground point: mostly above it.
const CANVAS_OFFSET := Vector2(-180.0, -176.0)
## The pool needs this long to reach its full width (s).
const GROW := 0.6
## Fade after `stop()` (s).
const DRY := 1.4
## How long the cloud kind takes to finish dissipating after its life (s).
const CLOUD_FADE := 0.5
## Half width of a pool of `size` 1 (px).
const BASE_WIDTH := 14.0
## Gas puffs alive at once: past this the pool stops smoking.
const MAX_GAS := 18
const GRAVITY := 1700.0
## Pool/cloud canvas rebuild cadence (T-0218): 30 fps instead of every frame.
const RENDER_INTERVAL := 1.0 / 30.0
## POISON palette of the recipe, white first.
const TONES: Array[Color] = [
	Color(0.965, 1.0, 0.761),
	Color(0.812, 1.0, 0.388),
	Color(0.557, 0.918, 0.247),
	Color(0.333, 0.725, 0.184),
	Color(0.192, 0.51, 0.196),
	Color(0.137, 0.333, 0.18),
	Color(0.09, 0.2, 0.125),
	Color(0.055, 0.114, 0.078),
]
const OUTLINE := Color(0.102, 0.078, 0.133)
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## Scales the pool: width, bubbles and gas, like the recipe's `size`.
@export_range(0.5, 2.0, 0.1) var size: float = 1.0

var _ground := Vector2.ZERO
var _time := 0.0
var _stopped_at := INF
var _is_cloud := false
var _rng := RandomNumberGenerator.new()
var _bubbles: Array[Dictionary] = []
var _pops: Array[Dictionary] = []
var _gas: Array[Dictionary] = []
var _drops: Array[Dictionary] = []
var _specks: Array[Dictionary] = []
var _image: Image
var _texture: ImageTexture
var _origin := Vector2.ZERO
var _render_accum := 0.0


func _ready() -> void:
	add_to_group("poison_fx")
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3


## Opens the pool on `ground_point` (the feet of the target). Call after adding
## the node to the tree. `lifetime <= 0` keeps it until `stop()` is called.
func play(ground_point: Vector2, lifetime: float = 4.0, pool_size: float = 1.0) -> void:
	_is_cloud = false
	_begin(ground_point, lifetime, pool_size)


## Opens the recipe `cloud` kind on `ground_point` for `lifetime` seconds
## (no pool body: a ground-hugging gas burst, bubbles, drops and specks).
func play_cloud(ground_point: Vector2, lifetime: float = 2.0, cloud_size: float = 0.7) -> void:
	_is_cloud = true
	_begin(ground_point, lifetime, cloud_size)


func _begin(ground_point: Vector2, lifetime: float, kind_size: float) -> void:
	size = kind_size
	_ground = Vector2(roundf(ground_point.x), roundf(ground_point.y))
	global_position = _ground
	offset = CANVAS_OFFSET
	_origin = _ground + CANVAS_OFFSET
	_time = 0.0
	_render_accum = RENDER_INTERVAL
	_stopped_at = INF if lifetime <= 0.0 else lifetime
	_rng.randomize()
	_image = Image.create(CANVAS_SIZE.x, CANVAS_SIZE.y, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_texture = ImageTexture.create_from_image(_image)
	texture = _texture
	_splash()


## Starts drying out; the node frees itself once the last bubble is gone.
func stop() -> void:
	_stopped_at = minf(_stopped_at, _time)


func is_live() -> bool:
	return _time < _stopped_at


func _process(delta: float) -> void:
	if _image == null:
		return
	_render_accum += delta
	if _render_accum < RENDER_INTERVAL:
		return
	var step := _render_accum
	_render_accum = 0.0
	_time += step
	_step(step)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	if _is_cloud:
		_draw_cloud_ground()
	else:
		_draw_pool()
	_draw_gas()
	_draw_bubbles()
	_draw_pops()
	_draw_drops()
	_draw_specks()
	_texture.update(_image)
	if _is_cloud:
		if (
			_time > _stopped_at + CLOUD_FADE
			and _bubbles.is_empty()
			and _gas.is_empty()
			and _drops.is_empty()
			and _specks.is_empty()
		):
			queue_free()
	elif _time > _stopped_at + DRY + 1.0 and _bubbles.is_empty() and _gas.is_empty():
		queue_free()


## Width of the pool right now (px, half of it).
func _width() -> float:
	var grow := _out_cubic(_time / GROW)
	var dry := _smooth(_stopped_at, _stopped_at + DRY, _time)
	return BASE_WIDTH * size * grow * (1.0 - dry)


## First hit on the ground: gas, drops and a little camera nudge.
func _splash() -> void:
	if _is_cloud:
		_cloud_splash()
		return
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", 0.25, 0.06)
	for i in 10:
		_drops.append({
			"x": _ground.x + _rng.randf_range(-10.0, 10.0),
			"y": _ground.y - 4.0,
			"vx": _rng.randf_range(-180.0, 180.0),
			"vy": -_rng.randf_range(80.0, 260.0),
			"life": 1.2,
			"big": _rng.randf() < 0.4,
		})
	for i in 5:
		var angle := -PI * 0.5 + _rng.randf_range(-1.3, 1.3)
		var speed := _rng.randf_range(30.0, 80.0)
		_add_gas(
			_ground.x + _rng.randf_range(-6.0, 6.0) * size,
			_ground.y - 14.0,
			cos(angle) * speed,
			sin(angle) * speed - 20.0,
			_rng.randf_range(2.0, 3.5),
			_rng.randf_range(4.0, 7.0),
			_rng.randf_range(2.4, 3.0),
			true)


## Recipe `cloud` impact: the flask breaks into gas, drops and a wider stain.
func _cloud_splash() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", 0.35, 0.08)
	for i in 14:
		_drops.append({
			"x": _ground.x + _rng.randf_range(-10.0, 10.0),
			"y": _ground.y - 4.0,
			"vx": _rng.randf_range(-200.0, 200.0),
			"vy": -_rng.randf_range(100.0, 360.0),
			"life": 1.2,
			"big": _rng.randf() < 0.4,
		})
	for i in 26:
		var angle := -PI * 0.5 + _rng.randf_range(-1.4, 1.4)
		var speed := _rng.randf_range(60.0, 220.0)
		_add_gas(
			_ground.x + _rng.randf_range(-10.0, 10.0) * size,
			_ground.y - 16.0,
			cos(angle) * speed * 1.3 * size,
			sin(angle) * speed * 0.9 - 30.0,
			_rng.randf_range(3.0, 5.0) * size,
			_rng.randf_range(9.0, 17.0) * size,
			minf(_rng.randf_range(1.4, 2.0), maxf(_stopped_at + CLOUD_FADE - _time, 0.25)),
			true)


func _add_gas(x: float, y: float, vx: float, vy: float, r0: float, r1: float, life: float, hug: bool) -> void:
	_gas.append({
		"x": x, "y": y, "vx": vx, "vy": vy,
		"r0": r0, "r1": r1,
		"t0": _time, "end": _time + life,
		"seed": _rng.randf() * 100.0,
		"hug": hug,
	})


func _step(delta: float) -> void:
	if _is_cloud:
		_step_cloud(delta)
		return
	var live := is_live()
	var width := _width()
	# Bubbles keep coming while the pool is alive, faster when it is big.
	if live and _time > 0.3 and _rng.randf() < (0.07 * size + 0.03) * 60.0 * delta:
		_bubbles.append({
			"x": _ground.x + _rng.randf_range(-0.8, 0.8) * width,
			"t0": _time,
			"life": _rng.randf_range(0.45, 1.0),
			"r": _rng.randf_range(1.5, 3.4),
		})
	if live and _time > 0.2 and _gas.size() < MAX_GAS and _rng.randf() < 0.04 * size * 60.0 * delta:
		_add_gas(
			_ground.x + _rng.randf_range(-0.8, 0.8) * width,
			_ground.y - 4.0,
			_rng.randf_range(-9.0, 9.0),
			-_rng.randf_range(16.0, 30.0),
			_rng.randf_range(1.5, 2.5),
			_rng.randf_range(3.5, 5.5),
			_rng.randf_range(1.4, 2.0),
			false)
	if live and _rng.randf() < 0.05 * 60.0 * delta:
		_add_speck(
			_ground.x + _rng.randf_range(-0.8, 0.8) * width,
			_ground.y - _rng.randf_range(10.0, 40.0))
	for i in range(_bubbles.size() - 1, -1, -1):
		var bubble: Dictionary = _bubbles[i]
		if _time - float(bubble["t0"]) < float(bubble["life"]):
			continue
		_bubbles.remove_at(i)
		if absf(float(bubble["x"]) - _ground.x) > _width():
			continue
		_pop(bubble)
	for i in range(_pops.size() - 1, -1, -1):
		if _time - float(_pops[i]["t"]) > 0.1:
			_pops.remove_at(i)
	for i in range(_gas.size() - 1, -1, -1):
		if _time > float(_gas[i]["end"]):
			_gas.remove_at(i)
	for i in range(_drops.size() - 1, -1, -1):
		var drop: Dictionary = _drops[i]
		drop["life"] = float(drop["life"]) - delta
		drop["vy"] = float(drop["vy"]) + GRAVITY * 0.9 * delta
		drop["vx"] = float(drop["vx"]) - float(drop["vx"]) * 0.4 * delta
		drop["x"] = float(drop["x"]) + float(drop["vx"]) * delta
		drop["y"] = float(drop["y"]) + float(drop["vy"]) * delta
		if float(drop["life"]) <= 0.0 or float(drop["y"]) >= _ground.y:
			_drops.remove_at(i)
	for i in range(_specks.size() - 1, -1, -1):
		var speck: Dictionary = _specks[i]
		speck["life"] = float(speck["life"]) - delta
		speck["vy"] = float(speck["vy"]) - float(speck["vy"]) * 0.8 * delta
		speck["vx"] = float(speck["vx"]) - float(speck["vx"]) * 0.8 * delta
		speck["x"] = float(speck["x"]) + float(speck["vx"]) * delta
		speck["y"] = float(speck["y"]) + float(speck["vy"]) * delta
		if float(speck["life"]) <= 0.0:
			_specks.remove_at(i)


## Cloud emission and update: same particle pools as the pool, but spawned
## over a wide ground-hugging area instead of along a pool surface.
func _step_cloud(delta: float) -> void:
	var live := is_live()
	var spread := 62.0 * size
	if live and _rng.randf() < 0.20 * 60.0 * delta:
		_add_gas(
			_ground.x + _rng.randf_range(-0.8, 0.8) * spread,
			_ground.y - _rng.randf_range(10.0, 40.0),
			_rng.randf_range(-50.0, 50.0) * size,
			-_rng.randf_range(20.0, 90.0) * size,
			_rng.randf_range(3.0, 5.0) * size,
			_rng.randf_range(8.0, 16.0) * size,
			minf(_rng.randf_range(1.2, 2.0), maxf(_stopped_at + CLOUD_FADE - _time, 0.25)),
			true)
	if live and _rng.randf() < 0.12 * 60.0 * delta:
		_bubbles.append({
			"x": _ground.x + _rng.randf_range(-0.8, 0.8) * spread * 0.8,
			"y": _ground.y - _rng.randf_range(8.0, 40.0),
			"t0": _time,
			"life": _rng.randf_range(0.45, 1.0),
			"r": _rng.randf_range(1.5, 3.4),
		})
	if live and _rng.randf() < 0.05 * 60.0 * delta:
		_add_speck(
			_ground.x + _rng.randf_range(-0.8, 0.8) * spread,
			_ground.y - _rng.randf_range(20.0, 90.0))
	if live and _rng.randf() < 0.03 * 60.0 * delta:
		_drops.append({
			"x": _ground.x + _rng.randf_range(-0.8, 0.8) * spread,
			"y": _ground.y - _rng.randf_range(20.0, 60.0),
			"vx": _rng.randf_range(-30.0, 30.0),
			"vy": _rng.randf_range(10.0, 40.0),
			"life": 0.9,
			"big": false,
		})
	for i in range(_bubbles.size() - 1, -1, -1):
		var bubble: Dictionary = _bubbles[i]
		if _time - float(bubble["t0"]) < float(bubble["life"]):
			continue
		_bubbles.remove_at(i)
		if absf(float(bubble["x"]) - _ground.x) > spread:
			continue
		_pop(bubble)
	for i in range(_pops.size() - 1, -1, -1):
		if _time - float(_pops[i]["t"]) > 0.1:
			_pops.remove_at(i)
	for i in range(_gas.size() - 1, -1, -1):
		if _time > float(_gas[i]["end"]):
			_gas.remove_at(i)
	for i in range(_drops.size() - 1, -1, -1):
		var drop: Dictionary = _drops[i]
		drop["life"] = float(drop["life"]) - delta
		drop["vy"] = float(drop["vy"]) + GRAVITY * 0.9 * delta
		drop["vx"] = float(drop["vx"]) - float(drop["vx"]) * 0.4 * delta
		drop["x"] = float(drop["x"]) + float(drop["vx"]) * delta
		drop["y"] = float(drop["y"]) + float(drop["vy"]) * delta
		if float(drop["life"]) <= 0.0 or float(drop["y"]) >= _ground.y:
			_drops.remove_at(i)
	for i in range(_specks.size() - 1, -1, -1):
		var speck: Dictionary = _specks[i]
		speck["life"] = float(speck["life"]) - delta
		speck["vy"] = float(speck["vy"]) - float(speck["vy"]) * 0.8 * delta
		speck["vx"] = float(speck["vx"]) - float(speck["vx"]) * 0.8 * delta
		speck["x"] = float(speck["x"]) + float(speck["vx"]) * delta
		speck["y"] = float(speck["y"]) + float(speck["vy"]) * delta
		if float(speck["life"]) <= 0.0:
			_specks.remove_at(i)


func _pop(bubble: Dictionary) -> void:
	_pops.append({"x": float(bubble["x"]), "y": _ground.y - 3.0, "t": _time})
	var radius := float(bubble["r"])
	for i in 2 + roundi(radius):
		_drops.append({
			"x": float(bubble["x"]),
			"y": _ground.y - 2.0,
			"vx": _rng.randf_range(-90.0, 90.0),
			"vy": -_rng.randf_range(90.0, 200.0),
			"life": 0.9,
			"big": false,
		})
	_add_gas(
		float(bubble["x"]),
		_ground.y - 3.0,
		_rng.randf_range(-15.0, 15.0),
		-_rng.randf_range(30.0, 50.0),
		radius * 0.9,
		radius * 2.6,
		1.8,
		false)
	if _rng.randf() < 0.5:
		_add_speck(float(bubble["x"]), _ground.y - 4.0)


func _add_speck(x: float, y: float) -> void:
	_specks.append({
		"x": x, "y": y,
		"vx": _rng.randf_range(-8.0, 8.0),
		"vy": -_rng.randf_range(14.0, 30.0),
		"life": _rng.randf_range(0.7, 1.4),
		"max": 1.4,
		"size": _rng.randf_range(1.2, 2.2),
		"tone": 1 if _rng.randf() < 0.6 else 2,
	})


# ==============================================================================
# DRAWING
# ==============================================================================

## The pool itself: a drain-hole shape whose top edge shimmers.
func _draw_pool() -> void:
	var width := _width()
	if width < 1.0:
		return
	var cx := _ground.x
	var cy := _ground.y
	var dry := _smooth(_stopped_at, _stopped_at + DRY, _time)
	# Damp ground around the pool, dithered so it does not look like a shadow.
	var outer := width * 1.3
	var x := floorf(cx - outer)
	while x <= cx + outer:
		var d := absf(x - cx) / maxf(0.001, outer)
		if d > 1.0 and _hashf(roundi(x), 41) < 1.3 - d:
			_plot(x, cy, TONES[5], 1.0 - dry * 0.6)
		x += 1.0
	# Body: a flat surface with a rounded top edge.
	x = floorf(cx - width)
	while x <= ceilf(cx + width):
		var d := absf(x + 0.5 - cx) / maxf(0.001, width)
		if d > 1.0:
			x += 1.0
			continue
		var top := _surface(x, cx, cy, width)
		var y := top
		while y <= cy:
			var colour: Color = TONES[2] if y == top else (TONES[5] if y == cy else TONES[4])
			if d > 0.9:
				colour = TONES[4] if y == top else TONES[5]
			if y == top and d < 0.9:
				var n := _noise(x * 0.18 - _time * 1.6, 3) + _noise(x * 0.07 + _time * 0.9, 4) * 0.6
				if n > 0.8:
					colour = TONES[1]
				elif n > 0.2:
					colour = TONES[2]
				if n > 0.95 and _hashf(roundi(x), floori(_time * 6.0)) < 0.12:
					colour = Color.WHITE
			elif y == top + 1 and d < 0.85 and _noise(x * 0.12 + _time * 0.7, 5) > 0.3:
				colour = TONES[3]
			_plot(x, float(y), colour, 1.0)
			y += 1
		if d > 0.97:
			_plot(x, float(top - 1), OUTLINE, 1.0)
		x += 1.0


## Damp stain under the cloud burst: no pool body, only a dithered patch.
func _draw_cloud_ground() -> void:
	var k := _smooth(0.0, 0.5, _time) * (1.0 - _smooth(_stopped_at - 0.4, _stopped_at + 0.45, _time))
	var width := 52.0 * size
	var cx := _ground.x
	var cy := _ground.y
	var x := floorf(cx - width)
	while x <= cx + width:
		var d := absf(x - cx) / maxf(0.001, width)
		if _hashf(roundi(x), 43) * 0.6 + d < k * 1.1:
			_plot(x, cy, TONES[4] if d < 0.5 else TONES[5], 1.0)
			if _hashf(roundi(x), 44) < 0.5:
				_plot(x, cy + 1.0, TONES[6], k)
		x += 1.0


func _surface(x: float, cx: float, cy: float, width: float) -> int:
	var d := minf(1.0, absf(x + 0.5 - cx) / maxf(1.0, width))
	return roundi(cy) - roundi(sqrt(1.0 - d * d) * minf(4.0, 1.4 + width * 0.16))


func _draw_bubbles() -> void:
	for bubble in _bubbles:
		var k := (_time - float(bubble["t0"])) / maxf(0.001, float(bubble["life"]))
		var r := float(bubble["r"]) * (0.3 + 0.7 * _out_cubic(k * 1.3))
		var bx := float(bubble["x"])
		var sy: float = float(bubble["y"]) if _is_cloud and bubble.has("y") else _surface(bx, _ground.x, _ground.y, _width())
		var y := floorf(sy - r)
		while y <= float(sy):
			var x := floorf(bx - r - 1.0)
			while x <= ceilf(bx + r + 1.0):
				var dx := x + 0.5 - bx
				var dy := y + 0.5 - sy
				var dist := sqrt(dx * dx + dy * dy)
				if dist <= r + 0.5:
					if dist > r - 0.7:
						_plot(x, y, TONES[1] if (dx < 0.0 and dy < -r * 0.3) else TONES[3], 1.0)
					else:
						_blend(x, y, TONES[2], 0.3)
				x += 1.0
			y += 1.0
		_plot(bx - r * 0.4, sy - r * 0.6, Color.WHITE, 1.0)


func _draw_pops() -> void:
	for pop in _pops:
		var k := (_time - float(pop["t"])) / 0.1
		var at := Vector2(float(pop["x"]), float(pop["y"]))
		for dir: Vector2 in [Vector2(1, 0), Vector2.LEFT, Vector2(0.6, -0.7), Vector2(-0.6, -0.7), Vector2.UP]:
			_plot(at.x + dir.x * (2.0 + 3.0 * k), at.y + dir.y * (2.0 + 3.0 * k), TONES[1], 1.0 - k)


func _draw_gas() -> void:
	for i in _gas.size():
		var puff: Dictionary = _gas[i]
		var age := _time - float(puff["t0"])
		var e := 1.0 - exp(-age * 2.2)
		var x := float(puff["x"]) + (float(puff["vx"]) / 2.2) * e + _noise(_time * 0.7 + float(puff["seed"]), 1) * 6.0 * minf(1.0, age)
		var y := float(puff["y"]) + (float(puff["vy"]) / 2.2) * e + _noise(_time * 0.6 + float(puff["seed"]), 2) * 4.0 * minf(1.0, age)
		var r := float(puff["r0"]) + (float(puff["r1"]) - float(puff["r0"])) * _out_cubic(age / 1.4)
		if bool(puff["hug"]):
			y = minf(y, _ground.y - r * 0.7)
		var life := float(puff["end"]) - float(puff["t0"])
		var fade := _smooth(0.0, 0.15, age) * (1.0 - _smooth(life * 0.4, life, age))
		if fade < 0.02:
			continue
		var tone := TONES[4] if _hashf(i, 70) < 0.5 else TONES[3].lerp(TONES[4], 0.4)
		var colour := tone.lerp(TONES[6], clampf(age / maxf(0.001, life), 0.0, 1.0) * 0.85)
		var boost := 1.35 if _is_cloud else 1.0
		# Each puff keeps its own opacity so the gas reads layered instead of flat.
		var vary := 0.6 + 0.4 * fmod(float(puff["seed"]), 1.0)
		_alpha_disc(x, y, r * 1.08, colour, fade * 0.16 * vary * boost)
		_alpha_disc(x + r * 0.05, y + r * 0.08, r * 0.76, colour, fade * 0.22 * vary * boost)
		_alpha_disc(x - r * 0.22, y - r * 0.3, r * 0.48, colour.lerp(TONES[1], 0.22), fade * 0.13 * vary * boost)
		_alpha_disc(x + r * 0.3, y - r * 0.1, r * 0.34, colour, fade * 0.1 * (1.0 - 0.4 * fmod(float(puff["seed"]), 1.0)) * boost)


func _draw_drops() -> void:
	for drop in _drops:
		var fade := minf(1.0, float(drop["life"]) / 0.3)
		_plot(float(drop["x"]), float(drop["y"]), TONES[1], fade)
		if bool(drop["big"]):
			_plot(float(drop["x"]), float(drop["y"]) - 1.0, TONES[3], fade)


func _draw_specks() -> void:
	for speck in _specks:
		var k := float(speck["life"]) / maxf(0.001, float(speck["max"]))
		var twinkle := 0.7 + 0.3 * sin(_time * 4.0 + float(speck["x"]))
		_alpha_disc(float(speck["x"]), float(speck["y"]), float(speck["size"]), TONES[int(speck["tone"])], 0.45 * k * twinkle)
		_alpha_disc(float(speck["x"]), float(speck["y"]), float(speck["size"]) * 0.5, Color.WHITE, 0.5 * k * twinkle)


# ==============================================================================
# PIXEL CANVAS
# ==============================================================================

func _plot(world_x: float, world_y: float, colour: Color, alpha: float) -> void:
	if alpha >= 1.0:
		_set_cell(floori(world_x - _origin.x), floori(world_y - _origin.y), colour)
		return
	_blend_cell(floori(world_x - _origin.x), floori(world_y - _origin.y), colour, alpha)


func _blend(cell_x: float, cell_y: float, colour: Color, alpha: float) -> void:
	_blend_cell(floori(cell_x - _origin.x), floori(cell_y - _origin.y), colour, alpha)


func _set_cell(x: int, y: int, colour: Color) -> void:
	if x < 0 or y < 0 or x >= CANVAS_SIZE.x or y >= CANVAS_SIZE.y:
		return
	_image.set_pixel(x, y, colour)


func _alpha_disc(world_x: float, world_y: float, radius: float, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or radius <= 0.0:
		return
	var cx := world_x - _origin.x
	var cy := world_y - _origin.y
	var r2 := radius * radius
	var y := floorf(cy - radius)
	while y <= ceilf(cy + radius):
		var dy := y + 0.5 - cy
		var x := floorf(cx - radius)
		while x <= ceilf(cx + radius):
			var dx := x + 0.5 - cx
			if dx * dx + dy * dy <= r2:
				_blend_cell(int(x), int(y), colour, alpha)
			x += 1.0
		y += 1.0


func _blend_cell(x: int, y: int, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or x < 0 or y < 0 or x >= CANVAS_SIZE.x or y >= CANVAS_SIZE.y:
		return
	if alpha >= 1.0:
		_image.set_pixel(x, y, colour)
		return
	var dst := _image.get_pixel(x, y)
	var out_a := alpha + dst.a * (1.0 - alpha)
	if out_a <= 0.0:
		return
	var k := alpha / out_a
	_image.set_pixel(x, y, Color(
		colour.r * k + dst.r * (1.0 - k),
		colour.g * k + dst.g * (1.0 - k),
		colour.b * k + dst.b * (1.0 - k),
		out_a))


# ==============================================================================
# HELPERS
# ==============================================================================

func _hashf(n: int, k: int = 0) -> float:
	var v := (n + 1 + k * 7919) * 2654435761
	return float(absi(v) % 100000) / 100000.0


func _noise(x: float, seed: int) -> float:
	var i := floorf(x)
	var f := x - i
	var u := f * f * (3.0 - 2.0 * f)
	return lerpf(_hashf(int(i), seed) * 2.0 - 1.0, _hashf(int(i) + 1, seed) * 2.0 - 1.0, u)


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)


func _out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)
