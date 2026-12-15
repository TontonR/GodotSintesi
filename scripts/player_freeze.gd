class_name PlayerFreeze
extends Node2D
## Visual ice shell around a frozen player, following Sprite Fusion's ice
## "freeze" situation (MIT): the body is locked in ice, spires grow around it,
## and each jump cracks the shell until it shatters.

var hits_left: int = 3
var hits_max: int = 3
var _time: float = 0.0
var _locked: bool = false

const ICE_PALETTE := [
	Color(1.0, 1.0, 1.0),
	Color(0.863, 0.984, 1.0),
	Color(0.651, 0.925, 1.0),
	Color(0.384, 0.784, 0.957),
	Color(0.227, 0.545, 0.847),
	Color(0.173, 0.345, 0.667),
	Color(0.129, 0.184, 0.420),
	Color(0.082, 0.102, 0.239),
]

# Body approximation (like SpriteFusionHeal): 24 px wide, 54 px tall.
const BODY_HALF := 12.0
const BODY_HEIGHT := 54.0


func setup(hits: int) -> void:
	hits_left = maxi(hits, 1)
	hits_max = hits_left


func crack() -> void:
	hits_left = maxi(hits_left - 1, 0)
	if hits_left <= 0:
		_shatter()


func _process(delta: float) -> void:
	_time += delta
	if not _locked and _time >= 0.45:
		_locked = true
	queue_redraw()


func _draw() -> void:
	var lock_t := clampf(_time / 0.45, 0.0, 1.0)
	var grow := _out_back(lock_t, 2.2)
	# Ice shell covering the body.
	var rect := Rect2(-BODY_HALF - 2.0, -BODY_HEIGHT, BODY_HALF * 2.0 + 4.0, BODY_HEIGHT + 4.0)
	# Growing from the feet up.
	var shown_height := (BODY_HEIGHT + 4.0) * grow
	var shown_rect := Rect2(rect.position.x, rect.position.y + (BODY_HEIGHT + 4.0) - shown_height, rect.size.x, shown_height)
	draw_rect(shown_rect, Color(ICE_PALETTE[2], 0.25 + 0.15 * grow))
	draw_rect(shown_rect, Color(ICE_PALETTE[1], 0.6 + 0.2 * grow), false, 1.5)
	# Spikes around the body (grow in after lock).
	if grow >= 0.9:
		var spires := [
			{"x": -BODY_HALF - 4.0, "h": 10.0, "lean": -4.0},
			{"x": -6.0, "h": 14.0, "lean": -2.0},
			{"x": 0.0, "h": 16.0, "lean": 0.0},
			{"x": 6.0, "h": 14.0, "lean": 2.0},
			{"x": BODY_HALF + 4.0, "h": 10.0, "lean": 4.0},
		]
		for sp in spires:
			var sd: Dictionary = sp
			var h := float(sd["h"]) * clampf((_time - 0.45) / 0.12, 0.0, 1.0)
			if h < 1.0:
				continue
			var x := float(sd["x"])
			var lean := float(sd["lean"])
			var base := 2.0
			var tip := Vector2(x + lean * 0.3, base - h)
			var left := Vector2(x - 3.0, base + 2.0)
			var right := Vector2(x + 3.0, base + 2.0)
			draw_colored_polygon(PackedVector2Array([left, right, tip]), ICE_PALETTE[1])
			draw_polyline(PackedVector2Array([left, tip]), ICE_PALETTE[6], 1.0)
	# Cracks: more as hits decrease.
	var cracks := hits_max - hits_left
	for i in cracks:
		var x := -BODY_HALF + float(i + 1) * (BODY_HALF * 2.0 / float(cracks + 1))
		draw_line(Vector2(x, -BODY_HEIGHT + 4.0), Vector2(x + 4.0, -4.0), Color(1.0, 1.0, 1.0, 0.85), 1.0)
		draw_line(Vector2(x + 2.0, -BODY_HEIGHT + 8.0), Vector2(x - 2.0, -8.0), Color(ICE_PALETTE[3], 0.6), 1.0)
	# Lock flash.
	if _time < 0.5:
		var flash := 1.0 - _time / 0.5
		draw_rect(shown_rect, Color(1.0, 1.0, 1.0, 0.35 * flash))


func _shatter() -> void:
	var parent := get_parent()
	if parent == null:
		return
	for i in 18:
		var particles := CPUParticles2D.new()
		particles.z_index = 6
		var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		particles.texture = ImageTexture.create_from_image(img)
		particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		particles.one_shot = true
		particles.emitting = false
		particles.amount = 1
		particles.lifetime = 0.9
		particles.explosiveness = 1.0
		particles.direction = Vector2.UP
		particles.spread = 180.0
		particles.gravity = Vector2(0.0, 180.0)
		particles.initial_velocity_min = 60.0
		particles.initial_velocity_max = 160.0
		particles.scale_amount_min = 1.0
		particles.scale_amount_max = 2.5
		parent.add_child(particles)
		particles.global_position = global_position + Vector2(randf_range(-12.0, 12.0), randf_range(-40.0, 0.0))
		particles.emitting = true
		get_tree().create_timer(1.2).timeout.connect(particles.queue_free)


func _out_back(t: float, s: float = 1.7) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u