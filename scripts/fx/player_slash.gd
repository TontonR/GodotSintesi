class_name PlayerSlash
extends Node2D

# ==============================================================================
# PLAYER SLASH (SPRITE FUSION RECIPE)
# ==============================================================================
# Port of the free (MIT) `slash` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/slash
# The recipe lives in assets/vfx/spritefusion/slash.ts. One node per swing,
# added as a child of the player so it follows him while the attack moves him.
#
# T-0143: the three attacks do not swing the same way, so there are three
# shapes instead of one arc reused everywhere:
#   * attack 1 rises: the crescent sweeps from the low front up over the head.
#   * attack 2 falls: the same arc, swept from the top down to the low front.
#   * attack 3 thrusts: no arc, a straight stab that shoots forward.
# Each shape keeps its own angles and its own time window inside the animation,
# matching the frame of the art where the blade is actually out. The arc is
# fitted to the attack hitbox (same centre, half width as radius), so it also
# covers what the hitbox really hits. Only the player uses it; enemy attacks
# keep their own tells.

## Shape of a swing: 1 rises, 2 falls, 3 thrusts.
const SHAPE_UP := 0
const SHAPE_DOWN := 1
const SHAPE_THRUST := 2

## When the blade is out, as shares of the animation's own duration. The three
## sheets are read frame by frame: attack 1 raises the blade up to its frame 2,
## attack 2 drops it to its frame 3 and attack 3 stabs on its frame 2.
const SWEEP_IN: Array[float] = [0.20, 0.30, 0.30]
const SWEEP_OUT: Array[float] = [0.55, 0.65, 0.62]
## Where the artist draws the smear of the swing, in the player's space (art
## x 36..55, y -24..+17 at the sprite's scale), fitted as a circle: a vertical
## crescent 34 px in front of the body with a radius of 21 px. Both swings use
## the same crescent; only the direction they are swept in changes.
const ARC_CENTER := Vector2(34.0, -3.5)
const ARC_RADIUS := 21.0
## Half of the crescent's angular span (rad): ~170 degrees, the smear's own.
const ARC_END := 1.48
## Thickness of the crescent (px), the smear's middle thickness plus a hair.
const ARC_WIDTH := 5.5
## Size of the whole effect over the art's own geometry (T-0155): at 1:1 the
## crescent and the stab read a hair small next to the bodies, so the radius,
## the thickness and the stab's reach grow this much.
const SIZE_SCALE := 1.15
## The stab of attack 3, in the player's space: the blade goes out at chest
## height (art: from the hilt at x 18 to the tip at x 50, y +4).
const THRUST_Y := 4.0
const THRUST_BASE := 16.0
const THRUST_TIP := 54.0
## Sparks at the tip and shavings along the arc when the sweep lands.
const SPARKS := 10
const SHAVINGS := 16
const SPARK_GRAVITY := 520.0
## Steel ramp of the recipe, white first (the index math counts from there).
const TONES: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.91, 0.945, 1.0),
	Color(0.722, 0.788, 0.91),
	Color(0.384, 0.784, 0.957),
	Color(0.227, 0.545, 0.847),
	Color(0.173, 0.345, 0.667),
	Color(0.129, 0.184, 0.42),
]
## Hot ramp of the sparks.
const SPARK_TONES: Array[Color] = [
	Color(1.0, 0.953, 0.651),
	Color(1.0, 0.886, 0.42),
	Color(1.0, 0.541, 0.165),
	Color(0.949, 0.337, 0.114),
]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]


class Slash:
	var radius := 18.0
	var squash := 1.0
	var tilt := 0.0
	var from_angle := 1.25
	var to_angle := -1.75
	var width := 6.0
	var delay := 0.0
	var hold := 0.06
	var trail := 0.24
	## Index of the first tone this crescent uses (the echo starts at 1).
	var tone_offset := 0


class Particle:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var life := 0.0
	var total := 1.0
	var color := Color.WHITE
	## Sparks are streaks that fall; shavings drift and shrink.
	var spark := true


## Which swing this node draws (`SHAPE_UP`, `SHAPE_DOWN`, `SHAPE_THRUST`).
var shape := SHAPE_UP
## Arc radius (px), the smear's own.
var radius := ARC_RADIUS
## Ellipse height over its width: 1, the crescent is circular.
var squash := 1.0
## 1 when facing right, -1 when facing left: mirrors the sweep.
var facing := 1
## Total length of the effect (s), the attack animation's real duration.
var duration := 0.36
## Where the crescent sits in the player's space (the node's own position).
var center := ARC_CENTER

var _time := 0.0
var _swept := false
var _main := Slash.new()
var _echo := Slash.new()
var _particles: Array[Particle] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Over the player sprite (the node is its last child) and over the terrain.
	z_index = 4


func _process(delta: float) -> void:
	_time += delta
	var sweep := duration * _sweep_in()
	var sweep_end := duration * _sweep_out()
	if not _swept and _time >= sweep_end:
		_swept = true
		_burst()
	_advance_particles(delta)
	queue_redraw()
	if _time > duration + 0.1 and _particles.is_empty():
		queue_free()


## Fits the effect to one attack. `centre` is the hitbox centre in the player's
## space, `half` half of the hitbox (px), `length` the animation's duration with
## the current attack speed (s) and `swing` which of the three shapes to draw.
func play(facing_right: bool, length: float, swing: int) -> void:
	shape = clampi(swing, SHAPE_UP, SHAPE_THRUST)
	facing = 1 if facing_right else -1
	center = Vector2(ARC_CENTER.x * facing, ARC_CENTER.y)
	position = center
	radius = ARC_RADIUS * SIZE_SCALE
	squash = 1.0
	duration = clampf(length, 0.16, 0.9)
	_time = 0.0
	_swept = false
	_rng.randomize()

	var sweep := duration * _sweep_in()
	var tail := duration * (1.0 - _sweep_out())
	_main.radius = radius
	_main.squash = squash
	# Rising sweeps from the low front up, falling the other way round.
	var low := ARC_END
	var high := -ARC_END
	_main.from_angle = _mirror(low if shape == SHAPE_UP else high)
	_main.to_angle = _mirror(high if shape == SHAPE_UP else low)
	_main.width = ARC_WIDTH * SIZE_SCALE
	_main.delay = 0.0
	_main.hold = tail * 0.28
	_main.trail = tail * 0.72
	_main.tone_offset = 0

	# Thin inner echo of the recipe: a fraction of the radius, a little shorter
	# and a hair later, so the arc reads as a blade and not as a single band.
	var span := absf(_main.to_angle - _main.from_angle)
	var grow := signf(_main.to_angle - _main.from_angle)
	_echo.radius = radius * (33.0 / 42.0)
	_echo.squash = squash
	_echo.from_angle = _main.from_angle + grow * span * 0.1
	_echo.to_angle = _main.to_angle - grow * span * 0.0417
	_echo.width = ARC_WIDTH * 0.55 * SIZE_SCALE
	_echo.delay = sweep * 0.05
	_echo.hold = _main.hold * 0.5
	_echo.trail = _main.trail * (5.0 / 6.0)
	_echo.tone_offset = 1


func _sweep_in() -> float:
	return SWEEP_IN[shape]


func _sweep_out() -> float:
	return SWEEP_OUT[shape]


# ==============================================================================
# DRAWING
# ==============================================================================

func _draw() -> void:
	if _time <= 0.0:
		return
	if shape == SHAPE_THRUST:
		_draw_thrust()
		_draw_particles()
		return
	var sweep := duration * (_sweep_out() - _sweep_in())
	var start := duration * _sweep_in()
	var u := _time - start
	if u >= 0.0:
		_draw_slash(_echo, sweep, u, start)
		_draw_slash(_main, sweep, u, start)
	_draw_glint()
	_draw_particles()


func _draw_slash(s: Slash, sweep: float, u: float, start: float) -> void:
	var v := u - s.delay
	if v < 0.0:
		return
	var span := s.to_angle - s.from_angle
	var head := _out_expo(v / sweep)
	var tail := _smooth(sweep + s.hold, sweep + s.hold + s.trail, v)
	var age := clampf(v / (sweep + s.hold + s.trail), 0.0, 1.0)
	if tail < 1.0:
		_crescent(s, s.from_angle + span * tail, span * (head - tail), s.width * (1.0 - tail * 0.55), age)
	# Thin line along the arc that has already swept, fading last.
	var thickness := 0.7 * (1.0 - clampf((v - sweep - s.hold) / (s.trail + 0.2), 0.0, 1.0))
	if tail > 0.02 and thickness > 0.0:
		var step := 0.6 / maxf(absf(span) * s.radius, 0.001)
		var k := 0.0
		while k <= tail:
			var arc := _on_arc(s, s.radius - 0.5, s.from_angle + span * k)
			_px_alpha(arc, TONES[TONES.size() - 2], thickness * (0.4 + 0.6 * k))
			k += step


func _crescent(s: Slash, tail_angle: float, length: float, width: float, age: float) -> void:
	if absf(length) < 0.02 or width < 0.3:
		return
	var direction := signf(length)
	var span := absf(length)
	var bounds := int(ceil(s.radius + 2.0))
	var count := TONES.size() - s.tone_offset
	var rot := s.tilt * facing
	var cos_rot := cos(rot)
	var sin_rot := sin(rot)
	for py in range(-bounds, bounds + 1):
		for px in range(-bounds, bounds + 1):
			var dx := px + 0.5
			var dy := py + 0.5
			var lx := dx * cos_rot + dy * sin_rot
			var ly := (-dx * sin_rot + dy * cos_rot) / s.squash
			var r := sqrt(lx * lx + ly * ly)
			if r > s.radius + 0.5 or r < s.radius - width - 1.0:
				continue
			var u := fposmod(direction * (atan2(ly, lx) - tail_angle), TAU)
			if u > span:
				continue
			var v := u / span
			var curve := sin(PI * pow(v, 2.2))
			if curve <= 0.0:
				continue
			var w := width * pow(curve, 0.6)
			if w < 0.35:
				continue
			var q := (s.radius - r) / w
			if q < 0.0 or q > 1.0:
				continue
			var fade := minf(1.0, v / 0.4)
			if fade < 1.0 and fade <= _bayer(px, py):
				continue
			var index := 0 if (q < 0.22 and age < 0.5) else roundi(q * (count - 1) * 0.75 + age * 2.4 - v * 0.8 + 0.4)
			_px(Vector2(px, py), TONES[clampi(index, 0, count - 1) + s.tone_offset])


## Straight stab of attack 3: a tapered streak that shoots forward from the
## body to the front of the hitbox, with a hot head and two speed lines.
func _draw_thrust() -> void:
	var sweep := duration * (_sweep_out() - _sweep_in())
	var u := _time - duration * _sweep_in()
	if u < 0.0:
		return
	var grow := _out_expo(u / sweep)
	var fade := 1.0 - clampf((u - sweep) / maxf(duration - duration * _sweep_out(), 0.0001), 0.0, 1.0)
	if fade <= 0.0:
		return
	# Reach: from the hilt to a little past the tip of the art.
	var base_x := THRUST_BASE
	var tip := lerpf(base_x, _thrust_end(), grow)
	# The node sits on the crescent's centre, so the stab (given in the player's
	# space, on the blade) has to be moved back by that offset.
	var shift := Vector2(-ARC_CENTER.x, -ARC_CENTER.y)
	var y := roundi(THRUST_Y + shift.y)
	var head := lerpf(base_x, tip, 0.78)
	# Blade: three px at the hilt tapering to one, white at the head.
	var x := floorf(base_x)
	while x <= tip:
		var t := inverse_lerp(base_x, tip, x)
		var half := 1 if t < 0.7 else 0
		for row in range(-half, half + 1):
			var tone: Color = TONES[0] if x >= head else TONES[clampi(1 + absi(row), 1, 3)]
			_px_alpha(Vector2((x + shift.x) * facing, y + row), tone, fade)
		x += 1.0
	# Speed lines above and below, straight and short: they sell the stab.
	for side: int in [-1, 1]:
		var line_y := y + side * 3
		var line_end := lerpf(base_x, tip, 0.72) - 2.0
		var lx := base_x + 3.0
		while lx <= line_end:
			_px_alpha(Vector2((lx + shift.x) * facing, line_y), TONES[2], 0.55 * fade)
			lx += 1.0


## Star right after the sweep, at the end of the arc (or of the stab).
func _draw_glint() -> void:
	var life := duration * 0.6
	var g := _time - duration * _sweep_out() - duration * 0.03
	if g <= 0.0 or g >= life:
		return
	var tip := _tip()
	var arm := roundi(radius * 0.22 * _out_back(minf(1.0, g / 0.05)) * (1.0 - g / life))
	_glint(tip.x, tip.y, arm, TONES[1], TONES[3])


func _draw_particles() -> void:
	for p in _particles:
		var speed := p.vel.length()
		var unit := p.vel / maxf(speed, 1.0)
		var length := clampf(1.0 + speed * 0.012, 1.0, 7.0) if p.spark else clampf(0.5 + speed * 0.02, 0.5, 8.0)
		var colour := p.color if p.spark else Color(p.color, 0.85 * (p.life / p.total))
		_line(p.pos - unit * length, p.pos, colour)


func _glint(x: float, y: float, arm: int, color: Color, tip: Color) -> void:
	if arm < 1:
		return
	var at := Vector2(x, y).round()
	for d in range(1, arm + 1):
		var tone := tip if d > arm * 0.6 else color
		_px(at + Vector2(d, 0), tone)
		_px(at + Vector2(-d, 0), tone)
		_px(at + Vector2(0, d), tone)
		_px(at + Vector2(0, -d), tone)
		_px(at, Color.WHITE)


# ==============================================================================
# BURST AND MATH
# ==============================================================================

## Sparks at the tip and shavings along the arc, thrown when the sweep lands.
func _burst() -> void:
	var tip := _tip()
	var direction := _tip_direction()
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", 0.6, 0.05)
	for i in SPARKS:
		var angle := direction.angle() + _rng.randf_range(-0.5, 0.5)
		var speed := radius * _rng.randf_range(9.0, 22.0)
		_add_particle(tip, Vector2(cos(angle), sin(angle)) * speed, _rng.randf_range(0.12, 0.35), true)
	if shape == SHAPE_THRUST:
		# A stab only throws a few shavings off its head.
		for i in 5:
			var at := tip + Vector2(_rng.randf_range(-6.0, 2.0) * facing, _rng.randf_range(-4.0, 4.0))
			_add_particle(at, Vector2(_rng.randf_range(20.0, 90.0) * facing, _rng.randf_range(-30.0, 30.0)), _rng.randf_range(0.2, 0.4), false)
		return
	for i in SHAVINGS:
		var arc_angle := _main.from_angle + (_main.to_angle - _main.from_angle) * _rng.randf_range(0.3, 1.0)
		var at := _on_arc(_main, radius, arc_angle)
		var outward := (at - position).normalized()
		if outward == Vector2.ZERO:
			outward = Vector2.RIGHT
		var speed := radius * _rng.randf_range(1.7, 5.5)
		_add_particle(at, outward * speed + Vector2.UP * 20.0, _rng.randf_range(0.25, 0.55), false)


func _add_particle(at: Vector2, velocity: Vector2, life: float, spark: bool) -> void:
	var particle := Particle.new()
	particle.pos = at
	particle.vel = velocity
	particle.life = life
	particle.total = life
	particle.spark = spark
	particle.color = SPARK_TONES[_rng.randi_range(0, SPARK_TONES.size() - 1)] if spark else TONES[2 + _rng.randi_range(0, 1)]
	_particles.append(particle)


func _advance_particles(delta: float) -> void:
	for i in range(_particles.size() - 1, -1, -1):
		var p := _particles[i]
		p.life -= delta
		if p.life <= 0.0:
			_particles.remove_at(i)
			continue
		if p.spark:
			p.vel.y += SPARK_GRAVITY * delta
			p.vel -= p.vel * 2.2 * delta
		else:
			p.vel -= p.vel * 0.6 * delta
		p.pos += p.vel * delta


## End of the swept arc (or head of the stab), where the sparks leave.
func _tip() -> Vector2:
	if shape == SHAPE_THRUST:
		return Vector2((_thrust_end() - ARC_CENTER.x) * facing, THRUST_Y - ARC_CENTER.y)
	return _on_arc(_main, radius - _main.width * 0.3, _main.to_angle)


func _tip_direction() -> Vector2:
	if shape == SHAPE_THRUST:
		return Vector2(facing, 0.0)
	var shift := signf(_main.to_angle - _main.from_angle) * 0.05
	var direction := (_on_arc(_main, radius, _main.to_angle + shift) - _tip()).normalized()
	return direction if direction != Vector2.ZERO else Vector2.RIGHT


## Point at `r` and `angle` on the (already mirrored) ellipse.
func _on_arc(s: Slash, r: float, angle: float) -> Vector2:
	var local := Vector2(cos(angle) * r, sin(angle) * r * s.squash)
	var rot := s.tilt * facing
	var c := cos(rot)
	var sn := sin(rot)
	return Vector2(local.x * c - local.y * sn, local.x * sn + local.y * c)


## Front of the stab, grown from the hilt so its base stays on the body.
func _thrust_end() -> float:
	return THRUST_BASE + (THRUST_TIP - THRUST_BASE) * SIZE_SCALE


func _mirror(angle: float) -> float:
	return PI - angle if facing < 0 else angle


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0


func _px(at: Vector2, colour: Color) -> void:
	draw_rect(Rect2(at.round(), Vector2.ONE), colour, true)


func _px_alpha(at: Vector2, colour: Color, alpha: float) -> void:
	colour.a = clampf(alpha, 0.0, 1.0)
	_px(at, colour)


## One-pixel Bresenham line, so streaks stay on the art grid.
func _line(from: Vector2, to: Vector2, colour: Color) -> void:
	var x0 := roundi(from.x)
	var y0 := roundi(from.y)
	var x1 := roundi(to.x)
	var y1 := roundi(to.y)
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var error := dx + dy
	for i in 4096:
		_px(Vector2(x0, y0), colour)
		if x0 == x1 and y0 == y1:
			return
		var e2 := 2 * error
		if e2 >= dy:
			error += dy
			x0 += sx
		if e2 <= dx:
			error += dx
			y0 += sy


func _smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / maxf(b - a, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _out_expo(t: float) -> float:
	if t >= 1.0:
		return 1.0
	return 1.0 - pow(2.0, -10.0 * clampf(t, 0.0, 1.0))


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u
