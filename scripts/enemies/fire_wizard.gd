class_name fire_wizard
extends basic_wizard
## Fire variant of the Bad Faith Wizard, *Wizard of the Embers*: the boss of a
## desert castle. Same body, phase break, teleport and arena portal as the
## base wizard; what changes is the kit (T-0163, reworked in T-0173):
##
##   * an orange-red robe through `storm_robe.gdshader` with the hue window
##     moved to orange, ember blood and flames licking his own outline,
##   * a **fire wall** that ignites at the far edge of the hall and sweeps to
##     the other side: one hit if it runs you over and a timed jump clears it,
##   * an **ember rain**: marks around you warn, embers fall onto them and
##     each lands in a burning patch that ticks while you stand in it,
##   * the repel nova, kept as it is but read in orange,
##   * the door shuttle leaves a patch of coals where he stood,
##   * **no black hole** (T-0173): the base wizard's third cast does not
##     belong to this boss, and the bolt fan is out of the rotation too,
##   * no summons at all: no knights, no second wave and no 75 % damage cut.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.
## The kit is direct damage: there is no burn state on the player yet, the one
## that also cuts healing is planned as a follow-up.

## Cast that sweeps the fire wall. The base enum only has BURST/FIRE/REPEL.
const CAST_WALL := 9
## Cast that drops the ember rain.
const CAST_RAIN := 10
## Preloaded so the boss never depends on the global class cache.
const WALL_SCRIPT := preload("res://scripts/enemies/fire_wall.gd")
## Preloaded so the boss never depends on the global class cache.
const RAIN_SCRIPT := preload("res://scripts/enemies/ember_rain.gd")
## Preloaded so the boss never depends on the global class cache.
const PUDDLE_SCRIPT := preload("res://scripts/enemies/ember_puddle.gd")

## Shader that rewrites the violet band of the sprite into orange.
const FIRE_SHADER := preload("res://resources/shaders/storm_robe.gdshader")
## Ember blood and hit sparks of the variant.
const EMBER_BLOOD := Color(0.95, 0.45, 0.2)
## Orange of the repel tell, so the nova reads apart from the golden one.
const FIRE_TELL := Color(1.0, 0.6, 0.25)

@export_group("Fire wall")
## Damage of the single hit when the front runs over the player.
@export var wall_damage: int = 12
## Seconds the burning line warns before the front moves.
@export var wall_telegraph: float = 0.7
## Shorter warning in the second phase.
@export var wall_telegraph_phase_two: float = 0.55
## Sweep speed in px/s. The player walks at 130, so it always closes in.
@export var wall_speed: float = 150.0
## Faster sweep in the second phase.
@export var wall_speed_phase_two: float = 190.0

@export_group("Ember rain")
## Marks per cast in the first phase.
@export var rain_count: int = 4
## Marks per cast in the second phase.
@export var rain_count_phase_two: int = 6
## Seconds each mark warns before its ember lands (the dodge window).
@export var rain_telegraph: float = 0.75
## Shorter warning in the second phase.
@export var rain_telegraph_phase_two: float = 0.6
## Damage of the landing hit on a mark.
@export var rain_damage: int = 7
## Damage of each tick while the player stays inside a patch.
@export var rain_tick_damage: int = 1

## Ambient rising embers around the wizard while alive (Sprite Fusion `embers`).
var _ember_aura: SpriteFusionEmbers
## Flames licking his own outline (Sprite Fusion `fire`, following him).
var _body_fire: SpriteFusionFire
## The sweeping front while it is still moving, so only one can be alive.
var _wall: Node2D = null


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
	_build_body_fire()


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


## Flames licking up his own outline, Sprite Fusion's `fire` recipe (MIT,
## assets/vfx/spritefusion/fire.ts) on a box that follows him: the "character
## on fire" of the pack, in world space under the arena like the aura.
func _build_body_fire() -> void:
	if not _elemental_vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_body_fire = SpriteFusionFire.new()
	_body_fire.name = "BodyFire"
	host.add_child(_body_fire)
	_body_fire.play(
		Rect2(-13.0, -44.0, 26.0, 42.0),
		9999.0,
		0.6,
		SpriteFusionFire.FIRE_RAMP,
		randi() % 9973 + 1,
		self
	)


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Orange tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(FIRE_TELL, 0.12)


## Second phase: shorter warnings, faster wall and more marks, nothing else
## changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


## No black hole (T-0173): the hole is the base wizard's cast and this boss
## does not need it, so the rotation is the shove, the wall and the rain.
func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	_pending_cast = CAST_WALL if randf() < 0.5 else CAST_RAIN
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		CAST_RAIN:
			_spawn_ember_rain()
		CAST_WALL:
			_spawn_fire_wall()
		_:
			_shoot_burst()


func _shoot_burst() -> void:
	super()
	_spawn_ember_burst(_get_projectile_spawn_position(), 5.0)


## The wall ignites at the hall edge farthest from the player, so it always
## comes at him from behind, and sweeps to the other side. While one front is
## still moving the rain takes the cast: two fronts at once would be
## unreadable.
func _spawn_fire_wall() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	if _wall != null and is_instance_valid(_wall):
		_spawn_ember_rain()
		return
	var player_x := _player.global_position.x
	var left := _clamp_hall_x(-100000.0)
	var right := _clamp_hall_x(100000.0)
	if right <= left or right - left > 1600.0:
		# No arena to sweep (this boss only lives inside a castle): a short
		# front around the player instead of one that never ends.
		left = _clamp_hall_x(player_x - 260.0)
		right = _clamp_hall_x(player_x + 260.0)
	var from_x := left if absf(player_x - left) >= absf(right - player_x) else right
	var to_x := right if from_x == left else left
	var ground := _ground_y_at(from_x)
	var wall := WALL_SCRIPT.new() as Node2D
	if wall == null:
		return
	wall.call(
		"setup",
		self,
		from_x,
		to_x,
		ground,
		wall_damage,
		wall_telegraph_phase_two if _is_phase_two() else wall_telegraph,
		wall_speed_phase_two if _is_phase_two() else wall_speed
	)
	parent.add_child(wall)
	_wall = wall
	_spawn_ember_burst(Vector2(from_x, ground), 8.0)


## Marks spread around the player; `EmberRain` owns the warnings, the landing
## hit and the ticks.
func _spawn_ember_rain() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var rain := RAIN_SCRIPT.new() as Node2D
	if rain == null:
		return
	rain.call(
		"setup",
		self,
		_player.global_position.x,
		rain_count_phase_two if _is_phase_two() else rain_count,
		rain_telegraph_phase_two if _is_phase_two() else rain_telegraph,
		rain_damage,
		rain_tick_damage
	)
	parent.add_child(rain)
	# The marks are drawn in world coordinates, like the ice row.
	rain.global_position = Vector2.ZERO
	_spawn_ember_burst(_get_projectile_spawn_position(), 6.0)


## The shuttle blinks him between the two doors: where he stood, a patch of
## coals warns and burns, so the posts he holds are not free ground.
func _shuttle() -> void:
	var from := global_position
	super._shuttle()
	if is_equal_approx(from.x, global_position.x):
		return
	_spawn_trail(from)


func _spawn_trail(at: Vector2) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var trail := PUDDLE_SCRIPT.new() as Node2D
	if trail == null:
		return
	trail.call("setup", self, 1)
	parent.add_child(trail)
	trail.global_position = Vector2(at.x, _ground_y_at(at.x))


# ---------------------------------------------------------------------------
# Phase break, death and FX
# ---------------------------------------------------------------------------

## Radial ember flare and camera punch when crossing into phase two.
func _phase_break() -> void:
	_spawn_ember_burst(_body_center(), 8.0)
	_shake(2.0, 0.15)
	super()


## Radial ember burst before the death animation plays; the flames on his
## outline die down with him.
func _on_death() -> void:
	if is_instance_valid(_ember_aura):
		_ember_aura.stop()
	if is_instance_valid(_body_fire):
		_body_fire.stop()
	_spawn_ember_burst(_body_center(), 10.0)
	_shake(2.0, 0.15)
	super()


## A patch of Sprite Fusion `fire` on a small box (MIT). `radius` only sizes
## the patch: the recipe owns the tongues, embers and smoke.
func _spawn_ember_burst(at: Vector2, radius: float) -> void:
	if not _elemental_vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	var fire := SpriteFusionFire.new()
	var width := maxf(radius * 2.0, 18.0)
	var height := clampf(radius * 0.6, 8.0, 22.0)
	parent.add_child(fire)
	fire.play(
		Rect2(at.x - width / 2.0, at.y - height, width, height),
		0.45,
		0.7 + radius * 0.03,
		SpriteFusionFire.FIRE_RAMP,
		randi() % 9973 + 1
	)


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
