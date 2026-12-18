class_name SpriteFusionIce
extends Sprite2D
## Port of the free (MIT) `ice` recipe from Sprite Fusion's VFX library:
##   https://www.spritefusion.com/pixel-art-vfx/ice
## Source: `assets/vfx/spritefusion/ice.ts`. Four situations of the recipe live
## here: `spikes` (row of crystals erupting from the ground), `nova` (charging
## core, expanding ring and crystal clusters along the ground), `crystals`
## (cluster that grows, melts or shatters) and `freeze` (ice shell around a
## body with spires, cracks and burst). Palette, crystal shading, particles and
## timings are the recipe's, drawn into a small RGBA8 canvas anchored in the
## world (1 art px = 1 world px). The recipe's light buffer is not drawn, like
## the other ports in the project.

enum Kind { SPIKES, NOVA, CRYSTALS, FREEZE }

const PX := 2.0
const TAU := PI * 2.0
const ICE: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.863, 0.984, 1.0),
	Color(0.651, 0.925, 1.0),
	Color(0.384, 0.784, 0.957),
	Color(0.227, 0.545, 0.847),
	Color(0.173, 0.345, 0.667),
	Color(0.129, 0.184, 0.420),
	Color(0.082, 0.102, 0.239),
]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const CROSS := [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]
const DIAG := [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]
const K_DUST := 0
const K_STAR := 1
const K_STREAK := 2
const K_FLAKE := 3
const K_VAPOUR := 4
const BIT_SHARD := 0
const BIT_CHUNK := 1
const BIT_DRIP := 2
const NOVA_LAYOUT := [[0.1, 30, 2], [0.16, 6, 0], [0.22, 24, 2], [0.29, 5, 0], [0.36, 19, 1], [0.44, 5, 0], [0.52, 15, 1], [0.6, 4, 0], [0.68, 11, 1], [0.76, 4, 0], [0.84, 8, 0], [0.92, 3, 0]]

var kind: int = Kind.SPIKES
## Sites of `spikes` (x, base, at, break_at, h, w) shared with the gameplay node.
var sites: Array[Dictionary] = []

var _time := 0.0
var _size := 1.0
var _rng := RandomNumberGenerator.new()
var _origin := Vector2.ZERO
var _canvas_size := Vector2i.ZERO
var _image: Image
var _texture: ImageTexture
var _ps: Array[Dictionary] = []
var _bits: Array[Dictionary] = []
var _ground_y := 0.0
var _follow: Node2D = null
var _follow_offset := Vector2.ZERO
var _active := false

# spikes / crystals / freeze state
var _list: Array[Dictionary] = []
var _erupted := 0
var _broken := 0
var _x0 := 0.0
var _dir := 1.0
var _span := 0.0
var _parts: Array[Dictionary] = []
var _gone := 0.0
var _popped := 0
var _broke := false
var _end_mode := "shatter"
var _free = false

# nova state
var _cx := 0.0
var _cy := 0.0
var _core_y := 0.0
var _charge := 0.5
var _spread := 0.7
var _reach := 264.0
var _hold := 0.75
var _gone_t := 0.0
var _released := false

# freeze state
var _body: Dictionary = {}
var _sil_rect := Rect2()
var _sil_mask := PackedByteArray()
var _spires: Array[Dictionary] = []
var _cracks: Array = []
var _crack_progress := 0.0
var _crack_time := 0.0
var _locked := false
var _hits_left := 3
var _hits_max := 3
var _manual := false
var _thaw_time := INF


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 5


# ==============================================================================
# SETUP (one per situation)
# ==============================================================================

## Row of spikes from `origin_x` towards `dir` (±1).
func setup_spikes(origin_x: float, dir: float, count: int, spacing: float, size: float = 1.0, seed: int = 1, ground_y: float = 0.0) -> void:
	kind = Kind.SPIKES
	_size = size
	_x0 = origin_x
	_dir = 1.0 if dir >= 0.0 else -1.0
	_ground_y = ground_y
	_rng.seed = seed
	var n := maxi(count, 1)
	var s := size
	var gap := spacing * s
	_list.clear()
	var top_y := ground_y
	for i in n:
		var x := origin_x + _dir * (60.0 * s + float(i) * gap + _rng.randf_range(-8.0, 8.0) * s)
		var h := (20.0 + float(i) * 9.0 + _rng.randf_range(-2.0, 2.0)) * s
		var w := (10.0 + float(i) * 1.8) * s
		var lean := (_rng.randf_range(-1.0, 2.5) + float(i) * 0.4) * _dir
		var kids: Array[Dictionary] = []
		for sd in [-1.0, 1.0]:
			kids.append({
				"dx": sd * _rng.randf_range(3.0, 5.0),
				"h": _rng.randf_range(0.3, 0.5),
				"lean": sd * _rng.randf_range(2.0, 4.0),
			})
		var site := {
			"x": x,
			"base": ground_y,
			"h": h,
			"w": w,
			"lean": lean,
			"at": 0.28 + float(i) * 0.085,
			"break_at": 2.0 + float(i) * 0.07,
			"kids": kids,
			"up": false,
			"broke": false,
		}
		_list.append(site)
		sites.append({
			"x": x, "base": ground_y, "at": site["at"], "break_at": site["break_at"],
			"h": h, "w": w,
		})
		top_y = minf(top_y, ground_y - h - 8.0)
	_span = absf(float(_list[n - 1]["x"]) - origin_x) + 10.0
	var min_x := minf(origin_x - 20.0, float(_list[n - 1]["x"]) - 30.0)
	var max_x := maxf(origin_x + 20.0, float(_list[n - 1]["x"]) + 30.0)
	_init_canvas(Rect2(min_x, top_y - 12.0, max_x - min_x, ground_y + 22.0 - (top_y - 12.0)))


## Expanding frost nova centred on `center` (ground point).
func setup_nova(center: Vector2, reach: float, charge: float, hold: float, size: float = 1.0, seed: int = 1) -> void:
	kind = Kind.NOVA
	_size = size
	_ground_y = center.y
	_rng.seed = seed
	_cx = center.x
	_cy = center.y
	_core_y = _cy - 15.0 * size
	_charge = maxf(charge, 0.05)
	_spread = 0.7
	_reach = reach
	_hold = _charge + _spread + hold
	_gone_t = _hold + 0.9
	_build_nova_sites()
	_init_canvas(Rect2(_cx - _reach - 40.0, _core_y - 120.0 * size - 30.0, (_reach + 40.0) * 2.0, (_core_y - 120.0 * size - 30.0) * -1.0 + _cy + 26.0))


func _build_nova_sites() -> void:
	_list.clear()
	var s := _size
	for side in [-1.0, 1.0]:
		for i in NOVA_LAYOUT.size():
			var entry: Array = NOVA_LAYOUT[i]
			var q0: float = float(entry[0])
			var h0: float = float(entry[1])
			var kids_n: int = int(entry[2])
			var q := q0 + _rng.randf_range(-0.025, 0.025)
			var h := h0 * s * _rng.randf_range(0.85, 1.1)
			var w := clampf(h * _rng.randf_range(0.45, 0.55), 3.0 * s, 16.0 * s)
			var parts: Array[Dictionary] = [{"dx": 0.0, "h": h, "w": w, "lean": side * h * _rng.randf_range(0.12, 0.3)}]
			var cnt := 0
			if kids_n > 0:
				cnt = _rng.randi_range(kids_n - 1, kids_n)
			for j in range(cnt, 0, -1):
				var sgn: float = float(side) if (j % 2 == 1) else -float(side)
				var kh := h * _rng.randf_range(0.4, 0.62)
				parts.push_front({
					"dx": sgn * _rng.randf_range(0.3, 0.5) * w,
					"h": kh,
					"w": w * 0.62,
					"lean": sgn * kh * _rng.randf_range(0.35, 0.6),
				})
			var dim := 1 if (h0 > 6.0 and int(float(i) / 2.0 + (1.0 if side > 0.0 else 0.0)) % 2 == 0) else 0
			var t0 := _nova_at(q * _reach) + _rng.randf_range(0.0, 0.03)
			var tb := _hold + 0.4 * q + _rng.randf_range(0.0, 0.08)
			_list.append({
				"x": _cx + side * q * _reach, "q": q, "h": h, "dim": dim,
				"parts": parts, "t0": t0, "tb": tb, "up": false, "broke": false,
			})


func _nova_at(d: float) -> float:
	return _charge + _spread * (1.0 - pow(1.0 - minf(1.0, d / maxf(_reach, 1.0)), 1.0 / 3.0))


func _nova_front(t: float) -> float:
	if t < _charge:
		return 0.0
	return _reach * (1.0 - pow(1.0 - clampf((t - _charge) / _spread, 0.0, 1.0), 3.0))


## Cluster of crystals at `ground_point` (feet). `end_mode`: "melt" or "shatter".
func setup_crystals(ground_point: Vector2, size: float = 1.0, end_mode: String = "shatter", hold: float = 0.9, seed: int = 1) -> void:
	kind = Kind.CRYSTALS
	_size = size
	_ground_y = ground_point.y
	_rng.seed = seed
	_end_mode = end_mode
	_x0 = ground_point.x
	_gone = 0.5 + hold
	_parts.clear()
	var raw := [[0.0, 36.0, 12.0, 1.5, 0.0], [-7.0, 23.0, 9.0, -6.0, 0.07], [8.0, 26.0, 9.5, 7.0, 0.11], [-3.0, 15.0, 7.0, -3.0, 0.15], [-13.0, 12.0, 7.0, -7.0, 0.19], [14.0, 13.0, 7.0, 8.0, 0.23], [4.0, 10.0, 6.0, 4.0, 0.27]]
	for i in raw.size():
		var r: Array = raw[i]
		_parts.append({
			"dx": float(r[0]) * size, "h": float(r[1]) * size, "w": float(r[2]) * size,
			"lean": float(r[3]) * size, "at": float(r[4]), "phase": _hash(float(i), 9.0),
		})
	_popped = 0
	_broke = false
	_init_canvas(Rect2(_x0 - 46.0 * size, ground_point.y - 62.0 * size, 92.0 * size, 78.0 * size))


## Ice shell around `body_rect` (world coordinates). `mask` (optional, size
## `w * h`) is the silhouette the shell wraps: 1 where the body is. Without it
## the whole rectangle is filled. Cracks and burst are driven by `crack()` /
## `thaw()` (manual) so gameplay can keep its jump counter.
func setup_freeze(body_rect: Rect2, hits: int, seed: int = 3, mask: PackedByteArray = PackedByteArray()) -> void:
	kind = Kind.FREEZE
	_manual = true
	_rng.seed = seed
	_hits_max = maxi(hits, 1)
	_hits_left = _hits_max
	var sw := maxi(roundi(body_rect.size.x), 4)
	var sh := maxi(roundi(body_rect.size.y), 4)
	var rx := int(floor(body_rect.position.x))
	var ry := int(floor(body_rect.position.y))
	_sil_rect = Rect2(float(rx), float(ry), float(sw), float(sh))
	_ground_y = _sil_rect.position.y + _sil_rect.size.y
	_sil_mask = mask if mask.size() == sw * sh else PackedByteArray()
	var data := PackedColorArray()
	data.resize(sw * sh)
	var filled := false
	for i in sw * sh:
		if _sil_mask.is_empty() or _sil_mask[i] != 0:
			data[i] = Color(1, 1, 1, 1)
			filled = true
	if not filled:
		_sil_mask = PackedByteArray()
		data.fill(Color(1, 1, 1, 1))
	var sil := {"x": rx, "y": ry, "w": sw, "h": sh, "data": data}
	_body = _shell(sil, 3)
	_grow_spires(_body)
	_cracks = []
	_crack_progress = 0.0
	_init_canvas(Rect2(_sil_rect.position.x - 30.0, _sil_rect.position.y - 36.0, _sil_rect.size.x + 60.0, _sil_rect.size.y + 70.0))


func follow_target(target: Node2D, offset: Vector2 = Vector2.ZERO) -> void:
	_follow = target
	_follow_offset = offset


## Pushes one crack into the freeze shell; at zero hits it bursts.
func crack() -> void:
	if kind != Kind.FREEZE or _hits_left <= 0:
		return
	_hits_left -= 1
	_crack_time = _time
	if _cracks.is_empty() and not _body.is_empty():
		var b := _body
		_rng.seed = 77
		_cracks = _cracks_of(b, roundi(float(b["w"]) * _rng.randf_range(0.35, 0.65)), roundi(float(b["h"]) * _rng.randf_range(0.3, 0.5)), 8)
	if _hits_left <= 0:
		thaw()
	else:
		_crack_progress = clampf(float(_hits_max - _hits_left) / float(_hits_max), 0.0, 1.0)


## Bursts the shell now (used on thaw / third jump).
func thaw() -> void:
	if _broke:
		return
	_broke = true
	_crack_time = _time
	_thaw_time = _time
	if not _body.is_empty():
		_burst_body(_body, roundi(float(_body["w"]) / 2.0), roundi(float(_body["h"]) * 0.45), -PI / 2.0, 0.7)


# ==============================================================================
# CANVAS
# ==============================================================================

func _init_canvas(rect: Rect2) -> void:
	_origin = Vector2(floorf(rect.position.x), floorf(rect.position.y))
	var w := maxi(ceilf(rect.position.x + rect.size.x - _origin.x), 8)
	var h := maxi(ceilf(rect.position.y + rect.size.y - _origin.y), 8)
	_canvas_size = Vector2i(w, h)
	_image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0, 0, 0, 0))
	_texture = ImageTexture.create_from_image(_image)
	texture = _texture
	global_position = _origin
	_active = true


func _rebase_canvas(rect: Rect2) -> void:
	_origin = Vector2(floorf(rect.position.x), floorf(rect.position.y))
	global_position = _origin


func _set_cell(x: int, y: int, col: Color) -> void:
	if x < 0 or y < 0 or x >= _canvas_size.x or y >= _canvas_size.y:
		return
	_image.set_pixel(x, y, col)


func _blend_cell(x: int, y: int, col: Color, a: float) -> void:
	if a <= 0.003 or x < 0 or y < 0 or x >= _canvas_size.x or y >= _canvas_size.y:
		return
	if a >= 1.0:
		_image.set_pixel(x, y, col)
		return
	var dst := _image.get_pixel(x, y)
	var oa := a + dst.a * (1.0 - a)
	if oa <= 0.0:
		return
	var k := a / oa
	_image.set_pixel(x, y, Color(col.r * k + dst.r * (1.0 - k), col.g * k + dst.g * (1.0 - k), col.b * k + dst.b * (1.0 - k), oa))


func _put(wx: float, wy: float, col: Color) -> void:
	_set_cell(int(floorf(wx - _origin.x)), int(floorf(wy - _origin.y)), col)


func _blend(wx: float, wy: float, col: Color, a: float) -> void:
	_blend_cell(int(floorf(wx - _origin.x)), int(floorf(wy - _origin.y)), col, a)


func _dot(wx: float, wy: float, col: Color, a: float = 1.0) -> void:
	var px := floorf(wx)
	var py := floorf(wy)
	if a >= 1.0 or a > _bayer(int(px), int(py)):
		_put(px, py, col)


func _bayer(px: int, py: int) -> float:
	return (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0


func _alpha_disc(cx: float, cy: float, r: float, col: Color, a: float) -> void:
	if a <= 0.01 or r <= 0.0:
		return
	var x0 := floorf(cx - r)
	var y0 := floorf(cy - r)
	var x1 := ceilf(cx + r)
	var y1 := ceilf(cy + r)
	var y := y0
	while y <= y1:
		var dy := y + 0.5 - cy
		var x := x0
		while x <= x1:
			var dx := x + 0.5 - cx
			if dx * dx + dy * dy <= r * r:
				_blend(x, y, col, a)
			x += 1.0
		y += 1.0


# ==============================================================================
# FRAME
# ==============================================================================

func stop() -> void:
	if kind == Kind.CRYSTALS and _gone > _time:
		_gone = _time
	elif kind == Kind.NOVA and _gone_t > _time:
		_gone_t = _time
	elif kind == Kind.FREEZE:
		thaw()


func is_done() -> bool:
	if not _active:
		return true
	match kind:
		Kind.SPIKES:
			return _time > float(_list[_list.size() - 1]["break_at"]) + 0.2 and _ps.is_empty() and _bits.is_empty()
		Kind.NOVA:
			return _time > _gone_t and _ps.is_empty() and _bits.is_empty()
		Kind.CRYSTALS:
			return _time > _gone + (1.2 if _end_mode == "melt" else 0.1) and _ps.is_empty() and _bits.is_empty()
		Kind.FREEZE:
			return _broke and _time > _thaw_time + 0.9 and _ps.is_empty() and _bits.is_empty()
	return true


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	if _follow != null and is_instance_valid(_follow):
		global_position = _follow.global_position + _follow_offset
	_step_particles(delta)
	_step_bits(delta)
	match kind:
		Kind.SPIKES:
			_update_spikes()
		Kind.NOVA:
			_update_nova()
		Kind.CRYSTALS:
			_update_crystals()
		Kind.FREEZE:
			_update_freeze()
	_image.fill(Color(0, 0, 0, 0))
	match kind:
		Kind.SPIKES:
			_draw_spikes()
		Kind.NOVA:
			_draw_nova()
		Kind.CRYSTALS:
			_draw_crystals()
		Kind.FREEZE:
			_draw_freeze()
	_draw_particles()
	_draw_bits()
	_texture.update(_image)
	if is_done():
		set_process(false)
		_active = false
		queue_free()


# ==============================================================================
# PARTICLES AND BITS (recipe's Particles / Bits)
# ==============================================================================

func _spawn(k: int, x: float, y: float, vx: float, vy: float, life: float, col: Color = ICE[2], size_p: float = 1.0) -> void:
	_ps.append({"k": k, "x": x, "y": y, "vx": vx, "vy": vy, "life": life, "max": life, "col": col, "size": size_p, "seed": _rng.randf() * 100.0})


func _step_particles(dt: float) -> void:
	for i in range(_ps.size() - 1, -1, -1):
		var p: Dictionary = _ps[i]
		p["life"] = float(p["life"]) - dt
		if float(p["life"]) <= 0.0:
			_ps.remove_at(i)
			continue
		var k: int = p["k"]
		if k == K_STREAK:
			p["vx"] = float(p["vx"]) + float(p["vx"]) * 3.0 * dt
			p["vy"] = float(p["vy"]) + float(p["vy"]) * 3.0 * dt
		elif k == K_FLAKE:
			p["vx"] = float(p["vx"]) - float(p["vx"]) * 2.2 * dt
			p["vy"] = float(p["vy"]) - float(p["vy"]) * 2.2 * dt + 70.0 * dt
			p["x"] = float(p["x"]) + sin(_time * 2.5 + float(p["seed"])) * 14.0 * dt
		else:
			var drag := 4.0 if (k == K_DUST or k == K_VAPOUR) else 1.6
			p["vx"] = float(p["vx"]) - float(p["vx"]) * drag * dt
			p["vy"] = float(p["vy"]) - float(p["vy"]) * drag * dt - 10.0 * dt
		p["x"] = float(p["x"]) + float(p["vx"]) * dt
		p["y"] = float(p["y"]) + float(p["vy"]) * dt


func _draw_particles() -> void:
	for p in _ps:
		var k := float(p["life"]) / maxf(0.001, float(p["max"]))
		var ax := float(p["x"])
		var ay := float(p["y"])
		var col: Color = p["col"]
		match int(p["k"]):
			K_DUST:
				_alpha_disc(ax, ay, float(p["size"]) * (0.6 + (1.0 - k) * 0.9), col, pow(k, 1.3) * 0.7)
			K_VAPOUR:
				var r := float(p["size"]) * (0.6 + (1.0 - k) * 0.9)
				_alpha_disc(ax, ay, r, col, pow(k, 1.3) * 0.45)
			K_STREAK:
				var sp := sqrt(float(p["vx"]) * float(p["vx"]) + float(p["vy"]) * float(p["vy"]))
				var l := clampf(sp / 60.0, 1.0, 7.0)
				var ux := float(p["vx"]) / maxf(sp, 0.001)
				var uy := float(p["vy"]) / maxf(sp, 0.001)
				var d := l
				while d >= 0.0:
					var c := Color.WHITE if d < 1.0 else (col if d < l * 0.5 else ICE[3])
					var a := 1.0 if d < l * 0.5 else clampf(1.2 - d / l, 0.0, 1.0)
					_dot(ax - ux * d, ay - uy * d, c, a)
					d -= 0.5
			K_FLAKE:
				var a2 := minf(1.0, k * 3.0)
				_dot(ax, ay, col, a2)
				if float(p["size"]) > 1.3:
					for v: Vector2 in CROSS:
						_dot(ax + v.x, ay + v.y, ICE[1], a2 * 0.8)
			_:
				var tw := 0.6 + 0.4 * sin(_time * (8.0 + fmod(float(p["seed"]), 5.0)) + float(p["seed"]))
				if float(p["size"]) < 1.0:
					if tw * k > 0.25:
						_put(floorf(ax), floorf(ay), Color.WHITE if tw > 0.8 else col)
					continue
				var arm := maxi(1, roundi(float(p["size"]) * tw * minf(1.0, k * 3.0)))
				var tip := Color(minf(255.0, col.r * 255.0 * 0.75) / 255.0, minf(255.0, col.g * 255.0 * 0.75) / 255.0, minf(255.0, col.b * 255.0 * 0.75) / 255.0, col.a)
				for d2 in range(1, arm + 1):
					for v2: Vector2 in CROSS:
						_put(floorf(ax) + v2.x * d2, floorf(ay) + v2.y * d2, tip if (d2 == arm and arm > 1) else col)
				if arm >= 3:
					for v3: Vector2 in DIAG:
						_put(floorf(ax) + v3.x, floorf(ay) + v3.y, tip)
				_put(floorf(ax), floorf(ay), Color.WHITE)


func _add_bit(data: Dictionary) -> void:
	var life: float = float(data.get("life", 1.0))
	var b := {"vx": 0.0, "vy": 0.0, "a": 0.0, "va": 0.0, "s": 1.0, "c": ICE[2], "kind": BIT_SHARD, "g": 0.0, "drag": 0.0, "bounce": 0.0, "rest": false}
	b.merge(data, true)
	b["life"] = life
	b["max"] = life
	_bits.append(b)


func _step_bits(dt: float) -> void:
	for i in range(_bits.size() - 1, -1, -1):
		var b: Dictionary = _bits[i]
		b["life"] = float(b["life"]) - dt
		if float(b["life"]) <= 0.0:
			_bits.remove_at(i)
			continue
		if bool(b["rest"]):
			continue
		b["vy"] = float(b["vy"]) + 1900.0 * float(b["g"]) * dt
		b["vx"] = float(b["vx"]) - float(b["vx"]) * float(b["drag"]) * dt
		b["vy"] = float(b["vy"]) - float(b["vy"]) * float(b["drag"]) * dt
		b["x"] = float(b["x"]) + float(b["vx"]) * dt
		b["y"] = float(b["y"]) + float(b["vy"]) * dt
		b["a"] = float(b["a"]) + float(b["va"]) * dt
		var floor_y := _ground_y
		var sp := float(b["vy"])
		if float(b["g"]) <= 0.0 or float(b["y"]) < floor_y or sp <= 0.0:
			continue
		b["y"] = floor_y - 0.01
		if int(b["kind"]) == BIT_SHARD:
			b["vx"] = float(b["vx"]) * 1.6
		if int(b["kind"]) == BIT_DRIP:
			b["life"] = 0.0
		if float(b["bounce"]) > 0.0 and sp > 140.0:
			b["vy"] = -sp * float(b["bounce"])
			b["vx"] = float(b["vx"]) * 0.7
			b["va"] = float(b["va"]) * 0.6
		else:
			b["rest"] = true
			b["vx"] = 0.0
			b["vy"] = 0.0


func _draw_bits() -> void:
	for b in _bits:
		var a := minf(1.0, float(b["life"]) / 0.4)
		var k: int = b["kind"]
		var x := float(b["x"])
		var y := float(b["y"])
		var col: Color = b["c"]
		if k == BIT_SHARD:
			var ca := cos(float(b["a"]))
			var sa := sin(float(b["a"]))
			var s := float(b["s"])
			var d := -s / 2.0
			while d <= s / 2.0:
				_dot(x + ca * d, y + sa * d, Color.WHITE if d > s / 2.0 - 0.6 else col, a)
				d += 0.5
		elif k == BIT_CHUNK:
			var xx := roundf(x)
			var yy := roundf(y)
			var ca2 := cos(float(b["a"]))
			var sa2 := sin(float(b["a"]))
			var s2 := float(b["s"])
			var r := ceili(s2) + 1
			for py in range(-r, r + 1):
				for px in range(-r, r + 1):
					var u := (px + 0.5) * ca2 + (py + 0.5) * sa2
					var v := -(px + 0.5) * sa2 + (py + 0.5) * ca2
					var dd := absf(u) / s2 + absf(v) / (s2 * 0.62)
					if dd <= 1.3 and (a >= 1.0 or a > _bayer(int(xx) + px, int(yy) + py)):
						var cc: Color = ICE[7] if dd > 1.0 else (ICE[1] if (v < 0.0 and u < 0.0) else (ICE[2] if v < 0.0 else (ICE[3] if u < 0.0 else ICE[5])))
						_put(xx + px, yy + py, cc)
		else:
			_dot(x, y, ICE[2])
			_dot(x, y - 1.0, ICE[3], 0.6)


# ==============================================================================
# SPIKES
# ==============================================================================

func _update_spikes() -> void:
	var n := _list.size()
	while _erupted < n and _time >= float(_list[_erupted]["at"]):
		var s: Dictionary = _list[_erupted]
		_erupted += 1
		_burst(float(s["x"]), float(s["base"]), 6 + _erupted, 0.8 + float(_erupted) * 0.08)
		_mist(float(s["x"]), float(s["base"]), 8, 1.0)
		_glints(float(s["x"]), float(s["base"]) - 10.0, 4, 14.0, float(s["h"]))
	while _broken < n and _time >= float(_list[_broken]["break_at"]):
		var s2: Dictionary = _list[_broken]
		_broken += 1
		var count := 10 + int(float(s2["h"]) / 2.0)
		for i in count:
			var u := _rng.randf()
			var y := float(s2["base"]) - float(s2["h"]) * u
			_add_bit({
				"kind": BIT_CHUNK if _rng.randf() < 0.2 else BIT_SHARD,
				"x": float(s2["x"]) + float(s2["lean"]) * u + _rng.randf_range(-1.0, 1.0) * float(s2["w"]) / 3.0 * (1.0 - u),
				"y": y,
				"vx": _rng.randf_range(-160.0, 160.0), "vy": -_rng.randf_range(60.0, 340.0),
				"g": 0.9, "drag": 0.5, "bounce": 0.25, "life": _rng.randf_range(1.0, 1.5),
				"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-20.0, 20.0),
				"s": _rng.randf_range(1.5, 4.5), "c": ICE[_rng.randi_range(1, 5)],
			})
		_mist(float(s2["x"]), float(s2["base"]), 6, 0.6)
		_glints(float(s2["x"]), float(s2["base"]) - 10.0, 3, 10.0, float(s2["h"]), ICE[1])
	if _erupted > _broken and _rng.randf() < 0.25:
		var s3: Dictionary = _list[_rng.randi_range(_broken, _erupted - 1)]
		_spawn(K_STAR, float(s3["x"]) + _rng.randf_range(-1.0, 1.0) * float(s3["w"]) / 3.0, float(s3["base"]) - _rng.randf_range(4.0, float(s3["h"]) * 1.6), 0.0, -6.0, _rng.randf_range(0.25, 0.5), ICE[1], _rng.randf_range(1.0, 2.2))


func _draw_spikes() -> void:
	var a := 1.0 - _smooth(2.4, 3.4, _time)
	if a > 0.0:
		_frost(_x0, _x0 + _dir * clampf((_time - 0.05) / 0.3, 0.0, 1.0) * _span, a, 0.0)
	for s in _list:
		var after := _time - float(s["break_at"])
		if _time < float(s["at"]) or after > 0.05:
			continue
		var g := _out_back(clampf((_time - float(s["at"])) / 0.11, 0.0, 1.0), 2.4)
		if g <= 0.0:
			continue
		var white := after > -0.06
		for k in s["kids"]:
			_crystal(float(s["x"]) + float(k["dx"]) * (float(s["w"]) / 8.0), float(s["base"]), float(s["h"]) * float(k["h"]) * g, float(s["w"]) * 0.55, float(k["lean"]), 1.0, white)
		_crystal(float(s["x"]), float(s["base"]), float(s["h"]) * g, float(s["w"]), float(s["lean"]), 1.0, white)


# ==============================================================================
# NOVA
# ==============================================================================

func _update_nova() -> void:
	var t := _time
	var b := _charge
	if t < b - 0.08:
		if _rng.randf() < 0.9:
			var ang := _rng.randf_range(0.0, TAU)
			var dist := _rng.randf_range(26.0, 58.0) * _size
			var tt := _rng.randf_range(0.2, 0.3)
			var v := _toward(dist, tt)
			var yy := minf(_core_y + sin(ang) * dist * 0.8, _cy - 2.0)
			_spawn(K_STREAK, _cx + cos(ang) * dist, yy, (_cx - (_cx + cos(ang) * dist)) / dist * v, (_core_y - yy) / dist * v, tt, ICE[1] if _rng.randf() < 0.5 else ICE[2])
		if _rng.randf() < 0.6:
			var sgn := -1.0 if _rng.randf() < 0.5 else 1.0
			var dist2 := _rng.randf_range(28.0, 70.0) * _size
			var tt2 := _rng.randf_range(0.22, 0.32)
			var v2 := _toward(dist2, tt2)
			_spawn(K_STREAK, _cx + sgn * dist2, _cy - _rng.randf_range(1.0, 8.0), -sgn * v2, 0.0, tt2, ICE[1] if _rng.randf() < 0.5 else ICE[2])
		if _rng.randf() < 0.12:
			var sgn2 := -1.0 if _rng.randf() < 0.5 else 1.0
			_spawn(K_VAPOUR, _cx + sgn2 * _rng.randf_range(26.0, 56.0) * _size, _cy - _rng.randf_range(0.0, 4.0), -sgn2 * _rng.randf_range(70.0, 140.0), -_rng.randf_range(0.0, 6.0), _rng.randf_range(0.35, 0.5), ICE[1], _rng.randf_range(2.0, 3.0) * _size)
	if t < b:
		return
	if not _released:
		_released = true
		for i in 22:
			var ang2 := _rng.randf_range(-PI, 0.25)
			var sp := _rng.randf_range(220.0, 560.0) * _size
			_add_bit({
				"kind": BIT_SHARD, "x": _cx + _rng.randf_range(-6.0, 6.0), "y": _core_y,
				"vx": cos(ang2) * sp, "vy": sin(ang2) * sp,
				"g": 0.7, "drag": 0.6, "bounce": 0.3, "life": _rng.randf_range(0.9, 1.5),
				"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-20.0, 20.0),
				"s": _rng.randf_range(1.5, 3.5), "c": ICE[_rng.randi_range(0, 2)],
			})
		for i in 14:
			var ang3 := _rng.randf_range(-PI, 0.0)
			var sp3 := _rng.randf_range(80.0, 320.0) * _size
			_spawn(K_FLAKE, _cx, _core_y, cos(ang3) * sp3, sin(ang3) * sp3, _rng.randf_range(1.2, 2.2), Color.WHITE if _rng.randf() < 0.6 else ICE[1], _rng.randf_range(0.5, 1.6))
	var fr := _nova_front(t)
	if t > b + 0.3 and t < b + 0.4:
		for i in 3:
			var gg := -_rng.randf_range(0.1, PI - 0.1)
			var r := 6.0 + _reach * 0.6
			_spawn(K_STAR if _rng.randf() < 0.5 else K_FLAKE, _cx + cos(gg) * r, _core_y + sin(gg) * r, cos(gg) * 40.0, sin(gg) * 40.0, _rng.randf_range(0.4, 0.8), Color.WHITE if _rng.randf() < 0.5 else ICE[1], _rng.randf_range(0.6, 1.6))
	if t < b + _spread:
		for sgn3 in [-1.0, 1.0]:
			_spawn(K_VAPOUR, _cx + sgn3 * fr + _rng.randf_range(-4.0, 4.0), _cy - _rng.randf_range(0.0, 10.0), sgn3 * _rng.randf_range(30.0, 150.0), -_rng.randf_range(4.0, 30.0), _rng.randf_range(0.6, 1.0), ICE[1] if _rng.randf() < 0.7 else ICE[2], _rng.randf_range(3.0, 5.5) * _size * (1.0 - 0.4 * (fr / _reach)))
			if _rng.randf() < 0.45:
				_spawn(K_FLAKE, _cx + sgn3 * fr, _cy - 4.0, sgn3 * _rng.randf_range(20.0, 90.0), -_rng.randf_range(60.0, 170.0), _rng.randf_range(1.1, 1.9), Color.WHITE if _rng.randf() < 0.5 else ICE[1], _rng.randf_range(0.5, 1.2))
	for s in _list:
		if not bool(s["up"]) and t >= float(s["t0"]):
			s["up"] = true
			if float(s["h"]) > 6.0:
				_burst(float(s["x"]), _cy, 2 + roundi(float(s["h"]) / 8.0), 0.5 + float(s["h"]) / 40.0)
				_spawn(K_VAPOUR, float(s["x"]), _cy - 2.0, _rng.randf_range(-60.0, 60.0), -_rng.randf_range(4.0, 16.0), _rng.randf_range(0.5, 0.9), ICE[1], _rng.randf_range(2.5, 4.0) * _size)
				_glints(float(s["x"]), _cy - 6.0, 1, 6.0, float(s["h"]) * _size)
		if not bool(s["up"]) or bool(s["broke"]) or t < float(s["tb"]):
			continue
		s["broke"] = true
		var parts: Array = s["parts"]
		for i in 4 + int(float(s["h"]) / 3.0):
			var u := _rng.randf()
			var p: Dictionary = parts[_rng.randi_range(0, parts.size() - 1)]
			_add_bit({
				"kind": BIT_CHUNK if _rng.randf() < 0.2 else BIT_SHARD,
				"x": float(s["x"]) + float(p["dx"]) + float(p["lean"]) * u,
				"y": _cy - float(p["h"]) * u * _size,
				"vx": _rng.randf_range(-140.0, 140.0), "vy": -_rng.randf_range(40.0, 220.0),
				"g": 0.9, "drag": 0.5, "bounce": 0.25, "life": _rng.randf_range(0.8, 1.3),
				"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-20.0, 20.0),
				"s": _rng.randf_range(1.2, 3.0) * _size, "c": ICE[_rng.randi_range(1, 4)],
			})
		if float(s["h"]) > 14.0:
			_spawn(K_VAPOUR, float(s["x"]), _cy - 2.0, _rng.randf_range(-30.0, 30.0), -_rng.randf_range(4.0, 14.0), _rng.randf_range(0.5, 0.8), ICE[1], _rng.randf_range(2.5, 4.0) * _size)
		if _rng.randf() < 0.5:
			_glints(float(s["x"]), _cy - 4.0, 1, 6.0, float(s["h"]) * _size, ICE[1])
	if t < _hold + 0.3 and _rng.randf() < 0.5:
		var s2: Dictionary = _list[_rng.randi_range(0, _list.size() - 1)]
		if bool(s2["up"]) and not bool(s2["broke"]):
			_spawn(K_STAR, float(s2["x"]) + _rng.randf_range(-6.0, 6.0), _cy - _rng.randf_range(4.0, float(s2["h"]) * _size * 0.9), 0.0, -6.0, _rng.randf_range(0.3, 0.6), ICE[1] if _rng.randf() < 0.6 else Color.WHITE, _rng.randf_range(0.6, 2.2))
	if t > b + 0.3 and t < _hold + 0.4 and _rng.randf() < 0.1:
		_spawn(K_FLAKE, _cx + _rng.randf_range(-1.0, 1.0) * _nova_front(t), _cy - _rng.randf_range(60.0, 170.0) * _size, _rng.randf_range(-10.0, 10.0), _rng.randf_range(5.0, 20.0), _rng.randf_range(1.6, 2.4), Color.WHITE if _rng.randf() < 0.5 else ICE[1], _rng.randf_range(0.5, 1.4))


func _toward(d: float, t: float) -> float:
	return (d * 3.0) / (exp(3.0 * t) - 1.0)


func _draw_nova() -> void:
	var t := _time
	var b := _charge
	var out_a := 1.0 - _smooth(_hold + 0.1, _gone_t, t)
	if out_a > 0.0:
		var fr0 := maxf(14.0 * _size * _out_cubic(t / b), _nova_front(t) + 1.0)
		_hoarfrost(_cx, fr0, _reach, out_a, _nova_front(t))
	_draw_nova_sites(true)
	_rings(true)
	if t < b:
		var k := t / b
		var beat := 1.0 + 0.25 * exp(-pow(t - b * 0.55, 2.0) / 0.002) + 0.3 * exp(-pow(t - b * 0.85, 2.0) / 0.002)
		_core(_cx, _core_y, (1.0 + 3.5 * k * k) * _size * beat, t * 4.0, k)
	elif t < b + 0.22:
		var a := (t - b) / 0.22
		if a < 0.4:
			_core(_cx, _core_y, 5.0 * _size * (1.0 - a / 0.4), 0.0, 1.0)
		_flare(_cx, _core_y, 36.0 * _size * pow(1.0 - a, 1.5), 1.0 - a)
	_rings(false)
	_draw_nova_sites(false)
	var a2 := t - b
	if a2 >= 0.0 and a2 < 0.4:
		var u := a2 / 0.4
		var r := 6.0 + _reach * 0.6 * _out_cubic(u)
		_band(_cx, _core_y, r, 1.0, maxf(3.0, 8.0 * _size * pow(1.0 - u, 0.7)), 1.0 if u < 0.75 else (1.0 - u) / 0.25, a2 < 0.08, 1, true)


func _draw_nova_sites(back: bool) -> void:
	var t := _time
	for s in _list:
		if not bool(s["up"]) or bool(s["broke"]) or int(s["dim"]) != (1 if back else 0):
			continue
		var g := _out_back(clampf((t - float(s["t0"])) / 0.1, 0.0, 1.0), 2.6)
		var white := t > float(s["tb"]) - 0.05 or t < float(s["t0"]) + 0.03
		var sw := fmod((t - float(s["t0"])) * 0.7 + float(s["q"]) * 3.0, 1.6) / 0.5
		for p in s["parts"]:
			_crystal(float(s["x"]) + float(p["dx"]), _cy - float(s["dim"]), float(p["h"]) * g, float(p["w"]), float(p["lean"]) * g, 1.0, white, sw if sw <= 1.0 else -1.0, int(s["dim"]))


func _rings(back: bool) -> void:
	var t := _time
	var b := _charge
	if t < b:
		var k := t / b
		var r := (64.0 - 54.0 * k * k) * _size
		_band(_cx, _cy, r, 0.16, 2.5, 0.3 + 0.7 * k, false, 1, back)
		return
	var a := t - b
	var u := clampf(a / (_spread + 0.15), 0.0, 1.0)
	if u >= 1.0:
		return
	var r2 := _nova_front(t) + 2.0
	_band(_cx, _cy, r2, 0.16, maxf(2.0, 11.0 * _size * pow(1.0 - u, 0.7)), 1.0 if u < 0.75 else (1.0 - u) / 0.25, a < 0.1, 1, back)


func _band(cx: float, cy: float, r: float, sy: float, th: float, k: float, hot: bool, dim: int, back: bool) -> void:
	if r <= 0.0 or k <= 0.0:
		return
	var n := ceili(r * TAU * 1.2)
	for j in n:
		var ang := (float(j) / float(n)) * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		if (sa < 0.0) != back:
			continue
		var o := th
		while o >= 0.0:
			var u := o / th
			var idx := (0 if (hot and u < 0.15) else 1) if u < 0.15 else (1 if u < 0.4 else (2 if u < 0.7 else 3))
			_dot(cx + ca * (r - o), cy + sa * (r - o) * sy, ICE[clampi(idx + dim, 0, 7)], k * (1.2 if u < 0.4 else 1.15 - u))
			o -= 0.5


func _hoarfrost(cx: float, fr: float, reach: float, out_a: float, edge: float) -> void:
	var t := _time
	var x := floorf(cx - fr)
	while x <= ceilf(cx + fr):
		var d := absf(x + 0.5 - cx)
		var q := d / maxf(reach, 1.0)
		var a := clampf((out_a * 1.15 - q) / 0.15, 0.0, 1.0)
		if a > 0.0:
			var y := roundf(_ground_y)
			var h := _hash(x, 17.0)
			var fresh := edge > 0.0 and d > edge - 3.0
			var tuft := roundi((1.0 + _hash(x, 5.0) * 3.0) * (1.0 - q * 0.6)) if h < 0.45 else 0
			var deep := (5.0 + _hash(x, 11.0) * 5.0) * (1.0 - q * 0.5)
			_dot(x, y, Color.WHITE if (fresh or h < 0.25) else ICE[1], a)
			for j in range(1, tuft + 1):
				_dot(x, y - float(j), Color.WHITE if j == tuft else ICE[2], a)
			if tuft > 1 and _hash(x, 9.0) < 0.5:
				_dot(x + (-1.0 if _hash(x, 3.0) < 0.5 else 1.0), y - float(tuft) + 1.0, ICE[1], a)
			for j in range(1, int(deep) + 1):
				var v := float(j) / deep
				var cc: Color = Color.WHITE if _hash(x * 31.0 + float(j), 7.0) < 0.06 else (ICE[1] if v < 0.25 else (ICE[2] if v < 0.55 else ICE[3]))
				_dot(x, y + float(j), cc, a * (1.1 - v) * (1.3 if fresh else 1.0) * (0.85 + 0.15 * sin(t * 5.0 + x)))
		x += 1.0


# ==============================================================================
# CRYSTALS
# ==============================================================================

func _update_crystals() -> void:
	var t := _time
	while _popped < _parts.size() and t >= float(_parts[_popped]["at"]):
		var p: Dictionary = _parts[_popped]
		_popped += 1
		var first := _popped == 1
		_burst(_x0 + float(p["dx"]), _cy, 10 if first else 4, 1.0 if first else 0.6)
		_mist(_x0 + float(p["dx"]), _cy, 8 if first else 3, 0.8)
	if t < _gone:
		if _rng.randf() < 0.2:
			var p2: Dictionary = _parts[_rng.randi_range(0, _parts.size() - 1)]
			_spawn(K_STAR, _x0 + float(p2["dx"]) + _rng.randf_range(-1.0, 1.0) * float(p2["w"]) / 3.0, _cy - _rng.randf_range(4.0, float(p2["h"]) * 0.9), 0.0, -6.0, _rng.randf_range(0.3, 0.6), ICE[1] if _rng.randf() < 0.5 else Color.WHITE, _rng.randf_range(1.0, 2.4))
		if t > 0.3 and _rng.randf() < 0.12:
			_spawn(K_DUST, _x0 + _rng.randf_range(-40.0, 40.0) * _size, _cy - _rng.randf_range(0.0, 4.0), _rng.randf_range(-24.0, 24.0), -_rng.randf_range(2.0, 8.0), _rng.randf_range(1.0, 1.8), ICE[2], _rng.randf_range(2.5, 4.5))
	elif _end_mode == "shatter" and not _broke:
		_broke = true
		for p3 in _parts:
			for i in int(6.0 + float(p3["h"]) / 3.0):
				var u := _rng.randf()
				_add_bit({
					"kind": BIT_CHUNK if _rng.randf() < 0.25 else BIT_SHARD,
					"x": _x0 + float(p3["dx"]) + float(p3["lean"]) * u,
					"y": _cy - float(p3["h"]) * u,
					"vx": _rng.randf_range(-260.0, 260.0), "vy": -_rng.randf_range(100.0, 420.0),
					"g": 0.9, "drag": 0.5, "bounce": 0.25, "life": _rng.randf_range(1.0, 1.6),
					"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-20.0, 20.0),
					"s": _rng.randf_range(1.5, 4.5), "c": ICE[_rng.randi_range(1, 4)],
				})
		_mist(_x0, _cy, 10, 1.0)
	elif _end_mode == "melt" and t < _gone + 0.8 and _rng.randf() < 0.45:
		var p4: Dictionary = _parts[_rng.randi_range(0, _parts.size() - 1)]
		_add_bit({
			"kind": BIT_DRIP, "x": _x0 + float(p4["dx"]) + _rng.randf_range(-3.0, 3.0),
			"y": _cy - _rng.randf_range(6.0, float(p4["h"]) * 0.6),
			"vy": 20.0, "g": 0.6, "life": 1.0,
		})


func _draw_crystals() -> void:
	var t := _time
	var k := _out_cubic(t / 0.6) * (1.0 - _smooth(_gone + 0.4, _gone + 1.2, t))
	if k > 0.0:
		_frost(_x0 - 34.0 * _size * k, _x0 + 34.0 * _size * k, 1.0, 10.0)
	if _broke and t > _gone + 0.05:
		return
	var m := _smooth(_gone, _gone + 0.9, t) if _end_mode == "melt" else 0.0
	var a := 1.0 - _smooth(_gone + 0.5, _gone + 1.0, t)
	var white := _end_mode == "shatter" and t > _gone - 0.06
	for p in _parts:
		var g := 0.0 if t < float(p["at"]) else _out_back((t - float(p["at"])) / 0.16, 2.2)
		var sw := fmod(t * 0.55 + float(p["phase"]), 1.4) / 0.6
		if g > 0.0:
			_crystal(_x0 + float(p["dx"]), _cy, float(p["h"]) * g * (1.0 - m * 0.85), float(p["w"]) * (1.0 - m * 0.3), float(p["lean"]) * (1.0 - m), a, white, sw if sw <= 1.0 else -1.0)


# ==============================================================================
# FREEZE
# ==============================================================================

func _update_freeze() -> void:
	var t := _time
	if not _body.is_empty() and t >= 0.45 and not _locked:
		_locked = true
	if _broke:
		return
	var b := _body
	if b.is_empty():
		return
	var lv := float(b["h"]) * (1.0 - _out_cubic(t / 0.45))
	if t < 0.45:
		if _rng.randf() < 0.7:
			_spawn(K_STAR, float(b["x0"]) + _rng.randf_range(2.0, float(b["w"]) - 2.0), float(b["y0"]) + lv, _rng.randf_range(-12.0, 12.0), -_rng.randf_range(0.0, 20.0), _rng.randf_range(0.25, 0.5), ICE[1] if _rng.randf() < 0.5 else Color.WHITE, _rng.randf_range(0.8, 2.0))
		if _rng.randf() < 0.3:
			_mist(float(b["x0"]) + float(b["w"]) / 2.0, float(b["y0"]) + float(b["h"]), 1, 0.6)
	if _locked and _hits_left > 0 and _rng.randf() < 0.12:
		_spawn(K_STAR, float(b["x0"]) + _rng.randf_range(1.0, float(b["w"]) - 1.0), float(b["y0"]) + _rng.randf_range(1.0, float(b["h"]) - 1.0), 0.0, -4.0, _rng.randf_range(0.3, 0.6), ICE[1] if _rng.randf() < 0.5 else Color.WHITE, _rng.randf_range(1.0, 2.2))


func _draw_freeze() -> void:
	var t := _time
	if _body.is_empty():
		return
	var b := _body
	var fa := _smooth(0.0, 0.3, t) * (1.0 - _smooth(_thaw_time + 0.5, _thaw_time + 1.5, t))
	if fa > 0.0:
		_frost(float(b["x0"]) - 6.0, float(b["x0"]) + float(b["w"]) + 6.0, fa, 5.0)
	if _broke:
		return
	var lv := float(b["h"]) * (1.0 - _out_cubic(t / 0.45))
	# Tinted body inside the shell (only the silhouette pixels).
	var sil_w := int(round(_sil_rect.size.x))
	var sil_h := int(round(_sil_rect.size.y))
	var col := ICE[2].lerp(ICE[3], 0.42)
	for y in sil_h:
		var row := (_sil_rect.position.y + float(y))
		if row < float(b["y0"]) + lv:
			continue
		for x in sil_w:
			if not _sil_mask.is_empty() and _sil_mask[y * sil_w + x] == 0:
				continue
			_put(_sil_rect.position.x + float(x), row, col)
	_draw_body(b, 0.38 if true else 1.0, t >= 0.45 and t < 0.5, lv)
	for sp in _spires:
		var g := _out_back(clampf((t - float(sp["at"])) / 0.12, 0.0, 1.0), 2.4)
		if g > 0.0:
			_crystal(float(sp["x"]), float(sp["base"]), float(sp["h"]) * g, float(sp["w"]), float(sp["lean"]) * g, 1.0, t < float(sp["at"]) + 0.04)
	if t < 0.45:
		var row2 := int(floorf(lv))
		for x in int(round(float(b["w"]))):
			if row2 >= 0 and row2 < int(b["h"]) and _body_on(b, x, row2):
				_dot(float(b["x0"]) + x, float(b["y0"]) + row2, Color.WHITE if _hash(float(x), 5.0) < 0.6 else ICE[1])
	if not _cracks.is_empty() and _crack_progress > 0.0:
		_draw_cracks(b, _cracks, _crack_progress, t - _crack_time)


# ==============================================================================
# SHARED ICE DRAWING (recipe's crystal / core / flare / body helpers)
# ==============================================================================

func _crystal(x: float, base: float, h: float, w: float, lean: float, a: float = 1.0, white: bool = false, glint: float = -1.0, dim: int = 0) -> void:
	if h < 1.5:
		return
	var tip_col: Color = ICE[1] if dim > 0 else Color.WHITE
	var top := base - h
	var ridge0 := x - w * 0.14
	var px_min := int(floorf(x - w / 2.0 - absf(lean) - 2.0))
	var px_max := int(ceilf(x + w / 2.0 + absf(lean) + 2.0))
	var py_min := int(floorf(top) - 1.0)
	var py_max := int(ceilf(base))
	for py in range(py_min, py_max + 1):
		for px in range(px_min, px_max + 1):
			if a < 1.0 and a <= _bayer(px, py):
				continue
			var u := (base - (float(py) + 0.5)) / h
			var inside := u >= 0.0 and u <= 1.0 and absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35
			if not inside:
				if _crystal_inside(px - 1, py, x, base, h, w, lean) or _crystal_inside(px + 1, py, x, base, h, w, lean) or _crystal_inside(px, py + 1, x, base, h, w, lean) or (_crystal_inside(px, py - 1, x, base, h, w, lean) and float(py) < base - 1.0):
					_put(float(px), float(py), ICE[clampi(7 + dim, 0, 7)])
				continue
			if white:
				_put(float(px), float(py), Color.WHITE)
				continue
			var rx := lerpf(ridge0, x + lean, u)
			var c := x + lean * u
			var hw := (w / 2.0) * (1.0 - u) + 0.35
			var fx := float(px) + 0.5
			var col: Color
			if u > 0.9:
				col = tip_col
			elif absf(fx - rx) < 0.55:
				col = ICE[clampi(1 + dim, 0, 7)]
			elif fx < rx:
				if fx - (c - hw) < 1.0:
					col = ICE[clampi(1 + dim, 0, 7)]
				elif (fx - (c - hw)) / maxf(1.0, rx - (c - hw)) > 0.55:
					col = ICE[clampi(2 + dim, 0, 7)]
				else:
					col = ICE[clampi(3 + dim, 0, 7)]
			else:
				if c + hw - fx < 1.2:
					col = ICE[clampi(6 + dim, 0, 7)]
				elif (fx - rx) / maxf(1.0, c + hw - rx) > 0.5:
					col = ICE[clampi(5 + dim, 0, 7)]
				else:
					col = ICE[clampi(4 + dim, 0, 7)]
			if glint >= 0.0 and fx <= rx + 0.6:
				var gg := absf(u - glint)
				if gg < 0.05:
					col = tip_col
				elif gg < 0.1:
					col = ICE[clampi(1 + dim, 0, 7)]
			if col != tip_col and _hash(float(px * 13 + py * 101), 0.0) < 0.05:
				col = ICE[clampi(1 + dim, 0, 7)]
			_put(float(px), float(py), col)


func _crystal_inside(px: int, py: int, x: float, base: float, h: float, w: float, lean: float) -> bool:
	var u := (base - (float(py) + 0.5)) / h
	if u < 0.0 or u > 1.0:
		return false
	return absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35


func _core(x: float, y: float, r: float, spin: float, k: float) -> void:
	if r < 0.6:
		return
	var xx := roundf(x)
	var yy := roundf(y)
	var n := roundi(r)
	var l := float(n) + 2.0 + r * (1.2 + 0.4 * sin(spin * 3.0))
	for dy in range(-n - 1, n + 2):
		for dx in range(-n - 1, n + 2):
			var m := absi(dx) + absi(dy)
			if m <= n + 1:
				var col: Color
				if m == n + 1:
					col = ICE[5]
				elif dx <= 0 and dy <= 0:
					col = Color.WHITE if float(m) < float(n) * 0.6 else ICE[1]
				elif dx > 0 and dy > 0:
					col = ICE[3]
				else:
					col = ICE[2]
				_put(xx + dx, yy + dy, col)
	for cr: Vector2 in CROSS:
		var d := float(n) + 1.0
		while d <= l:
			_dot(x + 0.5 + cr.x * d, y + 0.5 + cr.y * d, ICE[1] if d < l * 0.75 else ICE[2], k + 0.3)
			d += 0.5


func _flare(x: float, y: float, l: float, k: float) -> void:
	if l < 1.0:
		return
	for i in 8:
		var an := float(i) * PI / 4.0
		var length := l if i % 4 == 0 else (l * 0.6 if i % 2 == 0 else l * 0.3)
		var ca := cos(an)
		var sa := sin(an)
		var d := 0.0
		while d <= length:
			var u := d / length
			var col: Color = Color.WHITE if u < 0.35 else (ICE[1] if u < 0.7 else ICE[2])
			var a := 1.0 if u < 0.6 else k * 1.5 * (1.0 - u) + 0.2
			_dot(x + ca * d, y + sa * d, col, a)
			if i % 4 == 0 and u < 0.4:
				_dot(x + ca * d, y + sa * d + (1.0 if fmod(d, 2.0) < 1.0 else -1.0), ICE[1])
			d += 0.5


func _frost(x0: float, x1: float, a: float, edge: float) -> void:
	var x := floorf(minf(x0, x1))
	var xe := maxf(x0, x1)
	while x <= xe:
		var y := roundf(_ground_y)
		var h := _hash(x, 17.0)
		var d := 1.0
		if edge > 0.0:
			d = minf(absf(x - x0), absf(x - x1)) / edge
		if h < 0.75 * minf(1.0, d * 2.0):
			_dot(x, y, ICE[1] if h < 0.3 else ICE[2], a)
		if h < 0.4 * minf(1.0, d * 2.0):
			_dot(x, y + 1.0, ICE[3], a * 0.7)
		if h < 0.12 * d:
			_dot(x, y + 2.0, ICE[4], a * 0.6)
		x += 1.0


func _burst(x: float, y: float, n: int, up: float) -> void:
	for i in n:
		var a := -PI / 2.0 + _rng.randf_range(-1.3, 1.3)
		var sp := _rng.randf_range(120.0, 420.0) * up
		_add_bit({
			"kind": BIT_SHARD, "x": x + _rng.randf_range(-6.0, 6.0), "y": y,
			"vx": cos(a) * sp, "vy": sin(a) * sp,
			"g": 0.8, "drag": 0.6, "bounce": 0.3, "life": _rng.randf_range(0.9, 1.6),
			"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-18.0, 18.0),
			"s": _rng.randf_range(1.5, 3.5), "c": ICE[_rng.randi_range(2, 4)],
		})


func _mist(x: float, y: float, n: int, sp: float) -> void:
	for i in n:
		var sgn := -1.0 if _rng.randf() < 0.5 else 1.0
		_spawn(K_DUST, x + _rng.randf_range(-10.0, 10.0), y - _rng.randf_range(0.0, 6.0), sgn * _rng.randf_range(30.0, 160.0) * sp, -_rng.randf_range(2.0, 14.0), _rng.randf_range(0.6, 1.2), ICE[2] if _rng.randf() < 0.5 else ICE[3], _rng.randf_range(2.0, 4.0))


func _glints(x: float, y: float, n: int, w: float, h: float, col: Color = ICE[2]) -> void:
	for i in n:
		_spawn(K_STAR, x + _rng.randf_range(-w, w), y - _rng.randf_range(0.0, h), _rng.randf_range(-20.0, 20.0), _rng.randf_range(-30.0, 0.0), _rng.randf_range(0.4, 1.0), col, _rng.randf_range(1.0, 2.6))


# -- freeze body helpers -------------------------------------------------------

func _shell(s: Dictionary, g: int) -> Dictionary:
	var sw: int = int(s["w"])
	var sh: int = int(s["h"])
	var W := sw + g * 2
	var H := sh + g * 2
	var big := PackedByteArray()
	big.resize(W * H)
	big.fill(0)
	var data: PackedColorArray = s["data"]
	var bottom := -1
	for y in sh:
		for x in sw:
			if data[y * sw + x].a > 0.0 and y > bottom:
				bottom = y
	if bottom < 0:
		bottom = sh - 1
	for y in sh:
		for x in sw:
			if data[y * sw + x].a <= 0.0:
				continue
			for dy in range(-g, g + 1):
				for dx in range(-g, g + 1):
					if absi(dx) + absi(dy) <= g and y + dy <= bottom:
						big[(y + dy + g) * W + x + dx + g] = 1
	var x0 := W
	var y0 := H
	var x1 := -1
	var y1 := -1
	for y in H:
		for x in W:
			if big[y * W + x] == 1:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	var w := x1 - x0 + 1
	var h := y1 - y0 + 1
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		for x in w:
			m[y * w + x] = big[(y + y0) * W + x + x0]
	var bx0: int = int(s["x"]) - g + x0
	var by0: int = int(s["y"]) - g + y0
	return _facet(bx0, by0, w, h, m)


func _facet(x0: int, y0: int, w: int, h: int, m: PackedByteArray) -> Dictionary:
	var c := PackedColorArray()
	c.resize(w * h)
	var seeds_x: Array[float] = []
	var seeds_y: Array[float] = []
	var sc := maxi(4, roundi(float(w * h) / 70.0))
	for i in sc:
		seeds_x.append(_hash(float(i), 31.0 + float(w)) * w)
		seeds_y.append(_hash(float(i), 37.0 + float(h)) * h)
	for y in h:
		for x in w:
			if m[y * w + x] == 0:
				continue
			var d1 := 1e9
			var d2 := 1e9
			var kk := 0
			for i in sc:
				var dd := sqrt(pow(x + 0.5 - seeds_x[i], 2.0) + pow((y + 0.5 - seeds_y[i]) * 0.8, 2.0))
				if dd < d1:
					d2 = d1
					d1 = dd
					kk = i
				elif dd < d2:
					d2 = dd
			var sx := seeds_x[kk]
			var sy := seeds_y[kk]
			var lit := clampf(0.5 + 0.35 * (_hash(float(kk), 41.0) - 0.5) * 2.0 + 0.3 * ((sx - float(w) / 2.0) / float(w)) + 0.3 * ((sy - float(h) / 2.0) / float(h)), 0.0, 1.0)
			var sval := float(x) + float(y) * 0.6 - float(mini(w, h)) * 0.22
			var col: Color = ICE[clampi(2 + mini(3, int(floor(lit * 4.0))), 0, 7)]
			if d2 - d1 < 1.1:
				col = ICE[1] if (sx + sy) / float(w + h) < 0.55 else ICE[2]
			var at_left := x > 0 and m[y * w + x - 1] == 1
			var at_up := y > 0 and m[(y - 1) * w + x] == 1
			var at_right := x < w - 1 and m[y * w + x + 1] == 1
			var at_down := y < h - 1 and m[(y + 1) * w + x] == 1
			if not at_left or not at_up:
				col = ICE[1]
			if not at_right or (not at_down and y < h - 1):
				col = ICE[5]
			if sval > 0.0 and sval < 1.6 and y < int(float(h) * 0.6):
				col = Color.WHITE
			if _hash(float(x * 13 + y * 101), float(w)) < 0.03:
				col = ICE[1]
			c[y * w + x] = col
	return {"x0": x0, "y0": y0, "w": w, "h": h, "m": m, "c": c}


func _body_on(b: Dictionary, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= int(b["w"]) or y >= int(b["h"]):
		return false
	return b["m"][y * int(b["w"]) + x] == 1


func _draw_body(b: Dictionary, a: float, white: bool, min_row: float) -> void:
	var w: int = int(b["w"])
	var h: int = int(b["h"])
	var bx: int = int(b["x0"])
	var by: int = int(b["y0"])
	for y in range(-1, h + 1):
		if float(maxi(0, y)) < min_row:
			continue
		for x in range(-1, w + 1):
			if not _body_on(b, x, y):
				if _body_on(b, x - 1, y) or _body_on(b, x + 1, y) or _body_on(b, x, y - 1) or (_body_on(b, x, y + 1) and float(maxi(0, y + 1)) >= min_row):
					_put(float(bx + x), float(by + y), ICE[7])
				continue
			var col: Color = Color.WHITE if white else b["c"][y * w + x]
			if a >= 1.0 or white or col == ICE[1] or col == Color.WHITE or col == ICE[5]:
				_put(float(bx + x), float(by + y), col)
			else:
				_blend(float(bx + x), float(by + y), col, a)


func _grow_spires(b: Dictionary) -> void:
	_spires.clear()
	var w: int = int(b["w"])
	var h: int = int(b["h"])
	var bx: int = int(b["x0"])
	var by: int = int(b["y0"])
	var top := 0
	while top < h - 1 and _row_left(b, top) < 0:
		top += 1
	var y1 := mini(h - 1, top + 1)
	var tl := _row_left(b, y1)
	var tr := _row_right(b, y1)
	if tl < 0:
		tl = 0
		tr = w - 1
	_spires.append({"x": float(bx) + (float(tl) + float(tr)) / 2.0, "base": float(by) + float(top) + 4.0, "h": 10.0, "w": 5.0, "lean": _rng.randf_range(-2.0, 2.0), "at": 0.45})
	for k in 3:
		var yy := mini(h - 1, top + int(float(h) * (0.2 + 0.17 * float(k))))
		var l := _row_left(b, yy)
		var r := _row_right(b, yy)
		if l < 0:
			continue
		_spires.append({"x": float(bx) + float(l) + 1.5, "base": float(by) + float(yy) + 3.0, "h": _rng.randf_range(6.0, 9.0), "w": _rng.randf_range(3.5, 4.5), "lean": -_rng.randf_range(4.0, 6.0), "at": 0.45 + 0.03 * float(k + 1)})
		_spires.append({"x": float(bx) + float(r) - 0.5, "base": float(by) + float(yy) + 3.0, "h": _rng.randf_range(6.0, 9.0), "w": _rng.randf_range(3.5, 4.5), "lean": _rng.randf_range(4.0, 6.0), "at": 0.45 + 0.03 * (float(k) + 1.5)})
	for pair in [[-3.0, -5.0], [2.0, -2.0], [float(w) - 2.0, 2.0], [float(w) + 3.0, 5.0]]:
		_spires.append({"x": float(bx) + float(pair[0]), "base": float(by) + float(h), "h": _rng.randf_range(6.0, 10.0), "w": _rng.randf_range(4.0, 6.0), "lean": float(pair[1]), "at": 0.45 + _rng.randf_range(0.0, 0.08)})


func _row_left(b: Dictionary, y: int) -> int:
	var w: int = int(b["w"])
	for x in w:
		if b["m"][y * w + x] == 1:
			return x
	return -1


func _row_right(b: Dictionary, y: int) -> int:
	var w: int = int(b["w"])
	for x in range(w - 1, -1, -1):
		if b["m"][y * w + x] == 1:
			return x
	return -1


func _cracks_of(b: Dictionary, ix: int, iy: int, n: int) -> Array:
	var out: Array = []
	var w: int = int(b["w"])
	var h: int = int(b["h"])
	var walker := func(x: float, y: float, ang: float, length: float) -> void:
		var pts: Array[Vector2] = [Vector2(x, y)]
		var a := ang
		for s in int(length):
			a += _rng.randf_range(-0.55, 0.55)
			x += cos(a) * _rng.randf_range(1.5, 2.6)
			y += sin(a) * _rng.randf_range(1.5, 2.6)
			var inside: bool = x >= 0.0 and y >= 0.0 and x < float(w) and y < float(h) and b["m"][int(floor(y)) * w + int(floor(x))] == 1
			if not inside:
				break
			pts.append(Vector2(x, y))
		out.append(pts)
	for i in n:
		_rng.seed = 77 + i
		walker.call(float(ix), float(iy), (float(i) / float(n)) * TAU + _rng.randf_range(-0.3, 0.3), 30.0)
	return out


func _draw_cracks(b: Dictionary, cracks: Array, k: float, age: float) -> void:
	var bx: int = int(b["x0"])
	var by: int = int(b["y0"])
	for pts in cracks:
		var arr: Array = pts
		var n := int(floor(float(arr.size()) * k))
		for i in n:
			var p: Vector2 = arr[i]
			var px := int(floor(float(bx) + p.x))
			var py := int(floor(float(by) + p.y))
			var fresh := i > n - 3 and age < 0.3
			_put(float(px), float(py), Color.WHITE if fresh else ICE[6])
			if not fresh:
				_put(float(px), float(py - 1), ICE[0])


func _burst_body(b: Dictionary, ix: int, iy: int, a: float, power: float) -> void:
	var w: int = int(b["w"])
	var h: int = int(b["h"])
	var bx: int = int(b["x0"])
	var by: int = int(b["y0"])
	for y in h:
		for x in w:
			if b["m"][y * w + x] == 0 or _hash(float(x * 7 + y * 131), 3.0) > 0.16:
				continue
			var dx := float(x - ix)
			var dy := float(y - iy)
			var d := sqrt(dx * dx + dy * dy)
			if d == 0.0:
				d = 1.0
			var sp := _rng.randf_range(120.0, 360.0) * power
			_add_bit({
				"kind": BIT_SHARD, "x": float(bx + x), "y": float(by + y),
				"vx": (dx / d) * sp + cos(a) * _rng.randf_range(60.0, 240.0) * power,
				"vy": (dy / d) * sp * 0.8 + sin(a) * _rng.randf_range(60.0, 200.0) * power - _rng.randf_range(80.0, 260.0) * power,
				"g": 0.9, "drag": 0.5, "bounce": 0.25, "life": _rng.randf_range(1.0, 1.6),
				"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-22.0, 22.0),
				"s": _rng.randf_range(1.5, 4.0), "c": b["c"][y * w + x],
			})
	for i in maxi(4, roundi(float(w * h) / 70.0)):
		var x2 := 0
		var y2 := 0
		for k2 in 20:
			if b["m"][y2 * w + x2] == 1:
				break
			x2 = _rng.randi_range(0, w - 1)
			y2 = _rng.randi_range(0, h - 1)
		var dx2 := float(x2 - ix)
		var dy2 := float(y2 - iy)
		var d2 := sqrt(dx2 * dx2 + dy2 * dy2)
		if d2 == 0.0:
			d2 = 1.0
		var sp2 := _rng.randf_range(100.0, 260.0) * power
		_add_bit({
			"kind": BIT_CHUNK, "x": float(bx + x2), "y": float(by + y2),
			"vx": (dx2 / d2) * sp2 + cos(a) * _rng.randf_range(40.0, 160.0) * power,
			"vy": (dy2 / d2) * sp2 * 0.6 - _rng.randf_range(120.0, 300.0) * power,
			"g": 1.0, "drag": 0.4, "bounce": 0.3, "life": _rng.randf_range(1.2, 1.8),
			"a": _rng.randf_range(0.0, TAU), "va": _rng.randf_range(-14.0, 14.0),
			"s": _rng.randf_range(2.2, 4.5), "c": ICE[2],
		})
	_mist(float(bx) + float(w) / 2.0, float(by) + float(h), 12, 1.2)
	_glints(float(bx) + float(w) / 2.0, float(by + h), 8, float(w) * 1.2, float(h), ICE[1])
	_ground_y = float(by + h)


# ==============================================================================
# MATH HELPERS
# ==============================================================================

func _hash(n: float, k: float = 0.0) -> float:
	var v := (int(round(n)) + 1 + int(round(k)) * 7919) * 2654435761
	v = v & 0xFFFFFFFF
	return float(v % 100000) / 100000.0


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)


func _out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u
