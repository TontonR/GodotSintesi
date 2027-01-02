class_name FlamePillars
extends Node2D
## Telegraphed flame pillar volley of the fire wizard (T-0217 polish).
##
## Every site shows a bright void-seal style fire rune (two rings, rotating
## spokes, closing ticks, centre diamond), rising embers and a faint heat
## column for `telegraph` seconds, then erupts into a tall layered flame
## column (pre-baked `SpriteFusionFireFx.pillar_frames()`, back + front layers)
## with a ground flash, shock ring, sparks and a fading scorch. The hit is a
## simple floor-footprint check at eruption time, so there are no physics
## queries changing during flush.
##
## All timers run in one `_process`: no tween callbacks touching collision.

const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const FRAME_SIZE := Vector2(30.0, 64.0)
const SPRITE_SCALE := 2.0
const FADE_TIME := 0.25

var _caster: Node2D = null
var _sites: Array[Dictionary] = []
var _damage := 22
var _telegraph := 0.95
var _burn := 0.7
var _half_width := 26.0
var _timer := 0.0
var _time := 0.0
var _done := false


## `sites` are world positions of each pillar's ground point.
func setup(
	caster: Node2D,
	sites: Array[Vector2],
	damage: int,
	telegraph: float,
	burn: float,
	half_width: float
) -> void:
	_caster = caster
	_damage = damage
	_telegraph = maxf(telegraph, 0.05)
	_burn = maxf(burn, 0.1)
	_half_width = maxf(half_width, 8.0)
	_sites.clear()
	for i in sites.size():
		_sites.append({
			"pos": sites[i],
			"erupted": false,
			"hit": false,
			"freed": false,
			"built": false,
			"back": null,
			"front": null,
			"index": i,
		})


func _ready() -> void:
	z_index = 4


func _process(delta: float) -> void:
	if _done:
		return
	_timer += delta
	_time += delta
	queue_redraw()
	for i in _sites.size():
		var site: Dictionary = _sites[i]
		if bool(site["freed"]):
			continue
		if not bool(site["erupted"]):
			if _timer >= _telegraph:
				_erupt(i)
			continue
		if not bool(site["built"]):
			continue
		var since := _timer - _telegraph
		if since >= _burn:
			var fade := clampf(1.0 - (since - _burn) / FADE_TIME, 0.0, 1.0)
			var front: AnimatedSprite2D = site["front"]
			var back: AnimatedSprite2D = site["back"]
			if is_instance_valid(front):
				front.modulate.a = fade
			if is_instance_valid(back):
				back.modulate.a = fade * 0.9
			if since >= _burn + FADE_TIME:
				if is_instance_valid(front):
					front.queue_free()
				if is_instance_valid(back):
					back.queue_free()
				site["freed"] = true
	if _timer >= _telegraph + _burn + FADE_TIME:
		_done = true
		queue_free()


func _erupt(index: int) -> void:
	var site: Dictionary = _sites[index]
	site["erupted"] = true
	var pos: Vector2 = site["pos"]
	var idx: int = site["index"]
	# Layers: a larger, darker back silhouette and the bright front column.
	var back := _make_sprite(SPRITE_SCALE * 1.28, Color(0.86, 0.68, 0.6), true, idx)
	var front := _make_sprite(SPRITE_SCALE, Color(1, 1, 1), false, idx)
	add_child(back)
	add_child(front)
	# Anchor the bottom edge of each sprite to the floor. `_make_sprite` offsets
	# the centre, so use global positions that keep that half-height offset.
	back.global_position = pos + Vector2(0.0, -FRAME_SIZE.y * back.scale.y * 0.5)
	front.global_position = pos + Vector2(0.0, -FRAME_SIZE.y * front.scale.y * 0.5)
	site["back"] = back
	site["front"] = front
	site["built"] = true
	_hit_player(pos, site)
	_sparks(pos, 16 + (idx % 2) * 4)
	_shake(1.8, 0.12)
	if index == 0:
		Sfx.play("fire_burst", randf_range(0.95, 1.08), -3.0)


func _make_sprite(sprite_scale: float, tint: Color, dim: bool, index: int) -> AnimatedSprite2D:
	var sf := SpriteFrames.new()
	sf.set_animation_speed(&"default", 14.0)
	sf.set_animation_loop(&"default", true)
	for tex in SpriteFusionFireFx.pillar_frames():
		sf.add_frame(&"default", tex)
	var node := AnimatedSprite2D.new()
	node.sprite_frames = sf
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.scale = Vector2(sprite_scale, sprite_scale)
	if not dim and index % 2 == 1:
		node.flip_h = true
	node.modulate = tint
	node.position = Vector2(0.0, -FRAME_SIZE.y * sprite_scale * 0.5)
	node.play(&"default")
	node.frame = (index * 3) % sf.get_frame_count(&"default")
	return node


func _hit_player(ground_pos: Vector2, site: Dictionary) -> void:
	if bool(site["hit"]):
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if absf(player.global_position.x - ground_pos.x) > _half_width:
		return
	# The column is tall: a jump does not clear it.
	if player.global_position.y < ground_pos.y - 110.0:
		return
	site["hit"] = true
	var applied := false
	if player.has_method("take_damage_from"):
		applied = bool(player.call("take_damage_from", _damage, ground_pos, 90.0, 0.15, 0.0, _caster))
	elif player.has_method("take_damage"):
		player.call("take_damage", _damage)
		applied = true
	if applied and player.has_method("show_burn_fx"):
		player.call("show_burn_fx", 1.5)


func _sparks(at: Vector2, count: int) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("_burst"):
		fx.call("_burst", at + Vector2(0.0, -26.0), Color(1.0, 0.55, 0.14), count, 120.0, 0.45, 1.3, 180.0, 3.0)


func _shake(strength: float, duration: float) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("shake"):
		fx.call("shake", strength, duration)


func _draw() -> void:
	for site in _sites:
		if bool(site["freed"]):
			continue
		var pos: Vector2 = site["pos"]
		var idx: int = site["index"]
		if not bool(site["erupted"]):
			_draw_telegraph(pos, idx)
		else:
			_draw_eruption(pos, idx)


func _draw_telegraph(pos: Vector2, idx: int) -> void:
	var u := clampf(_timer / _telegraph, 0.0, 1.0)
	var pulse := 0.65 + 0.35 * sin(_timer * 18.0 + float(idx) * 1.3)
	var gy := pos.y
	var x := pos.x
	# Faint heat column so the player sees where the pillar will rise.
	var col_cells := 46
	for cy in range(0, col_cells):
		var k := 1.0 - float(cy) / float(col_cells)
		for cx in range(-6, 7):
			var dx := absf(float(cx)) / 6.0
			var density := (1.0 - dx) * (0.18 + 0.32 * u) * k
			density *= 0.55 + 0.45 * _hash(float(cx * 31 + cy * 7), floorf(_time * 12.0) + float(idx) * 5.0)
			if density <= _bayer(cx * 2, cy * 2) * 0.8:
				continue
			var col := Color(1.0, 0.78, 0.32, 0.22 + 0.25 * u) if dx < 0.45 else Color(1.0, 0.42, 0.12, 0.18 + 0.22 * u)
			draw_rect(Rect2(roundf(x / 2.0) * 2.0 + float(cx) * 2.0, roundf((gy - 2.0) / 2.0) * 2.0 - float(cy) * 2.0 - 2.0, 2.0, 2.0), col)
	# Floor seal: outer + inner ellipse, closing outer ring, spokes, centre diamond.
	var rx := 32.0
	_ellipse_ring(x, gy, rx, rx * 0.32, 28, Color(1.0, 0.6, 0.18, 0.45 + 0.45 * pulse), 2.0)
	_ellipse_ring(x, gy, rx * 0.56, rx * 0.56 * 0.32, 20, Color(1.0, 0.92, 0.5, 0.5 + 0.45 * pulse), 2.0)
	var close_rx := rx * lerpf(1.7, 1.0, u)
	_ellipse_ring(x, gy, close_rx, close_rx * 0.32, 28, Color(1.0, 0.45, 0.1, 0.3 + 0.4 * u), 1.0)
	for i in 8:
		var a := TAU * float(i) / 8.0 + _timer * (0.9 if idx % 2 == 0 else -0.9)
		var sx := cos(a)
		var sy := sin(a) * 0.32
		if i % 2 == 0:
			draw_line(Vector2(x + sx * rx * 0.62, gy + sy * rx * 0.62), Vector2(x + sx * rx * 0.9, gy + sy * rx * 0.9), Color(1.0, 0.7, 0.25, 0.5 + 0.4 * u), 2.0)
		else:
			var px := x + sx * rx
			var py := gy + sy * rx
			draw_rect(Rect2(roundf(px / 2.0) * 2.0, roundf(py / 2.0) * 2.0, 2.0, 2.0), Color(1.0, 0.9, 0.5, 0.55 + 0.4 * pulse))
	var ds := 7.0 + 7.0 * u
	var diamond := PackedVector2Array([
		Vector2(x, gy - ds * 0.32), Vector2(x + ds, gy),
		Vector2(x, gy + ds * 0.32), Vector2(x - ds, gy), Vector2(x, gy - ds * 0.32),
	])
	draw_polyline(diamond, Color(1.0, 0.95, 0.6, 0.7 + 0.3 * pulse), 2.0)
	# Rising embers.
	for i in 8:
		var phase := fmod(float(i) * 0.19 + _timer * 1.2 + float(idx) * 0.11, 1.0)
		var ex := x + sin(float(i) * 2.3 + _timer * 3.0 + float(idx)) * rx * 0.7
		var ey := gy - phase * 92.0
		var a2 := (1.0 - phase) * (0.5 + 0.4 * u)
		if a2 <= 0.08:
			continue
		draw_rect(Rect2(roundf(ex / 2.0) * 2.0, roundf(ey / 2.0) * 2.0, 2.0, 2.0), Color(1.0, 0.82, 0.35, a2) if i % 3 == 0 else Color(1.0, 0.5, 0.15, a2))


func _draw_eruption(pos: Vector2, idx: int) -> void:
	var since := _timer - _telegraph
	var x := pos.x
	var gy := pos.y
	if since <= _burn:
		var flash := clampf(1.0 - since / 0.24, 0.0, 1.0)
		# Ground flash and opening ring.
		for i in 3:
			var k := float(i) / 3.0
			_ellipse_fill(x, gy, 30.0 * (1.1 - k * 0.5), 9.0 * (1.1 - k * 0.5), Color(1.0, 0.9, 0.55, 0.32 * flash * (1.0 - k * 0.4)))
		var ring_rx := 26.0 + 42.0 * (1.0 - pow(1.0 - clampf(since / 0.36, 0.0, 1.0), 2.0))
		_ellipse_ring(x, gy, ring_rx, ring_rx * 0.32, 30, Color(1.0, 0.72, 0.28, 0.85 * clampf(1.0 - since / 0.36, 0.0, 1.0)), 2.0)
		# Flying sparks.
		for i in 10:
			var life := fmod(since * 1.6 + float(i) * 0.173, 1.0)
			var ang := -PI * (0.2 + 0.6 * _hash(float(i + idx * 17), 5.0))
			var speed := 55.0 + 80.0 * _hash(float(i + idx * 17), 6.0)
			var sx := cos(ang) * speed * life
			var sy := -18.0 + sin(ang) * speed * life + 70.0 * life * life
			draw_rect(Rect2(roundf((x + sx) / 2.0) * 2.0, roundf((gy + sy) / 2.0) * 2.0, 2.0, 2.0), Color(1.0, 0.8, 0.35, (1.0 - life) * (1.0 - since / _burn)))
	else:
		# Scorch left behind as the column fades.
		var fade := clampf(1.0 - (since - _burn) / FADE_TIME, 0.0, 1.0)
		_ellipse_fill(x, gy, 28.0, 7.5, Color(0.14, 0.05, 0.04, 0.55 * fade))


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


func _bayer(x: int, y: int) -> float:
	return float(BAYER[posmod(x, 4) + posmod(y, 4) * 4]) / 16.0


func _hash(x: float, k: float = 0.0) -> float:
	var v := (int(round(x)) + 1 + int(round(k)) * 7919) * 2654435761
	v = v & 0xFFFFFFFF
	return float(v % 100000) / 100000.0
