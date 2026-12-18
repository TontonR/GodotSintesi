class_name FireWall
extends Area2D
## Sweeping fire wall of the fire wizard (T-0173): a burning line ignites at
## one edge of the hall and the front sweeps to the other side. The flames are
## Sprite Fusion's `fire` recipe (`SpriteFusionFire`, MIT, `fire.ts`) on a
## narrow box that follows the front, so tongues, embers and smoke trail with
## it. The front is only `height` px tall and a jump reaches ~41 px, so a
## timed jump clears it; anything it runs over takes one hit.
##
## The recipe is gated by the *Elemental boss effects* toggle, but the drawn
## telegraph and the fallback front are not: this attack moves, so it has to
## stay readable with the VFX off.

## Seconds the burning line warns before the front starts moving.
@export var telegraph_time: float = 0.7
## Sweep speed in px/s.
@export var speed: float = 150.0
## Damage of the single hit.
@export var damage: int = 12
## Height (px) the flames reach above the floor: under the jump apex (~41 px)
## on purpose, so the hitbox is shorter than the tongues drawn over it.
@export var height: float = 30.0
## Half width (px) of the front's hitbox.
@export var half_width: float = 26.0

## Flame colours of the drawn telegraph and of the fallback front.
const FLAME := Color(1.0, 0.54, 0.16)
const FLAME_BRIGHT := Color(1.0, 0.89, 0.42)
const FLAME_DEEP := Color(0.85, 0.16, 0.1)

var _caster: Node2D = null
var _from_x := 0.0
var _to_x := 0.0
var _ground_y := 0.0
var _dir := 1.0
var _time := 0.0
var _x := 0.0
var _started := false
var _finished := false
var _finish_time := 0.0
var _hit_done := false
var _fire: SpriteFusionFire = null


func setup(
	caster: Node2D,
	from_x: float,
	to_x: float,
	ground_y: float,
	wall_damage: int,
	wall_telegraph: float,
	wall_speed: float
) -> void:
	_caster = caster
	_from_x = from_x
	_to_x = to_x
	_ground_y = ground_y
	_x = from_x
	_dir = 1.0 if _to_x >= _from_x else -1.0
	damage = maxi(wall_damage, 0)
	telegraph_time = maxf(wall_telegraph, 0.1)
	speed = maxf(wall_speed, 10.0)


func _ready() -> void:
	z_index = 4
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(half_width * 2.0, height)
	shape.shape = rect
	# The node sits on the floor: the box hangs from it, not around it.
	shape.position = Vector2(0.0, -height / 2.0)
	add_child(shape)
	global_position = Vector2(_x, _ground_y)


func _physics_process(delta: float) -> void:
	_time += delta
	if _finished:
		# Idle at the far wall while the flames die down (the recipe follows
		# this node, so freeing it now would pop them away).
		if _time >= _finish_time + 1.3:
			queue_free()
		return
	if not _started:
		if _time >= telegraph_time:
			_started = true
			_open_fire()
		return
	_x += _dir * speed * delta
	global_position.x = _x
	if (_dir > 0.0 and _x >= _to_x) or (_dir < 0.0 and _x <= _to_x):
		_finish()
		return
	_try_hit()


func _process(_delta: float) -> void:
	queue_redraw()


## Starts the recipe fire on the front's box. The node follows the wall, so
## `fire.ts` keeps burning exactly where the front is standing.
func _open_fire() -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_fire = SpriteFusionFire.new()
	host.add_child(_fire)
	# The box is the hitbox (30 px, still cleared by a timed jump); `fire_size`
	# is what grew in T-0185, so the tongues, licks, embers and smoke climb
	# ~70 % higher than the line they burn on.
	var box := Rect2(-half_width, -height, half_width * 2.0, height)
	_fire.play(box, 9999.0, 1.7, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1, self)


## One hit per sweep: the player either clears the front or pays for it once.
func _try_hit() -> void:
	if _hit_done:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not overlaps_body(player):
		return
	_hit_done = true
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", damage, origin, 0.1, 0.0, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


## The front reached the far wall: stop hitting, let the flames it left behind
## die down where they stand, and only then let go of the node.
func _finish() -> void:
	_finished = true
	_finish_time = _time
	monitoring = false
	if _fire != null and is_instance_valid(_fire):
		_fire.stop()


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 12.0)
	if not _started:
		# Telegraph: the path across the floor and the edge that ignites.
		var path := _to_x - _from_x
		draw_line(Vector2.ZERO, Vector2(path, 0.0), Color(FLAME, 0.25 + 0.3 * pulse), 2.0)
		var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
		draw_line(Vector2.ZERO, Vector2(0.0, -(height + 8.0) * u), FLAME_BRIGHT, 3.0)
		for i in 5:
			var t := float(i) / 5.0
			draw_circle(Vector2(path * t, -2.0 - 3.0 * pulse * float(i % 2)), 1.5, Color(FLAME, 0.6))
		return
	if _fire != null and is_instance_valid(_fire):
		return
	# Fallback front while the recipe is off: the same shape, drawn cheaply,
	# fading over the last second like the recipe does on its own.
	var fade := 1.0
	if _finished:
		fade = clampf(1.0 - (_time - _finish_time) / 1.3, 0.0, 1.0)
	draw_rect(Rect2(-half_width, -height, half_width * 2.0, height), Color(FLAME, 0.85 * fade))
	for i in 3:
		var cx := -half_width + (half_width * 2.0) * (float(i) + 0.5) / 3.0
		var h := height * (1.0 + 0.35 * sin(_time * 9.0 + float(i)))
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(cx - 6.0, -height + 2.0),
				Vector2(cx + 6.0, -height + 2.0),
				Vector2(cx, -height - h * 0.6 - 8.0),
			]),
			Color(FLAME_BRIGHT if i == 1 else FLAME, fade)
		)
	draw_line(
		Vector2(-half_width, -1.0),
		Vector2(half_width, -1.0),
		Color(FLAME_DEEP, fade),
		2.0
	)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
