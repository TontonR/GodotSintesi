class_name WerewolfPinGrab
extends EnemyGrab
## Werewolf: pounces, pins the player on his back and snaps at his face. Each
## key of the REACT prompt pushes the jaws away; a late or wrong key is a small
## bite, and the second one ends in a maul that throws him away.

## Upward speed of the pounce (the arc ends on the player).
const POUNCE_HEIGHT := 230.0
## Bite of a missed key: fraction of `base_attack`.
const MISS_BITE := 0.5
## How long the jaws stay down after a miss (s).
const SNAP_SECONDS := 0.16

var _snap := 0.0




func _init() -> void:
	prompt_kind = GrabPrompt.Kind.REACT
	warn_seconds = 0.55
	approach_seconds = 0.7
	finish_seconds = 0.4
	fail_damage = 1.6
	fail_knockback = 240.0
	fail_knockup = 150.0
	escape_push = 200.0
	held_animation = &"hurt"
	# The pounce covers ground: it can start from beyond the bite range.
	max_start_distance = 150.0


func _approach() -> void:
	Sfx.play("wolf_growl", randf_range(0.95, 1.05))
	_leap(POUNCE_HEIGHT)
	_enemy._play_animation(&"jump", true)


## The landing of the pounce counts, not the take-off.
func _reaches(gap: Vector2) -> bool:
	return absf(gap.x) <= 34.0 and absf(gap.y) <= 34.0 and _enemy.velocity.y >= 0.0


func _caught() -> void:
	_enemy._play_animation(&"fall", true)
	if _enemy.sprite != null:
		_enemy.sprite.pause()
	_fx("dust", [_target.global_position + Vector2(0.0, 24.0), 8, 1.3])


func _hold(delta: float) -> void:
	_snap = maxf(_snap - delta, 0.0)
	# The wolf stands over the player, a bit to his own side.
	_follow_x(_target.global_position.x - _side * 10.0, delta)
	var lunge := sin(_held_time * 18.0) * 1.5 + _snap / SNAP_SECONDS * 6.0
	_pose_sprite(Vector2(lunge, -4.0 + _snap * 20.0))
	# On his back, a little shaken by the jaws.
	var t := clampf(_held_time / 0.15, 0.0, 1.0)
	_target.hold_pose(Vector2(0.0, 14.0 * t), -_side * PI * 0.5 * t)


func _key_pressed(_key: Key, correct: bool) -> void:
	if correct:
		_snap = 0.0
		_pose_sprite(Vector2(-4.0, -6.0))
		return
	_snap = SNAP_SECONDS
	_bite(roundi(_enemy.base_attack * MISS_BITE))
	_fx("shake", [1.8, 0.1])


## Maul: the jaws shake him and then fling him away.
func _finish(t: float) -> void:
	var shake := sin(t * 60.0) * 4.0 * (1.0 - t)
	_pose_sprite(Vector2(shake, -2.0))
	_target.hold_pose(Vector2(shake, 14.0 - 10.0 * t), -_side * PI * 0.5 * (1.0 - t), true)


func _finished(player: CharacterBody2D) -> void:
	_fx("dust", [player.global_position + Vector2(0.0, 24.0), 10, 1.5])
	_fx("shake", [4.0, 0.3])
