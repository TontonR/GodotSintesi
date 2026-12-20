class_name PlayerFinisher
extends Node2D
## God of War style finisher. When an enemy is low on health
## (`EnemyBase.finisher_health_ratio`) and close, a pulsing Q shows over it;
## pressing Q plays a short scripted combo that always kills it, heals a little
## and keeps the player safe while it lasts. `player.gd` calls `update()` every
## physics frame and, while `is_active()`, drives the body with `drag_speed`
## and `animation` instead of the input.

const KEY := KEY_Q
## Gap (px) from the player to the enemy where the prompt shows.
const REACH_X := 64.0
const REACH_Y := 40.0
## Distance the player strikes from (px).
const STRIKE_GAP := 24.0
## Health given back by every finisher.
const HEAL := 8
const GOLD := Color(1.0, 0.84, 0.4)
const GOLD_DARK := Color(0.85, 0.62, 0.24)
const DISC := Color(0.07, 0.05, 0.08)
const KEY_TEXT := Color(0.96, 0.93, 0.86)
const SHADOW := Color(0, 0, 0, 0.55)
## Red glow of an enemy that can be finished (`self_modulate`, pulsing).
const WEAK_GLOW := Color(1.7, 0.55, 0.45)
## Slow motion on the last blow: game speed factor and real seconds.
const SLOW_MO := 0.25
const SLOW_MO_SECONDS := 0.2

## Each move: the three swings and how the enemy reacts to the middle one.
## `lift` raises the drawing before the last blow; otherwise it staggers back.
const MOVES := [
	{"swings": [&"attack_1", &"attack_2", &"attack_3"], "lift": false},
	{"swings": [&"attack_2", &"attack_1", &"attack_3"], "lift": true},
	{"swings": [&"attack_3", &"attack_2", &"attack_1"], "lift": false},
]
## Seconds where each phase starts: dash, swing 2, swing 3, impact, end.
const T_SWING_2 := 0.16
const T_SWING_3 := 0.4
const T_IMPACT := 0.52
const T_END := 0.85

## Player animation while active.
var animation: StringName = &"attack_1"
## Horizontal speed of the body while active (the dash to the enemy).
var drag_speed := 0.0
## Enemy the prompt is over (or the one being finished).
var target: EnemyBase

var _player: CharacterBody2D
var _active := false
var _time := 0.0
var _move: Dictionary = {}
var _side := 1.0
var _key_was_down := false
var _impact_done := false
var _pulse := 0.0
var _enemy_sprite_position := Vector2.ZERO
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
	_active = false
	drag_speed = 0.0
	_restore_enemy_sprite()
	if is_instance_valid(target):
		target.end_finisher()
	target = null
	_tween_zoom(1.0)
	_bars().hold(self, false)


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
	_impact_done = false
	_move = MOVES.pick_random()
	var gap := target.global_position.x - _player.global_position.x
	_side = signf(gap) if absf(gap) > 1.0 else (1.0 if _player.is_facing_right() else -1.0)
	_player.face_towards(_side > 0.0)
	_player.stop_combat_for_finisher()
	target.begin_finisher()
	if target.sprite != null:
		_enemy_sprite_position = target.sprite.position
	_set_swing(0)
	_tween_zoom(1.35)
	_bars().hold(self, true)


func _step(delta: float) -> void:
	# After the impact the enemy is gone; the last swing still plays out.
	if (not _impact_done and not is_instance_valid(target)) or _player.is_dead():
		cancel()
		return
	var before := _time
	_time += delta
	# Dash to striking distance, then stand still.
	if _time < T_SWING_2:
		var stand_x := target.global_position.x - _side * STRIKE_GAP
		drag_speed = clampf((stand_x - _player.global_position.x) / maxf(T_SWING_2 - _time, delta), -420.0, 420.0)
	else:
		drag_speed = 0.0
	if before < T_SWING_2 and _time >= T_SWING_2:
		_set_swing(1)
		_hit_flash(1.6)
	if before < T_SWING_3 and _time >= T_SWING_3:
		_set_swing(2)
		_hit_flash(2.2)
	_pose_enemy()
	if not _impact_done and _time >= T_IMPACT:
		_impact()
	if _time >= T_END:
		_active = false
		drag_speed = 0.0
		target = null
		_tween_zoom(1.0)
		_bars().hold(self, false)


func _set_swing(index: int) -> void:
	animation = _move["swings"][index]
	# A new swing always starts from its first frame.
	_player.animated_sprite.stop()


## The middle blow moves the enemy's drawing: lifted, or staggered back.
func _pose_enemy() -> void:
	if _impact_done or target.sprite == null or _time < T_SWING_2:
		return
	var t := clampf((_time - T_SWING_2) / (T_IMPACT - T_SWING_2), 0.0, 1.0)
	var mirror := target.flip_pivot.scale.x if target.flip_pivot != null else 1.0
	var offset := Vector2.ZERO
	if _move["lift"]:
		offset = Vector2(0.0, -14.0 * sin(t * PI * 0.5))
	else:
		offset = Vector2(_side * 6.0 * t * mirror, 0.0) + Vector2(sin(_time * 70.0) * 1.5, 0.0)
	target.sprite.position = _enemy_sprite_position + offset / target.scale


func _impact() -> void:
	_impact_done = true
	var enemy := target
	var at := enemy.body_rect().get_center()
	_restore_enemy_sprite()
	enemy.finish_off()
	_bars().flash(0.85, Color(1.0, 0.92, 0.85))
	_slow_motion()
	_fx("parry", [at + Vector2(0.0, -10.0), GOLD, INF, GameSettings.get_instance().tr_key("finisher.done")])
	_fx("shake", [4.5, 0.3])
	_player.heal(HEAL)


func _hit_flash(strength: float) -> void:
	if not is_instance_valid(target):
		return
	_fx("shake", [strength, 0.08])
	_bars().flash(0.25, Color(1.0, 0.85, 0.7))
	if target.sprite != null:
		target.sprite.modulate = Color(2.2, 2.2, 2.2)
		var tween := target.create_tween()
		tween.tween_property(target.sprite, "modulate", Color.WHITE, 0.12)


func _restore_enemy_sprite() -> void:
	if is_instance_valid(target) and target.sprite != null:
		target.sprite.position = _enemy_sprite_position
		target.sprite.modulate = Color.WHITE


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


## The prompt over the enemy: a round gold button with Q, a ring that keeps
## growing out of it and the word under it, as in God of War.
func _draw() -> void:
	if _active or not is_instance_valid(target):
		return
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
