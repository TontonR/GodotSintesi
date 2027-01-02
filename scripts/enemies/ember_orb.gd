class_name EmberOrb
extends Area2D
## Ember orb of the fire wizard (T-0163, polished in T-0217): flies straight,
## hits for a little direct damage and leaves a patch of burning coals on the
## floor where it lands. The puddle is the real threat; the direct hit is small
## on purpose.
##
## Same contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`).
## Drawn in code on a 2-px pixel grid: a bigger flickering fire body with a
## glowing halo, a dotted aim guide and a fading ember trail.

## Script of the coals left on impact.
const PUDDLE_SCRIPT := preload("res://scripts/enemies/ember_puddle.gd")

## Damage of the direct hit.
@export var damage: int = 8
## Seconds the orb flies before landing on its own.
@export var lifetime: float = 3.0
## World px per second at the wizard's speed.
@export var speed: float = 160.0

## Fire palette of Sprite Fusion's `fire` recipe (white-hot core to deep red).
const CORE := Color(1.0, 0.953, 0.651)
const HOT := Color(1.0, 0.886, 0.42)
const BODY := Color(1.0, 0.741, 0.239)
const MID := Color(1.0, 0.5, 0.15)
const RIM := Color(0.788, 0.157, 0.122)
## Half width of the pixel body, top to bottom (13 rows).
const ROWS: Array[int] = [1, 2, 3, 4, 5, 5, 5, 5, 4, 4, 3, 2, 1]

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _spent := false
var _age: float = 0.0
var _trail: Array[Vector2] = []


func setup(dir: Vector2, projectile_speed: float, projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = maxf(projectile_speed, 1.0)
	damage = roundi(projectile_damage)
	_shooter = shooter


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	z_index = 4
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	global_position += direction * speed * delta
	_trail.push_front(global_position)
	while _trail.size() > 7:
		_trail.pop_back()
	queue_redraw()
	if _age >= lifetime:
		land()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	var applied := false
	if body.has_method("take_damage_from"):
		applied = bool(body.call("take_damage_from", damage, global_position, 0.0, 0.0, 0.0, self))
	elif body.has_method("take_damage"):
		body.call("take_damage", damage)
		applied = true
	if applied and body.has_method("show_burn_fx"):
		body.call("show_burn_fx", 1.1)
	# Deferred: adding a monitoring puddle inside a physics callback triggers
	# "Can't change this state while flushing queries" (T-0217 audit).
	call_deferred("land")


## Leaves the coals on the floor under the impact point (never at chest height)
## and frees itself. Idempotent: the hit and the timeout can land the same frame.
func land() -> void:
	if _spent:
		return
	_spent = true
	Sfx.play("fire_burst", randf_range(0.95, 1.08), -4.0)
	var land_pos := global_position
	# Snap the puddle to the floor: the orb aims at the player's body, so a hit
	# in mid-air would otherwise leave the coals floating at chest height.
	var ground := _ground_y_at(land_pos.x)
	if not is_nan(ground):
		land_pos.y = ground
	var parent := get_parent()
	if parent != null:
		var puddle := PUDDLE_SCRIPT.new() as Area2D
		if puddle != null:
			if puddle.has_method("setup"):
				# Coals tick lightly; the orb's own hit is the big one.
				puddle.call("setup", _shooter, 1)
			parent.add_child(puddle)
			puddle.global_position = land_pos
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("_burst", land_pos + Vector2(0.0, -8.0), Color(1.0, 0.52, 0.12), 12, 110.0, 0.4, 1.1, 160.0, 3.0)
	queue_free()


## Player hits destroy the orb; no coals, so defence never leaves the hazard.
func take_damage(_amount: float, _critical: bool = false) -> void:
	if _spent:
		return
	_spent = true
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("_burst", global_position, Color(1.0, 0.52, 0.12), 10, 110.0, 0.4, 1.1, 160.0, 3.0)
	queue_free()


func is_destructible() -> bool:
	return true


func _ground_y_at(world_x: float) -> float:
	if is_instance_valid(_shooter) and _shooter.has_method("_ground_y_at"):
		var v = _shooter.call("_ground_y_at", world_x)
		if v is float and not is_nan(v):
			return v
	if is_instance_valid(_shooter):
		return _shooter.global_position.y
	return NAN


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_age * 16.0)
	var flick := 0.5 + 0.5 * sin(_age * 29.0 + 1.3)
	# Aim guide: dotted line ahead of the orb along its flight path.
	var ahead := direction * 12.0
	for i in 6:
		var p := ahead + direction * (float(i) * 10.0)
		var a := 0.34 - float(i) * 0.05
		if a <= 0.02:
			break
		draw_rect(Rect2(roundf(p.x / 2.0) * 2.0 - 1.0, roundf(p.y / 2.0) * 2.0 - 1.0, 2.0, 2.0), Color(HOT, a))
	# Ember trail behind the orb.
	for i in _trail.size():
		var tp: Vector2 = _trail[i] - global_position
		var k := 1.0 - float(i) / float(_trail.size())
		var size := 4.0 if i < 2 else 2.0
		var tx := roundf(tp.x / 2.0) * 2.0
		var ty := roundf(tp.y / 2.0) * 2.0
		var jitter := Vector2(0.0, sin(_age * 20.0 + float(i) * 1.7) * 2.0)
		draw_rect(Rect2(tx + jitter.x - size * 0.5, ty + jitter.y - size * 0.5, size, size), Color(MID if i < 3 else RIM, 0.55 * k))
	# Soft glow halo.
	draw_circle(Vector2.ZERO, 10.0 + pulse * 2.0, Color(BODY, 0.14 + 0.07 * pulse))
	draw_circle(Vector2.ZERO, 6.5 + pulse * 1.2, Color(HOT, 0.18 + 0.08 * flick))
	# Pixel body: fire ramp rows with a white-hot core that shifts each frame.
	var rows := ROWS.size()
	for row in rows:
		var half: int = ROWS[row]
		var y := row - rows / 2
		var tone := MID
		if row >= 3 and row <= rows - 4:
			tone = BODY
		elif row >= 4 and row <= rows - 5 and half >= 4:
			tone = HOT
		elif row == 0 or row >= rows - 2:
			tone = RIM
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
		# Darker underside edge for volume.
		draw_rect(Rect2(-half, y, 1, 1), RIM.darkened(0.15))
		draw_rect(Rect2(half, y, 1, 1), RIM.darkened(0.15))
	draw_rect(Rect2(-2, -2, 4, 4), CORE)
	draw_rect(Rect2(-1, -3 + int(flick * 2.0), 2, 2), CORE)
