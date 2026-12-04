class_name BiomeScreenFilter
extends CanvasLayer

# ==============================================================================
# BIOME SCREEN FILTER
# ==============================================================================
# Full-screen filter of the biome under the player (T-0115). The desert lays a
# warm haze and a one-pixel heat wobble; the snow biome cools the whole frame
# and pushes the screen edges a bit bluer. Both come from `Biome.screen_tint`,
# `screen_edge_color` and `screen_wobble`, blended over the same transition
# window as the terrain, so the filter fades in and out at the seam.
# The layer is 7 on purpose: above the weather (5) and below the HUD (10), so
# text and bars keep their own colours. It draws on a full-screen ColorRect with
# a screen-texture shader; the wobble is rounded to whole pixels so the
# nearest-neighbour pixel art never blurs.

const FILTER_SHADER := """
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 edge_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform float wobble = 0.0;

void fragment() {
	// Heat shimmer: two slow waves around one whole pixel, so the art stays crisp.
	vec2 uv = SCREEN_UV;
	float wave = sin(uv.y * 210.0 + TIME * 2.1) + 0.6 * sin(uv.y * 83.0 - TIME * 1.6);
	uv.x += round(wave * wobble * 0.75) * SCREEN_PIXEL_SIZE.x;
	vec3 color = texture(screen_tex, uv).rgb;
	// Warm/cold filter: a multiply, so the contrast of the scene survives.
	color = mix(color, color * tint.rgb, tint.a);
	// Border halo: more of `edge_color` the closer to the frame.
	vec2 centered = (SCREEN_UV - 0.5) * 2.0;
	centered.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float border = smoothstep(0.55, 1.25, length(centered));
	color = mix(color, edge_color.rgb, clamp(edge_color.a * border, 0.0, 1.0));
	COLOR = vec4(color, 1.0);
}
"""

## World generator that answers `screen_filter_at_world_x`.
@export var world_path: NodePath = ^"../map"

var _rect: ColorRect
var _material: ShaderMaterial
var _world: Node


func _ready() -> void:
	# Over the world and the weather, under the HUD (`UILayer` = 10).
	layer = 7
	_world = get_node_or_null(world_path)
	_rect = ColorRect.new()
	_rect.name = "Filter"
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = FILTER_SHADER
	_material.shader = shader
	_rect.material = _material
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.visible = false


func _process(_delta: float) -> void:
	if _world == null:
		_world = _find_world()
	if _world == null or not _world.has_method("screen_filter_at_world_x"):
		_apply(Color(1, 1, 1, 0), Color(0, 0, 0, 0), 0.0)
		return
	# Castle: the world is not on screen, so its biome must not tint the hall.
	if _world.has_method("is_unloaded") and bool(_world.call("is_unloaded")):
		_apply(Color(1, 1, 1, 0), Color(0, 0, 0, 0), 0.0)
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		_apply(Color(1, 1, 1, 0), Color(0, 0, 0, 0), 0.0)
		return
	var filter: Dictionary = _world.call("screen_filter_at_world_x", player.global_position.x)
	_apply(
		filter.get("tint", Color(1, 1, 1, 0)),
		filter.get("edge", Color(0, 0, 0, 0)),
		float(filter.get("wobble", 0.0))
	)


## Writes the blended parameters. Nothing to draw (all the old biomes, the
## castle or no player) hides the rect instead of drawing an identity frame.
func _apply(tint: Color, edge: Color, wobble: float) -> void:
	var off := tint.a <= 0.001 and edge.a <= 0.001 and wobble <= 0.001
	_rect.visible = not off
	if off:
		return
	_material.set_shader_parameter("tint", tint)
	_material.set_shader_parameter("edge_color", edge)
	_material.set_shader_parameter("wobble", wobble)


## Generator that exposes `screen_filter_at_world_x`. It looks it up by path and,
## if the name ever changes, scans the siblings for the method.
func _find_world() -> Node:
	var node := get_node_or_null(world_path)
	if node != null and node.has_method("screen_filter_at_world_x"):
		return node
	if get_parent() == null:
		return null
	for child in get_parent().get_children():
		if child.has_method("screen_filter_at_world_x"):
			return child
	return null
