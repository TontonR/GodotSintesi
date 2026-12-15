class_name void_wizard
extends bad_faith_wizard
## Void variant of the Bad Faith Wizard, *Wizard of the Void* (T-0165): the boss
## of a cemetery castle, and the canonical purple wizard. Same body, summons,
## damage cut, phase break, teleport and arena portal as the base wizard; what
## changes is the kit:
##
##   * the base wizard's black hole, recovered from Jorge's work: it hunts the
##     player from the cast, the wizard vanishes while it lives and returns on
##     its implosion. It only opens below 50 % health (`black_hole_below_health_ratio`),
##     and it now fills both the black hole and the old fire-column slot,
##   * a smaller bolt fan (two bolts) to pay for the hole,
##   * the repel nova, kept as it is and read in violet.
##
## The two summoned knights stay: the cemetery is the biome with the most dead,
## and they carry the 75 % damage cut as in the base wizard.

## Violet of the repel tell, the base wizard's own colour.
const VOID_TELL := Color(0.72, 0.5, 1.0)
## Arcane highlight and deep void tail of the vortex/implosion bursts.
const VOID_BRIGHT := Color(0.78, 0.42, 1.0)
const VOID_DARK := Color(0.22, 0.04, 0.42)

## Cached 2x2 white pixel for nearest-filtered void particles.
var _pixel_texture: ImageTexture
## World spot of the live hole: the boss respawns from its explosion there.
var _hole_origin: Vector2 = Vector2.INF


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


## The base `_pick_cast()` already gates the hole below 50 % and only once its
## cooldown is over; the base `_cast_black_hole()` handles the vanish and the
## guaranteed return. Only the fire column changes, below.


func _shoot_burst() -> void:
	super()
	_spawn_void_burst(_get_projectile_spawn_position(), 12, 80.0, 0.42, 0.9, 6.0, false)


## Jorge's hole replaces the old dark rune. Above half health (or on cooldown)
## the roll falls back to the bolt fan, so the hole keeps its 50 % gate and the
## arena never has two holes at once.
func _spawn_fire_column() -> void:
	if health > max_health * black_hole_below_health_ratio or _black_hole_cd_left > 0.0:
		_shoot_burst()
		return
	_cast_black_hole()


## Drops the hole in the middle of the arena instead of at the wizard's feet:
## both doors stay equidistant and the explosion marks where he comes back.
func _cast_black_hole() -> void:
	super()
	if not is_instance_valid(_black_hole):
		return
	var at := _hole_center()
	_black_hole.global_position = at
	_hole_origin = at


## The boss respawns out of the explosion, not at the entry door: the player
## always sees him come back on screen.
func _return_from_black_hole() -> void:
	var was_vanished := _vanished
	var at := _hole_origin
	_hole_origin = Vector2.INF
	super()
	if not was_vanished or is_inf(at.x):
		return
	# 12 px up is the hole's centre; the wizard's feet stay on the floor.
	global_position = Vector2(at.x, at.y + 12.0)
	_spawn_void_burst(at, 34, 46.0, 0.6, 1.5, 30.0, true)
	_shake(2.4, 0.18)


## Middle of the arena, grounded: midpoint between the entry and the portal.
## Falls back to the wizard's own spot outside a dungeon.
func _hole_center() -> Vector2:
	var entry := _door_position("entry")
	var exit := _door_position("exit")
	if is_inf(entry.x) or is_inf(exit.x):
		return global_position - Vector2(0.0, 12.0)
	var x := (entry.x + exit.x) * 0.5
	var y := _ground_y_at(x)
	if is_nan(y):
		return Vector2(x, global_position.y - 12.0)
	return Vector2(x, y - 12.0)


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
