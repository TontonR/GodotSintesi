class_name PoisonFan
extends Node2D
## Wide forward fan of poison particles (T-0202, Venom Bloom): a soft acid
## wedge, an outer arc and `particle_count` bubble particles (Sprite Fusion
## `poison` recipe texture) that fly outward across the whole opening.
## Call `play()` after adding the node to the tree.

const DURATION := 0.5
const FADE_IN := 0.08
const FAN_FILL := Color(0.557, 0.918, 0.247, 0.10)
const FAN_EDGE := Color(0.812, 1.0, 0.388, 0.55)

var _age: float = 0.0
var _direction := Vector2.RIGHT
var _reach: float = 180.0
var _spread: float = 130.0
var _particles: Array[Dictionary] = []
var _texture: ImageTexture
var _rng := RandomNumberGenerator.new()


## `direction` is the forward vector, `reach` the fan radius in pixels and
## `spread_degrees` the full opening (130 = ±65°).
func play(
	world_position: Vector2,
	direction: Vector2,
	reach: float,
	spread_degrees: float = 130.0,
	particle_count: int = 11
) -> void:
	global_position = world_position
	z_index = 4
	_direction = direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	_reach = maxf(reach, 8.0)
	_spread = clampf(spread_degrees, 10.0, 170.0)
	_texture = PoisonBubbleTexture.make()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	var half := deg_to_rad(_spread * 0.5)
	var count := maxi(particle_count, 1)
	_particles.clear()
	for i in count:
		# Even lanes across the fan so the whole opening reads, plus a small jitter.
		var lane := (float(i) + 0.5) / float(count) * 2.0 - 1.0
		var jitter := _rng.randf_range(-half, half) * (0.35 / float(count))
		_particles.append({
			"angle": lane * half + jitter,
			"distance": _reach * _rng.randf_range(0.72, 1.0),
			"delay": _rng.randf_range(0.0, 0.05),
			"duration": _rng.randf_range(0.36, 0.5),
			"size": _rng.randf_range(1.0, 2.3),
		})
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= DURATION:
		queue_free()


func _draw() -> void:
	var half := deg_to_rad(_spread * 0.5)
	var base_angle := _direction.angle()
	var t := clampf(_age / DURATION, 0.0, 1.0)
	var fade := 1.0 - t
	# Soft wedge of gas across the whole opening.
	var points := PackedVector2Array([Vector2.ZERO])
	var segments := 16
	for i in range(segments + 1):
		var angle := base_angle - half + (2.0 * half) * float(i) / float(segments)
		points.append(Vector2(cos(angle), sin(angle)) * _reach)
	draw_colored_polygon(points, Color(FAN_FILL, FAN_FILL.a * fade))
	draw_arc(
		Vector2.ZERO,
		_reach,
		base_angle - half,
		base_angle + half,
		24,
		Color(FAN_EDGE, FAN_EDGE.a * fade * fade),
		2.0
	)
	for particle in _particles:
		var delay: float = float(particle.delay)
		var duration: float = float(particle.duration)
		var k := clampf((_age - delay) / maxf(duration, 0.01), 0.0, 1.0)
		if k <= 0.0:
			continue
		var travel := 1.0 - pow(1.0 - k, 2.2)
		var local_dir := _direction.rotated(float(particle.angle))
		var dist: float = float(particle.distance) * travel
		var pos := local_dir * dist
		var alpha := clampf(k / FADE_IN, 0.0, 1.0) * (1.0 - k)
		var size: float = float(particle.size) * (1.0 + travel * 1.2)
		draw_line(
			pos - local_dir * (10.0 + 14.0 * travel),
			pos,
			Color(FAN_EDGE, 0.55 * alpha),
			2.0
		)
		draw_texture_rect(
			_texture,
			Rect2(pos - Vector2(4.0, 4.0) * size, Vector2(8.0, 8.0) * size),
			false,
			Color(1.0, 1.0, 1.0, alpha)
		)
