class_name PlayerFreeze
extends Node2D
## Visual ice shell around a frozen player, a port of Sprite Fusion's `ice`
## `freeze` recipe (`SpriteFusionIce`, MIT): the body is wrapped in a faceted
## ice shell, spires grow around it, each jump cracks the shell and the third
## one shatters it into shards, mist and glints.

## Body outline used for the shell (24 px wide, 54 px tall, feet at +27 local).
const BODY_RECT := Rect2(-12.0, -27.0, 24.0, 54.0)

var hits_left: int = 3
var hits_max: int = 3
var _vis: SpriteFusionIce = null
var _built := false


func setup(hits: int) -> void:
	hits_left = maxi(hits, 1)
	hits_max = hits_left
	if _vis != null and is_instance_valid(_vis):
		_rebuild()


func crack() -> void:
	hits_left = maxi(hits_left - 1, 0)
	if _vis != null and is_instance_valid(_vis):
		_vis.crack()


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	var host := get_parent()
	if host == null:
		return
	# Freeze is added to the player's parent (world space, unscaled) so the
	# canvas pixels keep their size.
	var world_parent := host.get_parent()
	if world_parent == null:
		world_parent = host
	_vis = SpriteFusionIce.new()
	world_parent.add_child(_vis)
	_rebuild()


func _rebuild() -> void:
	var world_rect := Rect2(
		global_position + BODY_RECT.position,
		BODY_RECT.size
	)
	_vis.setup_freeze(world_rect, hits_left, 3)


func _shatter() -> void:
	if _vis != null and is_instance_valid(_vis):
		_vis.thaw()
	# Keep the node alive while the shards fade, then free it.
	var t := get_tree().create_timer(1.1)
	t.timeout.connect(queue_free)
