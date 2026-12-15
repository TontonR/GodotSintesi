class_name FrostWave
extends Area2D
## Frost wave of the ice wizard (T-0164): a slow crescent that freezes the
## player instead of hurting it much. Small damage plus the shared
## `apply_freeze()` (the ice shell holds until 2-5 jumps break it). Same
## contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`),
## drawn in code, no texture.

## Damage of the wave (the slow is the real effect).
@export var damage: int = 4
## Seconds the wave flies before fading.
@export var lifetime: float = 3.5
## Flight speed (px/s): slow, so it is read and jumped over.
@export var speed: float = 140.0
## Movement multiplier of the slow (1 = none).
@export var slow_multiplier: float = 0.55
## Seconds the slow lasts.
@export var slow_seconds: float = 1.4

const ICE := Color(0.85, 0.97, 1.0, 0.95)
const ICE_DARK := Color(0.42, 0.72, 0.9, 0.9)
const GLOW := Color(0.62, 0.86, 0.96, 0.35)

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _spent := false
var _age: float = 0.0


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
	circle.radius = 9.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	global_position += direction * speed * delta
	queue_redraw()
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	_spent = true
	if body.has_method("apply_freeze"):
		body.call("apply_freeze")
	elif body.has_method("apply_slow"):
		body.call("apply_slow", slow_multiplier, slow_seconds)
	if body.has_method("take_damage_from"):
		body.call("take_damage_from", damage, global_position, 0.0, 0.0, 0.0, self)
	elif body.has_method("take_damage"):
		body.call("take_damage", damage)
	queue_free()


func take_damage(_amount: float, _critical: bool = false) -> void:
	if _spent:
		return
	_spent = true
	queue_free()


func is_destructible() -> bool:
	return true


func _draw() -> void:
	if not _vfx_enabled():
		return
	# Crescent opening away from the flight direction, with a soft glow.
	var facing := direction.angle()
	draw_circle(Vector2.ZERO, 11.0, GLOW)
	draw_arc(Vector2.ZERO, 9.0, facing - 1.1, facing + 1.1, 14, ICE_DARK, 3.0)
	draw_arc(Vector2.ZERO, 9.0, facing - 0.7, facing + 0.7, 10, ICE, 1.5)
	# Two chips of ice trailing behind.
	draw_rect(Rect2(-direction.x * 12.0 - 1.0, -direction.y * 12.0 - 1.0, 2.0, 2.0), ICE)
	draw_rect(Rect2(-direction.x * 16.0, -direction.y * 16.0 + 3.0, 1.0, 1.0), ICE_DARK)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
