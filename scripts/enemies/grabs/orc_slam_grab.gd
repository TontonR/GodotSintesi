class_name OrcSlamGrab
extends EnemyGrab
## Orc: charges, lifts the player over his head and, if he does not break free
## by mashing SPACE, slams him into the ground.

const CHARGE_SPEED := 240.0
const ARMS_UP_FRAME := 2
const SLAM_FRAME := 5
## Height of the lifted player over his own standing center (px).
const LIFT := 50.0
const LIFT_SECONDS := 0.22


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.MASH
	finish_seconds = 0.34
	fail_damage = 1.5
	fail_knockback = 130.0
	fail_knockup = 170.0


func _approach() -> void:
	_enemy.velocity.x = _side * CHARGE_SPEED
	_freeze_attack(0)


## The orc is wide: his body stops against the player's a bit before 38 px.
func _reaches(gap: Vector2) -> bool:
	return absf(gap.x) <= 46.0 and absf(gap.y) <= 30.0


func _caught() -> void:
	Sfx.play("enemy_roar", randf_range(0.9, 1.05))
	_freeze_attack(ARMS_UP_FRAME)


func _hold(delta: float) -> void:
	_follow_x(_target.global_position.x - _side * 26.0, delta)
	var t := ease(clampf(_held_time / LIFT_SECONDS, 0.0, 1.0), 0.4)
	var sway := sin(_held_time * 7.0) * 2.0
	_pose_sprite(Vector2(sway * 0.5, 0.0))
	_target.hold_pose(_over_head() * t + Vector2(sway, 0.0), -_side * PI * 0.5 * t)


## A last pull upwards, then straight down in front of the orc.
func _finish(t: float) -> void:
	if t < 0.55:
		_target.hold_pose(_over_head() + Vector2(0.0, -12.0 * t / 0.55), -_side * PI * 0.5, true)
		return
	if _enemy.sprite != null and _enemy.sprite.frame != SLAM_FRAME:
		_freeze_attack(SLAM_FRAME)
	var fall := pow((t - 0.55) / 0.45, 2.0)
	var top := _over_head() + Vector2(0.0, -12.0)
	_target.hold_pose(top.lerp(Vector2(0.0, 18.0), fall), -_side * PI * 0.5, true)


func _finished(player: CharacterBody2D) -> void:
	var feet := player.global_position + Vector2(0.0, 25.0)
	_fx("dust", [feet + Vector2(-8.0, 0.0), 9, 1.6])
	_fx("dust", [feet + Vector2(8.0, 0.0), 9, 1.6])
	_fx("shake", [5.0, 0.35])


func _over_head() -> Vector2:
	return Vector2(_enemy.global_position.x - _target.global_position.x, -LIFT)
