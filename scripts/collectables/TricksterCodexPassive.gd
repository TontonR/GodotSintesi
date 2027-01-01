class_name TricksterCodexPassive
extends PassiveItems
## Trickster codex: jumps charge projectiles for the next attack. Each projectile
## that hits grants a short stack of movement speed.

@export_group("Trickster codex")
## Projectile launched per accumulated jump.
@export var projectile_scene: PackedScene
## Maximum stored jumps.
@export var max_charges: int = 3
## Fraction of the player's base damage per projectile (0.05 = 5%).
@export_range(0.0, 1.0, 0.01) var damage_ratio: float = 0.05
## Projectile speed in px/s.
@export var projectile_speed: float = 320.0
## Fan opening in degrees.
@export var spread_degrees: float = 12.0
## Movement speed added per projectile hit (0.05 = +5%).
@export_range(0.0, 1.0, 0.01) var speed_bonus_per_stack: float = 0.05
## Maximum simultaneous speed stacks (3 = +15%).
@export var max_speed_stacks: int = 3
## Seconds each speed stack lasts.
@export var speed_stack_seconds: float = 3.0

var _player: Node = null
var _charges: int = 0
var _speed_stack_timers: Array[float] = []


func on_equip(player: Node) -> void:
	_player = player
	_charges = 0
	_speed_stack_timers.clear()
	if player.has_signal("jumped") and not player.is_connected("jumped", _on_jumped):
		player.connect("jumped", _on_jumped)


func on_unequip(player: Node) -> void:
	if is_instance_valid(player) and player.is_connected("jumped", _on_jumped):
		player.disconnect("jumped", _on_jumped)
	_speed_stack_timers.clear()
	_apply_speed_bonus(player)
	_player = null
	_charges = 0


func on_update(player: Node, delta: float) -> void:
	if _speed_stack_timers.is_empty():
		return
	var changed := false
	for i in range(_speed_stack_timers.size() - 1, -1, -1):
		_speed_stack_timers[i] -= delta
		if _speed_stack_timers[i] <= 0.0:
			_speed_stack_timers.remove_at(i)
			changed = true
	if changed:
		_apply_speed_bonus(player)


func _on_jumped() -> void:
	_charges = mini(_charges + 1, max_charges)


func on_player_attack_started(player: Node, _step: int, direction: Vector2) -> void:
	if _charges <= 0 or projectile_scene == null:
		return
	var player_2d := player as Node2D
	var parent := player.get_parent()
	if player_2d == null or parent == null:
		return

	var base_damage := 20
	var base_damage_value = player.get("hitbox_damage")
	if base_damage_value != null:
		base_damage = int(base_damage_value)
	var projectile_damage := maxi(roundi(float(base_damage) * damage_ratio), 1)
	var horizontal := 1.0 if direction.x >= 0.0 else -1.0
	var spawn_position := player_2d.global_position + Vector2(22.0 * horizontal, -12.0)
	var count := _charges
	Sfx.play("magic_cast", randf_range(1.06, 1.2), -5.0)

	for i in count:
		var angle := 0.0
		if count > 1:
			angle = deg_to_rad(lerpf(-spread_degrees * 0.5, spread_degrees * 0.5, float(i) / float(count - 1)))
		var projectile := projectile_scene.instantiate() as Node2D
		if projectile == null:
			continue
		if projectile.has_signal("hit_enemy"):
			projectile.connect("hit_enemy", _on_projectile_hit)
		parent.add_child(projectile)
		projectile.global_position = spawn_position
		if projectile.has_method("setup"):
			projectile.call("setup", direction.rotated(angle), projectile_speed, float(projectile_damage), player_2d)
	_charges = 0


func _on_projectile_hit(_body: Node) -> void:
	if max_speed_stacks <= 0 or speed_bonus_per_stack <= 0.0:
		return
	if _speed_stack_timers.size() >= max_speed_stacks:
		_speed_stack_timers.sort()
		_speed_stack_timers[0] = speed_stack_seconds
	else:
		_speed_stack_timers.append(speed_stack_seconds)
	_apply_speed_bonus(_player)


func _apply_speed_bonus(player: Node) -> void:
	if not is_instance_valid(player) or not player.has_method("set_temporary_speed_bonus"):
		return
	var stacks := mini(_speed_stack_timers.size(), max_speed_stacks)
	player.call("set_temporary_speed_bonus", float(stacks) * speed_bonus_per_stack)
