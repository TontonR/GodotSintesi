class_name void_wizard
extends bad_faith_wizard
## Void variant of the Bad Faith Wizard, *Wizard of the Void* (T-0165): the boss
## of a cemetery castle, and the canonical purple wizard. Same body, summons,
## damage cut, phase break, teleport and arena portal as the base wizard; what
## changes is the kit:
##
##   * ember of the void: a black hole that warns, pulls the player and implodes
##     for radial damage, twice in a row in the second phase,
##   * the dark fire column becomes a plain dark rune that detonates once, with
##     a short shove instead of damage per tick,
##   * a smaller bolt fan (two bolts) to pay for the hole,
##   * the repel nova, kept as it is and read in violet.
##
## The two summoned knights stay: the cemetery is the biome with the most dead,
## and they carry the 75 % damage cut as in the base wizard.

## Cast that opens the black hole. The base enum only has BURST/FIRE/REPEL.
const CAST_HOLE := 7
## Preloaded so the boss never depends on the global class cache.
const HOLE_SCRIPT := preload("res://scripts/enemies/black_hole.gd")

## Violet of the repel tell, the base wizard's own colour.
const VOID_TELL := Color(0.72, 0.5, 1.0)
## Arcane highlight and deep void tail of the vortex/implosion bursts.
const VOID_BRIGHT := Color(0.78, 0.42, 1.0)
const VOID_DARK := Color(0.22, 0.04, 0.42)

@export_group("Black hole")
## Damage of the implosion in the first phase.
@export var hole_damage: int = 12
## Seconds the point warns before it implodes.
@export var hole_telegraph: float = 0.8
## Shorter warning in the second phase.
@export var hole_telegraph_phase_two: float = 0.7
## Horizontal pull (px/s) while the hole is open.
@export var hole_pull: float = 90.0
## Seconds between the two holes of the second phase.
@export var hole_second_gap: float = 0.9

@export_group("Dark rune")
## Damage of the rune detonation (the replaced dark column).
@export var rune_damage: int = 14
## Seconds the rune warns before it detonates.
@export var rune_telegraph: float = 0.7

## Cached 2x2 white pixel for nearest-filtered void particles.
var _pixel_texture: ImageTexture


func _init() -> void:
	super()
	music_theme = "boss"
	# Two bolts instead of the base three: the hole is the new pressure.
	burst_count = 2
	burst_spread_deg = 30.0
	attack_cooldown = 2.2


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Violet tell before the nova, kept from the base colour.
func _start_repel_tell() -> void:
	_set_tell(VOID_TELL, 0.12)


## Second phase: shorter hole warning, nothing else changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	var options: Array[int] = [Cast.BURST, Cast.BURST, Cast.FIRE, CAST_HOLE]
	_pending_cast = options[randi_range(0, options.size() - 1)]
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		Cast.FIRE:
			_spawn_rune()
		CAST_HOLE:
			_spawn_hole()
		_:
			_shoot_burst()


func _shoot_burst() -> void:
	super()
	_spawn_void_burst(_get_projectile_spawn_position(), 12, 80.0, 0.42, 0.9, 6.0, false)


## Plain dark rune on the player: the shared black hole with no pull.
func _spawn_rune() -> void:
	if not is_instance_valid(_player):
		return
	_spawn_hole_at(_player_position(), rune_telegraph, 0.0, rune_damage)


## Pulling black hole on the player, and a second one in the second phase.
func _spawn_hole() -> void:
	if not is_instance_valid(_player):
		return
	var warning := hole_telegraph_phase_two if _is_phase_two() else hole_telegraph
	_spawn_hole_at(_player_position(), warning, hole_pull, hole_damage)
	if _is_phase_two():
		_second_hole(warning)


func _second_hole(warning: float) -> void:
	await get_tree().create_timer(warning + hole_second_gap).timeout
	if not is_instance_valid(self) or _is_dead or not is_instance_valid(_player):
		return
	_spawn_hole_at(_player_position(), hole_telegraph_phase_two, hole_pull, hole_damage)


func _player_position() -> Vector2:
	var x := _player.global_position.x
	return Vector2(x, _ground_y_at(x))


func _spawn_hole_at(at: Vector2, warning: float, pull: float, hit_damage: int) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var hole: Node2D = HOLE_SCRIPT.new()
	hole.call("setup", self, pull, hit_damage, warning)
	parent.add_child(hole)
	hole.global_position = at
	_spawn_void_burst(_get_projectile_spawn_position(), 16, 95.0, 0.48, 1.0, 8.0, false)


# ---------------------------------------------------------------------------
# Phase break, death and FX
# ---------------------------------------------------------------------------

## Void implosion burst and camera punch when crossing into phase two.
func _phase_break() -> void:
	_spawn_void_burst(_body_center(), 28, 36.0, 0.5, 1.3, 24.0, true)
	_shake(2.2, 0.16)
	super()


## Void implosion burst before the death animation plays.
func _on_death() -> void:
	_spawn_void_burst(_body_center(), 32, 42.0, 0.55, 1.4, 28.0, true)
	_shake(2.2, 0.16)
	super()


func _spawn_void_burst(
	at: Vector2,
	amount: int,
	speed: float,
	lifetime: float,
	scale_max: float,
	radius: float,
	implosion: bool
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
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.orbit_velocity_min = 0.5 if implosion else 0.35
	particles.orbit_velocity_max = 1.2 if implosion else 0.85
	if implosion:
		particles.radial_accel_min = -220.0
		particles.radial_accel_max = -140.0
	particles.scale_amount_min = scale_max * 0.5
	particles.scale_amount_max = scale_max
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = radius
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	ramp.colors = PackedColorArray([VOID_BRIGHT, VOID_DARK, Color(VOID_DARK, 0.0)])
	particles.color_ramp = ramp
	parent.add_child(particles)
	particles.global_position = at
	particles.emitting = true
	get_tree().create_timer(lifetime + 0.3).timeout.connect(particles.queue_free)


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
