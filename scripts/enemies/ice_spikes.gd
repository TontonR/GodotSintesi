class_name IceSpikes
extends Node2D
## Ice spikes of the frost wizard (T-0164): a row of crystals that erupts from
## the boss's side towards the player, staggered. The visual is a direct port of
## Sprite Fusion's `ice` `spikes` recipe (`SpriteFusionIce`, MIT): frost trail,
## staggered eruption, shards and mist when they break. Standing on an erupting
## spike costs damage and freezes the player.

## Damage of one spike the player is standing on.
@export var damage: int = 9
## Kept for scenes that still set it; the recipe owns the up/break window now.
@export var active_time: float = 0.3

var _caster: Node2D = null
var _vis: SpriteFusionIce = null
var _sites: Array[Dictionary] = []
var _time: float = 0.0
var _damage_done := false
var _done_at := 0.0


func setup(caster: Node2D, origin_x: float, dir: float, count: int, spike_damage: int) -> void:
	_caster = caster
	damage = maxi(spike_damage, 0)
	var ground_y := _ground_y_at(origin_x)
	_vis = SpriteFusionIce.new()
	# Recipe spacing is 74 px; the row keeps the old contract with the wizard.
	_vis.setup_spikes(origin_x, dir, count, 74.0, 1.0, 1, ground_y)
	_sites = _vis.sites
	if not _sites.is_empty():
		_done_at = float(_sites[_sites.size() - 1]["break_at"]) + 0.6


func _ready() -> void:
	z_index = 4
	# The visual lives in world space under the arena, so the wizard's root
	# scale never doubles the pixels.
	var host := get_parent()
	if host != null and _vis != null:
		host.add_child(_vis)


func _physics_process(delta: float) -> void:
	_time += delta
	if not _damage_done:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player != null:
			var feet := _feet_of(player)
			for s in _sites:
				if _time < float(s["at"]) or _time > float(s["break_at"]):
					continue
				var spot := Vector2(float(s["x"]), float(s["base"]))
				if absf(player.global_position.x - spot.x) <= 16.0 and absf(feet.y - spot.y) <= 16.0:
					_apply_hit(player, spot)
					_damage_done = true
					break
	if _time >= maxf(_done_at, 0.8):
		queue_free()


## World feet point of the player: the knight's origin is ~27 px above its
## feet, so the hit test must sit on the floor like the spike base.
func _feet_of(player: Node2D) -> Vector2:
	if player.has_method("_feet_offset"):
		var off = player.call("_feet_offset")
		if off is Vector2:
			return player.global_position + (off as Vector2)
	return player.global_position + Vector2(0.0, 27.0)


func _apply_hit(player: Node2D, spot: Vector2) -> void:
	if player.has_method("apply_freeze"):
		player.call("apply_freeze")
	if player.has_method("take_damage_from"):
		var origin := spot
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


func _ground_y_at(x: float) -> float:
	if is_instance_valid(_caster) and _caster.has_method("_ground_y_at"):
		var v = _caster.call("_ground_y_at", x)
		if v is float and not is_nan(v):
			return v
	if is_instance_valid(_caster):
		return _caster.global_position.y
	return 0.0


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
