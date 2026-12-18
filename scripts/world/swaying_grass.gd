class_name SwayingGrass
extends Node2D

# ==============================================================================
# SWAYING GRASS — T-0182 / T-0183
# ==============================================================================
# Free (MIT) `grass` layer from Sprite Fusion's fireflies recipe:
#   https://www.spritefusion.com/pixel-art-vfx/fireflies
# (source in assets/vfx/spritefusion/fireflies.ts). Since T-0183 it lives on
# its own node so it shows over the whole overworld, day and night and in every
# biome; it hides only while the castle/dungeon unloads the world.
#
# Blades are procedural and indexed by world x (no stored nodes, no particles),
# so they stay put while walking. The player's body pushes the blades aside
# with a damped spring: they bend away and flatten while walked through, then
# spring back when the player leaves.

## Recipe grass: dark forest greens, lightest tip last (#0d1a12, #15281a,
## #1f3a22, #2e5230). Used when there is no biome to ask.
const GRASS: Array[Color] = [
	Color(0.051, 0.102, 0.071),
	Color(0.082, 0.157, 0.102),
	Color(0.122, 0.227, 0.133),
	Color(0.180, 0.322, 0.188),
]
## Brightness ramp applied to the biome's blended grass tint for the four
## recipe tones (dark base to lighter tip). Keeps the blades darker than the
## ground while taking the meadow, red forest, snow, desert or cemetery hue.
const GRASS_SHADES: Array[float] = [0.16, 0.24, 0.34, 0.46]
## World px between two blades and cull margin around the view.
const GRASS_SPACING := 1.6
const GRASS_MARGIN := 32.0
const TILE_SIZE := 16.0
## Player push: horizontal reach, maximum bend, spring stiffness and damping.
const PUSH_RADIUS := 22.0
const PUSH_BEND := 10.0
const PUSH_SPRING := 140.0
const PUSH_DAMPING := 16.0
## Vertical tolerance between the player's feet and the blade's ground.
const PUSH_FEET_TOLERANCE := 24.0

var _world: Node
var _player: Node2D
var _player_timer := 0.0
var _last_player_pos := Vector2.ZERO
var _view := Rect2()
var _time := 0.0
## Blade index -> Vector2(horizontal bend px, bend velocity). Only blades near
## the player (or springing back) live here.
var _bend: Dictionary = {}


func _ready() -> void:
	z_index = 0
	_view = _compute_view()


func _process(delta: float) -> void:
	_time += delta
	_player_timer -= delta
	if _player_timer <= 0.0 or _player == null or not is_instance_valid(_player):
		_player_timer = 0.2
		var found := get_tree().get_first_node_in_group("player") as Node2D
		if found != _player:
			_player = found
			if _player != null:
				_last_player_pos = _player.global_position
	if _world == null or not is_instance_valid(_world):
		_world = _find_sibling("biome_at_world_x")
	var unloaded := _world != null and _world.has_method("is_unloaded") and bool(_world.call("is_unloaded"))
	# Optional ambient FX follow Graphics quality (T-0190): hidden in Low (T-0191).
	var low_quality := GameSettings.get_instance().quality == GameSettings.Quality.LOW
	visible = not unloaded and not low_quality
	if not visible:
		_bend.clear()
		return
	_view = _compute_view()
	_update_bend(delta)
	queue_redraw()


func _find_sibling(method: String) -> Node:
	var parent := get_parent()
	if parent == null:
		return null
	for child in parent.get_children():
		if child != self and child.has_method(method):
			return child
	return null


## Visible world rect, divided by the camera zoom like the other ambient FX.
func _compute_view() -> Rect2:
	var size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return Rect2(Vector2.ZERO, size)
	var span := size
	if camera.zoom.x > 0.0 and camera.zoom.y > 0.0:
		span = size / camera.zoom
	return Rect2(camera.get_screen_center_position() - span * 0.5, span)


func _ground_y(x: float) -> float:
	if _world != null and is_instance_valid(_world) and _world.has_method("ground_y_at"):
		var y := float(_world.call("ground_y_at", x))
		if not is_nan(y):
			return y
	if _player != null and is_instance_valid(_player):
		return _player.global_position.y + 27.0
	return _view.end.y - _view.size.y * 0.15


func _blade_x(index: int) -> float:
	return float(index) * GRASS_SPACING + _hash(index, 1) * 1.5


## Damped spring for every blade that is bent or being touched right now.
func _update_bend(delta: float) -> void:
	var dt := minf(delta, 0.05)
	var targets := _player_targets(delta)
	var keys := _bend.keys()
	for index in targets.keys():
		if not _bend.has(index):
			keys.append(index)
	for index in keys:
		var state: Vector2 = _bend.get(index, Vector2.ZERO)
		var target: float = float(targets.get(index, 0.0))
		var velocity := state.y + (target - state.x) * PUSH_SPRING * dt
		velocity *= maxf(0.0, 1.0 - PUSH_DAMPING * dt)
		var offset := state.x + velocity * dt
		if absf(offset) < 0.02 and absf(velocity) < 0.02 and absf(target) < 0.01:
			_bend.erase(index)
		else:
			_bend[index] = Vector2(offset, velocity)


## Blades under the player part away from their feet; walking faster pushes
## them harder. Only blades on the player's own ground level are touched.
func _player_targets(delta: float) -> Dictionary:
	var targets := {}
	if _player == null or not is_instance_valid(_player):
		return targets
	var px := _player.global_position.x
	var feet := _player.global_position.y + 27.0
	var velocity := Vector2.ZERO
	if _player is CharacterBody2D:
		velocity = (_player as CharacterBody2D).velocity
	if velocity.length() < 1.0 and delta > 0.0:
		velocity = (_player.global_position - _last_player_pos) / delta
	_last_player_pos = _player.global_position
	var speed := clampf(absf(velocity.x) / 80.0, 0.0, 1.0)
	var first := floori((px - PUSH_RADIUS) / GRASS_SPACING) - 1
	var last := ceili((px + PUSH_RADIUS) / GRASS_SPACING) + 1
	for index in range(first, last + 1):
		var bx := _blade_x(index)
		var dist := absf(bx - px)
		if dist >= PUSH_RADIUS:
			continue
		if absf(floorf(_ground_y(bx)) - feet) > PUSH_FEET_TOLERANCE:
			continue
		var falloff := 1.0 - dist / PUSH_RADIUS
		falloff = falloff * falloff * (3.0 - 2.0 * falloff)
		var side := signf(bx - px)
		if absf(bx - px) < 0.5:
			side = signf(velocity.x)
			if side == 0.0:
				side = 1.0
		targets[index] = side * PUSH_BEND * falloff * (0.35 + 0.65 * speed)
	return targets


func _draw() -> void:
	if _view.size.x <= 0.0:
		return
	var x0 := _view.position.x - GRASS_MARGIN
	var x1 := _view.end.x + GRASS_MARGIN
	var first := floori(x0 / GRASS_SPACING) - 1
	var last := ceili(x1 / GRASS_SPACING) + 1
	var last_tile := 2147483647
	var ground := 0.0
	var tint := Color(0, 0, 0, 0)
	for index in range(first, last + 1):
		var bx := _blade_x(index)
		if bx < x0 or bx > x1:
			continue
		var tile_x := floori(bx / TILE_SIZE)
		if tile_x != last_tile:
			last_tile = tile_x
			ground = floorf(_ground_y(bx))
			tint = _biome_grass_tint(bx)
		var height := 2 + floori(_hash(index, 2) * 6.0)
		if _hash(index, 3) < 0.15:
			height += 4
		var tone := floori(_hash(index, 4) * 3.0)
		var light_tone := mini(3, tone + 1)
		var base_color := GRASS[tone]
		var tip_color := GRASS[light_tone]
		if tint.a > 0.0:
			base_color = tint.darkened(1.0 - GRASS_SHADES[tone])
			tip_color = tint.darkened(1.0 - GRASS_SHADES[light_tone])
		var bend := 0.0
		if _bend.has(index):
			var state: Vector2 = _bend[index]
			bend = state.x
		var press := clampf(absf(bend) / PUSH_BEND, 0.0, 1.0)
		var draw_h := maxi(1, roundi(float(height) * (1.0 - 0.4 * press)))
		var sway := _noise(_time * 0.7 + bx * 0.04, 9) * 1.6 + bend
		for row in draw_h:
			var u := float(row) / float(height)
			var px := floorf(bx + sway * u * u)
			var py := ground - 1.0 - float(row)
			draw_rect(Rect2(px, py, 1.0, 1.0), tip_color if row == draw_h - 1 else base_color)


## Blended grass tint of the biome under `x`; transparent = no world, keep the
## recipe greens.
func _biome_grass_tint(x: float) -> Color:
	if _world == null or not is_instance_valid(_world):
		return Color(0, 0, 0, 0)
	if not _world.has_method("biome_color_at_world_x"):
		return Color(0, 0, 0, 0)
	var color: Color = _world.call("biome_color_at_world_x", x, "grass")
	return color if color.a > 0.0 else Color(0, 0, 0, 0)


func _hash(n: int, k: int = 0) -> float:
	var value := (n + 1 + k * 7919) * 2654435761
	value &= 0xFFFFFFFF
	return float(value % 100000) / 100000.0


func _noise(x: float, s: int = 0) -> float:
	var i := floori(x)
	var f := x - float(i)
	var u := f * f * (3.0 - 2.0 * f)
	var a := _hash(i, s)
	var b := _hash(i + 1, s)
	return a * 2.0 - 1.0 + (b - a) * 2.0 * u
