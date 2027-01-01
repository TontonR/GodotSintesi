class_name EmberOrb
extends Area2D
## Ember orb of the fire wizard (T-0163): flies straight, hits for a little
## direct damage and leaves a patch of burning coals where it lands. The puddle
## is the real threat; the direct hit is small on purpose.
##
## Same contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`),
## drawn in code, no texture.

## Script of the coals left on impact.
const PUDDLE_SCRIPT := preload("res://scripts/enemies/ember_puddle.gd")

## Damage of the direct hit.
@export var damage: int = 8
## Seconds the orb flies before landing on its own.
@export var lifetime: float = 3.0
## World px per frame at the wizard's speed.
@export var speed: float = 160.0

## Fire palette of Sprite Fusion's `fire` recipe (white-hot core to deep red).
const CORE := Color(1.0, 0.953, 0.651)
const BODY := Color(1.0, 0.761, 0.239)
const RIM := Color(0.788, 0.157, 0.122)
## Half width of the pixel body, top to bottom.
const ROWS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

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
	circle.radius = 5.0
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
		land()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	if body.has_method("take_damage_from"):
		body.call("take_damage_from", damage, global_position, 0.0, 0.0, 0.0, self)
	elif body.has_method("take_damage"):
		body.call("take_damage", damage)
	land()


## Leaves the coals where it stopped and frees itself. Idempotent: the hit and
## the timeout can land on the same frame.
func land() -> void:
	if _spent:
		return
	_spent = true
	Sfx.play("fire_burst", randf_range(0.95, 1.08), -4.0)
	var parent := get_parent()
	if parent != null:
		var puddle := PUDDLE_SCRIPT.new() as Area2D
		if puddle != null:
			if puddle.has_method("setup"):
				# Coals tick lightly; the orb's own hit is the big one.
				puddle.call("setup", _shooter, 1)
			parent.add_child(puddle)
			puddle.global_position = global_position
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("_burst", global_position, Color(1.0, 0.52, 0.12), 10, 110.0, 0.4, 1.1, 160.0, 3.0)
	queue_free()


## Player hits destroy the orb; no coals, so defence never leaves the hazard.
func take_damage(_amount: float, _critical: bool = false) -> void:
	if _spent:
		return
	_spent = true
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("_burst", global_position, Color(1.0, 0.52, 0.12), 10, 110.0, 0.4, 1.1, 160.0, 3.0)
	queue_free()


func is_destructible() -> bool:
	return true


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_age * 14.0)
	draw_circle(Vector2.ZERO, 7.0 + pulse * 1.5, Color(BODY, 0.16 + 0.08 * pulse))
	for row in ROWS.size():
		var half: int = ROWS[row]
		var y := row - 3
		var tone := BODY if row > 0 and row < ROWS.size() - 1 else RIM
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
	draw_rect(Rect2(-1, -2, 2, 2), CORE)
	draw_rect(Rect2(1, 0, 1, 1), CORE)
