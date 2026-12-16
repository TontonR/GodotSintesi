class_name PoisonOrb
extends Area2D
## Green orb of the poison wizard (T-0152, reworked in T-0174/T-0175): it flies
## in a gravity arc towards the spot where the player stood when it spawned and
## bursts into a small poison cloud. The orb itself never deals damage: touching
## its burst leaves 1 s of poison, so the throw is read and dodged.
##
## One in five orbs is big and brighter: it hits for double damage and its
## landing leaves a 6 s Sprite Fusion poison `cloud` that hurts whoever stands
## in it.
##
## Parry, guard or a player hit destroy it just like a landing, and the burst
## still opens (defence stops the orb, not the poison on the ground).
## Same contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`).
## No texture: the orb, its trail and its glow are drawn in code.

## Script of the cloud left on impact.
const CLOUD_SCRIPT := preload("res://scripts/collectables/poison_cloud.gd")

## Radius of the small burst left on impact (px).
@export var cloud_radius: float = 14.0
## Poison damage per second of that burst.
@export var cloud_dps: float = 4.0
## Seconds the small burst lasts.
@export var cloud_lifetime: float = 0.45
## Seconds of poison a touch of the small burst leaves on the player.
@export var cloud_poison_seconds: float = 1.0
## Seconds between contact checks of the small burst.
@export var cloud_tick_seconds: float = 0.1
## Seconds the orb flies before bursting on its own.
@export var lifetime: float = 3.5
## Horizontal flight speed (px/s): slow, so the arc can be read and dodged.
@export var speed: float = 140.0
## Downward acceleration of the arc (px/s²).
@export var arc_gravity: float = 420.0
## Radius of the orb hitbox (px); scaled up on big orbs.
@export var hit_radius: float = 4.0
## Distance above the floor at which the orb bursts instead of touching it.
@export var ground_clearance: float = 8.0
## Chance that a spawned orb is the big variant.
@export var big_chance: float = 0.2
## Visual and hitbox scale of the big orb.
@export var big_scale: float = 1.65
## Damage multiplier of the big variant.
@export var big_damage_multiplier: float = 2.0
## Radius of the big orb's poison cloud (px).
@export var big_cloud_radius: float = 72.0
## Seconds the big orb's poison cloud lasts.
@export var big_cloud_lifetime: float = 6.0
## Seconds between damage ticks of the big cloud.
@export var big_cloud_tick_seconds: float = 0.5
## Seconds of poison applied by each big cloud tick.
@export var big_cloud_poison_seconds: float = 1.0
## Sprite Fusion cloud visual size.
@export var big_cloud_visual_size: float = 1.4
## Points kept in the green trajectory line.
@export var trail_points: int = 14

## Gas tones of the orb, acid green from the core out.
const CORE := Color(0.94, 1.0, 0.74)
const BODY := Color(0.46, 0.88, 0.3)
const RIM := Color(0.22, 0.58, 0.15)
## Big orb: brighter green and white-hot core.
const BIG_CORE := Color(1.0, 1.0, 0.9)
const BIG_BODY := Color(0.62, 1.0, 0.42)
const BIG_RIM := Color(0.3, 0.8, 0.22)
const BIG_TRAIL := Color(0.72, 1.0, 0.55)
## Half width of the orb's rows, top to bottom (a 7 px circle).
const ROWS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _target: Vector2 = Vector2.ZERO
var _velocity: Vector2 = Vector2.ZERO
var _flight_time: float = 0.0
var _launched := false
var _spent := false
var _age: float = 0.0
var _big := false
var _trail_line: Line2D = null


## Called by the wizard right after instantiating it. Fields only: `_ready()`
## has not run yet when this is called, so nothing here may touch the tree.
func setup(dir: Vector2, projectile_speed: float, _projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = maxf(projectile_speed, 1.0)
	_shooter = shooter
	_target = global_position + direction * 220.0
	if is_inside_tree():
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player != null:
			_target = player.global_position


func _ready() -> void:
	_big = randf() < big_chance
	collision_layer = 8
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = hit_radius * (big_scale if _big else 1.0)
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	_build_trail()
	_build_trajectory_line()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	if not _launched:
		_launch()
	_age += delta
	_velocity.y += arc_gravity * delta
	global_position += _velocity * delta
	_update_trajectory_line()
	queue_redraw()
	if _age >= _flight_time or _age >= lifetime:
		if _age >= _flight_time:
			global_position = _target
		burst()


## Solves the initial velocity of a gravity arc from the spawn point to the
## remembered target. Horizontal speed sets the flight time.
func _launch() -> void:
	_launched = true
	# Keep the impact point above the floor so the orb always bursts before touching it.
	var surface := GroundProbe.cast_down(
		get_world_2d().direct_space_state,
		Vector2(_target.x, minf(global_position.y, _target.y) - 160.0),
		512.0
	)
	if not is_nan(surface):
		_target.y = minf(_target.y, surface - ground_clearance)
	var dx := _target.x - global_position.x
	var dy := _target.y - global_position.y
	_flight_time = clampf(absf(dx) / maxf(speed, 1.0), 0.2, maxf(lifetime - 0.05, 0.09))
	_velocity.x = dx / _flight_time
	_velocity.y = (dy - 0.5 * arc_gravity * _flight_time * _flight_time) / _flight_time


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	# The orb itself deals 0 damage; the call only lets guard and parry read it
	# through the normal hit path. The burst always opens.
	if body.has_method("take_damage_from"):
		body.call("take_damage_from", 0, global_position, 0.0, 0.0, 0.0, self)
	burst()


## Leaves the burst where the orb stopped and frees itself. Idempotent: the hit
## and the timeout can land on the same frame.
func burst() -> void:
	if _spent:
		return
	_spent = true
	var parent := get_parent()
	if parent != null:
		if _big:
			_spawn_big_cloud(parent)
		else:
			_spawn_small_burst(parent)
	var fx := _fx()
	if fx != null and fx.has_method("poison_burst"):
		var burst_radius := big_cloud_radius * 0.66 if _big else cloud_radius * 1.9
		fx.call("poison_burst", global_position, burst_radius, _big)
	_pop_gas()
	queue_free()


## Small orb: tiny, brief poison puff that only applies the status.
func _spawn_small_burst(parent: Node) -> void:
	var cloud := CLOUD_SCRIPT.new() as PoisonCloud
	if cloud == null:
		return
	cloud.setup(cloud_radius, cloud_dps, cloud_lifetime, cloud_poison_seconds, true)
	cloud.deals_damage = false
	cloud.tick_seconds = cloud_tick_seconds
	parent.add_child(cloud)
	cloud.global_position = global_position


## Big orb: a 6 s damaging poison cloud drawn with Sprite Fusion's `cloud`
## recipe and anchored to the floor under the burst.
func _spawn_big_cloud(parent: Node) -> void:
	var ground := _burst_ground()
	var cloud := CLOUD_SCRIPT.new() as PoisonCloud
	if cloud != null:
		cloud.setup(
			big_cloud_radius,
			cloud_dps * big_damage_multiplier,
			big_cloud_lifetime,
			big_cloud_poison_seconds,
			true
		)
		cloud.tick_seconds = big_cloud_tick_seconds
		cloud.draw_gas = false
		parent.add_child(cloud)
		cloud.global_position = ground + Vector2(0.0, -12.0)
	var fx := _fx()
	if fx != null and fx.has_method("poison_cloud"):
		fx.call("poison_cloud", ground, big_cloud_lifetime, big_cloud_visual_size)


## Floor point under the explosion, so the big cloud sits on the ground.
func _burst_ground() -> Vector2:
	var space := get_world_2d().direct_space_state
	var surface := GroundProbe.cast_down(space, global_position, 512.0)
	if not is_nan(surface):
		return Vector2(global_position.x, surface)
	return Vector2(global_position.x, global_position.y + 27.0)


## Kept for the existing callers: any destruction of the orb opens the burst.
func pop() -> void:
	burst()


## Player hits destroy the orb (melee, arrows and the bow).
func take_damage(_amount: float, _critical: bool = false) -> void:
	pop()


func is_destructible() -> bool:
	return true


func is_big_orb() -> bool:
	return _big


func _pop_gas() -> void:
	var fx := _fx()
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position, 0.0)


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx") if is_inside_tree() else null


func _body_tone() -> Color:
	return BIG_BODY if _big else BODY


func _rim_tone() -> Color:
	return BIG_RIM if _big else RIM


func _core_tone() -> Color:
	return BIG_CORE if _big else CORE


## Gas left behind while flying: a 2x2 white pixel with a green ramp, kept in
## world space so the trail stays behind the orb instead of following it.
func _build_trail() -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var trail := CPUParticles2D.new()
	trail.name = "Trail"
	trail.texture = ImageTexture.create_from_image(image)
	trail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trail.visibility_rect = Rect2(-180.0, -180.0, 360.0, 360.0)
	trail.z_index = -1
	trail.local_coords = false
	trail.amount = 14 if _big else 10
	trail.lifetime = 0.32 if _big else 0.28
	trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	trail.emission_sphere_radius = 3.0 if _big else 2.0
	trail.direction = Vector2.ZERO
	trail.spread = 180.0
	trail.gravity = Vector2.ZERO
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 8.0
	trail.scale_amount_min = 0.55 if _big else 0.4
	trail.scale_amount_max = 1.3 if _big else 0.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([_body_tone(), Color(_rim_tone(), 0.0)])
	trail.color_ramp = ramp
	add_child(trail)


## Simple green line following the parabola behind the orb.
func _build_trajectory_line() -> void:
	_trail_line = Line2D.new()
	_trail_line.name = "Trajectory"
	_trail_line.width = 3.0 if _big else 2.0
	_trail_line.default_color = Color(BIG_TRAIL, 0.7) if _big else Color(BODY, 0.55)
	_trail_line.z_index = -1
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([
		Color(_body_tone(), 0.0),
		Color(BIG_TRAIL if _big else BODY, 0.75),
	])
	_trail_line.gradient = gradient
	add_child(_trail_line)
	_trail_line.top_level = true
	_trail_line.global_position = Vector2.ZERO


func _update_trajectory_line() -> void:
	if _trail_line == null:
		return
	_trail_line.add_point(global_position)
	while _trail_line.get_point_count() > trail_points:
		_trail_line.remove_point(0)


func _draw() -> void:
	# Soft pulsing halo behind the pixel orb, so it glows against the hall.
	var pulse := 0.5 + 0.5 * sin(_age * 11.0)
	var s := big_scale if _big else 1.0
	var halo_alpha := (0.24 if _big else 0.14) + 0.07 * pulse
	draw_circle(Vector2.ZERO, (7.0 + pulse * 1.5) * s, Color(_body_tone(), halo_alpha))
	if _big:
		draw_circle(Vector2.ZERO, (4.0 + pulse) * s, Color(BIG_CORE, 0.18 + 0.12 * pulse))
	# Pixel circle: one rect per row, hot core and darker rim, no texture.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	for row in ROWS.size():
		var half: int = ROWS[row]
		var y := row - 3
		var tone := _body_tone() if row > 0 and row < ROWS.size() - 1 else _rim_tone()
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
	draw_rect(Rect2(-1, -2, 2, 2), _core_tone())
	draw_rect(Rect2(1, 0, 1, 1), _core_tone())
	# Two specks of gas left behind, so the flight reads even when it is slow.
	draw_rect(Rect2(-7, -1, 2, 1), _rim_tone())
	draw_rect(Rect2(5, 2, 2, 1), _rim_tone())
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
