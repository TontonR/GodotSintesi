extends CanvasLayer

# ==============================================================================
# AMBIENT PARTICLES PER BIOME
# ==============================================================================
# Three world-space emitters: autumn leaves (red forest), snow (snow biome) and
# sand (desert, the snow recipe with sand tones; T-0115), all ported from Sprite
# Fusion's free MIT VFX library (T-0093). The layer
# copies the camera transform every frame, so the effects scroll with the world
# instead of following the player. There is no alpha crossfade: each emitter
# asks WorldGenerator.ambient_amount_at_world_x() for the biome amount of every
# visible tile and only spawns a particle there with that probability, so the
# particle count fades across the terrain transition (the snow cap has its own
# hard edge; see spritefusion_ambient.gd).

const VFX_SETTINGS_SCRIPT := preload("res://scripts/vfx_settings.gd")

var _leaves: SpriteFusionAmbient
var _snow: SpriteFusionAmbient
var _sand: SpriteFusionAmbient
## Low ground mist (T-0146): independent from the leaf rain, so the cemetery
## keeps its purple leaves and gets fog on top.
var _fog: SpriteFusionFog
## Slanted rain (T-0202): fifth emitter, independent from `ambient` and fog.
var _rain: SpriteFusionRain
var _vfx_settings: Node


func _ready() -> void:
	_leaves = _make_effect("leaves", "leaves", 1.0, 3)
	_snow = _make_effect("snow", "snow", 1.0, 7)
	_sand = _make_effect("sand", "sand", 1.0, 11)
	_fog = SpriteFusionFog.new()
	_fog.name = "fog"
	add_child(_fog)
	_rain = SpriteFusionRain.new()
	_rain.name = "rain"
	add_child(_rain)
	if _get_vfx_settings() != null:
		_vfx_settings.connect("changed", _apply_vfx_settings)
	_apply_vfx_settings()
	GameSettings.get_instance().quality_changed.connect(_apply_quality)
	_apply_quality()


## Graphics quality (T-0101): low halves the ambient spawn chance of both the
## climate emitters and the extra layer behind the terrain, which is where most
## of the particles live. Nothing is rebuilt, so toggling is instant.
func _apply_quality() -> void:
	var scale := GameSettings.get_instance().particle_scale()
	_leaves.spawn_chance = scale
	_snow.spawn_chance = scale
	_sand.spawn_chance = scale
	_fog.set_quality(scale)
	# Fog is a heavy screen-wide layer: low quality drops it completely.
	_fog.set_active(scale > 0.5)
	# Rain stays in low quality with half the drops and thinner mist (T-0202).
	_rain.set_quality(scale)
	var behind := get_node_or_null("../map/behind_leaves") as SpriteFusionAmbient
	if behind != null:
		behind.spawn_chance = scale


## Live toggles from SettingsPanel (T-0096): leaves can be removed entirely and
## the fancy motion (including the snow footprint compression) can be turned
## off without hiding the snow.
func _apply_vfx_settings() -> void:
	var vfx := _get_vfx_settings()
	if vfx == null:
		return
	var enhanced := bool(vfx.get("enhanced_vfx_physics"))
	_leaves.enhanced_physics = enhanced
	_snow.enhanced_physics = enhanced
	_sand.enhanced_physics = enhanced
	_snow.queue_redraw()
	_sand.queue_redraw()
	_leaves.set_active(bool(vfx.get("leaves_enabled")))


func _process(_delta: float) -> void:
	# World-space layer: children use world coordinates (T-0093 round 3).
	transform = get_viewport().get_canvas_transform()


## Resolves the settings singleton at runtime instead of relying on the autoload
## identifier. The fallback keeps the toggles working while the editor has not
## reloaded an externally edited `project.godot` (T-0096).
func _get_vfx_settings() -> Node:
	if is_instance_valid(_vfx_settings):
		return _vfx_settings
	var tree := get_tree()
	if tree == null:
		return null
	_vfx_settings = tree.root.get_node_or_null("VfxSettings")
	if _vfx_settings == null:
		_vfx_settings = VFX_SETTINGS_SCRIPT.new()
		_vfx_settings.name = "VfxSettings"
		tree.root.add_child(_vfx_settings)
	return _vfx_settings


## Creates one ambient effect as a child of this CanvasLayer.
func _make_effect(node_name: String, kind: String, density: float, seed: int) -> SpriteFusionAmbient:
	var ambient := SpriteFusionAmbient.new()
	ambient.name = node_name
	ambient.effect = kind
	ambient.density = density
	ambient.pixel_scale = 1.0
	ambient.rng_seed = seed
	add_child(ambient)
	return ambient
