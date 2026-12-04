extends SceneTree

## Visual check of the poison status (T-0145): the player and a slime on a
## flat floor, poisoned, one screenshot every so often.
## Run with: xvfb-run -a godot --path . --script res://tools/poison_shot.gd

const ZOOM := 4.0
const SHOT_DIR := "/tmp/poison_shots"


func _initialize() -> void:
	call_deferred("_run")


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(SHOT_DIR)
	image.save_png("%s/%s.png" % [SHOT_DIR, name])
	print("shot ", name, " ", image.get_size())


func _run() -> void:
	var background := ColorRect.new()
	background.color = Color(0.13, 0.14, 0.17)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.z_index = -100
	root.add_child(background)
	print("window ", root.size)

	# World: flat floor whose top is at the player's feet (origin + 27 px).
	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(4000.0, 40.0)
	floor_shape.shape = floor_rect
	floor_shape.position = Vector2(0.0, 47.0)
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)

	# FX root, like the game scene has (the poison VFX are its children).
	var fx: Node2D = (load("res://scripts/fx.gd") as GDScript).new()
	fx.name = "FX"
	fx.add_to_group("fx")
	root.add_child(fx)

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	root.add_child(player)
	player.set("immortal", true)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.zoom = Vector2(ZOOM, ZOOM)
	camera.offset = Vector2.ZERO
	camera.position_smoothing_enabled = false
	player.set("camera_follow_enabled", true)

	var slime := (load("res://scenes/enemies/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	root.add_child(slime)
	slime.global_position = Vector2(34.0, 20.0)

	for _i in 30:
		await physics_frame
	await _shot("00_idle")

	# Poison the player: pool at the feet, aura over the body, HUD line.
	player.call("apply_poison", 4.0, 6.0)
	for _i in 10:
		await physics_frame
	await _shot("01_player_0_1s")
	for _i in 22:
		await physics_frame
	await _shot("02_player_0_6s")
	for _i in 14:
		await physics_frame
	await _shot("03_player_0_9s")
	for _i in 30:
		await physics_frame
	await _shot("03b_player_1_4s")
	print("player aura ", player.get_node_or_null("PoisonAura"))

	# Poison the slime too, so the band over its silhouette is checked.
	slime.global_position = Vector2(26.0, 15.0)
	slime.call("apply_poison", 3.0, 4.0)
	for _i in 30:
		await physics_frame
	await _shot("04_slime_poisoned")
	print("slime aura ", slime.get_node_or_null("PoisonAura"))
	print("player health ", player.get("health"), " poisoned ", player.call("has_poison"))
	print("slime health ", slime.get("health"), " poisoned ", slime.call("has_poison"))
	await _shot("05_slime_later")

	quit()
