class_name electric_wizard
extends basic_wizard
## Storm variant of the Bad Faith Wizard, *Wizard of the Storm* (T-0161): the
## boss of a red-forest castle. Same body, phase break, teleport and arena
## portal as the base wizard; what changes is the kit:
##
##   * a yellow robe through `storm_robe.gdshader` (a multiply tint cannot turn
##     purple into yellow) and soft electric blood,
##   * a chain of 3 electric spots on the floor (4 in the second phase) that
##     warns for 0.7 s, then arcs from one to the next and bursts on each spot;
##     the arcs between spots hurt too (T-0192), one hit if the feet cross them,
##   * a sky strike (T-0187): three bolts, each at the spot where the player
##     stood 1 s before it lands; every 0.5 s the player's position is saved
##     and a ring locks it, so 1.0, 1.5 and 2.0 s after the cast the bolts fall
##     on those saved spots. Walking off the ring is the dodge (all four kinds
##     of the Sprite Fusion `lightning` recipe play: strike, chain, impact and
##     crackle),
##   * a storm ceiling covering the whole arena sky for the whole fight
##     (`SpriteFusionLightning.play_storm_sky()`); it lights up as the warning
##     of a sky strike and flashes when the bolt lands,
##   * a dash (Sprite Fusion `movement` recipe's `dash`): 0.4 s wind-up, a cyan
##     tell and a locked line across the floor; 0.12 s later the wizard slides
##     up to 400 px, hurting once if the body crosses the player. Stepping or
##     jumping out of the line is the dodge,
##   * a charged bolt as filler, whose clean hit applies the screen shock,
##   * the repel nova, kept as it is but read in cyan,
##   * no summons at all: no knights, no second wave and no 75 % damage cut.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.
## `Cast.FIRE` never comes out, so the dark fire column does not exist here.

## Casts that are not in the base enum (BURST/FIRE/REPEL).
const CAST_CHAIN := 7
const CAST_STRIKE := 8
const CAST_DASH := 9

## Seconds the dash waits before sliding (the recipe's D0).
const DASH_LEAD := 0.12
## Bolts of one sky strike cast (each on a spot saved `strike_bolt_gap` apart).
const STRIKE_BOLTS := 3
## Cool cyan tell of the dash, so it reads apart from the volt and gold tells.
const DASH_TELL := Color(0.78, 0.94, 1.0)

## Shader that rewrites the violet band of the sprite into yellow.
const STORM_SHADER := preload("res://resources/shaders/storm_robe.gdshader")
## Soft electric yellow of the variant's blood and hit sparks.
const STORM_BLOOD := Color(0.95, 0.85, 0.3)
## Cyan of the repel tell, so the nova reads apart from the golden one.
const VOLT_TELL := Color(0.55, 0.85, 1.0)

@export_group("Storm")
## Spots of the chain in the first phase.
@export var chain_points: int = 3
## Spots of the chain in the second phase.
@export var chain_points_phase_two: int = 4
## Seconds those spots warn before the discharge.
@export var chain_telegraph: float = 0.7
## Damage of each spot the player is standing on, and of the arc under the feet.
@export var chain_damage: int = 9
## px between two spots of the chain.
@export var chain_spacing: float = 90.0

@export_group("Dash")
## Damage of a dash that crosses the player (once per dash).
@export var dash_damage: int = 12
## Maximum slide length (px) of the dash, clamped to the hall.
@export var dash_distance: float = 400.0
## Seconds the slide lasts after its 0.12 s beat (the recipe's `time`).
@export var dash_time: float = 0.2

@export_group("Strike")
## Damage of each sky bolt.
@export var strike_damage: int = 14
## Seconds between a saved spot and the bolt landing on it (ring warning).
@export var strike_telegraph: float = 1.0
## Warning in the second phase (same window, kept as its own knob).
@export var strike_telegraph_phase_two: float = 1.0
## Radius (px) of each strike spot.
@export var strike_radius: float = 22.0
## Seconds between the three saved spots (and between their bolts).
@export var strike_bolt_gap: float = 0.5

@export_group("Aura")
## Radius (px) of the arcs crawling around the body (0 = none).
@export var crackle_radius: float = 15.0

## Last cast picked, so the chain never comes out twice in a row.
var _last_cast: int = Cast.BURST
## Arcs around the body, freed on death.
var _crackle: Node2D
## Persistent storm ceiling over the whole arena, freed on death.
var _cloud: SpriteFusionLightning
## Dash line locked when the cast is picked, so the wind-up already tells it.
var _dash_from_x := 0.0
var _dash_to_x := 0.0
var _dash_dir := 1.0
var _dash_age := 0.0
var _dash_active := false
var _dash_hit := false


func _init() -> void:
	super()
	# No storm theme exists yet: the fight borrows the base boss theme.
	music_theme = "boss"
	blood_color = STORM_BLOOD
	# One bolt, fired from 200 px/s: slow enough to be sidestepped.
	projectile_damage = 10.0
	projectile_speed = 200.0
	burst_count = 1
	burst_spread_deg = 0.0
	attack_cooldown = 2.4


func _ready() -> void:
	super()
	_apply_storm_robe()
	_build_crackle()
	_ensure_sky_cloud()


## The dash slides the body itself along the locked line; physics still runs so
## gravity and the floor stay in charge of Y. Everything else is the base boss.
func _physics_process(delta: float) -> void:
	if _dash_active:
		_advance_dash(delta)
	super(delta)


## The robe is the only thing a shader has to do here: the sprite stays the
## base one, so every animation (idle, walk, attack, death) gets it for free.
func _apply_storm_robe() -> void:
	if sprite == null:
		return
	var material := ShaderMaterial.new()
	material.shader = STORM_SHADER
	sprite.material = material


## Arcs crawling around the body while it lives. The wizard root is scaled ×2,
## so the aura is scaled ×0.5 to keep its radius in world pixels.
func _build_crackle() -> void:
	if crackle_radius <= 0.0:
		return
	_crackle = SpriteFusionLightning.new()
	_crackle.name = "Crackle"
	_crackle.position = Vector2(0.0, -25.0)
	_crackle.scale = Vector2(0.5, 0.5)
	add_child(_crackle)
	_crackle.call("play_crackle", crackle_radius)


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## The nova is still the answer to a player glued to the wizard; everything
## else mixes chain, strike and dash with bolts as filler, and none of the
## three special casts repeats without a breather.
func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	var options: Array[int] = [Cast.BURST, Cast.BURST, CAST_STRIKE, CAST_CHAIN, CAST_DASH]
	if _is_phase_two():
		options.append(CAST_STRIKE)
	if _last_cast == CAST_CHAIN:
		options.erase(CAST_CHAIN)
	if _last_cast == CAST_STRIKE:
		options.erase(CAST_STRIKE)
	if _last_cast == CAST_DASH:
		options.erase(CAST_DASH)
	_pending_cast = options[randi_range(0, options.size() - 1)]
	_last_cast = _pending_cast
	attack_animation = &"attack"
	if _pending_cast == CAST_DASH:
		_lock_dash()
	elif _pending_cast == CAST_STRIKE:
		# The samples and the cloud glow start at the cast pick, half a second
		# earlier than the impact frame (the first ring warns at once).
		_spawn_strike()


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		CAST_CHAIN:
			_spawn_chain()
		CAST_STRIKE:
			# Already started at the cast pick (`_pick_cast`).
			pass
		CAST_DASH:
			_spawn_dash()
		_:
			_shoot_burst()


## Cyan tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(VOLT_TELL, 0.12)


## Second phase: a fourth chain spot and a double strike, nothing else changes.
func _is_phase_two() -> bool:
	return health <= max_health * summon_below_health_ratio


# ---------------------------------------------------------------------------
# Chain
# ---------------------------------------------------------------------------

## One spot under the player and the rest to its sides, all grounded and
## clamped inside the hall. ChainNodes owns the warning, the damage and the
## arcs from here.
func _spawn_chain() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var points := _chain_spots()
	if points.size() < 2:
		return
	var chain := ChainNodes.new()
	chain.setup(self, points, chain_damage, chain_telegraph)
	parent.add_child(chain)
	chain.global_position = Vector2.ZERO


func _chain_spots() -> PackedVector2Array:
	var points := PackedVector2Array()
	var center := _player.global_position.x
	var count := chain_points_phase_two if _is_phase_two() else chain_points
	var offsets: Array = []
	match count:
		2:
			offsets = [-chain_spacing * 0.5, chain_spacing * 0.5]
		3:
			offsets = [-chain_spacing, 0.0, chain_spacing]
		4:
			offsets = [-chain_spacing * 1.5, -chain_spacing * 0.5, chain_spacing * 0.5, chain_spacing * 1.5]
		_:
			for i in count:
				offsets.append((float(i) - float(count - 1) * 0.5) * chain_spacing)
	for offset in offsets:
		var x := _clamp_hall_x(center + offset)
		var ground := Vector2(x, _ground_y_at(x))
		# Near a wall two spots can clamp onto each other: keep them apart.
		if not points.is_empty() and points[points.size() - 1].distance_to(ground) < 12.0:
			continue
		points.append(ground)
	return points


# ---------------------------------------------------------------------------
# Dash
# ---------------------------------------------------------------------------

## Locks the dash line when the cast starts: toward the player, or away when
## the wall leaves less than 64 px of room. The cyan tell and wind-up give the
## player half a second to leave the line or jump it.
func _lock_dash() -> void:
	_dash_from_x = _clamp_hall_x(global_position.x)
	var toward := 1.0
	if is_instance_valid(_player):
		toward = signf(_player.global_position.x - _dash_from_x)
		if is_zero_approx(toward):
			toward = 1.0
	var reach := clampf(dash_distance, 0.0, 800.0)
	var target := _clamp_hall_x(_dash_from_x + toward * reach)
	if absf(target - _dash_from_x) < 64.0:
		toward = -toward
		target = _clamp_hall_x(_dash_from_x + toward * reach)
	_dash_dir = toward
	_dash_to_x = target
	_set_facing_direction(_dash_dir < 0.0)
	_set_tell(DASH_TELL, DASH_LEAD + 0.25)


## Starts the slide at the attack impact, 0.12 s before the body actually moves,
## and spawns the Sprite Fusion `dash` VFX from the same from/to coordinates.
func _spawn_dash() -> void:
	_dash_from_x = _clamp_hall_x(global_position.x)
	_set_facing_direction(_dash_dir < 0.0)
	_dash_age = 0.0
	_dash_hit = false
	_dash_active = true
	var parent := get_parent()
	if parent == null:
		return
	var vfx := SpriteFusionMovement.new()
	parent.add_child(vfx)
	vfx.play_dash(_dash_from_x, _dash_to_x, _ground_y_at(_dash_from_x), dash_time)


func _advance_dash(delta: float) -> void:
	_dash_age += delta
	var t := _dash_age
	var d1 := DASH_LEAD + dash_time
	var x := _dash_from_x
	if t >= d1:
		x = _dash_to_x
	elif t >= DASH_LEAD:
		var u := clampf((t - DASH_LEAD) / dash_time, 0.0, 1.0)
		x = _dash_from_x + (_dash_to_x - _dash_from_x) * (1.0 - pow(1.0 - u, 1.6))
	global_position.x = x
	if not _dash_hit and t >= DASH_LEAD and t <= d1 and _dash_touches_player():
		_dash_hit = true
		_hit_player_with_dash()
	if t >= d1:
		_dash_active = false
		_set_tell(Color.WHITE, 0.2)


func _dash_touches_player() -> bool:
	if not is_instance_valid(_player):
		return false
	if not _player.has_method("hurt_rect"):
		return absf(_player.global_position.x - global_position.x) < 30.0
	var player_rect: Rect2 = _player.call("hurt_rect")
	return hurt_rect().intersects(player_rect)


func _hit_player_with_dash() -> void:
	if not is_instance_valid(_player):
		return
	if _player.has_method("take_damage_from"):
		_player.call("take_damage_from", dash_damage, global_position, 0.0, 0.0, 0.0, self)
	elif _player.has_method("take_damage"):
		_player.call("take_damage", dash_damage)


# ---------------------------------------------------------------------------
# Strike
# ---------------------------------------------------------------------------

func _strike_warning() -> float:
	return strike_telegraph_phase_two if _is_phase_two() else strike_telegraph


## Three sky bolts per cast (T-0187): from the cast pick, every
## `strike_bolt_gap` s the player's position is saved and a ring locks it;
## `strike_telegraph` s later a bolt lands on that saved spot. Starting at the
## pick (half a second before the impact frame) advances every saved spot by
## ~0.5 s. The spots trail the player by one warning: moving keeps dodging
## them, standing still eats the first one.
func _spawn_strike() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var warning := _strike_warning()
	for i in STRIKE_BOLTS:
		if i > 0:
			await get_tree().create_timer(strike_bolt_gap).timeout
			if not is_instance_valid(self) or _is_dead:
				return
		_spawn_strike_spot(warning)


## Saves the player's current spot, clamps it to the hall and grounds it:
## LightningStrike owns the ring, the damage and the bolt.
func _spawn_strike_spot(warning: float) -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var x := _clamp_hall_x(_player.global_position.x)
	var at := Vector2(x, _ground_y_at(x))
	_warn_sky(warning + 0.08, x)
	var strike := LightningStrike.new()
	strike.setup(self, at, strike_damage, warning, strike_radius)
	strike.struck.connect(_on_strike_struck.bind(x))
	parent.add_child(strike)
	strike.global_position = Vector2.ZERO


func _on_strike_struck(_hits: int, at_x: float) -> void:
	if is_instance_valid(_cloud):
		_cloud.flash_sky(at_x)


# ---------------------------------------------------------------------------
# Storm ceiling
# ---------------------------------------------------------------------------

## One persistent ceiling over the whole arena sky for the whole fight: the
## dungeon's hall bounds give the half width, the node sits at the hall centre
## on the floor line, and only its warning and flash change what it draws.
func _ensure_sky_cloud() -> bool:
	if is_instance_valid(_cloud):
		return true
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("lightning_vfx_enabled") and not bool(fx.call("lightning_vfx_enabled")):
		return false
	var parent := get_parent()
	if parent == null:
		return false
	var ground := _ground_y_at(global_position.x)
	if is_nan(ground):
		ground = global_position.y
	var left := global_position.x - 700.0
	var right := global_position.x + 700.0
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	if dungeon != null and dungeon.has_method("clamp_x_to_hall"):
		left = float(dungeon.call("clamp_x_to_hall", -1.0e12, 0.0))
		right = float(dungeon.call("clamp_x_to_hall", 1.0e12, 0.0))
	# Wide enough that the cloud never ends inside the view: the half hall plus
	# the whole viewport half, the camera X offset and a puff-radius margin.
	var half := maxf((right - left) * 0.5, 620.0) + 700.0
	_cloud = SpriteFusionLightning.new()
	_cloud.name = "StormSkyCloud"
	parent.add_child(_cloud)
	_cloud.global_position = Vector2((left + right) * 0.5, ground).round()
	_cloud.play_storm_sky(half)
	return is_instance_valid(_cloud)


## Lights the persistent cloud for `seconds`, focused on `at_x` (the player's
## clamped X by default). Called at cast pick and again when the ring spawns.
func _warn_sky(seconds: float, at_x: float = NAN) -> void:
	if not _ensure_sky_cloud():
		return
	var x := at_x
	if is_nan(x):
		if is_instance_valid(_player):
			x = _clamp_hall_x(_player.global_position.x)
		else:
			x = global_position.x
	_cloud.warn_sky(x, seconds)


# ---------------------------------------------------------------------------
# Death
# ---------------------------------------------------------------------------

## A last storm burst before the corpse plays, so the kill reads electric.
func _on_death() -> void:
	_dash_active = false
	if is_instance_valid(_crackle):
		_crackle.queue_free()
	if is_instance_valid(_cloud):
		_cloud.queue_free()
		_cloud = null
	_storm_burst()
	super()


func _storm_burst() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not bool(fx.call("lightning_vfx_enabled")):
		return
	var parent := get_parent()
	if parent == null:
		return
	var body := global_position + Vector2(0.0, -20.0)
	var spots := PackedVector2Array([body])
	for i in 4:
		var angle := TAU * float(i) / 4.0 + 0.6
		var at := body + Vector2(cos(angle), sin(angle) * 0.5) * 34.0
		spots.append(at)
		var impact := SpriteFusionLightning.new()
		parent.add_child(impact)
		impact.play_impact(at, 1.1)
	var chain := SpriteFusionLightning.new()
	parent.add_child(chain)
	chain.play_chain(spots, 0.5)
	if fx.has_method("shake"):
		fx.call("shake", 2.0, 0.2)
