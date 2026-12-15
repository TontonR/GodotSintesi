class_name IceSpikes
extends Node2D
## Ice spikes of the frost wizard (T-0164): a row of floor marks warns, then a
## spike bursts out of each one for a moment. Standing on a mark costs damage
## and a slow; walking out is the whole dodge. Drawn in code, faceted like the
## "spikes" situation of Sprite Fusion's ice VFX (MIT).

## Seconds the marks warn before the spikes come out.
@export var telegraph_time: float = 0.75
## Seconds the spikes stay up after bursting.
@export var active_time: float = 0.3
## Damage of a spike the player is standing on.
@export var damage: int = 9
## Movement multiplier of the slow (0.55 = 45 % slower).
@export var slow_multiplier: float = 0.55
## Seconds the slow lasts.
@export var slow_seconds: float = 1.2
## px from a spike centre where it hits.
@export var hit_radius: float = 14.0

# Sprite Fusion ice palette (ICE0).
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
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _caster: Node2D = null
var _spots: PackedVector2Array
var _time: float = 0.0
var _raised := false
var _done := false
var _burst_done := false


func setup(caster: Node2D, spots: PackedVector2Array, spike_damage: int, telegraph: float) -> void:
	_caster = caster
	_spots = spots
	damage = maxi(spike_damage, 0)
	telegraph_time = maxf(telegraph, 0.05)


func _ready() -> void:
	# Above the floor decor, below the player and the enemies.
	z_index = 4


func _physics_process(delta: float) -> void:
	_time += delta
	if not _raised:
		if _time >= telegraph_time:
			_raised = true
			_hit_player()
			_burst_particles()
		return
	if _time >= telegraph_time + active_time and not _done:
		_done = true
		queue_free()


func _process(_delta: float) -> void:
	queue_redraw()


func _burst_particles() -> void:
	if _burst_done:
		return
	_burst_done = true
	if not _vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	for spot in _spots:
		var particles := CPUParticles2D.new()
		particles.z_index = 5
		var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		particles.texture = ImageTexture.create_from_image(img)
		particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		particles.one_shot = true
		particles.emitting = false
		particles.amount = 10
		particles.lifetime = 0.8
		particles.explosiveness = 1.0
		particles.direction = Vector2.UP
		particles.spread = 180.0
		particles.gravity = Vector2(0.0, 120.0)
		particles.initial_velocity_min = 40.0
		particles.initial_velocity_max = 90.0
		particles.scale_amount_min = 1.0
		particles.scale_amount_max = 2.0
		parent.add_child(particles)
		particles.global_position = spot + Vector2(0.0, -4.0)
		particles.emitting = true
		get_tree().create_timer(1.1).timeout.connect(particles.queue_free)


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var hit := false
	for spot in _spots:
		if spot.distance_to(player.global_position + Vector2(0.0, -12.0)) <= hit_radius + 8.0:
			hit = true
			break
	if not hit:
		return
	if player.has_method("apply_freeze"):
		player.call("apply_freeze", slow_seconds, 3)
	elif player.has_method("apply_slow"):
		player.call("apply_slow", slow_multiplier, slow_seconds)
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", damage)


func _draw() -> void:
	if not _vfx_enabled():
		return
	if not _raised:
		var u := clampf(_time / maxf(telegraph_time, 0.01), 0.0, 1.0)
		for spot in _spots:
			# Frost crust telegraph on the ground.
			var crust_w := 22.0
			for x in range(int(spot.x - crust_w), int(spot.x + crust_w) + 1):
				var dist := absf(float(x) - spot.x) / crust_w
				if dist > 1.0:
					continue
				var hsh := _hash(float(x), 17.0)
				if hsh < 0.75 * minf(1.0, (1.0 - dist) * 2.0):
					draw_rect(Rect2(float(x), spot.y, 1.0, 1.0), Color(ICE_PALETTE[1], 0.5 + 0.5 * u))
				if hsh < 0.4 * minf(1.0, (1.0 - dist) * 2.0):
					draw_rect(Rect2(float(x), spot.y + 1.0, 1.0, 1.0), Color(ICE_PALETTE[3], (0.5 + 0.5 * u) * 0.7))
				if hsh < 0.12 * (1.0 - dist):
					draw_rect(Rect2(float(x), spot.y + 2.0, 1.0, 1.0), Color(ICE_PALETTE[4], (0.5 + 0.5 * u) * 0.6))
			# Warning ring.
			var ring_pts := PackedVector2Array()
			var rx := 17.0
			var ry := 5.5
			for i in 20:
				var ang := TAU * float(i) / 20.0
				ring_pts.append(spot + Vector2(cos(ang) * rx, sin(ang) * ry))
			ring_pts.append(ring_pts[0])
			draw_polyline(ring_pts, Color(ICE_PALETTE[1], 0.5 + 0.5 * u), 1.0 + 2.0 * u)
			var fill := PackedVector2Array()
			for i in 20:
				var ang := TAU * float(i) / 20.0
				fill.append(spot + Vector2(cos(ang) * 16.0, sin(ang) * 5.0))
			draw_colored_polygon(fill, Color(ICE_PALETTE[3], 0.16 + 0.16 * u))
		return
	# Raised phase.
	var t_since := _time - telegraph_time
	var g := _out_back(clampf(t_since / 0.11, 0.0, 1.0), 2.4)
	var fade := 1.0
	if t_since > active_time * 0.7:
		fade = clampf((active_time - t_since) / (active_time * 0.3), 0.0, 1.0)
	if g <= 0.0 or fade <= 0.0:
		return
	var white := t_since < 0.06 or t_since > active_time - 0.05
	for spot in _spots:
		var h := 26.0 * g
		var w := 10.0
		var lean := 1.5
		# Side crystals.
		for k in [-1, 1]:
			var kdx := float(k) * 4.0
			var kh := 0.4
			var klean := float(k) * 3.0
			_draw_crystal(spot.x + kdx * (w / 8.0), spot.y, h * kh * g, w * 0.55, klean * g, fade, white)
		# Main crystal.
		_draw_crystal(spot.x, spot.y, h * g + 6.0 * g, w, lean * g, fade, white)
		# Glow at base.
		# (approximated by a few bright pixels)
		for i in 3:
			var gx := spot.x + float(i - 1) * 2.0
			draw_rect(Rect2(gx, spot.y - 2.0, 1.0, 1.0), Color(ICE_PALETTE[1], 0.6 * fade))


func _draw_crystal(x: float, base: float, h: float, w: float, lean: float, a: float, white: bool, glint: float = -1.0, dim: int = 0) -> void:
	if h < 1.5:
		return
	var tip_color: Color = (Color.WHITE if dim == 0 else _ice_color(1, dim))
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
				# outline: any 4-neighbor inside?
				if _crystal_inside(px - 1, py, x, base, h, w, lean) or _crystal_inside(px + 1, py, x, base, h, w, lean) or _crystal_inside(px, py + 1, x, base, h, w, lean) or (_crystal_inside(px, py - 1, x, base, h, w, lean) and float(py) < base - 1.0):
					draw_rect(Rect2(float(px), float(py), 1.0, 1.0), _ice_color(7, dim))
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
			elif abs(fx - rx) < 0.55:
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
				color = tip_color
			else:
				color = _ice_color(col_idx, dim)
			if glint >= 0.0 and fx <= rx + 0.6:
				var gg := absf(u - glint)
				if gg < 0.05:
					color = tip_color
				elif gg < 0.1:
					color = _ice_color(1, dim)
			var tip_check: Color = tip_color
			if color != tip_check and _hash(float(px) * 13.0 + float(py) * 101.0) < 0.05:
				color = _ice_color(1, dim)
			draw_rect(Rect2(float(px), float(py), 1.0, 1.0), color)


func _crystal_inside(px: int, py: int, x: float, base: float, h: float, w: float, lean: float) -> bool:
	var u := (base - (float(py) + 0.5)) / h
	if u < 0.0 or u > 1.0:
		return false
	return absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35


func _ice_color(i: int, dim: int = 0) -> Color:
	return ICE_PALETTE[mini(7, i + dim)]


func _bayer(px: int, py: int) -> float:
	return (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0


func _hash(n: float, k: float = 0.0) -> float:
	return absf(sin(n * 12.9898 + k * 78.233) * 43758.5453) - floor(absf(sin(n * 12.9898 + k * 78.233) * 43758.5453))


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))