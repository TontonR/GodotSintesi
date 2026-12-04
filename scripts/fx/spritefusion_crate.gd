class_name SpriteFusionCrate
extends Node2D

# ==============================================================================
# CRATE BREAK (SPRITE FUSION STYLE, WORLD SPACE)
# ==============================================================================
# The crate is wood, so the burst is built like the free Sprite Fusion recipes
# (`assets/vfx/spritefusion/`): everything is drawn per pixel with ordered
# dithering instead of alpha fades, in tones sampled from the crate art
# (`assets/map/structures/crate.png`):
#   - a white flash on the crate footprint for a couple of frames,
#   - planks and splinters flying out, tumbling (the rect swaps width/height)
#     and bouncing once on the crate's own ground line,
#   - a dithered dust cloud opening outwards and dragging,
#   - a few golden glints with a cross twinkle.
# `play()` expects the crate CENTER: the crate is 16 px, so its bottom line is
# +8 px. Counts scale with `GameSettings.particle_scale()`; the node frees
# itself when the burst is over.

## Wood tones of the crate art, light plank to outline.
const WOOD_TONES: Array[Color] = [
	Color(0.690, 0.478, 0.259),
	Color(0.545, 0.353, 0.168),
	Color(0.361, 0.227, 0.110),
	Color(0.165, 0.102, 0.063),
]
## Dust is the crate's own brown, lifted towards the light.
const DUST_TONES: Array[Color] = [
	Color(0.855, 0.792, 0.671),
	Color(0.702, 0.635, 0.514),
	Color(0.514, 0.451, 0.361),
]
const GLINT := Color(1.0, 0.941, 0.678)
## Half the crate side in px: the bottom (the ground line) sits at +8.
const HALF_SIZE := 8.0
const GRAVITY := 620.0
const SPLINTERS := 13
const DUST_PUFFS := 12
const GLINTS := 6
## Seconds the whole burst lives; the last shards are gone before that.
const LIFE := 1.1
## White flash on the footprint at the very start.
const FLASH_SECONDS := 0.08
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _time := 0.0
## Graphics quality (T-0101): low cuts the particle counts.
var _quality := 1.0
var _rng := RandomNumberGenerator.new()
var _splinters: Array[Dictionary] = []
var _dust: Array[Dictionary] = []
var _glints: Array[Dictionary] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Over the ground (1) and the enemies (3), under the player (10).
	z_index = 4
	_quality = GameSettings.get_instance().particle_scale()
	_rng.randomize()


## Starts the burst at the crate CENTER. Call it after adding the node.
func play(center: Vector2) -> void:
	global_position = center
	_time = 0.0
	_splinters.clear()
	_dust.clear()
	_glints.clear()

	for i in maxi(roundi(SPLINTERS * _quality), 4):
		var angle := _rng.randf_range(-PI * 0.92, -PI * 0.08)
		var speed := _rng.randf_range(90.0, 240.0)
		_splinters.append({
			"pos": Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-6.0, 5.0)),
			"vel": Vector2.from_angle(angle) * speed,
			"size": Vector2(float(_rng.randi_range(2, 5)), float(_rng.randi_range(1, 3))),
			"tone": WOOD_TONES[_rng.randi_range(0, 2)],
			"spin": _rng.randf_range(10.0, 22.0),
			"phase": _rng.randf() * TAU,
			"life": _rng.randf_range(0.55, 0.95),
		})

	for i in maxi(roundi(DUST_PUFFS * _quality), 3):
		_dust.append({
			"pos": Vector2(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 5.0)),
			"vel": Vector2(_rng.randf_range(-26.0, 26.0), _rng.randf_range(-34.0, -10.0)),
			"radius": _rng.randf_range(1.6, 3.4),
			"life": _rng.randf_range(0.42, 0.78),
			"max": 0.78,
			"tone": DUST_TONES[_rng.randi_range(0, 2)],
		})

	for i in maxi(roundi(GLINTS * _quality), 2):
		_glints.append({
			"pos": Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-8.0, 4.0)),
			"vel": Vector2(_rng.randf_range(-70.0, 70.0), _rng.randf_range(-150.0, -60.0)),
			"life": _rng.randf_range(0.22, 0.4),
			"max": 0.4,
		})


func _process(delta: float) -> void:
	_time += delta
	_step_splinters(delta)
	_step_dust(delta)
	_step_glints(delta)
	queue_redraw()
	if _time >= LIFE:
		queue_free()


func _step_splinters(delta: float) -> void:
	for i in range(_splinters.size() - 1, -1, -1):
		var shard: Dictionary = _splinters[i]
		shard["life"] = float(shard["life"]) - delta
		if float(shard["life"]) <= 0.0:
			_splinters.remove_at(i)
			continue
		var vel: Vector2 = shard["vel"]
		var pos: Vector2 = shard["pos"]
		vel.y += GRAVITY * delta
		vel.x -= vel.x * 1.4 * delta
		pos += vel * delta
		# The crate's own ground line: the shard bounces once and settles.
		var half := _shard_size(shard) * 0.5
		if pos.y + half.y >= HALF_SIZE:
			pos.y = HALF_SIZE - half.y
			vel.y = -absf(vel.y) * 0.3
			vel.x *= 0.55
			if absf(vel.y) < 24.0:
				vel.y = 0.0
				vel.x = 0.0
		shard["pos"] = pos
		shard["vel"] = vel


## A tumbling plank turns on its side, so its rect swaps width and height.
func _shard_size(shard: Dictionary) -> Vector2:
	var size: Vector2 = shard["size"]
	var phase := _time * float(shard["spin"]) + float(shard["phase"])
	return Vector2(size.y, size.x) if sin(phase) > 0.0 else size


func _step_dust(delta: float) -> void:
	for i in range(_dust.size() - 1, -1, -1):
		var puff: Dictionary = _dust[i]
		puff["life"] = float(puff["life"]) - delta
		if float(puff["life"]) <= 0.0:
			_dust.remove_at(i)
			continue
		var vel: Vector2 = puff["vel"]
		var pos: Vector2 = puff["pos"]
		vel -= vel * 2.6 * delta
		puff["vel"] = vel
		puff["pos"] = pos + vel * delta
		puff["radius"] = float(puff["radius"]) + 6.0 * delta


func _step_glints(delta: float) -> void:
	for i in range(_glints.size() - 1, -1, -1):
		var glint: Dictionary = _glints[i]
		glint["life"] = float(glint["life"]) - delta
		if float(glint["life"]) <= 0.0:
			_glints.remove_at(i)
			continue
		var vel: Vector2 = glint["vel"]
		var pos: Vector2 = glint["pos"]
		vel.y += 260.0 * delta
		vel -= vel * 1.2 * delta
		glint["vel"] = vel
		glint["pos"] = pos + vel * delta


# ==============================================================================
# DRAWING
# ==============================================================================

func _draw() -> void:
	if _time < FLASH_SECONDS:
		_draw_flash()
	_draw_dust()
	_draw_splinters()
	_draw_glints()


## The crate turns white for a couple of frames, dithered so it reads as a hit.
func _draw_flash() -> void:
	var alpha := 1.0 - _time / FLASH_SECONDS
	for y in range(-int(HALF_SIZE), int(HALF_SIZE)):
		for x in range(-int(HALF_SIZE), int(HALF_SIZE)):
			_px(Vector2(float(x), float(y)), GLINT, alpha * 0.9)


func _draw_dust() -> void:
	for puff in _dust:
		var ratio := clampf(float(puff["life"]) / float(puff["max"]), 0.0, 1.0)
		var at: Vector2 = puff["pos"]
		var tone: Color = puff["tone"]
		_disc(at, float(puff["radius"]), tone, ratio * 0.8)


func _draw_splinters() -> void:
	for shard in _splinters:
		var size := _shard_size(shard)
		var tone: Color = shard["tone"]
		var center: Vector2 = shard["pos"]
		var origin: Vector2 = center.round() - (size * 0.5).floor()
		var alpha := minf(1.0, float(shard["life"]) * 6.0)
		# Light rim on the sunny side and the crate's outline on the underside.
		var rim: Color = WOOD_TONES[0] if tone != WOOD_TONES[0] else WOOD_TONES[1]
		var w := int(size.x)
		var h := int(size.y)
		for y in h:
			for x in w:
				var color := tone
				if h >= 2 and y == h - 1:
					color = WOOD_TONES[3]
				elif w >= 3 and x == w - 1:
					color = rim
				_px(origin + Vector2(float(x), float(y)), color, alpha)


func _draw_glints() -> void:
	for glint in _glints:
		var ratio := clampf(float(glint["life"]) / float(glint["max"]), 0.0, 1.0)
		var center: Vector2 = glint["pos"]
		var at := center.round()
		_px(at, GLINT, ratio)
		if ratio > 0.5:
			_px(at + Vector2(1.0, 0.0), GLINT, 0.6)
			_px(at + Vector2(-1.0, 0.0), GLINT, 0.6)
			_px(at + Vector2(0.0, 1.0), GLINT, 0.6)
			_px(at + Vector2(0.0, -1.0), GLINT, 0.6)


## Dithered disc: the dust keeps the palette crisp instead of using alpha.
func _disc(center: Vector2, radius: float, color: Color, alpha: float) -> void:
	if radius <= 0.0 or alpha <= 0.0:
		return
	var reach := ceili(radius)
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var d := Vector2(float(x), float(y)).length() / maxf(radius, 0.5)
			if d > 1.0:
				continue
			_px(center + Vector2(float(x), float(y)), color, alpha * (1.0 - d * 0.7))


# ==============================================================================
# PIXEL HELPERS
# ==============================================================================

## One pixel, ordered-dithered by alpha so the effect keeps the palette crisp.
func _px(at: Vector2, color: Color, alpha: float = 1.0) -> void:
	if alpha <= 0.0:
		return
	var px := floori(at.x)
	var py := floori(at.y)
	if alpha < 1.0 and alpha <= _bayer(px, py):
		return
	draw_rect(Rect2(Vector2(float(px), float(py)), Vector2.ONE), color)


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0
