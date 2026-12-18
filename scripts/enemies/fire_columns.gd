class_name FireColumns
extends Node2D
## Fire columns of the fire wizard (T-0185): every slot of the hall takes a
## column *except one safe gap*. The runes warn for `telegraph_time`, then the
## columns erupt outward from that gap, so the fire closes in from the pocket
## the player is meant to stand in. Each column hits once on eruption and
## ticks while the player stands in it; every hit is **unblockable** (the 7th
## argument of `take_damage_from`, so guard and parry are both ignored).
##
## The recipe is gated by the *Elemental boss effects* toggle; the drawn
## runes, the safe marker and the fallback columns are not: this attack has
## to stay readable with the VFX off.

## Seconds every slot warns before its column erupts (the dodge window).
@export var telegraph_time: float = 1.2
## Seconds between two eruptions, outward from the safe gap.
@export var stagger: float = 0.12
## px between two column slots.
@export var spacing: float = 64.0
## Half width (px) of a column's hitbox and of its flame box.
@export var half_width: float = 24.0
## Height (px) the columns reach: a jump (~41 px) never clears one, so the
## gap is the only dodge.
@export var column_height: float = 76.0
## Seconds a column burns after erupting.
@export var burn_time: float = 1.6
## Width (px) of the gap left without a column.
@export var safe_gap: float = 128.0
## Slots left out of the rain to open the gap.
@export var safe_slots: int = 2
## Damage of the eruption hit. Unblockable.
@export var eruption_damage: int = 20
## Damage of each tick while the player stands in a column. Unblockable.
@export var tick_damage: int = 4
## Seconds between two ticks.
@export var tick_seconds: float = 0.5

## Flame colours of the runes, the fallback columns and the burning floor.
const FLAME := Color(1.0, 0.54, 0.16)
const FLAME_BRIGHT := Color(1.0, 0.89, 0.42)
const FLAME_DEEP := Color(0.85, 0.16, 0.1)
const MARK := Color(1.0, 0.71, 0.33, 0.85)
## Cool ring over the gap: the one place with no column coming down.
const SAFE := Color(0.86, 0.96, 1.0, 0.9)
## Seconds the recipe keeps drawing after `burn_time` while it dies down.
const FADE_OUT := 1.3

## Emitted right before the node frees itself, so the wizard can drop the
## invulnerability on the exact frame the last column dies.
signal finished

var _caster: Node2D = null
var _player_x := 0.0
var _telegraph := 1.2
var _time := 0.0
## Centre of the gap with no column, so `_draw` can mark it.
var _safe_center := 0.0
var _sites: Array[Dictionary] = []


func setup(
	caster: Node2D,
	player_x: float,
	telegraph: float,
	erupt_damage: int,
	tick_dmg: int
) -> void:
	_caster = caster
	_player_x = player_x
	_telegraph = maxf(telegraph, 0.1)
	eruption_damage = maxi(erupt_damage, 0)
	tick_damage = maxi(tick_dmg, 0)
	# The gap can never swallow the whole hall: two slots is already 144 px
	# of clear floor between the neighbouring columns.
	safe_gap = minf(safe_gap, spacing * float(safe_slots) + 16.0)


func _ready() -> void:
	# World coordinates: the columns are absolute, so the node sits at the
	# origin and the wizard's root scale can never move them.
	global_position = Vector2.ZERO
	z_index = 4
	# Built here and not in `setup`: the hall bounds need the tree.
	_build_sites()


## Seconds the whole rain lasts — the window the wizard stays invulnerable.
func total_time() -> float:
	var last := _telegraph
	for s in _sites:
		last = maxf(last, float(s["at"]))
	return last + burn_time + FADE_OUT


## One slot per `spacing` px across the hall, minus `safe_slots` of them. The
## gap lands one to two slots away from the player on whichever side has the
## room: far enough that standing still is not the answer, close enough to
## reach inside the warning.
func _build_sites() -> void:
	var left := _hall_left()
	var right := _hall_right()
	var slots: Array[float] = []
	var x := left
	while x <= right:
		slots.append(x)
		x += spacing
	if slots.is_empty():
		slots = [_player_x]
	var count := slots.size()
	var gap := mini(safe_slots, maxi(count - 1, 1))
	var mid := spacing * float(gap - 1) * 0.5
	var reach := randf_range(spacing * 1.2, spacing * 2.6)
	var side := -1.0 if randf() < 0.5 else 1.0
	if _player_x - reach < left + safe_gap * 0.5:
		side = 1.0
	elif _player_x + reach > right - safe_gap * 0.5:
		side = -1.0
	var want := _player_x + side * reach - mid
	var start := clampi(_nearest_index(slots, want), 0, maxi(count - gap, 0))
	_safe_center = slots[start] + mid
	# Erupt outward from the pocket: the fire starts next to the player and
	# walks away from him, so the gap keeps reading as the safe side.
	var danger: Array[float] = []
	for i in count:
		if i >= start and i < start + gap:
			continue
		danger.append(float(slots[i]))
	danger.sort_custom(func(a: float, b: float) -> bool:
		return absf(a - _safe_center) < absf(b - _safe_center))
	for i in danger.size():
		var dx := float(danger[i])
		var dy := _ground_y_at(dx)
		_sites.append({
			"x": dx,
			"y": dy,
			"at": _telegraph + float(i) * stagger,
			"tick": tick_seconds,
			"erupted": false,
			"fire": null,
			"area": _make_area(dx, dy),
		})


## Index of the slot closest to `want`.
func _nearest_index(slots: Array[float], want: float) -> int:
	var best := 0
	var best_d := INF
	for i in slots.size():
		var d := absf(float(slots[i]) - want)
		if d < best_d:
			best_d = d
			best = i
	return best


## One sensor per column: a tall box, so a jump (~41 px) never clears it and
## the gap is the only way out. Physics decides who is standing in it, so the
## hit never depends on where exactly the player's origin sits.
func _make_area(x: float, y: float) -> Area2D:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(half_width * 2.0, column_height)
	shape.shape = rect
	# The node sits on the floor: the box hangs from it, not around it.
	shape.position = Vector2(0.0, -column_height * 0.5)
	area.add_child(shape)
	add_child(area)
	area.global_position = Vector2(x, y)
	return area


func _physics_process(delta: float) -> void:
	_time += delta
	var last := _telegraph
	for s in _sites:
		var at := float(s["at"])
		if not bool(s["erupted"]) and _time >= at:
			_erupt(s)
		if bool(s["erupted"]):
			_tick_column(s, delta)
		last = maxf(last, at)
	if _time >= last + burn_time + FADE_OUT:
		finished.emit()
		queue_free()


## One eruption per column: the flame opens, and the player pays once if he is
## still standing inside it.
func _erupt(s: Dictionary) -> void:
	s["erupted"] = true
	s["tick"] = tick_seconds
	_open_fire(s)
	var player := _player()
	if player == null or not _player_in(s):
		return
	_hit_player(player, eruption_damage, Vector2(float(s["x"]), float(s["y"])))


## While the column burns, standing in it keeps costing health.
func _tick_column(s: Dictionary, delta: float) -> void:
	if tick_damage <= 0:
		return
	if _time - float(s["at"]) >= burn_time:
		return
	s["tick"] = float(s["tick"]) - delta
	if float(s["tick"]) > 0.0:
		return
	s["tick"] = tick_seconds
	var player := _player()
	if player == null or not _player_in(s):
		return
	_hit_player(player, tick_damage, Vector2(float(s["x"]), float(s["y"])))


## Both hits ignore guard and parry: the 7th argument of `take_damage_from`
## is what skips the whole block branch in `player._apply_damage()`.
func _hit_player(player: Node2D, amount: int, at: Vector2) -> void:
	if player.has_method("take_damage_from"):
		var origin := at
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", amount, origin, 0.0, 0.0, 0.0, self, true)
	elif player.has_method("take_damage"):
		player.call("take_damage", amount)


## The recipe column on the slot's floor (world space, so the root's ×2 scale
## never doubles the pixels): a tall narrow box, so the tongues climb it.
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
	fire.play(
		Rect2(x - half_width, y - column_height, half_width * 2.0, column_height),
		burn_time + FADE_OUT,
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
		var at := float(s["at"])
		if _time < at:
			_draw_rune(Vector2(float(s["x"]), float(s["y"])), at, pulse)
		elif s["fire"] == null or not is_instance_valid(s["fire"] as Node):
			_draw_column(s)
	_draw_safe(pulse)


## Pulsing rune plus the embers falling onto it: the mark is how long the
## player has, the falling sparks are where the column will come from.
func _draw_rune(at: Vector2, erupt_at: float, pulse: float) -> void:
	var u := clampf((_time - (erupt_at - _telegraph)) / maxf(_telegraph, 0.01), 0.0, 1.0)
	var ring := _ellipse(half_width * 1.1 * pulse, half_width * 0.5 * pulse)
	ring.append(ring[0])
	draw_polyline(ring, Color(MARK, 0.4 + 0.6 * u), 1.0 + 1.5 * u)
	for e in 3:
		var eu := clampf(u * 1.35 - float(e) * 0.16, 0.0, 1.0)
		if eu <= 0.0:
			continue
		var ex := at.x + (float(e) - 1.0) * 8.0
		var ey := at.y - column_height * 0.9 + column_height * 0.85 * eu
		draw_line(Vector2(ex, ey - 6.0), Vector2(ex, ey), Color(FLAME, 0.35 * eu), 1.0)
		draw_circle(Vector2(ex, ey), 1.5 if e != 1 else 2.0, Color(FLAME_BRIGHT, 0.35 + 0.65 * eu))


## Fallback column while the recipe is off: the same tall shape, drawn cheaply,
## fading over the last second like the recipe does on its own.
func _draw_column(s: Dictionary) -> void:
	var erupted_at := float(s["at"])
	if _time - erupted_at >= burn_time + FADE_OUT:
		return
	var fade := 1.0
	if _time - erupted_at >= burn_time:
		fade = clampf(1.0 - (_time - erupted_at - burn_time) / maxf(FADE_OUT, 0.01), 0.0, 1.0)
	var at := Vector2(float(s["x"]), float(s["y"]))
	for i in 3:
		var cx := at.x + (float(i) - 1.0) * (half_width * 0.55)
		var h := column_height * (0.72 + 0.28 * sin(_time * 9.0 + float(i)))
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(cx - 7.0, at.y - 2.0),
				Vector2(cx + 7.0, at.y - 2.0),
				Vector2(cx, at.y - h),
			]),
			Color(FLAME_BRIGHT if i == 1 else FLAME, fade)
		)
	draw_line(
		Vector2(at.x - half_width, at.y - 1.0),
		Vector2(at.x + half_width, at.y - 1.0),
		Color(FLAME_DEEP, 0.8 * fade),
		2.0
	)


## The gap with no column: a cool ring that breathes while the runes charge,
## so "stand here" reads next to the orange warnings.
func _draw_safe(pulse: float) -> void:
	var u := clampf(_time / maxf(_telegraph, 0.01), 0.0, 1.0)
	var y := _ground_y_at(_safe_center)
	var ring := _ellipse(safe_gap * 0.42 * pulse, safe_gap * 0.16 * pulse)
	ring.append(ring[0])
	var centre := Vector2(_safe_center, y)
	for i in ring.size():
		ring[i] += centre
	draw_polyline(ring, Color(SAFE, 0.35 + 0.55 * u), 1.0 + 1.5 * u)
	for i in 4:
		var t := float(i) / 4.0
		var px := _safe_center + (t - 0.5) * safe_gap * 0.6
		draw_line(
			Vector2(px, y - 3.0 - 4.0 * pulse),
			Vector2(px, y - 9.0 - 4.0 * pulse),
			Color(SAFE, 0.3 + 0.4 * u),
			1.0
		)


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
