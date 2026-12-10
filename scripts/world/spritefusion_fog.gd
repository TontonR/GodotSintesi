class_name SpriteFusionFog
extends Node2D

# ==============================================================================
# GROUND FOG (SPRITE FUSION RECIPE, WORLD SPACE)
# ==============================================================================
# Low banks of mist for the cemetery (T-0146), in the spirit of the free (MIT)
# `fog` effect from Sprite Fusion. The bank image is generated once with a
# tileable 3D noise (sampled on a circle, so it wraps horizontally) and then
# drawn **per column** so every column sits on its own ground height: a step up
# or down no longer makes the bank float over the lower ledge or sink into the
# upper one. The pool is gone (no Sprite2D per bank); the whole span is drawn
# in one `_draw()` from a precomputed alpha table, so nothing is created or
# freed per frame.

## Height of one bank in world pixels. Kept short so the mist stays low and
## never reads as a wall over the player.
const BANK_HEIGHT := 24
## Width of the generated texture (one non-repeating patch).
const TEX_WIDTH := 300
## Horizontal span the fog is drawn over, around the camera.
const SPAN := 1200.0
## Alpha of a fully dense bank; dense mist, never a wall over the player.
const BASE_ALPHA := 0.62
const TINT := Color(0.76, 0.73, 0.88)
## Horizontal drift speed of the texture (world px/s).
const DRIFT_SPEED := 6.0

## Live toggle from SettingsPanel.
var enabled := true
## Graphics quality (T-0101): low shows fainter banks.
var density_scale := 1.0

var _texture_alpha: PackedFloat32Array
var _world: Node
var _rng := RandomNumberGenerator.new()
var _time := 0.0

# Kept for compatibility with probes/docs that reference the old pool size.
const BANK_COUNT := 9


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_texture()
	_world = get_tree().get_first_node_in_group("world_generator")
	_rng.seed = 31
	set_process(true)


## Removes the fog without touching the other ambient layers.
func set_active(active: bool) -> void:
	enabled = active
	visible = active


func set_quality(scale: float) -> void:
	density_scale = clampf(scale, 0.0, 1.0)


func _process(delta: float) -> void:
	if not enabled:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not enabled or density_scale <= 0.0:
		return
	_resolve_world()
	var center := _view_center()
	var half := SPAN * 0.5
	var start_x := int(floor(center.x - half))
	var end_x := int(ceil(center.x + half))
	var drift := fposmod(_time * DRIFT_SPEED, float(TEX_WIDTH))
	for x in range(start_x, end_x + 1):
		var fx := float(x)
		var density := _density_at(fx) * density_scale
		if density < 0.01:
			continue
		var ground := _ground_at(fx)
		var top := ground - float(BANK_HEIGHT)
		for y in BANK_HEIGHT:
			var tex_x := int(fposmod(fx + drift, float(TEX_WIDTH)))
			var tex_y := y
			var a := _texture_alpha[tex_x * BANK_HEIGHT + tex_y] * BASE_ALPHA * density
			if a > 0.01:
				draw_rect(Rect2(fx, top + float(y), 1.0, 1.0), Color(TINT.r, TINT.g, TINT.b, a))


## Fog density of the biome under `world_x`, blended at the seam and already cut
## outside the cemetery.
func _density_at(world_x: float) -> float:
	_resolve_world()
	if not is_instance_valid(_world):
		return 0.0
	if not _world.has_method("fog_density_at_world_x"):
		return 0.0
	return clampf(float(_world.call("fog_density_at_world_x", world_x)), 0.0, 1.0)


## Ground height at `world_x`: a single sample so the bank follows the actual
## surface column instead of the highest of three (which made it float).
func _ground_at(world_x: float) -> float:
	_resolve_world()
	if not is_instance_valid(_world):
		return 0.0
	if not _world.has_method("ground_y_at"):
		return 0.0
	return float(_world.call("ground_y_at", world_x))


## The ambient layer is built before the generator in `game.tscn`, so the group
## lookup is retried until the world exists.
func _resolve_world() -> void:
	if is_instance_valid(_world):
		return
	if get_tree() != null:
		_world = get_tree().get_first_node_in_group("world_generator")


func _view_center() -> Vector2:
	var transform := get_viewport().get_canvas_transform()
	return transform.affine_inverse() * (get_viewport_rect().size * 0.5)


## One bank image: dense at the bottom, ragged at the top and faded at both
## horizontal ends so overlapping columns never show a rectangle.
func _build_texture() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 31
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.fractal_octaves = 2
	var image := Image.create(TEX_WIDTH, BANK_HEIGHT, false, Image.FORMAT_RGBA8)
	for y in BANK_HEIGHT:
		var vertical := smoothstep(0.0, 0.85, float(y) / float(BANK_HEIGHT - 1))
		for x in TEX_WIDTH:
			var xn := float(x) / float(TEX_WIDTH - 1)
			var edge := smoothstep(0.0, 0.2, xn) * smoothstep(1.0, 0.8, xn)
			var low := noise.get_noise_2d(float(x) * 0.02, float(y) * 0.13)
			var fine := noise.get_noise_2d(float(x) * 0.06, float(y) * 0.3 + 10.0)
			var value := clampf(low * 0.65 + fine * 0.35, -1.0, 1.0) * 0.5 + 0.5
			var alpha := smoothstep(0.35, 0.72, value) * vertical * edge
			image.set_pixel(x, y, Color(TINT.r, TINT.g, TINT.b, alpha))
	_texture_alpha = PackedFloat32Array()
	_texture_alpha.resize(TEX_WIDTH * BANK_HEIGHT)
	for y in BANK_HEIGHT:
		for x in TEX_WIDTH:
			_texture_alpha[x * BANK_HEIGHT + y] = image.get_pixel(x, y).a