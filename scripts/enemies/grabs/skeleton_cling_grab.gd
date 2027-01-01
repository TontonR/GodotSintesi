class_name SkeletonClingGrab
extends EnemyGrab
## Skeleton: leaps onto the player's back and bites him until he is shaken off
## by alternating A and D.

const LEAP_SPEED := 250.0
const CLING_FRAME := 6
const BITE_SECONDS := 0.9
const BITE_DAMAGE := 3

var _next_bite := BITE_SECONDS
## Side the player is throwing himself to (-1, 0, 1).
var _swing := 0.0


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.ALTERNATE
	grabs_from_behind = true
	warn_seconds = 0.55
	approach_seconds = 0.62
	fail_damage = 0.9
	fail_knockback = 170.0
	fail_knockup = 120.0
	finish_seconds = 0.2
	escape_push = 420.0


func _approach() -> void:
	Sfx.play("skeleton_clink", randf_range(0.95, 1.1))
	_leap(LEAP_SPEED)
	_freeze_attack(CLING_FRAME)


func _reaches(gap: Vector2) -> bool:
	return _enemy.velocity.y > 0.0 and absf(gap.x) <= 24.0 and absf(gap.y) <= 52.0


func _caught() -> void:
	_next_bite = BITE_SECONDS
	_swing = 0.0
	_enemy._set_facing_direction(_side < 0.0)
	_enemy.z_index = 11


func _hold(delta: float) -> void:
	_cling(delta, 0.0)
	if _held_time >= _next_bite:
		_next_bite += BITE_SECONDS
		_bite(BITE_DAMAGE)


func _key_pressed(key: Key, correct: bool) -> void:
	if correct:
		_swing = -1.0 if key == KEY_A else 1.0


func _finish(t: float) -> void:
	_cling(get_physics_process_delta_time(), sin(t * PI) * 5.0)


func _finished(player: CharacterBody2D) -> void:
	_fx("shake", [2.2, 0.2])
	_enemy.velocity = Vector2(-signf(player.velocity.x) * 60.0, -160.0)


## The skeleton hangs from the neck and both swing to the same side.
func _cling(delta: float, lunge: float) -> void:
	_follow_x(_target.global_position.x - _side * 11.0, delta)
	var shiver := sin(_held_time * 30.0) * 0.6
	_pose_sprite(Vector2(_swing * 9.0 + shiver + _side * lunge, -17.0))
	_target.hold_pose(Vector2(_swing * 6.0, 2.0), _swing * 0.24 + _side * 0.1)
