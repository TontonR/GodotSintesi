class_name SpriteFusionFire
extends Sprite2D
## Port of the free (MIT) `fire` recipe from Sprite Fusion's VFX library:
##   https://www.spritefusion.com/pixel-art-vfx/fire
## Source: `assets/vfx/spritefusion/fire.ts`. A pixel box burns: heat pixels,
## perpendicular flame tongues with the recipe's four layers, rising flames,
## embers, smoke and licks that peel off the tips. It accepts a custom 9-tone
## ramp, so the same recipe also draws the knights' dark fire. Drawn into an
## RGBA8 canvas anchored in the world; the recipe's light buffer is skipped.

const PX := 1.0
const FIRE_RAMP: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(1.0, 0.953, 0.651),
	Color(1.0, 0.886, 0.42),
	Color(1.0, 0.761, 0.239),
	Color(1.0, 0.541, 0.165),
	Color(0.949, 0.337, 0.114),
	Color(0.788, 0.157, 0.122),
	Color(0.541, 0.122, 0.09),
	Color(0.29, 0.09, 0.071),
]
## Violet-black ramp used for the summoned knights' dark fire.
const DARK_FIRE_RAMP: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.88, 0.78, 1.0),
	Color(0.76, 0.61, 1.0),
	Color(0.63, 0.42, 1.0),
	Color(0.49, 0.27, 0.9),
	Color(0.35, 0.17, 0.72),
	Color(0.23, 0.1, 0.48),
	Color(0.14, 0.06, 0.3),
	Color(0.08, 0.03, 0.17),
]
const SMOKE_RAMP: Array[Color] = [
	Color(0.482, 0.435, 0.447),
	Color(0.365, 0.337, 0.376),
	Color(0.263, 0.239, 0.282),
	Color(0.169, 0.149, 0.188),
	Color(0.102, 0.09, 0.118),
]
const SMOKE1 := Color(0.357, 0.333, 0.4)
const SOOT := Color(0.051, 0.039, 0.071)
const LAYERS := [[1.0, 1.0, 6], [0.76, 0.86, 4], [0.54, 0.68, 2], [0.3, 0.42, 0]]
const FLAME_K := 0
const SMOKE_K := 1
const EMBER_K := 2

@export var duration: float = 0.6
@export var size: float = 1.0

var _ramp: Array[Color] = FIRE_RAMP
var _heat_ramp: Array[Color] = []
var _glow := Color(1.0, 0.69, 0.376)
var _smoke_col := Color(0.408, 0.239, 0.206)
var _rng := RandomNumberGenerator.new()
var _box := Rect2()
var _follow: Node2D = null
## Actor mode (original `fire.ts` silhouette variant): the box is read from
## the target's current sprite frame and the canvas follows the target.
var _actor: Node2D = null
var _actor_mode := false
var _lean := 0.0
var _lean_target := 0.0
var _canvas_rect := Rect2()
var _origin := Vector2.ZERO
var _canvas_size := Vector2i.ZERO
var _image: Image
var _texture: ImageTexture
var _active := false
var _time := 0.0
var _stop_at := 0.6
var _lv := 0.0
var _bx: Array[int] = []
var _by: Array[int] = []
var _tongues: Array = []
var _licks: Array[Dictionary] = []
var _ps: Array[Dictionary] = []
var _wind := 0.0
var _s_sqrt := 1.0


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 5


## Starts burning `box` (world coords, or local to `follow` when given).
## `duration` is how long it burns before dying down over ~1.2 s. `ramp` is the
## 9-tone fire palette (FIRE_RAMP by default).
func play(box: Rect2, burn_time: float = 0.6, fire_size: float = 1.0, ramp: Array = FIRE_RAMP, seed: int = 1, follow: Node2D = null) -> void:
	_actor = null
	_actor_mode = false
	_start(box, burn_time, fire_size, ramp, seed, follow)


## Burns the target's own silhouette, like the original recipe's `actor`
## option: heat pixels on the body, flame tongues rising from the top edge,
## licks, embers and smoke. The canvas is actor-local and follows the target,
## so the fire never gets left behind when the player moves or jumps.
func play_on_actor(actor: Node2D, burn_time: float = 1.2, fire_size: float = 1.0, ramp: Array = FIRE_RAMP, seed: int = 1) -> void:
	_actor = actor
	_actor_mode = true
	top_level = true
	z_as_relative = false
	_start(Rect2(-12.0, -27.0, 24.0, 54.0), burn_time, fire_size, ramp, seed, null)
	_place_at_follow()


func _start(box: Rect2, burn_time: float, fire_size: float, ramp: Array, seed: int, follow: Node2D) -> void:
	_box = box
	_follow = follow
	duration = burn_time
	_stop_at = burn_time
	size = fire_size
	_s_sqrt = sqrt(fire_size)
	_ramp = []
	for c in ramp:
		_ramp.append(c)
	_heat_ramp = [_ramp[0], _ramp[1], _ramp[2], _ramp[3], _ramp[4], _ramp[5], _ramp[6], _ramp[7], _ramp[8].lerp(SOOT, 0.35), _ramp[8].lerp(SOOT, 0.65)]
	_glow = _ramp[3].lerp(_ramp[4], 0.5) if ramp != FIRE_RAMP else Color(1.0, 0.69, 0.376)
	_smoke_col = SMOKE1.lerp(_ramp[6], 0.25)
	_rng.seed = seed
	_time = 0.0
	_stop_at = burn_time
	_lv = 0.0
	_ps.clear()
	_licks.clear()
	_canvas_rect = Rect2(
		_box.position.x - 48.0 * fire_size,
		_box.position.y - 100.0 * fire_size - 20.0,
		_box.size.x + 96.0 * fire_size,
		_box.size.y + 100.0 * fire_size + 50.0
	)
	_origin = Vector2(floorf(_canvas_rect.position.x), floorf(_canvas_rect.position.y))
	_canvas_size = Vector2i(maxi(ceili(_canvas_rect.size.x), 8), maxi(ceili(_canvas_rect.size.y), 8))
	_image = Image.create(_canvas_size.x, _canvas_size.y, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0, 0, 0, 0))
	_texture = ImageTexture.create_from_image(_image)
	texture = _texture
	_place_at_follow()
	_active = true
	set_process(true)


func stop() -> void:
	if _stop_at > _time:
		_stop_at = _time


## Stops following a moving parent; the fire stays where it is and fades.
func release_follow() -> void:
	_follow = null


func _place_at_follow() -> void:
	var base := Vector2.ZERO
	if _actor_mode and _actor != null and is_instance_valid(_actor):
		base = _actor.global_position
	elif _follow != null and is_instance_valid(_follow):
		base = _follow.global_position
	global_position = base + _origin


func _process(delta: float) -> void:
	if not _active:
		return
	if _follow != null:
		if not is_instance_valid(_follow):
			queue_free()
			return
		_place_at_follow()
	if _actor_mode:
		if _actor == null or not is_instance_valid(_actor):
			queue_free()
			return
	_time += delta
	_read()
	_place_tongues()
	if _actor_mode:
		_lean = lerpf(_lean, _lean_target, 1.0 - exp(-delta * 7.0))
		_place_at_follow()
	_lv = _smooth(0.0, 0.3, _time) * clampf(1.0 - (_time - _stop_at) / 1.2, 0.0, 1.0)
	_shed(delta)
	if not _bx.is_empty() and _rng.randf() < 0.7 * _lv:
		var i := _rng.randi_range(0, _bx.size() - 1)
		_spawn(FLAME_K, float(_bx[i]), float(_by[i]), _rng.randf_range(-10.0, 10.0), _rng.randf_range(-80.0, -40.0), _rng.randf_range(0.16, 0.3), _ramp[0], _rng.randf_range(1.0, 1.8) * _s_sqrt)
	if not _bx.is_empty() and _rng.randf() < 0.16 * _lv:
		_spawn(SMOKE_K, float(_bx[0]), float(_by[0]) - 8.0, _rng.randf_range(-6.0, 6.0), _rng.randf_range(-40.0, -20.0), _rng.randf_range(1.2, 2.0), _smoke_col, _rng.randf_range(2.0, 3.2) * _s_sqrt)
	_step_particles(delta)
	_draw_frame()
	if _time > _stop_at + 1.2 and _ps.is_empty():
		set_process(false)
		_active = false
		queue_free()


func _read() -> void:
	if _actor_mode:
		_read_actor()
		return
	_bx.clear()
	_by.clear()
	var x0 := floorf(_box.position.x)
	var y0 := floorf(_box.position.y)
	var x1 := floorf(_box.position.x + _box.size.x)
	var y1 := floorf(_box.position.y + _box.size.y)
	var py := y0
	while py < y1:
		var px := x0
		while px < x1:
			_bx.append(int(px))
			_by.append(int(py))
			px += 1.0
		py += 1.0


func _read_actor() -> void:
	_bx.clear()
	_by.clear()
	_lean_target = 0.0
	if _actor is CharacterBody2D:
		_lean_target = clampf(-(_actor as CharacterBody2D).velocity.x / 520.0, -1.3, 1.3)
	var rect := Rect2(-12.0, -27.0, 24.0, 54.0)
	var mask := PackedByteArray()
	var sil := _actor_silhouette()
	if not sil.is_empty():
		rect = sil["rect"]
		mask = sil["mask"]
	var x0 := floorf(rect.position.x)
	var y0 := floorf(rect.position.y)
	var w := int(floorf(rect.size.x))
	var h := int(floorf(rect.size.y))
	if mask.size() == w * h and w > 0 and h > 0:
		for y in h:
			for x in w:
				if mask[y * w + x] != 0:
					_bx.append(x0 + float(x))
					_by.append(y0 + float(y))
	else:
		var px := x0
		while px < x0 + rect.size.x:
			var py := y0
			while py < y0 + rect.size.y:
				_bx.append(px)
				_by.append(py)
				py += 1.0
			px += 1.0
	if _bx.is_empty():
		return
	var min_x := float(_bx[0])
	var max_x := min_x
	var min_y := float(_by[0])
	var max_y := min_y
	for i in _bx.size():
		min_x = minf(min_x, float(_bx[i]))
		max_x = maxf(max_x, float(_bx[i]))
		min_y = minf(min_y, float(_by[i]))
		max_y = maxf(max_y, float(_by[i]))
	_box = Rect2(min_x, min_y, max_x - min_x + 1.0, max_y - min_y + 1.0)


## Mask of the actor's current sprite frame in actor-local pixels (1 = opaque).
func _actor_silhouette() -> Dictionary:
	if _actor == null or not is_instance_valid(_actor):
		return {}
	var sprite := _actor.get_node_or_null("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		return {}
	if not sprite.sprite_frames.has_animation(sprite.animation):
		return {}
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return {}
	var img: Image = null
	var region := Rect2i(Vector2i.ZERO, Vector2i(tex.get_size()))
	var atlas := tex as AtlasTexture
	if atlas != null:
		if atlas.atlas == null:
			return {}
		img = atlas.atlas.get_image()
		region = Rect2i(atlas.region)
	else:
		img = tex.get_image()
	if img == null:
		return {}
	if img.is_compressed():
		img.decompress()
	var frame_size := Vector2(region.size)
	var local_rect := Rect2(-frame_size * 0.5, frame_size) if sprite.centered else Rect2(Vector2.ZERO, frame_size)
	var xf := _actor.global_transform.affine_inverse() * sprite.global_transform
	var c0 := xf * local_rect.position
	var c1 := xf * (local_rect.position + local_rect.size)
	var wx0 := floori(minf(c0.x, c1.x))
	var wy0 := floori(minf(c0.y, c1.y))
	var w := ceili(maxf(c0.x, c1.x)) - wx0
	var h := ceili(maxf(c0.y, c1.y)) - wy0
	if w <= 0 or h <= 0 or w > 256 or h > 256:
		return {}
	var inv := xf.affine_inverse()
	var mask := PackedByteArray()
	mask.resize(w * h)
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	var rx := int(region.position.x)
	var ry := int(region.position.y)
	var rex := rx + int(region.size.x)
	var rey := ry + int(region.size.y)
	for y in h:
		for x in w:
			var local := inv * Vector2(float(wx0 + x) + 0.5, float(wy0 + y) + 0.5)
			var texel := Vector2(float(rx), float(ry)) + local + frame_size * 0.5
			var ix := int(floor(texel.x))
			var iy := int(floor(texel.y))
			if ix < rx or iy < ry or ix >= rex or iy >= rey:
				continue
			if img.get_pixel(ix, iy).a < 0.35:
				continue
			mask[y * w + x] = 1
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
			min_y = mini(min_y, y)
			max_y = maxi(max_y, y)
	if max_x < 0:
		return {}
	var tw := max_x - min_x + 1
	var th := max_y - min_y + 1
	var trimmed := PackedByteArray()
	trimmed.resize(tw * th)
	for y in th:
		for x in tw:
			trimmed[y * tw + x] = mask[(y + min_y) * w + x + min_x]
	return {"rect": Rect2(wx0 + min_x, wy0 + min_y, tw, th), "mask": trimmed}


func _place_tongues() -> void:
	if _bx.is_empty():
		_tongues = []
		return
	var x0 := float(_bx[0])
	for v in _bx:
		x0 = minf(x0, float(v))
	var min_x := x0
	var max_x := x0
	for v in _bx:
		max_x = maxf(max_x, float(v))
	var top: Array = []
	top.resize(int(max_x - min_x) + 1)
	for i in top.size():
		top[i] = null
	for i in _bx.size():
		var j := _bx[i] - int(min_x)
		if top[j] == null or _by[i] < int(top[j]):
			top[j] = _by[i]
	var fx := _box.position.x + _box.size.x / 2.0
	var fy := _box.position.y + _box.size.y
	_tongues = []
	var j2 := 0
	while j2 < top.size():
		if top[j2] != null:
			_tongues.append([min_x + float(j2) - fx, 5.0 + 5.0 * _hash(float(j2), 2.0), 1.5 + 0.6 * _hash(float(j2), 3.0), float(int(top[j2])) - fy + 1.0])
		j2 += 2
	for k in 4:
		if _bx.is_empty():
			break
		var idx := int(floorf(_hash(float(k), 9.0) * float(_bx.size())))
		idx = clampi(idx, 0, _bx.size() - 1)
		_tongues.append([float(_bx[idx]) - fx, 4.0 + 3.0 * _hash(float(k), 4.0), 1.3, float(_by[idx]) - fy + 1.0])


func _height(i: int) -> float:
	var h: float = float(_tongues[i][1])
	var n := 37 + i
	var leap := maxf(0.0, _noise(_time * 2.6 + float(n) * 3.1, float(n + 70)) - 0.55) * 1.6
	return (h + 0.25 * h * _noise(_time * 3.3 + float(n) * 1.7, float(n)) + h * leap) * (0.9 + 0.1 * _flick(_time)) * size * _lv


func _tip(i: int) -> Vector2:
	var dx: float = float(_tongues[i][0])
	var dy: float = float(_tongues[i][3])
	var h := _height(i)
	return Vector2(_box.position.x + _box.size.x / 2.0 + dx, _box.position.y + _box.size.y + dy - h * 0.88 + 4.0)


func _shed(dt: float) -> void:
	var l := _lv * 0.7
	if l <= 0.02:
		return
	for i in _tongues.size():
		if _rng.randf() < 0.18 * l:
			var p := _tip(i)
			_spawn(FLAME_K, p.x + _rng.randf_range(-2.0, 2.0), p.y + _rng.randf_range(0.0, 8.0), _rng.randf_range(-8.0, 8.0), _rng.randf_range(-60.0, -30.0), _rng.randf_range(0.14, 0.3), _ramp[0], _rng.randf_range(0.8, 1.6) * _s_sqrt)
		if _rng.randf() < 0.075 * l:
			var p2 := _tip(i)
			_licks.append({"x": p2.x, "y": p2.y, "vx": _rng.randf_range(-6.0, 6.0), "vy": _rng.randf_range(-40.0, -24.0), "s": _rng.randf_range(0.9, 1.7) * _s_sqrt, "life": 0.26, "max": 0.26})
		if _rng.randf() < 0.024 * l * size:
			_spawn(EMBER_K, _box.position.x + _box.size.x / 2.0 + (float(_tongues[i][0]) + _rng.randf_range(-3.0, 3.0)), _box.position.y + _box.size.y - _rng.randf_range(10.0, 24.0) * size, _rng.randf_range(-30.0, 30.0), _rng.randf_range(-120.0, -50.0), _rng.randf_range(0.9, 2.2))
		if _rng.randf() < 0.017 * l:
			var p3 := _tip(i)
			_spawn(SMOKE_K, p3.x, p3.y - 6.0, _rng.randf_range(-5.0, 5.0), _rng.randf_range(-34.0, -20.0), _rng.randf_range(1.6, 2.6), _smoke_col, _rng.randf_range(1.6, 2.8) * _s_sqrt)
	for i in range(_licks.size() - 1, -1, -1):
		var lk: Dictionary = _licks[i]
		lk["life"] = float(lk["life"]) - dt
		if float(lk["life"]) <= 0.0:
			_licks.remove_at(i)
			continue
		lk["x"] = float(lk["x"]) + float(lk["vx"]) * dt + _noise(_time * 8.0 + float(i), 3.0) * 0.15
		lk["y"] = float(lk["y"]) + float(lk["vy"]) * dt


func _spawn(k: int, x: float, y: float, vx: float, vy: float, life: float, col: Color = Color.WHITE, psize: float = 1.0) -> void:
	_ps.append({"k": k, "x": x, "y": y, "vx": vx, "vy": vy, "life": life, "max": life, "col": col, "size": psize, "seed": _rng.randf() * 100.0})


func _step_particles(dt: float) -> void:
	for i in range(_ps.size() - 1, -1, -1):
		var p: Dictionary = _ps[i]
		p["life"] = float(p["life"]) - dt
		if float(p["life"]) <= 0.0:
			_ps.remove_at(i)
			continue
		var k: int = p["k"]
		if k == FLAME_K:
			p["vy"] = float(p["vy"]) - 190.0 * dt
			p["vx"] = float(p["vx"]) + sin(_time * 17.0 + float(p["seed"])) * 60.0 * dt
			p["vx"] = float(p["vx"]) - float(p["vx"]) * 5.0 * dt
			p["vy"] = float(p["vy"]) - float(p["vy"]) * 3.2 * dt
		elif k == SMOKE_K:
			p["vy"] = float(p["vy"]) - 32.0 * dt
			p["vx"] = float(p["vx"]) + sin(_time * 1.3 + float(p["seed"])) * 16.0 * dt
			p["vx"] = float(p["vx"]) - float(p["vx"]) * 1.6 * dt
			p["vy"] = float(p["vy"]) - float(p["vy"]) * 1.2 * dt
		else:
			p["vy"] = float(p["vy"]) + (-60.0 + sin(_time * 3.0 + float(p["seed"])) * 40.0) * dt
			p["vx"] = float(p["vx"]) + cos(_time * 2.3 + float(p["seed"])) * 90.0 * dt
			p["vx"] = float(p["vx"]) - float(p["vx"]) * 1.6 * dt
			p["vy"] = float(p["vy"]) - float(p["vy"]) * 1.6 * dt
		p["x"] = float(p["x"]) + float(p["vx"]) * dt
		p["y"] = float(p["y"]) + float(p["vy"]) * dt


# ==============================================================================
# DRAWING
# ==============================================================================

func _draw_frame() -> void:
	_image.fill(Color(0, 0, 0, 0))
	_draw_particles(true)
	_draw_flames()
	_draw_particles(false)
	_texture.update(_image)


func _draw_flames() -> void:
	for i in _bx.size():
		var h := _hash(float(_bx[i] * 73 + _by[i] * 151), 5.0)
		if h > 0.2:
			continue
		var tt := clampf(0.4 + 0.6 * _noise(_time * (5.0 + h * 20.0), float(_bx[i] * 7 + _by[i])), 0.0, 1.0) * _lv
		if tt > 0.45:
			_put(float(_bx[i]), float(_by[i]), _heat_ramp[mini(9, 2 + int(floor((1.0 - tt) * 7.0)))])
	var fx := _box.position.x + _box.size.x / 2.0
	var fy := _box.position.y + _box.size.y
	var order: Array[int] = []
	for i in _tongues.size():
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return absf(float(_tongues[a][0])) > absf(float(_tongues[b][0])))
	for i in order:
		var dx: float = float(_tongues[i][0])
		var w: float = float(_tongues[i][2])
		var dy: float = float(_tongues[i][3])
		var h := _height(i)
		var m := 37 + i
		if h < 1.0:
			continue
		var sx := _noise(_time * 2.2 + float(m), float(m + 40)) * 2.0 * size + _lean * h * 0.9 - clampf(dx * 0.25, -2.0, 2.0)
		_tongue(fx + dx, fy + dy + 1.0, h, w * _s_sqrt * (1.0 - 0.25 * absf(_lean)), sx, _time, float(m * 13))
	for l in _licks:
		var k: float = float(l["life"]) / float(l["max"])
		var r: float = float(l["s"]) * (0.4 + 0.6 * k)
		_disc(float(l["x"]), float(l["y"]), r + 0.6, _ramp[5] if k > 0.5 else _ramp[6])
		if k > 0.35:
			_disc(float(l["x"]), float(l["y"]) - 0.3, r * 0.6, _ramp[2] if k > 0.7 else _ramp[4])


func _tongue(x: float, y: float, h: float, w: float, sx: float, t: float, n: float) -> void:
	if h < 1.0:
		return
	for layer in LAYERS:
		var lw: float = layer[0]
		var lh: float = layer[1]
		var ri: int = layer[2]
		var layer_h := h * lh
		var col: Color = _ramp[ri]
		var r := 0.0
		while r <= layer_h:
			var u := r / maxf(1.0, layer_h)
			var half := w * lw * pow(1.0 - u, 0.85) * minf(1.0, (r + 1.5) / 3.5) + _noise(t * 9.0 + r * 0.45, n) * 0.5
			var cx := x + sx * u * u * lh + _noise(t * 4.0 + r * 0.2, n + 7.0) * u * 1.1
			if half >= 0.3:
				var px := roundf(cx - half)
				var pe := roundf(cx + half)
				while px <= pe:
					_put(px, roundf(y - r), col)
					px += 1.0
			r += 1.0


func _draw_particles(smoke: bool) -> void:
	for p in _ps:
		if (int(p["k"]) == SMOKE_K) != smoke:
			continue
		var k: float = float(p["life"]) / maxf(0.001, float(p["max"]))
		var age := 1.0 - k
		var ax := float(p["x"])
		var ay := float(p["y"])
		if int(p["k"]) == SMOKE_K:
			var r: float = float(p["size"]) * (0.65 + minf(1.0, age * 2.5) * 0.45 + age * 0.4)
			var a := minf(1.0, age * 12.0) * minf(1.0, k * 2.4) * 0.55
			var c: Color = _ramp_color(SMOKE_RAMP, age * 1.05)
			_disc(ax, ay, r, c, a * 0.45)
			_disc(ax + r * 0.05, ay + r * 0.06, r * 0.74, c, a * 0.62)
			if age < 0.5:
				_disc(ax - r * 0.22, ay - r * 0.3, r * 0.5, c.lerp(_ramp[0], 0.12), a * 0.4 * (1.0 - age * 2.0))
		elif int(p["k"]) == FLAME_K:
			var heat := minf(0.999, pow(age, 0.62) + (float(p["seed"]) - floorf(float(p["seed"]))) * 0.1)
			var idx := mini(7, int(floor(heat * 8.0)))
			var r2: float = float(p["size"]) * (0.55 + 0.45 * minf(1.0, age * 7.0)) * (1.0 - age * 0.55)
			var c2: Color = _ramp[idx]
			if idx >= 7:
				_disc(ax, ay, r2, c2, minf(1.0, k * 3.0) * 0.85)
			else:
				_disc(ax, ay, r2, _ramp[mini(8, idx + 2)])
				_disc(ax - r2 * 0.16, ay - r2 * 0.22, r2 * 0.78, c2)
				if r2 > 1.6:
					_disc(ax, ay - r2 * 0.9, r2 * 0.42, c2)
				if idx <= 3 and r2 > 1.8:
					_disc(ax - r2 * 0.28, ay - r2 * 0.34, r2 * 0.36, _ramp[maxi(0, idx - 1)])
		else:
			var c3: Color = _ramp[2] if (k > 0.5 and sin(_time * 22.0 + float(p["seed"]) * 3.0) > -0.2) else (_ramp[4] if (k > 0.5 or k > 0.2) else _ramp[6])
			_put(ax, ay, c3)


func _ramp_color(stops: Array[Color], t: float) -> Color:
	var u := clampf(t, 0.0, 0.9999) * float(stops.size() - 1)
	var i := int(floor(u))
	return stops[i].lerp(stops[mini(stops.size() - 1, i + 1)], u - float(i))


# -- pixel canvas --------------------------------------------------------------

func _cell_pos(wx: float, wy: float) -> Vector2i:
	return Vector2i(int(floorf(wx - _origin.x)), int(floorf(wy - _origin.y)))


func _put(wx: float, wy: float, col: Color) -> void:
	var p := _cell_pos(wx, wy)
	if p.x < 0 or p.y < 0 or p.x >= _canvas_size.x or p.y >= _canvas_size.y:
		return
	_image.set_pixelv(p, col)


func _blend(wx: float, wy: float, col: Color, a: float) -> void:
	if a <= 0.003:
		return
	var p := _cell_pos(wx, wy)
	if p.x < 0 or p.y < 0 or p.x >= _canvas_size.x or p.y >= _canvas_size.y:
		return
	if a >= 1.0:
		_image.set_pixelv(p, col)
		return
	var dst := _image.get_pixelv(p)
	var oa := a + dst.a * (1.0 - a)
	if oa <= 0.0:
		return
	var k := a / oa
	_image.set_pixelv(p, Color(col.r * k + dst.r * (1.0 - k), col.g * k + dst.g * (1.0 - k), col.b * k + dst.b * (1.0 - k), oa))


func _disc(cx: float, cy: float, r: float, col: Color, a: float = 1.0) -> void:
	if a <= 0.01:
		return
	if r <= 0.5 and a >= 1.0:
		_put(roundf(cx), roundf(cy), col)
		return
	var r2 := r * r
	var y := floorf(cy - r)
	while y <= ceilf(cy + r):
		var dy := y + 0.5 - cy
		var x := floorf(cx - r)
		while x <= ceilf(cx + r):
			var dx := x + 0.5 - cx
			if dx * dx + dy * dy <= r2:
				if a >= 1.0:
					_put(x, y, col)
				else:
					_blend(x, y, col, a)
			x += 1.0
		y += 1.0


func _hash(n: float, k: float = 0.0) -> float:
	var v := (int(round(n)) + 1 + int(round(k)) * 7919) * 2654435761
	v = v & 0xFFFFFFFF
	return float(v % 100000) / 100000.0


func _noise(x: float, seed: float) -> float:
	var i := floorf(x)
	var f := x - i
	var u := f * f * (3.0 - 2.0 * f)
	var a := _hash(i, seed) * 2.0 - 1.0
	return a + (_hash(i + 1.0, seed) * 2.0 - 1.0 - a) * u


func _flick(t: float) -> float:
	return 0.74 + 0.16 * _noise(t * 7.3, 1.0) + 0.1 * _noise(t * 19.0, 2.0)


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)
