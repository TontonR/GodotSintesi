class_name EmberPuddle
extends Area2D
## Ember puddle of the fire wizard (T-0163): a rune warns the spot, then a
## patch of coals burns for a couple of seconds. Every tick is direct damage
## (no burn state on the player) and a perfect parry snuffs it early.
## Everything is drawn in code.

## Seconds the rune is visible before the coals open (the dodge window).
@export var telegraph_time: float = 0.6
## Seconds the coals deal damage after opening.
@export var lifetime: float = 2.2
## Pool radius (px).
@export var radius: float = 30.0
## Damage of one tick inside.
@export var tick_damage: int = 1
## Seconds between two ticks.
@export var tick_seconds: float = 0.45

const RUNE := Color(1.0, 0.71, 0.33, 0.85)
const RUNE_FILL := Color(0.95, 0.42, 0.16, 0.18)

var _caster: Node2D = null
var _time: float = 0.0
var _tick: float = 0.0
var _opened := false
var _closing := false
## Burning patch from Sprite Fusion's `fire` recipe (world space).
var _fire: SpriteFusionFire = null


func setup(caster: Node2D, damage: int) -> void:
	_caster = caster
	tick_damage = maxi(damage, 0)


func _ready() -> void:
	# Above the floor decor, below the player and the enemies.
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
			_opened = true
			_tick = tick_seconds
			_open_fire()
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


## Starts the recipe fire on the ground patch. `fire.ts` owns the heat,
## tongues, embers and smoke; the node lives in world space under the arena.
func _open_fire() -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_fire = SpriteFusionFire.new()
	host.add_child(_fire)
	# Same treatment as the rain patch (T-0185): a 30 px box and `fire_size`
	# 1.5, so the coals the shuttle leaves behind actually read.
	var patch := Rect2(global_position.x - radius, global_position.y - 30.0, radius * 2.0, 32.0)
	_fire.play(patch, lifetime, 1.5, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)


## Fades out and frees the node; also used when the parry cuts it short.
func close_early() -> void:
	if _closing:
		return
	_closing = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	if _fire != null and is_instance_valid(_fire):
		_fire.stop()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not overlaps_body(player):
		return
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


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


func _draw() -> void:
	if not _vfx_enabled() or _opened:
		return
	var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
	var pulse := 1.0 + 0.06 * sin(_time * 14.0)
	draw_colored_polygon(_ellipse(radius * 0.9 * pulse, 7.0), Color(RUNE_FILL, RUNE_FILL.a + 0.12 * u))
	var ring := _ellipse(radius * 0.95 * pulse, 7.5)
	ring.append(ring[0])
	draw_polyline(ring, Color(RUNE, 0.5 + 0.5 * u), 1.0 + 2.0 * u)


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
