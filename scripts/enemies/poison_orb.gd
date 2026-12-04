class_name PoisonOrb
extends Area2D
## Green orb of the poison wizard (T-0152): it flies straight and, when it
## touches the player, a wall or its own timeout, it bursts into a small poison
## cloud. The direct hit is small on purpose; the cloud is the real threat.
##
## Same contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`)
## and, like the wizard's bolt, it cannot be shot down: only guard or parry stop
## it. No texture: the orb and its glow are drawn in code.

## Script of the cloud left on impact.
const CLOUD_SCRIPT := preload("res://scripts/collectables/poison_cloud.gd")

## Radius of the cloud left on impact (px).
@export var cloud_radius: float = 26.0
## Poison damage per second of that cloud.
@export var cloud_dps: float = 4.0
## Seconds the cloud lasts.
@export var cloud_lifetime: float = 2.0
## Seconds of poison each cloud tick leaves on the player.
@export var cloud_poison_seconds: float = 3.0
## Seconds the orb flies before bursting on its own.
@export var lifetime: float = 3.5
## Damage of the direct hit.
@export var damage: int = 8
## Flight speed (px/s): slow, so the cloud can be read and dodged.
@export var speed: float = 140.0

## Gas tones of the orb, acid green from the core out.
const CORE := Color(0.94, 1.0, 0.74)
const BODY := Color(0.46, 0.88, 0.3)
const RIM := Color(0.22, 0.58, 0.15)
## Half width of the orb's rows, top to bottom (a 7 px circle).
const ROWS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _spent := false
var _age: float = 0.0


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
	circle.radius = 5.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	global_position += direction * speed * delta
	if _age >= lifetime:
		burst()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	if body.has_method("take_damage_from"):
		body.take_damage_from(damage, global_position, 0.0, 0.15, 0.0, self)
	elif body.has_method("take_damage"):
		body.take_damage(damage)
	burst()


## Leaves the cloud where the orb stopped and frees itself. Idempotent: the hit
## and the timeout can land on the same frame.
func burst() -> void:
	if _spent:
		return
	_spent = true
	var parent := get_parent()
	if parent != null:
		var cloud := CLOUD_SCRIPT.new() as Area2D
		if cloud.has_method("setup"):
			cloud.call("setup", cloud_radius, cloud_dps, cloud_lifetime, cloud_poison_seconds, true)
		parent.add_child(cloud)
		cloud.global_position = global_position
	# Bubbles where it pops; no damage number, the cloud does the talking.
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position, 0.0)
	queue_free()


func _draw() -> void:
	# Pixel circle: one rect per row, hot core and darker rim, no texture.
	for row in ROWS.size():
		var half: int = ROWS[row]
		var y := row - 3
		var tone := BODY if row > 0 and row < ROWS.size() - 1 else RIM
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
	draw_rect(Rect2(-1, -2, 2, 2), CORE)
	draw_rect(Rect2(1, 0, 1, 1), CORE)
	# Two specks of gas left behind, so the flight reads even when it is slow.
	draw_rect(Rect2(-7, -1, 2, 1), RIM)
	draw_rect(Rect2(5, 2, 2, 1), RIM)
