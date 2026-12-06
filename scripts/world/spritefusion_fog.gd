class_name SpriteFusionFog
extends Node2D

# ==============================================================================
# GROUND FOG (SPRITE FUSION RECIPE, WORLD SPACE)
# ==============================================================================
# Low banks of mist for the cemetery (T-0146), in the spirit of the free (MIT)
# `fog` effect from Sprite Fusion: https://www.spritefusion.com/pixel-art-vfx/fog
# No external texture: the bank image is generated once with a tileable 3D
# noise (sampled on a circle, so it wraps horizontally) and then drawn by a
# fixed pool of sprites. Banks drift slowly, follow the ground height and fade
# with the biome's `fog_density`, so nothing appears outside the cemetery.
# The pool never grows: no node is created per frame.

## Banks alive at full quality; low quality shows fewer.
const BANK_COUNT := 9
## Height of one bank in world pixels (the texture is one bank wide).
const BANK_HEIGHT := 44
## Width of the generated texture (one non-repeating patch).
const TEX_WIDTH := 300
## Horizontal span the banks are recycled over, around the camera.
const SPAN := 1500.0
const DRIFT_MIN := 3.0
const DRIFT_MAX := 8.0
## Alpha of a fully dense bank; dense mist, never a wall over the player.
const BASE_ALPHA := 0.62
const TINT := Color(0.76, 0.73, 0.88)
## Seconds between ground and density samples of a bank.
const SAMPLE_SECONDS := 0.2

## Live toggle from SettingsPanel.
var enabled := true
## Graphics quality (T-0101): low shows fewer, fainter banks.
var density_scale := 1.0

var _sprites: Array[Sprite2D] = []
var _bank_x := PackedFloat32Array()
var _bank_speed := PackedFloat32Array()
var _bank_density := PackedFloat32Array()
var _bank_phase := PackedFloat32Array()
var _texture: ImageTexture
var _world: Node
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _sample_timer := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_texture()
	_world = get_tree().get_first_node_in_group("world_generator")
	for i in BANK_COUNT:
		var sprite := Sprite2D.new()
		sprite.name = "bank_%d" % i
		sprite.texture = _texture
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
		add_child(sprite)
		_sprites.append(sprite)
		_bank_x.append(_rng.randf_range(-SPAN * 0.5, SPAN * 0.5))
		_bank_speed.append(_rng.randf_range(DRIFT_MIN, DRIFT_MAX))
		_bank_density.append(0.0)
		_bank_phase.append(_rng.randf() * TAU)
	_apply_alpha()


## Removes the fog without touching the other ambient layers.
func set_active(active: bool) -> void:
	enabled = active
	visible = active


func set_quality(scale: float) -> void:
	density_scale = clampf(scale, 0.0, 1.0)
	_apply_alpha()


func _process(delta: float) -> void:
	if not enabled:
		return
	_time += delta
	_sample_timer -= delta
	var sample := _sample_timer <= 0.0
	if sample:
		_sample_timer = SAMPLE_SECONDS
	var center := _view_center()
	var half := SPAN * 0.5
	for i in _sprites.size():
		var sprite := _sprites[i]
		var x := _bank_x[i] + _bank_speed[i] * delta
		# Recycle around the camera instead of spawning new banks. The modulo
		# keeps every bank around the view even after a teleport.
		var span_start := center.x - half
		x = span_start + fposmod(x - span_start, SPAN)
		_bank_x[i] = x
		if sample:
			_bank_density[i] = _density_at(x)
		var ground := _ground_at(x)
		sprite.position = Vector2(x, ground - float(BANK_HEIGHT) + 3.0
			+ sin(_time * 0.35 + _bank_phase[i]) * 1.5)
		var alpha := BASE_ALPHA * _bank_density[i] * density_scale
		sprite.modulate.a = alpha
		sprite.visible = i < _active_banks() and alpha > 0.001


## Number of banks grows with quality: the pool is fixed, only the visible set
## changes.
func _active_banks() -> int:
	return clampi(roundi(float(BANK_COUNT) * density_scale), 4, BANK_COUNT)


func _apply_alpha() -> void:
	for i in _sprites.size():
		if i >= _active_banks():
			_sprites[i].visible = false


## Fog density of the biome under `world_x`, blended at the seam and already cut
## outside the cemetery.
func _density_at(world_x: float) -> float:
	_resolve_world()
	if not is_instance_valid(_world):
		return 0.0
	if not _world.has_method("fog_density_at_world_x"):
		return 0.0
	return clampf(float(_world.call("fog_density_at_world_x", world_x)), 0.0, 1.0)


## Lowest surface of the bank (the max of three samples) so it hugs steps
## instead of floating over a pit.
func _ground_at(world_x: float) -> float:
	_resolve_world()
	if not is_instance_valid(_world):
		return 0.0
	if not _world.has_method("ground_y_at"):
		return 0.0
	return maxf(
		float(_world.call("ground_y_at", world_x - 60.0)),
		maxf(
			float(_world.call("ground_y_at", world_x)),
			float(_world.call("ground_y_at", world_x + 60.0))
		)
	)


## The ambient layer is built before the generator in `game.tscn`, so the group
## lookup is retried until the world exists (`SpriteFusionAmbient` does the same).
func _resolve_world() -> void:
	if is_instance_valid(_world):
		return
	if get_tree() != null:
		_world = get_tree().get_first_node_in_group("world_generator")


func _view_center() -> Vector2:
	var transform := get_viewport().get_canvas_transform()
	return transform.affine_inverse() * (get_viewport_rect().size * 0.5)


## One bank image: dense at the bottom, ragged at the top and faded at both
## horizontal ends so overlapping banks never show a rectangle.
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
	_texture = ImageTexture.create_from_image(image)
