class_name IceSpikes
extends Node2D
## Ice spikes of the frost wizard (T-0164): a row of spikes that erupts from the
## boss's side towards the player, staggered, drawn in code. No ground telegraph
## marks: the row itself is the warning. Standing on an erupting spike costs
## damage and freezes the player.

@export var damage: int = 9
## Seconds a spike stays up after erupting.
@export var active_time: float = 0.3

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
var _spikes: Array = []
var _time: float = 0.0
var _damage_done := false


func setup(caster: Node2D, origin_x: float, dir: float, count: int, spike_damage: int) -> void:
	_caster = caster
	damage = maxi(spike_damage, 0)
	var d := 1.0 if dir >= 0.0 else -1.0
	var gap := 42.0
	for i in maxi(count, 1):
		var x := origin_x + d * (46.0 + float(i) * gap)
		var base_y := _ground_y_at(x)
		var h := 20.0 + float(i) * 4.0
		var w := 10.0 + float(i) * 1.2
		var lean := d * (1.5 + float(i) * 0.4)
		var kids := []
		for k in [-1, 1]:
			kids.append({"dx": float(k) * 4.0, "h": 0.4, "lean": float(k) * 3.0})
		_spikes.append({
			"x": x,
			"base": base_y,
			"h": h,
			"w": w,
			"lean": lean,
			"kids": kids,
			"erupt": 0.28 + float(i) * 0.085,
			"break": 0.28 + float(i) * 0.085 + active_time + float(i) * 0.07,
			"erupted": false,
			"broken": false,
			"burst_done": false,
		})


func _ready() -> void:
	z_index = 4


func _physics_process(delta: float) -> void:
	_time += delta
	for s in _spikes:
		if not s["erupted"] and _time >= s["erupt"]:
			s["erupted"] = true
			_on_erupt(s)
		if s["erupted"] and not s["broken"] and _time >= s["break"]:
			s["broken"] = true
	queue_redraw()
	# auto-free after all broken
	var all_broken := true
	for s in _spikes:
		if not s["broken"]:
			all_broken = false
			break
	if all_broken and _time >= (_spikes.back()["break"] if not _spikes.is_empty() else 0.0) + 0.2:
		queue_free()


func _on_erupt(s: Dictionary) -> void:
	if not _vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	# burst particles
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
	particles.global_position = Vector2(s["x"], s["base"]) + Vector2(0.0, -4.0)
	particles.emitting = true
	get_tree().create_timer(1.1).timeout.connect(particles.queue_free)
	# damage + freeze (once)
	if _damage_done:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var spot := Vector2(s["x"], s["base"])
	if spot.distance_to(player.global_position + Vector2(0.0, -12.0)) <= 18.0:
		_damage_done = true
		if player.has_method("apply_freeze"):
			player.call("apply_freeze", 1.2, 3)
		if player.has_method("take_damage_from"):
			var origin := spot
			if is_instance_valid(_caster):
				origin = _caster.global_position
			player.call("take_damage_from", damage, origin, 0.0, 0.0, 0.0, self)


func _draw() -> void:
	if not _vfx_enabled():
		return
	for s in _spikes:
		if not s["erupted"]:
			continue
		var local := _time - float(s["erupt"])
		if local < 0.0:
			continue
		var g := _out_back(clampf(local / 0.11, 0.0, 1.0), 2.4)
		var fade := 1.0
		if local > active_time * 0.7:
			fade = clampf((active_time + 0.1 - local) / (active_time * 0.3 + 0.1), 0.0, 1.0)
		if g <= 0.0 or fade <= 0.0:
			continue
		var white := local < 0.06
		var x := float(s["x"])
		var base := float(s["base"])
		var h := float(s["h"]) * g
		var w := float(s["w"])
		var lean := float(s["lean"]) * g
		for k in s["kids"]:
			var kd: Dictionary = k
			_draw_crystal(x + float(kd["dx"]) * (w / 8.0), base, h * float(kd["h"]) * g, w * 0.55, float(kd["lean"]) * g, fade, white)
		_draw_crystal(x, base, h + 6.0 * g, w, lean, fade, white)


func _draw_crystal(x: float, base: float, h: float, w: float, lean: float, a: float, white: bool) -> void:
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
			draw_rect(Rect2(float(px), float(py), 1.0, 1.0), Color(color, a))


func _crystal_inside(px: int, py: int, x: float, base: float, h: float, w: float, lean: float) -> bool:
	var u := (base - (float(py) + 0.5)) / h
	if u < 0.0 or u > 1.0:
		return false
	return absf(float(px) + 0.5 - (x + lean * u)) <= (w / 2.0) * (1.0 - u) + 0.35


func _ground_y_at(x: float) -> float:
	if is_instance_valid(_caster) and _caster.has_method("_ground_y_at"):
		var v = _caster.call("_ground_y_at", x)
		if v is float and not is_nan(v):
			return v
	# fallback: caster's y
	if is_instance_valid(_caster):
		return _caster.global_position.y
	return 0.0


func _bayer(px: int, py: int) -> float:
	return (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))