class_name VikingClashGrab
extends EnemyGrab
## Viking: charges and locks his axe against the player's shield, pushing him
## back. Each SPACE pressed inside the green zone pushes the axe away.

const CHARGE_SPEED := 270.0
const LOCK_FRAME := 2
const HOLD_DISTANCE := 31.0
const PUSH_SPEED := 42.0
const SPARK_SECONDS := 0.22
const ICE := Color(0.55, 0.88, 1.0)

var _next_spark := 0.0
## Short shove after a key: positive pushes the viking away.
var _shove := 0.0


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.TIMING
	held_animation = &"defend"
	warn_seconds = 0.6
	approach_seconds = 0.34
	finish_seconds = 0.22
	fail_damage = 1.5
	fail_knockback = 360.0
	fail_knockup = 150.0
	escape_push = 340.0


func _approach() -> void:
	_enemy.velocity.x = _side * CHARGE_SPEED
	_freeze_attack(0)


func _caught() -> void:
	Sfx.play("viking_clash", randf_range(0.95, 1.05))
	_next_spark = 0.0
	_shove = 0.0
	_freeze_attack(LOCK_FRAME)


func _hold(delta: float) -> void:
	_shove = move_toward(_shove, 0.0, delta * 4.0)
	_target.drag_speed = _side * PUSH_SPEED * (1.0 - 2.2 * maxf(_shove, 0.0) - minf(_shove, 0.0) * 2.0)
	_follow_x(_target.global_position.x - _side * HOLD_DISTANCE, delta)
	var press := sin(_held_time * 18.0)
	_pose_sprite(Vector2(_side * press - _side * maxf(_shove, 0.0) * 8.0, 0.0))
	_target.hold_pose(Vector2(-_side * press * 0.5, 0.0), _side * 0.07)
	if _held_time >= _next_spark:
		_next_spark = _held_time + SPARK_SECONDS
		_fx("parry_ready", [_clash_point(), ICE])
		_fx("dust", [_target.global_position + Vector2(_side * 6.0, 25.0), 2, 0.6])


func _key_pressed(_key: Key, correct: bool) -> void:
	_shove = 1.0 if correct else -1.0
	if correct:
		_fx("parry_ready", [_clash_point(), Color(1.0, 0.85, 0.4)])


## The axe goes back and comes down on the open guard.
func _finish(t: float) -> void:
	_target.drag_speed = 0.0
	_freeze_attack(0 if t < 0.6 else 1)
	_pose_sprite(Vector2(-_side * 8.0 * (1.0 - t), 0.0))
	_target.held_animation = &"hurt"


func _finished(player: CharacterBody2D) -> void:
	player.apply_viking_curse()


func _clash_point() -> Vector2:
	return _target.global_position + Vector2(-_side * 15.0, -6.0)
