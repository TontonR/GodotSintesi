class_name EnemyGrab
extends Node2D
## Grab attack of an enemy: warning ring → approach → hold with a key prompt →
## escape or finisher. This base owns the flow and the safety (death, unload,
## parry, dodge); each enemy's move lives in `scripts/enemies/grabs/` and only
## overrides the hooks at the end of the file.
##
## Guard does not stop a grab. It is avoided by being in the air, walking out of
## reach or with a perfect parry. While busy, the enemy's own AI does not run.

enum State { IDLE, WARN, APPROACH, HOLD, FINISH, RECOVER }

## Seconds standing still after missing, as a reward for dodging.
const MISS_SECONDS := 0.8
const PUSH_SECONDS := 0.25
const WARN_COLOR := Color(1.0, 0.16, 0.12)
## Normal attacks the enemy must throw before its first grab, and between two.
const ATTACKS_BETWEEN_GRABS := 1

# Tuning of each move, set in the child's `_init()`.
var warn_seconds := 0.65
var approach_seconds := 0.28
## Seconds of the finisher, from the failed prompt to the hit.
var finish_seconds := 0.0
var escape_damage := 15.0
var escape_stun := 1.3
var escape_push := 260.0
## Failed escape: multiple of `base_attack`, then the throw.
var fail_damage := 1.4
var fail_knockback := 260.0
var fail_knockup := 190.0
var prompt_kind := GrabPrompt.Kind.MASH
## Farthest gap (px) at which the grab can start: wide-reach moves (leap,
## tongue, spell) are rolled outside the melee range and need a limit.
var max_start_distance := INF
## True if the player ends up with the enemy behind him.
var grabs_from_behind := false
## Player animation while held.
var held_animation: StringName = &"hurt"

var _enemy: EnemyBase
var _target: CharacterBody2D
var _prompt: GrabPrompt
var _state := State.IDLE
var _left := 0.0
var _held_time := 0.0
var _cooldown := 0.0
## Normal attacks thrown since the last grab (or since spawning).
var _attacks_since_grab := 0
var _push := 0.0
## Direction from the enemy to the player when the approach starts.
var _side := 1.0
## Sideways speed of the approach, kept every frame: a step edge that stops the
## enemy for a moment must not end the charge or the leap.
var _approach_speed := 0.0
var _sprite_position := Vector2.ZERO
var _sprite_scale := Vector2.ONE


func setup(enemy: EnemyBase) -> void:
	_enemy = enemy
	z_index = 12
	if enemy.sprite != null:
		_sprite_position = enemy.sprite.position
		_sprite_scale = enemy.sprite.scale
	# The first grab never opens the fight.
	_cooldown = enemy.grab_cooldown * 0.4


func is_busy() -> bool:
	return _state != State.IDLE


## Rolls the grab when the enemy could attack. Returns true if it starts;
## false means the enemy throws its normal attack, which is counted. The first
## attack of an enemy is never a grab and two grabs never come in a row.
func try_start(player: CharacterBody2D) -> bool:
	var ready := _state == State.IDLE and _cooldown <= 0.0
	ready = ready and _attacks_since_grab >= ATTACKS_BETWEEN_GRABS
	if ready and randf() < _enemy.grab_chance and start(player):
		return true
	_attacks_since_grab += 1
	return false


func start(player: CharacterBody2D) -> bool:
	if player == null or not player.has_method("can_be_grabbed") or not player.can_be_grabbed():
		return false
	if absf(player.global_position.x - _enemy.global_position.x) > max_start_distance:
		return false
	_attacks_since_grab = 0
	_target = player
	_cooldown = _enemy.grab_cooldown
	Sfx.play("grab_warn", randf_range(0.95, 1.05))
	_set_state(State.WARN, warn_seconds)
	_enemy._play_animation(_enemy.idle_animation, true)
	return true


## Runs instead of the AI; `EnemyBase` applies gravity before and moves after.
func step(delta: float) -> void:
	_left -= delta
	if _state != State.RECOVER and not _target_alive():
		cancel()
		return
	match _state:
		State.WARN:
			_face_target()
			_enemy.velocity.x = 0.0
			if _left <= 0.0:
				_side = signf(_gap().x) if absf(_gap().x) > 1.0 else 1.0
				_set_state(State.APPROACH, approach_seconds)
				_approach()
				_approach_speed = _enemy.velocity.x
		State.APPROACH:
			_enemy.velocity.x = _approach_speed
			if _target.is_on_floor() and _reaches(_gap()):
				_catch()
			elif _left <= 0.0:
				_recover(MISS_SECONDS, 0.0)
		State.HOLD:
			_held_time += delta
			_hold(delta)
		State.FINISH:
			_enemy.velocity.x = 0.0
			_finish(clampf(1.0 - _left / maxf(finish_seconds, 0.001), 0.0, 1.0))
			if _left <= 0.0:
				_land_finisher()
		State.RECOVER:
			_push = maxf(_push - delta, 0.0)
			_enemy.velocity.x = -_side * escape_push * (_push / PUSH_SECONDS)
			if _left <= 0.0:
				_set_state(State.IDLE, 0.0)


## Ends everything and frees the player: death, chunk unload, lost target.
func cancel() -> void:
	if is_instance_valid(_prompt):
		_prompt.queue_free()
	_prompt = null
	if is_instance_valid(_target) and _target.grabber() == _enemy:
		_target.end_grab()
	_target = null
	_restore_sprite()
	_set_state(State.IDLE, 0.0)


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _state == State.WARN:
		queue_redraw()


func _exit_tree() -> void:
	cancel()


# ------------------------------------------------------------------------------
# Flow
# ------------------------------------------------------------------------------

func _catch() -> void:
	# A perfect parry answers the grab with the normal parry feedback.
	if _target.is_parrying_from(_enemy.global_position):
		_target.take_damage_from(0, _enemy.global_position, 0.0, 0.0, 0.0, _enemy)
		_recover(escape_stun, PUSH_SECONDS)
		return
	if not _target.can_be_grabbed():
		_recover(MISS_SECONDS, 0.0)
		return
	_enemy.velocity = Vector2.ZERO
	_held_time = 0.0
	_target.begin_grab(_enemy, _side > 0.0 if grabs_from_behind else _side < 0.0)
	_target.held_animation = held_animation
	_set_state(State.HOLD, INF)
	_prompt = GrabPrompt.new()
	_configure_prompt(_prompt)
	_prompt.setup(_target, prompt_kind)
	_prompt.pressed.connect(_on_prompt_pressed)
	_prompt.finished.connect(_on_prompt_finished)
	# Probes and tools run without a current scene: the root holds it then.
	var holder: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	holder.add_child(_prompt)
	_fx("shake", [1.6, 0.16])
	_caught()


func _on_prompt_pressed(key: Key, correct: bool) -> void:
	if _state != State.HOLD or not _target_alive():
		return
	_target.struggle(1.0 if correct else 0.4)
	_fx("shake", [0.7 if correct else 1.4, 0.07])
	_key_pressed(key, correct)


func _on_prompt_finished(escaped: bool) -> void:
	_prompt = null
	if _state != State.HOLD or not _target_alive():
		return
	if not escaped:
		Sfx.play("grab_deny", randf_range(0.95, 1.05))
		_set_state(State.FINISH, finish_seconds)
		return
	Sfx.play("grab_escape", randf_range(0.95, 1.08))
	var player := _target
	player.end_grab()
	_fx("parry", [
		player.global_position + Vector2(_side * -16.0, -14.0), Color.TRANSPARENT,
		INF, GameSettings.get_instance().tr_key("grab.free"),
	])
	player.velocity = Vector2(_side * 110.0, -150.0)
	_recover(escape_stun, PUSH_SECONDS)
	_enemy.take_damage(escape_damage)


func _land_finisher() -> void:
	Sfx.play("grab_finisher", randf_range(0.95, 1.05))
	var player := _target
	player.end_grab()
	player.take_damage_from(
		roundi(_enemy.base_attack * fail_damage), _enemy.global_position,
		fail_knockback, 0.3, fail_knockup, _enemy, true
	)
	_fx("shake", [3.0, 0.25])
	if not player.is_dead():
		_finished(player)
	_recover(MISS_SECONDS, 0.0)


func _recover(seconds: float, push: float) -> void:
	_push = push
	_restore_sprite()
	_set_state(State.RECOVER, seconds)
	_enemy._play_animation(_enemy.idle_animation, true)


func _set_state(state: State, seconds: float) -> void:
	_state = state
	_left = seconds
	queue_redraw()


# ------------------------------------------------------------------------------
# Helpers for the moves
# ------------------------------------------------------------------------------

func _target_alive() -> bool:
	return is_instance_valid(_target) and _target.is_inside_tree() and not _target.is_dead()


## From the enemy's body to the player's (the player origin is his center).
func _gap() -> Vector2:
	return _target.global_position - _enemy.body_rect().get_center()


func _face_target() -> void:
	if absf(_gap().x) > 5.0:
		_enemy._set_facing_direction(_gap().x < 0.0)


## Walks the enemy to `x` without teleporting him through walls.
func _follow_x(x: float, delta: float) -> void:
	_enemy.velocity.x = clampf((x - _enemy.global_position.x) / maxf(delta, 0.001), -260.0, 260.0)


## Jumps so that the arc ends on the player.
func _leap(height_speed: float) -> void:
	# A player higher up gets a higher jump, so the arc clears the step.
	height_speed += maxf(-_gap().y, 0.0) * 4.0
	var air := 2.0 * height_speed / maxf(_enemy.gravity, 1.0)
	_enemy.velocity = Vector2(clampf(_gap().x / air, -260.0, 260.0), -height_speed)


## No enemy has grab art: one frozen drawing of the attack plays the part.
func _freeze_attack(frame: int) -> void:
	var sprite := _enemy.sprite
	if sprite == null or not sprite.sprite_frames.has_animation(_enemy.attack_animation):
		return
	sprite.play(_enemy.attack_animation)
	sprite.pause()
	sprite.frame = frame


## Moves and scales only the drawing (world px), keeping the feet in place.
func _pose_sprite(offset: Vector2, factor: Vector2 = Vector2.ONE) -> void:
	if _enemy.sprite == null:
		return
	# The pivot is mirrored when the enemy faces left.
	var mirror := Vector2(_enemy.flip_pivot.scale.x if _enemy.flip_pivot != null else 1.0, 1.0)
	_enemy.sprite.position = _sprite_position * factor + offset * mirror / _enemy.scale
	_enemy.sprite.scale = _sprite_scale * factor


func _restore_sprite() -> void:
	if is_instance_valid(_enemy) and _enemy.sprite != null:
		_pose_sprite(Vector2.ZERO)
		_enemy.sprite.self_modulate = Color.WHITE
		_enemy.z_index = 0


func _bite(amount: int) -> void:
	_target.take_damage_from(amount, _enemy.global_position, 0.0, 0.0, 0.0, _enemy, true)


func _fx(method: String, args: Array) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null:
		fx.callv(method, args)


## Red ring that closes on the enemy, with a "!" above it.
func _draw() -> void:
	if _state != State.WARN:
		return
	var rect := _enemy.body_rect()
	# The enemy root is scaled: draw in world pixels.
	var unscale := Vector2.ONE / global_scale
	draw_set_transform((rect.get_center() - global_position) * unscale, 0.0, unscale)
	var t := clampf(1.0 - _left / warn_seconds, 0.0, 1.0)
	var color := WARN_COLOR
	color.a = 0.45 + 0.55 * t
	draw_arc(Vector2.ZERO, lerpf(46.0, 24.0, t), 0.0, TAU, 28, color, 2.0)
	var top := -rect.size.y * 0.5 - 34.0
	draw_rect(Rect2(-3, top - 1, 6, 12), Color(0.1, 0.02, 0.04))
	draw_rect(Rect2(-3, top + 12, 6, 6), Color(0.1, 0.02, 0.04))
	draw_rect(Rect2(-2, top, 4, 10), WARN_COLOR)
	draw_rect(Rect2(-2, top + 13, 4, 4), WARN_COLOR)


# ------------------------------------------------------------------------------
# Hooks of each move
# ------------------------------------------------------------------------------

## Tunes the prompt before `setup()` (length, seconds, the key to hold...).
func _configure_prompt(_prompt_node: GrabPrompt) -> void:
	pass


## Start of the approach: sets the velocity (a charge, a leap...).
func _approach() -> void:
	pass


## True if the enemy catches a player standing at `gap`.
func _reaches(gap: Vector2) -> bool:
	return absf(gap.x) <= 38.0 and absf(gap.y) <= 26.0


func _caught() -> void:
	pass


## Every physics frame of the hold; `_held_time` counts from the catch.
func _hold(_delta: float) -> void:
	pass


func _key_pressed(_key: Key, _correct: bool) -> void:
	pass


## The finisher, `t` from 0 to 1 along `finish_seconds`.
func _finish(_t: float) -> void:
	pass


## Extra effects right after the finisher's damage.
func _finished(_player: CharacterBody2D) -> void:
	pass
