class_name LightningStrike
extends Node2D
## Sky strike of the storm wizard (T-0184): one spot on the hall floor warns
## with a ring and rising sparks for `telegraph_time` seconds while the storm
## cloud of the Sprite Fusion `lightning` recipe's `strike` kind gathers over
## one bolt: the wizard's sky strike sequences three of them at three saved
## spots, each telegraphed by a ring on the hall floor and landing with its own
## impact, scorch mark and crawling arcs. Only the spot hurts (radius 22 px):
## walking out of the ring is the whole dodge. The warning is drawn in code; the
## strike is SpriteFusionLightning.

## Emitted once the bolt has landed, with how many times it caught the player.
signal struck(hits: int)

## Seconds the ring warns before the bolt lands (the dodge window).
@export var telegraph_time: float = 0.2
## Damage of the strike.
@export var damage: int = 14
## Radius (px) of the spot.
@export var radius: float = 22.0
## Seconds the burnt ring stays fading after the strike.
@export var fade_time: float = 0.25

## Palette of the telegraph ring and the burns.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
## Player origin sits ~27 px above its feet; the ring is on the floor.
const FEET_OFFSET := 27.0

var _point := Vector2.ZERO
var _caster: Node2D
var _age := 0.0
var _struck := false


## Called by the wizard before adding the node: world-space spot on the floor,
## the damage of the cast, its warning time and the hit radius.
func setup(caster: Node2D, point: Vector2, hit_damage: int = 14, warning: float = 0.2, hit_radius: float = 22.0) -> void:
	_caster = caster
	_point = point
	damage = hit_damage
	telegraph_time = maxf(warning, 0.1)
	radius = hit_radius


func _ready() -> void:
	# Above the floor decor, below the enemies and the player.
	z_index = 4
	set_process(true)
	# The cloud and the leader start with the ring, so the first bolt lands
	# exactly when the ring closes and the damage is applied.
	_play_strike()


func _process(delta: float) -> void:
	_age += delta
	if not _struck and _age >= telegraph_time:
		_strike()
	if _struck and _age >= telegraph_time + fade_time:
		queue_free()
		return
	queue_redraw()


# ---------------------------------------------------------------------------
# Discharge
# ---------------------------------------------------------------------------

func _strike() -> void:
	Sfx.play("lightning_strike", randf_range(0.95, 1.05))
	_struck = true
	var hits := _hit_player()
	struck.emit(hits)


## One hit if the player's feet are on the spot. Guard, parry and i-frames
## still absorb it through `take_damage_from`.
func _hit_player() -> int:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return 0
	var feet: Vector2 = player.global_position + Vector2(0.0, FEET_OFFSET)
	if feet.distance_to(_point) > radius + 4.0:
		return 0
	var origin := _point
	if is_instance_valid(_caster):
		origin = _caster.global_position
	if player.has_method("take_damage_from"):
		player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)
	return 1


## The visual runs on its own node in world space and frees itself; the first
## bolt lands at `telegraph_time`, the same instant the ring closes.
func _play_strike() -> void:
	if not _vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	var strike := SpriteFusionLightning.new()
	parent.add_child(strike)
	# One bolt per saved spot: the wizard's cast sequences three of them, and the
	# persistent sky ceiling already draws the storm cloud.
	strike.play_strike(_point, telegraph_time, 0, 1, false)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	if not _vfx_enabled():
		return
	if _struck:
		_draw_burns()
		return
	var u := clampf(_age / maxf(telegraph_time, 0.01), 0.0, 1.0)
	var pulse := 1.0 + 0.08 * sin(_age * 17.0)
	var at := _point - global_position
	var ring := _ellipse(radius * 0.95 * pulse, radius * 0.42)
	draw_colored_polygon(ring, Color(MID, 0.08 + 0.14 * u))
	var outline := ring.duplicate()
	outline.append(ring[0])
	draw_polyline(outline, Color(LIGHT, 0.35 + 0.55 * u), 1.0 + 1.5 * u, false)
	# Sparks climbing inside the ring: three, out of phase.
	for i in 3:
		var phase := fmod(_age * 1.9 + float(i) / 3.0 + _point.x * 0.01, 1.0)
		var drift := sin(phase * TAU + float(i) * 2.1) * radius * 0.4
		var spark := Vector2(drift, -phase * 26.0)
		draw_rect(Rect2((at + spark).round(), Vector2(1.0, 2.0)), Color(CORE, 0.75 * (1.0 - phase)))
	# Core dot, so the spot reads even with the ring lost behind a sprite.
	draw_rect(Rect2((at + Vector2(-1.0, -1.0)).round(), Vector2(2.0, 1.0)), Color(CORE, 0.5 + 0.5 * u))


func _draw_burns() -> void:
	var k := clampf((_age - telegraph_time) / maxf(fade_time, 0.01), 0.0, 1.0)
	var at := _point - global_position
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
