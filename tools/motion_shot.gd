extends SceneTree

## Film strip of the player walking, running, jumping and landing.
## Saves /tmp/motion_NN.png, cropped around the player.
## Run with: xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/motion_shot.gd

var player: CharacterBody2D
var shots := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	seed(7)
	root.add_child(game)
	current_scene = game
	for _i in 320:
		await physics_frame
	player = game.get_node("player")
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	_hold(KEY_D, true)
	await _film(8, 6)
	_hold(KEY_SHIFT, true)
	await _film(8, 6)
	_hold(KEY_SPACE, true)
	await _film(8, 4)
	_hold(KEY_SPACE, false)
	_hold(KEY_SHIFT, false)
	_hold(KEY_D, false)
	for _i in 40:
		await physics_frame
	_hold(KEY_SPACE, true)
	await _film(8, 4)
	_hold(KEY_SPACE, false)
	quit()


func _film(count: int, every: int) -> void:
	for _i in count:
		for _j in every:
			await physics_frame
		await process_frame
		var image := root.get_texture().get_image()
		var ratio := float(image.get_width()) / root.get_visible_rect().size.x
		var at := player.get_global_transform_with_canvas().origin * ratio
		var size := Vector2(110, 130) * ratio
		image.get_region(Rect2i(Rect2(at - size * Vector2(0.5, 0.6), size))).save_png("/tmp/motion_%02d.png" % shots)
		shots += 1


func _hold(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
