class_name FlameWave
extends Node2D
## Sweeping low flame wave of the fire wizard (T-0217 polish): a burning
## telegraph line shows the lane and the start rune for `telegraph` seconds,
## then a layered wall of fire rolls along the floor. Jump over it: the hit
## only lands when the player's feet are near the floor. Each wave hurts once.
##
## The flames use the pre-baked `SpriteFusionFireFx.wave_frames()` (no per-frame
## canvas), with a darker back layer, a floor glow, trailing char marks and
## rising embers drawn in code on a 2-px grid.

const HALF_WIDTH := 28.0
const HIT_HEIGHT := 24.0
const FRAME_SIZE := Vector2(40.0, 24.0)
const SPRITE_SCALE := 2.0
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _caster: Node2D = null
var _start_x := 0.0
var _end_x := 0.0
var _dir := 1.0
var _damage := 18
var _telegraph := 0.55
var _speed := 300.0
var _ground_y := 0.0
var _timer := 0.0
var _moving := false
var _hit := false
var _done := false
var _front_x := 0.0
var _back: AnimatedSprite2D
var _front: AnimatedSprite2D
var _time := 0.0


## `start_x` / `end_x` are the two ends of the run on the floor at `ground_y`.
func setup(
	caster: Node2D,
	start_x: float,
	end_x: float,
	ground_y: float,
	damage: int,
	telegraph: float,
	speed: float
) -> void:
	_caster = caster
	_start_x = start_x
	_end_x = end_x
	_dir = signf(end_x - start_x)
	if is_zero_approx(_dir):
		_dir = 1.0
	_ground_y = ground_y
	_damage = damage
	_telegraph = maxf(telegraph, 0.05)
	_speed = maxf(speed, 1.0)
	_front_x = start_x


func _ready() -> void:
	global_position = Vector2(_start_x, _ground_y)
	z_index = 4
	_front = _make_layer(SPRITE_SCALE, Color(1, 1, 1), 0)
	_back = _make_layer(SPRITE_SCALE * 1.35, Color(0.86, 0.72, 0.66), -1)
	_back.visible = false
	_front.visible = false


func _make_layer(sprite_scale: float, tint: Color, order: int) -> AnimatedSprite2D:
	var sf := SpriteFrames.new()
	sf.set_animation_speed(&"default", 14.0)
	sf.set_animation_loop(&"default", true)
	for tex in SpriteFusionFireFx.wave_frames():
		sf.add_frame(&"default", tex)
	var node := AnimatedSprite2D.new()
	node.sprite_frames = sf
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.scale = Vector2(sprite_scale, sprite_scale)
	node.flip_h = _dir < 0.0
	node.modulate = tint
	node.position = Vector2(0.0, -FRAME_SIZE.y * sprite_scale * 0.5)
	node.z_index = order
	add_child(node)
	return node


func _physics_process(delta: float) -> void:
	if _done:
		return
	_timer += delta
	_time += delta
	queue_redraw()
	if not _moving:
		if _timer >= _telegraph:
			_start_sweep()
		return
	var remaining := absf(_end_x - _front_x)
	if remaining <= 0.01:
		_finish()
		return
	var step := minf(_speed * delta, remaining)
	_front_x += _dir * step
	global_position.x = _front_x
	_check_hit()


func _start_sweep() -> void:
	_moving = true
	_back.visible = true
	_front.visible = true
	_front.play(&"default")
	_back.play(&"default")
	# Back layer plays slightly out of phase so the two silhouettes never line up.
	_back.frame = 2
	Sfx.play("fire_burst", randf_range(0.92, 1.04), -5.0)
	_sparks(_front_x, _ground_y, 14)


func _check_hit() -> void:
	if _hit:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if absf(player.global_position.x - _front_x) > HALF_WIDTH:
		return
	# A jump lifts the player's feet clear of the low wall.
	if player.global_position.y < _ground_y - HIT_HEIGHT:
		return
	_hit = true
	if player.has_method("take_damage_from"):
		player.call("take_damage_from", _damage, Vector2(_front_x, _ground_y), 140.0, 0.15, 0.0, _caster)
	elif player.has_method("take_damage"):
		player.call("take_damage", _damage)
	_sparks(player.global_position.x, _ground_y, 10)


func _finish() -> void:
	_done = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)


func _draw() -> void:
	# Draw in local coordinates: the node sits on the floor at its current X
	# (start X while telegraphing, front X while sweeping), so local y = 0 is
	# the ground line and local x = 0 is the current node position.
	var gy := 0.0
	var node_x := global_position.x
	if not _moving:
		# Burning lane: dashed embers running the whole path plus a closing start rune.
		var u := clampf(_timer / _telegraph, 0.0, 1.0)
		var pulse := 0.65 + 0.35 * sin(_timer * 20.0)
		var span := _end_x - _start_x
		var length := absf(span)
		# Charred lane under the embers so the path reads on bright sandstone.
		draw_rect(Rect2(roundf(minf(0.0, span)), gy - 3.0, roundf(length), 3.0), Color(0.24, 0.07, 0.04, 0.35 + 0.2 * u))
		var steps := int(length / 10.0)
		for i in steps:
			var f := float(i) / float(maxi(steps - 1, 1))
			var lx := _start_x + span * f - node_x
			var flick := _hash(float(i), floorf(_time * 14.0))
			if flick < 0.16:
				continue
			var ch := floorf(_time * 10.0 + float(i) * 0.7)
			var bright := flick > 0.55
			var col := Color(1.0, 0.72, 0.25, 0.75 + 0.25 * u) if bright else Color(0.78, 0.2, 0.06, 0.6 + 0.3 * u)
			# Small heat ticks sitting on the floor line, dark base + bright tip.
			var tick_h := 4.0 + 6.0 * _hash(float(i) * 3.0, ch)
			draw_rect(Rect2(roundf(lx - 5.0), roundf(gy - tick_h), 10.0, tick_h), col)
			if bright:
				draw_rect(Rect2(roundf(lx - 3.0), roundf(gy - tick_h - 2.0), 6.0, 2.0), Color(1.0, 0.92, 0.55, 0.85))
		# Start rune: dark under-ring + bright ellipses + forward chevrons.
		var rx := 27.0 * (0.75 + 0.25 * u)
		_ellipse_ring(0.0, gy, rx + 2.0, rx * 0.3 + 2.0, 24, Color(0.45, 0.1, 0.03, 0.6), 2.0)
		_ellipse_ring(0.0, gy, rx, rx * 0.3, 24, Color(1.0, 0.7, 0.25, 0.75 + 0.25 * pulse), 3.0)
		_ellipse_ring(0.0, gy, rx * 0.55, rx * 0.55 * 0.3, 18, Color(1.0, 0.94, 0.6, 0.75 + 0.25 * pulse), 2.0)
		for i in 3:
			var cx := _dir * (12.0 + (1.0 - u) * 36.0 - float(i) * 12.0)
			var a := 0.5 + 0.45 * u
			draw_line(Vector2(cx - _dir * 7.0, gy - 14.0), Vector2(cx, gy - 7.0), Color(0.45, 0.1, 0.03, 0.7), 4.0)
			draw_line(Vector2(cx, gy - 7.0), Vector2(cx - _dir * 7.0, gy), Color(0.45, 0.1, 0.03, 0.7), 4.0)
			draw_line(Vector2(cx - _dir * 6.0, gy - 13.0), Vector2(cx, gy - 7.0), Color(1.0, 0.85, 0.4, a), 2.0)
			draw_line(Vector2(cx, gy - 7.0), Vector2(cx - _dir * 6.0, gy), Color(1.0, 0.85, 0.4, a), 2.0)
		return
	# Sweeping: floor glow, trailing char and rising embers around the front (local x = 0).
	var glow_w := 46.0 + 6.0 * sin(_time * 26.0)
	for i in 3:
		var k := float(i) / 3.0
		_ellipse_fill(0.0, gy, glow_w * (1.0 - k * 0.55), 7.0 * (1.0 - k * 0.5), Color(1.0, 0.42, 0.1, 0.14 * (1.0 - k * 0.3)))
	# Scorched trail behind the wave, clamped to the run.
	var trail := 70.0
	var world_min := minf(_start_x, _end_x)
	var world_max := maxf(_start_x, _end_x)
	for i in 12:
		var f := float(i) / 11.0
		var wx := _front_x - _dir * (8.0 + trail * f)
		if wx < world_min or wx > world_max:
			continue
		var a := (1.0 - f) * 0.55
		if _hash(float(i), floorf(_time * 12.0)) < 0.2 + f * 0.3:
			continue
		var lx2 := wx - node_x
		draw_rect(Rect2(roundf(lx2 - 2.0), roundf(gy - 2.0), 4.0, 2.0), Color(0.24, 0.08, 0.05, a))
	# A few bright sparks shedding off the crest.
	for i in 8:
		var p := fmod(_time * 1.7 + float(i) * 0.29, 1.0)
		var sx := _dir * (16.0 - p * 40.0) + sin(float(i) * 2.1) * 14.0
		var sy := gy - 8.0 - p * 46.0
		var a2 := (1.0 - p)
		if a2 <= 0.1:
			continue
		var col2 := Color(1.0, 0.85, 0.4, a2) if i % 2 == 0 else Color(1.0, 0.5, 0.15, a2)
		draw_rect(Rect2(roundf(sx / 2.0) * 2.0, roundf(sy / 2.0) * 2.0, 2.0, 2.0), col2)


func _sparks(at_x: float, ground_y: float, count: int) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("_burst"):
		fx.call("_burst", Vector2(at_x, ground_y - 14.0), Color(1.0, 0.52, 0.12), count, 120.0, 0.4, 1.2, 170.0, 3.0)


func _ellipse_ring(cx: float, cy: float, rx: float, ry: float, points: int, col: Color, width: float) -> void:
	var line := PackedVector2Array()
	for i in points + 1:
		var a := TAU * float(i) / float(points)
		line.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	draw_polyline(line, col, width)


func _ellipse_fill(cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	draw_colored_polygon(pts, col)


func _hash(x: float, k: float = 0.0) -> float:
	var v := (int(round(x)) + 1 + int(round(k)) * 7919) * 2654435761
	v = v & 0xFFFFFFFF
	return float(v % 100000) / 100000.0
