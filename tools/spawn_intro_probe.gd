extends SceneTree

## Headless probe: spawn intro animation and live enemies.
## Run with: godot --headless --path . --script res://tools/spawn_intro_probe.gd
##
## 1. The intro must play the run cycle (`run_right`) instead of an idle frame,
##    both during the fall and during the landing reveal.
## 2. Enemies must react to the player again: teleport him next to one and check
##    it closes the distance instead of staying frozen.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.time_scale = 1.0
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	await physics_frame

	var player := game.get_node("player") as CharacterBody2D
	var sprite := player.get_node("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	var intro := game.get_node_or_null("fall_intro")
	print("start paused=", paused, " control=", player.get("control_enabled"),
		" intro=", intro != null)

	var intro_anims := {}
	var empty_anims := {}
	var tick := 0
	while tick < 480:
		await physics_frame
		tick += 1
		if tick in [10, 40, 90, 150, 220]:
			intro_anims[tick] = String(sprite.animation)
		if bool(player.get("control_enabled")):
			break
	print("intro_anims=", intro_anims, " control_after_intro=", player.get("control_enabled"),
		" frames=", tick)

	# Enemies: teleport the player next to the first one and see it react.
	var enemies := get_nodes_in_group("enemies")
	var target: Node2D = null
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.get("_is_dead") != true:
			target = enemy as Node2D
			break
	var ok_enemy := false
	var enemy_before := Vector2.ZERO
	if target != null:
		var side := -1.0 if target.global_position.x > player.global_position.x else 1.0
		player.global_position = target.global_position + Vector2(side * 220.0, -20.0)
		player.velocity = Vector2.ZERO
		await physics_frame
		await physics_frame
		enemy_before = target.global_position
		var frames := 0
		while frames < 90:
			await physics_frame
			frames += 1
			# Keep the player in range while the enemy closes in.
			if absf(target.global_position.x - player.global_position.x) > 260.0:
				player.global_position.x = target.global_position.x + side * 220.0
			if String(sprite.animation) != "":
				empty_anims[frames] = String(sprite.animation)
		var moved := absf(target.global_position.x - enemy_before.x)
		ok_enemy = moved > 4.0
		var area := target.get("detection_area") as Area2D
		print("enemy_moved_px=", moved, " ok=", ok_enemy,
			" target=", target.name, " pos=", target.global_position.round(),
			" player=", player.global_position.round(),
			" seen=", is_instance_valid(target.get("_player")),
			" floor=", (target as CharacterBody2D).is_on_floor(),
			" vel=", (target as CharacterBody2D).velocity.round(),
			" shop=", target.call("_in_shop_zone"),
			" attacking=", target.get("_is_attacking"),
			" hp=", player.get("health"),
			" monitoring=", area.monitoring if area != null else "none",
			" overlaps=", area.overlaps_body(player) if area != null else "none")
	else:
		print("no enemies in the tree")
	print("RESULT enemies=", "PASS" if ok_enemy else "FAIL",
		" intro_run=", "PASS" if _all_run(intro_anims) else "FAIL",
		" anims=", intro_anims.values())
	game.queue_free()
	await physics_frame
	quit(0 if ok_enemy and _all_run(intro_anims) else 1)


func _all_run(anims: Dictionary) -> bool:
	if anims.is_empty():
		return false
	for value in anims.values():
		if value != "run_right":
			return false
	return true
