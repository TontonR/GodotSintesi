class_name RangedMasteryPassive
extends PassiveItems
## Ranged mastery: a projectile that hits while you are outside the enemy's
## reach deals extra damage. Melee never triggers it (you are inside by definition).

@export_group("Ranged mastery")
## Fallback distance (px), used only when the enemy exposes no `attack_range` area.
@export var min_distance: float = 24.0
## Extra damage (0.15 = +15%).
@export_range(0.0, 2.0, 0.01) var damage_bonus: float = 0.15

var _player: Node2D = null


func on_equip(player: Node) -> void:
	_player = player as Node2D


func on_unequip(_player: Node) -> void:
	_player = null


## Projectile-only hook: `on_player_attack` is not overridden on purpose.
func on_projectile_attack(target: Node, damage: float) -> float:
	if _player == null or not is_instance_valid(_player) or not target is Node2D:
		return damage
	var enemy := _enemy(target)
	if enemy == null or _in_enemy_reach(enemy):
		return damage
	return damage * (1.0 + damage_bonus)


## Inside the enemy's own attack area, or closer than the fallback distance.
func _in_enemy_reach(enemy: Node) -> bool:
	if "attack_range" in enemy:
		var area = enemy.get("attack_range")
		if area is Area2D and (area as Area2D).overlaps_body(_player):
			return true
	return _player.global_position.distance_to(enemy.global_position) < min_distance


## Walks up to the node that owns the enemy's `attack_range` (usually itself).
func _enemy(target: Node) -> Node:
	var node := target
	for _i in 4:
		if node == null:
			return null
		if "attack_range" in node:
			return node
		node = node.get_parent()
	return null
