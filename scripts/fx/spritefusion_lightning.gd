class_name SpriteFusionLightning
extends Node2D
## Port of the free (MIT) `lightning` recipes from Sprite Fusion (T-0161):
##   https://www.spritefusion.com/pixel-art-vfx/lightning
## Four of its kinds, drawn in code without textures or scenes:
##   * `arc`: a jagged bolt between two points, re-jagged every 50 ms;
##   * `impact`: a star of seven rays, an opening ring and sparks (0.3 s);
##   * `crackle`: small arcs crawling over a body while it is alive;
##   * `strike` (T-0184): storm ceiling, leader, triple bolt from the sky,
##     ground sparks, scorch mark and crawling arcs (LightningStrike).
## The palette is the recipe's white-to-night-blue ramp on purpose: the boss's
## robe is yellow, but its lightning stays white-blue so it never reads as the
## gold of the UI or the parry flash.

enum Mode { ARC, CHAIN, IMPACT, CRACKLE, STRIKE }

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
## More tones of the recipe's `VOLT` ramp, for the sky strike.
const SKY := Color(0.369, 0.69, 1.0)
const BOLT := Color(0.278, 0.2, 0.769)
## Storm cloud tones of the strike: body, underside and rim.
const CLOUD_BODY := Color(0.059, 0.047, 0.114)
const CLOUD_UNDER := Color(0.106, 0.086, 0.192)
const CLOUD_RIM := Color(0.161, 0.133, 0.29)
## Heat ramp and soot of the scorch mark left by the strike.
const HEAT_RAMP: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(1.0, 0.953, 0.651),
	Color(1.0, 0.886, 0.42),
	Color(1.0, 0.761, 0.239),
	Color(1.0, 0.541, 0.165),
	Color(0.949, 0.337, 0.114),
	Color(0.788, 0.157, 0.122),
	Color(0.541, 0.122, 0.09),
	Color(0.31, 0.102, 0.075),
	Color(0.165, 0.071, 0.055),
]
const SOOT := Color(0.051, 0.039, 0.071)
const SOOT2 := Color(0.09, 0.071, 0.114)
## Strike geometry: sky height, cloud band, timing and lifetime.
const STRIKE_TOP := -408.0
const STRIKE_LEAD := 0.42
const STRIKE_GAP := 0.4
const STRIKE_LIFE := 2.4
const CLOUD_COUNT := 24
const CLOUD_SPAN_START := -490.0
const CLOUD_STEP := 30.0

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
## Strike state: the node sits on the ground point it hits.
var _strike_hit := 0.62
var _strike_lead := 0.42
var _strike_strokes: Array[Dictionary] = []
var _strike_struck := 0
var _strike_clouds: Array[Dictionary] = []
var _strike_crawls: Array[Dictionary] = []
var _strike_smoke: CPUParticles2D
var _cloud_left := -534.0
var _cloud_right := 260.0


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


## Sky strike on `at` (world px): storm ceiling, leader, three bolts from the
## sky, ground sparks, scorch mark and crawling arcs. The first bolt lands at
## `hit_delay` seconds; the rest follows 0.4 s and 0.74 s later. The node frees
## itself `STRIKE_LIFE` seconds after the first hit.
func play_strike(at: Vector2, hit_delay: float = 0.62, seed: int = 0) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.STRIKE
	global_position = at.round()
	_strike_hit = clampf(hit_delay, 0.1, 2.0)
	_strike_lead = minf(STRIKE_LEAD, _strike_hit - 0.02)
	_life = _strike_hit + STRIKE_LIFE
	_age = 0.0
	_strike_struck = 0
	_strike_crawls.clear()
	if seed != 0:
		_rng.seed = seed
	_build_strike()
	queue_redraw()


# ---------------------------------------------------------------------------
# Frame
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_age += delta
	if _mode == Mode.STRIKE:
		_process_strike()
		return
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
		Mode.STRIKE:
			_draw_strike()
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
# Sky strike
# ---------------------------------------------------------------------------

func _build_strike() -> void:
	_strike_clouds.clear()
	for i in CLOUD_COUNT:
		_strike_clouds.append({
			"x": CLOUD_SPAN_START + float(i) * CLOUD_STEP + _hash(float(i), 1.0) * 16.0,
			"y": STRIKE_TOP + 44.0 + _hash(float(i), 2.0) * 20.0,
			"r": 24.0 + _hash(float(i), 3.0) * 20.0,
		})
	_cloud_left = CLOUD_SPAN_START - 44.0
	_cloud_right = CLOUD_SPAN_START + float(CLOUD_COUNT - 1) * CLOUD_STEP + 16.0 + 44.0
	_strike_strokes.clear()
	var specs := [
		[0.0, 1.0, 36.0, 0.2, 0.75],
		[STRIKE_GAP, 0.85, -28.0, 0.2, 0.6],
		[STRIKE_GAP * 1.85, 0.55, 12.0, 0.24, 0.4],
	]
	for spec in specs:
		_strike_strokes.append({
			"t": _strike_hit + float(spec[0]),
			"k": float(spec[1]),
			"paths": _sky_bolt(Vector2(float(spec[2]), STRIKE_TOP), Vector2.ZERO, float(spec[3]), float(spec[4])),
		})


## Long bolt from the sky: midpoint displacement until segments are ~6 px,
## plus short forks leaving the trunk (recipe's `bolt` with depth 0).
func _sky_bolt(from: Vector2, to: Vector2, jag: float, forks: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var length := from.distance_to(to)
	var points := PackedVector2Array([from, to])
	var offset := length * jag
	var levels := 0
	var target := 2 + int(length / 6.0)
	while points.size() < target and levels < 8:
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
		levels += 1
	out.append(points)
	if forks <= 0.0:
		return out
	var chance_den := maxf(4.0, float(points.size()) / 6.0)
	for i in range(2, points.size() - 3):
		if _rng.randf() < forks / chance_den:
			var a2 := points[i]
			var b2 := points[mini(points.size() - 1, i + 3)]
			var angle := (b2 - a2).angle() + (1.0 if _rng.randf() < 0.5 else -1.0) * _rng.randf_range(0.35, 0.9)
			var branch_len := (length - (float(i) / float(points.size())) * length) * _rng.randf_range(0.25, 0.55)
			var fork_end := a2 + Vector2(cos(angle), sin(angle)) * branch_len
			for path in _sky_bolt(a2, fork_end, jag * 1.1, 0.0):
				out.append(path)
	return out


func _process_strike() -> void:
	while _strike_struck < _strike_strokes.size() and _age >= float(_strike_strokes[_strike_struck]["t"]):
		_strike_land(_strike_struck)
		_strike_struck += 1
	if _strike_struck > 0:
		var since := _age - _strike_hit
		if since >= 0.0 and since < 0.4:
			if _rng.randf() < 0.6 * clampf(1.0 - since / 0.4, 0.0, 1.0):
				var side := 1.0 if _rng.randf() < 0.5 else -1.0
				var from := Vector2(side * _rng.randf_range(1.0, 4.0), -0.5)
				var to := Vector2(side * _rng.randf_range(10.0, 28.0), -_rng.randf_range(0.0, 2.0))
				_strike_crawls.append({"path": _bolt(from, to, 0.35), "t": _age})
		if _strike_smoke != null and _strike_smoke.emitting and since > 1.9:
			_strike_smoke.emitting = false
		for i in range(_strike_crawls.size() - 1, -1, -1):
			if _age - float(_strike_crawls[i]["t"]) > 0.08:
				_strike_crawls.remove_at(i)
	queue_redraw()
	if _age >= _life:
		queue_free()


func _strike_land(index: int) -> void:
	var k := float(_strike_strokes[index]["k"])
	_strike_burst(k)
	if index == 0:
		_strike_smoke_start()
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null:
		if fx.has_method("shake"):
			fx.call("shake", 0.5 * k, 0.12)
		if fx.has_method("damage_flash"):
			fx.call("damage_flash", Color(0.88, 0.93, 1.0), 0.16 * k)


## Ground sparks of one stroke: 60 shards (halved on low quality) thrown up
## and out, pulled down by gravity, in the cold half of the ramp.
func _strike_burst(k: float) -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var burst := CPUParticles2D.new()
	burst.name = "StrikeSparks"
	burst.texture = ImageTexture.create_from_image(image)
	burst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	burst.position = Vector2(0.0, -3.0)
	burst.one_shot = true
	burst.emitting = false
	burst.amount = maxi(roundi(60.0 * k * _quality), 8)
	burst.lifetime = 0.55
	burst.explosiveness = 1.0
	burst.direction = Vector2.UP
	burst.spread = 150.0
	burst.gravity = Vector2(0.0, 620.0)
	burst.initial_velocity_min = 240.0 * k
	burst.initial_velocity_max = 980.0 * k
	burst.scale_amount_min = 0.4
	burst.scale_amount_max = 1.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	ramp.colors = PackedColorArray([CORE, LIGHT, Color(DEEP, 0.0)])
	burst.color_ramp = ramp
	add_child(burst)
	burst.emitting = true


## Slow dark puffs rising from the scorch mark while the smoke clears.
func _strike_smoke_start() -> void:
	if _strike_smoke != null:
		return
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_strike_smoke = CPUParticles2D.new()
	_strike_smoke.name = "StrikeSmoke"
	_strike_smoke.texture = ImageTexture.create_from_image(image)
	_strike_smoke.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_strike_smoke.position = Vector2(0.0, -4.0)
	_strike_smoke.local_coords = false
	_strike_smoke.amount = 10
	_strike_smoke.lifetime = 1.6
	_strike_smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_strike_smoke.emission_sphere_radius = 8.0
	_strike_smoke.direction = Vector2.UP
	_strike_smoke.spread = 40.0
	_strike_smoke.gravity = Vector2(0.0, -18.0)
	_strike_smoke.initial_velocity_min = 18.0
	_strike_smoke.initial_velocity_max = 46.0
	_strike_smoke.scale_amount_min = 1.2
	_strike_smoke.scale_amount_max = 2.4
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	ramp.colors = PackedColorArray([Color(CLOUD_RIM, 0.5), Color(CLOUD_UNDER, 0.45), Color(CLOUD_UNDER, 0.0)])
	_strike_smoke.color_ramp = ramp
	add_child(_strike_smoke)
	_strike_smoke.emitting = true


# ---------------------------------------------------------------------------
# Strike drawing
# ---------------------------------------------------------------------------

func _draw_strike() -> void:
	var t := _age
	var s := _stroke_now()
	var lead := 0.0
	var lead_start := _strike_hit - _strike_lead
	if t > lead_start and t < _strike_hit:
		lead = 0.35 + 0.35 * sin(t * 50.0)
	var lit := maxf(float(s["k"]), lead * 0.5)
	if t < 0.5:
		lit = maxf(lit, maxf(0.0, sin(t * 9.0 + 1.0)) * 0.2 * _smooth(0.0, 0.3, t))
	_draw_storm_clouds(t, lit)
	if _strike_struck > 0:
		var since := t - _strike_hit
		var t0 := pow(clampf(1.0 - since / 2.2, 0.0, 1.0), 1.3)
		if t0 > 0.0:
			_draw_scorch(t0)
	if t > lead_start and t < _strike_hit and _strike_strokes.size() > 0:
		var frac := floorf(((t - lead_start) / _strike_lead) * 9.0) / 9.0
		var reach := STRIKE_TOP + (0.0 - STRIKE_TOP) * pow(frac, 1.3)
		var lead_paths: Array = _strike_strokes[0]["paths"]
		for pi in lead_paths.size():
			var path: PackedVector2Array = lead_paths[pi]
			for i in range(path.size() - 1):
				var a := path[i]
				var b := path[i + 1]
				if b.y > reach:
					break
				_line(a, b, SKY if pi == 0 else BOLT)
	var k := float(s["k"])
	var s_index := int(s["index"])
	if k > 0.0 and s_index >= 0:
		var active: Array = _strike_strokes[s_index]["paths"]
		_draw_strike_bolt(active, k)
		_disc(4.0 * k + 1.5, BOLT, k)
		_disc(4.0 * k + 0.5, SKY, k)
		_disc(2.6 * k, CORE, k)
	elif s_index >= 0:
		var a2 := float(s["a"])
		if a2 > 0.17 and a2 < 0.45:
			var glow_k := 1.0 - (a2 - 0.17) / 0.28
			var after: Array = _strike_strokes[s_index]["paths"]
			var trunk: PackedVector2Array = after[0]
			for p in trunk:
				_px(p, BOLT, glow_k * 0.8)
	for crawl in _strike_crawls:
		var ck := 1.0 - (t - float(crawl["t"])) / 0.1
		if ck <= 0.0:
			continue
		var cpath: PackedVector2Array = crawl["path"]
		for i in range(cpath.size() - 1):
			_line(cpath[i], cpath[i + 1], Color(BOLT, 0.4 * ck))


## Latest stroke whose time has come, with the recipe's flicker curve.
func _stroke_now() -> Dictionary:
	for i in range(_strike_strokes.size() - 1, -1, -1):
		var s: Dictionary = _strike_strokes[i]
		var a := _age - float(s["t"])
		if a < 0.0:
			continue
		var f := 0.0
		if a < 0.03:
			f = 1.0
		elif a < 0.06:
			f = 0.55
		elif a < 0.1:
			f = 0.95
		elif a < 0.14:
			f = 0.4
		elif a < 0.17:
			f = 0.7
		return {"index": i, "a": a, "k": f * float(s["k"])}
	return {"index": -1, "a": 0.0, "k": 0.0}


func _draw_strike_bolt(paths: Array, k: float) -> void:
	for pi in paths.size():
		var path: PackedVector2Array = paths[pi]
		var trunk := pi == 0
		if not trunk and k < 0.5:
			continue
		for i in range(path.size() - 1):
			var a := path[i]
			var b := path[i + 1]
			if trunk and k > 0.45:
				_line(a + Vector2(1.5, 0.0), b + Vector2(1.5, 0.0), Color(BOLT, 0.85 * k))
				_line(a + Vector2(-1.5, 0.0), b + Vector2(-1.5, 0.0), Color(BOLT, 0.85 * k))
			_line(a, b, Color(SKY if trunk else BOLT, k))
			_line(a, b, Color(CORE if (trunk and k > 0.3) else LIGHT, k))


## Storm ceiling above the strike: dark body up to the cloud line, rim and two
## underside lines that light up near the strike column.
func _draw_storm_clouds(t: float, lit: float) -> void:
	if _strike_clouds.is_empty():
		return
	var x0 := int(floorf(_cloud_left))
	var x1 := int(ceilf(_cloud_right))
	var top := STRIKE_TOP - 60.0
	var run := PackedVector2Array()
	var rim_seg := PackedVector2Array()
	var rim_col := PackedColorArray()
	var under_seg := PackedVector2Array()
	var under_col := PackedColorArray()
	var low_seg := PackedVector2Array()
	var low_col := PackedColorArray()
	var had_prev := false
	var prev_x := 0
	var prev_rim_pt := Vector2.ZERO
	var prev_rim_col := CLOUD_RIM
	var prev_under_pt := Vector2.ZERO
	var prev_under_col := Color(CLOUD_UNDER, 0.85)
	var prev_low_pt := Vector2.ZERO
	var prev_low_col := Color(CLOUD_UNDER, 0.45)
	for x in range(x0, x1 + 1):
		var yb := _cloud_bottom(float(x), t)
		if is_nan(yb):
			_flush_cloud_run(run, top)
			run = PackedVector2Array()
			had_prev = false
			continue
		run.append(Vector2(float(x), yb))
		var l := lit * maxf(0.0, 1.0 - absf(float(x)) / 120.0)
		var rc := CLOUD_RIM
		if l > 0.55:
			rc = SKY
		elif l > 0.2:
			rc = BOLT
		var uc := BOLT if l > 0.55 else Color(CLOUD_UNDER, 0.85)
		var lc := Color(CLOUD_UNDER, 0.45)
		var rx := Vector2(float(x), roundf(yb - 1.0))
		var ux := Vector2(float(x), roundf(yb - 2.0))
		var lx := Vector2(float(x), roundf(yb - 3.0))
		if had_prev and x == prev_x + 1:
			rim_seg.append(prev_rim_pt)
			rim_seg.append(rx)
			rim_col.append(prev_rim_col)
			rim_col.append(rc)
			under_seg.append(prev_under_pt)
			under_seg.append(ux)
			under_col.append(prev_under_col)
			under_col.append(uc)
			low_seg.append(prev_low_pt)
			low_seg.append(lx)
			low_col.append(prev_low_col)
			low_col.append(lc)
		prev_x = x
		prev_rim_pt = rx
		prev_rim_col = rc
		prev_under_pt = ux
		prev_under_col = uc
		prev_low_pt = lx
		prev_low_col = lc
		had_prev = true
	_flush_cloud_run(run, top)
	if rim_seg.size() >= 2:
		draw_multiline_colors(rim_seg, rim_col, 1.0)
		draw_multiline_colors(under_seg, under_col, 1.0)
		draw_multiline_colors(low_seg, low_col, 1.0)


func _cloud_bottom(x: float, t: float) -> float:
	var yb := NAN
	for cloud in _strike_clouds:
		var r: float = float(cloud["r"])
		var dx := x + 0.5 - (float(cloud["x"]) + _noise(t * 0.4 + float(cloud["x"]), 9.0) * 2.0)
		if absf(dx) >= r:
			continue
		var y := float(cloud["y"]) + sqrt(r * r - dx * dx)
		if is_nan(yb) or y > yb:
			yb = y
	return yb


func _flush_cloud_run(run: PackedVector2Array, top: float) -> void:
	if run.size() < 2:
		return
	var poly := PackedVector2Array()
	poly.append(Vector2(run[0].x, top))
	poly.append(Vector2(run[run.size() - 1].x, top))
	for i in range(run.size() - 1, -1, -1):
		poly.append(run[i])
	draw_colored_polygon(poly, CLOUD_BODY)


## Burnt oval on the ground: warm pixels that cool into soot while it fades.
func _draw_scorch(t0: float) -> void:
	var rx := 20.0
	var ry := 4.5
	for y in range(0, int(ceilf(ry)) + 1):
		var dy := (float(y) + 0.5) / ry
		for x in range(-20, 21):
			var dx := (float(x) + 0.5) / rx
			var d := sqrt(dx * dx + dy * dy)
			if d > 1.0:
				continue
			var k := _hash(float(x * 31 + y * 7), 0.0)
			var heat := t0 * (1.25 - d) - k * 0.35
			if heat > 0.06:
				var idx := clampi(int(floorf((1.0 - minf(1.0, heat)) * float(HEAT_RAMP.size() - 1))), 0, HEAT_RAMP.size() - 1)
				_px(Vector2(float(x), float(y)), HEAT_RAMP[idx], 1.0)
			elif d < 0.95 - k * 0.3 or _bayer(x, y) < 1.0 - d:
				_px(Vector2(float(x), float(y)), SOOT if d < 0.5 else SOOT2, 1.0)


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0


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


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)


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
