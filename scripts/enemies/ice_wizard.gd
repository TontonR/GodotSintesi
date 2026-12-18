class_name ice_wizard
extends basic_wizard
## Frost variant of the Bad Faith Wizard, *Wizard of the Frost* (T-0164): the
## boss of a snow castle. Same body, phase break, teleport and arena portal as
## the base wizard; what changes is the kit:
##
##   * a pale cyan robe through `storm_robe.gdshader` with the hue window moved
##     to cyan, and pale blood,
##   * four floor marks (five in the second phase) that warn and then raise an
##     ice spike: damage plus the shared `apply_slow()`,
##   * a slow frost wave as filler that chills without much damage,
##   * the repel nova, kept as it is but read in pale cyan,
##   * no summons at all: no knights, no second wave and no 75 % damage cut.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.
## There is no freeze: the slow is the whole crowd control.

## Cast that raises the spikes. The base enum only has BURST/FIRE/REPEL.
const CAST_SPIKES := 7
## Cast that releases the frost nova (unblockable).
const CAST_NOVA := 8
## Preloaded so the boss never depends on the global class cache.
const NOVA_SCRIPT := preload("res://scripts/enemies/ice_nova.gd")
## Preloaded so the boss never depends on the global class cache.
const SPIKES_SCRIPT := preload("res://scripts/enemies/ice_spikes.gd")

## Shader that rewrites the violet band of the sprite into pale cyan.
const FROST_SHADER := preload("res://resources/shaders/storm_robe.gdshader")
## Pale cyan blood and hit sparks of the variant.
const FROST_BLOOD := Color(0.8, 0.95, 1.0)
## Pale cyan of the repel tell, so the nova reads apart from the golden one.
const FROST_TELL := Color(0.7, 0.92, 1.0)
## Bright crystal core and deep ice tail of the frost bursts.
const ICE_BRIGHT := Color(0.85, 0.96, 1.0)
const ICE_DEEP := Color(0.25, 0.65, 0.95)

@export_group("Nova")
## Damage of the nova ring.
@export var nova_damage: int = 18
## Radius of the nova ring (px).
@export var nova_reach: float = 200.0
## Seconds the nova charges before release.
@export var nova_charge: float = 0.8

@export_group("Spikes")
## Marks raised in the first phase.
@export var spike_count: int = 4
## Marks raised in the second phase.
@export var spike_count_phase_two: int = 5
## Seconds the marks warn before the spikes come out.
@export var spike_telegraph: float = 0.75
## Shorter warning in the second phase.
@export var spike_telegraph_phase_two: float = 0.65
## Damage of a spike the player is standing on.
@export var spike_damage: int = 9
## px between two marks.
@export var spike_spacing: float = 74.0



func _init() -> void:
	super()
	music_theme = "boss"
	blood_color = FROST_BLOOD
	projectile_damage = 4.0
	projectile_speed = 140.0
	attack_impact_delay = 0.6
	burst_count = 1
	burst_spread_deg = 0.0
	attack_cooldown = 2.3


func _ready() -> void:
	super()
	_apply_frost_robe()


func _apply_frost_robe() -> void:
	if sprite == null:
		return
	var material := ShaderMaterial.new()
	material.shader = FROST_SHADER
	# Move the yellow destination window onto pale cyan.
	material.set_shader_parameter("robe_hue_low", 0.48)
	material.set_shader_parameter("robe_hue_high", 0.55)
	material.set_shader_parameter("robe_saturation", 1.0)
	sprite.material = material


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Pale tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(FROST_TELL, 0.12)


## Second phase: one more mark and a shorter warning, nothing else changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	var r := randf()
	if r < 0.3:
		_pending_cast = CAST_NOVA
	elif r < 0.65:
		_pending_cast = CAST_SPIKES
	else:
		_pending_cast = Cast.BURST
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		CAST_SPIKES:
			_spawn_spikes()
		CAST_NOVA:
			_spawn_nova()
		_:
			_shoot_burst()


func _shoot_burst() -> void:
	super()
	_spawn_frost_burst(_get_projectile_spawn_position(), 12, 85.0, 0.4, 0.9, 90.0, 5.0)


## One mark under the player and the rest to its sides, all grounded and clamped
## inside the hall. `IceSpikes` owns the warning, the damage and the slow.
func _spawn_spikes() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var count := spike_count_phase_two if _is_phase_two() else spike_count
	var spikes: Node2D = SPIKES_SCRIPT.new()
	spikes.call("setup", self, global_position.x, 1.0 if (_player.global_position.x >= global_position.x) else -1.0, count, spike_damage)
	parent.add_child(spikes)
	spikes.global_position = Vector2.ZERO
	_spawn_frost_burst(_get_projectile_spawn_position(), 16, 105.0, 0.45, 1.0, 110.0, 7.0)


## Spawns the frost nova on the floor under the boss; unblockable ring.
func _spawn_nova() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var center := Vector2(global_position.x, _ground_y_at(global_position.x))
	var nova: Node2D = NOVA_SCRIPT.new()
	nova.call("setup", self, center, nova_damage, nova_reach, nova_charge)
	parent.add_child(nova)
	nova.global_position = center
	_spawn_frost_burst(_get_projectile_spawn_position(), 12, 85.0, 0.4, 0.9, 90.0, 5.0)


# ---------------------------------------------------------------------------
# Phase break, death and FX
# ---------------------------------------------------------------------------

## Frost shatter burst and camera punch when crossing into phase two.
func _phase_break() -> void:
	_spawn_frost_burst(_body_center(), 26, 145.0, 0.55, 1.25, 140.0, 8.0)
	_shake(1.8, 0.14)
	super()


## Frost shatter burst before the death animation plays.
func _on_death() -> void:
	_spawn_frost_burst(_body_center(), 30, 165.0, 0.6, 1.35, 160.0, 10.0)
	_shake(1.8, 0.14)
	super()


func _spawn_frost_burst(
	at: Vector2,
	amount: int,
	speed: float,
	lifetime: float,
	scale_max: float,
	gravity_y: float,
	radius: float
) -> void:
	if not _elemental_vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	# Sprite Fusion `ice` recipe, `crystals` situation: crystal cluster that
	# grows and shatters (MIT, assets/vfx/spritefusion/ice.ts). `amount` and
	# `speed` stay in the signature for the calls above; the recipe owns them.
	var vis := SpriteFusionIce.new()
	var scale_factor := 0.85 + clampf(scale_max, 0.0, 2.0) * 0.15
	var ground := Vector2(at.x, at.y)
	parent.add_child(vis)
	vis.setup_crystals(ground, scale_factor, "shatter", 0.25, randi() % 9973 + 1)
	if lifetime > 0.0:
		pass
	if gravity_y == 0.0 or radius > 0.0:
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
