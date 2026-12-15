class_name BlackHole
extends Node2D
## Black hole of the void wizard (T-0165): a point on the floor warns, pulls the
## player towards it for a moment and then implodes for radial damage. Running
## or jumping against the pull is possible (`Player.pull_towards` only nudges
## `velocity.x`); leaving the radius before the close is the whole dodge.
##
## The same node doubles as the dark rune: `pull_strength` 0 means warning and
## implosion only, no attraction. Drawn in code; the damage keeps working with
## the VFX off.

## Damage of the implosion.
@export var damage: int = 12
## Seconds the point warns before it implodes (the dodge window).
@export var telegraph_time: float = 0.8
## Horizontal pull (px/s) while the hole is open. 0 = a plain rune.
@export var pull_strength: float = 90.0
## Temporary knockback of the implosion.
@export var knockback: float = 120.0
## Radius (px) around the point where the implosion hits.
@export var damage_radius: float = 42.0

const CORE := Color(0.05, 0.02, 0.09)
const RIM := Color(0.62, 0.15, 0.9)
const LIGHT := Color(0.73, 0.66, 0.88)
const FLASH := Color(0.95, 0.9, 1.0)
## Seconds the implosion flash stays before the node frees itself.
const FLASH_TIME := 0.25
## Player origin sits ~27 px above its feet; the point is on the floor.
const FEET_OFFSET := 27.0

var _caster: Node2D = null
var _age: float = 0.0
var _imploded := false
var _closing := false


func setup(
	caster: Node2D,
	pull: float,
	hole_damage: int,
	warning: float
) -> void:
	_caster = caster
	pull_strength = maxf(pull, 0.0)
	damage = maxi(hole_damage, 0)
	telegraph_time = maxf(warning, 0.05)


func _ready() -> void:
	# Above the floor decor, below the player and the enemies.
	z_index = 4


func _physics_process(delta: float) -> void:
	_age += delta
	if _imploded:
		if _age >= telegraph_time + FLASH_TIME:
			queue_free()
		queue_redraw()
		return
	if not _closing:
		_pull_player()
	if _age >= telegraph_time:
		_implode()
		return
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _pull_player() -> void:
	if pull_strength <= 0.0:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not player.has_method("pull_towards"):
		return
	player.call("pull_towards", global_position, pull_strength, 0.05)


func _implode() -> void:
	_imploded = true
	_can_close()
	_hit_player()


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var feet: Vector2 = player.global_position + Vector2(0.0, FEET_OFFSET)
	if feet.distance_to(global_position) > damage_radius:
		return
	var origin := global_position
	if is_instance_valid(_caster):
		origin = _caster.global_position
	if player.has_method("take_damage_from"):
		player.call("take_damage_from", damage, origin, knockback, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


func _can_close() -> void:
	_closing = true


func _draw() -> void:
	if not _vfx_enabled():
		return
	var u := clampf(_age / maxf(telegraph_time, 0.01), 0.0, 1.0)
	if _imploded:
		var k := clampf((_age - telegraph_time) / FLASH_TIME, 0.0, 1.0)
		var r := damage_radius * (0.4 + 0.6 * k)
		draw_circle(Vector2.ZERO, r, Color(FLASH, 0.7 * (1.0 - k)))
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(LIGHT, 1.0 - k), 2.0)
		return
	# Warning rune: a dark disc with a violet ring that tightens as it closes.
	var ring := 18.0 + 14.0 * (1.0 - u)
	draw_colored_polygon(_ellipse(ring, ring * 0.5), Color(CORE, 0.55 + 0.3 * u))
	draw_polyline(_closed(_ellipse(ring, ring * 0.5)), Color(RIM, 0.6 + 0.4 * u), 2.0)
	draw_polyline(
		_closed(_ellipse(ring * 1.35, ring * 0.68)),
		Color(LIGHT, 0.25 + 0.2 * u),
		1.0
	)
	# Spiralling bits sucked towards the centre.
	for i in 5:
		var a := _age * 3.0 + TAU * float(i) / 5.0
		var d := ring * (1.2 - 0.7 * fmod(_age * 0.7 + float(i) / 5.0, 1.0))
		var at := Vector2(cos(a) * d, sin(a) * d * 0.5)
		draw_rect(Rect2(at.round(), Vector2(1.0, 1.0)), Color(LIGHT, 0.8))


func _ellipse(radius_x: float, radius_y: float, points: int = 22) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	if not out.is_empty():
		out.append(out[0])
	return out


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
