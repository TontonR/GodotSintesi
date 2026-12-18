class_name ArenaClouds
extends Node2D
## Drifting cloud backdrop of the open-air boss arena (T-0200): the top floor
## of the castle. The world parallax (mountains and forests, z = -100) stays
## hidden there, but these clouds pass behind the arena, so the fight reads as
## being high up and having climbed fast.
## Drawn in world coordinates at z = -5, added after `ArenaSky` (same z, later
## sibling), so it covers the sky colour and sits under the castle layers
## (`Back` z = -4). Falls back to drawing nothing until `configure()` is called.

const CLOUD_TEXTURE := preload("res://assets/map/background/cloud.png")

## Cloud rows: top edge above the arena floor (`lift` px), leftward drift
## (`speed` px/s), opacity and horizontal phase (0..1 of the texture width).
const ROWS: Array = [
	{"lift": 360.0, "speed": 24.0, "alpha": 0.5, "phase": 0.0},
	{"lift": 260.0, "speed": 42.0, "alpha": 0.75, "phase": 0.37},
	{"lift": 160.0, "speed": 64.0, "alpha": 1.0, "phase": 0.71},
]
## Extra horizontal margin (px) beyond the hall so the band never cuts at the
## viewport edges when the player hugs a wall.
const SIDE_MARGIN := 640.0
## Sky height (px) above the arena floor where the clouds live, for culling.
const SKY_HEIGHT := 460.0

var _floor_y := 0.0
var _left := 0.0
var _right := 0.0
var _time := 0.0
var _configured := false


## Called by the dungeon after `ArenaSky`: world-space floor line and the
## arena interior X bounds (the clouds span the hall plus `SIDE_MARGIN`).
func configure(floor_y: float, left: float, right: float) -> void:
	_floor_y = floor_y
	_left = left
	_right = right
	_configured = true
	queue_redraw()


func _ready() -> void:
	z_index = -5
	z_as_relative = false
	set_process(true)


func _process(delta: float) -> void:
	if not _configured or not _in_view():
		return
	_time += delta
	queue_redraw()


## Only animates while the camera can see the arena sky.
func _in_view() -> bool:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return true
	var size := get_viewport_rect().size
	var half_h := size.y * 0.5 / maxf(cam.zoom.y, 0.001)
	var center := cam.get_screen_center_position()
	return center.y + half_h >= _floor_y - SKY_HEIGHT and center.y - half_h <= _floor_y + 40.0


func _draw() -> void:
	if not _configured:
		return
	var width := float(CLOUD_TEXTURE.get_width())
	var x_start := _left - SIDE_MARGIN
	var x_end := _right + SIDE_MARGIN
	for row in ROWS:
		var y := roundf(_floor_y - float(row["lift"]))
		var shift := fposmod(_time * float(row["speed"]) + float(row["phase"]) * width, width)
		var x := x_start - shift
		var tint := Color(1.0, 1.0, 1.0, float(row["alpha"]))
		while x < x_end:
			draw_texture(CLOUD_TEXTURE, Vector2(roundf(x), y), tint)
			x += width
