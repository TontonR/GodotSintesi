class_name ElectricBeam
extends Node2D
## Horizontal electric beam of the storm wizard (T-0161): a thin line at the
## player's chest height warns for 0.7 s, then the ray fires for 0.3 s across a
## stretch of the arena. It is dodged by jumping (the jump lifts the body over
## the line) or by walking out of the stretch. The two ground anchors burst at
## the start and at the end, so the impact marks where the danger was.
## The warning, the beam and the anchors are drawn in code.

## Emitted when the beam has fired and its window is over.
signal finished

## Damage of a body caught by the ray.
@export var damage: int = 14
## Seconds the thin line warns before firing.
@export var telegraph_time: float = 0.7
## Seconds the ray is on.
@export var active_time: float = 0.3
## Seconds the burnt anchors stay before the node frees itself.
@export var fade_time: float = 0.22
## Half height (px) of the ray, for the drawing; the hit test uses the body.
@export var half_height: float = 8.0

const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
const NIGHT := Color(0.165, 0.106, 0.471)
## Player body above its origin and below it (origin is ~27 px over the feet).
const BODY_ABOVE := 16.0
const BODY_BELOW := 27.0

## Ground anchors, in world coordinates; the node itself stays at the origin.
var _from := Vector2.ZERO
var _to := Vector2.ZERO
## World Y of the ray: the player's chest when the cast was picked.
var _level_y := 0.0
var _caster: Node2D
var _age := 0.0
var _fired := false
var _ended := false


func setup(
	from: Vector2,
	to: Vector2,
	level_y: float,
	hit_damage: int = 14,
	warning: float = 0.7,
	active: float = 0.3,
	caster: Node2D = null
) -> void:
	_from = from
	_to = to
	_level_y = level_y
	damage = hit_damage
	telegraph_time = maxf(warning, 0.1)
	active_time = maxf(active, 0.05)
	_caster = caster


func _ready() -> void:
	z_index = 5
	set_process(true)


func _process(delta: float) -> void:
	_age += delta
	if not _fired and _age >= telegraph_time:
		_fire()
	if _fired and not _ended and _age >= telegraph_time + active_time:
		_ended = true
		_burst_anchors(0.6)
		finished.emit()
	if _age >= telegraph_time + active_time + fade_time:
		queue_free()
		return
	queue_redraw()


# ---------------------------------------------------------------------------
# Fire
# ---------------------------------------------------------------------------

func _fire() -> void:
	_fired = true
	_hit_player()
	_burst_anchors(1.0)
	var parent := get_parent()
	if parent != null and _vfx_enabled():
		var beam := SpriteFusionEnergy.new()
		parent.add_child(beam)
		beam.play_beam(Vector2(_from.x, _level_y), Vector2(_to.x, _level_y), active_time, half_height * 1.1)
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", 1.1, 0.1)


## The ray hurts once, inside its stretch and at body height: a jump clears it.
func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var x := player.global_position.x
	var left := minf(_from.x, _to.x)
	var right := maxf(_from.x, _to.x)
	if x < left - 2.0 or x > right + 2.0:
		return
	if _level_y < player.global_position.y - BODY_ABOVE:
		return
	if _level_y > player.global_position.y + BODY_BELOW:
		return
	var origin := Vector2(x, _level_y)
	if is_instance_valid(_caster):
		origin = _caster.global_position
	if player.has_method("take_damage_from"):
		player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


## Ground bursts on both ends, scaled down for the closing pair.
func _burst_anchors(size: float) -> void:
	if not _vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	for at in [_from, _to]:
		var impact := SpriteFusionLightning.new()
		parent.add_child(impact)
		impact.play_impact(at, size)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	if not _vfx_enabled():
		return
	if _fired:
		return
	var u := clampf(_age / maxf(telegraph_time, 0.01), 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(_age * 20.0)
	var from := Vector2(minf(_from.x, _to.x), _level_y)
	var to := Vector2(maxf(_from.x, _to.x), _level_y)
	# Thin line at chest height: dashed, so it never looks like an attack yet.
	var x := from.x
	while x <= to.x:
		var length := minf(7.0, to.x - x)
		draw_rect(Rect2(Vector2(x, from.y).round(), Vector2(length, 1.0)), Color(LIGHT, 0.35 + 0.45 * u))
		draw_rect(Rect2(Vector2(x, from.y - 1.0).round(), Vector2(length, 1.0)), Color(NIGHT, 0.25 + 0.25 * u))
		x += 12.0
	# Ground ticks under the line, charged with the warning.
	x = from.x
	while x <= to.x:
		var tick := 1.0 + 3.0 * u
		draw_rect(Rect2(Vector2(x, _from.y - tick - 1.0).round(), Vector2(1.0, tick)), Color(CORE, 0.4 + 0.5 * pulse))
		x += 26.0
	# Anchor runes on the floor at both ends.
	for at in [_from, _to]:
		var ring := _ellipse(10.0 + 2.0 * u, 4.5 + 1.0 * u)
		var outline := ring.duplicate()
		outline.append(ring[0])
		draw_polyline(outline, Color(MID, 0.5 + 0.45 * u), 1.0 + u, false)
		draw_rect(Rect2((at + Vector2(-1.0, -1.0)).round(), Vector2(2.0, 1.0)), Color(CORE, 0.6 + 0.4 * pulse))


func _ellipse(radius_x: float, radius_y: float, points: int = 18) -> PackedVector2Array:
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
