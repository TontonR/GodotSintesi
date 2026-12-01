extends SceneTree

## Golden dump of the procedural world (T-0114, phase 0).
##
## Dumps everything `world_generator.gd` produces for the fixed seeds below, so
## the module refactor can be proven to change nothing. Write the baseline once
## and compare after every phase:
##
##   godot --headless --path . -s tools/world_golden_test.gd -- --write
##   godot --headless --path . -s tools/world_golden_test.gd
##
## The comparison lives here too (same code as the dump, no second format to
## keep in sync): with no flags the script regenerates the world, compares it
## against `tools/golden/<seed>.json` and prints PASS/FAIL plus the first
## difference. Exit code 0 = identical, 1 = different or missing baseline.

## Seeds are fixed: same seed, same world.
const SEEDS: Array[int] = [1, 12345, 987654]
## Chunks 0..30 (the generator's own export is 256 tiles wide).
const CHUNK_COUNT := 31
## One sample of the world-wide queries every this many tiles.
const SAMPLE_STEP_TILES := 8
## Colors are dumped as floats, rounded to this many decimals.
const COLOR_DECIMALS := 4

var _write := false


func _initialize() -> void:
	_write = OS.get_cmdline_user_args().has("--write")
	call_deferred("_run")


func _run() -> void:
	if _write:
		DirAccess.make_dir_recursive_absolute(
			ProjectSettings.globalize_path("res://tools/golden")
		)
	var failures := 0
	for seed_value in SEEDS:
		var path := "res://tools/golden/%d.json" % seed_value
		var data := _dump(seed_value)
		if _write:
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file == null:
				printerr("GOLDEN FAIL seed %d: cannot write %s" % [seed_value, path])
				failures += 1
				continue
			file.store_string(JSON.stringify(data, "\t"))
			file.close()
			print("GOLDEN wrote %s (chunks %d, samples %d)" % [
				path, data["chunks"].size(), data["samples"].size()
			])
			continue
		if not FileAccess.file_exists(path):
			printerr("GOLDEN FAIL seed %d: missing %s (run with --write)" % [seed_value, path])
			failures += 1
			continue
		var stored: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if stored == null:
			printerr("GOLDEN FAIL seed %d: %s is not valid JSON" % [seed_value, path])
			failures += 1
			continue
		var difference := _first_difference(stored, data, "seed %d" % seed_value)
		if difference.is_empty():
			print("GOLDEN PASS seed %d" % seed_value)
		else:
			printerr("GOLDEN FAIL seed %d: %s" % [seed_value, difference])
			failures += 1
	print("GOLDEN RESULT: %s" % ("PASS" if failures == 0 else "FAIL"))
	quit(0 if failures == 0 else 1)


## Builds the whole dump for a seed from a bare generator: no player, no
## camera, so `_ready` sets the seed and the noise but loads no chunk art.
func _dump(seed_value: int) -> Dictionary:
	# Continue must not leak into the baseline: the generator would take the
	# saved seed instead of `world_seed`.
	SaveGame.pending_seed = 0
	SaveGame.pending_load = false
	var generator := Node.new()
	generator.set_script(load("res://scripts/world_generator.gd"))
	generator.set("world_seed", seed_value)
	root.add_child(generator)

	var width: int = int(generator.get("chunk_width_tiles"))
	var chunk_data: Dictionary = generator.get("_chunk_data")
	var chunks: Array = []
	for x in range(CHUNK_COUNT):
		var coord := Vector2i(x, 0)
		var generated: Dictionary = generator.call("_generate_chunk", coord)
		# Same lookup `ground_y_at` uses, so the samples see the painted rows.
		chunk_data[coord] = generated
		chunks.append(_chunk_record(x, generated))

	var samples: Array = []
	for tile in range(0, CHUNK_COUNT * width, SAMPLE_STEP_TILES):
		samples.append(_sample_record(generator, tile))

	var data := {"seed": seed_value, "chunks": chunks, "samples": samples}
	root.remove_child(generator)
	generator.free()
	return data


func _chunk_record(x: int, generated: Dictionary) -> Dictionary:
	return {
		"x": x,
		"heights": _ints(generated["heights"]),
		"edge_left": int(generated["edge_left"]),
		"edge_right": int(generated["edge_right"]),
		"edge_right_next": int(generated["edge_right_next"]),
		"enemies": _spawns(generated["enemies"]),
		"coins": _spawns(generated["coins"]),
		"decor": _decor(generated["decor"]),
		"structures": _structures(generated["structures"]),
		"tints": _colors(generated["tints"]),
	}


## Spawn entries without the scene/resource reference: only what the refactor
## must keep identical (id and where it lands).
func _spawns(entries: Array) -> Array:
	var out: Array = []
	for entry in entries:
		out.append({
			"id": String(entry["id"]),
			"x": _number(entry["position"].x),
			"y": _number(entry["position"].y),
		})
	return out


func _decor(entries: Array) -> Array:
	var out: Array = []
	for entry in entries:
		out.append({
			"kind": int(entry["kind"]),
			"x": int(entry["x"]),
			"tint": _color(entry.get("tint", Color.WHITE)),
		})
	return out


func _structures(entries: Array) -> Array:
	var out: Array = []
	for entry in entries:
		var crates: Array = []
		for crate in entry.get("crates", []):
			crates.append(String(crate["id"]))
		out.append({
			"id": String(entry["id"]),
			"name": String(entry["structure"].display_name),
			"x": int(entry["x"]),
			"y": int(entry["y"]),
			"half": int(entry["half"]),
			"flatten": bool(entry.get("flatten", false)),
			"tint": _color(entry.get("tint", Color.WHITE)),
			"cells": _points(entry.get("cells", [])),
			"front": _points(entry.get("front", [])),
			"front_tiles": _ints(entry.get("front_tiles", [])),
			"crates": crates,
		})
	return out


## Every public world query the rest of the game reads, at one block: the seam
## between two chunks is where a refactor breaks first.
func _sample_record(generator: Node, tile: int) -> Dictionary:
	var world_x := float(tile) * 16.0
	var biome: Biome = generator.call("biome_at_world_x", world_x)
	var leaf: Color = generator.call("ambient_leaf_color_at_world_x", world_x)
	return {
		"tile": tile,
		"biome": "" if biome == null else String(biome.display_name),
		"amount": _number(generator.call("ambient_amount_at_world_x", world_x, "snow")),
		"share": _number(generator.call("ambient_share_at_world_x", world_x, "snow")),
		"density": _number(generator.call("ambient_density_at_world_x", world_x, "snow")),
		"leaf": _color(leaf),
		"sky": _color(generator.call("sky_color_at_world_x", world_x)),
		"ground_y": _number(generator.call("ground_y_at", world_x)),
		"next_structure": _number(generator.call("next_structure_x", world_x)),
		"next_biome": _number(generator.call("next_biome_start_x", world_x)),
		"metrics": int(generator.call("meters_at", world_x)),
		"chunk": int(generator.call("chunk_at_world_x", world_x)),
	}


func _ints(values) -> Array:
	var out: Array = []
	for value in values:
		out.append(int(value))
	return out


func _points(values: Array) -> Array:
	var out: Array = []
	for value in values:
		out.append([_number(value.x), _number(value.y)])
	return out


func _colors(values) -> Array:
	var out: Array = []
	for value in values:
		out.append(_color(value))
	return out


func _color(value: Color) -> Array:
	return [
		snappedf(value.r, 0.0001),
		snappedf(value.g, 0.0001),
		snappedf(value.b, 0.0001),
		snappedf(value.a, 0.0001),
	]


func _number(value: float) -> float:
	return snappedf(value, 0.0001)


## Empty when both sides are equal; otherwise the path and the two values of the
## first difference found (depth first, dictionaries by sorted key).
func _first_difference(expected: Variant, actual: Variant, path: String) -> String:
	if expected is Dictionary and actual is Dictionary:
		var expected_keys: Array = expected.keys()
		var actual_keys: Array = actual.keys()
		expected_keys.sort()
		actual_keys.sort()
		if expected_keys != actual_keys:
			return "%s: keys %s instead of %s" % [path, actual_keys, expected_keys]
		for key in expected_keys:
			var found := _first_difference(expected[key], actual[key], "%s.%s" % [path, key])
			if not found.is_empty():
				return found
		return ""
	if expected is Array and actual is Array:
		if expected.size() != actual.size():
			return "%s: %d entries instead of %d" % [path, actual.size(), expected.size()]
		for i in expected.size():
			var found := _first_difference(expected[i], actual[i], "%s[%d]" % [path, i])
			if not found.is_empty():
				return found
		return ""
	if expected is float or actual is float:
		# JSON round-trip keeps 17 digits, but a recomputed value can differ in the
		# last bit: floats are compared with a tolerance, integers stay exact.
		if absf(float(expected) - float(actual)) > 0.000001:
			return "%s: %.6f instead of %.6f" % [path, actual, expected]
		return ""
	if expected == actual:
		return ""
	return "%s: %s instead of %s" % [path, actual, expected]
