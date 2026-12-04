class_name PoisonPuddle
extends Area2D
## Poison puddle of the poison wizard (T-0152): a rune telegraphs the spot,
## then a bubbling pool stays for a few seconds poisoning and slowing whoever
## stands inside. Everything is drawn in code (no texture), the damage keeps
## working with the poison VFX off and a perfect parry snuffs it early.

## Seconds the rune is visible before the pool opens (the dodge window).
@export var telegraph_time: float = 0.6
## Seconds the pool deals damage after opening.
@export var lifetime: float = 3.0
## Pool radius (px).
@export var radius: float = 34.0
## Damage of one tick inside.
@export var tick_damage: int = 2
## Seconds between two ticks.
@export var tick_seconds: float = 0.5
## Poison left by each tick (dps and seconds).
@export var poison_dps: float = 2.0
@export var poison_seconds: float = 3.0
## Movement multiplier while inside (0.8 = 20 % slower).
@export var slow_multiplier: float = 0.8
## Seconds the slow lasts; every tick renews it, so walking out clears it.
@export var slow_seconds: float = 0.3

## Body of the pool, the lighter centre and the telegraph ring.
const GAS := Color(0.36, 0.72, 0.2, 0.3)
const GAS_CORE := Color(0.52, 0.9, 0.3, 0.26)
const RING := Color(0.64, 0.96, 0.36, 0.9)
const RING_FILL := Color(0.36, 0.72, 0.2, 0.14)
## Bubbles that rise while the pool is open.
const BUBBLE_BRIGHT := Color(0.76, 1.0, 0.5)
const BUBBLE_DARK := Color(0.34, 0.68, 0.16)

var _caster: Node2D = null
var _time: float = 0.0
var _tick: float = 0.0
var _opened := false
var _closing := false
## Irregular outline, built once so the pool never "boils" into a circle.
var _outline: PackedVector2Array
var _bubbles: CPUParticles2D


## The wizard only tells it who cast it (for the parry notice and the direction
## of the hit); every value stays in the exports.
func setup(caster: Node2D) -> void:
	_caster = caster


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	_outline = _blob(radius)
	_build_bubbles()
	_connect_player_parry()


func _physics_process(delta: float) -> void:
	_time += delta
	if not _opened:
		if _time >= telegraph_time:
			_open()
		return
	if _time - telegraph_time >= lifetime:
		close_early()
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = tick_seconds
	_hit_player()


func _process(_delta: float) -> void:
	queue_redraw()


## Rune gives way to the pool: bubbles start, the camera gets a small push and
## the first tick is queued right away.
func _open() -> void:
	_opened = true
	_tick = tick_seconds
	_bubbles.emitting = _vfx_enabled()
	var fx := _fx()
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position, 0.0)
	queue_redraw()


## Stops the damage, lets the last bubbles drift and frees the node. Also called
## when the wizard needs the slot for a fourth puddle.
func close_early() -> void:
	if _closing:
		return
	_closing = true
	set_physics_process(false)
	# `monitoring` cannot change inside a physics callback.
	set_deferred("monitoring", false)
	_bubbles.emitting = false
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_interval(_bubbles.lifetime * 0.6)
	tween.tween_callback(queue_free)


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not overlaps_body(player):
		return
	if player.has_method("apply_poison"):
		player.call("apply_poison", poison_dps, poison_seconds)
	if player.has_method("apply_slow"):
		player.call("apply_slow", slow_multiplier, slow_seconds)
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


## Stops the hazard when a perfect parry lands against this puddle.
func _connect_player_parry() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


func _on_player_parried(attacker: Node) -> void:
	if attacker == self:
		close_early()


# ---------------------------------------------------------------------------
# Drawing (no textures: the rune, the pool and the bubbles are code)
# ---------------------------------------------------------------------------

func _draw() -> void:
	if not _vfx_enabled():
		return
	if not _opened:
		# Telegraph: ellipse rune whose ring thickens as the pool is about to open.
		var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
		var pulse := 1.0 + 0.08 * sin(_time * 12.0)
		draw_colored_polygon(_ellipse(radius * 0.9 * pulse, 8.0), Color(RING_FILL, RING_FILL.a + 0.12 * u))
		var ring := _ellipse(radius * 0.95 * pulse, 8.5)
		ring.append(ring[0])
		draw_polyline(ring, Color(RING, 0.5 + 0.5 * u), 1.0 + 2.0 * u)
		return
	# Open pool: irregular body, lighter centre and a bright rim.
	draw_colored_polygon(_outline, GAS)
	draw_colored_polygon(_blob(radius * 0.58), GAS_CORE)
	var rim := _outline.duplicate()
	rim.append(rim[0])
	draw_polyline(rim, Color(RING, 0.35), 1.0)


func _build_bubbles() -> void:
	_bubbles = CPUParticles2D.new()
	_bubbles.texture = _dot_texture()
	_bubbles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bubbles.emitting = false
	_bubbles.amount = 14
	_bubbles.lifetime = 0.9
	_bubbles.position = Vector2(0.0, 2.0)
	_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_bubbles.emission_rect_extents = Vector2(radius * 0.7, 2.0)
	_bubbles.direction = Vector2.UP
	_bubbles.spread = 60.0
	_bubbles.gravity = Vector2(0.0, -40.0)
	_bubbles.initial_velocity_min = 8.0
	_bubbles.initial_velocity_max = 24.0
	_bubbles.scale_amount_min = 0.4
	_bubbles.scale_amount_max = 1.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([BUBBLE_BRIGHT, BUBBLE_DARK])
	_bubbles.color_ramp = ramp
	add_child(_bubbles)


## Same white pixel the other FX keep for themselves: a 2×2 square.
func _dot_texture() -> ImageTexture:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


## Irregular closed-ish outline: a circle pushed in and out by a fixed sine of
## the angle, so the pool has a readable organic edge without a texture.
func _blob(radius_px: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var count := 24
	for i in count:
		var angle := TAU * float(i) / float(count)
		var wobble := 1.0 + 0.11 * sin(angle * 3.0 + 0.7) + 0.06 * sin(angle * 5.0 - 1.3)
		points.append(Vector2(cos(angle) * radius_px * wobble, sin(angle) * radius_px * 0.42 * wobble))
	return points


func _ellipse(radius_x: float, radius_y: float, points: int = 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


func _vfx_enabled() -> bool:
	var fx := _fx()
	if fx == null or not fx.has_method("poison_vfx_enabled"):
		return true
	return bool(fx.call("poison_vfx_enabled"))
