class_name SpriteFusionParry
extends Node2D

# ==============================================================================
# PARRY IMPACT (SPRITE FUSION RECIPE + DIRECTIONAL PARRY LAYERS, WORLD SPACE)
# ==============================================================================
# Port of the free (MIT) `impact` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/impact
# The original recipe lives in assets/vfx/spritefusion/impact.ts and has two
# kinds; this node draws `hit`, the free-floating one (a parry has no surface):
#   - a star of 8 hot spikes on the contact point, 2 frames of pure flash,
#   - 4 crescent shards thrown along the longest spikes,
#   - a ring that opens and fades,
#   - sparks with pixel-length trails that fall with gravity,
#   - a hot central pop over the first 50 ms.
# On top of the recipe, T-0199 adds parry-only layers drawn in the same pixel
# grid: a directional guard arc facing the blow, rejection streaks along the
# deflection, and a few drifting embers that keep the clash readable after the
# first two flash frames. Everything is drawn in code with Bayer dithering,
# without textures or scenes. `fx.parry()` creates it; the tint follows the
# same rule as the rest of the parry feedback, so the no-honour warrior's parry
# reads in ice cyan.

## Spikes of the star, shards cut from the longest ones and the recipe's ramp
## (white core to deep ember) when there is no tint.
const SPIKES := 8
const SHARDS := 4
const GRAVITY := 1900.0
## The star lives the first two 60 fps frames in the recipe; the parry holds
## it two more thinning out, because at 60 fps two frames are a single blink.
const FRAME := 1.0 / 60.0
const STAR_FRAMES := 4
const SHARD_END := 0.15
const RING_END := 0.20
const GUARD_ARC_END := 0.22
const POP_LIFE := 0.06
const AFTERGLOW_END := 0.36
const WARM_RAMP: Array[Color] = [
	Color(1.0, 1.0, 0.96),
	Color(1.0, 0.953, 0.75),
	Color(1.0, 0.886, 0.42),
	Color(1.0, 0.65, 0.2),
	Color(0.949, 0.42, 0.15),
	Color(0.788, 0.22, 0.12),
]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## Colour of the whole impact; transparent keeps the recipe's warm gold ramp.
## `fx.parry()` passes its own `tint`, so an enemy parry keeps its own colour.
@export var tint: Color = Color.TRANSPARENT
## Scales spikes, shards, ring, sparks and the pop, like the recipe's `size`.
## 0.7 matches the impact to the ~50 px character sprite without covering it.
@export_range(0.4, 2.0, 0.1) var size: float = 0.7

var _time := 0.0
var _angle := 0.0
var _ramp: Array[Color] = []
var _spikes: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _streaks: Array[Dictionary] = []
var _particles: Array[Dictionary] = []
var _motes: Array[Dictionary] = []
var _quality := 1.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Over the player, the enemies and the blood sprays (4), under the HUD.
	z_index = 5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quality = GameSettings.get_instance().particle_scale()
	_rng.randomize()


## Starts the impact on `world_position` (the chest, where the blow lands).
## `aim` is the direction from the player to the attacker (rad); the star,
## guard arc and streaks stretch along it. By default it is random, kept for
## callers without a hit direction.
func play(world_position: Vector2, aim: float = INF) -> void:
	global_position = Vector2(roundf(world_position.x), roundf(world_position.y))
	_time = 0.0
	_angle = _rng.randf_range(0.0, TAU) if is_inf(aim) else aim
	_ramp = _make_ramp()
	_spikes.clear()
	_shards.clear()
	_streaks.clear()
	_particles.clear()
	_motes.clear()
	_build_star()
	_build_shards()
	_build_streaks()
	_build_sparks()
	_build_motes()


func _process(delta: float) -> void:
	_time += delta
	_step_particles(delta)
	_step_motes(delta)
	queue_redraw()
	if _time > AFTERGLOW_END and _particles.is_empty() and _motes.is_empty():
		queue_free()


# ==============================================================================
# SPAWNING
# ==============================================================================

## 8 spikes around the aim, longer along it, plus a longer short side: the
## recipe's own asymmetry, so the star never reads as a plain starburst.
func _build_star() -> void:
	for i in SPIKES:
		var a := _angle + (float(i) / float(SPIKES)) * TAU + _rng.randf_range(-0.18, 0.18)
		var along := cos(a - _angle)
		var reach := 1.0 + 2.1 * pow(maxf(0.0, along), 3.0) + 0.7 * pow(maxf(0.0, -along), 3.0)
		_spikes.append({
			"a": a,
			"len": (8.5 + _rng.randf_range(0.0, 3.0)) * size * reach,
			"w": (1.8 + _rng.randf_range(0.0, 0.7)) * size,
		})


## Four crescents leaving from the longest spikes, thrown outwards as they grow.
func _build_shards() -> void:
	var ordered := _spikes.duplicate()
	ordered.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		return float(p["len"]) > float(q["len"]))
	for i in mini(SHARDS, ordered.size()):
		var spike: Dictionary = ordered[i]
		var length := float(spike["len"])
		_shards.append({
			"a": float(spike["a"]) + _rng.randf_range(-0.15, 0.15),
			"r": length * 0.8,
			"v": length * _rng.randf_range(5.0, 8.0),
			"arc": _rng.randf_range(0.35, 0.6),
		})


## Deflection streaks thrown back along the blow, the directional read of a
## parry: they leave the guard arc towards the attacker instead of bursting
## uniformly around the player.
func _build_streaks() -> void:
	for i in 5:
		var a := _angle + _rng.randf_range(-0.5, 0.5)
		var life := _rng.randf_range(0.09, 0.15)
		_streaks.append({
			"a": a,
			"r": _rng.randf_range(1.0, 5.0) * size,
			"v": _rng.randf_range(280.0, 520.0) * size,
			"len": _rng.randf_range(8.0, 16.0) * size,
			"life": life,
		})


## Sparks fly with the bounce, a fifth of them backwards, and fall with gravity.
func _build_sparks() -> void:
	var count := maxi(6, roundi((12.0 + 16.0 * size) * _quality))
	for i in count:
		var back := _rng.randf() < 0.2
		var a := (_angle + PI if back else _angle) + _rng.randf_range(-1.0, 1.0) * 0.6
		var speed := _rng.randf_range(240.0, 980.0) * (0.6 + 0.4 * size)
		var life := _rng.randf_range(0.12, 0.34)
		_particles.append({
			"pos": Vector2.ZERO,
			"vel": Vector2(cos(a), sin(a)) * speed - Vector2(0.0, 60.0),
			"life": life,
			"max": life,
		})


## Lingering embers around the guard front, so the effect does not end on the
## first blink.
func _build_motes() -> void:
	for i in 5:
		var a := _angle + _rng.randf_range(-1.0, 1.0)
		var radius := _rng.randf_range(10.0, 20.0) * size
		var life := _rng.randf_range(0.22, 0.34)
		_motes.append({
			"pos": Vector2(cos(a), sin(a)) * radius,
			"vel": Vector2(_rng.randf_range(-14.0, 14.0), _rng.randf_range(-30.0, -8.0)),
			"life": life,
			"max": life,
			"big": _rng.randf() < 0.4,
		})


## The recipe's six tones, recoloured from `tint`: the core stays white and the
## rest run from the tint lightened to a deep ember, like `fx.parry()` does.
func _make_ramp() -> Array[Color]:
	if tint.a <= 0.0:
		return WARM_RAMP
	var ramp: Array[Color] = [
		Color(1.0, 1.0, 1.0),
		tint.lightened(0.6),
		tint.lightened(0.3),
		tint,
		tint.darkened(0.25),
		tint.darkened(0.55),
	]
	for i in ramp.size():
		ramp[i].a = 1.0
	return ramp


func _step_particles(delta: float) -> void:
	for i in range(_particles.size() - 1, -1, -1):
		var particle: Dictionary = _particles[i]
		particle["life"] = float(particle["life"]) - delta
		if float(particle["life"]) <= 0.0:
			_particles.remove_at(i)
			continue
		var velocity: Vector2 = particle["vel"]
		velocity.y += GRAVITY * 0.45 * delta
		velocity -= velocity * 2.2 * delta
		particle["vel"] = velocity
		particle["pos"] = (particle["pos"] as Vector2) + velocity * delta


func _step_motes(delta: float) -> void:
	for i in range(_motes.size() - 1, -1, -1):
		var mote: Dictionary = _motes[i]
		mote["life"] = float(mote["life"]) - delta
		if float(mote["life"]) <= 0.0:
			_motes.remove_at(i)
			continue
		var velocity: Vector2 = mote["vel"]
		mote["pos"] = (mote["pos"] as Vector2) + velocity * delta
		mote["vel"] = velocity - velocity * 1.5 * delta


# ==============================================================================
# DRAWING (recipe order: sparks under the flash, then shards and ring)
# ==============================================================================

func _draw() -> void:
	if _time < 0.0:
		return
	_draw_sparks()
	_draw_star()
	_draw_shards()
	_draw_ring()
	_draw_guard_arc()
	_draw_streaks()
	_draw_motes()
	_draw_pop()


## Guard arc: the parry's signature layer. A bright crescent facing `_angle`
## (the blow) opens outwards and fades over the first 0.22 s, reading as the
## shield deflecting the hit instead of a plain radial firework. Drawn over
## the ring so it stays readable as a directional arc while the ring expands.
func _draw_guard_arc() -> void:
	if _time >= GUARD_ARC_END:
		return
	var k := _time / GUARD_ARC_END
	var ease_k := 1.0 - pow(1.0 - k, 3.0)
	var radius := (15.0 + 15.0 * ease_k) * size
	var half := 1.15 - 0.75 * k
	var width := lerpf(3.2, 1.4, k) * size
	var alpha := 1.0 - k
	var color := _ramp[1] if k < 0.35 else (_ramp[2] if k < 0.65 else _ramp[3])
	_arc(radius + 2.0 * size, half + 0.08, _ramp[4], 0.45 * alpha, width + 1.4)
	_arc(radius, half, color, 0.95 * alpha, width)
	if k < 0.6:
		_arc(radius, half * 0.86, _ramp[0], (1.0 - k / 0.6) * alpha, width * 0.45)


## Rejection streaks moving away from the player towards the attacker.
func _draw_streaks() -> void:
	for streak in _streaks:
		var life := float(streak["life"])
		if _time >= life:
			continue
		var k := _time / life
		var a := float(streak["a"])
		var dir := Vector2(cos(a), sin(a))
		var head := float(streak["r"]) + float(streak["v"]) * _time
		var tail := maxf(float(streak["r"]), head - float(streak["len"]) * (1.0 - 0.45 * k))
		var color := _ramp[1] if k < 0.5 else _ramp[3]
		_line(dir * tail, dir * head, color, 1.0 - k)
		_px(dir * head, _ramp[0], 1.0 - k)


## Star of the first frames: the first is white-hot, the second a wider,
## thinner echo with the hotter tones pushed outwards, and two more that only
## thin out, so the clash is not a single blink.
func _draw_star() -> void:
	var frame := maxi(1, ceili(_time * 60.0 - 1e-6))
	if frame == 1:
		_star(1.0, 1.0, _ramp[0], _ramp[1], _ramp[2], _ramp[4])
	elif frame == 2:
		_star(1.25, 0.55, _ramp[1], _ramp[2], _ramp[3], _ramp[4])
	elif frame <= STAR_FRAMES:
		var fade := 1.0 - float(frame - 2) / float(STAR_FRAMES - 1)
		_star(1.25, 0.55 * fade, _ramp[2], _ramp[3], _ramp[4], _ramp[5])


## Three passes per spike (dark rim, body and white core) and a small disc.
func _star(grow: float, thickness: float, core: Color, body: Color, inner: Color, rim: Color) -> void:
	for layer in 3:
		for spike in _spikes:
			var a := float(spike["a"])
			var c := cos(a)
			var s := sin(a)
			var length := float(spike["len"]) * grow
			var width := float(spike["w"]) * thickness
			var d := 0.0
			while d <= length:
				if layer == 2 and d > length * 0.55:
					break
				var half := width * (1.0 - d / length) * minf(1.0, 0.5 + d / 3.0)
				if layer == 0:
					half += 0.8
				elif layer == 2:
					half *= 0.45
				var color := rim
				if layer == 1:
					color = inner if d < length * 0.35 else body
				elif layer == 2:
					color = core
				var o := -half
				while o <= half:
					_px(Vector2(floorf(c * d - s * o), floorf(s * d + c * o)), color)
					o += 0.5
				d += 0.5
	var radius := 2.4 * size * grow * sqrt(thickness)
	_disc(radius + 0.8, inner)
	_disc(radius, core)


## Crescents that fly outwards from the longest spikes and fade before 0.15 s.
func _draw_shards() -> void:
	if _time < 2.0 * FRAME or _time >= SHARD_END:
		return
	var u := _time - 2.0 * FRAME
	var k := u / (SHARD_END - 2.0 * FRAME)
	var color := _ramp[2] if k < 0.4 else (_ramp[3] if k < 0.7 else _ramp[4])
	for shard in _shards:
		_crescent(
			float(shard["a"]),
			float(shard["r"]) + float(shard["v"]) * u,
			float(shard["arc"]) * (1.0 - 0.4 * k),
			color,
			1.0 - k,
		)


func _crescent(a: float, radius: float, arc: float, color: Color, alpha: float) -> void:
	var count := maxi(1, ceili(radius * arc * 2.2))
	for j in count + 1:
		var u := float(j) / float(count) - 0.5
		var angle := a + u * arc
		var half := 2.0 * (1.0 - absf(u) * 2.0) * 0.5
		if half <= 0.0:
			continue
		var o := -half
		while o <= half + 0.01:
			_px(Vector2(floorf(cos(angle) * (radius + o)), floorf(sin(angle) * (radius + o))), color, alpha)
			o += 0.5


## Ring that opens to 26 px (× size) and fades by 0.20 s. The recipe draws it
## thick against its 2× pixel grid; at one world pixel it reads as a bubble, so
## here it stays one pixel wide and ember-coloured.
func _draw_ring() -> void:
	if _time < 2.0 * FRAME or _time >= RING_END:
		return
	var k := (_time - 2.0 * FRAME) / (RING_END - 2.0 * FRAME)
	var radius := (8.0 + 18.0 * (1.0 - pow(1.0 - k, 3.0))) * size
	var half := maxf(0.5, 1.1 * (1.0 - k) * size) * 0.5
	var color := _ramp[2] if k < 0.35 else _ramp[3]
	var count := maxi(8, ceili(radius * TAU * 1.3))
	for j in count:
		var a := (float(j) / float(count)) * TAU
		var o := -half
		while o <= half:
			_px(Vector2(floorf(cos(a) * (radius + o)), floorf(sin(a) * (radius + o))), color, 0.95 - k)
			o += 0.5


## Sparks: a pixel-length trail behind each one, hot while they are young.
func _draw_sparks() -> void:
	for particle in _particles:
		var k := float(particle["life"]) / float(particle["max"])
		var color := _ramp[1] if k > 0.6 else (_ramp[2] if k > 0.3 else _ramp[3])
		var velocity: Vector2 = particle["vel"]
		var speed := velocity.length()
		if speed < 0.001:
			continue
		var unit := velocity / speed
		var at: Vector2 = particle["pos"]
		var length := minf(13.0, 1.0 + speed * 0.013)
		_line(at - unit * length, at - unit * length * 0.4, _ramp[4] if k <= 0.5 else color)
		_line(at - unit * length * 0.45, at, color)


## Drifting embers left over the guard front.
func _draw_motes() -> void:
	for mote in _motes:
		var k := float(mote["life"]) / float(mote["max"])
		var at: Vector2 = mote["pos"]
		var color := _ramp[1] if k > 0.4 else _ramp[3]
		_px(at, color, k)
		if bool(mote["big"]):
			_px(at + Vector2(1.0, 0.0), color, k * 0.55)
			_px(at + Vector2(0.0, 1.0), color, k * 0.55)


## Hot pop on the contact point: the recipe's light buffer, dithered.
func _draw_pop() -> void:
	var pop := exp(-_time / POP_LIFE)
	if pop <= 0.02:
		return
	_glow(24.0 * size + 6.0, _ramp[3], 0.55 * pop)
	_glow(9.0 * size + 2.0, _ramp[0], 0.8 * pop)


func _glow(radius: float, color: Color, strength: float) -> void:
	var reach := int(ceilf(radius))
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5).length() / radius
			if d >= 1.0:
				continue
			var f := 1.0 - sqrt(d)
			_px(Vector2(float(x), float(y)), color, f * f * strength)


func _disc(radius: float, color: Color) -> void:
	if radius <= 0.5:
		_px(Vector2.ZERO, color)
		return
	var squared := radius * radius
	var y := -radius
	while y <= radius:
		var dy := y + 0.5
		var x := -radius
		while x <= radius:
			var dx := x + 0.5
			if dx * dx + dy * dy <= squared:
				_px(Vector2(floorf(x), floorf(y)), color)
			x += 1.0
		y += 1.0


## Guard arc centred on `_angle`, ~2-3 px thick and tapered at its ends.
func _arc(radius: float, half: float, color: Color, alpha: float, width: float) -> void:
	if alpha <= 0.0 or width <= 0.0:
		return
	var count := maxi(8, ceili(radius * half * 2.6))
	for j in count + 1:
		var u := float(j) / float(count) * 2.0 - 1.0
		var a := _angle + u * half
		var taper := 1.0 - 0.55 * absf(u)
		var w := width * taper
		var o := -w * 0.5
		while o <= w * 0.5 + 0.01:
			_px(Vector2(floorf(cos(a) * (radius + o)), floorf(sin(a) * (radius + o))), color, alpha)
			o += 0.5


# ==============================================================================
# PIXEL HELPERS
# ==============================================================================

## One pixel, ordered-dithered by alpha so the effect keeps its palette crisp.
func _px(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var px := floori(at.x)
	var py := floori(at.y)
	if alpha < 1.0 and alpha <= _bayer(px, py):
		return
	draw_rect(Rect2(Vector2(float(px), float(py)), Vector2.ONE), color)


## One-pixel Bresenham line, so spark trails stay on the art grid.
func _line(from: Vector2, to: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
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
	for i in 4096:
		_px(Vector2(float(x0), float(y0)), color, alpha)
		if x0 == x1 and y0 == y1:
			return
		var e2 := 2 * error
		if e2 >= dy:
			error += dy
			x0 += sx
		if e2 <= dx:
			error += dx
			y0 += sy


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0
