class_name PoisonAura
extends Sprite2D

# ==============================================================================
# POISON AURA (SPRITE FUSION RECIPE `poison`, KIND `aura`)
# ==============================================================================
# The body half of the free (MIT) `poison` recipe from Sprite Fusion:
#   https://www.spritefusion.com/pixel-art-vfx/poison
# (source in assets/vfx/spritefusion/poison.ts). The ground half is
# `SpriteFusionPoison`; this one hangs from a target and lives while it is
# poisoned: drops and bubbles come out of its silhouette, gas puffs rise around
# it, a green band sweeps upwards over the body and a damp stain sits at the
# feet. Palette, band maths and pixel size are the recipe's.
# It is a child of the target, so it follows it without any extra code, and it
# draws over the sprite (`z_index` 3, under the sword effects at 4).

const CANVAS_SIZE := Vector2i(112, 128)
## Canvas top-left in the target's own space: the body stands on the origin.
const CANVAS_OFFSET := Vector2(-56.0, -100.0)
## Fallback body box when the target has no sprite to sample (x0, y0, x1, y1).
const FALLBACK_BOX := Rect2(-12.0, -52.0, 24.0, 52.0)
const GRAVITY := 900.0
## Aura canvas rebuild cadence (T-0218): 30 fps is plenty for the slow band.
const RENDER_INTERVAL := 1.0 / 30.0
## POISON palette of the recipe, white first (same as the pool).
const TONES: Array[Color] = [
	Color(0.965, 1.0, 0.761),
	Color(0.812, 1.0, 0.388),
	Color(0.557, 0.918, 0.247),
	Color(0.333, 0.725, 0.184),
	Color(0.192, 0.51, 0.196),
	Color(0.137, 0.333, 0.18),
	Color(0.09, 0.2, 0.125),
	Color(0.055, 0.114, 0.078),
]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## Sprite whose silhouette the band is drawn over (null: the fallback box).
var target_sprite: Node2D = null

var _live := false
var _time := 0.0
var _stopped_at := INF
var _rng := RandomNumberGenerator.new()
var _drops: Array[Dictionary] = []
var _bubbles: Array[Dictionary] = []
var _gas: Array[Dictionary] = []
var _image: Image
var _texture: ImageTexture
var _origin := Vector2.ZERO
## Texture image of the frame being sampled and the frame it belongs to.
var _band_image: Image
var _band_frame := -1
var _band_animation := &""
var _band_list: Node2D
var _render_accum := 0.0


func _ready() -> void:
	add_to_group("poison_auras")
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3


## Starts the aura on the target this node hangs from. `sprite` is the body to
## draw the band over (an AnimatedSprite2D/Sprite2D); a null one uses the
## fallback box. It runs until `stop()`.
func play(sprite: Node2D = null) -> void:
	target_sprite = sprite
	_live = true
	_stopped_at = INF
	_time = 0.0
	_render_accum = RENDER_INTERVAL
	_rng.randomize()
	offset = CANVAS_OFFSET
	_origin = CANVAS_OFFSET
	_image = Image.create(CANVAS_SIZE.x, CANVAS_SIZE.y, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_texture = ImageTexture.create_from_image(_image)
	texture = _texture
	_band_image = null
	_band_frame = -1


## Ends the aura: it keeps the last bubbles for a moment and frees itself.
func stop() -> void:
	if not _live:
		return
	_live = false
	_stopped_at = _time


func is_live() -> bool:
	return _live


func _process(delta: float) -> void:
	if _image == null:
		return
	_render_accum += delta
	if _render_accum < RENDER_INTERVAL:
		return
	var step := _render_accum
	_render_accum = 0.0
	_time += step
	_step(step)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var box := _body_box()
	_draw_stain(box)
	_draw_band(box)
	_draw_gas()
	_draw_bubbles()
	_draw_drops()
	_texture.update(_image)
	if not _live and _time > _stopped_at + 0.9 and _drops.is_empty() and _bubbles.is_empty() and _gas.is_empty():
		queue_free()


## Body box in this node's own space, taken from the sprite when possible.
func _body_box() -> Rect2:
	if target_sprite == null or not is_instance_valid(target_sprite):
		return FALLBACK_BOX
	var frame := _frame_size()
	var to_local: Transform2D = get_global_transform().affine_inverse() * target_sprite.get_global_transform()
	var half := frame * 0.5
	var a: Vector2 = to_local * -half
	var b: Vector2 = to_local * Vector2(half.x, -half.y)
	var c: Vector2 = to_local * half
	var d: Vector2 = to_local * Vector2(-half.x, half.y)
	var min_x := minf(minf(a.x, b.x), minf(c.x, d.x))
	var max_x := maxf(maxf(a.x, b.x), maxf(c.x, d.x))
	var min_y := minf(minf(a.y, b.y), minf(c.y, d.y))
	var max_y := maxf(maxf(a.y, b.y), maxf(c.y, d.y))
	return Rect2(min_x, min_y, max_x - min_x, max_y - min_y)


## Size of the frame being drawn, centred on the sprite's origin.
func _frame_size() -> Vector2:
	var animated := target_sprite as AnimatedSprite2D
	if animated != null and animated.sprite_frames != null:
		var texture := animated.sprite_frames.get_frame_texture(animated.animation, animated.frame)
		if texture != null:
			return texture.get_size()
	var plain := target_sprite as Sprite2D
	if plain != null and plain.texture != null:
		return plain.texture.get_size()
	return Vector2(24.0, 52.0)


func _step(delta: float) -> void:
	if not _live:
		_step_particles(delta)
		return
	var box := _body_box()
	var rate := 60.0 * delta
	if _rng.randf() < 0.07 * rate:
		_drops.append({
			"x": _rng.randf_range(box.position.x, box.end.x),
			"y": lerpf(box.position.y, box.end.y, _rng.randf_range(0.35, 0.95)),
			"vx": _rng.randf_range(-10.0, 10.0),
			"vy": _rng.randf_range(0.0, 30.0),
			"life": 1.4,
		})
	if _rng.randf() < 0.06 * rate:
		_bubbles.append({
			"x": _rng.randf_range(box.position.x, box.end.x),
			"y": lerpf(box.position.y, box.end.y, _rng.randf_range(0.1, 0.8)),
			"vx": _rng.randf_range(-14.0, 14.0),
			"vy": -_rng.randf_range(20.0, 46.0),
			"life": _rng.randf_range(0.4, 0.8),
			"max": 0.8,
			"r": 1.6 if _rng.randf() < 0.3 else 1.1,
		})
	if _rng.randf() < 0.07 * rate:
		_gas.append({
			"x": _rng.randf_range(box.position.x, box.end.x),
			"y": lerpf(box.position.y, box.end.y, _rng.randf_range(0.0, 0.35)),
			"vx": _rng.randf_range(-10.0, 10.0),
			"vy": -_rng.randf_range(26.0, 44.0),
			"r0": _rng.randf_range(1.5, 2.5),
			"r1": _rng.randf_range(3.0, 5.0),
			"life": _rng.randf_range(1.2, 1.8),
			"seed": _rng.randf() * 100.0,
		})
	_step_particles(delta)


func _step_particles(delta: float) -> void:
	for i in range(_drops.size() - 1, -1, -1):
		var drop: Dictionary = _drops[i]
		drop["life"] = float(drop["life"]) - delta
		drop["vy"] = float(drop["vy"]) + GRAVITY * 0.7 * delta
		drop["x"] = float(drop["x"]) + float(drop["vx"]) * delta
		drop["y"] = float(drop["y"]) + float(drop["vy"]) * delta
		if float(drop["life"]) <= 0.0:
			_drops.remove_at(i)
	for i in range(_bubbles.size() - 1, -1, -1):
		var bubble: Dictionary = _bubbles[i]
		bubble["life"] = float(bubble["life"]) - delta
		bubble["vy"] = float(bubble["vy"]) - float(bubble["vy"]) * 0.6 * delta
		bubble["x"] = float(bubble["x"]) + float(bubble["vx"]) * delta
		bubble["y"] = float(bubble["y"]) + float(bubble["vy"]) * delta
		if float(bubble["life"]) <= 0.0:
			_bubbles.remove_at(i)
	for i in range(_gas.size() - 1, -1, -1):
		var puff: Dictionary = _gas[i]
		puff["life"] = float(puff["life"]) - delta
		puff["x"] = float(puff["x"]) + float(puff["vx"]) * delta
		puff["y"] = float(puff["y"]) + float(puff["vy"]) * delta
		if float(puff["life"]) <= 0.0:
			_gas.remove_at(i)


# ==============================================================================
# DRAWING
# ==============================================================================

## Damp ground under the body, dithered like the recipe's stain.
func _draw_stain(box: Rect2) -> void:
	var level := _level()
	if level <= 0.01:
		return
	var centre := box.position.x + box.size.x * 0.5
	var width := 6.0 + 8.0 * _smooth(0.0, 3.0, _time)
	var x := floorf(centre - width)
	while x <= centre + width:
		if _hashf(roundi(x), 43) < 1.15 - absf(x - centre) / maxf(1.0, width):
			var tone := TONES[4] if _hashf(roundi(x), 44) < 0.5 else TONES[5]
			_plot(x, box.end.y, tone, 0.85 * maxf(level, 0.3))
		x += 1.0


## Green band sweeping up over the silhouette, plus the gas glow.
func _draw_band(box: Rect2) -> void:
	var level := _level()
	if level <= 0.01:
		return
	var image := _band_texture(box)
	if image == null or image.is_empty():
		# No silhouette to sample: a soft column of green over the box.
		var y := floorf(box.position.y)
		while y <= box.end.y:
			var u := (box.end.y - y) / maxf(1.0, box.size.y)
			var band := exp(-pow((u - _band_position()) / 0.13, 2.0))
			var x := floorf(box.position.x)
			while x <= box.end.x:
				_blend(x, y, TONES[1] if band > 0.5 else TONES[2], level * (0.07 + 0.24 * band))
				x += 2.0
			y += 2.0
		return
	var to_sprite: Transform2D = target_sprite.get_global_transform().affine_inverse() * get_global_transform()
	var texture_size := image.get_size()
	var y := floorf(box.position.y)
	while y <= box.end.y:
		var u := (box.end.y - y) / maxf(1.0, box.size.y)
		var band := exp(-pow((u - _band_position()) / 0.13, 2.0))
		var x := floorf(box.position.x)
		while x <= box.end.x:
			# Aura pixel -> sprite pixel -> texture pixel (centred frames).
			var at: Vector2 = to_sprite * Vector2(x + 0.5, y + 0.5) + texture_size * 0.5
			var px := floori(at.x)
			var py := floori(at.y)
			if px >= 0 and py >= 0 and px < texture_size.x and py < texture_size.y:
				if image.get_pixel(px, py).a > 0.35:
					_blend(x, y, TONES[1] if band > 0.5 else TONES[2], level * (0.08 + 0.3 * band))
			x += 1.0
		y += 1.0


## Where the band is (0 at the feet, 1 at the head), looping like the recipe.
func _band_position() -> float:
	return fmod(_time * 0.9, 1.15) / 0.95


## Cached image of the frame being drawn, so the band does not re-read it every
## frame. Returns null when the sprite cannot provide one (Sprite2D with an
## atlas, a missing animation...): the caller then falls back to the box.
func _band_texture(_box: Rect2) -> Image:
	if target_sprite == null or not is_instance_valid(target_sprite):
		return null
	var animated := target_sprite as AnimatedSprite2D
	if animated != null:
		if animated.sprite_frames == null or not animated.sprite_frames.has_animation(animated.animation):
			return null
		if animated.frame == _band_frame and animated.animation == _band_animation and _band_image != null:
			return _band_image
		var texture := animated.sprite_frames.get_frame_texture(animated.animation, animated.frame)
		_band_frame = animated.frame
		_band_animation = animated.animation
		_band_image = texture.get_image() if texture != null else null
		return _band_image
	var plain := target_sprite as Sprite2D
	if plain != null and plain.texture != null:
		if _band_image == null:
			_band_image = plain.texture.get_image()
		return _band_image
	return null


func _draw_gas() -> void:
	for i in _gas.size():
		var puff: Dictionary = _gas[i]
		var level := clampf(float(puff["life"]) / maxf(0.001, float(puff["life"]) + 1.0), 0.0, 1.0)
		var r := float(puff["r1"]) + (float(puff["r0"]) - float(puff["r1"])) * level
		var fade := _smooth(0.0, 0.2, _time - (_stopped_at if not _live else 0.0)) * minf(1.0, float(puff["life"]))
		if not _live:
			fade *= 0.0
		if fade <= 0.02:
			continue
		var tone := TONES[3] if _hashf(i, 71) < 0.5 else TONES[4]
		_alpha_disc(float(puff["x"]), float(puff["y"]), r, tone, fade * 0.22)
		_alpha_disc(float(puff["x"]), float(puff["y"]), r * 0.6, tone.lightened(0.15), fade * 0.2)


func _draw_bubbles() -> void:
	for bubble in _bubbles:
		var r := float(bubble["r"])
		var cx := float(bubble["x"])
		var cy := float(bubble["y"])
		var y := floorf(cy - r)
		while y <= cy + r:
			var x := floorf(cx - r)
			while x <= cx + r:
				var dx := x + 0.5 - cx
				var dy := y + 0.5 - cy
				var dist := sqrt(dx * dx + dy * dy)
				if dist <= r + 0.4:
					if dist > r - 0.6:
						_plot(x, y, TONES[1] if (dx < 0.0 and dy < 0.0) else TONES[3], 1.0)
					else:
						_blend(x, y, TONES[2], 0.35)
				x += 1.0
			y += 1.0
		_plot(cx - r * 0.4, cy - r * 0.6, Color.WHITE, 1.0)


func _draw_drops() -> void:
	for drop in _drops:
		var fade := minf(1.0, float(drop["life"]) / 0.3) * 0.85
		_plot(float(drop["x"]), float(drop["y"]), TONES[2], fade)


## 0 when it just started, 1 at full strength, fading out after `stop()`.
func _level() -> float:
	var fade_out := 0.0 if _live else _smooth(_stopped_at, _stopped_at + 0.7, _time)
	return _smooth(0.0, 0.4, _time) * (1.0 - fade_out)


# ==============================================================================
# PIXEL CANVAS
# ==============================================================================

func _plot(world_x: float, world_y: float, colour: Color, alpha: float) -> void:
	_blend_cell(floori(world_x - _origin.x), floori(world_y - _origin.y), colour, alpha)


func _blend(world_x: float, world_y: float, colour: Color, alpha: float) -> void:
	_blend_cell(floori(world_x - _origin.x), floori(world_y - _origin.y), colour, alpha)


func _alpha_disc(world_x: float, world_y: float, radius: float, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or radius <= 0.0:
		return
	var cx := world_x - _origin.x
	var cy := world_y - _origin.y
	var r2 := radius * radius
	var y := floorf(cy - radius)
	while y <= ceilf(cy + radius):
		var dy := y + 0.5 - cy
		var x := floorf(cx - radius)
		while x <= ceilf(cx + radius):
			var dx := x + 0.5 - cx
			if dx * dx + dy * dy <= r2:
				_blend_cell(int(x), int(y), colour, alpha)
			x += 1.0
		y += 1.0


func _blend_cell(x: int, y: int, colour: Color, alpha: float) -> void:
	if alpha <= 0.01 or x < 0 or y < 0 or x >= CANVAS_SIZE.x or y >= CANVAS_SIZE.y:
		return
	if alpha >= 1.0:
		_image.set_pixel(x, y, colour)
		return
	var dst := _image.get_pixel(x, y)
	var out_a := alpha + dst.a * (1.0 - alpha)
	if out_a <= 0.0:
		return
	var k := alpha / out_a
	_image.set_pixel(x, y, Color(
		colour.r * k + dst.r * (1.0 - k),
		colour.g * k + dst.g * (1.0 - k),
		colour.b * k + dst.b * (1.0 - k),
		out_a))


# ==============================================================================
# HELPERS
# ==============================================================================

func _hashf(n: int, k: int = 0) -> float:
	var v := (n + 1 + k * 7919) * 2654435761
	return float(absi(v) % 100000) / 100000.0


func _smooth(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	var t := (x - a) / (b - a)
	return t * t * (3.0 - 2.0 * t)
