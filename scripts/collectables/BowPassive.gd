class_name BowPassive
extends PassiveItems
## Basic bow: the first melee hit locks an enemy and the bow then fires
## arrows at that target until it dies or another enemy is hit.

@export_group("Bow")
## Arrow scene; its root must implement `setup(direction, speed, damage, shooter)`.
@export var arrow_scene: PackedScene
## Damage of each arrow before attack passives.
@export var base_damage: float = 5.0
## Seconds between arrows at the locked target.
@export var fire_interval: float = 3.0
## Arrow speed in px/s.
@export var projectile_speed: float = 420.0
## Spawn offset from the player, mirrored with the facing direction.
@export var spawn_offset: Vector2 = Vector2(24.0, -12.0)

## Enemy currently locked by the bow; null until the first melee hit.
var _target: Node2D = null
var _fire_timer: float = 0.0


func on_unequip(_player: Node) -> void:
	_target = null
	_fire_timer = 0.0


## Locks the enemy hit in melee. Hitting a different enemy switches the target;
## repeated hits on the same enemy keep the current firing cadence.
func lock_target(target: Node) -> void:
	var enemy := _find_enemy(target)
	if enemy == null or enemy == _target:
		return
	_target = enemy
	_fire_timer = 0.0


## Fires at the locked target every `fire_interval` seconds.
func on_update(player: Node, delta: float) -> void:
	if _target != null and (not is_instance_valid(_target) or _target.is_queued_for_deletion()):
		_target = null
		_fire_timer = 0.0
	if _target == null or not can_fire():
		return
	if player.has_method("is_frozen_now") and bool(player.call("is_frozen_now")):
		return
	_fire_timer = maxf(_fire_timer - delta, 0.0)
	if _fire_timer > 0.0:
		return
	var player_2d := player as Node2D
	if player_2d == null:
		return
	var direction := _target.global_position - player_2d.global_position
	if direction.length_squared() < 0.01:
		return
	fire_arrow(player, direction.normalized())
	_fire_timer = get_fire_interval()


## True when the bow can actually spawn an arrow.
func can_fire() -> bool:
	return arrow_scene != null


## Cadence between arrows at the locked target.
func get_fire_interval() -> float:
	return maxf(fire_interval, 0.05)


## Spawns an arrow toward the given direction.
func fire_arrow(player: Node, direction: Vector2) -> void:
	if not can_fire():
		return
	var player_2d := player as Node2D
	var parent := player.get_parent()
	if player_2d == null or parent == null:
		return

	var horizontal := 1.0 if direction.x >= 0.0 else -1.0
	var spawn_position := player_2d.global_position + Vector2(spawn_offset.x * horizontal, spawn_offset.y)
	var projectile := arrow_scene.instantiate() as Node2D
	if projectile == null:
		return
	parent.add_child(projectile)
	projectile.global_position = spawn_position
	Sfx.play("arrow_shot", randf_range(0.95, 1.08), -4.0)
	if projectile.has_method("setup"):
		projectile.call("setup", direction.normalized(), projectile_speed, base_damage, player_2d)


## Walks up from a collision shape to the damageable enemy node.
func _find_enemy(target: Node) -> Node2D:
	var node := target
	for _i in 4:
		if node == null:
			return null
		if node is Node2D and node.has_method("take_damage"):
			return node as Node2D
		node = node.get_parent()
	return null
