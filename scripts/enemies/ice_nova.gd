class_name IceNova
extends Node2D
## Frost nova of the ice wizard: a charge at the boss's feet, then an expanding
## ring of ice that snaps crystal clusters up along the ground. Anything caught
## inside the ring takes damage and is chilled; the hit is unblockable.
## Drawn in code, faceted like Sprite Fusion's ice "nova" situation (MIT).

@export var charge_time: float = 0.8
@export var spread_time: float = 0.7
@export var hold_time: float = 0.75
@export var reach: float = 200.0
@export var damage: int = 18
@export var slow_multiplier: float = 0.55
@export var slow_seconds: float = 1.4

const ICE_PALETTE := [
	Color(1.0, 1.0, 1.0),
	Color(0.863, 0.984, 1.0),
	Color(0.651, 0.925, 1.0),
	Color(0.384, 0.784, 0.957),
	Color(0.227, 0.545, 0.847),
	Color(0.173, 0.345, 0.667),
	Color(0.129, 0.184, 0.420),
	Color(0.082, 0.102, 0.239),
]

var _caster: Node2D = null
var _center: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _hit_done := false
var _gone: float = 0.0
var _rng_seed: int = 1


func setup(caster: Node2D, center: Vector2, nova_damage: int, nova_reach: float, nova_charge: float) -> void:
	_caster = caster
	_center = center
	damage = maxi(nova_damage, 0)
	reach = maxf(nova_reach, 10.0)
	charge_time = maxf(nova_charge, 0.1)
	_gone = charge_time + spread_time + hold_time


func _ready() -> void:
	z_index = 5
	global_position = _center


func _physics_process(delta: float) -> void:
	_time += delta
	_try_hit()
	queue_redraw()
	if _time >= _gone + 0.9:
		queue_free()


func _try_hit() -> void:
	if _hit_done:
		return
	if _time < charge_time:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var dist := player.global_position.distance_to(_center)
	var front := _front_radius()
	if dist <= front + 12.0:
		_hit_done = true
		if player.has_method("apply_freeze"):
			player.call("apply_freeze", slow_seconds, 3)
		elif player.has_method("apply_slow"):
			player.call("apply_slow", slow_multiplier, slow_seconds)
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
	var a := clampf((_time - charge_time) / spread_time, 0.0, 1.0)
	return reach * (1.0 - pow(1.0 - a, 3.0))


func _draw() -> void:
	if not _vfx_enabled():
		return
	var t := _time
	var B := charge_time
	var SPREAD := spread_time
	var HOLD := hold_time
	var REACH := reach
	var cx := 0.0
	var cy := 0.0
	# Charge phase: pulsing core + streaks converging.
	if t < B:
		var k := t / B
		var beat := 1.0 + 0.25 * exp(-pow((t - B * 0.55), 2.0) / 0.002) + 0.3 * exp(-pow((t - B * 0.85), 2.0) / 0.002)
		var r := (1.0 + 3.5 * k * k) * beat
		# core
		draw_circle(Vector2(cx, cy), r + 2.0, ICE_PALETTE[5])
		draw_circle(Vector2(cx, cy), r, ICE_PALETTE[1])
		# streaks
		for i in 8:
			var ang := float(i) * PI / 4.0
			var len := r * (2.0 + float(i % 3))
			var ca := cos(ang)
			var sa := sin(ang)
			for d in range(0, int(len)):
				var u := float(d) / maxf(len, 1.0)
				var col := ICE_PALETTE[1] if u < 0.7 else ICE_PALETTE[2]
				draw_rect(Rect2(cx + ca * float(d), cy + sa * float(d), 1.0, 1.0), col)
		return
	# Release: expanding ring.
	var a := clampf((t - B) / SPREAD, 0.0, 1.0)
	var fr := REACH * (1.0 - pow(1.0 - a, 3.0))
	if a < 1.0:
		# ring outline
		var pts := PackedVector2Array()
		for i in 48:
			var ang := TAU * float(i) / 48.0
			pts.append(Vector2(cx + cos(ang) * fr, cy + sin(ang) * fr))
		pts.append(pts[0])
		draw_polyline(pts, ICE_PALETTE[2], 2.0)
		# frost crust along the ground (horizontal band)
		var crust := clampf(1.0 - (t - B) / 0.3, 0.0, 1.0)
		for x in range(int(cx - fr), int(cx + fr) + 1):
			var dist := absf(float(x) - cx) / maxf(fr, 1.0)
			if dist > 1.0:
				continue
			var hh := _hash(float(x), 17.0)
			if hh < 0.75 * (1.0 - dist):
				draw_rect(Rect2(float(x), cy, 1.0, 1.0), ICE_PALETTE[1])
			if hh < 0.4 * (1.0 - dist):
				draw_rect(Rect2(float(x), cy + 1.0, 1.0, 1.0), ICE_PALETTE[3])
	# Crystal clusters popping along the ring (8 around).
	for i in 8:
		var ang := float(i) * TAU / 8.0
		var rx := cos(ang) * fr * 0.9
		var ry := sin(ang) * fr * 0.9
		var pop_t := B + float(i) * 0.08
		if t < pop_t:
			continue
		var g := clampf((t - pop_t) / 0.12, 0.0, 1.0)
		g = _out_back(g, 2.2)
		var h := 14.0 * g
		var w := 6.0
		# simple crystal
		var base_pt := Vector2(cx + rx, cy + ry)
		var tip := base_pt + Vector2(0.0, -h)
		var left := base_pt + Vector2(-w * 0.5, 2.0)
		var right := base_pt + Vector2(w * 0.5, 2.0)
		var col := ICE_PALETTE[1] if g > 0.5 else ICE_PALETTE[2]
		draw_colored_polygon(PackedVector2Array([left, right, tip]), Color(col, 0.9))
		draw_polyline(PackedVector2Array([left, tip]), ICE_PALETTE[6], 1.0)
	# Fade after hold.
	if t > B + SPREAD:
		var fade := clampf(1.0 - (t - (B + SPREAD)) / hold_time, 0.0, 1.0)
		# nothing extra; drawn already with full alpha but node will free soon


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


func _hash(n: float, k: float = 0.0) -> float:
	return absf(sin(n * 12.9898 + k * 78.233) * 43758.5453) - floor(absf(sin(n * 12.9898 + k * 78.233) * 43758.5453))


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))