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
