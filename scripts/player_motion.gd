class_name PlayerMotion
extends RefCounted
## Visual-only polish of the player sprite: squash and stretch, lean, per-frame
## alignment and the choice of air frames. It never touches the body, the
## collider or the velocity, so the physics and the probes stay the same.
##
## The pack's run and jump frames are not centred in their 128 px cell (the head
## travels up to 22 px between run frames) and the jump frames carry their own
## lift, which the body already does. `ALIGN` cancels both.

## Texture-pixel correction per animation frame, measured from the art.
const ALIGN := {
	&"run_right": [
		Vector2(-10, 0), Vector2(1, 0), Vector2(6, 0), Vector2(-2, 0),
		Vector2(-12, 0), Vector2(1, 0), Vector2(9, 0),
	],
	&"jump": [
		Vector2(-16, 0), Vector2(-12, 17), Vector2(3, 17), Vector2(4, 6),
		Vector2(-10, 0), Vector2(-24, 0),
	],
	&"hurt": [Vector2(-6, 0), Vector2(-6, 0)],
}

## Frames of the `jump` animation by moment.
const FRAME_RISE := 1
const FRAME_APEX := 2
const FRAME_FALL := 3
const FRAME_LAND := 4
## Below this vertical speed (px/s) the body counts as being at the top.
const APEX_SPEED := 90.0
## Seconds off the floor before the air pose shows (a step is not a jump).
const AIR_GRACE := 0.06
## Seconds the landing crouch is held when standing still.
const LAND_HOLD := 0.14
## Ground speed (px/s) at which each cycle plays at its authored speed.
const WALK_REFERENCE := 85.0
const RUN_REFERENCE := 150.0

## Horizontal shear at full running speed: the head goes ahead of the feet.
const LEAN_AT_RUN := 0.16
const RUN_SPEED := 221.0
const SPRING_STIFFNESS := 420.0
const SPRING_DAMPING := 24.0
const STRETCH_LIMIT := 0.22

var _player: CharacterBody2D
var _sprite: AnimatedSprite2D
var _base: Transform2D
var _feet := Vector2(0.0, 27.0)
var _stretch := 0.0
var _stretch_speed := 0.0
var _lean := 0.0
var _shake := 0.0
var _air_time := 0.0
var _fall_speed := 0.0
var _land_left := 0.0
var _was_facing_right := true
# Pose given by an enemy that holds the player, in world px and radians.
var _held := Vector2.ZERO
var _held_goal := Vector2.ZERO
var _held_angle := 0.0
var _held_angle_goal := 0.0


func _init(player: CharacterBody2D, sprite: AnimatedSprite2D) -> void:
	_player = player
	_sprite = sprite
	_base = sprite.transform
	sprite.frame_changed.connect(_align_frame)
	sprite.animation_changed.connect(_align_frame)
	_align_frame()


## Takeoff: the body stretches upwards.
func jump() -> void:
	_air_time = AIR_GRACE
	_land_left = 0.0
	_stretch_speed += 4.6


## A short jolt, used while the player fights an enemy grab.
func jolt(amount: float = 1.0) -> void:
	_shake = minf(_shake + amount, 2.0)
	_stretch_speed += 1.6 * amount


func hold(offset: Vector2, angle: float, snap: bool) -> void:
	_held_goal = offset
	_held_angle_goal = angle
	if snap:
		_held = offset
		_held_angle = angle


func release() -> void:
	hold(Vector2.ZERO, 0.0, false)


## True when the air pose should replace the ground cycle.
func is_airborne() -> bool:
	return _air_time >= AIR_GRACE


func is_landing() -> bool:
	return _land_left > 0.0


## `jump` is not played as a clip: the vertical speed picks the drawing, so it
## always matches the real arc (short hops, potions, falls from a ledge).
func play_air() -> void:
	var vy := _player.velocity.y
	var frame := FRAME_APEX
	if vy < -APEX_SPEED:
		frame = FRAME_RISE
	elif vy > APEX_SPEED:
		frame = FRAME_FALL
	_hold_jump(frame)


func play_landing() -> void:
	_hold_jump(FRAME_LAND)


## Cycle speed follows the ground speed, so the feet do not slide.
func play_ground(animation: StringName) -> void:
	var reference := RUN_REFERENCE if animation == &"run_right" else WALK_REFERENCE
	_sprite.speed_scale = clampf(absf(_player.velocity.x) / reference, 0.6, 2.0)
	_sprite.play(animation)


func _hold_jump(frame: int) -> void:
	_sprite.speed_scale = 1.0
	if _sprite.animation != &"jump":
		_sprite.animation = &"jump"
	_sprite.pause()
	_sprite.frame = frame


## Called every physics frame after the body moved.
func track(delta: float, facing_right: bool) -> void:
	_land_left = maxf(_land_left - delta, 0.0)
	if _player.is_on_floor():
		if _air_time >= AIR_GRACE and _fall_speed > 140.0:
			_land_left = LAND_HOLD
			_stretch_speed -= clampf(_fall_speed / 90.0, 2.0, 6.5)
		_air_time = 0.0
		_fall_speed = 0.0
	else:
		_air_time += delta
		_fall_speed = maxf(_player.velocity.y, 0.0)
	if facing_right != _was_facing_right:
		_was_facing_right = facing_right
		# The pivot mirrors at once: mirroring the lean too keeps the body
		# tilted the way it was really going, which reads as a brake.
		_lean = -_lean
		_stretch_speed -= 1.2


## Draws the pose. `still` drops the lean (attacks, guard, cutscenes).
func update(delta: float, facing_right: bool, still: bool) -> void:
	var step := minf(delta, 1.0 / 30.0)
	_stretch_speed += (-_stretch * SPRING_STIFFNESS - _stretch_speed * SPRING_DAMPING) * step
	_stretch = clampf(_stretch + _stretch_speed * step, -STRETCH_LIMIT, STRETCH_LIMIT)

	var target := 0.0
	if not still:
		var forward := _player.velocity.x * (1.0 if facing_right else -1.0)
		target = clampf(forward / RUN_SPEED, -1.0, 1.0) * LEAN_AT_RUN
	_lean = lerpf(_lean, target, 1.0 - exp(-12.0 * step))

	_shake = maxf(_shake - step * 6.0, 0.0)
	var jitter := Vector2(randf_range(-1.0, 1.0), 0.0) * _shake * 1.5

	# Scaled and sheared around the feet, so they never leave the floor.
	var pose := Transform2D(
		Vector2(1.0 - _stretch * 0.8, 0.0), Vector2(-_lean, 1.0 + _stretch), Vector2.ZERO
	)
	pose.origin = _feet - pose.basis_xform(_feet) + jitter

	var blend := 1.0 - exp(-22.0 * step)
	_held = _held.lerp(_held_goal, blend)
	_held_angle = lerpf(_held_angle, _held_angle_goal, blend)
	# The pivot is mirrored when facing left; the held pose is in world space.
	var mirror := 1.0 if facing_right else -1.0
	var held := Transform2D(_held_angle * mirror, Vector2(_held.x * mirror, _held.y))
	_sprite.transform = held * pose * _base


func _align_frame() -> void:
	var offsets: Array = ALIGN.get(_sprite.animation, [])
	_sprite.offset = offsets[_sprite.frame] if _sprite.frame < offsets.size() else Vector2.ZERO
