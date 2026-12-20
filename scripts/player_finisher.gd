class_name PlayerFinisher
extends Node2D
## God of War style finisher. When an enemy is low on health
## (`EnemyBase.finisher_health_ratio`) and close, a pulsing Q shows over it;
## pressing Q plays a scripted move that always kills it, heals a little and
## keeps the player safe while it lasts. Every enemy has its own move
## (`EnemyBase.finisher_style`): the knight's body moves (jumps, slides, spins)
## are drawn over his frames with `player.hold_pose()`, the enemy's with its
## sprite (sinks, swells, flies), plus ghost trails, sword arcs, sparks and
## blood. `player.gd` calls `update()` every physics frame and, while
## `is_active()`, drives the body with `drag_speed`, `animation` and `frame`.

const KEY := KEY_Q
## Gap (px) from the player to the enemy where the prompt shows.
const REACH_X := 64.0
const REACH_Y := 40.0
## Health given back by every finisher.
const HEAL := 8
const GOLD := Color(1.0, 0.84, 0.4)
const GOLD_DARK := Color(0.85, 0.62, 0.24)
const DISC := Color(0.07, 0.05, 0.08)
const KEY_TEXT := Color(0.96, 0.93, 0.86)
const SHADOW := Color(0, 0, 0, 0.55)
const SLASH := Color(1.0, 0.95, 0.8)
## Red glow of an enemy that can be finished (`self_modulate`, pulsing).
const WEAK_GLOW := Color(1.7, 0.55, 0.45)
## Slow motion on the killing blow: game speed factor and real seconds.
const SLOW_MO := 0.25
const SLOW_MO_SECONDS := 0.2
## Seconds between two ghosts of the knight while he moves fast.
const GHOST_EVERY := 0.035

## Per move: length (s) and the gap (px) the knight dashes to before it.
const STYLES := {
	&"generic": {"length": 0.85, "gap": 24.0},
	&"crush": {"length": 1.15, "gap": 22.0},
	&"shatter": {"length": 1.0, "gap": 20.0},
	&"launch": {"length": 1.3, "gap": 24.0},
	&"burst": {"length": 1.05, "gap": 20.0},
	&"slide": {"length": 1.2, "gap": 52.0},
	&"pin": {"length": 1.15, "gap": 20.0},
}
## Seconds of the dash that opens every move.
const DASH := 0.16
## The knight is drawn over the enemy while the move lasts (slides, jumps on it).
const Z_LIFT := 6

## Player animation while active, and the frame to hold (-1 = play it).
var animation: StringName = &"attack_1"
var frame := -1
## Horizontal speed of the body while active (the dash to the enemy).
var drag_speed := 0.0
## Enemy the prompt is over (or the one being finished).
var target: EnemyBase

var _player: CharacterBody2D
var _active := false
var _time := 0.0
var _before := 0.0
var _style: StringName = &"generic"
var _length := 0.85
var _gap := 24.0
var _side := 1.0
var _key_was_down := false
var _killed := false
var _struck := false
var _pulse := 0.0
var _ghost_left := 0.0
var _ghosting := false
## Knight's drawn offset (world px) and tilt (forward-relative), this frame.
var _body := Vector2.ZERO
var _body_angle := 0.0
## Enemy sprite at rest, to move it and put it back.
var _rest_position := Vector2.ZERO
var _rest_rotation := 0.0
var _rest_scale := Vector2.ONE
var _enemy_half_height := 16.0
## Sword arcs drawn in world space: {at, aim, radius, span, life, age}.
var _slashes: Array[Dictionary] = []
## Enemy wearing the red glow right now (restored when it changes).
var _glowing: EnemyBase


func setup(player: CharacterBody2D) -> void:
	_player = player
	top_level = true
	z_index = 30


func is_active() -> bool:
	return _active


## Every physics frame of the player, before the grab and input checks.
func update(delta: float) -> void:
	_pulse += delta
	global_position = Vector2.ZERO
	var key_down := Input.is_key_pressed(KEY)
	var just_pressed := key_down and not _key_was_down
	_key_was_down = key_down
	for slash in _slashes:
		slash["age"] += delta
	_slashes = _slashes.filter(func(s: Dictionary) -> bool: return s["age"] < s["life"])
	if _active:
		_step(delta)
	else:
		target = _find_target()
		if target != null and just_pressed:
			_start()
	_update_glow()
	queue_redraw()


## The finishable enemy pulses red, like a stunned enemy in God of War.
func _update_glow() -> void:
	var wanted: EnemyBase = target if not _active else null
	if _glowing != wanted:
		if is_instance_valid(_glowing) and _glowing.sprite != null:
			_glowing.sprite.self_modulate = Color.WHITE
		_glowing = wanted
	if is_instance_valid(_glowing) and _glowing.sprite != null:
		var beat := 0.5 + 0.5 * sin(_pulse * 8.0)
		_glowing.sprite.self_modulate = Color.WHITE.lerp(WEAK_GLOW, 0.35 + 0.65 * beat)


## Ends everything at once: the player died, a door, a teleport.
func cancel() -> void:
	if not _active:
		return
	_end()
	if is_instance_valid(target) and not _killed:
		_restore_enemy()
		target.end_finisher()
	target = null


func _can_start() -> bool:
	return (
		_player.control_enabled and not _player.door_transition and not _player.is_dead()
		and not _player.is_grabbed() and not _player.is_frozen_now() and _player.is_on_floor()
	)


func _find_target() -> EnemyBase:
	if not _can_start():
		return null
	var best: EnemyBase = null
	var best_gap := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as EnemyBase
		if enemy == null or not enemy.is_inside_tree() or not enemy.can_be_finished():
			continue
		var gap := enemy.global_position - _player.global_position
		if absf(gap.x) > REACH_X or absf(gap.y) > REACH_Y:
			continue
		if absf(gap.x) < best_gap:
			best_gap = absf(gap.x)
			best = enemy
	return best


func _start() -> void:
	_active = true
	_time = 0.0
	_before = 0.0
	_killed = false
	_struck = false
	_ghosting = false
	_style = target.finisher_style if STYLES.has(target.finisher_style) else &"generic"
	_length = STYLES[_style]["length"]
	_gap = STYLES[_style]["gap"]
	var gap := target.global_position.x - _player.global_position.x
	_side = signf(gap) if absf(gap) > 1.0 else (1.0 if _player.is_facing_right() else -1.0)
	_player.face_towards(_side > 0.0)
	_player.stop_combat_for_finisher()
	target.begin_finisher()
	if target.sprite != null:
		_rest_position = target.sprite.position
		_rest_rotation = target.sprite.rotation
		_rest_scale = target.sprite.scale
	_enemy_half_height = target.body_rect().size.y * 0.5
	_anim(&"attack_1")
	_player.z_index += Z_LIFT
	_tween_zoom(1.35)
	_bars().hold(self, true)


func _end() -> void:
	_player.z_index -= Z_LIFT
	_active = false
	drag_speed = 0.0
	frame = -1
	_ghosting = false
	_player.hold_pose(Vector2.ZERO, 0.0, true)
	_tween_zoom(1.0)
	_bars().hold(self, false)


func _step(delta: float) -> void:
	if (not _killed and not is_instance_valid(target)) or _player.is_dead():
		cancel()
		return
	_before = _time
	_time += delta
	_body = Vector2.ZERO
	_body_angle = 0.0
	# Every move opens with a dash to its own striking distance.
	drag_speed = 0.0
	if _time < DASH and not _killed:
		var stand_x := target.global_position.x - _side * _gap
		drag_speed = clampf((stand_x - _player.global_position.x) / maxf(DASH - _time, delta), -420.0, 420.0)
	call("_move_" + String(_style))
	_player.hold_pose(_body, _body_angle, true)
	if _ghosting:
		_ghost_left -= delta
		if _ghost_left <= 0.0:
			_ghost_left = GHOST_EVERY
			_ghost()
	if _time >= _length:
		if not _killed:
			_kill()
		_end()
		target = null


# ------------------------------------------------------------------------------
# The moves. `_time` is the time since Q; `_side` the forward direction (+1/-1).
# ------------------------------------------------------------------------------

## Any other enemy: two quick swings and a thrust.
func _move_generic() -> void:
	var t := _time
	if _at(DASH):
		_anim(&"attack_2")
		_hit_spark(1.6)
		_arc(-0.6, 26.0, 2.2)
	if _at(0.4):
		_anim(&"attack_3")
		_hit_spark(2.2)
		_arc(0.0, 30.0, 1.4)
	if t > DASH and t < 0.52:
		_enemy(Vector2(_wobble(t) + 6.0 * _ramp(t, DASH, 0.52), 0.0), 0.0, Vector2.ONE)
	if _at(0.52):
		_strike(4.5)
	if _at(0.62):
		_kill()


## Orc: a cut at the knee brings him down, the knight jumps and splits his head.
func _move_crush() -> void:
	var t := _time
	if _at(0.08):
		_hit_spark(1.4)
		_arc(0.9, 24.0, 1.6)
	# Down on one knee.
	if t > 0.12 and not _struck:
		var kneel := _ramp(t, 0.12, 0.26)
		_enemy(Vector2(_wobble(t) * (1.0 - kneel), 7.0 * kneel), -0.18 * kneel, Vector2(1.0, 1.0 - 0.08 * kneel))
	# Jump: up and forward, sword held high.
	if _at(0.3):
		_anim(&"attack_3", 0)
		_ghosting = true
	if t >= 0.3 and t < 0.66:
		var k := _ramp(t, 0.3, 0.66)
		_body = Vector2(_side * 8.0 * k, -42.0 * sin(k * PI) - 6.0 * k)
		_body_angle = lerpf(-0.25, 0.35, k)
	if _at(0.56):
		_anim(&"attack_3")
	if _at(0.66):
		_ghosting = false
		_strike(6.0)
		_arc(PI * 0.5, 34.0, 1.2)
		_dust(10, 1.8)
	# Crushed into the ground.
	if _struck:
		var squash := _ramp(t, 0.66, 0.74)
		_enemy(Vector2(0.0, 7.0 + 6.0 * squash), -0.18, Vector2(1.0 + 0.3 * squash, 1.0 - 0.45 * squash))
	if t >= 0.66 and t < 0.86:
		var k := _ramp(t, 0.66, 0.86)
		_body = Vector2(_side * 8.0, 4.0 * sin(k * PI))
		_body_angle = 0.35 * (1.0 - k)
	if _at(1.0):
		_kill()


## Skeleton: a shield bash rattles it, a spinning cut breaks it to pieces.
func _move_shatter() -> void:
	var t := _time
	if t < 0.24:
		_anim(&"defend")
		_body = Vector2(_side * 10.0 * sin(_ramp(t, 0.06, 0.24) * PI), 0.0)
	if _at(0.15):
		_hit_spark(2.0)
		_fx("block", [target.body_rect().get_center(), Color(1, 1, 1, 0.9), 0.0 if _side > 0.0 else PI])
		target.finisher_push(Vector2(_side * 110.0, -70.0))
	if t > 0.15 and not _struck:
		_enemy(Vector2.ZERO, 0.35 * sin(_ramp(t, 0.15, 0.6) * PI * 3.0), Vector2.ONE)
	# The spin: one whole turn with ghosts, following the skeleton.
	if _at(0.26):
		_anim(&"attack_2")
		_ghosting = true
	if t >= 0.26 and t < 0.6:
		var k := _ramp(t, 0.26, 0.6)
		drag_speed = _side * 170.0 * (1.0 - k)
		_body = Vector2(0.0, -10.0 * sin(k * PI))
		_body_angle = TAU * ease(k, 0.6)
	if _at(0.4):
		_arc(0.0, 30.0, TAU * 0.6)
	if _at(0.6):
		_ghosting = false
		_strike(5.0)
		_arc(-0.4, 34.0, 1.8)
	if _struck:
		var k := _ramp(t, 0.6, 0.72)
		_enemy(Vector2(4.0 * k, -6.0 * k), 0.9 * k, Vector2(1.0 + 0.1 * k, 1.0 - 0.1 * k))
	if _at(0.72):
		_kill()


## Viking: the axe bounces off the sword, the knight crouches and an uppercut
## throws him spinning into the air; he crashes down.
func _move_launch() -> void:
	var t := _time
	if _at(0.1):
		_hit_spark(1.8)
		_fx("block", [target.body_rect().get_center(), Color(1, 0.9, 0.6, 0.9), PI if _side > 0.0 else 0.0])
	if t > 0.1 and t < 0.38:
		_enemy(Vector2(3.0 * _ramp(t, 0.1, 0.2), 0.0), -0.2 * _ramp(t, 0.1, 0.2), Vector2.ONE)
	# Crouch.
	if t >= 0.2 and t < 0.38:
		_anim(&"attack_2", 0)
		var k := _ramp(t, 0.2, 0.3)
		_body = Vector2(0.0, 6.0 * k)
		_body_angle = 0.3 * k
	# Uppercut.
	if _at(0.38):
		_anim(&"attack_2")
		_ghosting = true
		target.finisher_push(Vector2(_side * 150.0, -400.0))
		_strike(5.5)
		_arc(-PI * 0.5, 32.0, 1.6)
	if t >= 0.38 and t < 0.62:
		var k := _ramp(t, 0.38, 0.62)
		_body = Vector2(_side * 4.0, -24.0 * sin(k * PI))
		_body_angle = lerpf(-0.4, 0.0, k)
	if _at(0.62):
		_ghosting = false
	# Spinning through the air.
	if _struck and not _killed:
		_enemy(Vector2.ZERO, (t - 0.38) * 14.0, Vector2.ONE)
	if not _killed and t > 0.75 and is_instance_valid(target) and target.is_on_floor():
		_dust(10, 1.8)
		_fx("shake", [4.0, 0.25])
		_kill()


## Slime: the sword goes in, the slime swells around it and bursts.
func _move_burst() -> void:
	var t := _time
	if _at(0.12):
		_anim(&"attack_3")
		_arc(0.0, 22.0, 0.8)
		_hit_spark(1.5)
	if t >= 0.24 and not _struck:
		_anim(&"attack_3", 4)
		var k := _ramp(t, 0.24, 0.7)
		_body = Vector2(_side * 4.0 + randf_range(-1.0, 1.0) * k, 0.0)
		var swell := 1.0 + 0.6 * k + 0.08 * sin(t * 40.0) * k
		_enemy(Vector2.ZERO, 0.0, Vector2(swell, swell * (1.0 - 0.05 * sin(t * 30.0))))
		if target.sprite != null:
			target.sprite.modulate = Color.WHITE.lerp(Color(2.0, 2.0, 2.0), k * 0.6)
	if _at(0.7):
		var at := target.body_rect().get_center()
		_strike(5.0)
		_fx("poison_burst", [at, 34.0, true])
		_kill()
	# Thrown back by the burst.
	if t >= 0.7:
		var k := _ramp(t, 0.7, 0.95)
		_anim(&"hurt", 0)
		_body = Vector2(-_side * 10.0 * sin(k * PI * 0.5), -4.0 * sin(k * PI))
		_body_angle = -0.3 * (1.0 - k)


## Werewolf: it pounces, the knight slides under it, turns and stabs it from
## below, then slams it into the ground.
func _move_slide() -> void:
	var t := _time
	var under := (_gap + 30.0) * _side
	# The wolf leaps over.
	if t > DASH and not _struck:
		var leap := sin(_ramp(t, DASH, 0.44) * PI)
		_enemy(Vector2(-6.0 * leap, -14.0 * leap), -0.25 * leap, Vector2.ONE)
	# The slide: low, leaning back, all the way past the wolf.
	if _at(DASH):
		_anim(&"attack_1", 0)
		_ghosting = true
	if t >= DASH and t < 0.42:
		var k := ease(_ramp(t, DASH, 0.42), 0.5)
		_body = Vector2(under * k, 5.0)
		_body_angle = -0.8
		_dust_trail(t)
	if _at(0.42):
		_player.face_towards(_side < 0.0)
		_anim(&"attack_3")
		_ghosting = false
	# Up into its back.
	if t >= 0.42:
		var k := _ramp(t, 0.42, 0.56)
		_body = Vector2(under, 5.0 * (1.0 - k) - 12.0 * sin(k * PI))
		_body_angle = -0.8 * (1.0 - k)
	if _at(0.54):
		_strike(5.0)
		_arc(-PI * 0.5, 30.0, 1.4, -_side)
	if _struck and not _killed:
		var lift := _ramp(t, 0.54, 0.68)
		var slam := _ramp(t, 0.7, 0.8)
		var y := -18.0 * lift * (1.0 - slam) + 4.0 * slam
		_enemy(Vector2(0.0, y), 0.5 * lift * (1.0 - slam), Vector2(1.0 + 0.25 * slam, 1.0 - 0.3 * slam))
	if _at(0.8):
		_dust(12, 1.8)
		_fx("shake", [4.5, 0.25])
	if _at(0.95):
		_kill()
	if _time + get_physics_process_delta_time() >= _length:
		_commit_body(under)


## Toad: the knight jumps on its back, drives the sword down and flattens it.
func _move_pin() -> void:
	var t := _time
	var top := Vector2(_side * _gap, -_enemy_half_height * 1.3)
	if _at(DASH):
		_anim(&"attack_3", 0)
		_ghosting = true
	if t >= DASH and t < 0.42:
		var k := _ramp(t, DASH, 0.42)
		_body = top * k + Vector2(0.0, -26.0 * sin(k * PI))
		_body_angle = -0.2 + 0.2 * k
	if _at(0.42):
		_ghosting = false
		_anim(&"attack_3")
	if t >= 0.42 and t < 0.8:
		_body = top
		if not _struck:
			var press := _ramp(t, 0.42, 0.58)
			_enemy(Vector2.ZERO, 0.0, Vector2(1.0 + 0.1 * press, 1.0 - 0.15 * press))
	if _at(0.58):
		var at := target.body_rect().get_center()
		_strike(5.0)
		_arc(PI * 0.5, 28.0, 1.0)
		_fx("poison_burst", [at, 26.0, false])
	if _struck and not _killed:
		var flat := _ramp(t, 0.58, 0.66)
		_enemy(Vector2.ZERO, 0.0, Vector2(1.1 + 0.35 * flat, 0.85 - 0.5 * flat))
	# Hop back down beside it.
	if t >= 0.8:
		var k := _ramp(t, 0.8, 1.05)
		_anim(&"attack_3", 0)
		_body = top.lerp(Vector2.ZERO, k) + Vector2(0.0, -14.0 * sin(k * PI))
	if _at(0.86):
		_kill()


# ------------------------------------------------------------------------------
# Helpers for the moves
# ------------------------------------------------------------------------------

## True on the frame the clock passes `seconds`.
func _at(seconds: float) -> bool:
	return _before < seconds and _time >= seconds


func _ramp(t: float, from: float, to: float) -> float:
	return clampf((t - from) / maxf(to - from, 0.001), 0.0, 1.0)


func _wobble(t: float) -> float:
	return sin(t * 70.0) * 1.5


## Knight animation; `hold` freezes it on that frame. A new clip starts at 0.
func _anim(clip: StringName, hold: int = -1) -> void:
	if animation != clip or frame != hold:
		animation = clip
		frame = hold
		if hold < 0:
			_player.animated_sprite.stop()


## Moves the enemy's drawing: offset in world px (x forward, away from the
## knight), tilt, and a scale that keeps its feet on the floor.
func _enemy(offset: Vector2, angle: float, size: Vector2) -> void:
	if _killed or not is_instance_valid(target) or target.sprite == null:
		return
	var mirror := target.flip_pivot.scale.x if target.flip_pivot != null else 1.0
	var feet := (1.0 - size.y) * _enemy_half_height
	var world := Vector2(offset.x * _side, offset.y + feet)
	target.sprite.position = _rest_position + Vector2(world.x * mirror, world.y) / target.scale
	target.sprite.rotation = _rest_rotation + angle * _side * mirror
	target.sprite.scale = _rest_scale * size


func _restore_enemy() -> void:
	if is_instance_valid(target) and target.sprite != null:
		target.sprite.position = _rest_position
		target.sprite.rotation = _rest_rotation
		target.sprite.scale = _rest_scale
		target.sprite.modulate = Color.WHITE
		target.sprite.self_modulate = Color.WHITE


## The killing blow: blood, gold text, flash, slow motion and the heal. The
## enemy is still there (it can fly or swell on); `_kill()` removes it.
func _strike(shake: float) -> void:
	if _struck or not is_instance_valid(target):
		return
	_struck = true
	var at := target.body_rect().get_center()
	var emit_blood := target.has_blood and not target.shatters
	_fx("enemy_hit", [at, target.health, true, target.blood_color, emit_blood, target.shatters, target.shatter_color])
	_fx("parry", [at + Vector2(0.0, -12.0), GOLD, INF, GameSettings.get_instance().tr_key("finisher.done")])
	_fx("shake", [shake, 0.3])
	_bars().flash(0.85, Color(1.0, 0.92, 0.85))
	_slow_motion()
	_player.heal(HEAL)


func _kill() -> void:
	if _killed:
		return
	if not _struck:
		_strike(4.0)
	_killed = true
	if is_instance_valid(target):
		_restore_enemy()
		target.finish_off(false)


## A blow that lands: white flash on the enemy and a small shake.
func _hit_spark(strength: float) -> void:
	if not is_instance_valid(target):
		return
	_fx("shake", [strength, 0.08])
	_bars().flash(0.2, Color(1.0, 0.85, 0.7))
	if target.sprite != null:
		target.sprite.modulate = Color(2.2, 2.2, 2.2)
		var tween := target.create_tween()
		tween.tween_property(target.sprite, "modulate", Color.WHITE, 0.12)


## A sword arc in front of the knight: `aim` 0 = forward, -PI/2 = up.
func _arc(aim: float, radius: float, span: float, facing: float = 0.0) -> void:
	var f := _side if facing == 0.0 else facing
	var center := _player.global_position + _body + Vector2(f * 8.0, -8.0)
	var angle := aim if f > 0.0 else PI - aim
	_slashes.append({"at": center, "aim": angle, "radius": radius, "span": span, "life": 0.18, "age": 0.0})


func _dust(amount: int, strength: float) -> void:
	if not _killed and is_instance_valid(target):
		var feet := Vector2(target.global_position.x, target.body_rect().end.y)
		_fx("dust", [feet, amount, strength])


func _dust_trail(t: float) -> void:
	if int(t * 40.0) != int(_before * 40.0):
		_fx("dust", [_player.global_position + _body + Vector2(0.0, 22.0), 2, 0.8])


## A gold ghost of the knight's current drawing that fades away.
func _ghost() -> void:
	var sprite: AnimatedSprite2D = _player.animated_sprite
	if sprite.sprite_frames == null or get_tree().current_scene == null:
		return
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = texture
	ghost.centered = sprite.centered
	ghost.offset = sprite.offset
	ghost.flip_h = sprite.flip_h
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.modulate = Color(2.2, 1.7, 0.9, 0.55)
	ghost.z_index = 9
	get_tree().current_scene.add_child(ghost)
	ghost.global_transform = sprite.global_transform
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.22)
	tween.tween_callback(ghost.queue_free)


## Werewolf: the knight really ends up past the wolf (if there is room).
func _commit_body(shift: float) -> void:
	var move := Vector2(shift, 0.0)
	if not _player.test_move(_player.global_transform, move):
		_player.global_position += move
		_body = Vector2.ZERO


func _bars() -> CinematicBars:
	return CinematicBars.get_instance(get_tree())


## A short slow motion on the killing blow; the speed comes back on real time,
## to whatever it was (the debug tools can change it). The hitstop of the hit
## (`fx._hit_stop`, the clock at 0 for a few frames) goes first.
func _slow_motion() -> void:
	for _i in 10:
		if Engine.time_scale > 0.0:
			break
		await get_tree().process_frame
	if Engine.time_scale <= 0.0:
		return
	var before := Engine.time_scale
	var slow := before * SLOW_MO
	Engine.time_scale = slow
	var timer := get_tree().create_timer(SLOW_MO_SECONDS, true, false, true)
	timer.timeout.connect(func() -> void:
		if is_equal_approx(Engine.time_scale, slow):
			Engine.time_scale = before
	)


func _exit_tree() -> void:
	if is_instance_valid(_glowing) and _glowing.sprite != null:
		_glowing.sprite.self_modulate = Color.WHITE


func _tween_zoom(zoom: float) -> void:
	if _player.has_method("tween_camera_zoom"):
		_player.tween_camera_zoom(zoom)


func _fx(method: String, args: Array) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method(method):
		fx.callv(method, args)


## Sword arcs (gold edge, white core) while active; the Q prompt otherwise.
func _draw() -> void:
	for slash in _slashes:
		var k: float = slash["age"] / slash["life"]
		var half: float = slash["span"] * 0.5
		var from: float = slash["aim"] - half
		var sweep: float = slash["span"] * ease(minf(k * 2.0, 1.0), 0.4)
		var outer := GOLD
		outer.a = 0.6 * (1.0 - k)
		var inner := SLASH
		inner.a = 1.0 - k
		draw_arc(slash["at"], slash["radius"], from, from + sweep, 24, outer, 5.0 * (1.0 - k) + 1.0, true)
		draw_arc(slash["at"], slash["radius"], from, from + sweep, 24, inner, 1.5, true)
	if not _active and is_instance_valid(target):
		_draw_prompt()


## The prompt over the enemy: a round gold button with Q, a ring that keeps
## growing out of it and the word under it, as in God of War.
func _draw_prompt() -> void:
	var rect := target.body_rect()
	var center := Vector2(rect.get_center().x, rect.position.y - 26.0).round()
	var font := ThemeDB.fallback_font
	var beat := absf(sin(_pulse * 6.0))
	var r := 12.0 * (1.0 + 0.1 * beat)
	# Radar ring: grows and fades, over and over.
	var phase := fmod(_pulse * 1.6, 1.0)
	var ring := GOLD
	ring.a = 1.0 - phase
	draw_arc(center, r + 3.0 + phase * 12.0, 0.0, TAU, 32, ring, 1.2, true)
	var glow := GOLD
	glow.a = 0.2 + 0.2 * beat
	draw_circle(center, r + 4.0, glow)
	draw_circle(center + Vector2(0, 1.5), r + 1.5, SHADOW)
	draw_circle(center, r + 1.5, GOLD)
	draw_circle(center, r, DISC)
	draw_arc(center, r - 2.0, 0.0, TAU, 24, Color(GOLD, 0.5), 0.8, true)
	draw_string(font, center + Vector2(-10, 5.5), OS.get_keycode_string(KEY), HORIZONTAL_ALIGNMENT_CENTER, 20, 16, KEY_TEXT)
	var word := GameSettings.get_instance().tr_key("finisher.prompt").to_upper()
	var width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	var base := center + Vector2(0, -r - 7.0)
	draw_string(font, base + Vector2(-40.5, 0.5), word, HORIZONTAL_ALIGNMENT_CENTER, 80, 9, SHADOW)
	draw_string(font, base + Vector2(-40, 0), word, HORIZONTAL_ALIGNMENT_CENTER, 80, 9, GOLD)
	for side in [-1.0, 1.0]:
		var from := base + Vector2(side * (width * 0.5 + 3), -3.0)
		draw_line(from, from + Vector2(side * 12, 0), GOLD_DARK, 1.0)
