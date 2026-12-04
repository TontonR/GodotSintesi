class_name SpriteFusionHeal
extends Node2D

# ==============================================================================
# HEAL (SPRITE FUSION RECIPE, WORLD SPACE)
# ==============================================================================
# Port of the free (MIT) `heal` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/heal
# The original recipe lives in assets/vfx/spritefusion/heal.ts. It is drawn in
# code, without textures, scenes or one node per glyph:
#   - a light puddle widens on the ground with specks crawling up from it,
#   - columns of light rise from the feet,
#   - three bands climb the body (the recipe sweeps the actor silhouette; here
#     the player is a rectangle of BODY_SIZE, since the effect only runs on it),
#   - pixel crosses with a dark outline rise, sway and glint white.
# `play()` expects the FEET point: the floor light opens there and the body
# bands climb BODY_HEIGHT px above it. The node frees itself when the last
# cross and particle are gone.

## Eight tones of the recipe (white to deep green).
const PALETTE: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.902, 1.0, 0.863),
	Color(0.675, 1.0, 0.573),
	Color(0.384, 0.886, 0.416),
	Color(0.188, 0.710, 0.357),
	Color(0.125, 0.502, 0.298),
	Color(0.090, 0.322, 0.216),
	Color(0.059, 0.192, 0.145),
]
const WHITE := PALETTE[0]
const OUTLINE := Color(0.102, 0.078, 0.133)
## Seconds the effect stays alive; the floor fades out from 1.9 to 2.7.
const LIFE := 2.8
const FADE_START := 1.9
const FADE_END := 2.7
## Half width and height of the body the light bands climb.
const BODY_HALF_WIDTH := 12.0
const BODY_HEIGHT := 54.0
## Crosses the recipe spawns and how long they live.
const GLYPH_COUNT := 18
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _time := 0.0
var _glyphs: Array[Dictionary] = []
var _particles: Array[Dictionary] = []
var _spawn_accum := 0.0
## Graphics quality (T-0101): low halves glyphs and particles, like `_burst`.
var _quality := 1.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 4
	_quality = GameSettings.get_instance().particle_scale()
	_rng.randomize()


## Starts the effect at `feet_position`. Call it after adding the node to the
## tree; the node frees itself when the effect is over.
func play(feet_position: Vector2) -> void:
	global_position = feet_position
	_time = 0.0
	_glyphs.clear()
	_particles.clear()
	var count := maxi(6, roundi(GLYPH_COUNT * _quality))
	for i in count:
		_glyphs.append({
			"x": _rng.randf_range(-46.0, 46.0),
			"y": -_rng.randf_range(4.0, 70.0),
			"vy": -_rng.randf_range(50.0, 90.0),
			"life": _rng.randf_range(1.0, 1.4),
			"max": 1.4,
			"size": 1 if _rng.randf() < 0.45 else 0,
			"seed": _rng.randf() * 1000.0,
			"delay": 0.06 + float(i) * 0.085 + _rng.randf_range(0.0, 0.05),
		})


func _process(delta: float) -> void:
	_time += delta
	_step_glyphs(delta)
	_step_particles(delta)
	_emit_particles(delta)
	queue_redraw()
	if _time > LIFE and _particles.is_empty():
		queue_free()


func _step_glyphs(delta: float) -> void:
	for i in range(_glyphs.size() - 1, -1, -1):
		var glyph: Dictionary = _glyphs[i]
		if float(glyph["delay"]) > 0.0:
			glyph["delay"] = float(glyph["delay"]) - delta
			continue
		glyph["life"] = float(glyph["life"]) - delta
		if float(glyph["life"]) <= 0.0:
			_glyphs.remove_at(i)
			continue
		glyph["y"] = float(glyph["y"]) + float(glyph["vy"]) * delta
		# Side-to-side drift once awake (recipe: sin(age * 4.5 + seed)).
		var age := float(glyph["max"]) - float(glyph["life"])
		glyph["x"] = float(glyph["x"]) + sin(age * 4.5 + float(glyph["seed"])) * 16.0 * delta


## The recipe spawns a spark with 45 % probability per 60 fps update while the
## effect is young; the accumulator keeps it frame-rate independent.
func _emit_particles(delta: float) -> void:
	if _time >= 2.0:
		return
	_spawn_accum += delta * 60.0 * 0.45 * _quality
	while _spawn_accum >= 1.0:
		_spawn_accum -= 1.0
		var life := _rng.randf_range(0.5, 0.95)
		_particles.append({
			"x": _rng.randf_range(-34.0, 34.0),
			"y": -_rng.randf_range(0.0, 76.0),
			"vx": _rng.randf_range(-8.0, 8.0),
			"vy": -_rng.randf_range(30.0, 80.0),
			"life": life,
			"max": life,
			"color": PALETTE[1] if _rng.randf() < 0.5 else PALETTE[2],
			"size": _rng.randf_range(1.6, 2.6) if _rng.randf() < 0.3 else _rng.randf_range(0.4, 0.9),
			"seed": _rng.randf() * 100.0,
		})


func _step_particles(delta: float) -> void:
	for i in range(_particles.size() - 1, -1, -1):
		var particle: Dictionary = _particles[i]
		particle["life"] = float(particle["life"]) - delta
		if float(particle["life"]) <= 0.0:
			_particles.remove_at(i)
			continue
		particle["vx"] = float(particle["vx"]) - float(particle["vx"]) * 1.6 * delta
		particle["vy"] = float(particle["vy"]) - float(particle["vy"]) * 1.6 * delta - 10.0 * delta
		particle["x"] = float(particle["x"]) + float(particle["vx"]) * delta
		particle["y"] = float(particle["y"]) + float(particle["vy"]) * delta


# ==============================================================================
# DRAWING
# ==============================================================================

func _draw() -> void:
	var fade := 1.0 - _smooth(FADE_START, FADE_END, _time)
	var k := _smooth(0.0, 0.2, _time) * fade
	if k <= 0.0:
		return
	_draw_glow(k)
	_draw_floor(k)
	_draw_rising_columns(k)
	_draw_sweep(k)
	_draw_glyphs()
	_draw_particles()


## Soft pixel halo on the ground (the recipe's light buffer, dithered). It is
## flattened on purpose: the light lies on the surface instead of spilling
## under the platform edge.
func _draw_glow(k: float) -> void:
	var rx := 26.0
	var ry := 7.0
	for y in range(0, int(ry) + 1):
		for x in range(-int(rx), int(rx) + 1):
			var d := Vector2(float(x) / rx, float(y) / ry).length()
			if d > 1.0:
				continue
			var strength := pow(1.0 - d, 2.0) * 0.18 * k
			_px(Vector2(float(x), float(y)), PALETTE[3], strength)


## Light puddle that widens on the ground, with eight specks crawling up.
func _draw_floor(k: float) -> void:
	var width := 19.5 * (1.0 - pow(1.0 - clampf(_time / 0.45, 0.0, 1.0), 3.0))
	var reach := ceili(width)
	for dx in range(-reach, reach + 1):
		var u := absf(float(dx)) / maxf(1.0, width)
		var alpha := k * sqrt(1.0 - minf(1.0, u)) * 1.04
		var color := PALETTE[1] if u < 0.3 else (PALETTE[2] if u < 0.65 else PALETTE[3])
		_px(Vector2(float(dx), 0.0), color, alpha)
		if u < 0.75:
			_px(Vector2(float(dx), -1.0), PALETTE[2] if u < 0.35 else PALETTE[3], alpha * 0.35)
	for i in 8:
		var phase := _frac(_time * (0.9 + _hash(i, 1) * 0.6) + _hash(i, 2))
		var x := (_hash(i, 3) - 0.5) * 2.0 * width
		var alpha := sin(phase * PI) * k
		_px(Vector2(x, -1.0 - phase * 22.0), WHITE if phase < 0.25 else PALETTE[1], alpha)
		_px(Vector2(x, -phase * 22.0), PALETTE[2], alpha * 0.6)


## Columns of light rising from the feet (the recipe's back layer).
func _draw_rising_columns(k: float) -> void:
	for i in 22:
		var phase := _frac(_time * (1.1 + _hash(i, 3) * 0.8) + _hash(i, 1))
		var x := (_hash(i, 2) - 0.5) * 34.0 * (1.0 - phase * 0.3)
		var y := -2.0 - phase * 74.0
		var alpha := sin(phase * PI) * k
		for d in 5:
			var color := PALETTE[1] if d == 0 else (PALETTE[2] if d < 3 else PALETTE[4])
			_px(Vector2(x, y + float(d)), color, alpha * (1.0 - float(d) / 6.0))


## Three bands sliding up the body. The recipe clips them to the actor
## silhouette; the player is the only target, so the body is this rectangle.
func _draw_sweep(k: float) -> void:
	var phases: Array[float] = [0.1, 0.65, 1.2]
	for phase in phases:
		var q: float = (_time - phase) / 0.4
		if q < 0.0 or q > 1.3:
			continue
		var band: float = -2.0 - q * (BODY_HEIGHT + 6.0)
		for j in range(-int(BODY_HEIGHT) - 1, 2):
			var d: float = float(j) - band
			if d < -1.0 or d >= 7.0:
				continue
			for i in range(-int(BODY_HALF_WIDTH) - 1, int(BODY_HALF_WIDTH) + 2):
				if _in_body(i, j):
					var color: Color = WHITE if d < 1.0 else (PALETTE[1] if d < 3.0 else PALETTE[2])
					var alpha: float = k * (0.9 if d < 1.0 else (0.55 if d < 3.0 else (1.0 - d / 8.0) * 0.45))
					_px(Vector2(float(i), float(j)), color, alpha)
				elif d < 1.5 and _touches_body(i, j):
					_px(Vector2(float(i), float(j)), PALETTE[1], k * 0.7)


## Half width of the body at row `y` (0 feet, -BODY_HEIGHT head): the approximate
## silhouette narrows towards the head so the light band never sticks out.
func _body_half(y: int) -> float:
	var t := clampf(float(-y) / BODY_HEIGHT, 0.0, 1.0)
	return lerpf(BODY_HALF_WIDTH, 6.0, t)


func _in_body(x: int, y: int) -> bool:
	return y >= -int(BODY_HEIGHT) and y <= 0 and absf(float(x)) <= _body_half(y)


func _touches_body(x: int, y: int) -> bool:
	return (
		_in_body(x + 1, y) or _in_body(x - 1, y)
		or _in_body(x, y + 1) or _in_body(x, y - 1)
	)


## Crosses with a dark outline, white glint and an age flicker.
func _draw_glyphs() -> void:
	for glyph in _glyphs:
		if float(glyph["delay"]) > 0.0:
			continue
		var age := float(glyph["max"]) - float(glyph["life"])
		var ratio := float(glyph["life"]) / float(glyph["max"])
		var glint := sin(age * 14.0 + float(glyph["seed"])) > 0.75
		var big := int(glyph["size"]) == 1
		var arm := 4 if big else 2
		if age < 0.05:
			arm -= 1
		elif age < 0.1:
			arm += 1
		_cross(Vector2(float(glyph["x"]), float(glyph["y"])), arm, 1 if big else 0, minf(1.0, ratio / 0.4), glint)


func _cross(at: Vector2, arm: int, thick: int, alpha: float, glint: bool) -> void:
	var px := roundi(at.x)
	var py := roundi(at.y)
	for dy in range(-arm - 1, arm + 2):
		for dx in range(-arm - 1, arm + 2):
			var inside := _cross_inside(dx, dy, arm, thick)
			var color: Color
			if inside:
				if thick == 0:
					color = PALETTE[1] if dy < 0 or dx < 0 else PALETTE[3]
				elif not _cross_inside(dx, dy - 1, arm, thick) or not _cross_inside(dx - 1, dy, arm, thick):
					color = PALETTE[1]
				elif not _cross_inside(dx, dy + 1, arm, thick) or not _cross_inside(dx + 1, dy, arm, thick):
					color = PALETTE[4]
				else:
					color = PALETTE[2]
				if glint and ((dx == 0 and dy == 0) or (thick > 0 and dx == -thick and dy == -arm)):
					color = WHITE
			elif (
				_cross_inside(dx - 1, dy, arm, thick) or _cross_inside(dx + 1, dy, arm, thick)
				or _cross_inside(dx, dy - 1, arm, thick) or _cross_inside(dx, dy + 1, arm, thick)
			):
				color = OUTLINE
			else:
				continue
			_px(Vector2(float(px + dx), float(py + dy)), color, alpha)


func _cross_inside(x: int, y: int, arm: int, thick: int) -> bool:
	return (
		(absi(x) <= thick and absi(y) <= arm)
		or (absi(y) <= thick and absi(x) <= arm)
	)


## Small star (or a dot when size < 1) that twinkles as it fades.
func _draw_particles() -> void:
	for particle in _particles:
		var ratio := float(particle["life"]) / float(particle["max"])
		var twinkle := 0.6 + 0.4 * sin(_time * (8.0 + fmod(float(particle["seed"]), 5.0)) + float(particle["seed"]))
		var at := Vector2(float(particle["x"]), float(particle["y"]))
		var color: Color = particle["color"]
		if float(particle["size"]) < 1.0:
			if twinkle * ratio > 0.25:
				_px(at, WHITE if twinkle > 0.8 else color, ratio)
			continue
		var arm := maxi(1, roundi(float(particle["size"]) * twinkle * minf(1.0, ratio * 3.0)))
		var tip := color.darkened(0.25)
		for d in range(1, arm + 1):
			var tone := tip if d == arm and arm > 1 else color
			_px(at + Vector2(float(d), 0.0), tone, ratio)
			_px(at + Vector2(-float(d), 0.0), tone, ratio)
			_px(at + Vector2(0.0, float(d)), tone, ratio)
			_px(at + Vector2(0.0, -float(d)), tone, ratio)
		_px(at, WHITE, ratio)


# ==============================================================================
# PIXEL HELPERS
# ==============================================================================

## One pixel, ordered-dithered by alpha so the effect keeps the palette crisp.
func _px(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var px := floori(at.x)
	var py := floori(at.y)
	if alpha < 1.0 and alpha <= _bayer(px, py):
		return
	draw_rect(Rect2(Vector2(float(px), float(py)), Vector2.ONE), color)


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0


func _smooth(edge0: float, edge1: float, value: float) -> float:
	var t := clampf((value - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _frac(value: float) -> float:
	return value - floorf(value)


## Stable pseudo-random per index (the recipe's hash), for the floor and columns.
func _hash(n: int, k: int = 0) -> float:
	var value := (n + 1 + k * 7919) * 2654435761
	return float((value & 0xFFFFFFFF) % 100000) / 100000.0
