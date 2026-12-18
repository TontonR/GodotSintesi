class_name VenomBloomPassive
extends PassiveItems
## Boss-exclusive passive dropped by the Wizard of the Rot (T-0202).
## When the stab (third combo hit) damages an enemy, a wide fan of poison is
## thrown forward. Every enemy inside the fan gets the poison state, with no
## direct damage. Distances are authored in metres (1 m = 16 px, the HUD scale).

## World pixels that make one metre on the HUD scale.
const PIXELS_PER_METER := 16.0
## Combo step of the stab.
const STAB_STEP := 3

@export_group("Venom fan")
## Fan reach in metres (11.25 m = 180 px).
@export var reach_m: float = 11.25
## Total fan opening in degrees (130 = ±65°).
@export var spread_degrees: float = 130.0
## Number of poison particles drawn in the fan.
@export var particle_count: int = 11
## Poison damage per second left on each enemy inside the fan.
@export var poison_dps: float = 4.0
## Seconds of poison applied by the fan.
@export var poison_seconds: float = 4.0

var _player: Node = null
## One fan per stab, even if the stab hits several enemies.
var _fan_used: bool = false


func on_equip(player: Node) -> void:
	super.on_equip(player)
	_player = player
	_fan_used = false


func on_unequip(_player: Node) -> void:
	_player = null
	_fan_used = false


func on_player_attack_started(player: Node, _step: int, _direction: Vector2) -> void:
	_player = player
	_fan_used = false


## Melee hit only: fires on the first enemy damaged by the stab, and only then.
func on_player_melee_hit(target: Node, step: int, direction: Vector2) -> void:
	if step != STAB_STEP or _fan_used or not is_instance_valid(_player):
		return
	if not (_player is Node2D) or _enemy_of(target) == null:
		return
	_fan_used = true
	_cast_fan(_player as Node2D, direction)


## Walks up from a hit box to the enemy that owns it (crates return null).
func _enemy_of(target: Node) -> Node2D:
	var node := target
	for _i in 4:
		if node == null:
			return null
		if node is Node2D and node.is_in_group("enemies") and node.has_method("take_damage"):
			return node as Node2D
		node = node.get_parent()
	return null


func _cast_fan(player: Node2D, direction: Vector2) -> void:
	# Horizontal facing like the player's attacks; the hook passes it already.
	var aim := Vector2(1.0 if direction.x >= 0.0 else -1.0, 0.0)
	var origin := player.global_position + Vector2(0.0, -6.0)
	_poison_enemies(player, origin, aim)
	_play_visual(player, origin, aim)


func _poison_enemies(player: Node2D, origin: Vector2, direction: Vector2) -> void:
	var tree := player.get_tree()
	if tree == null:
		return
	var reach := maxf(reach_m, 0.0) * PIXELS_PER_METER
	var half := deg_to_rad(clampf(spread_degrees, 0.0, 360.0) * 0.5)
	for node in tree.get_nodes_in_group("enemies"):
		if not (node is Node2D) or not _is_enemy_alive(node) or not node.has_method("apply_poison"):
			continue
		var enemy := node as Node2D
		var to := enemy.global_position - origin
		var dist := to.length()
		if dist > reach:
			continue
		if dist > 0.001 and absf(direction.angle_to(to)) > half:
			continue
		enemy.call("apply_poison", poison_dps, poison_seconds)


func _play_visual(player: Node2D, origin: Vector2, direction: Vector2) -> void:
	var tree := player.get_tree()
	if tree == null:
		return
	var fx: Node = tree.get_first_node_in_group("fx")
	if fx != null and fx.has_method("poison_vfx_enabled") and not bool(fx.call("poison_vfx_enabled")):
		return
	var parent := player.get_parent()
	if parent == null:
		return
	var fan := PoisonFan.new()
	fan.name = "PoisonFan"
	parent.add_child(fan)
	fan.play(origin, direction, reach_m * PIXELS_PER_METER, spread_degrees, particle_count)


func _is_enemy_alive(enemy: Node) -> bool:
	if enemy == null or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
		return false
	if enemy.get("_is_dead") == true:
		return false
	return true
