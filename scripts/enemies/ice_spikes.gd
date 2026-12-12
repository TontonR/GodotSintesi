class_name IceSpikes
extends Node2D
## Ice spikes of the frost wizard (T-0164): a row of floor marks warns, then a
## spike bursts out of each one for a moment. Standing on a mark costs damage
## and a slow; walking out is the whole dodge. Drawn in code.

## Seconds the marks warn before the spikes come out.
@export var telegraph_time: float = 0.75
## Seconds the spikes stay up after bursting.
@export var active_time: float = 0.3
## Damage of a spike the player is standing on.
@export var damage: int = 9
## Movement multiplier of the slow (0.55 = 45 % slower).
@export var slow_multiplier: float = 0.55
## Seconds the slow lasts.
@export var slow_seconds: float = 1.2
## px from a spike centre where it hits.
@export var hit_radius: float = 14.0

const MARK := Color(0.62, 0.86, 0.96, 0.9)
const MARK_FILL := Color(0.4, 0.7, 0.85, 0.16)
const ICE := Color(0.85, 0.95, 1.0, 0.95)
const ICE_DARK := Color(0.35, 0.62, 0.8, 0.9)

var _caster: Node2D = null
var _spots: PackedVector2Array
var _time: float = 0.0
var _raised := false
var _done := false


func setup(caster: Node2D, spots: PackedVector2Array, spike_damage: int, telegraph: float) -> void:
	_caster = caster
	_spots = spots
	damage = maxi(spike_damage, 0)
	telegraph_time = maxf(telegraph, 0.05)


func _ready() -> void:
	# Above the floor decor, below the player and the enemies.
	z_index = 4


func _physics_process(delta: float) -> void:
	_time += delta
	if not _raised:
		if _time >= telegraph_time:
			_raised = true
			_hit_player()
		return
	if _time >= telegraph_time + active_time and not _done:
		_done = true
		queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var hit := false
	for spot in _spots:
		if spot.distance_to(player.global_position + Vector2(0.0, -12.0)) <= hit_radius + 8.0:
			hit = true
			break
	if not hit:
		return
	if player.has_method("apply_slow"):
		player.call("apply_slow", slow_multiplier, slow_seconds)
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


func _draw() -> void:
	if not _vfx_enabled():
		return
	if not _raised:
		var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
		for spot in _spots:
			draw_colored_polygon(_ellipse(spot, 16.0, 5.0), Color(MARK_FILL, MARK_FILL.a + 0.16 * u))
			var ring := _ellipse(spot, 17.0, 5.5)
			ring.append(ring[0])
			draw_polyline(ring, Color(MARK, 0.5 + 0.5 * u), 1.0 + 2.0 * u)
		return
	var fade := 1.0
	if _time > telegraph_time:
		fade = clampf(1.0 - (_time - telegraph_time) / maxf(active_time, 0.01), 0.0, 1.0)
	for spot in _spots:
		var h := 26.0 * fade + 6.0
		var base := spot
		var left := base + Vector2(-7.0, 2.0)
		var right := base + Vector2(7.0, 2.0)
		var tip := base + Vector2(0.0, -h)
		draw_colored_polygon(PackedVector2Array([left, right, tip]), Color(ICE, fade))
		draw_polyline(PackedVector2Array([left, tip]), Color(ICE_DARK, fade), 2.0)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))


func _ellipse(center: Vector2, radius_x: float, radius_y: float, points: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out
