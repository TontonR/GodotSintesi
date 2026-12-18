class_name IceCrystal
extends Area2D
## Ice crystal cluster of the frost wizard (T-0196): a floor rune warns the
## spot, then a Sprite Fusion `ice` `crystals` cluster erupts and stays for a
## few seconds. Anyone standing on it when it erupts is frozen; after that,
## touching the crystals only deals damage. A perfect parry shatters it early.

## Seconds the rune is visible before the crystals erupt (the dodge window).
@export var telegraph_time: float = 1.1
## Seconds the crystals stay after erupting.
@export var lifetime: float = 3.0
## Cluster radius (px).
@export var radius: float = 32.0
## Damage of one contact tick after the eruption.
@export var tick_damage: int = 2
## Seconds between two contact ticks.
@export var tick_seconds: float = 0.5
## Visual scale of the Sprite Fusion `crystals` recipe.
@export var visual_size: float = 1.0

const RUNE := Color(0.78, 0.95, 1.0, 0.85)
const RUNE_FILL := Color(0.42, 0.78, 0.98, 0.18)

var _caster: Node2D = null
var _time: float = 0.0
var _tick: float = 0.0
var _opened := false
var _closing := false
## Sprite Fusion `ice` `crystals` recipe (world space) once it erupts.
var _vis: SpriteFusionIce = null


## The wizard only tells it who cast it (for the parry notice and the direction
## of the hit); every value stays in the exports.
func setup(caster: Node2D, damage: int = tick_damage) -> void:
	_caster = caster
	tick_damage = maxi(damage, 0)


func _ready() -> void:
	z_index = 4
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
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
	if not _opened:
		queue_redraw()


## Rune gives way to the crystals and the first test is made right away.
func _open() -> void:
	_opened = true
	_tick = tick_seconds
	var player := _player()
	if player != null and overlaps_body(player) and player.has_method("apply_freeze"):
		player.call("apply_freeze")
	_open_crystals()
	queue_redraw()


## Opens the recipe cluster (Sprite Fusion `ice`, kind `crystals`, MIT) on this
## spot for the whole lifetime.
func _open_crystals() -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_vis = SpriteFusionIce.new()
	host.add_child(_vis)
	_vis.setup_crystals(global_position, visual_size, "shatter", maxf(lifetime - 0.5, 0.1), randi() % 9973 + 1)


## Shatters the crystals, stops the damage and frees the node. Also called
## when the wizard needs the slot for a fourth cluster or dies.
func close_early() -> void:
	if _closing:
		return
	_closing = true
	set_physics_process(false)
	# `monitoring` cannot change inside a physics callback.
	set_deferred("monitoring", false)
	if _vis != null and is_instance_valid(_vis):
		_vis.stop()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)


## Contact damage only: the freeze already happened at the eruption.
func _hit_player() -> void:
	var player := _player()
	if player == null or not overlaps_body(player):
		return
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


func _draw() -> void:
	if _opened or not _vfx_enabled():
		return
	var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
	var pulse := 1.0 + 0.06 * sin(_time * 14.0)
	draw_colored_polygon(_ellipse(radius * 0.9 * pulse, 7.0), Color(RUNE_FILL, RUNE_FILL.a + 0.12 * u))
	var ring := _ellipse(radius * 0.95 * pulse, 7.5)
	ring.append(ring[0])
	draw_polyline(ring, Color(RUNE, 0.5 + 0.5 * u), 1.0 + 2.0 * u)


func _ellipse(radius_x: float, radius_y: float, points: int = 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _connect_player_parry() -> void:
	var player := _player()
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


func _on_player_parried(attacker: Node) -> void:
	if attacker == self:
		close_early()


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
