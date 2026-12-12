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


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Orange tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(FIRE_TELL, 0.12)


## Second phase: shorter column warning, nothing else changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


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
