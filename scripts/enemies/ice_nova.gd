class_name IceNova
extends Node2D
## Frost nova of the ice wizard: charges at the boss's feet, then releases an
## expanding ring that snaps crystal clusters up along the ground. Anything
## caught inside the ring takes damage and is chilled; the hit is unblockable.
## The visual is a direct port of Sprite Fusion's `ice` `nova` recipe
## (`SpriteFusionIce`, MIT): charging core, converging streaks, expanding ring,
## hoarfrost crust and crystal sites.

## Seconds the core charges before release (1.8 s since T-0204).
@export var charge_time: float = 1.8
## Kept for the old scene contract: the recipe owns the 0.7 s ring spread.
@export var spread_time: float = 0.7
## Seconds the crystals stand after the ring has passed.
@export var hold_time: float = 0.75
## Reach of the ring (px).
@export var reach: float = 200.0
## Damage of the ring.
@export var damage: int = 18

var _caster: Node2D = null
var _center: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _hit_done := false
var _vis: SpriteFusionIce = null


func setup(caster: Node2D, center: Vector2, nova_damage: int, nova_reach: float, nova_charge: float) -> void:
	_caster = caster
	_center = center
	damage = maxi(nova_damage, 0)
	reach = maxf(nova_reach, 10.0)
	charge_time = maxf(nova_charge, 0.1)
	_vis = SpriteFusionIce.new()
	_vis.setup_nova(center, reach, charge_time, hold_time, 1.0, 1)


func _ready() -> void:
	z_index = 5
	global_position = _center
	var host := get_parent()
	if host != null and _vis != null:
		host.add_child(_vis)


func _physics_process(delta: float) -> void:
	_time += delta
	_try_hit()
	if _time >= charge_time + 0.7 + hold_time + 1.2:
		queue_free()


func _try_hit() -> void:
	if _hit_done or _time < charge_time:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var dist := player.global_position.distance_to(_center)
	if dist <= _front_radius() + 16.0:
		_hit_done = true
		Sfx.play("ice_burst", randf_range(0.92, 1.05))
		if player.has_method("apply_freeze"):
			player.call("apply_freeze")
		if player.has_method("take_damage_from"):
			var origin := _center
			if is_instance_valid(_caster):
				origin = _caster.global_position
			player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self, true)
		elif player.has_method("take_damage"):
			player.call("take_damage", damage)


func _front_radius() -> float:
	if _time < charge_time:
		return 0.0
	var a := clampf((_time - charge_time) / 0.7, 0.0, 1.0)
	return reach * (1.0 - pow(1.0 - a, 3.0))


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
