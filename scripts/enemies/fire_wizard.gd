class_name fire_wizard
extends bad_faith_wizard
## Fire variant of the Bad Faith Wizard, *Wizard of the Embers* (T-0163): the
## boss of a desert castle. Same body, phase break, teleport and arena portal as
## the base wizard; what changes is the kit:
##
##   * an orange-red robe through `storm_robe.gdshader` with the hue window
##     moved to orange, and ember blood,
##   * ember orbs instead of the bolt fan: each lands and leaves a patch of
##     burning coals (direct damage, no burn status on the player),
##   * the dark fire column becomes a real fire column, light palette, with a
##     second column in the second phase,
##   * the repel nova, kept as it is but read in orange,
##   * no summons at all: no knights, no second wave and no 75 % damage cut.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.

## Shader that rewrites the violet band of the sprite into orange.
const FIRE_SHADER := preload("res://resources/shaders/storm_robe.gdshader")
## Ember blood and hit sparks of the variant.
const EMBER_BLOOD := Color(0.95, 0.45, 0.2)
## Orange of the repel tell, so the nova reads apart from the golden one.
const FIRE_TELL := Color(1.0, 0.6, 0.25)
## Bright core and cooling ash of the ember aura and bursts.
const EMBER_BRIGHT := Color(1.0, 0.5, 0.12)
const EMBER_DARK := Color(0.55, 0.08, 0.02)
## World px the second-phased second column lands beside the player.
const SECOND_COLUMN_OFFSET := 90.0

@export_group("Embers")
## Damage of the column's one-off eruption in the first phase.
@export var column_erupt_damage: int = 16
## Damage of each column tick after the eruption.
@export var column_tick_damage: int = 2
## Seconds the rune warns before the column erupts.
@export var column_telegraph: float = 0.8
## Shorter warning in the second phase.
@export var column_telegraph_phase_two: float = 0.65
## Seconds the column burns after erupting.
@export var column_duration: float = 1.4

## Cached 2x2 white pixel for nearest-filtered ember particles.
var _pixel_texture: ImageTexture
## Ambient rising embers around the wizard while alive.
var _ember_aura: CPUParticles2D


func _init() -> void:
	super()
	music_theme = "boss"
	blood_color = EMBER_BLOOD
	projectile_damage = 8.0
	projectile_speed = 160.0
	burst_count = 1
	burst_spread_deg = 0.0
	attack_cooldown = 2.3


func _ready() -> void:
	super()
	_apply_fire_robe()
	_build_ember_aura()


## The robe is the only thing the shader has to do: the sprite stays the base
## one, so every animation gets it for free.
func _apply_fire_robe() -> void:
	if sprite == null:
		return
	var material := ShaderMaterial.new()
	material.shader = FIRE_SHADER
	# Move the yellow destination window onto orange-red.
	material.set_shader_parameter("robe_hue_low", 0.02)
	material.set_shader_parameter("robe_hue_high", 0.09)
	material.set_shader_parameter("robe_saturation", 1.25)
	sprite.material = material


## Rising pixel embers around the wizard. Root is scaled ×2, so local offsets
## and velocities stay halved in local space.
func _build_ember_aura() -> void:
	if not _elemental_vfx_enabled():
		return
	_ember_aura = CPUParticles2D.new()
	_ember_aura.name = "EmberAura"
	_ember_aura.texture = _get_pixel_texture()
	_ember_aura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ember_aura.amount = maxi(roundi(14 * GameSettings.get_instance().particle_scale()), 1)
	_ember_aura.lifetime = 1.1
	_ember_aura.position = Vector2(0.0, -10.0)
	_ember_aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ember_aura.emission_rect_extents = Vector2(7.0, 6.0)
	_ember_aura.direction = Vector2.UP
	_ember_aura.spread = 35.0
	_ember_aura.gravity = Vector2(0.0, -24.0)
	_ember_aura.initial_velocity_min = 8.0
	_ember_aura.initial_velocity_max = 20.0
	_ember_aura.scale_amount_min = 0.35
	_ember_aura.scale_amount_max = 0.75
	_ember_aura.color_ramp = _ember_ramp()
	add_child(_ember_aura)


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Orange tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(FIRE_TELL, 0.12)


## Second phase: shorter column warning, nothing else changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


func _shoot_burst() -> void:
	super()
	_spawn_ember_burst(_get_projectile_spawn_position(), 12, 85.0, 0.45, 0.9, 5.0)


## A light fire column on the player, plus a second one beside the player in the
## second phase. Both are the shared dark column with `fire_mode` on.
func _spawn_fire_column() -> void:
	if not fire_column_scene or not is_instance_valid(_player):
		return
	var warning := column_telegraph_phase_two if _is_phase_two() else column_telegraph
	_spawn_column(_player.global_position, warning)
	if _is_phase_two():
		var x := _clamp_hall_x(_player.global_position.x + SECOND_COLUMN_OFFSET)
		_spawn_column(
			Vector2(x, _ground_y_at(x)),
			column_telegraph_phase_two
		)
	_spawn_ember_burst(_get_projectile_spawn_position(), 16, 100.0, 0.5, 1.0, 7.0)


func _spawn_column(at: Vector2, warning: float) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var column := fire_column_scene.instantiate() as Node2D
	if column == null:
		return
	column.set("fire_mode", true)
	if column.has_method("setup"):
		column.call(
			"setup",
			column_erupt_damage,
			column_tick_damage,
			self,
			warning,
			column_duration,
			fire_tick
		)
	parent.add_child(column)
	column.global_position = at


# ---------------------------------------------------------------------------
# Phase break, death and FX
# ---------------------------------------------------------------------------

## Radial ember flare and camera punch when crossing into phase two.
func _phase_break() -> void:
	_spawn_ember_burst(_body_center(), 26, 145.0, 0.6, 1.3, 8.0)
	_shake(2.0, 0.15)
	super()


## Radial ember burst before the death animation plays.
func _on_death() -> void:
	if is_instance_valid(_ember_aura):
		_ember_aura.emitting = false
	_spawn_ember_burst(_body_center(), 30, 165.0, 0.65, 1.4, 10.0)
	_shake(2.0, 0.15)
	super()


func _spawn_ember_burst(
	at: Vector2,
	amount: int,
	speed: float,
	lifetime: float,
	scale_max: float,
	radius: float
) -> void:
	if not _elemental_vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	var particles := CPUParticles2D.new()
	particles.z_index = 5
	particles.texture = _get_pixel_texture()
	particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	particles.one_shot = true
	particles.emitting = false
	particles.amount = maxi(roundi(amount * GameSettings.get_instance().particle_scale()), 1)
	particles.lifetime = lifetime
	particles.explosiveness = 1.0
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, -35.0)
	particles.initial_velocity_min = speed * 0.45
	particles.initial_velocity_max = speed
	particles.scale_amount_min = scale_max * 0.55
	particles.scale_amount_max = scale_max
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = radius
	particles.color_ramp = _ember_ramp()
	parent.add_child(particles)
	particles.global_position = at
	particles.emitting = true
	get_tree().create_timer(lifetime + 0.3).timeout.connect(particles.queue_free)


func _ember_ramp() -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	ramp.colors = PackedColorArray([EMBER_BRIGHT, EMBER_DARK, Color(EMBER_DARK, 0.0)])
	return ramp


func _get_pixel_texture() -> ImageTexture:
	if _pixel_texture == null:
		var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		_pixel_texture = ImageTexture.create_from_image(image)
	return _pixel_texture


func _body_center() -> Vector2:
	return global_position + Vector2(0.0, -20.0)


func _elemental_vfx_enabled() -> bool:
	var fx := _fx()
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))


func _shake(strength: float, duration: float) -> void:
	var fx := _fx()
	if fx != null and fx.has_method("shake"):
		fx.call("shake", strength, duration)
