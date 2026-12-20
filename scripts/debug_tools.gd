class_name DebugTools
extends Node

# ==============================================================================
# TEST TOOLS (temporary)
# ==============================================================================
# Numpad: 7 halves the game speed, 9 doubles it (no cap) and 8 resets it to
# x1; 4/6 make a quick
# trip left/right + a bit upward, to avoid getting stuck
# inside a mountain while testing, 5 toggles player immortality, 3 jumps to the
# next structure or dungeon door on the right, 0 to the next biome start and `.`
# (numpad dot) opens the debug item picker: every item resource in a grid, so
# any consumable or passive can be taken by hand (T-0206). Ctrl + `.` keeps
# the castle jump: next castle door, skipping ruins, tents and stalls; inside a
# castle it jumps to the stairs door of the current floor.
# Every other key also answers to Ctrl + the same digit on the top row
# (Ctrl+7 = KP7, and so on), so a keyboard without a numeric pad loses
# nothing; the plain digits stay with the consumable slots. Ctrl+1 respawns
# the training dummy and Ctrl+2 takes the player to the castle's top floor,
# which is where the boss wizard really lives, so the whole fight (arena,
# knights, black hole) can be tested instead of summoned into the open world.
# The bottom-left button applies the full T-0054 loadout and a harmless
# training dummy spawns near the start.
# The whole node is OFF unless `enabled` is ticked (T-0107): a normal run can
# never show the notice nor read a numpad key. While it is on, the bottom-left
# label shows the speed, immortality, the player position (pixels and tiles),
# the chunk and the seed of the run, so a world can be reproduced from the
# menu's seed dialog.
# Grab and finisher testing (T-0211): F1-F4 spawn an orc, skeleton, viking or
# slime next to the player, F6 a werewolf, F7 a mutant toad, F9 a boss wizard,
# and F8 leaves the closest enemy at 30 % health so the Q finisher shows.

const TILE_SIZE := 16
## Shared UI theme for the debug notice and the loadout button.
const UI_THEME := preload("res://resources/ui/game_theme.tres")
## `_run_debug_action()` digit of the castle jump: no numpad digit was left, so
## Ctrl + `.` on the top row gets a number of its own (KP . is the item picker).
const CASTLE_DIGIT := 10
const IMMORTAL_KEYS: Array[String] = ["debug.immortal_no", "debug.immortal_yes"]
## Floor for KP7: halving never reaches x0, which would freeze the game.
const MIN_SPEED := 0.001

## Horizontal distance from the player spawn to the training dummy.
const DUMMY_OFFSET_X := 96.0
## Function keys that spawn an enemy beside the player (grab testing).
const SPAWN_KEYS := {
	KEY_F1: "res://scenes/enemies/orc.tscn",
	KEY_F2: "res://scenes/enemies/skeleton.tscn",
	KEY_F3: "res://scenes/enemies/viking.tscn",
	KEY_F4: "res://scenes/enemies/slime.tscn",
	KEY_F6: "res://scenes/enemies/werewolf.tscn",
	KEY_F7: "res://scenes/enemies/mutant_toad.tscn",
	KEY_F9: "res://scenes/enemies/void_wizard.tscn",
}
## Height above the ground where the dummy is dropped; it lands by gravity.
const DUMMY_DROP_HEIGHT := 64.0
const TRAINING_DUMMY_SCENE: PackedScene = preload("res://scenes/enemies/training_dummy.tscn")

## Kept as an inspector override for a scene run from the editor. In a normal
## run the switch is the `Debug tools` checkbox of the settings panel, saved in
## `[debug] tools` (T-0107): off, the node builds no notice, listens to no key
## and leaves `Engine.time_scale` at 1.
@export var enabled: bool = false
## Game speed at startup (also changed live with the numpad).
@export var start_speed: float = 1.0
## Tiles the KP4/KP6 quick travel advances.
@export var teleport_distance_tiles: int = 64
## Tiles above the ground the quick travel leaves the player at the destination,
## whatever the height it started from.
@export var teleport_above_ground_tiles: int = 4

var _label: Label
var _loadout_button: Button
## Debug item picker (KP .); created on first use.
var _item_picker: DebugItemPicker
## Debug bossfight picker (KP 1); created on first use.
var _boss_picker: DebugBossPicker
## Current `Engine.time_scale`; KP9 doubles it and KP7 halves it, without a cap.
var _speed: float = 1.0
## Debug immortality state (toggled by KP5).
var _immortal: bool = false
## Player and world are looked up lazily: the generator joins its group in `_ready`.
var _player: Node2D
var _world: Node
## Position + seed line, rebuilt only when it changes.
var _info: String = ""
## True while the tools are enabled; guards double activation.
var _running: bool = false


func _ready() -> void:
	var settings := GameSettings.get_instance()
	settings.debug_tools_changed.connect(_set_active)
	settings.language_changed.connect(_on_language_changed)
	_set_active(enabled or settings.debug_tools)


## A language switch relabels the notice and the loadout button in place.
func _on_language_changed() -> void:
	_update_label()
	if is_instance_valid(_loadout_button):
		var settings := GameSettings.get_instance()
		_loadout_button.text = settings.tr_key("debug.loadout_button")
		_loadout_button.tooltip_text = settings.tr_key("debug.loadout_tooltip")


## Enables or disables the tools live from the settings panel. Turning them off
## removes the notice and leaves the game at normal speed; turning them on
## rebuilds the notice and starts listening to the numpad.
func _set_active(active: bool) -> void:
	if not active:
		_running = false
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		Engine.time_scale = 1.0
		_speed = 1.0
		if _label != null and is_instance_valid(_label):
			_label.queue_free()
		_label = null
		if _item_picker != null and is_instance_valid(_item_picker):
			_item_picker.queue_free()
		_item_picker = null
		if _boss_picker != null and is_instance_valid(_boss_picker):
			_boss_picker.queue_free()
		_boss_picker = null
		return
	if _running:
		return
	_running = true
	_apply_speed(start_speed)
	_build_label()
	set_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	_build_loadout_button()
	call_deferred("_spawn_training_dummy")


func _process(_delta: float) -> void:
	_refresh_info()


func _exit_tree() -> void:
	# Never leave the game sped up when leaving the scene.
	Engine.time_scale = 1.0


## Numpad layer. KP1 and KP2 are not used here: `Inventory` keeps its KP / clear
## key in its own `_unhandled_input`.
func _unhandled_input(event: InputEvent) -> void:
	var pressed := _pressed_key(event)
	if SPAWN_KEYS.has(pressed):
		_spawn_enemy(SPAWN_KEYS[pressed])
		get_viewport().set_input_as_handled()
		return
	if pressed == KEY_F8:
		_weaken_closest_enemy()
		get_viewport().set_input_as_handled()
		return
	match pressed:
		KEY_KP_0:
			_run_debug_action(0)
		KEY_KP_1:
			_toggle_boss_picker()
		KEY_KP_2:
			_teleport_to_castle()
		KEY_KP_3:
			_run_debug_action(3)
		KEY_KP_PERIOD:
			_toggle_item_picker()
		KEY_KP_4:
			_run_debug_action(4)
		KEY_KP_5:
			_run_debug_action(5)
		KEY_KP_6:
			_run_debug_action(6)
		KEY_KP_7:
			_run_debug_action(7)
		KEY_KP_8:
			_run_debug_action(8)
		KEY_KP_9:
			_run_debug_action(9)
		_:
			return
	get_viewport().set_input_as_handled()


## Ctrl + a digit on the top row (and Ctrl+`.` for the castle jump): every tool
## of the numpad without needing a numeric pad, plus Ctrl+1 (respawn the dummy)
## and Ctrl+2 (boss arena). KP . itself opens the item picker.
## Read in `_input` on purpose: the inventory matches
## `event.is_action_pressed("use_slot_N")` without exact modifiers, so Ctrl+1
## would otherwise drink a consumable. Taking the event here keeps it out of
## every `_unhandled_input` queued behind this one.
func _input(event: InputEvent) -> void:
	if not _ctrl_held(event):
		return
	var key := _pressed_key(event)
	var digit := -1
	if key >= KEY_0 and key <= KEY_9:
		digit = key - KEY_0
	elif key == KEY_PERIOD:
		digit = CASTLE_DIGIT
	if digit < 0:
		return
	_run_debug_action(digit)
	get_viewport().set_input_as_handled()


## Physical keycode of a pressed, non-echo key event; -1 for anything else.
func _pressed_key(event: InputEvent) -> int:
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return -1
	return int(key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode)


func _ctrl_held(event: InputEvent) -> bool:
	var key_event := event as InputEventKey
	return key_event != null and key_event.ctrl_pressed


## One list behind both keypads: `digit` is 0-9 whichever way it was pressed.
func _run_debug_action(digit: int) -> void:
	match digit:
		0:
			_teleport_to_biome()
		1:
			_toggle_boss_picker()
		2:
			_teleport_to_castle()
		3:
			_teleport_to_structure()
		10:  # `CASTLE_DIGIT` (Ctrl+.)
			_teleport_to_castle()
		4:
			_teleport(-1.0)
		5:
			_toggle_immortal()
		6:
			_teleport(1.0)
		7:
			_apply_speed(_speed * 0.5)
		8:
			_apply_speed(1.0)
		9:
			_apply_speed(_speed * 2.0)


## Sets `Engine.time_scale` to `value` (no upper cap; KP7 can go down to x0.001).
func _apply_speed(value: float) -> void:
	_speed = maxf(value, MIN_SPEED)
	Engine.time_scale = _speed
	_update_label()


## "x2", "x0.5": `String.num` already drops the trailing zeros.
func _speed_label() -> String:
	return "x" + String.num(_speed, 4)


## Toggles player immortality with KP5 (takes no damage while active).
func _toggle_immortal() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		player = get_parent().get_node_or_null("player")
	if player == null or not player.has_method("toggle_immortal"):
		return
	_immortal = bool(player.call("toggle_immortal"))
	_update_label()


## Quick travel: `direction` -1 goes left and 1 goes right. The height is not an
## offset from the current one: the player lands `teleport_above_ground_tiles`
## above the ground at the destination, so it ever ends up buried in a slope.
func _teleport(direction: float) -> void:
	var player := _player_node()
	if player == null:
		return
	_travel_to_x(player.global_position.x + direction * teleport_distance_tiles * TILE_SIZE)


## KP3: jumps to the next structure whose center is right of the player.
func _teleport_to_structure() -> void:
	var player := _player_node()
	if player == null or _dungeon_node() != null:
		# Inside the castle the world is unloaded: there is no structure to reach.
		return
	var world := _world_node()
	if world == null or not world.has_method("next_structure_x"):
		return
	var target_x := float(world.call("next_structure_x", player.global_position.x))
	if target_x >= 0.0:
		_travel_to_x(target_x)


## Opens or closes the debug item picker. It pauses the game while open and
## gives any chosen item through `Inventory.debug_give_item()`.
func _toggle_item_picker() -> void:
	if _item_picker != null and is_instance_valid(_item_picker) and _item_picker.visible:
		_item_picker.close()
		return
	if _item_picker == null or not is_instance_valid(_item_picker):
		_item_picker = DebugItemPicker.new()
		_item_picker.name = "DebugItemPicker"
		add_child(_item_picker)
	_item_picker.open()


## Opens or closes the debug bossfight picker. It pauses the game while open
## and enters the tower's top floor with the chosen boss's biome on select.
func _toggle_boss_picker() -> void:
	if _boss_picker != null and is_instance_valid(_boss_picker) and _boss_picker.visible:
		_boss_picker.close()
		return
	if _boss_picker == null or not is_instance_valid(_boss_picker):
		_boss_picker = DebugBossPicker.new()
		_boss_picker.name = "DebugBossPicker"
		add_child(_boss_picker)
	_boss_picker.open(_on_boss_selected)


func _on_boss_selected(biome_name: String) -> void:
	var layer := get_tree().get_first_node_in_group("dungeon_layer")
	if layer == null or not layer.has_method("debug_enter_top_floor"):
		return
	layer.call("debug_enter_top_floor", _arena_seed(), biome_name)


## `Ctrl+.`: in the world, jumps to the next castle door right of the
## player, whatever other structures are in between. Inside a castle, jumps to
## the exit/stairs door of the current floor. Either way it leaves the body above
## the ground so the "F: enter" prompt shows up and does not enter: the door
## keeps its own rule (T-0134).
func _teleport_to_castle() -> void:
	var player := _player_node()
	if player == null:
		return
	var dungeon := _dungeon_node()
	if dungeon != null:
		if not dungeon.has_method("next_door_x"):
			return
		var door_x := float(dungeon.call("next_door_x"))
		if not is_nan(door_x):
			_travel_to_x(door_x)
		return
	var world := _world_node()
	if world == null or not world.has_method("next_castle_door_x"):
		return
	var target_x := float(world.call("next_castle_door_x", player.global_position.x))
	if target_x >= 0.0:
		_travel_to_x(target_x)


## KP0: jumps to the start of the next biome run right of the player.
func _teleport_to_biome() -> void:
	var player := _player_node()
	if player == null or _dungeon_node() != null:
		# Same reason as KP3: no biomes inside the castle.
		return
	var world := _world_node()
	if world == null or not world.has_method("next_biome_start_x"):
		return
	var target_x := float(world.call("next_biome_start_x", player.global_position.x))
	if target_x >= 0.0:
		_travel_to_x(target_x)


## Moves the player to `target_x`, `teleport_above_ground_tiles` above the
## destination's ground, and generates the chunks before the landing. Inside the
## castle the height comes from the hall and the world is left alone: asking it
## for a chunk would rebuild the terrain that entering removed (T-0102).
func _travel_to_x(target_x: float) -> void:
	var player := _player_node()
	if player == null:
		return
	var dungeon := _dungeon_node()
	# Only the world outside the castle has chunks to stream.
	var world: Node = null
	if dungeon == null:
		world = _world_node()
	var target_y := player.global_position.y
	if dungeon != null and dungeon.has_method("ground_y_at"):
		target_y = float(dungeon.call("ground_y_at", target_x)) - teleport_above_ground_tiles * TILE_SIZE
	elif world != null and world.has_method("ground_y_at"):
		target_y = float(world.call("ground_y_at", target_x)) - teleport_above_ground_tiles * TILE_SIZE
	var offset := Vector2(target_x - player.global_position.x, target_y - player.global_position.y)
	if player.has_method("debug_teleport"):
		player.call("debug_teleport", offset)
	else:
		player.global_position += offset
	# Generate the destination chunks now, or the landing would fall through the
	# ground for a frame.
	if world != null and world.has_method("refresh_chunks"):
		world.call("refresh_chunks")


func _player_node() -> Node2D:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		player = get_parent().get_node_or_null("player") as Node2D
	return player


func _world_node() -> Node:
	var world := get_tree().get_first_node_in_group("world_generator")
	if world == null:
		world = get_parent().get_node_or_null("map")
	return world


## The open castle, or null in the world. `DungeonGenerator` joins the `dungeon`
## group in `_ready()`, so its internals stay private here.
func _dungeon_node() -> Node:
	return get_tree().get_first_node_in_group("dungeon")


## Debug button: clears the inventory/passives and equips the 14 T-0054 items.
func _build_loadout_button() -> void:
	var ui_layer := get_parent().get_node_or_null("UILayer") as CanvasLayer
	if ui_layer == null:
		return
	_loadout_button = Button.new()
	_loadout_button.name = "DebugLoadoutButton"
	var settings := GameSettings.get_instance()
	_loadout_button.text = settings.tr_key("debug.loadout_button")
	_loadout_button.tooltip_text = settings.tr_key("debug.loadout_tooltip")
	_loadout_button.anchor_top = 1.0
	_loadout_button.anchor_bottom = 1.0
	_loadout_button.offset_left = 8.0
	_loadout_button.offset_top = -76.0
	_loadout_button.offset_right = 164.0
	_loadout_button.offset_bottom = -44.0
	_loadout_button.focus_mode = Control.FOCUS_NONE
	_loadout_button.theme = UI_THEME
	_loadout_button.theme_type_variation = &"DebugButton"
	_loadout_button.pressed.connect(_apply_t0054_loadout)
	ui_layer.add_child(_loadout_button)


func _apply_t0054_loadout() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		player = get_parent().get_node_or_null("player")
	if player == null:
		return
	var inventory := player.get_node_or_null("Inventory")
	if inventory == null or not inventory.has_method("debug_apply_t0054_loadout"):
		return
	inventory.call("debug_apply_t0054_loadout")
	if _loadout_button == null:
		return
	_loadout_button.text = GameSettings.get_instance().tr_key("debug.loadout_applied")
	get_tree().create_timer(1.2).timeout.connect(_restore_loadout_button_text)


func _restore_loadout_button_text() -> void:
	if is_instance_valid(_loadout_button):
		_loadout_button.text = GameSettings.get_instance().tr_key("debug.loadout_button")


## Safe target near the spawn: immortal, stationary and harmless.
func _spawn_training_dummy() -> void:
	var game := get_parent()
	if game == null or game.get_node_or_null("TrainingDummy") != null:
		return
	var dummy := TRAINING_DUMMY_SCENE.instantiate() as Node2D
	if dummy == null:
		return
	dummy.name = "TrainingDummy"
	game.add_child(dummy)
	dummy.global_position = _drop_point(DUMMY_OFFSET_X, DUMMY_DROP_HEIGHT)


## Ctrl+1: brings the training dummy back at full health once it is dead.
func _respawn_training_dummy() -> void:
	var game := get_parent()
	if game == null:
		return
	var old := game.get_node_or_null("TrainingDummy")
	if old != null:
		# Renamed before the deferred free, or `_spawn_training_dummy` would
		# still find it and refuse to make a new one this frame.
		old.name = "TrainingDummyOld"
		old.queue_free()
	_spawn_training_dummy()


## Ctrl+2: takes the player to the castle's top floor, which is where the boss
## wizard really spawns, so the fight can be tested end to end instead of
## summoned into the open world. The dungeon layer owns the trip, so the world
## unloads and comes back exactly as it does when walking through a door.
func _go_to_boss_arena() -> void:
	var layer := get_tree().get_first_node_in_group("dungeon_layer")
	if layer == null or not layer.has_method("debug_enter_top_floor"):
		return
	layer.call("debug_enter_top_floor", _arena_seed())


## Seed of the tower Ctrl+2 opens: the nearest door's own seed, so the trip
## lands in a castle that really exists in this run, or a fresh one when the
## world has no door left. Reads the clock instead of the global RNG, so a
## debug press can never shift the world's own generation.
func _arena_seed() -> int:
	var player := _player_node()
	var best_seed := -1
	var best_distance := INF
	for door in get_tree().get_nodes_in_group("dungeon_entrance"):
		var entrance := door as DungeonEntrance
		if entrance == null:
			continue
		var distance := INF
		if player != null:
			distance = player.global_position.distance_squared_to(entrance.global_position)
		if distance >= best_distance:
			continue
		best_distance = distance
		best_seed = entrance.dungeon_seed
	if best_seed >= 0:
		return best_seed
	return int(Time.get_ticks_msec()) & 0x7FFFFFFF


## Point `offset_x` to the right of the player, `drop_height` above the floor,
## so nothing ever lands buried in a slope.
func _drop_point(offset_x: float, drop_height: float) -> Vector2:
	var player := _player_node()
	var x := (player.global_position.x if player else 0.0) + offset_x
	var y := player.global_position.y if player else 0.0
	var ground := _ground_y_at(x)
	if not is_nan(ground):
		y = ground - drop_height
	return Vector2(x, y)


## Floor at `world_x`, or NAN when nothing is loaded to ask. The open castle
## owns the ground while it is entered — the world is unloaded there — so the
## dungeon is asked first.
func _ground_y_at(world_x: float) -> float:
	var dungeon := _dungeon_node()
	if dungeon != null and dungeon.has_method("ground_y_at"):
		var dungeon_y := float(dungeon.call("ground_y_at", world_x))
		if not is_nan(dungeon_y):
			return dungeon_y
	var world := _world_node()
	if world != null and world.has_method("ground_y_at"):
		return float(world.call("ground_y_at", world_x))
	return NAN


func _build_label() -> void:
	var ui_layer := get_parent().get_node_or_null("UILayer") as CanvasLayer
	if ui_layer == null:
		return
	_label = Label.new()
	_label.name = "DebugHint"
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.offset_left = 8.0
	# Two lines: the hint on top and position + seed below it.
	_label.offset_top = -40.0
	_label.offset_right = 620.0
	_label.offset_bottom = -6.0
	_label.theme = UI_THEME
	_label.theme_type_variation = &"HudDebug"
	ui_layer.add_child(_label)
	_refresh_info()


func _update_label() -> void:
	if _label:
		var settings := GameSettings.get_instance()
		var hint := settings.tr_key("debug.hint") % [
			_speed_label(), settings.tr_key(IMMORTAL_KEYS[1 if _immortal else 0])
		]
		_label.text = hint + "\n" + _info


## Rebuilds the position + seed line and only redraws the label when it changed.
func _refresh_info() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	if _world == null or not is_instance_valid(_world):
		_world = get_tree().get_first_node_in_group("world_generator")
	var info := _info_text()
	if info == _info:
		return
	_info = info
	_update_label()


## `pos px,py · tile tx,ty · chunk c · seed N · fps N`; the seed is the one the
## generator is using (random when the run was started with an empty seed).
func _info_text() -> String:
	var seed_value := 0
	if _world and _world.has_method("current_seed"):
		seed_value = int(_world.call("current_seed"))
	var fps := roundi(Engine.get_frames_per_second())
	var settings := GameSettings.get_instance()
	if _player == null:
		return settings.tr_key("debug.info_unknown") % [seed_value, fps]
	var pos := _player.global_position
	var tile := Vector2i(floori(pos.x / TILE_SIZE), floori(pos.y / TILE_SIZE))
	var chunk := "-"
	if _world and _world.has_method("chunk_at_world_x"):
		chunk = str(_world.call("chunk_at_world_x", pos.x))
	var meters := 0
	if _world and _world.has_method("meters_at"):
		meters = int(_world.call("meters_at", pos.x))
	var days := 0
	var night := false
	var cycle := get_parent().get_node_or_null("day_night") as DayNightCycle
	if cycle != null:
		days = cycle.days_elapsed()
		night = cycle.is_night()
	var difficulty := EnemyBase.difficulty_for(meters, days, night)
	return settings.tr_key("debug.info") % [
		roundi(pos.x), roundi(pos.y), tile.x, tile.y, chunk, seed_value, difficulty, fps
	]


## Grab testing: one enemy a bit in front of the player, ready to fight.
func _spawn_enemy(path: String) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var scene := get_tree().current_scene
	if player == null or scene == null:
		return
	var enemy := (load(path) as PackedScene).instantiate() as Node2D
	var ahead := 1.0
	if player.has_method("is_facing_right") and not player.is_facing_right():
		ahead = -1.0
	scene.add_child(enemy)
	enemy.global_position = player.global_position + Vector2(ahead * 90.0, -30.0)


## Finisher testing: the closest enemy drops to 30 % health.
func _weaken_closest_enemy() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var best: EnemyBase = null
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as EnemyBase
		if enemy == null or enemy._is_dead:
			continue
		if best == null or enemy.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position):
			best = enemy
	if best != null:
		best.health = best.max_health * 0.3
