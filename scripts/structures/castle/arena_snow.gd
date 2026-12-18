class_name ArenaSnow
extends Node2D
## Snow blanket over the ice boss arena (T-0204): the top floor of a snow
## castle is snowed in. Static `_draw()` over world-space surfaces (the arena
## floor top and the tops of the side walls and door turrets), with drifting
## thickness, puffy clumps, small icicles hanging from the edge and sparkles.
## Drawn at z = -1, over `Walls` (-2) and under the player and enemies (0).

const SNOW_TOP := Color(0.98, 0.995, 1.0, 1.0)
const SNOW_MID := Color(0.87, 0.94, 1.0, 1.0)
const SNOW_SHADE := Color(0.66, 0.81, 0.96, 1.0)
const SPARKLE := Color(1.0, 1.0, 1.0, 0.95)

## Each Rect2 is a snow surface: `position` is its top line, `size.x` the
## length and `size.y` the base thickness in px.
var _surfaces: Array[Rect2] = []
var _salt: float = 1.0


## Called by the dungeon after the arena geometry is known.
func configure(surfaces: Array[Rect2], seed: int = 1) -> void:
	_surfaces = surfaces
	_salt = float(seed) * 0.001
	z_index = -1
	queue_redraw()


func _draw() -> void:
	for surface in _surfaces:
		_draw_cap(surface)


func _draw_cap(surface: Rect2) -> void:
	var x0 := surface.position.x
	var x1 := surface.end.x
	var length := x1 - x0
	if length <= 0.0:
		return
	var y := surface.position.y
	var thickness := maxf(surface.size.y, 4.0)
	var step := 4.0
	var count := maxi(ceili(length / step), 2)

	var top_points := PackedVector2Array()
	var bottom_points := PackedVector2Array()
	for i in range(count + 1):
		var f := float(i) / float(count)
		var x := lerpf(x0, x1, f)
		# Soft drifts along the edge plus a little unevenness per sample.
		var drift := sin(f * TAU * maxf(length / 260.0, 1.0) + _salt * 9.0) * 1.8
		var top_y := y - drift - 1.0 - _hash(float(i) * 1.7 + x0 * 0.013) * 2.6
		var bottom_y := y + thickness * (0.72 + _hash(float(i) * 3.1 + x0 * 0.021) * 0.42)
		top_points.append(Vector2(x, top_y))
		bottom_points.append(Vector2(x, bottom_y))

	var body := PackedVector2Array()
	body.append_array(top_points)
	for i in range(bottom_points.size() - 1, -1, -1):
		body.append(bottom_points[i])
	draw_colored_polygon(body, SNOW_TOP)

	# Bluish shade along the lower edge so the blanket has volume.
	draw_polyline(bottom_points, SNOW_SHADE, 2.5)
	var shade_points := PackedVector2Array()
	for i in range(count + 1):
		var x: float = bottom_points[i].x
		shade_points.append(Vector2(x, bottom_points[i].y - thickness * 0.34))
	draw_polyline(shade_points, Color(SNOW_MID, 0.85), 1.5)

	# Puffy clumps on the top edge, tiny icicles under the lower edge and
	# a few sparkles on the snow.
	for i in range(count):
		var top_a: Vector2 = top_points[i]
		var bottom_a: Vector2 = bottom_points[i]
		var mid_x := (top_a.x + float(top_points[i + 1].x)) * 0.5
		if _hash(float(i) * 5.3 + x0 * 0.017) > 0.68:
			var r := 2.0 + _hash(float(i) * 8.9 + x0 * 0.007) * 2.6
			draw_circle(Vector2(mid_x, top_a.y + 1.0), r, SNOW_TOP)
		if _hash(float(i) * 6.7 + x0 * 0.011) > 0.62:
			var icicle_h := 3.0 + _hash(float(i) * 9.1 + x0 * 0.003) * (thickness * 0.65)
			var icicle_w := 1.4 + _hash(float(i) * 4.3) * 1.2
			var lip := bottom_a.y - 0.5
			draw_colored_polygon(PackedVector2Array([
				Vector2(mid_x - icicle_w, lip),
				Vector2(mid_x + icicle_w, lip),
				Vector2(mid_x, lip + icicle_h),
			]), SNOW_SHADE)
		if _hash(float(i) * 7.9 + x0 * 0.019) > 0.82:
			draw_rect(Rect2(mid_x, top_a.y - 1.0, 2.0, 2.0), SPARKLE)


func _hash(value: float) -> float:
	return fposmod(sin(value * 12.9898 + _salt * 437.58) * 43758.5453, 1.0)
