class_name FallIntro
extends Node

# ==============================================================================
# INITIAL FALL (SIMULATED LOADING SCREEN)
# ==============================================================================
# On entering the game the player appears above the world and falls to the
# generated ground, with control disabled. The camera does NOT follow the fall:
# it stays parked on the landing spot, which is the exact framing of the main
# menu, so New Game is a clean cut (same view, no jump into the sky) and the
# player drops into the frame. While the chunk under the landing spot does not
# exist, the fall does not start: the intro itself acts as a loading screen.
# No fades.

@export_group("Fall")
## Height above the landing spot from which the fall starts (px).
@export var fall_height_px: float = 260.0
## Fall speed (px/s). 260 px at 620 px/s lasts ~0.4 s.
@export var fall_speed: float = 620.0
## Safety cap (s): when reached, the player lands anyway and control is returned.
@export var max_seconds: float = 3.0

var _player: CharacterBody2D
var _world: Node
var _ui_layer: CanvasLayer
var _camera: Camera2D
## Y of the player's resting origin on the ground (the camera's parked Y too).
var _target_y: float = 0.0
## Start of the fall: above the camera's view, so the first frame has no player.
var _start_y: float = 0.0
var _elapsed: float = 0.0
var _finished: bool = false


func _ready() -> void:
	# Continue: the run is restored at its saved position, without the fall.
	if SaveGame.pending_load:
		_finished = true
		return
	_player = get_parent().get_node_or_null("player") as CharacterBody2D
	if _player == null:
		_finished = true
		return
	_world = get_parent().get_node_or_null("map")
	_ui_layer = get_parent().get_node_or_null("UILayer") as CanvasLayer
	_camera = _player.get_node_or_null("Camera2D") as Camera2D

	# The landing spot comes from the real terrain height, not from the
	# generator's spawn 6 tiles up: the menu framing is this resting view, so the
	# first frame of the run matches the menu instead of showing the sky.
	_target_y = _resting_y()
	# With the camera parked, 260 px can still be inside the view on a 720p
	# window: the fall starts above the frame whatever the resolution is.
	var start_gap := maxf(
		fall_height_px,
		get_viewport().get_visible_rect().size.y * 0.5 + 180.0
	)
	_start_y = _target_y - start_gap
	_player.global_position = Vector2(_player.global_position.x, _start_y)
	_player.velocity = Vector2.ZERO
	_player.set("control_enabled", false)
	# Camera parked on the landing: the view never moves during the intro, so
	# the cut from the menu has no jump. `_cam_y` is seeded too, so control can
	# be handed back without the follow dragging from the fall position.
	_player.set("camera_follow_enabled", false)
	_player.set("_cam_y", _target_y)
	_player.set("fall_speed_cap", fall_speed)
	_place_camera()
	if _ui_layer:
		_ui_layer.visible = false


func _physics_process(delta: float) -> void:
	if _finished or not is_instance_valid(_player):
		return
	# With no world underneath the landing spot the fall cannot begin: the
	# player waits off screen (the intro is the loading screen).
	if not _chunk_ready():
		_player.global_position.y = _start_y
		_player.velocity.y = 0.0
		_place_camera()
		return
	_place_camera()
	_elapsed += delta
	if _player.is_on_floor() or _elapsed >= max_seconds:
		_finish()


func _chunk_ready() -> bool:
	if _world == null or not _world.has_method("is_ready_at"):
		return true
	return bool(_world.call("is_ready_at", _player.global_position.x))


## Resting origin of the player on the terrain: the ground row minus the
## collider's reach below the origin. Falls back to the current position when
## the generator cannot answer.
func _resting_y() -> float:
	if _world == null or not _world.has_method("ground_y_at"):
		return _player.global_position.y
	var ground := float(_world.call("ground_y_at", _player.global_position.x))
	if is_nan(ground):
		return _player.global_position.y
	return ground - _collider_bottom(_player)


## Distance from the node's origin to the bottom of its box collider.
func _collider_bottom(node: Node2D) -> float:
	var bottom := 0.0
	for child in node.get_children():
		var shape_node := child as CollisionShape2D
		if shape_node == null or not (shape_node.shape is RectangleShape2D):
			continue
		var rect := shape_node.shape as RectangleShape2D
		bottom = maxf(bottom, shape_node.position.y + rect.size.y * 0.5 * shape_node.scale.y)
	return bottom * node.scale.y


func _place_camera() -> void:
	if _camera == null or not is_instance_valid(_camera):
		return
	_camera.global_position = Vector2(
		roundf(_player.global_position.x),
		roundf(_target_y)
	)


func _finish() -> void:
	_finished = true
	_player.set("_cam_y", _target_y)
	_place_camera()
	_player.set("control_enabled", true)
	_player.set("camera_follow_enabled", true)
	_player.set("fall_speed_cap", 0.0)
	if _ui_layer:
		_ui_layer.visible = true
	queue_free()
