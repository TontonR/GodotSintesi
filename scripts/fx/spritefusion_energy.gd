class_name SpriteFusionEnergy
extends Node2D
## Port of the free (MIT) `energy` recipes from Sprite Fusion (T-0161):
##   https://www.spritefusion.com/pixel-art-vfx/energy
## Only the two the storm wizard needs:
##   * `charge`: the orb growing in its hand before a bolt (0.35 s);
##   * `beam`: the jagged horizontal ray of the telegraphed attack.
## `orb` and the energy `bolt` are not ported here: the bolt node draws its own
## sphere and trail, and the orb belonged to the summoning kit the wizard lost.
## Palette: the recipe's `cyan` ramp, white to deep blue, never yellow.

enum Mode { CHARGE, BEAM }

const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.498, 0.953, 1.0)
const MID := Color(0.102, 0.722, 0.902)
const DEEP := Color(0.169, 0.435, 0.824)
const NIGHT := Color(0.106, 0.149, 0.384)

var _mode: Mode = Mode.CHARGE
var _age := 0.0
var _life := 0.35
## Beam end in local coordinates (the node sits on the start).
var _end := Vector2.RIGHT
var _width := 6.0
var _size := 1.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = 5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()


# ---------------------------------------------------------------------------
# API
# ---------------------------------------------------------------------------

## Orb gathering in place for `seconds`, in the node's own pixels.
func play_charge(seconds: float = 0.35, size: float = 1.0) -> void:
	_mode = Mode.CHARGE
	_life = maxf(seconds, 0.05)
	_size = size
	_age = 0.0


## Energised ray from `from` to `to` (world px), alive `seconds`.
func play_beam(from: Vector2, to: Vector2, seconds: float = 0.3, width: float = 6.0) -> void:
	_mode = Mode.BEAM
	global_position = Vector2(roundf(from.x), roundf(from.y))
	_end = to - from
	_width = width
	_life = maxf(seconds, 0.05)
	_age = 0.0


# ---------------------------------------------------------------------------
# Frame
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= _life:
		queue_free()


func _draw() -> void:
	if _mode == Mode.BEAM:
		_draw_beam()
	else:
		_draw_charge()


# ---------------------------------------------------------------------------
# Charge
# ---------------------------------------------------------------------------

func _draw_charge() -> void:
	var k := clampf(_age / _life, 0.0, 1.0)
	var grow := k * k
	var pulse := 0.5 + 0.5 * sin(_age * 34.0)
	var radius := (1.2 + 5.5 * grow) * _size + pulse * (0.6 + 1.2 * grow) * _size
	# Halo, body and hot core of the gathering orb.
	_disc(radius + 1.6, Color(DEEP, 0.55))
	_disc(radius, MID)
	_disc(radius * 0.72, LIGHT)
	_disc(radius * 0.42, CORE)
	# Eight arcs licking outwards, longer as the orb fills.
	for i in 8:
		var angle := TAU * float(i) / 8.0 + _age * 1.5
		var inner := radius + 1.0
		var length := (2.0 + 6.0 * grow) * (0.5 + 0.5 * absf(sin(_age * 14.0 + i * 3.0)))
		_line(Vector2(cos(angle), sin(angle)) * inner, Vector2(cos(angle), sin(angle)) * (inner + length), LIGHT if i % 2 == 0 else MID)
	# Motes falling into the hand: a few pixels closing on the centre.
	for i in 5:
		var phase := fmod(_age * 2.2 + float(i) * 0.23, 1.0)
		var angle := TAU * (float(i) / 5.0 + _age * 0.4)
		var distance := (26.0 + float(i) * 5.0) * (1.0 - phase) * _size
		_px(Vector2(cos(angle), sin(angle)) * distance, Color(LIGHT, 0.35 + 0.65 * phase))


# ---------------------------------------------------------------------------
# Beam
# ---------------------------------------------------------------------------

## Jagged ray with a dark border, a cyan body and a white core, plus a hot
## anchor at each end. Built as polylines: three short lines per pixel column
## would be a thousand draw calls a frame.
func _draw_beam() -> void:
	if _end.length() < 1.0:
		return
	var fade := 1.0 - clampf((_age - _life * 0.65) / (_life * 0.35), 0.0, 1.0)
	var steps := maxi(8, int(_end.length() / 3.0))
	var points := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / float(steps)
		var at := _end * t
		var jag := sin(at.x * 0.18 + _age * 42.0) * 1.6 + sin(at.x * 0.05 - _age * 23.0) * 1.2
		points.append(Vector2(roundf(at.x), roundf(at.y + jag)))
	draw_polyline(points, Color(NIGHT, 0.45 * fade), _width * 2.6)
	draw_polyline(points, Color(DEEP, 0.95 * fade), _width * 1.15)
	draw_polyline(points, Color(MID, fade), _width * 0.62)
	draw_polyline(points, Color(CORE, fade), maxf(1.0, _width * 0.22))
	# Hot anchors: both ends burn while the ray is on.
	for tip in [Vector2.ZERO, _end]:
		_disc_at(tip, 4.2, Color(DEEP, 0.8 * fade))
		_disc_at(tip, 2.6, Color(LIGHT, fade))
		_disc_at(tip, 1.4, Color(CORE, fade))


# ---------------------------------------------------------------------------
# Pixel helpers
# ---------------------------------------------------------------------------

func _line(from: Vector2, to: Vector2, color: Color) -> void:
	draw_line(from.round(), to.round(), color, 1.0, false)


func _px(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.round(), Vector2.ONE), color)


func _disc(radius: float, color: Color) -> void:
	if radius <= 0.5:
		_px(Vector2.ZERO, color)
		return
	draw_circle(Vector2.ZERO, radius, color, true, -1.0, false)


func _disc_at(at: Vector2, radius: float, color: Color) -> void:
	if radius <= 0.5:
		_px(at, color)
		return
	draw_circle(at, radius, color, true, -1.0, false)
