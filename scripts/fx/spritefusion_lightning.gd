class_name SpriteFusionLightning
extends Node2D
## Port of the free (MIT) `lightning` recipes from Sprite Fusion (T-0161):
##   https://www.spritefusion.com/pixel-art-vfx/lightning
## Five kinds, drawn in code without textures or scenes:
##   * `arc`: a jagged bolt between two points, re-jagged every 33 ms;
##   * `chain`: ground hops between spots with end discs, sparks, crawls and
##     small scorch marks;
##   * `impact`: star of seven bolts (two-frame pop), shards, ring, lingering
##     dots, crawling arcs, plasma and smoke (1.6 s);
##   * `crackle`: short arcs crawling around a body while it is alive;
##   * `strike` (T-0184): storm ceiling, leader, triple bolt from the sky,
##     impact at the ground, ground sparks, scorch mark and crawling arcs;
##   * `sky` (T-0186): the persistent storm ceiling that spans the whole arena
##     (one node owned by the storm wizard), with `warn_sky()` / `flash_sky()`
##     so the whole cloud lights up before a sky strike.
## The palette is the recipe's white-to-night-blue VOLT ramp on purpose: the
## boss's robe is yellow, but its lightning stays white-blue so it never reads
## as the gold of the UI or the parry flash.

enum Mode { ARC, CHAIN, IMPACT, CRACKLE, STRIKE, CLOUD }
enum PartKind { PLASMA, SPARK, SMOKE, DUST }

## The recipe's `VOLT` ramp, hot to cold.
const CORE := Color(1.0, 1.0, 1.0)
const ICE := Color(0.914, 0.973, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const SKY := Color(0.369, 0.69, 1.0)
const DEEP := Color(0.357, 0.424, 1.0)
const BOLT := Color(0.278, 0.2, 0.769)
const NIGHT := Color(0.165, 0.106, 0.471)
## The recipe's `PLASMA` ramp for the sparks of the bolts.
const PLASMA_MID := Color(0.498, 0.953, 1.0)
const PLASMA_DEEP := Color(0.102, 0.722, 0.902)
## Storm cloud tones of the strike: back bank, body, underside and rim.
## `CLOUD_DEEP` is the near-black mass behind the persistent ceiling (T-0198):
## much darker than every puff tone so the clouds read against it.
const CLOUD_DEEP := Color(0.008, 0.006, 0.02)
const CLOUD_BACK := Color(0.043, 0.035, 0.086)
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
## Shared constants: dither, gravity, redraw rate and impact timing.
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const GRAVITY := 1900.0
const REDRAW := 1.0 / 30.0
## Crackle arcs are regenerated 15 times a second, so drawing them at 15 fps
## saves half the draw cost when many charges are active (T-0218).
const CRACKLE_REDRAW := 1.0 / 15.0
## Idle persistent cloud redraw cadence: its drift and breathing are slow, so
## it is only rebuilt 10 times a second unless a warning or flash is active.
const CLOUD_IDLE_REDRAW := 0.1
const IMPACT_LIFE := 1.6
const IMPACT_STAR_END := 0.3
const RAYS := 7
## Strike geometry in world px (the recipe's buffer pixels): sky height, cloud
## band, timing and lifetime.
const STRIKE_TOP := -204.0
const STRIKE_LEAD := 0.42
const STRIKE_GAP := 0.4
const STRIKE_LIFE := 2.8
## Cloud half-width: wide enough to cover the whole viewport around the strike
## point (visible range is about -334..+500 px from it), so no edge is cut on
## screen. Puffs outside the camera are culled each frame.
const CLOUD_HALF := 620.0

## Kind of effect this node is playing.
var _mode: Mode = Mode.IMPACT
var _age := 0.0
var _life := IMPACT_LIFE
var _stop_at := 0.0
## Arc end in local coordinates; the node sits on its start.
var _end := Vector2.RIGHT
var _chain := PackedVector2Array()
var _chain_grounded := false
var _links: Array[Dictionary] = []
var _paths: Array[Dictionary] = []
var _star: Array = []
var _star_frame := -1
var _arcs: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
var _parts: Array[Dictionary] = []
var _size := 1.0
var _radius := 14.0
var _redraw_left := 0.0
## Draw throttle: canvas commands are rebuilt at REDRAW (or slower for the idle
## cloud) instead of once per rendered frame.
var _redraw_wait := 0.0
var _quality := 1.0
var _rng := RandomNumberGenerator.new()
## Impact: local floor y for bouncing sparks (INF = none).
var _impact_ground := INF
## Crackle timers.
var _crackle_timer := 0.0
var _crackle_shock := 0.0
var _crackle_next_shock := 0.12
## Strike state: the node sits on the ground point it hits.
var _strike_hit := 0.62
var _strike_lead := 0.42
var _strike_bolts := 3
var _strike_strokes: Array[Dictionary] = []
var _strike_struck := 0
var _strike_clouds: Array[Dictionary] = []
var _cloud_arcs: Array[Dictionary] = []
var _cloud_arc_timer := 0.0
var _smoke_timer := 0.0
## Persistent sky cloud (T-0186): half width, warning timer, strike flash,
## focus X of the warning and the lighting falloff used while drawing puffs.
var _cloud_half := CLOUD_HALF
var _cloud_warn := 0.0
var _cloud_flash := 0.0
var _cloud_focus := 0.0
var _light_cx := 0.0
var _light_reach := 120.0
var _light_base := 0.0


func _ready() -> void:
	add_to_group("lightning_fx")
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
	_stop_at = _life * 0.55
	_age = 0.0
	_redraw_left = 0.0
	_arcs.clear()
	_parts.clear()
	_paths = _bolt(Vector2.ZERO, _end, 0.3, 0.35, 1.0, 0)


## Bolts chaining every point of `points` (world px), redrawn while they live.
## The chain is purely visual: whoever spawns it decides what hurts. Floor
## points (same height) get hopping arcs, end discs, sparks and scorch marks.
func play_chain(points: PackedVector2Array, seconds: float = 0.45) -> void:
	if not _vfx_enabled() or points.size() < 2:
		queue_free()
		return
	_mode = Mode.CHAIN
	global_position = points[0].round()
	_chain = PackedVector2Array()
	var min_y := INF
	var max_y := -INF
	for point in points:
		var local := point - global_position
		_chain.append(local)
		min_y = minf(min_y, local.y)
		max_y = maxf(max_y, local.y)
	_chain_grounded = (max_y - min_y) < 8.0
	_life = maxf(seconds, 0.05)
	_stop_at = _life
	_age = 0.0
	_redraw_left = 0.0
	_links.clear()
	_arcs.clear()
	_marks.clear()
	_parts.clear()
	for i in range(_chain.size() - 1):
		_links.append({"on": float(i) * 0.05, "hit": false, "paths": []})


## Star of seven bolts, opening ring, shards, lingering dots, crawling arcs,
## plasma and smoke on `at` (world px). `ground_y` is the local floor line for
## bouncing sparks (INF = none).
func play_impact(at: Vector2, size: float = 1.0, ground_y: float = INF) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.IMPACT
	global_position = at.round()
	_size = size
	_impact_ground = ground_y
	_life = IMPACT_LIFE
	_age = 0.0
	_star.clear()
	_star_frame = -1
	_arcs.clear()
	_parts.clear()
	_seed_impact()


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
	_arcs.clear()
	_parts.clear()
	_crackle_timer = 0.0
	_crackle_shock = 0.0
	_crackle_next_shock = 0.12


## Sky strike on `at` (world px): storm ceiling, leader, three bolts from the
## sky, an impact at the ground, ground sparks, scorch mark and crawling arcs.
## The first bolt lands at `hit_delay` seconds; the rest follows 0.4 s and
## 0.74 s later. The node frees itself `STRIKE_LIFE` seconds after the first hit.
## `strokes` limits the recipe's three bolts (1 = a single bolt with its own
## impact); `with_clouds = false` skips the local cloud layer when a persistent
## sky ceiling already covers the arena.
func play_strike(at: Vector2, hit_delay: float = 0.62, seed: int = 0, strokes: int = 3, with_clouds: bool = true) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.STRIKE
	global_position = at.round()
	_strike_hit = clampf(hit_delay, 0.1, 2.0)
	_strike_lead = minf(STRIKE_LEAD, _strike_hit - 0.02)
	_life = _strike_hit + STRIKE_LIFE
	_strike_bolts = clampi(strokes, 1, 3)
	_age = 0.0
	_strike_struck = 0
	_arcs.clear()
	_parts.clear()
	_cloud_arcs.clear()
	_cloud_arc_timer = 0.0
	_smoke_timer = 0.0
	_strike_clouds.clear()
	if with_clouds:
		_build_clouds()
	if seed != 0:
		_rng.seed = seed
	_build_strike()
	queue_redraw()


## Persistent storm ceiling from `half_width` px either side of this node.
## Place the node at (hall centre, ground floor Y): puffs sit around STRIKE_TOP
## above the floor and a solid dark backing fills everything above the cloud,
## so no sky shows through gaps or above it (T-0194). It never frees itself;
## the wizard frees it on death. Only puffs inside the camera are drawn, so a
## cloud wider than the view stays cheap.
func play_storm_sky(half_width: float = CLOUD_HALF) -> void:
	if not _vfx_enabled():
		queue_free()
		return
	_mode = Mode.CLOUD
	_life = INF
	_age = 0.0
	_redraw_wait = 0.0
	_cloud_warn = 0.0
	_cloud_flash = 0.0
	_cloud_focus = 0.0
	_cloud_arcs.clear()
	_cloud_arc_timer = 0.0
	_strike_clouds.clear()
	_build_clouds(half_width)
	queue_redraw()


## Lights the whole storm ceiling for `seconds`, brightest around `world_x`.
func warn_sky(world_x: float, seconds: float = 0.3) -> void:
	if _mode != Mode.CLOUD:
		return
	_cloud_warn = maxf(_cloud_warn, seconds)
	_cloud_focus = world_x - global_position.x
	_redraw_wait = 0.0


## Flash of the cloud when the bolt lands, around `world_x`.
func flash_sky(world_x: float) -> void:
	if _mode != Mode.CLOUD:
		return
	_cloud_focus = world_x - global_position.x
	_cloud_flash = 1.0
	_redraw_wait = 0.0


# ---------------------------------------------------------------------------
# Frame
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_age += delta
	_step_particles(delta)
	match _mode:
		Mode.STRIKE:
			_process_strike(delta)
		Mode.IMPACT:
			_process_impact()
		Mode.CRACKLE:
			_process_crackle(delta)
		Mode.ARC, Mode.CHAIN:
			_process_arc(delta)
		Mode.CLOUD:
			_process_cloud(delta)
	_redraw_wait -= delta
	if _redraw_wait <= 0.0:
		var step := REDRAW
		if _mode == Mode.CRACKLE:
			step = CRACKLE_REDRAW
		elif _mode == Mode.CLOUD and _cloud_warn <= 0.0 and _cloud_flash <= 0.0 and _cloud_arcs.is_empty():
			step = CLOUD_IDLE_REDRAW
		_redraw_wait = step
		queue_redraw()


func _process_cloud(delta: float) -> void:
	_cloud_warn = maxf(_cloud_warn - delta, 0.0)
	_cloud_flash = maxf(_cloud_flash - delta * 2.6, 0.0)
	_update_cloud_arcs(delta)


func _process_impact() -> void:
	if _age < IMPACT_STAR_END:
		var frame := int(floor(_age * 30.0))
		if frame != _star_frame:
			_star_frame = frame
			var len_k := 0.0
			if _age < 0.07:
				len_k = _out_back(_age / 0.07, 2.2)
			else:
				len_k = 1.0 - (_age - 0.07) / 0.3
			_build_star(maxf(0.15, len_k))
	if _age > 0.04 and _age < 0.9:
		if _rng.randf() < 0.5 * clampf(1.0 - _age / 0.9, 0.0, 1.0):
			_spawn_impact_arc()
	_prune_arcs()
	if _age >= _life and _parts.is_empty():
		queue_free()


func _process_arc(delta: float) -> void:
	if _mode == Mode.CHAIN:
		for i in range(_links.size()):
			var link: Dictionary = _links[i]
			if not bool(link["hit"]) and _age >= float(link["on"]):
				link["hit"] = true
				_link_sparks(i)
				_redraw_left = 0.0
	_redraw_left -= delta
	if _redraw_left <= 0.0:
		_redraw_left = REDRAW
		if _mode == Mode.ARC:
			_paths = _bolt(Vector2.ZERO, _end, 0.3, 0.35, 1.0, 0)
		else:
			_seed_chain()
	var k := _arc_level()
	if k > 0.3:
		if _mode == Mode.ARC:
			if _rng.randf() < 0.35:
				_spawn_crawl(Vector2.ZERO)
		else:
			for point in _chain:
				if _rng.randf() < 0.3:
					_spawn_crawl(point)
		if _rng.randf() < 0.5:
			_spawn_arc_plasma()
	_prune_arcs()
	if _mode == Mode.ARC:
		if _age >= _life:
			queue_free()
	elif _age >= _life + 0.65:
		queue_free()


func _process_crackle(delta: float) -> void:
	_crackle_shock = maxf(0.0, _crackle_shock - delta)
	_crackle_timer -= delta
	if _crackle_timer <= 0.0:
		_crackle_timer = 1.0 / 15.0
		var count := 2 + _rng.randi_range(0, 1)
		for n in count:
			_spawn_crackle_arc()
	_crackle_next_shock -= delta
	if _crackle_next_shock <= 0.0:
		_crackle_next_shock = _rng.randf_range(0.5, 0.8)
		_crackle_shock = 0.05
		for i in 6:
			var a := _rng.randf_range(0.0, TAU)
			var sp := _rng.randf_range(150.0, 400.0)
			var edge_a := _rng.randf_range(0.0, TAU)
			var at := Vector2(cos(edge_a), sin(edge_a)) * _radius
			_spawn_part(PartKind.PLASMA, at, Vector2(cos(a), sin(a)) * sp - Vector2(0.0, 60.0), _rng.randf_range(0.1, 0.3), Color.WHITE, 1.0, INF)
	_prune_arcs()


func _process_strike(delta: float) -> void:
	while _strike_struck < _strike_strokes.size() and _age >= float(_strike_strokes[_strike_struck]["t"]):
		_strike_land(_strike_struck)
		_strike_struck += 1
	if _strike_struck > 0:
		var since := _age - _strike_hit
		if since >= 0.0 and since < 0.4:
			if _rng.randf() < 0.6 * clampf(1.0 - since / 0.4, 0.0, 1.0):
				var side := 1.0 if _rng.randf() < 0.5 else -1.0
				var from_p := Vector2(side * _rng.randf_range(1.0, 4.0), -0.5)
				var to_p := Vector2(side * _rng.randf_range(10.0, 28.0), -_rng.randf_range(0.0, 2.0))
				_add_arc(_bolt(from_p, to_p, 0.35, 0.2, 0.6, 0), 0.1, 0.4)
		if since > 0.1 and since < 2.2:
			_smoke_timer -= delta
			if _smoke_timer <= 0.0:
				_smoke_timer = 0.16
				_smoke_puff()
	_update_cloud_arcs(delta)
	_prune_arcs()
	if _age >= _life:
		queue_free()


# ---------------------------------------------------------------------------
# Bolts
# ---------------------------------------------------------------------------

## Midpoint-displacement bolt with recursive forks (recipe's `bolt`): every
## round halves the offset and the path grows until segments are ~6 px.
func _bolt(from: Vector2, to: Vector2, jag: float = 0.32, forks: float = 0.35, width: float = 1.0, depth: int = 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var length := from.distance_to(to)
	var points := PackedVector2Array([from, to])
	var offset := length * jag
	var target := 2 + int(length / 6.0)
	var levels := 0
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
	out.append({"pts": points, "w": width})
	if depth < 2 and length > 12.0:
		var denom := maxf(4.0, float(points.size()) / 6.0)
		for i in range(2, points.size() - 3):
			if _rng.randf() < forks / float(1 + depth) / denom:
				var a2 := points[i]
				var b2 := points[mini(points.size() - 1, i + 3)]
				var angle := (b2 - a2).angle() + (1.0 if _rng.randf() < 0.5 else -1.0) * _rng.randf_range(0.35, 0.9)
				var branch_len := (length - (float(i) / float(points.size())) * length) * _rng.randf_range(0.25, 0.55)
				var fork_end := a2 + Vector2(cos(angle), sin(angle)) * branch_len
				for sub in _bolt(a2, fork_end, jag * 1.1, forks, width * 0.55, depth + 1):
					out.append(sub)
	return out


## Ground hop between two floor points: two bolts joined at a raised midpoint.
func _hop(from: Vector2, to: Vector2) -> Array[Dictionary]:
	var dist := from.distance_to(to)
	var mid := Vector2(
		(from.x + to.x) * 0.5 + _rng.randf_range(-4.0, 4.0),
		minf(from.y, to.y) - dist * _rng.randf_range(0.16, 0.28)
	)
	var a := _bolt(from, mid, 0.2, 0.4, 1.0, 0)
	var b := _bolt(mid, to, 0.2, 0.4, 1.0, 0)
	var out: Array[Dictionary] = []
	var joined := PackedVector2Array()
	var a_pts: PackedVector2Array = a[0]["pts"]
	for p in a_pts:
		joined.append(p)
	var b_pts: PackedVector2Array = b[0]["pts"]
	for i in range(1, b_pts.size()):
		joined.append(b_pts[i])
	out.append({"pts": joined, "w": 1.0})
	for i in range(1, a.size()):
		out.append(a[i])
	for i in range(1, b.size()):
		out.append(b[i])
	return out


func _seed_chain() -> void:
	for i in range(_links.size()):
		var link: Dictionary = _links[i]
		if not bool(link["hit"]):
			continue
		if _chain_grounded:
			link["paths"] = _hop(_chain[i], _chain[i + 1])
		else:
			link["paths"] = _bolt(_chain[i], _chain[i + 1], 0.22, 0.45, 1.0, 0)


func _arc_level() -> float:
	var flick := 0.8 + 0.2 * sin(_age * 61.0) * sin(_age * 23.0)
	if _age < 0.12:
		flick = 0.6 if int(floor(_age * 60.0)) % 3 == 1 else 1.0
	if _age < _stop_at:
		return flick
	return flick * clampf(1.0 - (_age - _stop_at) / 0.18, 0.0, 1.0)


func _link_sparks(i: int) -> void:
	var target := _chain[i + 1]
	var grounded := _chain_grounded
	for j in 14:
		var a := (-PI * 0.5 if grounded else 0.0) + _rng.randf_range(-1.4, 1.4)
		if not grounded:
			a += _rng.randf_range(0.0, TAU)
		var sp := _rng.randf_range(200.0, 620.0)
		_spawn_part(PartKind.PLASMA, target + Vector2(0.0, -2.0), Vector2(cos(a), sin(a)) * sp, _rng.randf_range(0.15, 0.45), Color.WHITE, 1.0, target.y if grounded else INF)
	if grounded:
		for j in 4:
			var sign_x := 1.0 if _rng.randf() < 0.5 else -1.0
			_spawn_part(PartKind.DUST, target + Vector2(_rng.randf_range(-3.0, 3.0), -1.0), Vector2(sign_x * _rng.randf_range(20.0, 110.0) * 0.9, -_rng.randf_range(5.0, 45.0)), _rng.randf_range(0.3, 0.65), Color(0.478, 0.431, 0.557), _rng.randf_range(1.3, 2.8), INF)
		_marks.append({"at": target, "t": _age})


func _spawn_crawl(at: Vector2) -> void:
	var a := _rng.randf_range(0.0, TAU)
	var d := _rng.randf_range(4.0, 14.0)
	var to_p := at + Vector2(cos(a) * d, sin(a) * d * 0.3)
	_add_arc(_bolt(at, to_p, 0.4, 0.2, 0.6, 0), 0.1, 0.35)


func _spawn_arc_plasma() -> void:
	if _mode == Mode.ARC:
		var at := _end * _rng.randf()
		_spawn_part(PartKind.PLASMA, at, Vector2(_rng.randf_range(-120.0, 120.0), _rng.randf_range(-160.0, 40.0)), _rng.randf_range(0.1, 0.25), Color.WHITE, 1.0, INF)
		return
	if _links.is_empty():
		return
	var i := _rng.randi_range(0, _links.size() - 1)
	if not bool(_links[i]["hit"]):
		return
	var at2 := _chain[i].lerp(_chain[i + 1], _rng.randf())
	_spawn_part(PartKind.PLASMA, at2, Vector2(_rng.randf_range(-120.0, 120.0), _rng.randf_range(-160.0, 40.0)), _rng.randf_range(0.1, 0.25), Color.WHITE, 1.0, INF)


func _spawn_crackle_arc() -> void:
	var a0 := _rng.randf_range(0.0, TAU)
	var d := _radius * sqrt(_rng.randf())
	var from_p := Vector2(cos(a0), sin(a0)) * d
	var ang := a0 + _rng.randf_range(-1.2, 1.2)
	var length := _rng.randf_range(6.0, 15.0)
	var to_p := from_p + Vector2(cos(ang), sin(ang)) * length
	_add_arc(_bolt(from_p, to_p, 0.42, 0.35, 1.0, 0), _rng.randf_range(0.05, 0.09), 0.45)
	if _rng.randf() < 0.4:
		_spawn_part(PartKind.PLASMA, to_p, Vector2(_rng.randf_range(-140.0, 140.0), _rng.randf_range(-200.0, 20.0)), _rng.randf_range(0.1, 0.25), Color.WHITE, 1.0, INF)


func _add_arc(paths: Array[Dictionary], life: float, glow: float) -> void:
	_arcs.append({"paths": paths, "t": _age, "life": life, "glow": glow})


func _prune_arcs() -> void:
	for i in range(_arcs.size() - 1, -1, -1):
		if _age - float(_arcs[i]["t"]) > float(_arcs[i]["life"]):
			_arcs.remove_at(i)


# ---------------------------------------------------------------------------
# Impact
# ---------------------------------------------------------------------------

func _seed_impact() -> void:
	var count := maxi(roundi(64.0 * _quality), 8)
	for i in count:
		var a := _rng.randf_range(0.0, TAU)
		var sp := _rng.randf_range(240.0, 900.0) * sqrt(_size)
		_spawn_part(PartKind.PLASMA, Vector2.ZERO, Vector2(cos(a), sin(a)) * sp - Vector2(0.0, 100.0), _rng.randf_range(0.2, 0.75), Color.WHITE, 1.0, _impact_ground)
	for i in 5:
		_spawn_part(
			PartKind.SMOKE,
			Vector2(_rng.randf_range(-14.0, 14.0) * _size, _rng.randf_range(-10.0, 10.0) * _size),
			Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-30.0, -12.0)),
			_rng.randf_range(1.2, 2.0),
			Color(0.357, 0.333, 0.4).lerp(DEEP, 0.35),
			_rng.randf_range(3.0, 5.0) * _size,
			INF,
			_rng.randf_range(0.08, 0.25)
		)


func _build_star(len_k: float) -> void:
	_star.clear()
	for i in RAYS:
		var a := (float(i) / float(RAYS)) * TAU + _hash(float(i), 3.0) * 0.6 + _rng.randf_range(-0.12, 0.12)
		var length := (18.0 + 18.0 * _hash(float(i), 5.0)) * len_k * _size
		_star.append(_bolt(Vector2.ZERO, Vector2(cos(a), sin(a)) * length, 0.28, 0.5, 1.0, 0))


func _spawn_impact_arc() -> void:
	var a := _rng.randf_range(0.0, TAU)
	var d := _rng.randf_range(6.0, 26.0) * _size
	var a2 := a + _rng.randf_range(-1.4, 1.4)
	var l := _rng.randf_range(6.0, 14.0) * _size
	var from_p := Vector2(cos(a), sin(a)) * d
	var to_p := from_p + Vector2(cos(a2), sin(a2)) * l
	_add_arc(_bolt(from_p, to_p, 0.4, 0.2, 0.6, 0), 0.07, 0.35)
	if _rng.randf() < 0.4:
		_spawn_part(PartKind.PLASMA, from_p, Vector2(_rng.randf_range(-200.0, 200.0), _rng.randf_range(-260.0, 40.0)), _rng.randf_range(0.12, 0.3), Color.WHITE, 1.0, INF)


# ---------------------------------------------------------------------------
# Particles
# ---------------------------------------------------------------------------

func _spawn_part(kind: int, pos: Vector2, vel: Vector2, life: float, color: Color = Color.WHITE, size: float = 1.0, ground: float = INF, delay: float = 0.0) -> void:
	_parts.append({
		"k": kind,
		"pos": pos,
		"vel": vel,
		"life": life,
		"max": life,
		"col": color,
		"size": size,
		"ground": ground,
		"delay": delay,
		"seed": _rng.randf() * 100.0,
	})


func _step_particles(delta: float) -> void:
	for i in range(_parts.size() - 1, -1, -1):
		var p: Dictionary = _parts[i]
		if float(p["delay"]) > 0.0:
			p["delay"] = float(p["delay"]) - delta
			continue
		var life := float(p["life"]) - delta
		if life <= 0.0:
			_parts.remove_at(i)
			continue
		p["life"] = life
		var pos: Vector2 = p["pos"]
		var vel: Vector2 = p["vel"]
		match int(p["k"]):
			PartKind.PLASMA, PartKind.SPARK:
				vel.y += GRAVITY * 0.45 * delta
				vel -= vel * 2.2 * delta
				var ny := pos.y + vel.y * delta
				pos.x += vel.x * delta
				var g := float(p["ground"])
				if vel.y > 0.0 and pos.y <= g and ny >= g:
					vel.y = -vel.y * 0.45
					vel.x *= 0.7
					pos.y = g - 0.5
				else:
					pos.y = ny
			PartKind.SMOKE:
				vel.y -= 32.0 * delta
				vel.x += sin(_age * 1.3 + float(p["seed"])) * 16.0 * delta
				vel.x -= vel.x * 1.6 * delta
				vel.y -= vel.y * 1.2 * delta
				pos += vel * delta
			PartKind.DUST:
				vel.x -= vel.x * 4.0 * delta
				vel.y -= vel.y * 4.0 * delta + 10.0 * delta
				pos += vel * delta
		p["pos"] = pos
		p["vel"] = vel


func _draw_particles(back: bool) -> void:
	for p in _parts:
		if float(p["delay"]) > 0.0:
			continue
		var kind := int(p["k"])
		var is_back := kind == PartKind.SMOKE or kind == PartKind.DUST
		if is_back != back:
			continue
		var k := float(p["life"]) / float(p["max"])
		var at: Vector2 = p["pos"]
		match kind:
			PartKind.SMOKE:
				var age := 1.0 - k
				var r := float(p["size"]) * (0.65 + minf(1.0, age * 2.5) * 0.45 + age * 0.4)
				var a := minf(1.0, age * 12.0) * minf(1.0, k * 2.4) * 0.58
				var c: Color = p["col"]
				if a > 0.02:
					_soft_disc(at, r, c, a * 0.45)
					_soft_disc(at + Vector2(r * 0.05, r * 0.06), r * 0.74, c, a * 0.62)
					if age < 0.5:
						_soft_disc(at - Vector2(r * 0.22, r * 0.3), r * 0.5, c.lerp(CORE, 0.12), a * 0.4 * (1.0 - age * 2.0))
			PartKind.DUST:
				_soft_disc(at, float(p["size"]) * (0.6 + (1.0 - k) * 0.9), p["col"], pow(k, 1.3) * 0.7)
			PartKind.PLASMA, PartKind.SPARK:
				var hot: Color
				if kind == PartKind.PLASMA:
					hot = CORE if k > 0.5 else (PLASMA_MID if k > 0.25 else PLASMA_DEEP)
				else:
					hot = CORE if k > 0.6 else (ICE if k > 0.3 else SKY)
				var vel: Vector2 = p["vel"]
				var sp := vel.length()
				if sp < 0.001:
					continue
				var unit := vel / sp
				var length_px := minf(9.0, 1.0 + sp * 0.011)
				# Solid width-1 lines: same pixels as `_line`, one command each.
				draw_line(at - unit * length_px, at - unit * length_px * 0.4, SKY if k <= 0.5 else hot, 1.0, false)
				draw_line(at - unit * length_px * 0.45, at, hot, 1.0, false)
				_soft_disc(at, 2.0, hot, 0.25 * k)


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _draw() -> void:
	match _mode:
		Mode.IMPACT:
			_draw_impact()
		Mode.CRACKLE:
			_draw_crackle()
		Mode.STRIKE:
			_draw_strike()
		Mode.CLOUD:
			_draw_storm_cloud()
		Mode.ARC, Mode.CHAIN:
			_draw_arc_chain()


## Three passes per bolt like the recipe's `stroke`: dark night-blue halo,
## sky body and a white core on the trunk, plus a soft glow every few points.
func _stroke_bolt(paths: Array, k: float, scale: float = 1.0, glow_k: float = 0.5) -> void:
	if k <= 0.0:
		return
	for pass_i in 3:
		for entry in paths:
			var pts: PackedVector2Array = entry["pts"]
			var w: float = float(entry["w"])
			var trunk := w >= 1.0
			if not trunk and (k < 0.5 or (pass_i == 2 and w < 0.5)):
				continue
			if pass_i == 0:
				var r := (2.1 if k > 0.6 else 1.6) if trunk else 1.1
				_thick_path(pts, BOLT, r * 2.0 * scale, k)
			elif pass_i == 1:
				var r1 := (1.3 if k > 0.6 else 0.8) if trunk else 0.5
				_thick_path(pts, SKY if trunk else DEEP, maxf(1.0, r1 * 2.0 * scale), k)
			elif trunk and k > 0.3:
				for i in range(pts.size() - 1):
					_line(pts[i], pts[i + 1], Color(CORE, clampf(k * 1.3, 0.0, 1.0)))
			if glow_k > 0.0 and pass_i == 0:
				for i in range(0, pts.size(), 6):
					_glow_circles(pts[i], (14.0 if trunk else 7.0) * scale, DEEP, glow_k * k * w * 0.35)


func _thick_path(pts: PackedVector2Array, color: Color, width: float, alpha: float) -> void:
	if alpha <= 0.02 or pts.size() < 2:
		return
	var c := Color(color, clampf(alpha, 0.0, 1.0))
	for i in range(pts.size() - 1):
		draw_line(pts[i], pts[i + 1], c, width, false)
	if width > 1.5:
		var r := width * 0.5
		for p in pts:
			draw_circle(p, r, c, true, -1.0, false)


func _draw_arc_chain() -> void:
	var k := _arc_level()
	var t := _age
	if _mode == Mode.CHAIN and _chain_grounded:
		for mark in _marks:
			var mk := pow(clampf(1.0 - (t - float(mark["t"])) / 1.6, 0.0, 1.0), 1.3)
			if mk > 0.0:
				_draw_scorch_at(mark["at"], 6.0, mk)
	_draw_particles(true)
	if k > 0.0:
		if _mode == Mode.ARC:
			_stroke_bolt(_paths, k, 1.0, 0.7)
			_arc_end_disc(Vector2.ZERO, k, 0)
			_arc_end_disc(_end, k, 1)
		else:
			for link in _links:
				if bool(link["hit"]):
					_stroke_bolt(link["paths"], k, 1.0, 0.9)
			for i in range(_chain.size()):
				_arc_end_disc(_chain[i], k, i)
	for arc in _arcs:
		var ak := maxf(0.0, 1.0 - (t - float(arc["t"])) / float(arc["life"]))
		if ak > 0.0:
			_stroke_bolt(arc["paths"], ak, 1.0, float(arc["glow"]))
	var after := t - _stop_at
	if k <= 0.0 and after > 0.18 and after < 0.45:
		var g := 1.0 - (after - 0.18) / 0.27
		if _mode == Mode.ARC:
			_draw_path_dots(_paths, g * 0.7)
		else:
			for link in _links:
				if bool(link["hit"]):
					_draw_path_dots(link["paths"], g * 0.7)
	_draw_particles(false)


func _arc_end_disc(at: Vector2, k: float, index: int) -> void:
	if index == 0:
		var hr := (2.0 + sin(_age * 53.0) * 0.5) * k
		_disc_at(at, hr + 1.0, SKY, k)
		_disc_at(at, hr, CORE, k)
		_glow_circles(at, 16.0, DEEP, 0.6 * k)
		return
	var r := (2.2 + sin(_age * 47.0 + float(index)) * 0.6) * k
	_disc_at(at, r + 1.4, BOLT, k)
	_disc_at(at, r + 0.6, LIGHT, k)
	_disc_at(at, r * 0.6, CORE, k)
	_glow_circles(at, 20.0, DEEP, 0.5 * k)


func _draw_path_dots(paths: Array, alpha: float) -> void:
	for entry in paths:
		if float(entry["w"]) < 1.0:
			continue
		var pts: PackedVector2Array = entry["pts"]
		for p in pts:
			_px(p, BOLT, alpha)


func _draw_impact() -> void:
	var t := _age
	_draw_particles(true)
	# Core pop over the first 50 ms.
	if t < 0.05:
		_disc_at(Vector2.ZERO, (10.0 - t * 60.0) * _size, DEEP)
		_disc_at(Vector2.ZERO, (8.0 - t * 60.0) * _size, ICE)
		_disc_at(Vector2.ZERO, (6.0 - t * 50.0) * _size, CORE)
	# Opening ring, thick and dithered.
	if t < 0.32:
		var rk := t / 0.32
		var radius := (4.0 + 34.0 * (1.0 - pow(1.0 - rk, 3.0))) * _size
		var thickness := maxf(1.0, 3.0 * (1.0 - rk))
		_ring_thick(radius, thickness, ICE if rk < 0.4 else DEEP, 1.2 - rk)
	# Star of seven bolts.
	if t < IMPACT_STAR_END:
		var sk := 1.0 - t / 0.36
		for bolt_paths in _star:
			_stroke_bolt(bolt_paths, sk, 1.0, 0.6)
	for arc in _arcs:
		var ak := 1.0 - (t - float(arc["t"])) / 0.1
		if ak > 0.0:
			_stroke_bolt(arc["paths"], ak, 1.0, float(arc["glow"]))
	# Lingering dots that drift out and fade until 1.5 s.
	if t > 0.15 and t < 1.5:
		var count := int(10.0 * (1.0 - t / 1.5))
		var frame_s := int(floor(t * 40.0)) * 13
		for i in count:
			var s_i := frame_s + i
			var a := _hash(float(s_i), 1.0) * TAU
			var d := (4.0 + _hash(float(s_i), 2.0) * 30.0) * _size
			var x := floorf(cos(a) * d)
			var y := floorf(sin(a) * d)
			_px(Vector2(x, y), CORE if _hash(float(s_i), 3.0) < 0.3 else SKY)
			if _hash(float(s_i), 4.0) < 0.4:
				_px(Vector2(x + (1.0 if _hash(float(s_i), 5.0) < 0.5 else -1.0), y + 1.0), DEEP)
	# Strobing glow: fast flicker first, then a slow pulse.
	var strobe := 1.0
	if t < 0.3:
		strobe = 0.7 if int(floor(t * 60.0)) % 2 == 1 else 1.0
	else:
		strobe = 0.5 + 0.5 * sin(t * 70.0)
	var big := 70.0 * _size * maxf(0.0, 1.0 - t / 1.7)
	_glow_circles(Vector2.ZERO, big, DEEP, 0.9 * exp(-t * 4.0) * strobe * 1.6)
	_glow_circles(Vector2.ZERO, 26.0 * _size, CORE, 0.9 * exp(-t * 9.0) * 1.6)
	_draw_particles(false)


func _draw_crackle() -> void:
	var k := _smooth(0.0, 0.08, _age)
	_draw_particles(true)
	for arc in _arcs:
		var ak := maxf(0.35, (1.0 - (_age - float(arc["t"])) / (float(arc["life"]) + 0.04)) * k)
		_stroke_bolt(arc["paths"], ak, 1.0, 0.45)
	var glow_k := (0.18 + 0.12 * sin(_age * 57.0) + (0.35 if _crackle_shock > 0.0 else 0.0)) * k
	_glow_circles(Vector2.ZERO, 34.0, DEEP, glow_k * 1.6)
	_draw_particles(false)


# ---------------------------------------------------------------------------
# Sky strike
# ---------------------------------------------------------------------------

func _build_strike() -> void:
	_strike_strokes.clear()
	var specs := [
		[0.0, 1.0, 18.0, 0.2, 0.75],
		[STRIKE_GAP, 0.85, -14.0, 0.2, 0.6],
		[STRIKE_GAP * 1.85, 0.55, 6.0, 0.24, 0.4],
	]
	for i in mini(_strike_bolts, specs.size()):
		var spec: Array = specs[i]
		_strike_strokes.append({
			"t": _strike_hit + float(spec[0]),
			"k": float(spec[1]),
			"paths": _bolt(Vector2(float(spec[2]), STRIKE_TOP), Vector2.ZERO, float(spec[3]), float(spec[4]), 1.0, 0),
		})


func _build_clouds(half_span: float = CLOUD_HALF) -> void:
	_strike_clouds.clear()
	_cloud_half = maxf(half_span, 200.0)
	var density := _cloud_half / CLOUD_HALF
	# Four overlapping layers, all round puffs: upper back mass (covers the top
	# of the screen), lower back mass, billowing main layer and the front edge.
	# Counts grow with the half width so the persistent arena cloud keeps the
	# same overlap density instead of leaving gaps on the wider map.
	_add_cloud_layer(0, maxi(roundi(20.0 * density), 12), 104.0, 140.0, STRIKE_TOP - 104.0, STRIKE_TOP - 64.0, 10.0)
	_add_cloud_layer(1, maxi(roundi(26.0 * density), 16), 54.0, 80.0, STRIKE_TOP - 24.0, STRIKE_TOP + 4.0, 12.0)
	_add_cloud_layer(2, maxi(roundi(34.0 * density), 20), 26.0, 44.0, STRIKE_TOP + 16.0, STRIKE_TOP + 40.0, 10.0)
	_add_cloud_layer(3, maxi(roundi(30.0 * density), 18), 16.0, 28.0, STRIKE_TOP + 36.0, STRIKE_TOP + 56.0, 8.0)


func _add_cloud_layer(layer: int, count: int, r_min: float, r_max: float, y_min: float, y_max: float, jitter: float) -> void:
	for i in count:
		var fx := float(i) / float(maxi(count - 1, 1))
		var h := float(layer * 100 + i)
		var x := lerpf(-_cloud_half, _cloud_half, fx) + (_hash(h, 1.0) - 0.5) * jitter * 2.0
		var y := lerpf(y_min, y_max, _hash(h, 2.0))
		var r := lerpf(r_min, r_max, _hash(h, 3.0))
		_strike_clouds.append({
			"x": x,
			"y": y,
			"r": r,
			"layer": layer,
			"phase": _hash(h, 4.0) * 10.0,
		})


func _update_cloud_arcs(delta: float) -> void:
	var active := _age < _strike_hit + 1.0
	if _mode == Mode.CLOUD:
		active = _cloud_warn > 0.0 or _cloud_flash > 0.0
	_cloud_arc_timer -= delta
	if active and _cloud_arc_timer <= 0.0:
		_cloud_arc_timer = _rng.randf_range(0.05, 0.14) if _mode == Mode.STRIKE else _rng.randf_range(0.03, 0.08)
		var half := _cloud_half * 0.8
		var x0 := _rng.randf_range(-half, half)
		if _mode == Mode.CLOUD:
			x0 = clampf(_cloud_focus + _rng.randf_range(-220.0, 220.0), -_cloud_half * 0.85, _cloud_half * 0.85)
		var y0 := STRIKE_TOP + _rng.randf_range(8.0, 46.0)
		var angle := _rng.randf_range(0.25, PI - 0.25)
		var length_px := _rng.randf_range(16.0, 52.0)
		var to_p := Vector2(x0 + cos(angle) * length_px, y0 + sin(angle) * length_px * 0.45)
		_cloud_arcs.append({
			"paths": _bolt(Vector2(x0, y0), to_p, 0.35, 0.4, 0.6, 0),
			"t": _age,
			"life": _rng.randf_range(0.06, 0.12),
		})
	for i in range(_cloud_arcs.size() - 1, -1, -1):
		if _age - float(_cloud_arcs[i]["t"]) > float(_cloud_arcs[i]["life"]):
			_cloud_arcs.remove_at(i)


func _strike_land(index: int) -> void:
	var k := float(_strike_strokes[index]["k"])
	_strike_burst(k)
	_spawn_impact(k, index)
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null:
		if fx.has_method("shake"):
			fx.call("shake", 0.5 * k, 0.12)
		if fx.has_method("damage_flash"):
			fx.call("damage_flash", Color(0.88, 0.93, 1.0), 0.6 * k, 0.06, 0.55)


## Impact of the recipe on the ground point where the bolt lands.
func _spawn_impact(k: float, index: int) -> void:
	var impact := SpriteFusionLightning.new()
	add_child(impact)
	impact.z_as_relative = false
	impact.z_index = 5
	var impact_size := (1.15 + 0.35 * k) if index == 0 else (0.85 + 0.25 * k)
	impact.play_impact(global_position, impact_size, 0.0)


## Ground sparks of one stroke: 60 shards (halved on low quality) thrown up
## and out, pulled down by gravity, plus smoke and dust.
func _strike_burst(k: float) -> void:
	var count := maxi(roundi(60.0 * k * _quality), 8)
	for j in count:
		var a := -PI * 0.5 + _rng.randf_range(-1.4, 1.4)
		var sp := _rng.randf_range(240.0, 980.0) * k
		var kind := PartKind.PLASMA if j % 3 != 0 else PartKind.SPARK
		_spawn_part(kind, Vector2(0.0, -3.0), Vector2(cos(a), sin(a)) * sp, _rng.randf_range(0.2, 0.7), Color.WHITE, 1.0, 0.0)
	for j in 5:
		_spawn_part(
			PartKind.SMOKE,
			Vector2(_rng.randf_range(-12.0, 12.0), -6.0),
			Vector2(_rng.randf_range(-20.0, 20.0), _rng.randf_range(-50.0, -20.0)),
			_rng.randf_range(1.4, 2.4),
			Color(0.357, 0.333, 0.4).lerp(BOLT, 0.3),
			_rng.randf_range(3.0, 6.0),
			INF,
			_rng.randf_range(0.1, 0.5)
		)
	for j in 8:
		var sign_x := 1.0 if _rng.randf() < 0.5 else -1.0
		_spawn_part(
			PartKind.DUST,
			Vector2(_rng.randf_range(-3.0, 3.0), -1.0),
			Vector2(sign_x * _rng.randf_range(20.0, 110.0) * 1.6, -_rng.randf_range(5.0, 45.0)),
			_rng.randf_range(0.3, 0.65),
			Color(0.478, 0.431, 0.557),
			_rng.randf_range(1.3, 2.8),
			INF
		)


func _smoke_puff() -> void:
	_spawn_part(
		PartKind.SMOKE,
		Vector2(_rng.randf_range(-10.0, 10.0), -2.0),
		Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-34.0, -18.0)),
		_rng.randf_range(1.4, 2.2),
		Color(0.36, 0.33, 0.39),
		_rng.randf_range(2.0, 3.5),
		INF
	)


func _draw_strike() -> void:
	var t := _age
	var s := _stroke_now()
	var lead_k := 0.0
	var lead_start := _strike_hit - _strike_lead
	if t > lead_start and t < _strike_hit:
		lead_k = 0.35 + 0.35 * sin(t * 50.0)
	var lit := maxf(float(s["k"]), lead_k * 0.5)
	if t < 0.5:
		lit = maxf(lit, maxf(0.0, sin(t * 9.0 + 1.0)) * 0.2 * _smooth(0.0, 0.3, t))
	_draw_storm_clouds(t, lit)
	if _strike_struck > 0:
		var since := t - _strike_hit
		var t0 := pow(clampf(1.0 - since / 2.2, 0.0, 1.0), 1.3)
		if t0 > 0.0:
			_draw_scorch(t0)
	_draw_particles(true)
	if t > lead_start and t < _strike_hit and _strike_strokes.size() > 0:
		var frac := floorf(((t - lead_start) / _strike_lead) * 9.0) / 9.0
		var reach := STRIKE_TOP + (0.0 - STRIKE_TOP) * pow(frac, 1.3)
		var lead_paths: Array = _strike_strokes[0]["paths"]
		_draw_leader(lead_paths, reach)
	var k := float(s["k"])
	var s_index := int(s["index"])
	if k > 0.0 and s_index >= 0:
		var active: Array = _strike_strokes[s_index]["paths"]
		_stroke_bolt(active, k, 1.0, 0.8)
		_disc_at(Vector2(0.0, -1.0), 4.0 * k + 1.5, BOLT, k)
		_disc_at(Vector2(0.0, -1.0), 4.0 * k + 0.5, SKY, k)
		_disc_at(Vector2(0.0, -1.0), 2.6 * k, CORE, k)
		_glow_circles(Vector2(0.0, -8.0), 60.0, DEEP, 0.7 * k)
		_glow_circles(Vector2(0.0, -3.0), 24.0, SKY, 0.6 * k)
	elif s_index >= 0:
		var a2 := float(s["a"])
		if a2 > 0.17 and a2 < 0.45:
			var glow_k := 1.0 - (a2 - 0.17) / 0.28
			var after: Array = _strike_strokes[s_index]["paths"]
			_draw_path_dots(after, glow_k * 0.8)
	if _strike_struck > 0:
		var since2 := t - _strike_hit
		var after_k := clampf(1.0 - since2 / 1.5, 0.0, 1.0)
		if after_k > 0.0:
			_glow_circles(Vector2(0.0, -2.0), 20.0, DEEP, 0.35 * after_k)
	for arc in _arcs:
		var ak := 1.0 - (t - float(arc["t"])) / float(arc["life"])
		if ak > 0.0:
			_stroke_bolt(arc["paths"], ak, 1.0, float(arc["glow"]))
	for arc in _cloud_arcs:
		var ck := 1.0 - (t - float(arc["t"])) / float(arc["life"])
		if ck > 0.0:
			_stroke_bolt(arc["paths"], ck * 0.9, 0.6, 0.5)
	_draw_particles(false)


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


func _draw_leader(paths: Array, reach: float) -> void:
	for pi in range(paths.size()):
		var entry: Dictionary = paths[pi]
		var path: PackedVector2Array = entry["pts"]
		var trunk := float(entry["w"]) >= 1.0
		for i in range(path.size() - 1):
			var a := path[i]
			var b := path[i + 1]
			if b.y > reach or a.y > reach:
				break
			_line(a, b, SKY if trunk else BOLT)
			if i % 4 == 0:
				_glow_circles(a, 6.0, DEEP, 0.25)


## Storm ceiling above the strike: four layers of round puffs that drift and
## breathe, lit rims and underside arcs near the strike column, and inner arcs
## that give the cloud volume. Only puffs inside the camera are drawn: the
## cloud is wider than the viewport so its edges never cut on screen.
func _draw_storm_clouds(t: float, lit: float, focus_x: float = 0.0, light_base: float = 0.0, light_reach: float = 120.0) -> void:
	if _strike_clouds.is_empty():
		return
	_light_cx = focus_x
	_light_reach = maxf(light_reach, 1.0)
	_light_base = light_base
	var view := _view_rect_local()
	for layer in 4:
		var body := CLOUD_BACK if layer < 2 else (CLOUD_BODY if layer == 2 else CLOUD_UNDER.darkened(0.3))
		# The lit cloud tints its whole mass toward the bolt violet, so the
		# warning reads across the map and not only near the target.
		if lit > 0.01:
			body = body.lerp(BOLT, 0.35 * clampf(lit, 0.0, 1.0))
		for cloud in _strike_clouds:
			if int(cloud["layer"]) != layer:
				continue
			var ph := float(cloud["phase"])
			var cx := float(cloud["x"]) + _noise(t * 0.35 + ph, 9.0) * 4.0
			var cy := float(cloud["y"]) + sin(t * 0.9 + ph) * 1.5
			var cr := float(cloud["r"]) + sin(t * 1.3 + ph * 2.0) * 1.2
			var margin := cr + 16.0
			if cx + margin < view.position.x or cx - margin > view.end.x:
				continue
			if cy + margin < view.position.y or cy - margin > view.end.y:
				continue
			draw_circle(Vector2(cx, cy), cr + 2.0, body, true, -1.0, false)
			if layer < 2:
				_draw_cloud_back_rim(cx, cy, cr, layer, lit)
			else:
				_draw_cloud_rim(cx, cy, cr, lit)
				var iy := cy - 8.0 + float(layer % 3) * 2.0
				_draw_cloud_inner(cx, iy, cr * 0.68, lit)
	if lit > 0.05:
		for gx in range(-120, 121, 40):
			var gy := _cloud_base_y(_light_cx + float(gx))
			_glow_circles(Vector2(_light_cx + float(gx), gy - 4.0), 46.0, DEEP, 0.45 * lit * maxf(0.0, 1.0 - absf(float(gx)) / 160.0))


## Persistent storm ceiling: always drawn, breathes on its own and lights up
## during a sky-strike warning (pulsing) or when a bolt lands (short flash).
func _draw_storm_cloud() -> void:
	_draw_storm_backing()
	var lit := 0.0
	if _cloud_warn > 0.0:
		lit = 0.62 + 0.28 * sin(_age * 17.0)
	if _cloud_flash > 0.0:
		lit = maxf(lit, _cloud_flash * (0.75 + 0.25 * sin(_age * 55.0)))
	_draw_storm_clouds(_age, lit, _cloud_focus, 0.4, 420.0)
	for arc in _cloud_arcs:
		var ck := 1.0 - (_age - float(arc["t"])) / float(arc["life"])
		if ck > 0.0:
			_stroke_bolt(arc["paths"], ck * 0.9, 0.6, 0.5)


## Solid dark cloud mass behind every puff, from far above the world down to
## the upper cloud layers and across the whole cloud span plus a margin: no
## sky or backdrop is visible through the gaps or above the cloud, whatever
## the camera position (T-0194). It uses the near-black `CLOUD_DEEP` and not
## the puff body tone: with `CLOUD_BACK` the puffs merged into the backing and
## the cloud shape disappeared (T-0198).
func _draw_storm_backing() -> void:
	var left := -_cloud_half - 160.0
	var right := _cloud_half + 160.0
	var top := -4096.0
	var bottom := STRIKE_TOP + 16.0
	draw_rect(Rect2(left, top, right - left, bottom - top), CLOUD_DEEP, true)


## Rect of the viewport in local coordinates, with a small margin.
func _view_rect_local() -> Rect2:
	var size := get_viewport_rect().size
	var center := global_position
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		center = cam.get_screen_center_position()
	return Rect2(center - global_position - size * 0.5, size).grow(24.0)


func _draw_cloud_back_rim(cx: float, cy: float, r: float, layer: int, lit: float) -> void:
	var chunks := 3
	for c in chunks:
		var a0 := PI * float(c) / float(chunks)
		var a1 := PI * float(c + 1) / float(chunks)
		var mid_a := (a0 + a1) * 0.5
		var mx := cx + cos(mid_a) * r
		var l := lit * maxf(_light_base, 1.0 - absf(mx - _light_cx) / _light_reach)
		var rim_col := CLOUD_RIM
		if l > 0.55:
			rim_col = SKY
		elif l > 0.2:
			rim_col = BOLT
		rim_col = rim_col.darkened(0.3 if layer == 0 else 0.15)
		draw_arc(Vector2(cx, cy), r, a0, a1, 4, rim_col, 1.0, false)


func _draw_cloud_rim(cx: float, cy: float, r: float, lit: float) -> void:
	var chunks := 4
	for c in chunks:
		var a0 := PI * float(c) / float(chunks)
		var a1 := PI * float(c + 1) / float(chunks)
		var mid_a := (a0 + a1) * 0.5
		var mx := cx + cos(mid_a) * r
		var l := lit * maxf(_light_base, 1.0 - absf(mx - _light_cx) / _light_reach)
		var rim_col := CLOUD_RIM
		if l > 0.55:
			rim_col = SKY
		elif l > 0.2:
			rim_col = BOLT
		draw_arc(Vector2(cx, cy), r, a0, a1, 5, rim_col, 1.0, false)
		var under_col := BOLT if l > 0.55 else CLOUD_UNDER
		draw_arc(Vector2(cx, cy), r - 2.0, a0 + 0.04, a1 - 0.04, 5, Color(under_col, 0.85), 1.0, false)
	draw_arc(Vector2(cx, cy), r + 1.5, 0.1, PI - 0.1, 8, Color(CLOUD_BODY, 0.55), 1.0, false)
	draw_arc(Vector2(cx, cy), r + 2.5, 0.2, PI - 0.2, 8, Color(CLOUD_BODY, 0.28), 1.0, false)
	draw_arc(Vector2(cx, cy), r - 3.5, 0.15, PI - 0.15, 8, Color(CLOUD_UNDER, 0.45), 1.0, false)


func _draw_cloud_inner(cx: float, cy: float, r: float, lit: float) -> void:
	var chunks := 1
	for c in chunks:
		var a0 := 0.2 + (PI - 0.4) * float(c) / float(chunks)
		var a1 := 0.2 + (PI - 0.4) * float(c + 1) / float(chunks)
		var mid_a := (a0 + a1) * 0.5
		var mx := cx + cos(mid_a) * r
		var l := lit * maxf(_light_base, 1.0 - absf(mx - _light_cx) / _light_reach)
		var col := BOLT if l > 0.4 else CLOUD_UNDER
		draw_arc(Vector2(cx, cy), r, a0, a1, 4, Color(col, 0.9), 1.0, false)
		draw_arc(Vector2(cx, cy), r - 1.0, a0, a1, 4, Color(CLOUD_UNDER, 0.4), 1.0, false)


func _cloud_base_y(x: float) -> float:
	var best := STRIKE_TOP
	for cloud in _strike_clouds:
		if int(cloud["layer"]) < 2:
			continue
		var dx := x - float(cloud["x"])
		var r := float(cloud["r"])
		if absf(dx) < r:
			best = maxf(best, float(cloud["y"]) + sqrt(r * r - dx * dx))
	return best


## Burnt oval on the ground: warm pixels that cool into soot while it fades.
func _draw_scorch(t0: float) -> void:
	_draw_scorch_at(Vector2.ZERO, 20.0, t0)


func _draw_scorch_at(center: Vector2, rx: float, t0: float) -> void:
	var ry := maxf(2.5, rx * 0.09)
	var half := int(ceilf(rx))
	for y in range(0, int(ceilf(ry)) + 1):
		var dy := (float(y) + 0.5) / ry
		for x in range(-half, half + 1):
			var dx := (float(x) + 0.5) / rx
			var d := sqrt(dx * dx + dy * dy)
			if d > 1.0:
				continue
			var k := _hash(float(x * 31 + y * 7), 0.0)
			var heat := t0 * (1.25 - d) - k * 0.35
			if heat > 0.06:
				var idx := clampi(int(floorf((1.0 - minf(1.0, heat)) * float(HEAT_RAMP.size() - 1))), 0, HEAT_RAMP.size() - 1)
				_px(center + Vector2(float(x), float(y)), HEAT_RAMP[idx], 1.0)
			elif d < 0.95 - k * 0.3 or _bayer(x, y) < 1.0 - d:
				_px(center + Vector2(float(x), float(y)), SOOT if d < 0.5 else SOOT2, 1.0)


# ---------------------------------------------------------------------------
# Pixel helpers
# ---------------------------------------------------------------------------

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


func _disc_at(at: Vector2, radius: float, color: Color, alpha: float = 1.0) -> void:
	if radius <= 0.5:
		_px(at, color, alpha)
		return
	draw_circle(at, radius, Color(color, clampf(alpha, 0.0, 1.0)), true, -1.0, false)


func _soft_disc(at: Vector2, radius: float, color: Color, alpha: float) -> void:
	if radius <= 0.5 or alpha <= 0.01:
		return
	draw_circle(at, radius, Color(color, clampf(alpha, 0.0, 1.0)), true, -1.0, false)


## Soft glow made of three concentric translucent circles (cheap and smooth).
func _glow_circles(at: Vector2, radius: float, color: Color, strength: float) -> void:
	if radius <= 1.0 or strength <= 0.01:
		return
	draw_circle(at, radius, Color(color, clampf(strength * 0.16, 0.0, 1.0)), true, -1.0, false)
	draw_circle(at, radius * 0.64, Color(color, clampf(strength * 0.2, 0.0, 1.0)), true, -1.0, false)
	draw_circle(at, radius * 0.34, Color(color, clampf(strength * 0.26, 0.0, 1.0)), true, -1.0, false)


## Thick dithered ring of the impact: the recipe's ring against its pixel grid.
func _ring_thick(radius: float, thickness: float, color: Color, alpha: float) -> void:
	if alpha <= 0.02 or radius <= 0.5:
		return
	var count := maxi(8, ceili(radius * TAU * 1.3))
	var half := thickness * 0.5
	for j in count:
		var a := TAU * float(j) / float(count)
		var dir := Vector2(cos(a), sin(a))
		var o := -half
		while o <= half:
			_px(dir * (radius + o), color, alpha)
			o += 0.5


## One pixel, ordered-dithered by alpha so the palette stays crisp.
func _px(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var px := floori(at.x)
	var py := floori(at.y)
	if alpha < 1.0 and alpha <= (float(BAYER[((py & 3) << 2) | (px & 3)]) + 0.5) / 16.0:
		return
	draw_rect(Rect2(Vector2(float(px), float(py)), Vector2.ONE), color)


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


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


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
