class_name PoisonOrb
extends Area2D
## Green orb of the poison wizard (T-0152): it flies straight and, when it
## touches the player, a wall or its own timeout, it bursts into a small poison
## cloud. The direct hit is small on purpose; the cloud is the real threat.
##
## Parry or guard stop it and a player hit destroys it: in all three cases it
## pops without leaving the cloud, so a good defence never poisons the player.
## Same contract as `archer_projectile` (`setup(dir, speed, damage, shooter)`).
## No texture: the orb, its trail and its glow are drawn in code.

## Script of the cloud left on impact.
const CLOUD_SCRIPT := preload("res://scripts/collectables/poison_cloud.gd")

## Radius of the cloud left on impact (px).
@export var cloud_radius: float = 26.0
## Poison damage per second of that cloud.
@export var cloud_dps: float = 4.0
## Seconds the cloud lasts.
@export var cloud_lifetime: float = 2.0
## Seconds of poison each cloud tick leaves on the player.
@export var cloud_poison_seconds: float = 3.0
## Seconds the orb flies before bursting on its own.
@export var lifetime: float = 3.5
## Damage of the direct hit.
@export var damage: int = 8
## Flight speed (px/s): slow, so the cloud can be read and dodged.
@export var speed: float = 140.0

## Gas tones of the orb, acid green from the core out.
const CORE := Color(0.94, 1.0, 0.74)
const BODY := Color(0.46, 0.88, 0.3)
const RIM := Color(0.22, 0.58, 0.15)
## Half width of the orb's rows, top to bottom (a 7 px circle).
const ROWS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D = null
var _spent := false
var _age: float = 0.0


## Called by the wizard right after instantiating it. Fields only: `_ready()`
## has not run yet when this is called, so nothing here may touch the tree.
func setup(dir: Vector2, projectile_speed: float, projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = maxf(projectile_speed, 1.0)
	damage = roundi(projectile_damage)
	_shooter = shooter


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	_build_trail()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	global_position += direction * speed * delta
	queue_redraw()
	if _age >= lifetime:
		burst()


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return
	var removed_health := true
	if body.has_method("take_damage_from"):
		removed_health = bool(body.call("take_damage_from", damage, global_position, 0.0, 0.15, 0.0, self))
	elif body.has_method("take_damage"):
		body.take_damage(damage)
	# Guard, parry or i-frames absorb the hit: pop without the cloud. Only a
	# clean hit is allowed to poison the ground.
	if removed_health:
		burst()
	else:
		pop()


## Leaves the cloud where the orb stopped and frees itself. Idempotent: the hit
## and the timeout can land on the same frame.
func burst() -> void:
	if _spent:
		return
	_spent = true
	var parent := get_parent()
	if parent != null:
		var cloud := CLOUD_SCRIPT.new() as Area2D
		if cloud.has_method("setup"):
			cloud.call("setup", cloud_radius, cloud_dps, cloud_lifetime, cloud_poison_seconds, true)
		parent.add_child(cloud)
		cloud.global_position = global_position
	_pop_gas()
	queue_free()


## Popped by a guard, a parry or a player hit: no cloud, so defence never
## poisons the player. Same burst of gas as a normal pop, without the hazard.
func pop() -> void:
	if _spent:
		return
	_spent = true
	_pop_gas()
	queue_free()


## Player hits destroy the orb (melee, arrows and the bow).
func take_damage(_amount: float, _critical: bool = false) -> void:
	pop()


func is_destructible() -> bool:
	return true


func _pop_gas() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position, 0.0)


## Gas left behind while flying: a 2x2 white pixel with a green ramp, kept in
## world space so the trail stays behind the orb instead of following it.
func _build_trail() -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var trail := CPUParticles2D.new()
	trail.name = "Trail"
	trail.texture = ImageTexture.create_from_image(image)
	trail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trail.z_index = -1
	trail.local_coords = false
	trail.amount = 10
	trail.lifetime = 0.28
	trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	trail.emission_sphere_radius = 2.0
	trail.direction = Vector2.ZERO
	trail.spread = 180.0
	trail.gravity = Vector2.ZERO
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 8.0
	trail.scale_amount_min = 0.4
	trail.scale_amount_max = 0.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([BODY, Color(RIM, 0.0)])
	trail.color_ramp = ramp
	add_child(trail)


func _draw() -> void:
	# Soft pulsing halo behind the pixel orb, so it glows against the hall.
	var pulse := 0.5 + 0.5 * sin(_age * 11.0)
	draw_circle(Vector2.ZERO, 7.0 + pulse * 1.5, Color(BODY, 0.14 + 0.07 * pulse))
	# Pixel circle: one rect per row, hot core and darker rim, no texture.
	for row in ROWS.size():
		var half: int = ROWS[row]
		var y := row - 3
		var tone := BODY if row > 0 and row < ROWS.size() - 1 else RIM
		draw_rect(Rect2(-half, y, half * 2 + 1, 1), tone)
	draw_rect(Rect2(-1, -2, 2, 2), CORE)
	draw_rect(Rect2(1, 0, 1, 1), CORE)
	# Two specks of gas left behind, so the flight reads even when it is slow.
	draw_rect(Rect2(-7, -1, 2, 1), RIM)
	draw_rect(Rect2(5, 2, 2, 1), RIM)
