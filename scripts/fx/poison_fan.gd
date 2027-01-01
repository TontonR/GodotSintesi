class_name PoisonFan
extends Node2D
## Forward fan of poison for Venom Bloom (T-0202, reworked in T-0209 to follow
## the Sprite Fusion `poison` recipe look, assets/vfx/spritefusion/poison.ts):
## rolling sickly-green gas puffs drawn like smoke, pixel bubbles with rings and
## pops, acid drops and glowing specks across the opening. There is no wedge or
## arc marker: only the gas wave shows where the poison goes. It renders into a
## small RGBA8 pixel canvas with the recipe's 8 acid tones and Bayer dithering.
## Call `play()` after adding the node to the tree.

const DURATION := 0.95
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
const WHITE := Color(1.0, 1.0, 1.0)
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const GRAVITY := 760.0
## The gas canvas is rebuilt at 30 fps instead of every rendered frame (T-0218).
const RENDER_INTERVAL := 1.0 / 30.0

var _age: float = 0.0
var _direction := Vector2.RIGHT
var _reach: float = 144.0
var _spread: float = 130.0
var _count: int = 11
var _rng := RandomNumberGenerator.new()
var _image: Image
var _texture: ImageTexture
var _canvas_origin := Vector2.ZERO
var _canvas_w := 0
var _canvas_h := 0
var _render_wait := 0.0
var _puffs: Array[Dictionary] = []
var _bubbles: Array[Dictionary] = []
var _pops: Array[Dictionary] = []
var _drops: Array[Dictionary] = []
var _specks: Array[Dictionary] = []


## `direction` is the forward vector, `reach` the fan radius in pixels and
## `spread_degrees` the full opening (130 = ±65°). `particle_count` is the
## number of bubbles; the gas, drops and specks scale with it.
func play(
	world_position: Vector2,
	direction: Vector2,
	reach: float,
	spread_degrees: float = 130.0,
	particle_count: int = 11
) -> void:
	global_position = world_position.round()
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_direction = direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	_reach = maxf(reach, 8.0)
	_spread = clampf(spread_degrees, 10.0, 170.0)
	_count = maxi(particle_count, 1)
	_age = 0.0
	_render_wait = 0.0
	_rng.randomize()
	_build_canvas()
	_spawn()
	_render()


func _process(delta: float) -> void:
	if _image == null:
		return
	_age += delta
	_step_loose(delta)
	_render_wait -= delta
	if _render_wait <= 0.0:
		_render_wait = RENDER_INTERVAL
		_render()
		queue_redraw()
	if _age >= DURATION:
		queue_free()


func _draw() -> void:
	if _texture != null:
		draw_texture(_texture, _canvas_origin)


# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------

func _build_canvas() -> void:
	var half := deg_to_rad(_spread * 0.5)
	var min_p := Vector2.ZERO
	var max_p := Vector2.ZERO
	for i in 19:
		var angle := -half + 2.0 * half * float(i) / 18.0
		var p := _direction.rotated(angle) * (_reach + 28.0)
		min_p = Vector2(minf(min_p.x, p.x), minf(min_p.y, p.y))
		max_p = Vector2(maxf(max_p.x, p.x), maxf(max_p.y, p.y))
	min_p -= Vector2(30.0, 30.0)
	max_p += Vector2(30.0, 30.0)
	_canvas_origin = Vector2(floorf(min_p.x), floorf(min_p.y))
	_canvas_w = maxi(1, ceili(max_p.x) - int(_canvas_origin.x))
	_canvas_h = maxi(1, ceili(max_p.y) - int(_canvas_origin.y))
	_image = Image.create(_canvas_w, _canvas_h, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_texture = ImageTexture.create_from_image(_image)


func _spawn() -> void:
	var half := deg_to_rad(_spread * 0.5)
	# Rolling gas body: stratified lanes so the whole opening fills like smoke.
	var gas_count := maxi(14, _count + 6)
	for i in gas_count:
		var lane := (float(i) + 0.5) / float(gas_count) * 2.0 - 1.0
		var jitter := _rng.randf_range(-half, half) * (0.35 / float(gas_count))
		_puffs.append({
			"angle": lane * half + jitter,
			"start": _reach * _rng.randf_range(0.05, 0.16),
			"travel": _reach * _rng.randf_range(0.55, 0.86),
			"r0": _rng.randf_range(4.0, 7.5),
			"r1": _rng.randf_range(10.0, 17.5),
			"delay": _rng.randf_range(0.0, 0.06),
			"life": _rng.randf_range(0.62, 0.88),
			"seed": _rng.randf_range(0.0, 100.0),
			"vary": _rng.randf_range(0.7, 1.0),
			"dark": _rng.randf() < 0.5,
		})
	# Pixel bubbles: recipe ring + white highlight, then a small pop.
	for i in _count:
		var lane := (float(i) + 0.5) / float(_count) * 2.0 - 1.0
		var jitter := _rng.randf_range(-half, half) * (0.35 / float(_count))
		_bubbles.append({
			"angle": lane * half + jitter,
			"start": _reach * _rng.randf_range(0.15, 0.4),
			"travel": _reach * _rng.randf_range(0.35, 0.55),
			"radius": _rng.randf_range(1.8, 3.8),
			"delay": _rng.randf_range(0.0, 0.18),
			"life": _rng.randf_range(0.35, 0.55),
		})
	# Acid drops thrown forward, curving down with gravity.
	var drop_count := maxi(16, _count + 7)
	for i in drop_count:
		var angle := _rng.randf_range(-half, half)
		var local_dir := _direction.rotated(angle)
		var start := local_dir * _reach * _rng.randf_range(0.04, 0.28)
		var velocity := local_dir * _reach * _rng.randf_range(1.4, 2.7)
		_drops.append({
			"x": start.x, "y": start.y,
			"vx": velocity.x, "vy": velocity.y,
			"life": _rng.randf_range(0.4, 0.75),
			"max": 0.75,
			"big": _rng.randf() < 0.4,
		})
	# Glowing specks drifting in the gas, like the recipe's Particles.
	var speck_count := maxi(14, _count + 5)
	for i in speck_count:
		var angle := _rng.randf_range(-half, half)
		var local_dir := _direction.rotated(angle)
		var start := local_dir * _reach * _rng.randf_range(0.04, 0.3)
		var velocity := local_dir * _reach * _rng.randf_range(0.45, 1.3)
		var life := _rng.randf_range(0.45, 0.85)
		_specks.append({
			"x": start.x, "y": start.y,
			"vx": velocity.x, "vy": velocity.y,
			"life": life, "max": life,
			"size": _rng.randf_range(1.3, 2.7),
			"tone": 2 if _rng.randf() < 0.6 else 1,
			"seed": _rng.randf_range(0.0, 100.0),
		})


# ---------------------------------------------------------------------------
# Simulation
# ---------------------------------------------------------------------------

func _step_loose(delta: float) -> void:
	for i in range(_bubbles.size() - 1, -1, -1):
		var bubble: Dictionary = _bubbles[i]
		var end := float(bubble["delay"]) + float(bubble["life"])
		if _age < end:
			continue
		var pos := _bubble_position(bubble)
		_pops.append({"x": pos.x, "y": pos.y, "t": _age})
		_bubbles.remove_at(i)
	for i in range(_pops.size() - 1, -1, -1):
		if _age - float(_pops[i]["t"]) > 0.12:
			_pops.remove_at(i)
	for i in range(_drops.size() - 1, -1, -1):
		var drop: Dictionary = _drops[i]
		drop["life"] = float(drop["life"]) - delta
		drop["vy"] = float(drop["vy"]) + GRAVITY * delta
		drop["vx"] = float(drop["vx"]) - float(drop["vx"]) * 0.5 * delta
		drop["vy"] = float(drop["vy"]) - float(drop["vy"]) * 0.15 * delta
		drop["x"] = float(drop["x"]) + float(drop["vx"]) * delta
		drop["y"] = float(drop["y"]) + float(drop["vy"]) * delta
		if float(drop["life"]) <= 0.0:
			_drops.remove_at(i)
	for i in range(_specks.size() - 1, -1, -1):
		var speck: Dictionary = _specks[i]
		speck["life"] = float(speck["life"]) - delta
		speck["vx"] = float(speck["vx"]) - float(speck["vx"]) * 0.8 * delta
		speck["vy"] = float(speck["vy"]) - float(speck["vy"]) * 0.8 * delta
		speck["x"] = float(speck["x"]) + float(speck["vx"]) * delta
		speck["y"] = float(speck["y"]) + float(speck["vy"]) * delta
		if float(speck["life"]) <= 0.0:
			_specks.remove_at(i)


func _bubble_position(bubble: Dictionary) -> Vector2:
	var k := clampf(
		(_age - float(bubble["delay"])) / maxf(float(bubble["life"]), 0.01),
		0.0, 1.0)
	var local_dir := _direction.rotated(float(bubble["angle"]))
	var dist := float(bubble["start"]) + float(bubble["travel"]) * _out_cubic(k)
	return local_dir * dist + Vector2(0.0, -8.0 * k)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _render() -> void:
	if _image == null:
		return
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_gas()
	_draw_drops()
	_draw_specks()
	_draw_bubbles()
	_draw_pops()
	_texture.update(_image)


func _draw_gas() -> void:
	for i in _puffs.size():
		var puff: Dictionary = _puffs[i]
		var age := _age - float(puff["delay"])
		if age <= 0.0:
			continue
		var life := float(puff["life"])
		if age >= life:
			continue
		var k := age / life
		var local_dir := _direction.rotated(float(puff["angle"]))
		var eased := 1.0 - pow(1.0 - k, 2.2)
		var dist := float(puff["start"]) + float(puff["travel"]) * eased
		var perp := Vector2(-local_dir.y, local_dir.x)
		var wobble := perp * _noise(_age * 2.2 + float(puff["seed"]), 1) * 5.0 * minf(1.0, age * 5.0)
		var pos := local_dir * dist + wobble + Vector2(0.0, -5.0 * k)
		var r := float(puff["r0"]) + (float(puff["r1"]) - float(puff["r0"])) * _out_cubic(age / 0.55)
		var fade := _smooth(0.0, 0.12, age) * (1.0 - _smooth(life * 0.55, life, age))
		if fade <= 0.02:
			continue
		var vary: float = float(puff["vary"])
		var base: Color = TONES[4] if bool(puff["dark"]) else TONES[3].lerp(TONES[4], 0.4)
		var colour := base.lerp(TONES[6], k * 0.85)
		# Three stacked discs like the recipe's smoke puffs, so the gas layers.
		_alpha_disc(pos.x, pos.y, r * 1.08, colour, fade * 0.34 * vary)
		_alpha_disc(pos.x + r * 0.05, pos.y + r * 0.08, r * 0.76, colour, fade * 0.46 * vary)
		_alpha_disc(pos.x - r * 0.22, pos.y - r * 0.3, r * 0.48,
			colour.lerp(TONES[1], 0.22), fade * 0.30 * vary * (1.0 - k * 0.6))


func _draw_drops() -> void:
	for drop in _drops:
		var fade := minf(1.0, float(drop["life"]) / 0.2)
		_dot(float(drop["x"]), float(drop["y"]), TONES[1], fade)
		if bool(drop["big"]):
			_dot(float(drop["x"]), float(drop["y"]) - 1.0, TONES[3], fade)


func _draw_specks() -> void:
	for speck in _specks:
		var k := float(speck["life"]) / maxf(float(speck["max"]), 0.01)
		var br := 0.7 + 0.3 * sin(_age * (2.0 + fmod(float(speck["seed"]), 3.0)) + float(speck["seed"]))
		var alpha := minf(1.0, (1.0 - k) * 5.0) * minf(1.0, k * 3.0) * br
		if alpha < 0.05:
			continue
		var size := float(speck["size"])
		var tone: Color = TONES[int(speck["tone"])]
		_alpha_disc(float(speck["x"]), float(speck["y"]), size, tone, 0.45 * alpha)
		_alpha_disc(float(speck["x"]), float(speck["y"]), size * 0.5, WHITE, 0.5 * alpha)


func _draw_bubbles() -> void:
	for bubble in _bubbles:
		if _age < float(bubble["delay"]):
			continue
		var pos := _bubble_position(bubble)
		var radius := float(bubble["radius"])
		_ring(pos.x, pos.y, radius, 1.2, TONES[2])
		_dot(pos.x - radius * 0.4, pos.y - radius * 0.45, WHITE, 1.0)


func _draw_pops() -> void:
	for pop in _pops:
		var k := clampf((_age - float(pop["t"])) / 0.12, 0.0, 1.0)
		var at := Vector2(float(pop["x"]), float(pop["y"]))
		for dir: Vector2 in [Vector2(1, 0), Vector2.LEFT, Vector2(0.6, -0.7), Vector2(-0.6, -0.7), Vector2.UP]:
			_dot(at.x + dir.x * (2.0 + 4.0 * k), at.y + dir.y * (2.0 + 4.0 * k), TONES[1], 1.0 - k)


# ---------------------------------------------------------------------------
# Pixel canvas
# ---------------------------------------------------------------------------

func _dot(world_x: float, world_y: float, colour: Color, alpha: float = 1.0) -> void:
	var px := floori(world_x - _canvas_origin.x)
	var py := floori(world_y - _canvas_origin.y)
	if alpha >= 1.0 or alpha > _bayer(px, py):
		_set_cell(px, py, colour)


func _ring(cx: float, cy: float, radius: float, thick: float, colour: Color) -> void:
	var outer := radius + thick * 0.5
	var inner := maxf(0.0, radius - thick * 0.5)
	var y := floorf(cy - outer)
	while y <= ceilf(cy + outer):
		var dy := y + 0.5 - cy
		var x := floorf(cx - outer)
		while x <= ceilf(cx + outer):
			var dx := x + 0.5 - cx
			var dist := sqrt(dx * dx + dy * dy)
			if dist <= outer and dist >= inner:
				_set_cell(floori(x - _canvas_origin.x), floori(y - _canvas_origin.y), colour)
			x += 1.0
		y += 1.0


func _alpha_disc(world_x: float, world_y: float, radius: float, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or radius <= 0.0:
		return
	var cx := world_x - _canvas_origin.x
	var cy := world_y - _canvas_origin.y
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


func _set_cell(x: int, y: int, colour: Color) -> void:
	if x < 0 or y < 0 or x >= _canvas_w or y >= _canvas_h:
		return
	_image.set_pixel(x, y, colour)


func _blend_cell(x: int, y: int, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or x < 0 or y < 0 or x >= _canvas_w or y >= _canvas_h:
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


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _bayer(x: int, y: int) -> float:
	var index := ((y & 3) << 2) | (x & 3)
	return (float(BAYER[index]) + 0.5) / 16.0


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
