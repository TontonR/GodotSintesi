class_name ToadTongueGrab
extends EnemyGrab
## Mutant toad: shoots its tongue from where it sits, sticks it to the player
## and reels him in. Holding the key away from the toad (PULL) tears it off;
## otherwise he is swallowed and spat out, sticky and slowed.

## Tongue reach (px) and the speed it shoots out at (px/s).
const REACH := 150.0
const TONGUE_SPEED := 620.0
## Reel-in speed while held (px/s), and where the player ends up (px).
const REEL_SPEED := 38.0
const MOUTH_GAP := 18.0
## Spat out: slow of the saliva (movement multiplier and seconds).
const SPIT_SLOW := 0.6
const SPIT_SLOW_SECONDS := 2.5
const TONGUE_COLOR := Color(0.86, 0.36, 0.46)
const TONGUE_DARK := Color(0.45, 0.12, 0.2)

## Length the tongue has shot out so far (px).
var _tongue := 0.0


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.PULL
	warn_seconds = 0.6
	approach_seconds = REACH / TONGUE_SPEED + 0.08
	finish_seconds = 0.45
	fail_damage = 1.8
	fail_knockback = 280.0
	fail_knockup = 160.0
	escape_damage = 12.0
	escape_push = 0.0
	held_animation = &"hurt"
	max_start_distance = REACH - 10.0


func _process(delta: float) -> void:
	super(delta)
	if _state == State.APPROACH:
		_tongue = minf(_tongue + TONGUE_SPEED * delta, REACH)
	if _state == State.APPROACH or _state == State.HOLD or _state == State.FINISH:
		queue_redraw()
	elif _tongue > 0.0:
		_tongue = 0.0
		queue_redraw()


## The toad pulls away from the player: the key that counts is the far side.
func _configure_prompt(prompt_node: GrabPrompt) -> void:
	prompt_node.pull_key = KEY_D if _side > 0.0 else KEY_A


func _approach() -> void:
	Sfx.play("toad_croak", randf_range(0.95, 1.1))
	# The tongue moves, not the toad.
	_enemy.velocity.x = 0.0
	_tongue = 0.0
	_freeze_attack(0)


func _reaches(gap: Vector2) -> bool:
	_enemy.velocity.x = 0.0
	return absf(gap.x) <= _tongue and absf(gap.y) <= 40.0


func _caught() -> void:
	_target.drag_speed = -_side * REEL_SPEED


func _hold(_delta: float) -> void:
	_enemy.velocity.x = 0.0
	if absf(_gap().x) <= MOUTH_GAP + 6.0:
		_target.drag_speed = 0.0
	_tongue = absf(_mouth_to_target().x)
	var wobble := sin(_held_time * 12.0) * 2.0
	_target.hold_pose(Vector2(0.0, wobble * 0.5), -_side * 0.25)


func _key_pressed(_key: Key, _correct: bool) -> void:
	# Pulling back stretches the tongue for a moment.
	_target.drag_speed = -_side * REEL_SPEED * 0.4


## Swallowed: reeled into the mouth fast, then spat out.
func _finish(t: float) -> void:
	_target.drag_speed = 0.0
	var into := _mouth_to_target() * -1.0
	_target.hold_pose(into * minf(t * 1.6, 1.0), 0.0, true)
	_tongue = _mouth_to_target().length() * (1.0 - minf(t * 1.6, 1.0))


func _finished(player: CharacterBody2D) -> void:
	if player.has_method("apply_slow"):
		player.apply_slow(SPIT_SLOW, SPIT_SLOW_SECONDS)
	_fx("poison_burst", [_mouth(), 18.0, false])


func cancel() -> void:
	if is_instance_valid(_target):
		_target.drag_speed = 0.0
	_tongue = 0.0
	super()


func _on_prompt_finished(escaped: bool) -> void:
	if is_instance_valid(_target):
		_target.drag_speed = 0.0
	if escaped:
		_fx("poison_burst", [_target.global_position, 12.0, false])
	super(escaped)


func _mouth() -> Vector2:
	return _enemy._get_muzzle_position() if _enemy.has_method("_get_muzzle_position") else _enemy.body_rect().get_center()


func _mouth_to_target() -> Vector2:
	return _target.global_position + Vector2(0.0, -6.0) - _mouth()


func _draw() -> void:
	super()
	if _tongue <= 0.0 or not _target_alive():
		return
	var unscale := Vector2.ONE / global_scale
	draw_set_transform((_mouth() - global_position) * unscale, 0.0, unscale)
	var dir := _mouth_to_target().normalized()
	if _state == State.APPROACH:
		dir = Vector2(_side, 0.0)
	var tip := dir * _tongue
	draw_line(Vector2.ZERO, tip, TONGUE_DARK, 4.0)
	draw_line(Vector2.ZERO, tip, TONGUE_COLOR, 2.0)
	draw_circle(tip, 3.5, TONGUE_COLOR)
