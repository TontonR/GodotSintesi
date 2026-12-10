class_name SpriteFusionLightning
extends Node2D
## Port of the free (MIT) `lightning` recipes from Sprite Fusion (T-0161):
##   https://www.spritefusion.com/pixel-art-vfx/lightning
## Three of its kinds, drawn in code without textures or scenes:
##   * `arc`: a jagged bolt between two points, re-jagged every 50 ms;
##   * `impact`: a star of seven rays, an opening ring and sparks (0.3 s);
##   * `crackle`: small arcs crawling over a body while it is alive.
## `strike` is not ported: nothing casts it yet.
## The palette is the recipe's white-to-night-blue ramp on purpose: the boss's
## robe is yellow, but its lightning stays white-blue so it never reads as the
## gold of the UI or the parry flash.

enum Mode { ARC, CHAIN, IMPACT, CRACKLE }

## The recipe's `VOLT` ramp, hot to cold.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const DEEP := Color(0.357, 0.424, 1.0)
const NIGHT := Color(0.165, 0.106, 0.471)
## Rays of the impact star and the palette dither, like the other ports.
const RAYS := 7
const IMPACT_LIFE := 0.32
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Seconds between two re-jags of an arc, straight from the recipe.
const REDRAW := 0.05

## Kind of effect this node is playing.
var _mode: Mode = Mode.IMPACT
var _age := 0.0
var _life := IMPACT_LIFE
## Arc end in local coordinates; the node sits on its start.
var _end := Vector2.RIGHT
var _chain := PackedVector2Array()
var _paths: Array[PackedVector2Array] = []
var _rays: Array[Dictionary] = []
var _size := 1.0
var _radius := 14.0
var _redraw_left := 0.0
var _quality := 1.0
var _sparks: CPUParticles2D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Over the enemies and the blood sprays (4), under the HUD.
	z_index = 5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quality = GameSettings.get_instance().particle_scale()
	_rng.randomize()


# ---------------------------------------------------------------------------
# API
# ---------------------------------------------------------------------------

## Jagged bolt from `from` to `to` (world px), alive `seconds` and fading out.
func play_arc(from: Vector2, to: Vector2, seconds: float = 0.28) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.ARC
	global_position = from.round()
	_end = to - from
	_life = maxf(seconds, 0.05)
	_age = 0.0
	_redraw_left = 0.0
	_seed_arc()


## Bolts chaining every point of `points` (world px), redrawn while they live.
## The chain is purely visual: whoever spawns it decides what hurts.
func play_chain(points: PackedVector2Array, seconds: float = 0.45) -> void:
	if not _vfx_enabled() or points.size() < 2:
		queue_free()
		return
	_mode = Mode.CHAIN
	global_position = points[0].round()
	_chain = PackedVector2Array()
	for point in points:
		_chain.append(point - global_position)
	_life = maxf(seconds, 0.05)
	_age = 0.0
	_redraw_left = 0.0
	_seed_chain()


## Star of seven rays, opening ring and sparks on `at` (world px).
func play_impact(at: Vector2, size: float = 1.0) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.IMPACT
	global_position = at.round()
	_size = size
	_life = IMPACT_LIFE
	_age = 0.0
	_build_rays()
	_build_sparks()


## Looping arcs around this node's origin; `radius` is in the node's own pixels.
## Stops with `queue_free()`; the storm wizard owns one for its whole life.
func play_crackle(radius: float = 14.0) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.CRACKLE
	_radius = radius
	_life = INF
	_age = 0.0
	_redraw_left = 0.0
	_seed_crackle()


# ---------------------------------------------------------------------------
# Frame
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_age += delta
	if _mode == Mode.IMPACT:
		queue_redraw()
		if _age >= _life:
			queue_free()
		return
	_redraw_left -= delta
	if _redraw_left <= 0.0:
		_redraw_left = REDRAW
		if _mode == Mode.ARC:
			_seed_arc()
		elif _mode == Mode.CHAIN:
			_seed_chain()
		else:
			_seed_crackle()
	queue_redraw()
	if _age >= _life:
		queue_free()


# ---------------------------------------------------------------------------
# Bolts
# ---------------------------------------------------------------------------

func _seed_arc() -> void:
	_paths.clear()
	_paths.append(_bolt(Vector2.ZERO, _end, 0.3))
	# One fork, like the recipe: it leaves the middle of the main bolt.
	if _end.length() > 18.0 and _rng.randf() < 0.7:
		var from := _end * _rng.randf_range(0.3, 0.55)
		var angle := _end.angle() + _rng.randf_range(-0.9, 0.9)
		var length := _end.length() * _rng.randf_range(0.2, 0.38)
		_paths.append(_bolt(from, from + Vector2(cos(angle), sin(angle)) * length, 0.4))


func _seed_chain() -> void:
	_paths.clear()
	for i in range(_chain.size() - 1):
		_paths.append(_bolt(_chain[i], _chain[i + 1], 0.34))
		if _chain[i].distance_to(_chain[i + 1]) > 40.0 and _rng.randf() < 0.5:
			var from := _chain[i].lerp(_chain[i + 1], _rng.randf_range(0.3, 0.7))
			var angle := (from - _chain[i]).angle() + _rng.randf_range(-0.8, 0.8)
			_paths.append(_bolt(from, from + Vector2(cos(angle), sin(angle)) * 14.0, 0.4))


## Midpoint-displacement bolt: every round halves the offset.
func _bolt(from: Vector2, to: Vector2, jag: float) -> PackedVector2Array:
	var points := PackedVector2Array([from, to])
	var offset := from.distance_to(to) * jag
	for _level in 3:
		var next := PackedVector2Array()
		next.append(points[0])
		for i in range(points.size() - 1):
			var a := points[i]
			var b := points[i + 1]
			var normal := (b - a).orthogonal().normalized()
			var mid := (a + b) * 0.5 + normal * _rng.randf_range(-offset, offset)
			next.append(mid)
			next.append(b)
		points = next
		offset *= 0.52
	return points


func _seed_crackle() -> void:
	_paths.clear()
	for i in 3:
		var angle := _rng.randf_range(0.0, TAU)
		var from := Vector2(cos(angle), sin(angle)) * _radius
		var reach := _rng.randf_range(4.0, 9.0)
		var to := from + Vector2(cos(angle + _rng.randf_range(-0.4, 0.4)), sin(angle + _rng.randf_range(-0.4, 0.4))) * reach
		_paths.append(_bolt(from, to, 0.42))
	# A random spark inside the aura keeps it alive between arcs.
	if _rng.randf() < 0.5:
		var at := Vector2(cos(_rng.randf_range(0.0, TAU)), sin(_rng.randf_range(0.0, TAU))) * _radius * 0.6
		_paths.append(PackedVector2Array([at, at + Vector2(1.0, 0.0)]))


# ---------------------------------------------------------------------------
# Impact
# ---------------------------------------------------------------------------

func _build_rays() -> void:
	_rays.clear()
	var base := _rng.randf_range(0.0, TAU)
	for i in RAYS:
		var angle := base + TAU * float(i) / float(RAYS) + _rng.randf_range(-0.22, 0.22)
		_rays.append({
			"a": angle,
			"len": _rng.randf_range(5.0, 12.0) * _size,
		})


## Sparks of the recipe: 64 shards of light (halved on low quality), thrown
## outwards and pulled down by gravity, in the cold half of the ramp.
func _build_sparks() -> void:
	if _sparks != null:
		return
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_sparks = CPUParticles2D.new()
	_sparks.name = "Sparks"
	_sparks.texture = ImageTexture.create_from_image(image)
	_sparks.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sparks.one_shot = true
	_sparks.emitting = false
	_sparks.amount = maxi(roundi(64.0 * _quality), 8)
	_sparks.lifetime = 0.34
	_sparks.explosiveness = 1.0
	_sparks.direction = Vector2.UP
	_sparks.spread = 180.0
	_sparks.gravity = Vector2(0.0, 620.0)
	_sparks.initial_velocity_min = 90.0 * _size
	_sparks.initial_velocity_max = 320.0 * _size
	_sparks.scale_amount_min = 0.3
	_sparks.scale_amount_max = 0.9
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	ramp.colors = PackedColorArray([CORE, LIGHT, Color(NIGHT, 0.0)])
	_sparks.color_ramp = ramp
	add_child(_sparks)
	_sparks.emitting = true


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	match _mode:
		Mode.IMPACT:
			_draw_impact()
		Mode.CRACKLE:
			_draw_paths(0.75)
		_:
			_draw_paths(1.0)


func _draw_paths(alpha: float) -> void:
	for path in _paths:
		for i in range(path.size() - 1):
			var a := path[i]
			var b := path[i + 1]
			# Halo on one side, deep body and a hot core every other segment.
			_line(a + Vector2(1.0, 0.0), b + Vector2(1.0, 0.0), Color(NIGHT, 0.55 * alpha))
			_line(a, b, Color(DEEP, 0.9 * alpha))
			_line(a, b, Color(CORE if i % 3 == 0 else LIGHT, alpha))


func _draw_impact() -> void:
	var u := clampf(_age / IMPACT_LIFE, 0.0, 1.0)
	var fade := 1.0 - u
	# Rays: dark rim, mid body, white core, and a hot tip on the longer ones.
	for ray in _rays:
		var angle := float(ray["a"])
		var length := float(ray["len"]) * (0.7 + 0.3 * (1.0 - u))
		var unit := Vector2(cos(angle), sin(angle))
		var side := unit.orthogonal()
		_line(unit * 1.5, unit * (length + 1.0), Color(NIGHT, fade))
		_line(unit * 1.5 + side, unit * length + side, Color(DEEP, fade))
		_line(unit * 2.0, unit * length, Color(LIGHT, fade))
		_line(unit * 2.0, unit * length * 0.7, Color(CORE, fade))
		if length > 9.0:
			_px(unit * length, CORE, fade)
	# Core pop plus an opening ring, both dithered like the rest of the ports.
	_disc(2.6 * _size * (1.0 - 0.4 * u), CORE, fade)
	_ring(3.0 + 20.0 * _size * (1.0 - pow(1.0 - u, 3.0)), Color(LIGHT, 0.85 * fade), Color(DEEP, 0.5 * fade))


func _line(from: Vector2, to: Vector2, color: Color) -> void:
	if color.a <= 0.02:
		return
	var x0 := roundi(from.x)
	var y0 := roundi(from.y)
	var x1 := roundi(to.x)
	var y1 := roundi(to.y)
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var error := dx + dy
	for _i in 4096:
		_px(Vector2(float(x0), float(y0)), color)
		if x0 == x1 and y0 == y1:
			return
		var e2 := 2 * error
		if e2 >= dy:
			error += dy
			x0 += sx
		if e2 <= dx:
			error += dx
			y0 += sy


func _disc(radius: float, color: Color, alpha: float = 1.0) -> void:
	if radius <= 0.5:
		_px(Vector2.ZERO, color, alpha)
		return
	var squared := radius * radius
	var y := -radius
	while y <= radius:
		var dy := y + 0.5
		var x := -radius
		while x <= radius:
			var dx := x + 0.5
			if dx * dx + dy * dy <= squared:
				_px(Vector2(floorf(x), floorf(y)), color, alpha)
			x += 1.0
		y += 1.0


## One-pixel ring: the recipe's ring reads as a bubble at world scale, so the
## port keeps it a single pixel and dithered.
func _ring(radius: float, color: Color, rim: Color) -> void:
	var count := maxi(8, ceili(radius * TAU * 1.2))
	for i in count:
		var angle := TAU * float(i) / float(count)
		var at := Vector2(cos(angle) * radius, sin(angle) * radius)
		_px(at, color, 0.9)
		_px(at * 0.94, rim, 0.7)


## One pixel, ordered-dithered by alpha so the palette stays crisp.
func _px(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var px := floori(at.x)
	var py := floori(at.y)
	if alpha < 1.0 and alpha <= (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0:
		return
	draw_rect(Rect2(Vector2(float(px), float(py)), Vector2.ONE), color)


# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------

## Drawing and the screen flash can be turned off in Settings > VFX; the
## damage of every attack keeps working (the telegraphs go with the drawing).
func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("lightning_vfx_enabled"):
		return true
	return bool(fx.call("lightning_vfx_enabled"))
