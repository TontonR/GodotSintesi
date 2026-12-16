class_name SpriteFusionEnergy
extends Node2D
## Port of the free (MIT) `energy` recipes from Sprite Fusion (T-0161):
##   https://www.spritefusion.com/pixel-art-vfx/energy
## Only the `charge` the storm wizard needs:
##   * `charge`: the orb growing in its hand before a bolt (0.35 s).
## The horizontal `beam` left this port in T-0184; `orb` and the energy `bolt`
## are not ported here: the bolt node draws its own sphere and trail, and the
## orb belonged to the summoning kit the wizard lost.
## Palette: the recipe's `cyan` ramp, white to deep blue, never yellow.

const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.498, 0.953, 1.0)
const MID := Color(0.102, 0.722, 0.902)
const DEEP := Color(0.169, 0.435, 0.824)

var _age := 0.0
var _life := 0.35
var _size := 1.0


func _ready() -> void:
	z_index = 5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


# ---------------------------------------------------------------------------
# API
# ---------------------------------------------------------------------------

## Orb gathering in place for `seconds`, in the node's own pixels.
func play_charge(seconds: float = 0.35, size: float = 1.0) -> void:
	_life = maxf(seconds, 0.05)
	_size = size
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
