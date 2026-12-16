class_name PoisonBurst
extends Node2D
## Expanding poison bubble burst of the wizard's orb impact (T-0175): a quick
## pixel ring plus one-shot bubbles thrown outward, so both small and big orbs
## read as an explosion instead of a flat puff.

const DURATION := 0.5
const RING_TONE := Color(0.7, 1.0, 0.42, 1.0)
const INNER_TONE := Color(0.88, 1.0, 0.55, 1.0)
const GLOW_TONE := Color(0.45, 0.86, 0.28, 1.0)

var _age: float = 0.0
var _max_radius: float = 26.0
var _big := false


## Call after adding the node to the tree.
func play(world_position: Vector2, max_radius: float, big: bool = false) -> void:
	global_position = world_position
	_max_radius = maxf(max_radius, 8.0)
	_big = big
	z_index = 3
	_spawn_bubbles()


func _spawn_bubbles() -> void:
	var particles := CPUParticles2D.new()
	particles.name = "Bubbles"
	particles.texture = PoisonBubbleTexture.make()
	particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	particles.one_shot = true
	particles.explosiveness = 0.9
	particles.amount = 28 if _big else 16
	particles.lifetime = 0.6
	particles.local_coords = false
	particles.visibility_rect = Rect2(
		-_max_radius * 4.0, -_max_radius * 4.0, _max_radius * 8.0, _max_radius * 8.0
	)
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = _max_radius * 0.18
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, -16.0)
	particles.initial_velocity_min = _max_radius * 0.8
	particles.initial_velocity_max = _max_radius * 1.9
	particles.damping_min = _max_radius * 1.4
	particles.damping_max = _max_radius * 2.2
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.7 if _big else 1.3
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.65, 1.0])
	ramp.colors = PackedColorArray([
		Color(INNER_TONE, 0.0),
		INNER_TONE,
		RING_TONE,
		Color(GLOW_TONE, 0.0),
	])
	particles.color_ramp = ramp
	add_child(particles)
	particles.emitting = true


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= DURATION:
		queue_free()


func _draw() -> void:
	var t := clampf(_age / DURATION, 0.0, 1.0)
	var ease := 1.0 - pow(1.0 - t, 3.0)
	var radius := lerpf(6.0, _max_radius, ease)
	draw_circle(Vector2.ZERO, radius, Color(GLOW_TONE, 0.12 * (1.0 - t)))
	draw_arc(
		Vector2.ZERO,
		radius,
		0.0,
		TAU,
		32,
		Color(RING_TONE, (1.0 - t) * 0.95),
		3.0 if _big else 2.0
	)
	if t > 0.12:
		var k := clampf((t - 0.12) / 0.88, 0.0, 1.0)
		var inner := lerpf(3.0, _max_radius * 0.72, 1.0 - pow(1.0 - k, 3.0))
		draw_arc(
			Vector2.ZERO,
			inner,
			0.0,
			TAU,
			24,
			Color(INNER_TONE, (1.0 - k) * 0.75),
			1.5
		)
