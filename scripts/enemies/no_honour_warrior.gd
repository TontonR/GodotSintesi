class_name no_honour_warrior
extends EnemyBase
## No-honour warrior: stands, runs, swings and dies in place, chasing the
## player on sight. Its shield parries: once per `parry_cooldown` the window
## opens for `parry_window` seconds and an incoming hit is dodged with a roll
## that ends behind the player's back, trailed by ice-cyan sparks instead of
## the golden ones the player uses.

@export_group("Parry")
## Seconds the shield stays raised, when incoming hits are dodged for free.
@export var parry_window: float = 0.7
## Seconds between two shield raises, counted only while the player is detected.
@export var parry_cooldown: float = 2.5
## px/s cap of the roll; the real speed is fitted at roll start so the whole
## gap to the player's back fits inside the animation.
@export var roll_max_speed: float = 600.0
## px past the player the roll lands, on the side they are not facing.
@export var roll_offset: float = 48.0

## Ice-cyan tint for every parry cue, so it never reads as the player's gold.
const PARRY_TINT := Color(0.45, 0.85, 1.0)

## Remaining seconds of the current shield-up window.
var _parry_window_left: float = 0.0
## Remaining seconds until the next shield raise.
var _parry_cooldown_left: float = 0.0
## True while the roll runs: it carries i-frames and suspends the base behavior.
var _is_rolling: bool = false
## Seconds elapsed of the current roll.
var _roll_elapsed: float = 0.0
## Length of the `roll` animation, measured in `_ready()` so the dash never
## runs longer than the tumble.
var _roll_duration: float = 0.75
## World X the roll is heading for (the player's back).
var _roll_target_x: float = 0.0
## px/s the current roll actually travels at.
var _roll_speed: float = 0.0


func _init() -> void:
	max_health = 55.0
	base_attack = 11.0
	speed_movement = 50.0
	attack_cooldown = 2.0

	idle_animation = &"idle"
	move_animation = &"walk"
	attack_animation = &"attack"

	attack_impact_delay = 0.15
	attack_duration = 0.4


func _ready() -> void:
	# Fallbacks in case the scene does not have the exports wired.
	if not sprite:
		sprite = get_node_or_null("Pivot/NoHonourWarrior")
	if not detection_area:
		detection_area = get_node_or_null("Pivot/detection_area")
	if not attack_range:
		attack_range = get_node_or_null("Pivot/attack_range")
	if not flip_pivot:
		flip_pivot = get_node_or_null("Pivot")

	super()
	# The first raise waits a full cooldown so the opening hits land.
	_parry_cooldown_left = parry_cooldown
	# Measured from the SpriteFrames: the dash must end as the roll stands up.
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(&"roll"):
		var fps := sprite.sprite_frames.get_animation_speed(&"roll")
		if fps > 0.0:
			_roll_duration = float(sprite.sprite_frames.get_frame_count(&"roll")) / fps


func _physics_process(delta: float) -> void:
	# The roll owns the body: gravity, the dash and `move_and_slide` run here
	# so nothing re-chases or re-centers the sprite mid-tumble.
	if _is_rolling and not _is_dead:
		_step_roll(delta)
		return
	_update_parry(delta)
	super(delta)


## Raises the shield with a `parry_ready` cue, then closes it and restarts the
## cooldown. Idle while no player is detected, so the cue never spams the map.
func _update_parry(delta: float) -> void:
	if _is_dead or not is_instance_valid(_player):
		return
	if _parry_window_left > 0.0:
		_parry_window_left = maxf(_parry_window_left - delta, 0.0)
		if _parry_window_left <= 0.0:
			_parry_cooldown_left = parry_cooldown
	elif _parry_cooldown_left > 0.0:
		_parry_cooldown_left = maxf(_parry_cooldown_left - delta, 0.0)
	else:
		_parry_window_left = parry_window
		_parry_fx(&"parry_ready")


## A raised shield turns the hit into a roll: no damage, ice-cyan sparks, and
## the warrior tumbles to the player's back. The window closes on use, and the
## roll itself is i-frames, so it cannot be punished out of it either.
func take_damage(amount: float, critical: bool = false) -> void:
	if _is_dead:
		return
	if _is_rolling:
		return
	if _parry_window_left > 0.0:
		_start_roll()
		return
	super.take_damage(amount, critical)


## Picks the landing spot (the side the player is not facing), takes control of
## `_physics_process` and plays `roll`. With no player to flank the hit is still
## eaten, but there is nowhere to tumble to.
func _start_roll() -> void:
	_parry_window_left = 0.0
	_parry_cooldown_left = parry_cooldown
	_parry_fx(&"parry")
	if not is_instance_valid(_player):
		return

	var behind := -1.0 if _player.is_facing_right() else 1.0
	_roll_target_x = _player.global_position.x + behind * roll_offset
	# Face the way we travel, so the roll never plays mirrored backwards.
	_set_facing_direction(_roll_target_x < global_position.x)

	var gap := absf(_roll_target_x - global_position.x)
	_roll_speed = minf(gap / maxf(_roll_duration * 0.6, 0.05), roll_max_speed)
	_roll_elapsed = 0.0
	_is_rolling = true
	_play_animation(&"roll", true)


## Gravity plus the roll dash. The target stops the warrior inside its own
## reach, so it settles a beat before the animation ends instead of sliding.
func _step_roll(delta: float) -> void:
	if not flying_enemy and not is_on_floor():
		velocity.y += gravity * delta
	var gap := _roll_target_x - global_position.x
	velocity.x = signf(gap) * _roll_speed if absf(gap) > 1.0 else 0.0
	if not flying_enemy and is_on_floor() and velocity.x != 0.0:
		_try_step_up(signf(velocity.x))
	move_and_slide()

	_roll_elapsed += delta
	if _roll_elapsed >= _roll_duration:
		_end_roll()


## Hands the body back to the base behavior, now standing behind the player.
func _end_roll() -> void:
	_is_rolling = false
	velocity.x = 0.0
	_play_animation(idle_animation)


## Parry FX at the same height as the hit flash (`scripts/fx.gd`), tinted ice
## cyan so the cue never looks like the player's own golden window. Both cues
## aim at the player; the shield cue is a short pulse inside the 0.7 s raise
## (the warrior can keep walking, so the cue must not trail behind it).
func _parry_fx(cue: StringName) -> void:
	var fx := _fx()
	if fx:
		var aim := 0.0
		if is_instance_valid(_player):
			var delta := _player.global_position - global_position
			if delta.length_squared() >= 1.0:
				aim = delta.angle()
		var at := global_position + Vector2(0.0, -20.0)
		if cue == &"parry_ready":
			fx.call(cue, at, PARRY_TINT, aim, minf(parry_window, 0.22))
		else:
			fx.call(cue, at, PARRY_TINT, aim)


func _hit_cue() -> String:
	return "hit_armor"


func _perform_melee_hit() -> void:
	Sfx.play("viking_clash", randf_range(0.98, 1.1))
	super()


## Drops the body collider (the corpse no longer blocks) and plays `death`
## before freeing the node.
func _on_death() -> void:
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(&"death"):
		sprite.play(&"death")
		await sprite.animation_finished
	queue_free()
