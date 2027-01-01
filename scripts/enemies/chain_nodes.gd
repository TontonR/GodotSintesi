class_name ChainNodes
extends Node2D
## Chain of electric points of the storm wizard (T-0161): three (four in the
## second phase) spots on the hall floor light up with a ring and rising
## sparks while the chain arcs already jump between them, like the poison
## puddle's bubbles warn before the pool opens. 0.7 s later the chain flashes
## again and every spot bursts, dealing damage. Both the spots (9, radius
## 16 px) and the arcs that link them hurt (`arc_half_width` 8 px around each
## segment); standing on a spot takes only the spot hit. Stepping off the
## rings and the line is the dodge. Everything is drawn in code; the damage
## keeps working with the VFX off.
##
## Live mode (T-0197, sky strike): `setup_live()` starts empty and each
## `add_charge(point)` leaves one more spot on the floor (no arcs yet);
## `connect_chain()` then links them and starts the usual warning and
## discharge.

## Emitted once the chain has fired, with how many spots caught the player.
signal zapped(hits: int)

## Seconds the rings warn before the discharge (the dodge window).
@export var telegraph_time: float = 0.7
## Damage of each spot the player is standing on, and of the arc under the feet.
@export var damage: int = 9
## Radius (px) of a spot.
@export var radius: float = 16.0
## Half width (px) of the electric arcs between consecutive spots: the feet
## inside that band at discharge take one arc hit (the same `damage`).
@export var arc_half_width: float = 8.0
## Seconds the burnt rings stay fading after the strike.
@export var fade_time: float = 0.25

## Palette of the telegraph and the burns.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
## Player origin sits ~27 px above its feet; the rings are on the floor.
const FEET_OFFSET := 27.0

var _points := PackedVector2Array()
var _caster: Node2D
var _age := 0.0
var _struck := false
## Chain arcs visible during the telegraph and re-triggered on the hit.
var _chain: SpriteFusionLightning
## Live charge mode (T-0197): points arrive one by one and only link on
## `connect_chain()`.
var _live := false
var _connected := true
var _connected_age := 0.0
## Age at which each point was placed, so its sparks start when it appears.
var _point_born := PackedFloat32Array()


## Called by the wizard before adding the node: world-space spots on the floor,
## the damage of the cast and its warning time.
func setup(caster: Node2D, points: PackedVector2Array, hit_damage: int = 9, warning: float = 0.7) -> void:
	_caster = caster
	_points = points
	damage = hit_damage
	telegraph_time = maxf(warning, 0.1)
	_live = false
	_connected = true
	_connected_age = 0.0
	_point_born = PackedFloat32Array()
	for _p in _points:
		_point_born.append(0.0)


## Live charge mode (T-0197): no points yet; the wizard adds charges as the
## sky bolts land and calls `connect_chain()` when the last one is down.
func setup_live(caster: Node2D, hit_damage: int = 9, warning: float = 0.7) -> void:
	_caster = caster
	_points = PackedVector2Array()
	_point_born = PackedFloat32Array()
	damage = hit_damage
	telegraph_time = maxf(warning, 0.1)
	_live = true
	_connected = false
	_connected_age = 0.0


## Adds one charge on the floor (live mode). Charges closer than 12 px share
## the same spot, so a stacked bolt never multi-hits one point.
func add_charge(point: Vector2) -> void:
	if not _live:
		return
	for p in _points:
		if p.distance_to(point) < 12.0:
			return
	_points.append(point)
	_point_born.append(_age)


## Links every charge with the chain arcs and starts the warning window.
func connect_chain() -> void:
	if not _live or _connected:
		return
	_connected = true
	_connected_age = _age
	_start_chain(telegraph_time + 0.35)


func _ready() -> void:
	# Above the floor decor, below the enemies and the player.
	z_index = 4
	set_process(true)
	# In live mode the arcs wait for `connect_chain()`.
	if _connected:
		_start_chain(telegraph_time + 0.35)


func _process(delta: float) -> void:
	_age += delta
	var warn_age := _age - _connected_age
	if _connected and not _struck and warn_age >= telegraph_time:
		_strike()
	if _struck and warn_age >= telegraph_time + fade_time:
		queue_free()
		return
	queue_redraw()


# ---------------------------------------------------------------------------
# Discharge
# ---------------------------------------------------------------------------

func _strike() -> void:
	Sfx.play("lightning_zap", randf_range(0.95, 1.05))
	_struck = true
	var hits := _hit_player()
	_burst_spots()
	# The same chain flashes again on the hit, together with the impacts.
	if _chain != null and is_instance_valid(_chain):
		_chain.play_chain(_points, 0.45)
	zapped.emit(hits)


## One hit per spot under the player's feet, plus one hit when the feet cross
## an arc between spots and no spot already caught the player (no double hit).
## Guard, parry and i-frames still absorb it through `take_damage_from`, but
## the hit counts as landed.
func _hit_player() -> int:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return 0
	var feet: Vector2 = player.global_position + Vector2(0.0, FEET_OFFSET)
	var hits := 0
	for point in _points:
		if feet.distance_to(point) > radius + 4.0:
			continue
		hits += 1
		_hurt_player(player, point)
	if hits == 0:
		var arc_point := _arc_point_under(feet)
		if arc_point != Vector2.INF:
			hits += 1
			_hurt_player(player, arc_point)
	return hits


func _hurt_player(player: Node2D, origin: Vector2) -> void:
	if is_instance_valid(_caster):
		origin = _caster.global_position
	if player.has_method("take_damage_from"):
		player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


## Closest point of the link under `feet` within `arc_half_width`, or
## Vector2.INF when the feet are not on any arc.
func _arc_point_under(feet: Vector2) -> Vector2:
	var best := Vector2.INF
	var best_dist := arc_half_width
	for i in range(_points.size() - 1):
		var a := _points[i]
		var b := _points[i + 1]
		var ab := b - a
		var t := 0.0
		if ab.length_squared() > 0.0001:
			t = clampf((feet - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var closest := a + ab * t
		var dist := feet.distance_to(closest)
		if dist <= best_dist:
			best_dist = dist
			best = closest
	return best


## Creates (or restarts) the chain arcs on the arena, in world space, so they
## outlive this node. `seconds` is how long they flicker before fading.
func _start_chain(seconds: float) -> void:
	if not _vfx_enabled() or _points.size() < 2:
		return
	var parent := get_parent()
	if parent == null:
		return
	if _chain == null or not is_instance_valid(_chain):
		_chain = SpriteFusionLightning.new()
		_chain.name = "Chain"
		parent.add_child(_chain)
	_chain.play_chain(_points, seconds)


## An impact on each spot (the chain itself is already alive).
func _burst_spots() -> void:
	if not _vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	for point in _points:
		var impact := SpriteFusionLightning.new()
		parent.add_child(impact)
		impact.play_impact(point, 0.9, 0.0)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	if not _vfx_enabled():
		return
	if _struck:
		_draw_burns()
		return
	var warn_age := _age - _connected_age
	var u := clampf(warn_age / maxf(telegraph_time, 0.01), 0.0, 1.0)
	# Charges waiting for the chain read as already lit spots.
	if not _connected:
		u = 0.35
	var pulse := 1.0 + 0.08 * sin(_age * 17.0)
	for i in _points.size():
		var point := _points[i]
		var born := _point_born[i] if i < _point_born.size() else 0.0
		var local_age := _age - born
		var at := point - global_position
		var ring := _ellipse(radius * 0.95 * pulse, radius * 0.42)
		draw_colored_polygon(ring, Color(MID, 0.08 + 0.14 * u))
		var outline := ring.duplicate()
		outline.append(ring[0])
		draw_polyline(outline, Color(LIGHT, 0.35 + 0.55 * u), 1.0 + 1.5 * u, false)
		# Sparks climbing inside the ring: three per spot, out of phase.
		for j in 3:
			var phase := fmod(local_age * 1.9 + float(j) / 3.0 + point.x * 0.01, 1.0)
			var drift := sin(phase * TAU + float(j) * 2.1) * radius * 0.4
			var spark := Vector2(drift, -phase * 26.0)
			draw_rect(Rect2((at + spark).round(), Vector2(1.0, 2.0)), Color(CORE, 0.75 * (1.0 - phase)))
		# Core dot, so a spot reads even with the ring lost behind a sprite.
		draw_rect(Rect2((at + Vector2(-1.0, -1.0)).round(), Vector2(2.0, 1.0)), Color(CORE, 0.5 + 0.5 * u))


func _draw_burns() -> void:
	var k := clampf(((_age - _connected_age) - telegraph_time) / maxf(fade_time, 0.01), 0.0, 1.0)
	for point in _points:
		var at := point - global_position
		var ring := _ellipse(radius * (1.0 + 0.6 * k), radius * (0.42 + 0.25 * k))
		var outline := ring.duplicate()
		outline.append(ring[0])
		draw_polyline(outline, Color(MID, 0.6 * (1.0 - k)), 1.0, false)
		draw_circle(at, radius * 0.5 * (1.0 - k), Color(LIGHT, 0.25 * (1.0 - k)), true, -1.0, false)


## Flat ellipse of `points` samples lying on the floor.
func _ellipse(radius_x: float, radius_y: float, points: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("lightning_vfx_enabled"):
		return true
	return bool(fx.call("lightning_vfx_enabled"))
