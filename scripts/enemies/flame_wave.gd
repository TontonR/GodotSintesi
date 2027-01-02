class_name FlameWave
extends Node2D
## Sweeping low flame wave of the fire wizard (T-0217 polish, T-0225): the
## telegraph lane and the moving wall both use the Sprite Fusion `fire` recipe
## (`SpriteFusionFire`, MIT), so the heat pixels, flame tongues, licks, embers
## and smoke read like the original VFX. Jump over the wall: the hit only lands
## when the player's feet are near the floor. Each wave hurts once. A hit also
## shows the player on fire (`player.show_burn_fx`, visual only).

const HALF_WIDTH := 28.0
const HIT_HEIGHT := 24.0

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
var _wave_fire: SpriteFusionFire = null
var _lane_fire: SpriteFusionFire = null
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
	_spawn_lane_fire()


## Telegraph lane: the Sprite Fusion `fire` recipe (heat, tongues, embers and
## smoke) rolls along the floor line instead of artificial tick blocks.
func _spawn_lane_fire() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("elemental_vfx_enabled") and not bool(fx.call("elemental_vfx_enabled")):
		return
	var host := get_parent()
	if host == null:
		return
	var length := absf(_end_x - _start_x)
	if length < 8.0:
		return
	var left := minf(_start_x, _end_x)
	var fire := SpriteFusionFire.new()
	host.add_child(fire)
	fire.play(Rect2(left, _ground_y - 4.0, length, 4.0), _telegraph, 1.0, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)
	_lane_fire = fire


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
	if _lane_fire != null and is_instance_valid(_lane_fire):
		_lane_fire.stop()
	# Moving wall: the Sprite Fusion `fire` recipe follows the front node, so
	# the tongues, licks, embers and smoke travel with it (same fire as the lane).
	var fx := get_tree().get_first_node_in_group("fx")
	var vfx_on := fx == null or not fx.has_method("elemental_vfx_enabled") or bool(fx.call("elemental_vfx_enabled"))
	var host := get_parent()
	if vfx_on and host != null:
		_wave_fire = SpriteFusionFire.new()
		host.add_child(_wave_fire)
		_wave_fire.play(
			Rect2(-HALF_WIDTH, -28.0, HALF_WIDTH * 2.0, 28.0),
			9999.0,
			1.7,
			SpriteFusionFire.FIRE_RAMP,
			randi() % 9973 + 1,
			self
		)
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
	var applied := false
	if player.has_method("take_damage_from"):
		applied = bool(player.call("take_damage_from", _damage, Vector2(_front_x, _ground_y), 140.0, 0.15, 0.0, _caster))
	elif player.has_method("take_damage"):
		player.call("take_damage", _damage)
		applied = true
	if applied and player.has_method("show_burn_fx"):
		player.call("show_burn_fx", 1.4)
	_sparks(player.global_position.x, _ground_y, 10)


func _finish() -> void:
	_done = true
	if _lane_fire != null and is_instance_valid(_lane_fire):
		_lane_fire.stop()
	if _wave_fire != null and is_instance_valid(_wave_fire):
		_wave_fire.stop()
		_wave_fire.release_follow()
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
		# The lane itself is the Sprite Fusion `fire` recipe (see `_spawn_lane_fire`).
		# Here we only draw a subtle scorch line under it, a low-quality dither
		# fallback and the start rune; no rectangular heat ticks or block chevrons.
		var u := clampf(_timer / _telegraph, 0.0, 1.0)
		var pulse := 0.65 + 0.35 * sin(_timer * 20.0)
		var span := _end_x - _start_x
		var length := absf(span)
		draw_rect(Rect2(roundf(minf(0.0, span)), gy - 2.0, roundf(length), 2.0), Color(0.24, 0.07, 0.04, 0.3 + 0.2 * u))
		if _lane_fire == null or not is_instance_valid(_lane_fire):
			var steps := int(length / 4.0)
			for i in steps:
				var f := float(i) / float(maxi(steps - 1, 1))
				var lx := _start_x + span * f - node_x
				var flick := _hash(float(i), floorf(_time * 14.0))
				if flick < 0.2:
					continue
				var bright := flick > 0.6
				var col := Color(1.0, 0.72, 0.25, 0.7 + 0.3 * u) if bright else Color(0.78, 0.2, 0.06, 0.55 + 0.3 * u)
				var cy := gy - 2.0 - (4.0 if bright and _hash(float(i) * 3.0, floorf(_time * 10.0)) > 0.5 else 0.0)
				draw_rect(Rect2(roundf(lx), roundf(cy), 2.0, 2.0), col)
		# Start rune: dark under-ring, thin bright ellipses, centre diamond, embers.
		var rx := 25.0 * (0.78 + 0.22 * u)
		_ellipse_ring(0.0, gy, rx + 2.0, rx * 0.3 + 2.0, 24, Color(0.45, 0.1, 0.03, 0.45), 2.0)
		_ellipse_ring(0.0, gy, rx, rx * 0.3, 24, Color(1.0, 0.62, 0.2, 0.55 + 0.35 * pulse), 2.0)
		_ellipse_ring(0.0, gy, rx * 0.55, rx * 0.55 * 0.3, 18, Color(1.0, 0.92, 0.55, 0.55 + 0.3 * pulse), 1.0)
		var ds := 5.0 + 5.0 * u
		draw_polyline(PackedVector2Array([
			Vector2(0.0, gy - ds * 0.3), Vector2(ds, gy),
			Vector2(0.0, gy + ds * 0.3), Vector2(-ds, gy), Vector2(0.0, gy - ds * 0.3),
		]), Color(1.0, 0.94, 0.6, 0.6 + 0.3 * pulse), 1.5)
		for i in 6:
			var phase := fmod(float(i) * 0.21 + _time * 1.3, 1.0)
			var ex := sin(float(i) * 2.1 + _time * 2.8) * rx * 0.75
			var ey := -phase * 38.0
			var a2 := (1.0 - phase) * (0.4 + 0.45 * u)
			if a2 <= 0.08:
				continue
			draw_rect(Rect2(roundf(ex / 2.0) * 2.0 - 1.0, roundf(ey / 2.0) * 2.0 - 1.0, 2.0, 2.0), Color(1.0, 0.82, 0.35, a2) if i % 3 == 0 else Color(1.0, 0.5, 0.15, a2))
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
