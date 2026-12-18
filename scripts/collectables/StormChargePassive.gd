class_name StormChargePassive
extends PassiveItems
## Boss-exclusive passive dropped by the Wizard of the Storm (T-0199).
## Hitting an enemy sticks a special storm charge to it. Each charge seeks the
## nearest enemy without a charge and, when it finds one, fires a fast bolt
## from its own position; the bolt damages that enemy and leaves another charge.
## When a new charge forms near existing charges, a chain links them and deals
## damage once. Every distance and speed is authored in metres (1 m = 16 px,
## the same scale the HUD uses for the distance counter).

## World pixels that make one metre on the HUD scale.
const PIXELS_PER_METER := 16.0
## World offset from the enemy origin where the charge floats.
const CHARGE_OFFSET := Vector2(0.0, -22.0)

@export_group("Storm charge")
## Seconds a charge stays stuck to its enemy. Hitting it again renews the timer.
@export var charge_seconds: float = 6.0
## Seconds between bolts from the same charge.
@export var fire_interval_seconds: float = 1.5
## Search radius, in metres, for an enemy without a charge.
@export var seek_radius_m: float = 12.0
## Bolt speed in metres per second.
@export var projectile_speed_m: float = 30.0
## Seconds a bolt flies before fizzling out.
@export var projectile_lifetime_seconds: float = 1.2
## Fraction of the player's attack dealt by the bolt (0.5 = 50 %).
@export_range(0.0, 2.0, 0.01) var projectile_damage_ratio: float = 0.50
## Fraction of the player's attack dealt by a chain when it forms (0.2 = 20 %).
@export_range(0.0, 2.0, 0.01) var chain_damage_ratio: float = 0.20
## Multiplier a charged enemy takes from chain damage (2 = double).
@export var charged_chain_multiplier: float = 2.0
## Distance, in metres, between two charges that links them in a chain.
@export var chain_range_m: float = 10.0

var _player: Node = null
## Enemy instance id -> StormCharge stuck to it.
var _charges: Dictionary = {}
## Bolts in flight, kept so unequipping the passive cleans them up.
var _bolts: Array[StormChargeBolt] = []


func on_equip(player: Node) -> void:
	super.on_equip(player)
	_player = player


func on_unequip(_player: Node) -> void:
	for charge in _charges.values():
		if charge != null and is_instance_valid(charge):
			charge.queue_free()
	_charges.clear()
	for bolt in _bolts:
		if bolt != null and is_instance_valid(bolt):
			bolt.queue_free()
	_bolts.clear()
	_player = null


## Melee hits and player projectiles both run through this hook.
func on_player_attack(target: Node, damage: float) -> float:
	var enemy := _enemy_of(target)
	if enemy != null:
		_apply_charge(enemy)
	return damage


func on_update(player: Node, delta: float) -> void:
	if not is_instance_valid(player):
		return
	_player = player
	_prune_bolts()
	if _charges.is_empty():
		return
	for id in _charges.keys():
		var charge: StormCharge = _charges.get(id)
		if charge == null or not is_instance_valid(charge):
			_charges.erase(id)
			continue
		var enemy := charge.enemy
		if not _is_enemy_alive(enemy):
			_remove_charge(id)
			continue
		charge.remaining -= delta
		if charge.remaining <= 0.0:
			_remove_charge(id)
			continue
		charge.global_position = enemy.global_position + CHARGE_OFFSET
		charge.fire_timer -= delta
		if charge.fire_timer > 0.0:
			continue
		if _fire_from(charge):
			charge.fire_timer = maxf(fire_interval_seconds, 0.05)


# ---------------------------------------------------------------------------
# Charges and chains
# ---------------------------------------------------------------------------

## One charge per enemy: a new hit only renews the timer of an existing one.
func _apply_charge(enemy: Node2D) -> void:
	if not _is_enemy_alive(enemy):
		return
	var id := enemy.get_instance_id()
	var existing: StormCharge = _charges.get(id)
	if existing != null and is_instance_valid(existing):
		existing.refresh(charge_seconds)
		return
	var charge := StormCharge.new()
	charge.name = "StormCharge"
	charge.setup(enemy, charge_seconds)
	enemy.add_child(charge)
	charge.top_level = true
	charge.global_position = enemy.global_position + CHARGE_OFFSET
	_charges[id] = charge
	if enemy.has_signal("died"):
		enemy.connect("died", _on_enemy_died.bind(id))
	_chain_new_charge(enemy)


func _on_enemy_died(id: int) -> void:
	_remove_charge(id)


func _remove_charge(id: int) -> void:
	var charge: StormCharge = _charges.get(id)
	_charges.erase(id)
	if charge == null or not is_instance_valid(charge):
		return
	var enemy := charge.enemy
	if is_instance_valid(enemy) and enemy.has_signal("died"):
		var callback := Callable(self, "_on_enemy_died").bind(id)
		if enemy.is_connected("died", callback):
			enemy.disconnect("died", callback)
	charge.queue_free()


## A chain only forms at the moment a new charge appears. It links the new
## charge with every other charge inside `chain_range_m`; every linked enemy
## takes the chain damage once, doubled because it carries a charge.
func _chain_new_charge(enemy: Node2D) -> void:
	var origin := enemy.global_position + CHARGE_OFFSET
	var limit := maxf(chain_range_m, 0.0) * PIXELS_PER_METER
	var linked: Array[Node2D] = [enemy]
	for charge in _charges.values():
		if charge == null or not is_instance_valid(charge):
			continue
		var other: Node2D = charge.enemy
		if other == enemy or not _is_enemy_alive(other):
			continue
		if origin.distance_to(other.global_position + CHARGE_OFFSET) <= limit:
			linked.append(other)
	if linked.size() < 2:
		return
	var points := PackedVector2Array()
	for node in linked:
		points.append(node.global_position + CHARGE_OFFSET)
	_play_chain(points)
	var attack := _player_attack()
	var base_damage := maxf(attack * chain_damage_ratio, 1.0)
	for node in linked:
		var multiplier := charged_chain_multiplier if _has_charge(node) else 1.0
		_hurt_enemy(node, base_damage * multiplier)


# ---------------------------------------------------------------------------
# Bolts
# ---------------------------------------------------------------------------

func _fire_from(charge: StormCharge) -> bool:
	if not is_instance_valid(charge):
		return false
	var target := _find_target(charge.enemy, charge.global_position)
	if target == null:
		return false
	var parent := _world_parent()
	if parent == null:
		return false
	var aim := target.global_position + CHARGE_OFFSET
	var direction := aim - charge.global_position
	if direction.length_squared() < 0.01:
		return false
	var bolt := StormChargeBolt.new()
	bolt.name = "StormChargeBolt"
	bolt.setup(
		direction,
		projectile_speed_m * PIXELS_PER_METER,
		_player_attack() * projectile_damage_ratio,
		charge.enemy,
		projectile_lifetime_seconds
	)
	parent.add_child(bolt)
	bolt.global_position = charge.global_position
	bolt.hit_enemy.connect(_on_bolt_hit)
	_bolts.append(bolt)
	charge.pulse()
	return true


func _on_bolt_hit(enemy: Node2D) -> void:
	if not _is_enemy_alive(enemy):
		return
	var damage := maxf(_player_attack() * projectile_damage_ratio, 1.0)
	_hurt_enemy(enemy, damage)
	# A killing bolt leaves no charge on the corpse.
	if _is_enemy_alive(enemy):
		_apply_charge(enemy)


## Nearest living enemy without a charge inside the seek radius.
func _find_target(source: Node2D, from_position: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	var limit := maxf(seek_radius_m, 0.0) * PIXELS_PER_METER
	var tree := _scene_tree()
	if tree == null:
		return null
	for node in tree.get_nodes_in_group("enemies"):
		if node == source or not (node is Node2D) or not _is_enemy_alive(node):
			continue
		if _has_charge(node):
			continue
		var enemy := node as Node2D
		var distance := from_position.distance_to(enemy.global_position + CHARGE_OFFSET)
		if distance <= limit and distance < best_distance:
			best = enemy
			best_distance = distance
	return best


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _has_charge(enemy: Node) -> bool:
	var charge: StormCharge = _charges.get(enemy.get_instance_id())
	return charge != null and is_instance_valid(charge)


func _is_enemy_alive(enemy: Node) -> bool:
	if enemy == null or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
		return false
	if not (enemy is Node2D):
		return false
	if enemy.get("_is_dead") == true:
		return false
	return true


func _enemy_of(target: Node) -> Node2D:
	var node := target
	for _i in 4:
		if node == null:
			return null
		if node is Node2D and node.is_in_group("enemies") and node.has_method("take_damage"):
			return node as Node2D
		node = node.get_parent()
	return null


func _hurt_enemy(enemy: Node2D, amount: float) -> void:
	if not _is_enemy_alive(enemy) or not enemy.has_method("take_damage"):
		return
	enemy.call("take_damage", maxf(amount, 1.0))


func _player_attack() -> float:
	var value := 20
	if is_instance_valid(_player) and _player.get("hitbox_damage") != null:
		value = int(_player.get("hitbox_damage"))
	return float(maxi(value, 0))


func _prune_bolts() -> void:
	for i in range(_bolts.size() - 1, -1, -1):
		if _bolts[i] == null or not is_instance_valid(_bolts[i]):
			_bolts.remove_at(i)


func _world_parent() -> Node:
	if is_instance_valid(_player) and _player.get_parent() != null:
		return _player.get_parent()
	var tree := _scene_tree()
	return tree.current_scene if tree != null else null


func _play_chain(points: PackedVector2Array) -> void:
	if not _vfx_enabled():
		return
	var parent := _world_parent()
	if parent == null:
		return
	var chain := SpriteFusionLightning.new()
	parent.add_child(chain)
	chain.play_chain(points, 0.45)
	for point in points:
		var impact := SpriteFusionLightning.new()
		parent.add_child(impact)
		impact.play_impact(point, 0.65)


func _scene_tree() -> SceneTree:
	if is_instance_valid(_player):
		return _player.get_tree()
	return null


func _vfx_enabled() -> bool:
	var tree := _scene_tree()
	var fx: Node = tree.get_first_node_in_group("fx") if tree != null else null
	if fx == null or not fx.has_method("lightning_vfx_enabled"):
		return true
	return bool(fx.call("lightning_vfx_enabled"))
