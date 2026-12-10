class_name ElectricBolt
extends Area2D
## Electric bolt of the storm wizard (T-0161): an energy orb gathers in its
## hand for 0.28 s (`energy.charge`), then flies straight at 200 px/s and
## bursts into a lightning impact. A clean hit applies the screen shock; a
## guard, a parry or a player hit stop it without the shock, so a good defence
## is never punished (same contract as the poison orb of T-0152).
## Setup mirrors `archer_projectile`: `setup(dir, speed, damage, shooter)`.
## The orb, its trail and its impact are drawn in code; no texture.

## Damage of the direct hit.
@export var damage: int = 10
## Flight speed (px/s).
@export var speed: float = 200.0
## Seconds it flies before fizzling out.
@export var lifetime: float = 4.0
## Seconds the orb gathers before it leaves the hand.
@export var charge_time: float = 0.28
## Radius (px) of the hit area.
@export var radius: float = 5.0

## Palette: the `cyan` ramp of the energy recipe, never yellow.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
const DEEP := Color(0.357, 0.424, 1.0)
const NIGHT := Color(0.165, 0.106, 0.471)

var direction: Vector2 = Vector2.RIGHT
var _shooter: Node2D
var _spent := false
var _age := 0.0
var _moving := false
var _trail: CPUParticles2D
var _charge: SpriteFusionEnergy


## Called by the wizard right after adding the bolt.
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
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	_build_trail()
	_charge = SpriteFusionEnergy.new()
	_charge.name = "Charge"
	add_child(_charge)
	_charge.play_charge(charge_time, 1.0)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	_age += delta
	if _age < charge_time:
		return
	if not _moving:
		_moving = true
		if _trail != null:
			_trail.emitting = true
	global_position += direction * speed * delta
	queue_redraw()
	if _age >= charge_time + lifetime:
		fizzle()


func _on_body_entered(body: Node2D) -> void:
	if _spent or not _moving or body == _shooter or not body.is_in_group("player"):
		return
	var landed := true
	if body.has_method("take_damage_from"):
		landed = bool(body.call("take_damage_from", damage, global_position, 0.0, 0.12, 0.0, self))
	elif body.has_method("take_damage"):
		body.call("take_damage", damage)
	# Guard, parry or i-frames absorbed it: no shock, no impact.
	if landed:
		impact()
	else:
		fizzle()


## Clean hit: lightning impact and the screen shock. Idempotent.
func impact() -> void:
	if _spent:
		return
	_spent = true
	_burst(1.0)
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shock_screen"):
		fx.call("shock_screen")
	queue_free()


## Defence or a player hit: a small cold puff, and never the shock.
func fizzle() -> void:
	if _spent:
		return
	_spent = true
	_burst(0.55)
	queue_free()


func _burst(size: float) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not bool(fx.call("lightning_vfx_enabled")):
		return
	var burst := SpriteFusionLightning.new()
	parent.add_child(burst)
	burst.play_impact(global_position, size)


## Player attacks destroy the bolt: melee, arrows and the bow.
func take_damage(_amount: float, _critical: bool = false) -> void:
	fizzle()


func is_destructible() -> bool:
	return true


## Cold trail left behind the flight, in world space so it stays behind.
func _build_trail() -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_trail = CPUParticles2D.new()
	_trail.name = "Trail"
	_trail.texture = ImageTexture.create_from_image(image)
	_trail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_trail.z_index = -1
	_trail.local_coords = false
	_trail.emitting = false
	_trail.amount = 8
	_trail.lifetime = 0.24
	_trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_trail.emission_sphere_radius = 2.0
	_trail.direction = Vector2.ZERO
	_trail.spread = 180.0
	_trail.gravity = Vector2.ZERO
	_trail.initial_velocity_min = 0.0
	_trail.initial_velocity_max = 10.0
	_trail.scale_amount_min = 0.4
	_trail.scale_amount_max = 0.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([LIGHT, Color(NIGHT, 0.0)])
	_trail.color_ramp = ramp
	add_child(_trail)


func _draw() -> void:
	if not _moving:
		# The charge effect owns this frame: an orb growing in the hand.
		return
	var pulse := 0.5 + 0.5 * sin(_age * 26.0)
	draw_circle(Vector2.ZERO, radius + 1.8 + pulse, Color(DEEP, 0.35))
	draw_circle(Vector2.ZERO, radius + 0.6, Color(MID, 0.75))
	draw_circle(Vector2.ZERO, radius * 0.72, LIGHT)
	draw_circle(Vector2.ZERO, radius * 0.4, CORE)
	# Four arcs orbiting the sphere, so it reads as contained lightning.
	for i in 4:
		var angle := _age * 22.0 + TAU * float(i) / 4.0
		var inner := Vector2(cos(angle), sin(angle)) * (radius - 0.5)
		var outer := Vector2(cos(angle), sin(angle)) * (radius + 2.5 + 1.5 * pulse)
		draw_line(inner.round(), outer.round(), CORE if i % 2 == 0 else LIGHT, 1.0, false)
