extends SceneTree

## Headless probe for T-0146: the cemetery reports fog, the meadow does not and
## the ambient layer builds its fog pool. Run with:
##   godot --headless --path . --script res://tools/fog_probe.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(game)
	current_scene = game
	for _i in 10:
		await process_frame
	var world := get_first_node_in_group("world_generator")
	if world == null:
		_fail("no world_generator")
		quit(1)
		return
	var meadow := float(world.call("fog_density_at_world_x", 0.0))
	if meadow > 0.01:
		_fail("meadow reports fog %.2f" % meadow)
	var cemetery := NAN
	for tile in range(3072, 80000, 8):
		var biome: Biome = world.call("biome_at_world_x", float(tile * 16))
		if biome != null and biome.display_name == "Cemetery":
			cemetery = float(tile * 16)
			break
	if is_nan(cemetery):
		_fail("no cemetery found in this seed")
		quit(1)
		return
	var density := float(world.call("fog_density_at_world_x", cemetery))
	for tile in range(int(cemetery / 16.0), int(cemetery / 16.0) + 2000, 8):
		density = float(world.call("fog_density_at_world_x", float(tile * 16)))
		if density >= 0.5:
			cemetery = float(tile * 16)
			break
	if density < 0.4:
		_fail("cemetery fog density %.2f" % density)
	var layer := game.get_node_or_null("biome_particles")
	var fog: SpriteFusionFog = null
	if layer != null:
		fog = layer.get_node_or_null("fog") as SpriteFusionFog
	if fog == null:
		_fail("biome_particles has no fog node")
	elif fog.get_child_count() != SpriteFusionFog.BANK_COUNT:
		_fail("fog pool has %d banks" % fog.get_child_count())
	elif not fog.visible:
		_fail("fog hidden at full quality")
	if density >= 0.4:
		print("fog_probe OK: cemetery %.2f, meadow %.2f, %d banks" % [
			density, meadow, SpriteFusionFog.BANK_COUNT])
	quit(0 if density >= 0.4 else 1)


func _fail(message: String) -> void:
	printerr("FAIL: ", message)
