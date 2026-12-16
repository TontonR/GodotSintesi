class_name Fireflies
extends Node2D

# ==============================================================================
# FIREFLIES (NIGHT OVER THE FORESTS) — T-0147
# ==============================================================================
# Free (MIT) `fireflies` recipe from Sprite Fusion:
#   https://www.spritefusion.com/pixel-art-vfx/fireflies
# (source in assets/vfx/spritefusion/fireflies.ts). A fixed pool of warm dots
# that blink, drift in slow curves a few pixels above the ground and keep a
# short trail. Since 2026-12-16 (T-0182) the recipe's swaying grass is ported
# too: blades along the real terrain that sway with the recipe's noise. Both
# only exist at night, only over the biomes in `forest_biomes`, fade with the
# cycle's own night factor and never show inside the castle or the dungeon,
# where the world generator is unloaded.
#
# The pool is world space (one node, `_draw()`), so it costs the same as the
# stars: no particles, no nodes per firefly and nothing to recycle but the
# positions that leave the view. The grass is a child with an absolute z of 0
# so it stays behind the player and entities while the fireflies draw at z 5.

const COUNT := 26
## The recipe's own three tones: core, glow and the dim trail.
const CORE := Color(0.98, 1.0, 0.745)
const GLOW := Color(0.784, 1.0, 0.353)
const DIM := Color(0.435, 0.561, 0.165)
## Fireflies live between these two heights above the ground (px).
const GROUND_NEAR := 8.0
const GROUND_FAR := 74.0
const TRAIL_STEP := 0.06
const TRAIL_LENGTH := 4
const VIEW_MARGIN := 24.0
const REFRESH_SECONDS := 0.25
## How fast they wander to the side (px/s).
const DRIFT := 3.0
## Recipe grass: dark forest greens, lightest tip last (#0d1a12, #15281a,
## #1f3a22, #2e5230).
const GRASS: Array[Color] = [
	Color(0.051, 0.102, 0.071),
	Color(0.082, 0.157, 0.102),
	Color(0.122, 0.227, 0.133),
	Color(0.180, 0.322, 0.188),
]
## World px between two blades and cull margin around the view.
const GRASS_SPACING := 1.6
const GRASS_MARGIN := 32.0
const TILE_SIZE := 16.0

## Pool size multiplier, like the ambient layers.
@export_range(0.2, 2.0, 0.05) var density: float = 1.0
## Biomes that get fireflies (the recipe asks for forests; the cemetery keeps
## its fog and has none).
@export var forest_biomes: PackedStringArray = ["Red Forest", "Meadow"]
## Fixed seed: the same night looks the same.
@export var rng_seed: int = 7

var _flies: Array[Dictionary] = []
var _view := Rect2()
var _world: Node
var _cycle: Node
var _level := 0.0
var _time := 0.0
var _timer := 0.0
var _rng := RandomNumberGenerator.new()
var _started := false
var _grass: GrassLayer
var _grass_view := Rect2()


## The recipe's grass sits on the ground under the fireflies; its absolute z 0
## keeps it behind the player and entities even though the parent draws on top.
class GrassLayer extends Node2D:
	var draw_callback: Callable

	func _draw() -> void:
		draw_callback.call(self)


func _ready() -> void:
	z_index = 5
	_rng.seed = rng_seed
	_view = _compute_view()
	var quality := 1.0
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and settings.has_method("particle_scale"):
		quality = float(settings.call("particle_scale"))
	var total := maxi(4, roundi(COUNT * density * quality))
	for _index in total:
		_flies.append(_new_fly())
	_grass = GrassLayer.new()
	_grass.name = "Grass"
	_grass.draw_callback = _draw_grass
	_grass.z_as_relative = false
	_grass.z_index = 0
	add_child(_grass)
	visible = false
	_started = true


func _process(delta: float) -> void:
	_time += delta
	_timer -= delta
	if _timer <= 0.0:
		_timer = REFRESH_SECONDS
		_refresh_targets()
	_update_level(delta)
	if not visible:
		return
	_grass_view = _compute_view()
	for fly in _flies:
		_step_fly(fly, delta)
	queue_redraw()
	_grass.queue_redraw()


## Night factor of the cycle, gated by the biome under the camera and by the
## VFX toggle. Everything is looked up lazily: the world, the cycle and the
## settings appear in different orders depending on the scene.
func _refresh_targets() -> void:
	if _world == null or not is_instance_valid(_world):
		_world = _find_sibling("biome_at_world_x")
	if _cycle == null or not is_instance_valid(_cycle):
		_cycle = _find_sibling("night_factor")
	_view = _compute_view()
	# The pool must follow the camera: anything that left the view is re-seeded
	# on the new side, so walking never leaves the screen without fireflies.
	for fly in _flies:
		var home: Vector2 = fly["home"]
		if not _view.grow(VIEW_MARGIN).has_point(home):
			_seed_fly(fly)


## Visible world rect. The camera's zoom is divided out, so the same code works
## with the game's camera and with a zoomed probe.
func _compute_view() -> Rect2:
	var size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return Rect2(Vector2.ZERO, size)
	var span := size
	if camera.zoom.x > 0.0 and camera.zoom.y > 0.0:
		span = size / camera.zoom
	return Rect2(camera.get_screen_center_position() - span * 0.5, span)


func _update_level(delta: float) -> void:
	var target := 0.0
	var settings := get_node_or_null("/root/VfxSettings")
	var allowed := true
	if settings != null and settings.get("fireflies_enabled") != null:
		allowed = bool(settings.get("fireflies_enabled"))
	if allowed and _cycle != null and is_instance_valid(_cycle):
		var night := float(_cycle.call("night_factor"))
		if night > 0.01:
			target = night * _biome_share()
	_level = move_toward(_level, target, delta * 4.0)
	modulate.a = _level
	visible = _level > 0.02


## 0..1 for "the camera is over a forest", blended across the biome window.
func _biome_share() -> float:
	if _world == null or not is_instance_valid(_world):
		# No world at all (probes): the effect is free to run.
		return 1.0
	if _world.has_method("is_unloaded") and bool(_world.call("is_unloaded")):
		return 0.0
	var centre := _view.get_center().x
	if not _world.has_method("biome_at_world_x"):
		return 1.0
	var biome = _world.call("biome_at_world_x", centre)
	if biome == null:
		return 0.0
	if not forest_biomes.has(String(biome.display_name)):
		return 0.0
	# Smooth share of that ambient inside the biome window (0 at the border with
	# snow or sand), so the fireflies fade instead of switching.
	var ambient := String(biome.ambient)
	if _world.has_method("ambient_amount_at_world_x"):
		return clampf(float(_world.call("ambient_amount_at_world_x", centre, ambient)), 0.0, 1.0)
	return 1.0


func _find_sibling(method: String) -> Node:
	var parent := get_parent()
	if parent == null:
		return null
	for child in parent.get_children():
		if child != self and child.has_method(method):
			return child
	return null


func _new_fly() -> Dictionary:
	var fly := {
		"home": Vector2.ZERO,
		"amp": Vector2(_rng.randf_range(5.0, 16.0), _rng.randf_range(2.0, 9.0)),
		"phase": _rng.randf() * TAU,
		"rate": _rng.randf_range(0.35, 0.7),
		"blink": _rng.randf_range(2.2, 3.6),
		"size": 2 if _rng.randf() < 0.35 else 1,
		"trail": [] as Array[Vector2],
		"trail_t": 0.0,
	}
	_seed_fly(fly)
	return fly


func _seed_fly(fly: Dictionary) -> void:
	var x := _rng.randf_range(_view.position.x, _view.end.x)
	var ground := _ground_y(x)
	fly["home"] = Vector2(x, ground - _rng.randf_range(GROUND_NEAR, GROUND_FAR))
	fly["phase"] = _rng.randf() * TAU
	fly["trail"] = [] as Array[Vector2]


func _ground_y(x: float) -> float:
	if _world != null and is_instance_valid(_world) and _world.has_method("ground_y_at"):
		var y := float(_world.call("ground_y_at", x))
		if not is_nan(y):
			return y
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		return player.global_position.y + 27.0
	return _view.end.y - _view.size.y * 0.15


func _step_fly(fly: Dictionary, delta: float) -> void:
	var home: Vector2 = fly["home"]
	home.x += DRIFT * delta
	if home.x > _view.end.x + VIEW_MARGIN:
		home.x = _view.position.x - VIEW_MARGIN
		_seed_fly(fly)
		return
	if absf(home.y - _ground_y(home.x)) < GROUND_NEAR:
		# The ground moved under it (a step, a chunk): lift it back up.
		fly["home"] = Vector2(home.x, home.y - GROUND_NEAR * 2.0)
		return
	fly["home"] = home
	fly["trail_t"] = float(fly["trail_t"]) - delta
	if float(fly["trail_t"]) <= 0.0:
		fly["trail_t"] = TRAIL_STEP
		var trail: Array[Vector2] = fly["trail"]
		trail.append(_position_of(fly))
		while trail.size() > TRAIL_LENGTH:
			trail.remove_at(0)


func _position_of(fly: Dictionary) -> Vector2:
	var home: Vector2 = fly["home"]
	var amp: Vector2 = fly["amp"]
	var phase := float(fly["phase"])
	var rate := float(fly["rate"])
	return home + Vector2(
		sin(_time * rate + phase) * amp.x,
		cos(_time * rate * 1.3 + phase * 1.7) * amp.y)


func _draw() -> void:
	for fly in _flies:
		var blink := maxf(0.0, sin(_time * float(fly["blink"]) + float(fly["phase"]) * 3.0))
		if blink <= 0.02:
			continue
		var side := int(fly["size"])
		var point := _position_of(fly).floor()
		var trail: Array[Vector2] = fly["trail"]
		for index in trail.size():
			draw_rect(Rect2(trail[index].floor(), Vector2.ONE), Color(DIM, blink * (0.18 + 0.16 * index)))
		# Two soft rings, then the core: 1–2 px, never enough to hide a sprite.
		draw_rect(Rect2(point - Vector2.ONE * 2.0, Vector2(side + 4.0, side + 4.0)), Color(GLOW, blink * 0.07))
		draw_rect(Rect2(point - Vector2.ONE, Vector2(side + 2.0, side + 2.0)), Color(GLOW, blink * 0.16))
		draw_rect(Rect2(point, Vector2(side, side)), Color(CORE, 0.35 + 0.65 * blink))


## Blades of the recipe's grass along the real ground, indexed by world x so
## they stay put while walking. All blades draw behind the actors; the recipe's
## "front" flag only chose its layer order.
func _draw_grass(layer: CanvasItem) -> void:
	if _grass_view.size.x <= 0.0:
		return
	var x0 := _grass_view.position.x - GRASS_MARGIN
	var x1 := _grass_view.end.x + GRASS_MARGIN
	var first := floori(x0 / GRASS_SPACING) - 1
	var last := ceili(x1 / GRASS_SPACING) + 1
	var last_tile := 2147483647
	var ground := 0.0
	for index in range(first, last + 1):
		var bx := float(index) * GRASS_SPACING + _hash(index, 1) * 1.5
		if bx < x0 or bx > x1:
			continue
		var tile_x := floori(bx / TILE_SIZE)
		if tile_x != last_tile:
			last_tile = tile_x
			ground = floorf(_ground_y(bx))
		var height := 2 + floori(_hash(index, 2) * 6.0)
		if _hash(index, 3) < 0.15:
			height += 4
		var tone := floori(_hash(index, 4) * 3.0)
		var base_color := GRASS[tone]
		var tip_color := GRASS[mini(3, tone + 1)]
		var sway := _noise(_time * 0.7 + bx * 0.04, 9) * 1.6
		for row in height:
			var u := float(row) / float(height)
			var px := floorf(bx + sway * u * u)
			var py := ground - 1.0 - float(row)
			layer.draw_rect(Rect2(px, py, 1.0, 1.0), tip_color if row == height - 1 else base_color)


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
