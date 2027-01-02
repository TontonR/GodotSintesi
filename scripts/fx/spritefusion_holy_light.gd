class_name SpriteFusionHolyLight
extends Node2D
## Void-palette port of Sprite Fusion's `holy-light` (smite) recipe (MIT).
##
## Two beats, both drawn on the game's 2 px pixel grid with the 4x4 Bayer
## dither the other recipes use:
##
##   * telegraph: a pulsing void seal on the floor (two ellipse rings, spokes,
##     closing outer ticks), rising motes and a faint dithered guide column, so
##     the smite spot reads as clearly as the ice sparkles or the storm rings.
##   * strike: a vertical pixel beam (white-hot core, dithered violet ramps,
##     irregular edges, scrolling streaks), an expanding ground ring with
##     radial spikes, a ground flash and rising sparks, then a fading scorch.
##
## The callback still runs exactly at `telegraph`; the node frees itself after
## `telegraph + strike_time`. With high quality off only the telegraph is
## drawn (damage and timing unchanged).

const PX := 2.0
## Half width of the beam at impact, world px (matches the 34 px hit radius).
const BEAM_HALF_WIDTH := 34.0
## Height of the drawn beam, world px (reaches above the camera frame).
const BEAM_HEIGHT := 320.0
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _telegraph: float = 0.7
var _strike_time: float = 0.45
var _timer: float = 0.0
var _struck := false
var _high_quality := true
var _ramp: Array[Color] = [
	Color("#f3e0ff"),
	Color("#c58cff"),
	Color("#8b45db"),
	Color("#4a1e8f"),
	Color("#241245"),
]
var _on_strike: Callable


func play(
	ground_pos: Vector2,
	telegraph: float,
	strike_time: float,
	ramp: Array[Color],
	on_strike: Callable,
	high_quality: bool = true
) -> void:
	global_position = ground_pos
	_telegraph = maxf(telegraph, 0.1)
	_strike_time = maxf(strike_time, 0.1)
	if ramp.size() >= 2:
		_ramp = ramp
	_on_strike = on_strike
	_high_quality = high_quality
	_timer = 0.0
	_struck = false
	z_index = 5
	queue_redraw()


func _process(delta: float) -> void:
	_timer += delta
	if not _struck and _timer >= _telegraph:
		_struck = true
		if _on_strike.is_valid():
			_on_strike.call()
	if _struck and _timer >= _telegraph + _strike_time:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if not _struck:
		_draw_telegraph(clampf(_timer / _telegraph, 0.0, 1.0))
		return
	if not _high_quality:
		return
	_draw_strike(clampf((_timer - _telegraph) / _strike_time, 0.0, 1.0))


# ------------------------------------------------------------------------------
# Telegraph
# ------------------------------------------------------------------------------

func _draw_telegraph(u: float) -> void:
	var pulse := 0.65 + 0.35 * sin(_timer * 18.0)
	var bright := _ramp[0]
	var mid := _ramp[mini(1, _ramp.size() - 1)]
	var edge := _ramp[mini(2, _ramp.size() - 1)]
	# Dithered guide column: dark violet edges + brighter core so it reads on the
	# bright sky as well as on dark floors (T-0217 audit).
	var deep_col := _ramp[_ramp.size() - 1]
	var half_cells := int(ceil(BEAM_HALF_WIDTH / PX * lerpf(1.05, 0.55, u)))
	var height_cells := int(BEAM_HEIGHT / PX)
	for cy in range(0, height_cells, 2):
		for cx in range(-half_cells - 2, half_cells + 3):
			var dx := absf(float(cx)) / float(maxi(half_cells, 1))
			var d := (1.0 - dx) * (0.42 + 0.46 * u)
			d *= 0.55 + 0.45 * _noise(_timer * 5.0 + float(cy) * 0.22, float(cx) * 3.0 + 1.0)
			if d <= _bayer(cx * 2, cy * 2) * 0.7:
				continue
			if dx > 0.92:
				draw_rect(Rect2(float(cx) * PX, -float(cy) * PX - PX, PX, PX), Color(deep_col, 0.34 + 0.3 * u))
			elif dx > 0.4:
				draw_rect(Rect2(float(cx) * PX, -float(cy) * PX - PX, PX, PX), Color(edge, 0.35 + 0.35 * u))
			else:
				draw_rect(Rect2(float(cx) * PX, -float(cy) * PX - PX, PX, PX), Color(mid.lerp(bright, 0.45), 0.3 + 0.35 * u))
			if absf(float(cx)) <= 1 and cy % 4 == 0:
				draw_rect(Rect2(float(cx) * PX, -float(cy) * PX - PX, PX, PX), Color(bright, 0.55 + 0.35 * u))
	# Floor seal: dark under-rings under bright ellipses, closing ticks, spokes.
	var r_outer := 46.0
	var r_inner := 26.0
	_ring(0.0, 0.0, r_outer + 2.0, r_outer * 0.32 + 2.0, 34, Color(deep_col, 0.55), 2.0)
	_ring(0.0, 0.0, r_outer, r_outer * 0.32, 34, Color(mid, 0.65 + 0.3 * u), 3.0)
	_ring(0.0, 0.0, r_inner, r_inner * 0.32, 24, Color(bright, 0.65 + 0.35 * pulse), 2.0)
	var rx := r_outer * lerpf(1.75, 1.0, u)
	_ring(0.0, 0.0, rx, rx * 0.32, 34, Color(bright, 0.35 + 0.4 * u), 2.0)
	for i in 12:
		var a := TAU * float(i) / 12.0 + _timer * 0.8
		var sx := cos(a)
		var sy := sin(a) * 0.32
		if i % 2 == 0:
			draw_line(Vector2(sx * r_inner * 1.12, sy * r_inner * 1.12), Vector2(sx * r_outer * 0.92, sy * r_outer * 0.92), Color(deep_col, 0.6), 4.0)
			draw_line(Vector2(sx * r_inner * 1.12, sy * r_inner * 1.12), Vector2(sx * r_outer * 0.92, sy * r_outer * 0.92), Color(bright, 0.65 + 0.3 * u), 2.0)
		else:
			var p := Vector2(sx * r_outer, sy * r_outer)
			draw_rect(Rect2(roundf(p.x / PX) * PX, roundf(p.y / PX) * PX, PX * 2.0, PX * 2.0), Color(deep_col, 0.65))
			draw_rect(Rect2(roundf(p.x / PX) * PX, roundf(p.y / PX) * PX, PX, PX), Color(bright, 0.7 + 0.3 * pulse))
	# Centre diamond growing with the warning.
	var dsize := (7.0 + 8.0 * u)
	var diamond := PackedVector2Array([
		Vector2(0.0, -dsize * 0.32), Vector2(dsize, 0.0),
		Vector2(0.0, dsize * 0.32), Vector2(-dsize, 0.0), Vector2(0.0, -dsize * 0.32),
	])
	draw_polyline(diamond, Color(deep_col, 0.7), 4.0)
	draw_polyline(diamond, Color(bright, 0.75 + 0.25 * pulse), 2.0)
	# Rising motes from the seal toward the beam.
	for i in 14:
		var phase := fmod(float(i) * 0.173 + _timer * 0.9, 1.0)
		var mx := sin(float(i) * 2.4 + _timer * 3.0) * r_outer * 0.75
		var my := -phase * 120.0
		var a2 := (1.0 - phase) * (0.55 + 0.4 * u)
		if a2 <= 0.08:
			continue
		var pxc := roundf(mx / PX) * PX
		var pyc := roundf(my / PX) * PX
		draw_rect(Rect2(pxc - PX, pyc - PX, PX * 3.0, PX * 3.0), Color(deep_col, a2 * 0.4))
		draw_rect(Rect2(pxc, pyc, PX, PX), Color(bright if i % 3 == 0 else mid, a2))


# ------------------------------------------------------------------------------
# Strike
# ------------------------------------------------------------------------------

func _draw_strike(st: float) -> void:
	var fade := 1.0 - st
	var out := 1.0 - pow(1.0 - st, 3.0)
	var bright := _ramp[0]
	var mid := _ramp[mini(1, _ramp.size() - 1)]
	var edge := _ramp[mini(2, _ramp.size() - 1)]
	var deep := _ramp[_ramp.size() - 1]
	# Ground flash first so the beam draws on top.
	var flash_rx := BEAM_HALF_WIDTH * (1.15 + 0.9 * out)
	var flash_ry := 14.0 * (1.0 + 0.45 * out)
	for i in 4:
		var k := float(i) / 4.0
		_ring(0.0, 0.0, flash_rx * (1.0 - k * 0.6), flash_ry * (1.0 - k * 0.6), 28, Color(mid if i % 2 == 0 else bright, 0.55 * fade * (1.0 - k * 0.5)), 2.0)
	# Expanding shock ring, flattened on the floor plane.
	var ring_rx := BEAM_HALF_WIDTH * (1.1 + 1.55 * out)
	var ring_ry := ring_rx * 0.3
	_ring(0.0, 0.0, ring_rx, ring_ry, 40, Color(bright, 0.85 * fade), 3.0)
	_ring(0.0, 0.0, ring_rx * 0.72, ring_ry * 0.72, 32, Color(edge, 0.55 * fade), 2.0)
	# Radial floor spikes.
	for i in 14:
		var a := TAU * float(i) / 14.0 + 0.31
		var sx := cos(a)
		var sy := sin(a) * 0.32
		var inner := ring_rx * 0.45
		var outer := ring_rx * (1.05 + 0.35 * _hash(float(i), 3.0))
		var steps := int(maxf((outer - inner) / PX, 1.0))
		for s in steps:
			var f := float(s) / float(steps)
			if f > fade * 1.25:
				continue
			var rr := lerpf(inner, outer, f)
			var px := roundf(rr * sx / PX) * PX
			var py := roundf(rr * sy / PX) * PX
			draw_rect(Rect2(px, py, PX, PX), Color(bright if f < 0.35 else mid, (1.0 - f) * fade))
	# Beam: layered columns of dithered pixels.
	var half_world := BEAM_HALF_WIDTH * (0.92 - 0.42 * st)
	var half_cells := maxi(int(ceil(half_world / PX)), 2)
	var height_cells := int(BEAM_HEIGHT / PX)
	var frame := int(st * 18.0)
	for cy in range(0, height_cells):
		var y := -float(cy) * PX - PX
		# The top 8 cells thin out so the beam dies into the sky.
		var top := 1.0 - clampf((float(cy) - float(height_cells - 8)) / 8.0, 0.0, 1.0)
		var streak := 0.7 + 0.3 * _noise(float(cy) * 0.33 - _timer * 34.0, 7.0)
		for cx in range(-half_cells - 3, half_cells + 4):
			var dx := float(cx) / float(half_cells)
			var adx := absf(dx)
			var profile := 0.0
			if adx <= 1.0:
				profile = 1.0 - adx * adx * 0.85
			else:
				profile = maxf(0.0, 0.45 - (adx - 1.0) * 0.3)
			var wobble := _noise(float(cy) * 0.12, float(cx) * 1.7 + 2.0) * 0.22
			var density := (profile + wobble * (1.0 - adx * 0.5)) * streak * top
			density += (_hash(float(cx * 131 + cy * 17 + frame * 97), 4.0) - 0.5) * 0.32
			if density <= 0.06:
				continue
			var threshold := _bayer(cx * 2, cy * 2)
			if density < threshold * 0.8:
				continue
			if adx > 1.0:
				# Soft aura outside the beam edge.
				draw_rect(Rect2(float(cx) * PX, y, PX, PX), Color(edge, 0.28 * fade * minf(1.0, density * 2.0)))
				continue
			var tone := clampf(density * (1.0 - adx * 0.35), 0.0, 1.0)
			var col := _ramp_at(tone)
			# Core: a white-hot strip flickering in the middle cells.
			if adx < 0.28 - 0.1 * st and density > 0.72:
				col = bright
			draw_rect(Rect2(float(cx) * PX, y, PX, PX), Color(col, fade))
	# Bright centre seam and impact pillar.
	draw_rect(Rect2(-PX, -BEAM_HEIGHT, PX * 2.0, BEAM_HEIGHT), Color(bright, 0.9 * fade * (0.75 + 0.25 * sin(_timer * 60.0))))
	# Ground scorch left behind during the tail of the strike.
	if st > 0.45:
		var k2 := clampf((st - 0.45) / 0.55, 0.0, 1.0)
		var scorch := Color(deep, 0.55 * (1.0 - k2))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, BEAM_HALF_WIDTH * 0.95, scorch)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Rising sparks thrown out by the impact.
	for i in 16:
		var life := fmod(st * 1.5 + float(i) * 0.137, 1.0)
		var ang := -PI * (0.15 + 0.7 * _hash(float(i), 11.0))
		var speed := 55.0 + 90.0 * _hash(float(i), 12.0)
		var sx2 := cos(ang) * speed * life * st
		var sy2 := sin(ang) * speed * life * st + 60.0 * life * life
		var col2 := bright if i % 3 == 0 else mid
		draw_rect(Rect2(roundf(sx2 / PX) * PX, roundf(sy2 / PX) * PX, PX, PX), Color(col2, (1.0 - life) * fade))


func _ramp_at(v: float) -> Color:
	var n := _ramp.size() - 1
	if n <= 0:
		return _ramp[0]
	var f := clampf(v, 0.0, 0.999) * float(n)
	var i := int(f)
	return _ramp[i].lerp(_ramp[mini(i + 1, n)], f - float(i))


func _ring(cx: float, cy: float, rx: float, ry: float, points: int, col: Color, width: float) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var line := PackedVector2Array()
	for i in points + 1:
		var a := TAU * float(i) / float(points)
		line.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	draw_polyline(line, col, width)


func _bayer(x: int, y: int) -> float:
	return float(BAYER[posmod(x, 4) + posmod(y, 4) * 4]) / 16.0


func _hash(x: float, k: float = 0.0) -> float:
	var v := (int(round(x)) + 1 + int(round(k)) * 7919) * 2654435761
	v = v & 0xFFFFFFFF
	return float(v % 100000) / 100000.0


func _noise(x: float, k: float) -> float:
	var i := floorf(x)
	var f := x - i
	var u := f * f * (3.0 - 2.0 * f)
	var a := _hash(i, k) * 2.0 - 1.0
	return a + (_hash(i + 1.0, k) * 2.0 - 1.0 - a) * u
