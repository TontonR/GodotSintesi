extends SceneTree

## Saves two screenshots of the running game HUD for visual review:
## one right after the spawn intro and one after 4 s of play.
## Run with: xvfb-run -a godot --path . --script res://tools/hud_shot.gd

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	for _i in 150:
		await physics_frame
	_shot("/tmp/hud_intro.png")
	for _i in 60 * 4:
		await physics_frame
	_shot("/tmp/hud_play.png")
	game.queue_free()
	await process_frame
	quit(0)


func _shot(path: String) -> void:
	var image := root.get_texture().get_image()
	if image == null:
		print("no image for ", path)
		return
	image.save_png(path)
	print("shot ", path, " ", image.get_size())
