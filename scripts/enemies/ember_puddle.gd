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
	# Flat floor band: the recipe tongues rise from the top of the box, so a
	# tall box made the patch hover at chest height. 4 px at the floor line
	# keeps the coals grounded and lets the flames climb from the ground.
	var patch := Rect2(global_position.x - radius, global_position.y - 4.0, radius * 2.0, 4.0)
	_fire.play(patch, lifetime, 1.2, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)
	# Ignition puff so the opening of the patch is never a silent pop.
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("_burst"):
		fx.call("_burst", global_position + Vector2(0.0, -10.0), Color(1.0, 0.6, 0.2), 12, 120.0, 0.4, 1.2, 160.0, 3.0)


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
	var applied := false
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		applied = bool(player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self))
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)
		applied = true
	if applied and player.has_method("show_burn_fx"):
		player.call("show_burn_fx", 1.4)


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
	var pulse := 1.0 + 0.05 * sin(_time * 14.0)
	var bright := 0.55 + 0.45 * u
	var core := Color(1.0, 0.93, 0.55)
	draw_colored_polygon(_ellipse(radius * 0.92 * pulse, 7.5), Color(RUNE_FILL, RUNE_FILL.a + 0.16 * u))
	# Outer and inner ellipses with rotating spokes: the same seal language as
	# the flame pillars, so the puddle never hides against the desert floor.
	var outer := _ellipse(radius * pulse, 8.0)
	outer.append(outer[0])
	draw_polyline(outer, Color(RUNE, 0.55 + 0.45 * u), 1.5 + 1.5 * u)
	var inner := _ellipse(radius * 0.56, 4.5)
	inner.append(inner[0])
	draw_polyline(inner, Color(core, 0.55 + 0.4 * bright), 1.0 + 1.0 * u)
	var closing := _ellipse(radius * lerpf(1.7, 1.0, u), lerpf(13.0, 8.0, u))
	closing.append(closing[0])
	draw_polyline(closing, Color(RUNE, 0.3 + 0.4 * u), 1.0)
	for i in 8:
		var a := TAU * float(i) / 8.0 + _time * 1.2
		var p0 := Vector2(cos(a) * radius * 0.62, sin(a) * 4.9)
		var p1 := Vector2(cos(a) * radius * 0.9, sin(a) * 7.2)
		if i % 2 == 0:
			draw_line(p0, p1, Color(RUNE, 0.5 + 0.4 * u), 2.0)
		else:
			draw_rect(Rect2(roundf(p1.x / 2.0) * 2.0 - 1.0, roundf(p1.y / 2.0) * 2.0 - 1.0, 2.0, 2.0), Color(core, 0.55 + 0.4 * u))
	# Rising sparks around the marked spot.
	for i in 7:
		var phase := fmod(float(i) * 0.17 + _time * 1.3, 1.0)
		var sx := sin(float(i) * 2.1 + _time * 2.6) * radius * 0.8
		var sy := -phase * 42.0
		var a2 := (1.0 - phase) * (0.45 + 0.45 * u)
		if a2 <= 0.08:
			continue
		draw_rect(Rect2(roundf(sx / 2.0) * 2.0 - 1.0, roundf(sy / 2.0) * 2.0 - 1.0, 2.0, 2.0), Color(RUNE if i % 3 else core, a2))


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
