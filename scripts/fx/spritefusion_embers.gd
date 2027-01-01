class_name SpriteFusionEmbers
extends Sprite2D
## Port of the free (MIT) `embers` recipe from Sprite Fusion's VFX library:
##   https://www.spritefusion.com/pixel-art-vfx/embers
## Source: `assets/vfx/spritefusion/embers.ts`. An area breathes: a dithered
## heat glow rises from its bottom edge while ember sparks and cinders drift up.
## Used as the fire wizard's ambient aura. Draws into an RGBA8 canvas anchored
## in the world and can follow a target (the boss).

const PX := 1.0
const HOT := Color(1.0, 0.953, 0.651)
const YELLOW := Color(1.0, 0.886, 0.42)
const ORANGE := Color(1.0, 0.541, 0.165)
const DEEP_ORANGE := Color(0.949, 0.337, 0.114)
const RED := Color(0.788, 0.157, 0.122)
const DARK: Array[Color] = [RED, Color(0.541, 0.122, 0.09), Color(0.31, 0.102, 0.075)]
const ASH: Array[Color] = [Color(0.353, 0.318, 0.376), Color(0.227, 0.204, 0.259)]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Ember canvas rebuild cadence (T-0218): 30 fps instead of every frame.
const REDRAW_INTERVAL := 1.0 / 30.0

@export var density: float = 1.0
@export var heat: bool = true

var _area := Rect2()
var _follow: Node2D = null
var _rng := RandomNumberGenerator.new()
var _sparks: Array[Dictionary] = []
var _cinders: Array[Dictionary] = []
var _time := 0.0
var _stopped := false
var _active := false
var _origin := Vector2.ZERO
var _canvas_size := Vector2i.ZERO
var _redraw_wait := 0.0
var _image: Image
var _texture: ImageTexture


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 4


## `area` is in world coords, or local to `follow` when given. `density`
## scales emission; `seed` fixes the particle stream.
func play(area: Rect2, ember_density: float = 1.0, seed: int = 1, follow: Node2D = null, show_heat: bool = true) -> void:
	_area = area
	_follow = follow
	density = ember_density
	heat = show_heat
	_rng.seed = seed
	_sparks.clear()
	_cinders.clear()
	_time = 0.0
	_redraw_wait = 0.0
	_stopped = false
	_active = true
	var margin := 60.0
	_origin = Vector2(floorf(_area.position.x - margin), floorf(_area.position.y - margin))
	_canvas_size = Vector2i(maxi(ceili(_area.size.x + margin * 2.0), 8), maxi(ceili(_area.size.y + margin * 2.0 + 12.0), 8))
	_image = Image.create(_canvas_size.x, _canvas_size.y, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0, 0, 0, 0))
	_texture = ImageTexture.create_from_image(_image)
	texture = _texture
	_place()
	set_process(true)


func stop() -> void:
	_stopped = true


func _place() -> void:
	var base := _follow.global_position if (_follow != null and is_instance_valid(_follow)) else Vector2.ZERO
	global_position = base + _origin


func _process(delta: float) -> void:
	if not _active:
		return
	if _follow != null:
		if not is_instance_valid(_follow):
			queue_free()
			return
		_place()
	_time += delta
	if not _stopped:
		for i in 2:
			if _rng.randf() < 0.8 * density:
				_spark(_rng.randf_range(_area.position.x - 40.0, _area.position.x + _area.size.x + 40.0), _rng.randf_range(_area.position.y + _area.size.y - 10.0, _area.position.y + _area.size.y + 40.0), _rng.randf_range(-40.0, 40.0), -_rng.randf_range(90.0, 240.0), _rng.randf_range(2.2, 4.2))
		if _rng.randf() < 0.22 * density:
			_cinder(_rng.randf_range(_area.position.x, _area.position.x + _area.size.x), _rng.randf_range(-20.0, 20.0), -_rng.randf_range(50.0, 110.0), _rng.randf_range(3.5, 6.0), 2.0 if _rng.randf() < 0.3 else 1.0, false)
		if _rng.randf() < 0.05 * density:
			_cinder(_rng.randf_range(_area.position.x, _area.position.x + _area.size.x), _rng.randf_range(-20.0, 20.0), -_rng.randf_range(30.0, 60.0), _rng.randf_range(5.0, 7.0), 1.0, true)
	var bottom := _area.position.y + _area.size.y + 10.0
	for i in range(_cinders.size() - 1, -1, -1):
		var c: Dictionary = _cinders[i]
		c["life"] = float(c["life"]) - delta
		if float(c["life"]) <= 0.0:
			_cinders.remove_at(i)
			continue
		c["vx"] = float(c["vx"]) + _noise(_time * 0.9 + float(c["seed"]), 1.0) * 60.0 * delta
		c["vx"] = float(c["vx"]) - float(c["vx"]) * 0.8 * delta
		c["x"] = float(c["x"]) + float(c["vx"]) * delta + sin(_time * 2.0 + float(c["seed"])) * 10.0 * delta
		c["y"] = float(c["y"]) + float(c["vy"]) * delta
	for i in range(_sparks.size() - 1, -1, -1):
		var p: Dictionary = _sparks[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			_sparks.remove_at(i)
			continue
		p["vy"] = float(p["vy"]) + (-60.0 + sin(_time * 3.0 + float(p["seed"])) * 40.0) * delta
		p["vx"] = float(p["vx"]) + cos(_time * 2.3 + float(p["seed"])) * 90.0 * delta
		p["vx"] = float(p["vx"]) - float(p["vx"]) * 1.6 * delta
		p["vy"] = float(p["vy"]) - float(p["vy"]) * 1.6 * delta
		p["x"] = float(p["x"]) + float(p["vx"]) * delta
		p["y"] = float(p["y"]) + float(p["vy"]) * delta
	_redraw_wait -= delta
	if _redraw_wait <= 0.0:
		_redraw_wait = REDRAW_INTERVAL
		_draw()
	if _stopped and _sparks.is_empty() and _cinders.is_empty():
		set_process(false)
		_active = false
		queue_free()


func _spark(x: float, y: float, vx: float, vy: float, life: float) -> void:
	_sparks.append({"x": x, "y": y, "vx": vx, "vy": vy, "life": life, "max": life, "seed": _rng.randf() * 100.0})


func _cinder(x: float, vx: float, vy: float, life: float, s: float, ash: bool) -> void:
	var bottom := _area.position.y + _area.size.y
	_cinders.append({"x": x, "y": bottom + 10.0, "vx": vx, "vy": vy, "life": life, "max": life, "s": s, "seed": _rng.randf() * 100.0, "ash": ash})


func _draw() -> void:
	_image.fill(Color(0, 0, 0, 0))
	if heat:
		var y1 := _area.position.y + _area.size.y
		var fade := minf(1.0, float(_sparks.size()) / 60.0) if _stopped else 1.0
		var x := floorf(_area.position.x) - 30.0
		while x < ceilf(_area.position.x + _area.size.x) + 30.0:
			var h := (0.7 + 0.3 * _noise(x * 0.02 + _time * 0.6, 7.0)) * fade
			for r in 22:
				var col: Color = DARK[0 if r < 4 else (1 if r < 10 else 2)]
				_dot(x, y1 - 1.0 - float(r), col, 0.6 * h * (1.0 - float(r) / 22.0))
			x += 1.0
	for c in _cinders:
		var k: float = float(c["life"]) / maxf(0.001, float(c["max"]))
		var x2: float = float(c["x"])
		var y2: float = float(c["y"])
		var a := minf(1.0, k * 3.0) * minf(1.0, (1.0 - k) * 8.0)
		if bool(c["ash"]):
			_dot(x2, y2, ASH[0], a)
			_dot(x2 + (1.0 if sin(_time * 3.0 + float(c["seed"])) > 0.0 else 0.0), y2 + 1.0, ASH[1], a)
			continue
		var fl := 0.65 + 0.35 * _noise(_time * 9.0 + float(c["seed"]), 2.0)
		var hot := k * fl
		var core: Color = HOT if hot > 0.55 else (YELLOW if hot > 0.35 else ORANGE)
		var rim: Color = ORANGE if hot > 0.45 else DEEP_ORANGE
		if float(c["s"]) >= 2.0:
			_dot(x2 - 1.0, y2, rim, a)
			_dot(x2 + 1.0, y2, rim, a)
			_dot(x2, y2 - 1.0, rim, a)
			_dot(x2, y2 + 1.0, rim, a)
			_dot(x2, y2, core, a)
		else:
			_dot(x2, y2, core, a)
			_dot(x2, y2 + 1.0, rim, a * 0.6)
	for p in _sparks:
		var k2: float = float(p["life"]) / maxf(0.001, float(p["max"]))
		var c2: Color = (YELLOW if sin(_time * 22.0 + float(p["seed"]) * 3.0) > -0.2 else ORANGE) if k2 > 0.5 else (ORANGE if k2 > 0.2 else RED)
		_put(float(p["x"]), float(p["y"]), c2)
	_texture.update(_image)


func _put(wx: float, wy: float, col: Color) -> void:
	var x := int(floorf(wx - _origin.x))
	var y := int(floorf(wy - _origin.y))
	if x < 0 or y < 0 or x >= _canvas_size.x or y >= _canvas_size.y:
		return
	_image.set_pixel(x, y, col)


func _dot(wx: float, wy: float, col: Color, a: float = 1.0) -> void:
	var px := int(floorf(wx))
	var py := int(floorf(wy))
	if a >= 1.0 or a > (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0:
		_put(float(px), float(py), col)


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
