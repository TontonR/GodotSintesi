class_name WizardGripGrab
extends EnemyGrab
## Boss wizards: a telekinetic grip from where they stand. The player is lifted
## into the air, spun and, unless he types a long sequence in time, slammed into
## the floor. Every elemental variant shares it; the glow takes its blood colour.

## Grip reach (px) and seconds the spell takes to close once it is cast.
const REACH := 120.0
## Height and spin of the lifted player.
const LIFT := 46.0
const LIFT_SECONDS := 0.35
## A long sequence: this is the boss.
const SEQUENCE_KEYS := 6
const SEQUENCE_SECONDS := 4.6
const GLOW_COLOR := Color(0.72, 0.42, 1.0)

var _glow := GLOW_COLOR


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.SEQUENCE
	warn_seconds = 0.75
	approach_seconds = 0.25
	finish_seconds = 0.5
	fail_damage = 1.4
	fail_knockback = 220.0
	fail_knockup = 120.0
	escape_damage = 20.0
	escape_stun = 1.6
	escape_push = 0.0
	held_animation = &"hurt"
	max_start_distance = REACH


func setup(enemy: EnemyBase) -> void:
	super(enemy)
	# Each elemental variant bleeds its own colour; the grip takes a bit of it.
	var tint := enemy.blood_color
	_glow = Color(tint.r, tint.g, tint.b).lerp(GLOW_COLOR, 0.35)


func _process(delta: float) -> void:
	super(delta)
	if _state == State.HOLD or _state == State.FINISH or _state == State.APPROACH:
		queue_redraw()


func _configure_prompt(prompt_node: GrabPrompt) -> void:
	prompt_node.length = SEQUENCE_KEYS
	prompt_node.total_seconds = SEQUENCE_SECONDS


func _approach() -> void:
	Sfx.play("magic_cast_big", randf_range(0.95, 1.05))
	# The spell travels, not the wizard.
	_enemy.velocity.x = 0.0
	_freeze_attack(0)


func _reaches(gap: Vector2) -> bool:
	_enemy.velocity.x = 0.0
	return absf(gap.x) <= REACH and absf(gap.y) <= 48.0


func _caught() -> void:
	_freeze_attack(2)
	_fx("shake", [1.2, 0.2])


func _hold(_delta: float) -> void:
	_enemy.velocity.x = 0.0
	var t := ease(clampf(_held_time / LIFT_SECONDS, 0.0, 1.0), 0.4)
	var bob := sin(_held_time * 5.0) * 3.0
	var spin := sin(_held_time * 3.0) * 0.35
	_target.hold_pose(Vector2(0.0, -LIFT * t + bob), spin * t)


func _key_pressed(_key: Key, correct: bool) -> void:
	if not correct:
		# A wrong key tightens the grip.
		_bite(3)


## Up a little more, then down hard.
func _finish(t: float) -> void:
	if t < 0.4:
		_target.hold_pose(Vector2(0.0, -LIFT - 14.0 * t / 0.4), PI * t, true)
		return
	var fall := pow((t - 0.4) / 0.6, 2.0)
	_target.hold_pose(Vector2(0.0, lerpf(-LIFT - 14.0, 16.0, fall)), PI * 0.4, true)


func _finished(player: CharacterBody2D) -> void:
	var feet := player.global_position + Vector2(0.0, 25.0)
	_fx("dust", [feet + Vector2(-8.0, 0.0), 10, 1.7])
	_fx("dust", [feet + Vector2(8.0, 0.0), 10, 1.7])
	_fx("shake", [5.0, 0.35])


## A beam of light from the hand to the held player.
func _draw() -> void:
	super()
	if not _target_alive() or (_state != State.HOLD and _state != State.FINISH and _state != State.APPROACH):
		return
	var unscale := Vector2.ONE / global_scale
	var hand := _enemy.body_rect().get_center() + Vector2(signf(_gap().x) * 10.0, -6.0)
	draw_set_transform((hand - global_position) * unscale, 0.0, unscale)
	var to := _target.global_position + _target_offset() - hand
	if _state == State.APPROACH:
		to = to * clampf(1.0 - _left / maxf(approach_seconds, 0.001), 0.0, 1.0)
	var flicker := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.03)
	var outer := _glow
	outer.a = 0.35 * flicker
	draw_line(Vector2.ZERO, to, outer, 6.0)
	draw_line(Vector2.ZERO, to, Color(1, 1, 1, 0.8 * flicker), 1.5)
	if _state != State.APPROACH:
		var ring := _glow
		ring.a = 0.7
		draw_arc(to, 18.0 + sin(Time.get_ticks_msec() * 0.01) * 2.0, 0.0, TAU, 20, ring, 1.5)


## Where the drawn player is while lifted (the body stays on the floor).
func _target_offset() -> Vector2:
	if _state == State.HOLD:
		return Vector2(0.0, -LIFT * ease(clampf(_held_time / LIFT_SECONDS, 0.0, 1.0), 0.4))
	return Vector2(0.0, -LIFT * 0.6) if _state == State.FINISH else Vector2.ZERO
