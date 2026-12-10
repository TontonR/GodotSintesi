class_name electric_wizard
extends bad_faith_wizard
## Storm variant of the Bad Faith Wizard, *Wizard of the Storm* (T-0161): the
## boss of a red-forest castle. Same body, phase break, teleport and arena
## portal as the base wizard; what changes is the kit:
##
##   * a yellow robe through `storm_robe.gdshader` (a multiply tint cannot turn
##     purple into yellow) and soft electric blood,
##   * a chain of 3 electric spots on the floor (4 in the second phase) that
##     warns for 0.7 s, then arcs from one to the next and bursts on each spot,
##   * a horizontal beam at chest height, telegraphed 0.7 s (0.6 in phase 2)
##     and dodged by jumping or walking out of the stretch,
##   * a charged bolt as filler, whose clean hit applies the screen shock,
##   * the repel nova, kept as it is but read in cyan,
##   * no summons at all: no knights, no second wave and no 75 % damage cut.
##
## Every attack is telegraphed and dodgeable: nothing here hurts on its own.
## `Cast.FIRE` never comes out, so the dark fire column does not exist here.

## Casts that are not in the base enum (BURST/FIRE/REPEL).
const CAST_CHAIN := 7
const CAST_BEAM := 8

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
## Damage of each spot the player is standing on.
@export var chain_damage: int = 9
## px between two spots of the chain.
@export var chain_spacing: float = 90.0

@export_group("Beam")
## Damage of the horizontal ray.
@export var beam_damage: int = 14
## Seconds the ray warns before firing.
@export var beam_telegraph: float = 0.7
## Shorter warning in the second phase.
@export var beam_telegraph_phase_two: float = 0.6
## Seconds the ray is on.
@export var beam_active: float = 0.3
## Length (px) of the stretch it covers, centred on the player.
@export var beam_length: float = 320.0
## Seconds between the two shots of the second phase.
@export var beam_second_gap: float = 0.9
## Whether the second phase fires the beam twice per cast.
@export var beam_twice_in_phase_two: bool = true

@export_group("Aura")
## Radius (px) of the arcs crawling around the body (0 = none).
@export var crackle_radius: float = 15.0

## Last cast picked, so the chain never comes out twice in a row.
var _last_cast: int = Cast.BURST
## Arcs around the body, freed on death.
var _crackle: Node2D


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
## else alternates chain and beam with bolts as filler, and the chain never
## repeats without a breather.
func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	var options: Array[int] = [Cast.BURST, Cast.BURST, CAST_BEAM, CAST_CHAIN]
	if _is_phase_two():
		options.append(CAST_BEAM)
	if _last_cast == CAST_CHAIN:
		options.erase(CAST_CHAIN)
	if _last_cast == CAST_BEAM:
		options.erase(CAST_BEAM)
	_pending_cast = options[randi_range(0, options.size() - 1)]
	_last_cast = _pending_cast
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		CAST_CHAIN:
			_spawn_chain()
		CAST_BEAM:
			_spawn_beam()
		_:
			_shoot_burst()


## Cyan tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(VOLT_TELL, 0.12)


## Second phase: faster beam and a fourth chain spot, nothing else changes.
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
# Beam
# ---------------------------------------------------------------------------

## A stretch of the arena at the player's chest height. `secondary` marks the
## second shot of the phase, which never schedules a third.
func _spawn_beam(secondary: bool = false) -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var warning := beam_telegraph_phase_two if _is_phase_two() else beam_telegraph
	var half := beam_length * 0.5
	var min_x := _clamp_hall_x(-1000000.0)
	var max_x := _clamp_hall_x(1000000.0)
	var center := _player.global_position.x
	var left := clampf(center - half, min_x, max_x)
	var right := clampf(center + half, min_x, max_x)
	# Hugging a wall leaves a short stretch: slide it to cover the full length.
	if right - left < beam_length * 0.45:
		if center - min_x < max_x - center:
			left = min_x
			right = minf(min_x + beam_length, max_x)
		else:
			right = max_x
			left = maxf(max_x - beam_length, min_x)
	var chest := _player.global_position.y + 7.0
	var beam := ElectricBeam.new()
	beam.setup(
		Vector2(left, _ground_y_at(left)),
		Vector2(right, _ground_y_at(right)),
		chest,
		beam_damage,
		warning,
		beam_active,
		self
	)
	parent.add_child(beam)
	beam.global_position = Vector2.ZERO
	if _is_phase_two() and beam_twice_in_phase_two and not secondary:
		_second_beam(warning)


## Second shot of the phase, 0.9 s after the first window closes. Aimed again:
## it re-reads the player, so standing still is not a safe answer.
func _second_beam(warning: float) -> void:
	await get_tree().create_timer(warning + beam_active + beam_second_gap).timeout
	if not is_instance_valid(self) or _is_dead:
		return
	_spawn_beam(true)


# ---------------------------------------------------------------------------
# Death
# ---------------------------------------------------------------------------

## A last storm burst before the corpse plays, so the kill reads electric.
func _on_death() -> void:
	if is_instance_valid(_crackle):
		_crackle.queue_free()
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
