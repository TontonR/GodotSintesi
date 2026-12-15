class_name IceNova
extends Node2D
## Frost nova of the ice wizard: charges at the boss's feet, then releases an
## expanding ring that snaps crystal clusters up along the ground. Anything
## caught inside the ring takes damage and is chilled; the hit is unblockable.
## Drawn in code, following Sprite Fusion's ice "nova" situation (MIT).

@export var charge_time: float = 0.8
@export var spread_time: float = 0.7
@export var hold_time: float = 0.75
@export var reach: float = 200.0
@export var damage: int = 18

const ICE_PALETTE := [
	Color(1.0, 1.0, 1.0),
	Color(0.863, 0.984, 1.0),
	Color(0.651, 0.925, 1.0),
	Color(0.384, 0.784, 0.957),
	Color(0.227, 0.545, 0.847),
	Color(0.173, 0.345, 0.667),
	Color(0.129, 0.184, 0.420),
	Color(0.082, 0.102, 0.239),
]
const LAYOUT := [[0.1, 30, 2], [0.16, 6, 0], [0.22, 24, 2], [0.29, 5, 0], [0.36, 19, 1], [0.44, 5, 0], [0.52, 15, 1], [0.6, 4, 0], [0.68, 11, 1], [0.76, 4, 0], [0.84, 8, 0], [0.92, 3, 0]]

var _caster: Node2D = null
var _center: Vector2 = Vector2.ZERO
var _ground_y: float = 20.0
var _time: float = 0.0
var _hit_done := false
var _sites: Array = []
var _rng: RandomNumberGenerator


func setup(caster: Node2D, center: Vector2, nova_damage: int, nova_reach: float, nova_charge: float) -> void:
	_caster = caster
	_center = center
	damage = maxi(nova_damage, 0)
	reach = maxf(nova_reach, 10.0)
	charge_time = maxf(nova_charge, 0.1)
	_rng = RandomNumberGenerator.new()
	_rng.seed = 12345
	_build_sites()


func _build_sites() -> void:
	var S := 1.0
	var REACH := reach
	var cx := 0.0
	var cy := _ground_y
	var sites := []
	for side in [-1, 1]:
		for i in LAYOUT.size():
			var entry = LAYOUT[i]
			var q0: float = entry[0]
			var h0: float = entry[1]
			var kids: int = entry[2]
			var q := q0 + _rng.randf_range(-0.025, 0.025)
			var h := h0 * S * _rng.randf_range(0.85, 1.1)
			var w := clampf(h * _rng.randf_range(0.45, 0.55), 3.0 * S, 16.0 * S)
			var parts := [{"dx": 0.0, "h": h, "w": w, "lean": float(side) * h * _rng.randf_range(0.12, 0.3)}]
			for j in range(kids if kids > 0 else 0):
				var sgn := 1 if (j % 2 == 0) else -1
				if j % 2 == 0:
					sgn = side
				else:
					sgn = -side
				var kh := h * _rng.randf_range(0.4, 0.62)
				parts.push_front({"dx": float(sgn) * _rng.randf_range(0.3, 0.5) * w, "h": kh, "w": w * 0.62, "lean": float(sgn) * kh * _rng.randf_range(0.35, 0.6)})
			var dim := 1 if (h0 > 6 and int(i / 2 + (1 if side > 0 else 0)) % 2 == 0) else 0
			var site := {
				"x": cx + float(side) * q * REACH,
				"q": q,
				"h": h,
				"w": w,
				"dim": dim,
				"parts": parts,
				"t0": charge_time + spread_time * (1.0 - pow(1.0 - clampf(q, 0.0, 1.0), 1.0 / 3.0)) + _rng.randf_range(0.0, 0.03),
				"tb": charge_time + spread_time + hold_time + 0.4 * q + _rng.randf_range(0.0, 0.08),
				"up": false,
				"broke": false,
			}
			sites.append(site)
	_sites = sites


func _ready() -> void:
	z_index = 5
	global_position = _center


func _physics_process(delta: float) -> void:
	_time += delta
	_try_hit()
	queue_redraw()
	var gone := charge_time + spread_time + hold_time + 0.9
	if _time >= gone:
		queue_free()


func _try_hit() -> void:
	if _hit_done:
		return
	if _time < charge_time:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var dist := player.global_position.distance_to(_center)
	var front := _front_radius()
	if dist <= front + 16.0:
		_hit_done = true
		if player.has_method("apply_freeze"):
			player.call("apply_freeze", 1.4, 3)
		if player.has_method("take_damage_from"):
			var origin := _center
			if is_instance_valid(_caster):
				origin = _caster.global_position
			player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self, true)
		elif player.has_method("take_damage"):
			player.call("take_damage", damage)


func _front_radius() -> float:
	if _time < charge_time:
		return 0.0
	var a := clampf((_time - charge_time) / spread_time, 0.0, 1.0)
	return reach * (1.0 - pow(1.0 - a, 3.0))


func _draw() -> void:
	if not _vfx_enabled():
		return
	var t := _time
	var B := charge_time
	var SPREAD := spread_time
	var HOLD := hold_time
	var REACH := reach
	var cx := 0.0
	var cy := 0.0  # core center local
	var ground := _ground_y  # ground local y
	# Charge phase
	if t < B:
		var k := t / B
		var beat := 1.0 + 0.25 * exp(-pow((t - B * 0.55), 2.0) / 0.002) + 0.3 * exp(-pow((t - B * 0.85), 2.0) / 0.002)
		var r := (1.0 + 3.5 * k * k) * beat
		draw_circle(Vector2(cx, cy), r + 2.0, ICE_PALETTE[5])
		draw_circle(Vector2(cx, cy), r, ICE_PALETTE[1])
		# streaks converging
		for i in 8:
			var ang := float(i) * PI / 4.0
			var len := r * (2.0 + float(i % 3))
			var ca := cos(ang)
			var sa := sin(ang)
			for d in range(0, int(len)):
				var u := float(d) / maxf(len, 1.0)
				var col := ICE_PALETTE[1] if u < 0.7 else ICE_PALETTE[2]
				draw_rect(Rect2(cx + ca * float(d), cy + sa * float(d), 1.0, 1.0), col)
		return
	# Release
	var a := clampf((t - B) / SPREAD, 0.0, 1.0)
	var fr := REACH * (1.0 - pow(1.0 - a, 3.0))
	# ring outline (upper half)
	var pts := PackedVector2Array()
	for i in 48:
		var ang := PI * float(i) / 48.0  # 0..PI upper half
		# map to upper semicircle
		pass
	# draw full circle outline
	var ring_pts := PackedVector2Array()
	for i in 64:
		var ang := TAU * float(i) / 64.0
		ring_pts.append(Vector2(cx + cos(ang) * fr, cy + sin(ang) * fr))
	ring_pts.append(ring_pts[0])
	draw_polyline(ring_pts, ICE_PALETTE[2], 2.0)
	# frost crust on ground
	var kcrust := 1.0 - smooth(B + 0.1, charge_time + spread_time + hold_time, t)
	if kcrust > 0.0:
		var half := 34.0 * kcrust
		for x in range(int(cx - half), int(cx + half) + 1):
			var dist := absf(float(x) - cx) / maxf(half, 1.0)
			if dist > 1.0:
				continue
			var hh := _hash(float(x), 17.0)
			if hh < 0.75 * (1.0 - dist):
				draw_rect(Rect2(float(x), ground, 1.0, 1.0), ICE_PALETTE[1])
			if hh < 0.4 * (1.0 - dist):
				draw_rect(Rect2(float(x), ground + 1.0, 1.0, 1.0), ICE_PALETTE[3])
	# crystal clusters
	for s in _sites:
		if not s["up"] and t >= s["t0"]:
			s["up"] = true
		if not s["up"]:
			continue
		if s["broke"]:
			continue
		if t >= s["tb"]:
			s["broke"] = true
			continue
		var g := _out_back(clampf((t - s["t0"]) / 0.1, 0.0, 1.0), 2.6)
		var white: bool = t > s["tb"] - 0.05 or t < s["t0"] + 0.03
		var sw := fmod((t - s["t0"]) * 0.7 + s["q"] * 3.0, 1.6) / 0.5
		var glint := sw if sw <= 1.0 else -1.0
		for p in s["parts"]:
			var pp: Dictionary = p
			_draw_crystal(s["x"] + pp["dx"], ground, pp["h"] * g, pp["w"], pp["lean"] * g, 1.0, white, glint)
	# vapour along front (simple)
	if t < B + SPREAD:
		for i in 6:
			var ang := float(i) * TAU / 6.0
			var vx := cos(ang) * fr
			var vy := sin(ang) * fr * 0.3
			draw_rect(Rect2(cx + vx, ground - absf(vy) - 4.0, 1.0, 1.0), ICE_PALETTE[3])


func _draw_crystal(x: float, base: float, h: float, w: float, lean: float, a: float, white: bool, glint: float = -1.0) -> void:
	if h < 1.5:
		return
	var top := base - h
	var ridge0 := x - w * 0.14
	var px_min := int(floor(x - w / 2.0 - abs(lean) - 2.0))
	var px_max := int(ceil(x + w / 2.0 + abs(lean) + 2.0))
	var py_min := int(floor(top) - 1.0)
	var py_max := int(ceil(base))
	for py in range(py_min, py_max + 1):
		for px in range(px_min, px_max + 1):
			if a < 1.0 and a <= _bayer(px, py):
				continue
			var u := (base - (float(py) + 0.5)) / h
			var inside: bool = u >= 0.0 and u <= 1.0 and absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35
			if not inside:
				if _crystal_inside(px - 1, py, x, base, h, w, lean) or _crystal_inside(px + 1, py, x, base, h, w, lean) or _crystal_inside(px, py + 1, x, base, h, w, lean) or (_crystal_inside(px, py - 1, x, base, h, w, lean) and float(py) < base - 1.0):
					draw_rect(Rect2(float(px), float(py), 1.0, 1.0), ICE_PALETTE[7])
				continue
			if white:
				draw_rect(Rect2(float(px), float(py), 1.0, 1.0), Color.WHITE)
				continue
			var rx := lerpf(ridge0, x + lean, u)
			var c := x + lean * u
			var hw := (w / 2.0) * (1.0 - u) + 0.35
			var fx := float(px) + 0.5
			var col_idx := 0
			if u > 0.9:
				col_idx = -1
			elif absf(fx - rx) < 0.55:
				col_idx = 1
			elif fx < rx:
				if fx - (c - hw) < 1.0:
					col_idx = 1
				elif (fx - (c - hw)) / maxf(1.0, rx - (c - hw)) > 0.55:
					col_idx = 2
				else:
					col_idx = 3
			else:
				if c + hw - fx < 1.2:
					col_idx = 6
				elif (fx - rx) / maxf(1.0, c + hw - rx) > 0.5:
					col_idx = 5
				else:
					col_idx = 4
			var color: Color
			if col_idx == -1:
				color = Color.WHITE
			else:
				color = ICE_PALETTE[col_idx]
			if glint >= 0.0 and fx <= rx + 0.6:
				var gg := absf(u - glint)
				if gg < 0.05:
					color = Color.WHITE
				elif gg < 0.1:
					color = ICE_PALETTE[1]
			draw_rect(Rect2(float(px), float(py), 1.0, 1.0), color)


func _crystal_inside(px: int, py: int, x: float, base: float, h: float, w: float, lean: float) -> bool:
	var u := (base - (float(py) + 0.5)) / h
	if u < 0.0 or u > 1.0:
		return false
	return absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35


func _hash(n: float, k: float = 0.0) -> float:
	return absf(sin(n * 12.9898 + k * 78.233) * 43758.5453) - floor(absf(sin(n * 12.9898 + k * 78.233) * 43758.5453))


func smooth(a: float, b: float, x: float) -> float:
	var t := (x - a) / (b - a)
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	return t * t * (3.0 - 2.0 * t)


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


func _bayer(px: int, py: int) -> float:
	const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	return (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))