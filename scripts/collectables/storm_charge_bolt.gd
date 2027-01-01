class_name StormChargeBolt
extends Node2D
## Fast electric bolt fired by a StormCharge (T-0199). It flies straight in
## world space, sweeps a ray on the enemy layer so it cannot tunnel at high
## speed, emits `hit_enemy` once and bursts with a Sprite Fusion impact.
## Purely a player-side effect: it never touches the player.

signal hit_enemy(enemy: Node2D)

## Enemies live on this physics layer.
const ENEMY_LAYER_MASK := 4
## Cyan ramp of the storm wizard.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
const DEEP := Color(0.357, 0.424, 1.0)
const TRAIL_POINTS := 7

var direction: Vector2 = Vector2.RIGHT
var speed: float = 480.0
var damage: float = 10.0
var lifetime: float = 1.2
## Enemy this bolt was aimed at; the passive reserves it so no other charge
## fires at the same uncharged enemy while this bolt flies (T-0207).
var target: Node2D = null

var _source: Node2D = null
var _spent := false
var _age: float = 0.0
var _trail: PackedVector2Array = PackedVector2Array()


## Called before adding the bolt: direction, speed, damage, source enemy (never
## hit by its own bolt) and seconds before fizzling out.
func setup(
	dir: Vector2,
	bolt_speed: float,
	bolt_damage: float,
	source_enemy: Node2D,
	seconds: float = 1.2
) -> void:
	direction = dir.normalized()
	speed = maxf(bolt_speed, 1.0)
	damage = maxf(bolt_damage, 0.0)
	_source = source_enemy
	lifetime = maxf(seconds, 0.05)


func _ready() -> void:
	z_index = 5


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	# The passive places the bolt after add_child(), so the first trail point
	# is taken here instead of in _ready().
	if _trail.is_empty():
		_trail.append(global_position)
	var step := direction * speed * delta
	if _step_hits(step):
		return
	global_position += step
	_trail.append(global_position)
	if _trail.size() > TRAIL_POINTS:
		_trail.remove_at(0)
	queue_redraw()


func _step_hits(step: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var exclude: Array[RID] = []
	if is_instance_valid(_source) and _source is CollisionObject2D:
		exclude.append((_source as CollisionObject2D).get_rid())
	# A dying enemy still has its collider until the corpse frees itself: skip
	# it and keep sweeping so a corpse never shields the enemy behind it.
	for _i in 4:
		var query := PhysicsRayQueryParameters2D.create(
			global_position, global_position + step, ENEMY_LAYER_MASK, exclude
		)
		query.collide_with_areas = false
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return false
		var body := hit.get("collider") as Node2D
		if body == null or not body.has_method("take_damage"):
			return false
		if body.get("_is_dead") == true:
			if body is CollisionObject2D:
				exclude.append((body as CollisionObject2D).get_rid())
				continue
			return false
		_impact(body)
		return true
	return false


func _impact(body: Node2D) -> void:
	if _spent:
		return
	_spent = true
	Sfx.play("lightning_zap", randf_range(0.95, 1.05), -4.0)
	hit_enemy.emit(body)
	_play_impact()
	queue_free()


func _play_impact() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("lightning_vfx_enabled") and not bool(fx.call("lightning_vfx_enabled")):
		return
	if get_tree().get_nodes_in_group("lightning_fx").size() >= 24:
		return
	var impact := SpriteFusionLightning.new()
	parent.add_child(impact)
	impact.play_impact(global_position, 0.7)


func _draw() -> void:
	for i in range(_trail.size() - 1):
		var a := (_trail[i] - global_position).round()
		var b := (_trail[i + 1] - global_position).round()
		var t := float(i + 1) / float(_trail.size())
		draw_line(a, b, Color(MID, 0.2 + 0.45 * t), 2.0, false)
		draw_line(a, b, Color(LIGHT, 0.35 + 0.55 * t), 1.0, false)
	var pulse := 0.5 + 0.5 * sin(_age * 40.0)
	draw_circle(Vector2.ZERO, 4.6 + pulse, Color(DEEP, 0.35))
	draw_circle(Vector2.ZERO, 3.0, MID)
	draw_circle(Vector2.ZERO, 2.0, LIGHT)
	draw_circle(Vector2.ZERO, 1.0, CORE)
	draw_line(Vector2(-4.0, 0.0).round(), Vector2(4.0, 0.0).round(), CORE, 1.0, false)
	draw_line(Vector2(0.0, -4.0).round(), Vector2(0.0, 4.0).round(), LIGHT, 1.0, false)
