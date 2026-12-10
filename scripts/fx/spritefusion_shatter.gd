class_name SpriteFusionShatter
extends Node2D

# ==============================================================================
# SHATTER (SPRITE FUSION STYLE, WORLD SPACE)
# ==============================================================================
# An enemy with no blood breaks into many small pixels instead. Everything is
# drawn per pixel with ordered dithering; the pixels are tiny (1-2 px) and
# fly out with gravity, like a sprite cracking apart. `play()` expects the
# enemy center.

const GRAVITY := 520.0
const PIXELS := 48
const DUST_PUFFS := 10
const LIFE := 0.9
const FLASH_SECONDS := 0.06
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var shatter_color: Color = Color(0.85, 0.85, 0.85)

var _time := 0.0
var _quality := 1.0
var _rng := RandomNumberGenerator.new()
var _pixels: Array[Dictionary] = []
var _dust: Array[Dictionary] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 4
	_quality = GameSettings.get_instance().particle_scale()
	_rng.randomize()

func play(center: Vector2) -> void:
	global_position = center
	_time = 0.0
	_pixels.clear()
	_dust.clear()

	var base := shatter_color
	var tones: Array[Color] = [base.lightened(0.35), base, base.darkened(0.25), base.darkened(0.5)]
	for i in maxi(roundi(PIXELS * _quality), 12):
		var angle := _rng.randf_range(-PI, 0.0)
		var speed := _rng.randf_range(60.0, 220.0)
		_pixels.append({
			"pos": Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-6.0, 4.0)),
			"vel": Vector2.from_angle(angle) * speed,
			"size": float(_rng.randi_range(1, 2)),
			"tone": tones[_rng.randi_range(0, tones.size() - 1)],
			"life": _rng.randf_range(0.4, 0.85),
		})

	for i in maxi(roundi(DUST_PUFFS * _quality), 3):
		_dust.append({
			"pos": Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-4.0, 4.0)),
			"vel": Vector2(_rng.randf_range(-20.0, 20.0), _rng.randf_range(-30.0, -8.0)),
			"radius": _rng.randf_range(1.2, 2.6),
			"life": _rng.randf_range(0.3, 0.6),
			"max": 0.6,
			"tone": base.lightened(0.6),
		})

func _process(delta: float) -> void:
	_time += delta
	_step_pixels(delta)
	_step_dust(delta)
	queue_redraw()
	if _time >= LIFE:
		queue_free()

func _step_pixels(delta: float) -> void:
	for i in range(_pixels.size() - 1, -1, -1):
		var p: Dictionary = _pixels[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			_pixels.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		var pos: Vector2 = p["pos"]
		vel.y += GRAVITY * delta
		vel.x -= vel.x * 1.6 * delta
		pos += vel * delta
		p["vel"] = vel
		p["pos"] = pos

func _step_dust(delta: float) -> void:
	for i in range(_dust.size() - 1, -1, -1):
		var puff: Dictionary = _dust[i]
		puff["life"] = float(puff["life"]) - delta
		if float(puff["life"]) <= 0.0:
			_dust.remove_at(i)
			continue
		var vel: Vector2 = puff["vel"]
		var pos: Vector2 = puff["pos"]
		vel -= vel * 2.4 * delta
		puff["vel"] = vel
		puff["pos"] = pos + vel * delta
		puff["radius"] = float(puff["radius"]) + 4.0 * delta

func _draw() -> void:
	if _time < FLASH_SECONDS:
		_draw_flash()
	_draw_dust()
	_draw_pixels()

func _draw_flash() -> void:
	var alpha := 1.0 - _time / FLASH_SECONDS
	for y in range(-3, 4):
		for x in range(-3, 4):
			_px(Vector2(float(x), float(y)), Color.WHITE, alpha * 0.9)

func _draw_dust() -> void:
	for puff in _dust:
		var ratio := clampf(float(puff["life"]) / float(puff["max"]), 0.0, 1.0)
		var at: Vector2 = puff["pos"]
		var tone: Color = puff["tone"]
		_disc(at, float(puff["radius"]), tone, ratio * 0.7)

func _draw_pixels() -> void:
	for p in _pixels:
		var alpha := minf(1.0, float(p["life"]) * 4.0)
		var size := float(p["size"])
		var pos: Vector2 = p["pos"]
		var tone: Color = p["tone"]
		var origin := pos.floor()
		for y in range(int(size)):
			for x in range(int(size)):
				_px(origin + Vector2(float(x), float(y)), tone, alpha)

func _disc(center: Vector2, radius: float, color: Color, alpha: float) -> void:
	if radius <= 0.0 or alpha <= 0.0:
		return
	var reach := ceili(radius)
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var d := Vector2(float(x), float(y)).length() / maxf(radius, 0.5)
			if d > 1.0:
				continue
			_px(center + Vector2(float(x), float(y)), color, alpha * (1.0 - d * 0.7))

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
