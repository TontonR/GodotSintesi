class_name FrostOrb
extends Area2D
## Slow blue frost orb of the ice wizard (T-0198): a recolor of the poison
## wizard's glowing pixel orb (`poison_orb.gd`) with a straight flight, blue
## gas trail and trajectory line. It freezes the player on hit instead of
## poisoning, and any player hit or parry destroys it.

## Damage of the orb on hit (the freeze is the main effect).
@export var damage: int = 4
## Seconds the orb flies before fading (longer life to keep its reach at 60 px/s).
@export var lifetime: float = 6.0
## Flight speed (px/s): much slower since T-0204, so it can be read and dodged.
@export var speed: float = 60.0
## Radius of the orb hitbox (px).
@export var hit_radius: float = 5.0
## Points kept in the blue trajectory line.
@export var trail_points: int = 14

## Ice tones of the orb, pale core to deep blue rim.
const CORE := Color(0.95, 0.99, 1.0)
const BODY := Color(0.55, 0.86, 1.0)
const RIM := Color(0.22, 0.52, 0.86)
const TRAIL := Color(0.78, 0.94, 1.0)
## Half width of the orb's rows, top to bottom (a 7 px circle).
const ROWS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _spent := false
var _age: float = 0.0
var _trail_line: Line2D = null


## Called by the wizard right after instantiating it. Fields only: `_ready()`
## has not run yet when this is called, so nothing here may touch the tree.
func setup(dir: Vector2, projectile_speed: float, projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = maxf(projectile_speed, 1.0)
	damage = roundi(projectile_damage)
	_shooter = shooter


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = hit_radius
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	if _vfx_enabled():
		_build_trail()
		_build_trajectory_line()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	global_position += direction * speed * delta
	_update_trajectory_line()
	queue_redraw()
	if _age >= lifetime:
		_spent = true
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	_spent = true
	if body.has_method("apply_freeze"):
		body.call("apply_freeze")
	Sfx.play("ice_shatter", randf_range(0.95, 1.05))
	if body.has_method("take_damage_from"):
		body.call("take_damage_from", damage, global_position, 0.0, 0.0, 0.0, self)
	elif body.has_method("take_damage"):
		body.call("take_damage", damage)
	queue_free()


## Player hits destroy the orb (melee, arrows and the bow).
func take_damage(_amount: float, _critical: bool = false) -> void:
	if _spent:
		return
	_spent = true
	queue_free()


func is_destructible() -> bool:
	return true


## Blue gas left behind while flying, kept in world space so the trail stays
## behind the orb instead of following it.
func _build_trail() -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var trail := CPUParticles2D.new()
	trail.name = "Trail"
	trail.texture = ImageTexture.create_from_image(image)
	trail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trail.z_index = -1
	trail.local_coords = false
	trail.amount = 10
	trail.lifetime = 0.28
	trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	trail.emission_sphere_radius = 2.0
	trail.direction = Vector2.ZERO
	trail.spread = 180.0
	trail.gravity = Vector2.ZERO
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 8.0
	trail.scale_amount_min = 0.4
	trail.scale_amount_max = 0.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([BODY, Color(RIM, 0.0)])
	trail.color_ramp = ramp
	add_child(trail)


## Simple blue line following the straight flight behind the orb.
func _build_trajectory_line() -> void:
	_trail_line = Line2D.new()
	_trail_line.name = "Trajectory"
	_trail_line.width = 2.0
	_trail_line.default_color = Color(BODY, 0.55)
	_trail_line.z_index = -1
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([
		Color(BODY, 0.0),
		Color(TRAIL, 0.75),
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
	if not _vfx_enabled():
		return
	var pulse := 0.5 + 0.5 * sin(_age * 11.0)
	draw_circle(Vector2.ZERO, 7.0 + pulse * 1.5, Color(BODY, 0.14 + 0.07 * pulse))
	for row in ROWS.size():
		var half: int = ROWS[row]
		var y := row - 3
		var tone := BODY if row > 0 and row < ROWS.size() - 1 else RIM
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
	draw_rect(Rect2(-1, -2, 2, 2), CORE)
	draw_rect(Rect2(1, 0, 1, 1), CORE)
	draw_rect(Rect2(-7, -1, 2, 1), RIM)
	draw_rect(Rect2(5, 2, 2, 1), RIM)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
