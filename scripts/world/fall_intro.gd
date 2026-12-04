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
#
# Spawn cushion (T-0120): the giant bush of chunk 0 is hidden and a copy is put
# in front of the player, so the landing happens behind it. On landing the copy
# is removed, the real bush stays behind and the player appears running on the
# spot (`spawn_run_animation`), instead of the old fade; control returns at the
# end.

@export_group("Fall")
## Height above the landing spot from which the fall starts (px).
@export var fall_height_px: float = 260.0
## Fall speed (px/s). 260 px at 620 px/s lasts ~0.4 s.
@export var fall_speed: float = 620.0
## Safety cap (s): when reached, the player lands anyway and control is returned.
@export var max_seconds: float = 3.0
## Wait after touching the ground before the run reveal starts (s).
@export var reveal_delay_seconds: float = 0.4
## Seconds the player runs on the spot before control returns (s).
@export var reveal_seconds: float = 1.4

var _player: CharacterBody2D
var _world: Node
var _ui_layer: CanvasLayer
var _camera: Camera2D
## Giant bush of the spawn tile; it waits hidden behind the front copy.
var _cushion: Sprite2D
## Static copy in front of the player during the fall and the landing.
var _cushion_front: Sprite2D
## Y of the player's resting origin on the ground (the camera's parked Y too).
var _target_y: float = 0.0
## Start of the fall: above the camera's view, so the first frame has no player.
var _start_y: float = 0.0
var _elapsed: float = 0.0
var _finished: bool = false
var _revealing: bool = false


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
	# The appearance is the run cycle: it plays from the fall and stays on the
	# spot after landing, until control is handed back.
	_player.set("spawn_run_animation", true)
	# Invisible during the whole fall: the body only materializes after landing,
	# with the fade of `_start_reveal()`.
	_player.modulate.a = 0.0
	_place_camera()
	if _ui_layer:
		_ui_layer.visible = false
	_setup_cushion()


func _physics_process(delta: float) -> void:
	if _finished or not is_instance_valid(_player):
		return
	# The chunk is generated before the intro, but keep trying in case the
	# cushion arrives a frame later (streaming or a custom test scene).
	if _cushion == null or not is_instance_valid(_cushion):
		_setup_cushion()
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
		_start_reveal()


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


## Hides the real bush and puts an identical static copy in front of the player.
## The copy covers the body during the fall and the landing; the real one is
## shown again when the copy is removed, so the fade-in happens in front of it.
func _setup_cushion() -> void:
	if _cushion != null and is_instance_valid(_cushion):
		return
	var bush := get_tree().get_first_node_in_group("spawn_cushion") as Sprite2D
	if bush == null:
		return
	_cushion = bush
	_cushion.visible = false
	_cushion.set_process(false)
	var front := Sprite2D.new()
	front.name = "SpawnCushionFront"
	front.texture = bush.texture
	front.centered = bush.centered
	front.offset = bush.offset
	front.position = bush.position
	front.scale = bush.scale
	front.rotation = bush.rotation
	front.modulate = bush.modulate
	front.texture_filter = bush.texture_filter
	# Above the player (its root is z 10), below the VFX (z 60) and the HUD.
	front.z_index = 11
	bush.get_parent().add_child(front)
	_cushion_front = front


## Landing: the player is already behind the copy. Remove the copy in the same
## frame, reveal the real bush behind him and let the run cycle play on the spot
## for the reveal. Control stays off until it ends.
func _start_reveal() -> void:
	if _revealing:
		return
	_revealing = true
	_finished = true
	# Without the cushion (custom test scenes) keep the old landing behavior.
	if _cushion == null or not is_instance_valid(_cushion):
		_finish()
		return
	if _cushion_front != null and is_instance_valid(_cushion_front):
		_cushion_front.queue_free()
	_cushion_front = null
	if _cushion != null and is_instance_valid(_cushion):
		_cushion.visible = true
		_cushion.set_process(true)
	# The HUD comes back with the reveal: hiding it until control returns left
	# the screen without bars for the whole intro (T-0129).
	if _ui_layer:
		_ui_layer.visible = true
	# T-0141: the body landed invisible, so it waits behind the bush and then
	# fades in on the spot, still running (`spawn_run_animation`). Control comes
	# back when the fade ends.
	var tween := create_tween()
	tween.tween_interval(maxf(reveal_delay_seconds, 0.0))
	if is_instance_valid(_player):
		tween.tween_property(_player, "modulate:a", 1.0, maxf(reveal_seconds, 0.01))
	else:
		tween.tween_interval(maxf(reveal_seconds, 0.0))
	tween.tween_callback(_finish)


func _finish() -> void:
	if is_instance_valid(_player):
		_player.modulate.a = 1.0
		_player.set("spawn_run_animation", false)
		_player.set("_cam_y", _target_y)
		_place_camera()
		_player.set("control_enabled", true)
		_player.set("camera_follow_enabled", true)
		_player.set("fall_speed_cap", 0.0)
	if _ui_layer:
		_ui_layer.visible = true
	queue_free()
