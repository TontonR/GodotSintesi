class_name SlimeSwallowGrab
extends EnemyGrab
## Slime: hops on the player and swallows him. A short key sequence bursts it
## from the inside; otherwise it spits him out, sticky and slow.

const LEAP_SPEED := 260.0
## Size of the full slime against its normal one.
const FULL := Vector2(1.9, 3.1)
const DIGEST_SECONDS := 1.0
const DIGEST_DAMAGE := 2

var _next_bite := DIGEST_SECONDS
var _bulge := 0.0
## Distance from the middle of the drawing's cell to the middle of the slime.
var _center := 0.0


func _init() -> void:
	prompt_kind = GrabPrompt.Kind.SEQUENCE
	warn_seconds = 0.6
	approach_seconds = 0.66
	finish_seconds = 0.3
	escape_damage = 18.0
	fail_damage = 1.5
	fail_knockback = 240.0
	fail_knockup = 300.0


func _approach() -> void:
	_leap(LEAP_SPEED)


func _reaches(gap: Vector2) -> bool:
	return _enemy.velocity.y > 0.0 and absf(gap.x) <= 18.0 and absf(gap.y) <= 46.0


func _caught() -> void:
	Sfx.play("slime_squish", randf_range(0.9, 1.05))
	_next_bite = DIGEST_SECONDS
	_bulge = 0.0
	var sprite := _enemy.sprite
	sprite.play(_enemy.idle_animation)
	sprite.pause()
	sprite.frame = 0
	_center = _art_center(sprite)
	_enemy.z_index = 11


func _hold(delta: float) -> void:
	_follow_x(_target.global_position.x, delta)
	_bulge = move_toward(_bulge, 0.0, delta * 4.0)
	_swallow(clampf(_held_time / 0.2, 0.0, 1.0))
	if _held_time >= _next_bite:
		_next_bite += DIGEST_SECONDS
		_bite(DIGEST_DAMAGE)


func _key_pressed(_key: Key, correct: bool) -> void:
	_bulge = 1.0 if correct else -0.6


## It flattens and spits him upwards.
func _finish(t: float) -> void:
	_cover(FULL * Vector2(1.0 + 0.35 * t, 1.0 - 0.45 * t))


func _finished(player: CharacterBody2D) -> void:
	player.apply_slow(0.6, 2.5)
	_fx("enemy_hit", [player.global_position, 0.0, false, _enemy.blood_color, true])


## Scales the slime with its body, not its cell, centred on the player.
func _cover(size: Vector2) -> void:
	var facing := -1.0 if _enemy._is_facing_left else 1.0
	var shift := _center * _sprite_scale.x * _enemy.scale.x * size.x * facing
	_pose_sprite(Vector2(-shift, 0.0), size)


func _art_center(sprite: AnimatedSprite2D) -> float:
	var image := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame).get_image()
	return image.get_used_rect().get_center().x - image.get_width() * 0.5


func _swallow(t: float) -> void:
	var wobble := sin(_held_time * 9.0) * 0.06
	var size := Vector2.ONE.lerp(FULL, t)
	size *= Vector2(1.0 + wobble + _bulge * 0.22, 1.0 - wobble + _bulge * 0.12)
	_cover(size)
	# See-through, so the player is visible inside.
	_enemy.sprite.self_modulate = Color(1.0, 1.0, 1.0, lerpf(1.0, 0.62, t))
	_target.hold_pose(
		Vector2(sin(_held_time * 3.0) * 3.0, -5.0 + cos(_held_time * 4.0) * 2.0),
		sin(_held_time * 2.6) * 0.35
	)
