class_name EmberRain
extends Node2D
## Ember rain of the fire wizard (T-0173): `count` marks spread around the
## player warn on the floor while embers fall onto them, then each mark bursts
## into a flame (Sprite Fusion's `fire` recipe, MIT, `fire.ts`) and leaves a
## burning patch. Standing on a mark costs the landing hit plus ticks until the
## patch dies. The recipe is gated by the *Elemental boss effects* toggle, the
## drawn marks and the fallback flames are not.

## Seconds a mark warns before its ember lands (the dodge window).
@export var telegraph_time: float = 0.75
## Seconds between two landings, so the marks do not pop at once.
@export var stagger: float = 0.18
## px between two marks.
@export var spacing: float = 72.0
## Radius (px) around a mark that takes the hit and the ticks.
@export var radius: float = 26.0
## Damage of the landing hit.
@export var burst_damage: int = 7
## Damage of each tick while the player stays inside the patch.
@export var tick_damage: int = 1
## Seconds between two ticks.
@export var tick_seconds: float = 0.45
## Seconds the patch burns after landing.
@export var patch_time: float = 1.6

## Flame colours of the marks and of the fallback patch.
const FLAME := Color(1.0, 0.54, 0.16)
const FLAME_BRIGHT := Color(1.0, 0.89, 0.42)
const MARK := Color(1.0, 0.71, 0.33, 0.85)
## Seconds the recipe keeps drawing after `patch_time` while it dies down.
const FADE_OUT := 1.2

var _caster: Node2D = null
var _player_x := 0.0
var _count := 4
var _time := 0.0
var _telegraph := 0.75
var _sites: Array[Dictionary] = []


func setup(
	caster: Node2D,
	player_x: float,
	count: int,
	telegraph: float,
	land_damage: int,
	tick_dmg: int
) -> void:
	_caster = caster
	_player_x = player_x
	_count = maxi(count, 1)
	_telegraph = maxf(telegraph, 0.1)
	burst_damage = maxi(land_damage, 0)
	tick_damage = maxi(tick_dmg, 0)


func _ready() -> void:
	# World coordinates: the marks are absolute, so the node sits at the
	# origin and the wizard's root scale can never move them.
	global_position = Vector2.ZERO
	z_index = 4
	# Built here and not in `setup`: the hall bounds need the tree.
	_build_sites()


## Marks keep their spacing and slide as a group to stay inside the hall, so
## they never pile up on a wall when the player fights at the edge.
func _build_sites() -> void:
	var span := spacing * float(_count - 1)
	var left := _hall_left()
	var right := _hall_right()
	var center := _player_x
	if right - left >= span:
		center = clampf(_player_x, left + span * 0.5, right - span * 0.5)
	for i in _count:
		var x := center + (float(i) - float(_count - 1) * 0.5) * spacing
		x = clampf(x, left, right)
		var y := _ground_y_at(x)
		_sites.append({
			"x": x,
			"y": y,
			"at": _telegraph + float(i) * stagger,
			"tick": tick_seconds,
			"landed": false,
			"fire": null,
			"area": _make_area(x, y),
		})


## One sensor per mark: physics decides who is standing on it, so a hit never
## depends on where exactly the player's origin sits, and a full jump (~41 px)
## clears the 26 px circle like it clears the wall.
func _make_area(x: float, y: float) -> Area2D:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	area.add_child(shape)
	add_child(area)
	area.global_position = Vector2(x, y)
	return area


func _physics_process(delta: float) -> void:
	_time += delta
	var last := 0.0
	for s in _sites:
		var burst_at := float(s["at"])
		if not bool(s["landed"]) and _time >= burst_at:
			_land(s)
		if bool(s["landed"]):
			_tick_patch(s, delta)
		last = maxf(last, burst_at + patch_time + FADE_OUT)
	if _time >= last:
		queue_free()


## One landing per mark: the patch opens with a burst, then ticks while the
## player stays inside it.
func _land(s: Dictionary) -> void:
	s["landed"] = true
	s["tick"] = tick_seconds
	_open_fire(s)
	var player := _player()
	if player == null or not _player_in(s):
		return
	if player.has_method("take_damage_from"):
		var origin := Vector2(float(s["x"]), float(s["y"]))
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", burst_damage, origin, 0.1, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", burst_damage)


func _tick_patch(s: Dictionary, delta: float) -> void:
	if tick_damage <= 0:
		return
	if _time - float(s["at"]) >= patch_time:
		return
	s["tick"] = float(s["tick"]) - delta
	if float(s["tick"]) > 0.0:
		return
	s["tick"] = tick_seconds
	var player := _player()
	if player == null or not _player_in(s):
		return
	if player.has_method("take_damage_from"):
		var origin := Vector2(float(s["x"]), float(s["y"]))
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.1, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


## The recipe patch on the ground where the ember landed (world space, so the
## root's ×2 scale never doubles the pixels).
func _open_fire(s: Dictionary) -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	var fire := SpriteFusionFire.new()
	host.add_child(fire)
	var x := float(s["x"])
	var y := float(s["y"])
	# The patch box doubled in height in T-0185: the tongues now climb ~30 px
	# instead of ~12, so the burning ground reads from across the hall.
	fire.play(
		Rect2(x - radius, y - 30.0, radius * 2.0, 32.0),
		patch_time,
		1.5,
		SpriteFusionFire.FIRE_RAMP,
		randi() % 9973 + 1
	)
	s["fire"] = fire


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var pulse := 1.0 + 0.06 * sin(_time * 14.0)
	for s in _sites:
		var burst_at := float(s["at"])
		if _time < burst_at:
			_draw_mark(Vector2(float(s["x"]), float(s["y"])), burst_at, pulse)
		elif s["fire"] == null or not is_instance_valid(s["fire"] as Node):
			_draw_patch(s)


## Pulsing rune plus the embers falling onto it: the mark is how long the
## player has, the falling sparks are where it will land.
func _draw_mark(at: Vector2, burst_at: float, pulse: float) -> void:
	var u := clampf((_time - (burst_at - _telegraph)) / maxf(_telegraph, 0.01), 0.0, 1.0)
	var ring := _ellipse(radius * 0.85 * pulse, radius * 0.35 * pulse)
	ring.append(ring[0])
	draw_polyline(ring, Color(MARK, 0.4 + 0.6 * u), 1.0 + 1.5 * u)
	for e in 3:
		var eu := clampf(u * 1.35 - float(e) * 0.16, 0.0, 1.0)
		if eu <= 0.0:
			continue
		var ex := at.x + (float(e) - 1.0) * 6.0
		var ey := at.y - 64.0 + 60.0 * eu
		var col := Color(FLAME_BRIGHT, 0.35 + 0.65 * eu)
		draw_line(Vector2(ex, ey - 5.0), Vector2(ex, ey), Color(FLAME, 0.35 * eu), 1.0)
		draw_circle(Vector2(ex, ey), 1.5 if e != 1 else 2.0, col)


## Fallback patch while the recipe is off, so the mark that just landed still
## reads as fire.
func _draw_patch(s: Dictionary) -> void:
	var burst_at := float(s["at"])
	if _time - burst_at >= patch_time:
		return
	var burn := 1.0 - clampf((_time - burst_at) / maxf(patch_time, 0.01), 0.0, 1.0)
	var at := Vector2(float(s["x"]), float(s["y"]))
	for i in 3:
		var cx := at.x + (float(i) - 1.0) * 13.0
		var h := 30.0 * burn * (0.7 + 0.3 * sin(_time * 9.0 + float(i)))
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(cx - 6.0, at.y - 2.0),
				Vector2(cx + 6.0, at.y - 2.0),
				Vector2(cx, at.y - h - 8.0),
			]),
			FLAME_BRIGHT if i == 1 else FLAME
		)
	draw_line(Vector2(at.x - radius, at.y - 1.0), Vector2(at.x + radius, at.y - 1.0), Color(FLAME, 0.7 * burn), 2.0)


func _player_in(s: Dictionary) -> bool:
	var player := _player()
	if player == null:
		return false
	var area := s["area"] as Area2D
	if area == null or not is_instance_valid(area):
		return false
	return area.overlaps_body(player)


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _ground_y_at(x: float) -> float:
	if is_instance_valid(_caster) and _caster.has_method("_ground_y_at"):
		var v = _caster.call("_ground_y_at", x)
		if v is float and not is_nan(v):
			return v
	if is_instance_valid(_caster):
		return _caster.global_position.y
	return 0.0


func _hall_left() -> float:
	return _clamp_hall(-100000.0)


func _hall_right() -> float:
	return _clamp_hall(100000.0)


func _clamp_hall(x: float) -> float:
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	if dungeon != null and dungeon.has_method("clamp_x_to_hall"):
		var clamped := float(dungeon.call("clamp_x_to_hall", x, 24.0))
		# No layout (open world): the helper echoes the input back.
		if absf(clamped) < 90000.0:
			return clamped
	return _player_x + clampf(x - _player_x, -400.0, 400.0)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))


func _ellipse(radius_x: float, radius_y: float, points: int = 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out
