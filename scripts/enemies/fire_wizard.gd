class_name fire_wizard
extends basic_wizard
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
## Kept for the blood/sparks constants; the recipe owns the flame palette.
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

## Ambient rising embers around the wizard while alive (Sprite Fusion `embers`).
var _ember_aura: SpriteFusionEmbers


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


## Rising pixel embers around the wizard, from Sprite Fusion's `embers`
## recipe (MIT, assets/vfx/spritefusion/embers.ts). It lives in world space
## under the arena and follows the wizard, so the root's ×2 scale never doubles
## the pixels.
func _build_ember_aura() -> void:
	if not _elemental_vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_ember_aura = SpriteFusionEmbers.new()
	_ember_aura.name = "EmberAura"
	host.add_child(_ember_aura)
	var density := 0.35 * GameSettings.get_instance().particle_scale()
	_ember_aura.play(Rect2(-18.0, -58.0, 36.0, 56.0), maxf(density, 0.1), 3, self)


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
		_ember_aura.stop()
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
	# Sprite Fusion `fire` recipe on a small box (MIT). `amount`, `speed` and
	# `lifetime` stay in the signature for the calls above; the recipe owns the
	# flame look, this only sizes the patch and how long it burns.
	var fire := SpriteFusionFire.new()
	var width := maxf(radius * 2.0, 18.0)
	var height := clampf(radius * 0.6, 8.0, 22.0)
	var burn := clampf(lifetime * 0.6 + 0.1, 0.2, 0.7)
	var fire_size := clampf(0.7 + scale_max * 0.15, 0.7, 1.4)
	parent.add_child(fire)
	fire.play(Rect2(at.x - width / 2.0, at.y - height, width, height), burn, fire_size, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)
	if amount < 0 and speed < 0.0:
		pass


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
