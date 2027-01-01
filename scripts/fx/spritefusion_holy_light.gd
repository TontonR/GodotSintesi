class_name SpriteFusionHolyLight
extends Node2D
## Void-palette port of Sprite Fusion's `holy-light` (smite) VFX.
## Draws a telegraphed ground seal followed by a vertical pixel-art beam
## with an expanding ground impact ring and rising sparks.

const PX := 2.0
const BEAM_HALF_WIDTH := 18.0
const BEAM_HEIGHT := 260.0

var _telegraph: float = 0.7
var _strike_time: float = 0.45
var _timer: float = 0.0
var _struck := false
var _high_quality := true
var _ramp: Array[Color] = [
	Color("#f3d9ff"),
	Color("#b86bff"),
	Color("#6b21a8"),
	Color("#2e1065"),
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
	if not ramp.is_empty():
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
	var c_core: Color = _ramp[0]
	var c_mid: Color = _ramp[mini(1, _ramp.size() - 1)]
	var c_edge: Color = _ramp[mini(2, _ramp.size() - 1)]

	if not _struck:
		var t := clampf(_timer / _telegraph, 0.0, 1.0)
		var pulse := 0.45 + 0.45 * sin(_timer * 18.0)
		var w := lerpf(BEAM_HALF_WIDTH * 1.4, BEAM_HALF_WIDTH * 0.7, t)
		draw_rect(Rect2(-w, -3.0, w * 2.0, 4.0), Color(c_mid.r, c_mid.g, c_mid.b, 0.35 + 0.4 * pulse))
		draw_rect(Rect2(-2.0, -BEAM_HEIGHT, 4.0, BEAM_HEIGHT), Color(c_core.r, c_core.g, c_core.b, 0.15 + 0.2 * t))
		return

	if not _high_quality:
		return

	var st := clampf((_timer - _telegraph) / _strike_time, 0.0, 1.0)
	var fade := 1.0 - st
	var width_scale := (1.0 - st * 0.65)
	var half_w := BEAM_HALF_WIDTH * width_scale
	var core_w := maxf(4.0, half_w * 0.38)

	# Outer void halo
	draw_rect(Rect2(-half_w, -BEAM_HEIGHT, half_w * 2.0, BEAM_HEIGHT), Color(c_edge.r, c_edge.g, c_edge.b, 0.45 * fade))
	# Mid beam
	draw_rect(Rect2(-half_w * 0.68, -BEAM_HEIGHT, half_w * 1.36, BEAM_HEIGHT), Color(c_mid.r, c_mid.g, c_mid.b, 0.75 * fade))
	# Bright core
	draw_rect(Rect2(-core_w, -BEAM_HEIGHT, core_w * 2.0, BEAM_HEIGHT), Color(c_core.r, c_core.g, c_core.b, 0.95 * fade))

	# Expanding ground impact ring
	var ring_w := BEAM_HALF_WIDTH * (1.0 + st * 1.8)
	draw_rect(Rect2(-ring_w, -PX * 2.0, ring_w * 2.0, PX * 2.0), Color(c_core.r, c_core.g, c_core.b, 0.85 * fade))
	# Rising pixel sparks
	for i in 6:
		var sx := sin(float(i) * 2.1 + st * 4.0) * (BEAM_HALF_WIDTH * 0.9)
		var sy := -st * (60.0 + float(i) * 24.0)
		draw_rect(Rect2(sx - PX * 0.5, sy - PX * 0.5, PX, PX), Color(c_core.r, c_core.g, c_core.b, fade))
