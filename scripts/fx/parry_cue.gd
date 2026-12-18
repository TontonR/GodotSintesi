class_name ParryCue
extends Node2D

# ==============================================================================
# PARRY CUE (GUARD WINDOW + NORMAL BLOCK, WORLD SPACE)
# ==============================================================================
# Code-drawn pixel cue shared by the two moments around a parry:
#   * READY: a gold (or tinted ice-cyan for the no-honour warrior) arc in front
#     of the guard that closes and fades over the parry window, so the 0.2 s of
#     the player's window is readable. No text, shake or flash.
#   * BLOCK: a short muted steel arc and a few sparks for a normal block, with
#     no text, shake or flash, so the perfect parry stands apart.
# `fx.parry_ready()` and `fx.block()` create it; every pixel is drawn in code.

const READY_GLINT := 0.05
const BLOCK_LIFE := 0.15
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## 0 = guard window, 1 = normal block.
var _mode := 0
var _time := 0.0
var _duration := 0.2
var _angle := 0.0
var _color := Color.WHITE
var _enemy := false


func _ready() -> void:
	# Under the impact clash (z 5) and the blood sprays, over the body.
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Persistent guard-window cue. `aim` points from the guard to the attacker
## (the arc opens towards it) and `duration` is the real parry window.
func play_ready(
	world_position: Vector2,
	aim: float,
	tint: Color = Color.TRANSPARENT,
	duration: float = 0.2
) -> void:
	global_position = Vector2(roundf(world_position.x), roundf(world_position.y))
	_mode = 0
	_time = 0.0
	_duration = maxf(duration, 0.05)
	_angle = aim
	_enemy = tint.a > 0.0
	_color = tint if _enemy else Color(1.0, 0.88, 0.5)
	queue_redraw()


## Short muted cue for a normal block outside the perfect window.
func play_block(world_position: Vector2, aim: float, tint: Color = Color.TRANSPARENT) -> void:
	global_position = Vector2(roundf(world_position.x), roundf(world_position.y))
	_mode = 1
	_time = 0.0
	_duration = BLOCK_LIFE
	_angle = aim
	_enemy = tint.a > 0.0
	_color = tint if _enemy else Color(0.76, 0.82, 0.92)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= _duration:
		queue_free()


func _draw() -> void:
	if _mode == 0:
		_draw_ready()
	else:
		_draw_block()


## Guard window: the arc starts wide and bright (with a brief glint at its
## centre) and shrinks towards its centre as the window runs out.
func _draw_ready() -> void:
	var k := clampf(_time / _duration, 0.0, 1.0)
	var radius := 18.0 - 3.0 * k
	var half := lerpf(1.0, 0.18, k)
	var alpha := lerpf(0.95, 0.25, k)
	if _enemy:
		alpha *= 0.75
	var core := _color.lightened(0.65)
	_arc(radius + 1.5, half + 0.06, _color.darkened(0.25), alpha * 0.45, 1.5)
	_arc(radius, half, _color, alpha, 2.0)
	if k < 0.5:
		_arc(radius, half * 0.82, core, alpha * (1.0 - k * 2.0) * 0.9, 1.0)
	if _time < READY_GLINT:
		var g := 1.0 - _time / READY_GLINT
		var dir := Vector2(cos(_angle), sin(_angle))
		var front := dir * radius
		var side := Vector2(-dir.y, dir.x)
		_px(front, core, g)
		_px(front + dir * 2.0 * g, core, g * 0.8)
		_px(front - dir * 2.0 * g, core, g * 0.8)
		_px(front + side * 2.0 * g, _color, g * 0.7)
		_px(front - side * 2.0 * g, _color, g * 0.7)


## Normal block: a smaller, duller arc that expands, plus four short sparks.
func _draw_block() -> void:
	var k := clampf(_time / _duration, 0.0, 1.0)
	var radius := 13.0 + 8.0 * (1.0 - pow(1.0 - k, 3.0))
	var half := 0.55 + 0.25 * k
	var alpha := 1.0 - k
	var core := _color.lightened(0.7)
	_arc(radius + 1.0, half + 0.05, _color.darkened(0.25), alpha * 0.55, 1.5)
	_arc(radius, half, _color, alpha, 2.0)
	if k < 0.5:
		_arc(radius, half * 0.8, core, alpha * (1.0 - k * 2.0) * 0.8, 1.0)
	if k < 0.6:
		for i in 4:
			var a := _angle + (float(i) - 1.5) * 0.38
			var v := Vector2(cos(a), sin(a))
			var d := radius + 2.0 + float(i) * 2.5 * k
			_px(v * d, _color, alpha * 0.9)
			_px(v * (d + 2.0), core, alpha * 0.7)


func _arc(radius: float, half: float, color: Color, alpha: float, width: float) -> void:
	if alpha <= 0.0 or width <= 0.0:
		return
	var count := maxi(8, ceili(radius * half * 2.6))
	for j in count + 1:
		var u := float(j) / float(count) * 2.0 - 1.0
		var a := _angle + u * half
		var w := width * (1.0 - 0.55 * absf(u))
		var o := -w * 0.5
		while o <= w * 0.5 + 0.01:
			_px(
				Vector2(floorf(cos(a) * (radius + o)), floorf(sin(a) * (radius + o))),
				color,
				alpha
			)
			o += 0.5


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
