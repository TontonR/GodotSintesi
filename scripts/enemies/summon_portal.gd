class_name summon_portal
extends Node2D
## Abyssal gateway a summoned knight steps out of: a near-black tear opens in
## the ground, a violet rim snaps outward and dark sparks lick up, then the
## whole thing seals and frees itself. Purely visual — no collision.

## Seconds the portal stays up before freeing itself.
@export var lifetime: float = 0.7
## Radius of the rim when fully open (px).
@export var radius: float = 26.0

## Near-black purple of the tear.
const ABYSS := Color(0.14, 0.03, 0.26)
## Violet rim of the gateway.
const RIM := Color(0.58, 0.22, 0.98)
## Colour the sparks are born with, cooling into the abyss.
const SPARK := Color(0.72, 0.42, 1.0)

var _disc: Polygon2D
var _ring: Line2D
var _sparks: CPUParticles2D


func _ready() -> void:
	_build()
	_play()


# ---------------------------------------------------------------------------
# Animation
# ---------------------------------------------------------------------------

func _play() -> void:
	Sfx.play("portal_open", randf_range(0.95, 1.05))
	_sparks.emitting = true

	# Rim: snaps open with a small overshoot, holds, then fades.
	_ring.scale = Vector2(0.3, 0.3)
	_ring.modulate.a = 0.0
	var rim := create_tween()
	var pop := rim.tween_property(_ring, "scale", Vector2.ONE, 0.22)
	pop.set_trans(Tween.TRANS_BACK)
	pop.set_ease(Tween.EASE_OUT)
	rim.tween_property(_ring, "modulate:a", 1.0, 0.08)
	rim.tween_property(_ring, "modulate:a", 0.0, 0.28).set_delay(0.18)

	# Tear: opens under the knight and seals again.
	_disc.modulate.a = 0.0
	var tear := create_tween()
	tear.tween_property(_disc, "modulate:a", 0.9, 0.1)
	tear.tween_property(_disc, "modulate:a", 0.0, 0.34).set_delay(0.24)

	# Sparks stop halfway, then the node frees itself once they have drifted.
	var sparks := create_tween()
	sparks.tween_interval(lifetime * 0.55)
	sparks.tween_callback(_stop_sparks)

	var out := create_tween()
	out.tween_interval(lifetime)
	out.tween_callback(queue_free)


func _stop_sparks() -> void:
	if _sparks:
		_sparks.emitting = false


# ---------------------------------------------------------------------------
# Construction
# ---------------------------------------------------------------------------

func _build() -> void:
	_disc = Polygon2D.new()
	_disc.polygon = _ellipse(radius * 0.9, radius * 0.34)
	_disc.color = ABYSS
	_disc.modulate.a = 0.0
	add_child(_disc)

	_ring = Line2D.new()
	_ring.points = _ellipse(radius, radius * 0.38)
	_ring.closed = true
	_ring.width = 3.0
	_ring.default_color = RIM
	_ring.modulate.a = 0.0
	add_child(_ring)

	_sparks = CPUParticles2D.new()
	_sparks.texture = _dot_texture()
	_sparks.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sparks.emitting = false
	_sparks.amount = 26
	_sparks.lifetime = 0.5
	_sparks.direction = Vector2.UP
	_sparks.spread = 70.0
	_sparks.gravity = Vector2(0.0, -90.0)
	_sparks.initial_velocity_min = 40.0
	_sparks.initial_velocity_max = 95.0
	_sparks.scale_amount_min = 0.8
	_sparks.scale_amount_max = 1.8
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([SPARK, ABYSS])
	_sparks.color_ramp = ramp
	add_child(_sparks)


## Same white pixel `fx` keeps for itself: a 2×2 square, nearest-filtered.
func _dot_texture() -> ImageTexture:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


func _ellipse(radius_x: float, radius_y: float, points: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out
