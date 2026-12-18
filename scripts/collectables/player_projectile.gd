class_name PlayerProjectile
extends Area2D
## Projectile launched by the player passives. It moves in a straight line,
## damages enemies and disappears on impact or when it hits the world.

@export var speed: float = 300.0
@export var damage: int = 5
## Maximum lifetime before disappearing (s).
@export var lifetime: float = 1.5
## When true it goes through every enemy instead of stopping at the first one.
@export var piercing: bool = false
## Horizontal push applied to the enemy on hit (0 = none).
@export var knockback_force: float = 0.0
## Chance per hit to apply the push (0.25 = 25%).
@export_range(0.0, 1.0, 0.05) var knockback_chance: float = 0.0
## Points kept in the trajectory line drawn behind the projectile.
@export var trail_points: int = 12

## Enemy bodies live on this physics layer.
const ENEMY_LAYER := 4

## Emitted after this projectile damages a body or damageable area.
signal hit_enemy(body: Node)

## Normalized travel direction.
var direction: Vector2 = Vector2.RIGHT

var _shooter: Node2D = null
var _spent: bool = false
var _hit_bodies: Dictionary = {}
var _trail_line: Line2D = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime).timeout.connect(_on_lifetime_timeout)
	_build_trajectory_line()


## Called right after instantiating it.
func setup(dir: Vector2, projectile_speed: float, projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = projectile_speed
	damage = roundi(projectile_damage)
	_shooter = shooter
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	var step := direction * speed * delta
	if step == Vector2.ZERO:
		return
	# Swept check first: a fast arrow must not tunnel between two physics frames.
	_sweep_hit(step)
	if _spent:
		return
	global_position += step
	_update_trajectory_line()


## Casts a few short rays along this frame's travel and damages the first enemy.
func _sweep_hit(step: Vector2) -> void:
	var space := get_world_2d().direct_space_state
	if space == null:
		return
	var mask := collision_mask & ENEMY_LAYER
	if mask == 0:
		return
	var exclude: Array[RID] = [get_rid()]
	if _shooter is CollisionObject2D:
		exclude.append((_shooter as CollisionObject2D).get_rid())
	var normal := direction.orthogonal()
	for offset in [-3.5, 0.0, 3.5]:
		var from: Vector2 = global_position + normal * float(offset)
		var query := PhysicsRayQueryParameters2D.create(from, from + step, mask, exclude)
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue
		var body := hit.get("collider") as Node
		if body == null or not body.has_method("take_damage"):
			continue
		_hit_body(body)
		if _spent:
			return


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or body.is_in_group("player"):
		return
	# Enemies only: terrain and pickups do not stop the shot.
	if not body.has_method("take_damage"):
		return
	_hit_body(body)


func _hit_body(body: Node) -> void:
	if _spent or _hit_bodies.has(body.get_instance_id()):
		return
	# Armour the shot cannot dent (the wizard's orb): fly on instead of
	# registering a hit that would deal nothing and spending ourselves.
	if body.has_method("is_destructible") and not body.is_destructible():
		return
	_hit_bodies[body.get_instance_id()] = true
	var final_damage := damage
	if _shooter != null and _shooter.has_method("modify_projectile_damage"):
		final_damage = roundi(float(_shooter.call("modify_projectile_damage", body, float(damage))))
	if knockback_force > 0.0 and randf() < knockback_chance and body.has_method("take_damage_from"):
		body.call("take_damage_from", final_damage, global_position, knockback_force, 0.0, 0.0, _shooter)
	else:
		body.take_damage(final_damage)
	hit_enemy.emit(body)
	if piercing:
		return
	_spent = true
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _spent or area == _shooter:
		return
	# Only interacts with damageable areas (enemy projectiles); coins and
	# pickups also live on layer 8 and must not block the shot.
	if not area.has_method("take_damage"):
		return
	# Same for armour the shot cannot dent: the wizard's orb keeps flying.
	if area.has_method("is_destructible") and not area.is_destructible():
		return
	area.call("take_damage", damage)
	hit_enemy.emit(area)
	_spent = true
	queue_free()


func _on_lifetime_timeout() -> void:
	if is_instance_valid(self):
		queue_free()


## Line2D trail showing the path traveled by the projectile.
func _build_trajectory_line() -> void:
	_trail_line = Line2D.new()
	_trail_line.name = "Trajectory"
	_trail_line.width = 2.0
	_trail_line.default_color = Color(0.62, 0.9, 1.0, 0.6)
	_trail_line.z_index = -1
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.62, 0.9, 1.0, 0.0),
		Color(0.62, 0.9, 1.0, 0.7),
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
