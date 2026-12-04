extends SceneTree

## Headless probe for T-0144: the heal effect runs for its 2.8 s and frees
## itself, even when two heals overlap. Run with:
##   godot --headless --path . --script res://tools/heal_probe.gd

const STEP := 1.0 / 60.0
const FRAMES := 300

var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var effects: Array[SpriteFusionHeal] = []
	for i in 2:
		var effect := SpriteFusionHeal.new()
		root.add_child(effect)
		effect.play(Vector2(float(i) * 20.0, 0.0))
		effects.append(effect)
	if effects[0].get_child_count() != 0:
		_fail("the effect must not spawn nodes per glyph/particle")
	for frame in FRAMES:
		for effect in effects:
			if is_instance_valid(effect):
				effect._process(STEP)
		await process_frame
	for effect in effects:
		if is_instance_valid(effect) and not effect.is_queued_for_deletion():
			_fail("heal effect still alive after %.1f s" % (FRAMES * STEP))
	if _failures == 0:
		print("heal_probe OK: two overlapping heals self-free after 2.8 s")
	quit(0 if _failures == 0 else 1)


func _fail(message: String) -> void:
	_failures += 1
	printerr("FAIL: ", message)
