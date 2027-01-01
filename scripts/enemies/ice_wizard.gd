class_name ice_wizard
extends basic_wizard
## Frost variant of the Bad Faith Wizard, *Wizard of the Frost* (T-0164): the
## boss of a snow castle. Same body, phase break, teleport and arena portal as
## the base wizard; what changes is the kit:
##
##   * a pale cyan robe through `storm_robe.gdshader` with the hue window moved
##     to cyan, and pale blood,
##   * four floor marks (five in the second phase) that warn and then raise an
##     ice spike: damage only, spikes never freeze,
##   * telegraphed crystal clusters dropped on the player like the poison
##     wizard's puddles: their eruption freezes whoever stands on the spot,
##     then the crystals only deal contact damage,
##   * a slow blue frost orb (a recolor of the poison wizard's glowing orb)
##     that leaves a particle trail and a trajectory line and freezes on hit,
##   * the unblockable frost nova, which damages and freezes anything its
##     expanding ring reaches,
##   * no summons at all: no knights, no second wave, no 75 % damage cut and
##     no frost wave.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.
## Only the nova, a crystal's eruption and the frost orb freeze.

## Cast that raises the spikes. The base enum only has BURST/FIRE/REPEL.
const CAST_SPIKES := 7
## Cast that releases the frost nova (unblockable).
const CAST_NOVA := 8
## Cast that drops a crystal cluster on the player.
const CAST_CRYSTAL := 9
## Preloaded so the boss never depends on the global class cache.
const NOVA_SCRIPT := preload("res://scripts/enemies/ice_nova.gd")
## Preloaded so the boss never depends on the global class cache.
const SPIKES_SCRIPT := preload("res://scripts/enemies/ice_spikes.gd")
## Preloaded so the boss never depends on the global class cache.
const CRYSTAL_SCRIPT := preload("res://scripts/enemies/ice_crystal.gd")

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
## Seconds the nova charges before release (1.8 s since T-0204).
@export var nova_charge: float = 1.8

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

@export_group("Frost orb")
## Chance a normal roll throws the slow freezing frost orb.
@export var orb_chance: float = 0.2

@export_group("Crystals")
## Crystal clusters that may be alive at once; the oldest shatters early when
## a fourth one would spawn.
@export var max_crystals: int = 3
## Chance a normal roll drops a crystal cluster on the player.
@export var crystal_chance: float = 0.35
## Chance a normal roll releases the frost nova.
@export var nova_chance: float = 0.25
## Damage of one contact tick of a crystal cluster.
@export var crystal_damage: int = 2

## Clusters this wizard still owns, oldest first.
var _crystals: Array[Node2D] = []



func _init() -> void:
	super()
	music_theme = "boss"
	blood_color = FROST_BLOOD
	projectile_damage = 4.0
	# Single slow frost orb (T-0204): one per cast, 60 px/s instead of 140.
	projectile_speed = 60.0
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
	if r < crystal_chance:
		_pending_cast = CAST_CRYSTAL
	elif r < crystal_chance + orb_chance:
		_pending_cast = Cast.BURST
	elif r < crystal_chance + orb_chance + nova_chance:
		_pending_cast = CAST_NOVA
	else:
		_pending_cast = CAST_SPIKES
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			Sfx.play("magic_cast_big", randf_range(0.95, 1.08))
			_repel_player()
		CAST_CRYSTAL:
			Sfx.play("ice_cast", randf_range(0.95, 1.08))
			_spawn_crystal()
		CAST_NOVA:
			Sfx.play("ice_burst", randf_range(0.95, 1.08))
			_spawn_nova()
		Cast.BURST:
			Sfx.play("ice_cast", randf_range(0.95, 1.08))
			_shoot_burst()
		_:
			Sfx.play("ice_cast", randf_range(0.95, 1.08))
			_spawn_spikes()


## One straight slow frost orb from the staff; the base fires `projectile`.
## Forces a single orb even if the inherited scene ever overrides the burst.
func _shoot_burst() -> void:
	burst_count = 1
	burst_spread_deg = 0.0
	super()
	_spawn_frost_burst(_get_projectile_spawn_position(), 12, 85.0, 0.4, 0.9, 90.0, 5.0)


## Marks the player's spot and drops a crystal cluster there, on the hall
## floor. Ownership is a plain list, pruned on every call, so a freed crystal
## can never block the next one.
func _spawn_crystal() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	_prune_crystals()
	while _crystals.size() >= max_crystals:
		var oldest := _crystals[0]
		_crystals.remove_at(0)
		if is_instance_valid(oldest) and oldest.has_method("close_early"):
			oldest.call("close_early")
	var crystal: Node2D = CRYSTAL_SCRIPT.new()
	crystal.call("setup", self, crystal_damage)
	parent.add_child(crystal)
	crystal.global_position = Vector2(
		_player.global_position.x,
		_ground_y_at(_player.global_position.x)
	)
	_crystals.append(crystal)


func _prune_crystals() -> void:
	for i in range(_crystals.size() - 1, -1, -1):
		var crystal := _crystals[i]
		if not is_instance_valid(crystal) or crystal.is_queued_for_deletion():
			_crystals.remove_at(i)


## One mark under the player and the rest to its sides, all grounded and clamped
## inside the hall. `IceSpikes` owns the warning and the damage (never freeze).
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
	Sfx.play("ice_shatter", randf_range(0.92, 1.05))
	_spawn_frost_burst(_body_center(), 26, 145.0, 0.55, 1.25, 140.0, 8.0)
	_shake(1.8, 0.14)
	super()


## Frost shatter burst before the death animation plays.
func _on_death() -> void:
	Sfx.play("ice_shatter", randf_range(0.85, 1.0))
	_spawn_frost_burst(_body_center(), 30, 165.0, 0.6, 1.35, 160.0, 10.0)
	for crystal in _crystals:
		if is_instance_valid(crystal) and crystal.has_method("close_early"):
			crystal.call("close_early")
	_crystals.clear()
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
