class_name SpriteFusionMovement
extends Node2D
## Port of the free (MIT) `movement` recipe's `dash` kind from Sprite Fusion
## (T-0186): https://www.spritefusion.com/pixel-art-vfx/movement
##
## `play_dash(from_x, to_x, ground_y, seconds)` draws a 0.12 s beat, a fast
## slide eased with the recipe's 1.6 curve, afterimage ghosts of a 12x30 wave
## silhouette, friction lines, dust and smoke kicked at both ends, a skid mark
## and floor ellipse/ring, plus a soft blue motion glow. The actor movement and
## the damage are owned by the caller; this node only draws. Freed 1.2 s after
## the end of the slide, with the Lightning effects toggle gating the drawing.

## Recipe timings: beat before the slide and tail after the slide.
const D0 := 0.12
const TAIL := 1.2
## Recipe pixel size in world pixels (the buffer's PX).
const PX := 2.0
const GRAVITY := 1900.0
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
enum PartKind { SPARK, SMOKE, DUST }

## The recipe's white-to-violet DASH ramp, hot to cold.
const DASH: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.8, 0.964706, 1.0),
	Color(0.639216, 0.862745, 1.0),
	Color(0.368627, 0.690196, 1.0),
	Color(0.356863, 0.423529, 1.0),
	Color(0.466667, 0.227451, 0.894118),
	Color(0.298039, 0.145098, 0.670588),
]
const STONE := Color(0.290196, 0.247059, 0.411765)
const SKID := Color(0.133333, 0.101961, 0.2)
const SMOKE_RAMP: Array[Color] = [
	Color(0.482353, 0.435294, 0.447059),
	Color(0.364706, 0.337255, 0.376471),
	Color(0.262745, 0.239216, 0.282353),
	Color(0.168627, 0.14902, 0.188235),
	Color(0.101961, 0.090196, 0.117647),
]
const SPARK_HOT := Color(1.0, 0.952941, 0.65098)
const SPARK_YELLOW := Color(1.0, 0.886275, 0.419608)
const SPARK_ORANGE := Color(1.0, 0.541176, 0.164706)
const SPARK_TAIL := Color(0.94902, 0.337255, 0.113725)

var _rng := RandomNumberGenerator.new()
var _age := 0.0
var _time := 0.2
var _from_x := 0.0
var _to_x := 0.0
var _dir := 1.0
var _dist := 400.0
var _ground_y := 0.0
var _ghosts: Array[Dictionary] = []
var _lines: Array[Dictionary] = []
var _parts: Array[Dictionary] = []
var _last_x := NAN
var _started := false
var _stopped := false
var _skid_v := 0.0
var _line_timer := 0.0
var _dust_color := Color.WHITE


func _ready() -> void:
	z_index = 5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	_dust_color = STONE.darkened(0.08).lerp(Color(0.588235, 0.54902, 0.588235), 0.35)


## Called after adding the node to the tree: the actor slides from `from_x` to
## `to_x` over the floor at `ground_y`, waiting 0.12 s first.
func play_dash(from_x: float, to_x: float, ground_y: float, seconds: float = 0.2) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	# Drawing coordinates are world pixels whatever the parent transform is.
	top_level = true
	global_position = Vector2.ZERO
	_from_x = from_x
	_to_x = to_x
	_ground_y = ground_y
	_dist = absf(to_x - from_x)
	_dir = signf(to_x - from_x)
	if is_zero_approx(_dir):
		_dir = 1.0
	_time = maxf(seconds, 0.05)
	_age = 0.0
	_last_x = NAN
	_started = false
	_stopped = false
	_skid_v = 0.0
	_line_timer = 0.0
	_ghosts.clear()
	_lines.clear()
	_parts.clear()


func _process(delta: float) -> void:
	_age += delta
	var t := _age
	var d1 := D0 + _time
	if t >= D0 and t < d1:
		var x := _dash_x(t)
		if is_nan(_last_x) or (absf(x - _last_x) > 44.0 and t > D0 + 0.06):
			_last_x = x
			_capture_ghost(x)
		# Four friction lines per 30 fps tick, alive 0.2 s.
		_line_timer -= delta
		if _line_timer <= 0.0:
			_line_timer = 1.0 / 30.0
			for k in 4:
				_lines.append({
					"pos": Vector2(
						x - _dir * _rng.randf_range(4.0, 16.0) * PX,
						_ground_y - _rng.randf_range(2.0, 44.0) * PX
					),
					"len": _rng.randf_range(16.0, 56.0),
					"t": t,
				})
	if not _started and t >= D0:
		_started = true
		_kick(_from_x, 14, 1.6)
		for i in 8:
			_spawn_part(
				PartKind.SMOKE,
				Vector2(_from_x + _rng.randf_range(-6.0, 6.0), _ground_y - _rng.randf_range(2.0, 12.0)),
				Vector2(-_dir * _rng.randf_range(80.0, 260.0), -_rng.randf_range(10.0, 50.0)),
				_rng.randf_range(0.6, 1.1),
				_dust_color,
				_rng.randf_range(3.0, 6.0)
			)
	if not _stopped and t >= d1:
		_stopped = true
		_skid_v = 700.0
		_shake(0.25)
	if _stopped and _skid_v > 60.0:
		_skid_v = maxf(0.0, _skid_v - 4600.0 * delta)
		_spawn_part(
			PartKind.DUST,
			Vector2(_to_x + _dir * 8.0, _ground_y - 2.0),
			Vector2(_dir * _rng.randf_range(60.0, 260.0), -_rng.randf_range(20.0, 90.0)),
			_rng.randf_range(0.4, 0.8),
			_dust_color,
			_rng.randf_range(1.5, 3.0)
		)
		if _rng.randf() < 0.6:
			_spawn_part(
				PartKind.SPARK,
				Vector2(_to_x + _dir * 6.0, _ground_y - 1.0),
				Vector2(_dir * _rng.randf_range(200.0, 600.0), -_rng.randf_range(40.0, 200.0)),
				_rng.randf_range(0.1, 0.25),
				SPARK_HOT,
				1.0
			)
		if _rng.randf() < 0.4:
			_spawn_part(
				PartKind.SMOKE,
				Vector2(_to_x, _ground_y - 4.0),
				Vector2(_dir * _rng.randf_range(40.0, 140.0), -_rng.randf_range(10.0, 40.0)),
				_rng.randf_range(0.6, 1.0),
				_dust_color,
				_rng.randf_range(3.0, 5.0)
			)
	for i in range(_lines.size() - 1, -1, -1):
		if t - float(_lines[i]["t"]) > 0.2:
			_lines.remove_at(i)
	for i in range(_ghosts.size() - 1, -1, -1):
		if t - float(_ghosts[i]["t"]) > 0.4:
			_ghosts.remove_at(i)
	_step_particles(delta)
	queue_redraw()
	if t > d1 + TAIL and _parts.is_empty():
		queue_free()


func _dash_x(t: float) -> float:
	if t < D0:
		return _from_x
	if t >= D0 + _time:
		return _to_x
	return _from_x + _dir * _dist * (1.0 - pow(1.0 - (t - D0) / _time, 1.6))


# ---------------------------------------------------------------------------
# Spawning
# ---------------------------------------------------------------------------

func _kick(x: float, count: int, spread: float) -> void:
	for i in count:
		var sign_x := 1.0 if _rng.randf() < 0.5 else -1.0
		_spawn_part(
			PartKind.DUST,
			Vector2(x + _rng.randf_range(-3.0, 3.0), _ground_y - 1.0),
			Vector2(sign_x * _rng.randf_range(20.0, 110.0) * spread, -_rng.randf_range(5.0, 45.0)),
			_rng.randf_range(0.3, 0.65),
			_dust_color,
			_rng.randf_range(1.3, 2.8)
		)


## Fallback actor silhouette of the recipe: a 12x30 wave, bottom on the floor.
func _capture_ghost(x: float) -> void:
	var w := 12
	var h := 30
	var mask := PackedByteArray()
	mask.resize(w * h)
	for y in h:
		for xx in w:
			if absf(float(xx) + 0.5 - float(w) * 0.5) < 3.2 * sin(PI * (float(y) + 0.5) / float(h)):
				mask[y * w + xx] = 2
	_ghosts.append({
		"x0": floorf(x / PX - float(w) * 0.5) * PX,
		"y0": floorf(_ground_y / PX - float(h)) * PX,
		"w": w,
		"h": h,
		"mask": mask,
		"t": _age,
	})


func _spawn_part(kind: int, pos: Vector2, vel: Vector2, life: float, color: Color, size: float = 1.0) -> void:
	_parts.append({
		"kind": kind,
		"pos": pos,
		"vel": vel,
		"life": life,
		"max": life,
		"color": color,
		"size": size,
		"seed": _rng.randf() * 100.0,
	})


func _step_particles(delta: float) -> void:
	for i in range(_parts.size() - 1, -1, -1):
		var p: Dictionary = _parts[i]
		var life := float(p["life"]) - delta
		p["life"] = life
		if life <= 0.0:
			_parts.remove_at(i)
			continue
		var pos: Vector2 = p["pos"]
		var vel: Vector2 = p["vel"]
		match int(p["kind"]):
			PartKind.SPARK:
				vel.y += GRAVITY * 0.45 * delta
				vel -= vel * 2.2 * delta
				var ny := pos.y + vel.y * delta
				pos.x += vel.x * delta
				if vel.y > 0.0 and pos.y <= _ground_y and ny >= _ground_y:
					vel.y = -vel.y * 0.45
					vel.x *= 0.7
					pos.y = _ground_y - 0.5
				else:
					pos.y = ny
			PartKind.SMOKE:
				vel.y -= 32.0 * delta
				vel.x += sin(_age * 1.3 + float(p["seed"])) * 16.0 * delta
				vel -= vel * 1.6 * delta
				vel.y -= vel.y * 1.2 * delta
				pos += vel * delta
			PartKind.DUST:
				vel -= vel * 4.0 * delta
				vel.y -= 10.0 * delta
				pos += vel * delta
		p["pos"] = pos
		p["vel"] = vel


func _shake(strength: float) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", strength, 0.12)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	var t := _age
	var d1 := D0 + _time
	_draw_particles(true)
	_draw_skid(t, d1)
	_draw_ghosts(t)
	_draw_lines(t)
	_draw_start_flash(t)
	if t >= D0 and t < d1 + 0.1:
		var gx := _dash_x(t) if t < d1 else _to_x
		_glow(Vector2(gx, _ground_y - 20.0 * PX), 40.0 * PX, DASH[3], 0.35)
	_draw_particles(false)


func _draw_skid(t: float, d1: float) -> void:
	if t < d1:
		return
	var alpha := 0.8 * (1.0 - _smooth(0.6, 1.4, t - d1))
	if alpha <= 0.0:
		return
	var x0 := _to_x - _dir * 70.0
	var x1 := _to_x
	var from := floorf(minf(x0, x1) / PX) * PX
	var to := maxf(x0, x1)
	var x := from
	while x <= to:
		_dot(Vector2(x, _ground_y), SKID, alpha * minf(1.0, absf(x - x0) / (12.0 * PX)))
		x += PX


func _draw_ghosts(t: float) -> void:
	for gh in _ghosts:
		var k := (t - float(gh["t"])) / 0.4
		if k < 0.0 or k > 1.0:
			continue
		var idx := mini(DASH.size() - 3, 1 + int(floor(k * float(DASH.size() - 3))))
		var alpha := 1.0 if k < 0.45 else (1.0 - k) / 0.55
		var mask: PackedByteArray = gh["mask"]
		var w := int(gh["w"])
		var h := int(gh["h"])
		var x0 := float(gh["x0"])
		var y0 := float(gh["y0"])
		for y in h:
			for xx in w:
				var v := int(mask[y * w + xx])
				if v == 0:
					continue
				var ci := idx + 2 - v if v != 1 else idx + 2
				_dot(Vector2(x0 + float(xx) * PX, y0 + float(y) * PX), DASH[clampi(ci, 0, DASH.size() - 1)], alpha)


func _draw_lines(t: float) -> void:
	for line in _lines:
		var k := (t - float(line["t"])) / 0.2
		if k < 0.0 or k > 1.0:
			continue
		var base: Vector2 = line["pos"]
		var length := float(line["len"])
		var travel := length * (1.0 - k * 0.6)
		var d := 0.0
		while d <= travel:
			var col := DASH[3]
			if d < 3.0:
				col = DASH[0]
			elif d < length * 0.4:
				col = DASH[1]
			_dot(base - Vector2(_dir * d, 0.0), col, (1.0 - d / maxf(length, 1.0)) * (1.0 - k))
			d += PX


func _draw_start_flash(t: float) -> void:
	if t < D0 or t >= D0 + 0.08:
		return
	var k := (t - D0) / 0.08
	var at := Vector2(_from_x, _ground_y)
	_ellipse(at, 10.0 * (0.5 + k) * PX, 2.5 * PX, DASH[0], 1.0 - k)
	_ring(at, (6.0 + 18.0 * k) * PX, (2.0 + 3.0 * k) * PX, 1.5 * PX, DASH[2], 1.0 - k)


func _draw_particles(back: bool) -> void:
	for p in _parts:
		var kind := int(p["kind"])
		var behind := kind == PartKind.SMOKE or kind == PartKind.DUST
		if behind != back:
			continue
		var k := clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0)
		var pos: Vector2 = p["pos"]
		var col: Color = p["color"]
		var size := float(p["size"])
		match kind:
			PartKind.SMOKE:
				var smoke_age := 1.0 - k
				var r := size * PX * (0.65 + minf(1.0, smoke_age * 2.5) * 0.45 + smoke_age * 0.4)
				var a := minf(1.0, smoke_age * 12.0) * minf(1.0, k * 2.4) * 0.58
				var c2 := col.lerp(_ramp(SMOKE_RAMP, smoke_age), smoke_age)
				_soft_disc(pos, r, c2, a * 0.45)
				_soft_disc(pos + Vector2(r * 0.05, r * 0.06), r * 0.74, c2, a * 0.62)
				if smoke_age < 0.5:
					_soft_disc(pos - Vector2(r * 0.22, r * 0.3), r * 0.5, c2.lerp(Color.WHITE, 0.12), a * 0.4 * (1.0 - smoke_age * 2.0))
			PartKind.DUST:
				_soft_disc(pos, size * PX * (0.6 + (1.0 - k) * 0.9), col, pow(k, 1.3) * 0.7)
			PartKind.SPARK:
				var vel: Vector2 = p["vel"]
				var speed := vel.length()
				var dir := vel / speed if speed > 0.001 else Vector2.RIGHT
				var hot := SPARK_ORANGE
				if k > 0.6:
					hot = SPARK_HOT
				elif k > 0.3:
					hot = SPARK_YELLOW
				var length := minf(9.0, 1.0 + speed * 0.011) * PX
				var tail_col := hot if k > 0.5 else SPARK_TAIL
				draw_line(pos - dir * length, pos - dir * length * 0.45, tail_col, PX)
				draw_line(pos - dir * length * 0.45, pos, hot, PX)
				_glow(pos, 3.0 * PX, hot, 0.45 * k)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color, alpha: float) -> void:
	if rx <= 0.0 or ry <= 0.0 or alpha <= 0.0:
		return
	var x := floorf((center.x - rx) / PX) * PX
	var x1 := ceilf((center.x + rx) / PX) * PX
	while x <= x1:
		var y := floorf((center.y - ry) / PX) * PX
		var y1 := ceilf((center.y + ry) / PX) * PX
		while y <= y1:
			var dx := (x + PX * 0.5 - center.x) / rx
			var dy := (y + PX * 0.5 - center.y) / ry
			if dx * dx + dy * dy <= 1.0:
				_dot(Vector2(x, y), color, alpha)
			y += PX
		x += PX


func _ring(center: Vector2, rx: float, ry: float, thick: float, color: Color, alpha: float) -> void:
	if rx <= 0.0 or ry <= 0.0 or thick <= 0.0 or alpha <= 0.0:
		return
	var band := (thick * 0.5) / maxf(minf(rx, ry), 0.5)
	var x := floorf((center.x - rx - thick) / PX) * PX
	var x1 := ceilf((center.x + rx + thick) / PX) * PX
	while x <= x1:
		var y := floorf((center.y - ry - thick) / PX) * PX
		var y1 := ceilf((center.y + ry + thick) / PX) * PX
		while y <= y1:
			var dx := (x + PX * 0.5 - center.x) / rx
			var dy := (y + PX * 0.5 - center.y) / ry
			if absf(sqrt(dx * dx + dy * dy) - 1.0) <= band:
				_dot(Vector2(x, y), color, alpha)
			y += PX
		x += PX


func _dot(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var cell_x := floori(at.x / PX)
	var cell_y := floori(at.y / PX)
	if alpha < 1.0 and alpha <= (float(BAYER[((cell_y & 3) << 2) | (cell_x & 3)]) + 0.5) / 16.0:
		return
	draw_rect(Rect2(Vector2(float(cell_x) * PX, float(cell_y) * PX), Vector2(PX, PX)), color)


func _soft_disc(at: Vector2, radius: float, color: Color, alpha: float) -> void:
	if radius <= 0.5 or alpha <= 0.01:
		return
	draw_circle(at, radius, Color(color, clampf(alpha, 0.0, 1.0)), true, -1.0, false)


func _glow(at: Vector2, radius: float, color: Color, strength: float) -> void:
	if radius <= 1.0 or strength <= 0.01:
		return
	draw_circle(at, radius, Color(color, clampf(strength * 0.16, 0.0, 1.0)), true, -1.0, false)
	draw_circle(at, radius * 0.64, Color(color, clampf(strength * 0.2, 0.0, 1.0)), true, -1.0, false)
	draw_circle(at, radius * 0.34, Color(color, clampf(strength * 0.26, 0.0, 1.0)), true, -1.0, false)


func _ramp(stops: Array[Color], t: float) -> Color:
	var u := clampf(t, 0.0, 0.9999) * float(stops.size() - 1)
	var i := int(floor(u))
	return stops[i].lerp(stops[i + 1], u - float(i))


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)


## Drawing is gated by the Lightning effects toggle; damage stays in the boss.
func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("lightning_vfx_enabled"):
		return true
	return bool(fx.call("lightning_vfx_enabled"))
