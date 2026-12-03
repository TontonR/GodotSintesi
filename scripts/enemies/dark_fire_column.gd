class_name dark_fire_column
extends Area2D
## Column of dark fire the boss wizard drops on the player's position. A
## violet rune pulses on the ground while it charges, then the flame erupts
## for one heavy burst and keeps burning for `damage_per_tick` per interval
## until it burns out. A perfect parry against any of its hits snuffs the
## flame early. It never moves, so walking out ends the damage.

## Damage of the eruption itself, dealt once when the flame bursts.
@export var eruption_damage: int = 20
## Damage of one tick while the player stays inside.
@export var damage_per_tick: int = 2
## Seconds between two ticks while the player is inside.
@export var tick_interval: float = 0.5
## Seconds the rune is visible before the eruption (the dodge window).
@export var telegraph_time: float = 0.75
## Seconds the flame stays up after erupting.
@export var burn_time: float = 1.6
## Fraction of the burn a perfect parry leaves behind (0.4 = 60 % shorter).
@export var parry_burn_scale: float = 0.4
## Height of the flame and of its damage area (px).
@export var column_height: float = 96.0
## Width of the flame and of its damage area (px).
@export var column_width: float = 44.0

## Violet base of the flame, cooling down into near-black purple.
const FLAME_BASE := Color(0.85, 0.55, 1.0)
## Body of the flame and colour of the rune.
const FLAME_BODY := Color(0.62, 0.24, 1.0)
## Tip of the flame and colour of the rune fill.
const FLAME_TIP := Color(0.3, 0.07, 0.6)

enum Phase { TELEGRAPH, BURN }

var _phase: Phase = Phase.TELEGRAPH
var _timer: float = 0.0
var _tick_timer: float = 0.0
var _caster: Node2D = null
var _player: Node2D = null
var _inside: bool = false
var _closing: bool = false
## Local Y of the ground, read from the collision shape so the rune and the
## flame sit exactly where the damage box ends.
var _base_y: float = 0.0
var _rune_fill: Polygon2D
var _rune_ring: Line2D
var _tongue: Polygon2D
var _flame: CPUParticles2D
var _pulse: Tween


## Called by the wizard right after instantiating it. Fields only: `_ready()`
## has not run yet when this is called, so nothing here may touch the tree.
func setup(
	erupt: int,
	tick: int,
	caster: Node2D,
	telegraph: float,
	burn: float,
	interval: float
) -> void:
	eruption_damage = maxi(erupt, 0)
	damage_per_tick = maxi(tick, 0)
	_caster = caster
	telegraph_time = maxf(telegraph, 0.05)
	burn_time = maxf(burn, 0.1)
	tick_interval = maxf(interval, 0.05)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_connect_player_parry()
	_base_y = _measure_base()
	_build_rune()
	_build_tongue()
	_build_flame()
	_timer = telegraph_time
	_start_pulse()


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _phase == Phase.TELEGRAPH:
		if _timer <= 0.0:
			_erupt()
		return
	_tick_timer -= delta
	if _tick_timer <= 0.0:
		_tick_timer = tick_interval
		_damage_player(damage_per_tick, 0.1)
	if _timer <= 0.0:
		_burn_out()


# ---------------------------------------------------------------------------
# Telegraph and eruption
# ---------------------------------------------------------------------------

## Swallows the rune in a flash, lights the flame, shakes the camera and
## lands the one-off burst the parry window is aimed at.
func _erupt() -> void:
	_phase = Phase.BURN
	_timer = burn_time
	_tick_timer = tick_interval
	if _pulse:
		_pulse.kill()
	_rune_fill.visible = false
	_rune_ring.visible = false
	_tongue.visible = true
	_tongue.modulate = Color(1.0, 1.0, 1.0, 0.95)
	var tween := create_tween()
	tween.tween_property(_tongue, "modulate", Color(1.0, 1.0, 1.0, 0.32), 0.14)
	_flame.emitting = true
	var fx := _fx()
	if fx:
		fx.call("shake", 2.0, 0.18)
	# The burst lands after `_timer` is set, so a parry can already cut it.
	_damage_player(eruption_damage, 0.15)


## Stops the ticks, lets the last particles drift and frees the node.
func _burn_out() -> void:
	if _closing:
		return
	_closing = true
	set_physics_process(false)
	# 'monitoring' cannot change inside a physics callback.
	set_deferred("monitoring", false)
	_flame.emitting = false
	var tween := create_tween()
	tween.tween_property(_tongue, "modulate:a", 0.0, 0.16)
	tween.tween_interval(_flame.lifetime + 0.1)
	tween.tween_callback(queue_free)


func _start_pulse() -> void:
	_pulse = create_tween()
	_pulse.set_loops()
	var step := maxf(telegraph_time, 0.1) * 0.35
	_pulse.tween_property(_rune_ring, "width", 3.5, step)
	_pulse.tween_property(_rune_ring, "width", 2.0, step)
	_pulse.tween_property(_rune_fill, "color:a", 0.12, step)
	_pulse.tween_property(_rune_fill, "color:a", 0.5, step)


# ---------------------------------------------------------------------------
# Damage and parry
# ---------------------------------------------------------------------------

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player = body
		_inside = true


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_inside = false


## One-connect pattern (same as the wolf): a perfect parry against this
## column is matched back through `attacker == self`.
func _connect_player_parry() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


## The parry snuffs the flame: whatever burn is left is cut to
## `parry_burn_scale` of itself, so a clean guard ends the hazard early.
func _on_player_parried(attacker: Node) -> void:
	if attacker != self or _phase != Phase.BURN or _closing:
		return
	_timer = maxf(_timer * parry_burn_scale, 0.0)


func _damage_player(amount: int, lock: float) -> void:
	if amount <= 0 or not _inside or not is_instance_valid(_player):
		return
	if not overlaps_body(_player):
		return
	var origin := global_position
	if is_instance_valid(_caster):
		origin = _caster.global_position
	# `self` is the attacker (same convention as `demon_fire`): the parry
	# notice then points straight back at this column. The origin stays the
	# wizard so `is_attack_from_front` still reads a real direction.
	if _player.has_method("take_damage_from"):
		_player.take_damage_from(amount, origin, 0.0, lock, 0.0, self)
	elif _player.has_method("take_damage"):
		_player.take_damage(amount)


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


# ---------------------------------------------------------------------------
# Construction
# ---------------------------------------------------------------------------

## Distance from the node origin to the bottom edge of the damage box.
func _measure_base() -> float:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		return shape_node.position.y + (shape_node.shape as RectangleShape2D).size.y * 0.5
	return 0.0


func _build_rune() -> void:
	_rune_fill = Polygon2D.new()
	_rune_fill.polygon = _ellipse(column_width * 0.5, 7.0)
	_rune_fill.color = Color(FLAME_TIP.r, FLAME_TIP.g, FLAME_TIP.b, 0.45)
	_rune_fill.position = Vector2(0.0, _base_y)
	add_child(_rune_fill)

	_rune_ring = Line2D.new()
	_rune_ring.points = _ellipse(column_width * 0.55, 8.0)
	_rune_ring.closed = true
	_rune_ring.width = 2.0
	_rune_ring.default_color = Color(FLAME_BODY.r, FLAME_BODY.g, FLAME_BODY.b, 0.9)
	_rune_ring.position = Vector2(0.0, _base_y)
	add_child(_rune_ring)


## Tapered tongue that stays up for the whole burn as the column's body.
func _build_tongue() -> void:
	var w := column_width * 0.5
	var h := column_height
	_tongue = Polygon2D.new()
	_tongue.polygon = PackedVector2Array([
		Vector2(-w, _base_y),
		Vector2(-w * 0.75, _base_y - h * 0.45),
		Vector2(-w * 0.38, _base_y - h * 0.8),
		Vector2(0.0, _base_y - h),
		Vector2(w * 0.38, _base_y - h * 0.8),
		Vector2(w * 0.75, _base_y - h * 0.45),
		Vector2(w, _base_y),
	])
	_tongue.color = FLAME_BODY
	_tongue.visible = false
	add_child(_tongue)


func _build_flame() -> void:
	_flame = CPUParticles2D.new()
	_flame.texture = _dot_texture()
	_flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_flame.emitting = false
	_flame.amount = 54
	_flame.lifetime = 0.7
	_flame.position = Vector2(0.0, _base_y)
	_flame.direction = Vector2.UP
	_flame.spread = 16.0
	_flame.gravity = Vector2(0.0, -70.0)
	_flame.initial_velocity_min = column_height * 0.7
	_flame.initial_velocity_max = column_height * 1.3
	_flame.scale_amount_min = 1.0
	_flame.scale_amount_max = 2.4
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	ramp.colors = PackedColorArray([FLAME_BASE, FLAME_BODY, FLAME_TIP])
	_flame.color_ramp = ramp
	add_child(_flame)


## Same white pixel `fx` keeps for itself: a 2×2 square, nearest-filtered.
func _dot_texture() -> ImageTexture:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


func _ellipse(radius_x: float, radius_y: float, points: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out
