extends SceneTree

## Headless probe for T-0126, T-0127 and T-0128.
## Run with: godot --headless --path . --script res://tools/progression_probe.gd

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game_scene := load("res://scenes/game.tscn") as PackedScene
	var game := game_scene.instantiate()
	root.add_child(game)
	current_scene = game
	await physics_frame

	var meters_ok := await _probe_meters(game)
	var night_ok := _probe_night(game)
	var difficulty_ok := _probe_difficulty()
	var toast_ok := _probe_toast(game)
	print("T-0126 night=", "PASS" if night_ok else "FAIL",
		" | T-0127 meters=", "PASS" if meters_ok else "FAIL",
		" | T-0128 difficulty=", "PASS" if difficulty_ok else "FAIL",
		" | T-0124 toast=", "PASS" if toast_ok else "FAIL")
	game.queue_free()
	await physics_frame
	quit(0 if meters_ok and night_ok and difficulty_ok and toast_ok else 1)


func _probe_meters(game: Node) -> bool:
	var label := game.get_node_or_null("UILayer/Meters") as Label
	if label == null:
		print("meters: UILayer/Meters missing")
		return false
	var player := game.get_node("player") as Node2D
	player.global_position.x += 160.0
	game.call("_process", 0.0)
	var text := label.text
	var ok := text == "10 m"
	print("meters: text=", text, " expected=10 m")
	return ok


func _probe_night(game: Node) -> bool:
	var cycle := game.get_node_or_null("day_night") as DayNightCycle
	if cycle == null:
		return false
	var veil_layer := cycle.get_node_or_null("NightVeilLayer") as CanvasLayer
	var alpha_ok := is_equal_approx(cycle.night_veil_alpha, 0.18)
	var layer_ok := veil_layer != null and veil_layer.layer == 9
	# Simulate one full day+night cycle: days_elapsed must count it.
	cycle.day_duration = 1.0
	cycle.night_duration = 1.0
	cycle.call("_process", 2.1)
	var days_ok := cycle.days_elapsed() == 1
	print("night: alpha=", cycle.night_veil_alpha, " layer=",
		veil_layer.layer if veil_layer else -1, " days=", cycle.days_elapsed())
	return alpha_ok and layer_ok and days_ok


func _probe_toast(game: Node) -> bool:
	var player := game.get_node("player") as Node
	player.call("show_toast", "Inventory full")
	var label := game.get_node_or_null("UILayer/Toast") as Label
	var ok := label != null and label.text == "Inventory full" and label.modulate.a > 0.9
	print("toast: text=", label.text if label else "<missing>")
	return ok


func _probe_difficulty() -> bool:
	var base := EnemyBase.difficulty_for(0, 0, false)
	var scaled := EnemyBase.difficulty_for(5_000, 2, true)
	var capped := EnemyBase.difficulty_for(1_000_000, 30, true)
	var expected := pow(1.06, 5.0) * pow(1.25, 2.0) * 1.15
	var ok := is_equal_approx(base, 1.0) \
		and is_equal_approx(scaled, expected) \
		and is_equal_approx(capped, EnemyBase.DIFFICULTY_MAX)
	print("difficulty: base=", base, " 5k/2d/night=", scaled, " capped=", capped)
	return ok
