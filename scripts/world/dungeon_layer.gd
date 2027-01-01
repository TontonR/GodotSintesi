class_name DungeonLayer
extends Node2D
## Loads the dungeon as its own scene while the chunked world is unloaded: no
## offset and no hidden collision, and the world comes back from its seed when
## the player leaves. The player, HUD and run are never freed (only the chunks
## and their entities are), so health, coins, inventory, passives and the run
## seed survive the trip. A black fade covers both swaps.
##
## The swap itself is synchronous: the screen snaps to black, the nodes are
## replaced and the black fades out. `_dungeon != null` is the only "inside"
## state, so a cancelled tween can never leave the door locked.

const DUNGEON_SCENE := preload("res://scenes/structures/dungeon.tscn")
## Shared UI theme: the door prompt uses its WorldPrompt variation.
const UI_THEME := preload("res://resources/ui/game_theme.tres")

## Floor index that always means "the top one": `DungeonGenerator.start`
## clamps whatever it is given, so a number past the end lands on the arena.
const TOP_FLOOR := 1000000

## Seconds the fade-in from black takes after each swap (0 = instant).
@export var fade_seconds: float = 0.25
## Radius (px) where a door shows its prompt and accepts F. The tower sprite is
## ~144 px wide, so this covers standing right next to it.
@export var door_radius_px: float = 96.0

var _dungeon: DungeonGenerator
## Layout seeds of castles already visited: a door lets the player in once and
## then stops offering the prompt (T-0134). Lives with the run, not the chunk.
var _used_doors: Dictionary = {}
## World spot to return to; the entrance belongs to a chunk that gets unloaded.
var _world_position := Vector2.ZERO
var _fade: ColorRect
var _prompt: Label

@onready var _player: CharacterBody2D = get_node_or_null("../player") as CharacterBody2D
@onready var _world: Node = get_node_or_null("../map")
@onready var _ambient: CanvasLayer = get_node_or_null("../biome_particles") as CanvasLayer
@onready var _meters: Label = get_node_or_null("../UILayer/Meters") as Label
var _boss_bar: ProgressBar
var _boss_bar_label: Label


func _ready() -> void:
	add_to_group("dungeon_layer")
	_build_fade()
	_build_prompt()
	_build_boss_bar()
	GameSettings.get_instance().language_changed.connect(_on_language_changed)


## A switch while the castle or the door is on screen relabels the prompt and
## the floor counter in place.
func _on_language_changed() -> void:
	if _prompt != null:
		_prompt.text = GameSettings.get_instance().tr_key("prompt.enter")
	_update_castle_hud()

func is_inside() -> bool:
	return _dungeon != null


## Doors are just markers: the closest one in `door_radius_px` gets the prompt
## and reads F here, so a rebuilt chunk, a teleport or a scene load cannot leave
## a door without input.
func _process(_delta: float) -> void:
	_update_prompt()
	if _dungeon != null:
		_update_boss_bar()


func _unhandled_input(event: InputEvent) -> void:
	if _dungeon != null or _player == null or not event.is_action_pressed("interact"):
		return
	var door := _nearest_door()
	if door != null:
		enter(door)


## Enters the dungeon behind `entrance`. Called from `_unhandled_input` with the
## closest door, and safe to call on a stale state (see the self-heal below).
func enter(entrance: DungeonEntrance) -> void:
	if _player == null or _used_doors.has(entrance.dungeon_seed):
		return
	if _dungeon != null:
		# Self-heal: with the world's chunks loaded the player is outside, so a
		# leftover dungeon is stale and must not lock the door.
		if not _world_loaded():
			return
		_dungeon.queue_free()
		_dungeon = null
	Sfx.play("portal")
	_world_position = _player.global_position
	# Read before unloading: the door is a chunk child and dies with its chunk.
	var dungeon_seed: int = entrance.dungeon_seed
	# Same reason: the biome of the door picks the boss variant (T-0152).
	var biome_name := _biome_name_at(entrance.global_position.x)
	# Black on this same frame, so the world never leaks into the dungeon frame.
	_set_fade(1.0)
	if not _open_dungeon(dungeon_seed, 0, biome_name):
		_fade_in()
		return
	_teleport(_dungeon.spawn_point.global_position)
	_fade_in()


## Debug shortcut (`Ctrl+2` in `DebugTools`): opens the tower straight on its
## top floor — the arena, where the boss wizard really spawns — and drops the
## player at that floor's door. Same unload and fade path `enter()` uses, so
## the world still comes back from `_world_position` when the player leaves.
## Safe to call from inside the dungeon: it rebuilds the tower in place
## instead of stacking a second copy over this one.
func debug_enter_top_floor(layout_seed: int, biome_override: String = "") -> bool:
	if _player == null:
		return false
	var biome_name := biome_override
	if _dungeon == null:
		_world_position = _player.global_position
		if biome_name == "":
			biome_name = _biome_name_at(_world_position.x)
		# Black on this same frame, so the world never leaks into the dungeon.
		_set_fade(1.0)
		if not _open_dungeon(layout_seed, TOP_FLOOR, biome_name):
			_fade_in()
			return false
	else:
		# Already inside: `start` replaces the tower, so the trip still lands
		# on the arena without opening a second dungeon.
		if biome_name == "":
			biome_name = String(_dungeon.get("_biome_name"))
		_dungeon.start(layout_seed, TOP_FLOOR, biome_name)
	if _dungeon == null or _dungeon.spawn_point == null:
		_fade_in()
		return false
	_teleport(_dungeon.spawn_point.global_position)
	_fade_in()
	return true


## Frees the world and raises the dungeon for `layout_seed`/`floor`, with
## `biome_name` choosing its boss variant. False when the scene has no spawn
## point; the caller then leaves the door usable.
func _open_dungeon(layout_seed: int, floor: int, biome_name: String = "") -> bool:
	_unload_world()
	_dungeon = DUNGEON_SCENE.instantiate() as DungeonGenerator
	add_child(_dungeon)
	_dungeon.exit_requested.connect(_leave)
	_dungeon.floor_changed.connect(_on_floor_changed)
	_dungeon.start(layout_seed, floor, biome_name)
	_update_castle_hud()
	if _dungeon.spawn_point == null:
		push_error("DungeonLayer: dungeon has no spawn_point.")
		_close_dungeon()
		return false
	_used_doors[layout_seed] = true
	return true


## `floor_changed` from the dungeon scene: the next hall is already painted one
## floor above, so the player walks in place inside the door, fades out, the view
## rises to the next door (the camera follows the body) and the player fades back
## in on the floor above.
func _on_floor_changed(_floor: int) -> void:
	Sfx.play("stairs")
	_update_castle_hud()
	if _dungeon == null or _player == null:
		return
	var target := _dungeon.spawn_point.global_position
	var total := maxf(float(_dungeon.floor_transition_seconds), 0.05)
	_player.set("door_transition", true)
	_player.velocity = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(_player, "modulate:a", 0.0, total * 0.25)
	tween.tween_property(_player, "global_position", target, total * 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_player, "modulate:a", 1.0, total * 0.25)
	tween.finished.connect(_finish_door_transition)


## Hands the body back to physics once the view has arrived at the new door.
func _finish_door_transition() -> void:
	if _player == null:
		return
	_player.set("door_transition", false)
	_player.modulate.a = 1.0


## `exit_requested` from the dungeon scene (top floor).
func _leave() -> void:
	if _dungeon == null:
		return
	Sfx.play("portal_open")
	_set_fade(1.0)
	_close_dungeon()
	_fade_in()


## Save data: `{}` while the player is in the world, or the dungeon floor, the
## player's position inside it and the world spot the exit returns to.
func save_state() -> Dictionary:
	if _dungeon == null or _player == null:
		return {}
	var state := _dungeon.save_state()
	state["position"] = _player.global_position
	state["world_position"] = _world_position
	return state


## Rebuilds the dungeon from `save_state()` and drops the player at its saved
## spot. No fade: this runs while the game scene is still loading.
func restore_from_save(state: Dictionary) -> void:
	if _player == null or state.is_empty():
		return
	_world_position = state.get("world_position", _world_position)
	if not _open_dungeon(
		int(state.get("seed", 0)),
		int(state.get("floor", 0)),
		String(state.get("biome", ""))
	):
		return
	var target: Vector2 = state.get("position", _dungeon.spawn_point.global_position)
	_teleport(target)


## Closest door to the player inside `door_radius_px`, or null.
func _nearest_door() -> DungeonEntrance:
	if _player == null:
		return null
	var best: DungeonEntrance = null
	var best_distance := door_radius_px
	for node in get_tree().get_nodes_in_group("dungeon_entrance"):
		var door := node as DungeonEntrance
		if door == null or not is_instance_valid(door):
			continue
		if _used_doors.has(door.dungeon_seed):
			continue
		var distance := door.global_position.distance_to(_player.global_position)
		if distance <= best_distance:
			best_distance = distance
			best = door
	return best


## Prompt over the closest door, in screen space, so the camera and any teleport
## can never leave it behind.
func _update_prompt() -> void:
	if _prompt == null:
		return
	if _dungeon != null or _player == null:
		_prompt.visible = false
		return
	var door := _nearest_door()
	if door == null:
		_prompt.visible = false
		return
	var screen := get_viewport().get_canvas_transform() * door.global_position
	_prompt.position = Vector2(roundf(screen.x - 40.0), roundf(screen.y - 70.0))
	_prompt.visible = true


## Builds the boss health bar shown on the arena floor (hidden otherwise).
func _build_boss_bar() -> void:
	_boss_bar = ProgressBar.new()
	_boss_bar.name = "BossBar"
	_boss_bar.theme = UI_THEME
	_boss_bar.theme_type_variation = &"HudHealthBar"
	_boss_bar.show_percentage = false
	_boss_bar.step = 1.0
	_boss_bar.min_value = 0.0
	_boss_bar.max_value = 100.0
	_boss_bar.value = 100.0
	_boss_bar.anchor_left = 0.5
	_boss_bar.anchor_right = 0.5
	_boss_bar.anchor_top = 0.0
	_boss_bar.offset_left = -150.0
	_boss_bar.offset_right = 150.0
	_boss_bar.offset_top = 2.0
	_boss_bar.offset_bottom = 24.0
	_boss_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_boss_bar.visible = false
	var ui := get_node_or_null("../UILayer")
	if ui != null:
		ui.add_child(_boss_bar)
	_boss_bar_label = Label.new()
	_boss_bar_label.theme = UI_THEME
	_boss_bar_label.theme_type_variation = &"HudSmall"
	_boss_bar_label.text = GameSettings.get_instance().tr_key("dungeon.boss")
	_boss_bar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_bar_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_bar_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_bar.add_child(_boss_bar_label)

## Refreshes the meters label inside the castle: shows the current floor, or a
## large boss bar on the arena floor.
func _update_castle_hud() -> void:
	if _meters == null or _dungeon == null:
		return
	var floor_idx := _dungeon.current_floor()
	var is_boss := _dungeon.is_boss_floor()
	if is_boss:
		_meters.visible = false
		_show_boss_bar()
	else:
		_meters.visible = true
		_meters.text = GameSettings.get_instance().tr_key("dungeon.floor") % (floor_idx + 1)
		_hide_boss_bar()

func _show_boss_bar() -> void:
	if _boss_bar != null:
		_boss_bar.visible = true
	_update_boss_bar()

func _hide_boss_bar() -> void:
	if _boss_bar != null:
		_boss_bar.visible = false

func _update_boss_bar() -> void:
	if _boss_bar == null or _dungeon == null:
		return
	var boss := _dungeon.boss()
	if boss == null or not is_instance_valid(boss) or boss.health <= 0.0:
		_boss_bar.visible = false
		return
	_boss_bar.max_value = boss.max_health
	_boss_bar.value = boss.health
	if _boss_bar_label != null:
		_boss_bar_label.text = GameSettings.get_instance().tr_key("dungeon.boss_health") % [
			int(boss.health), int(boss.max_health)
		]

## True when the chunk under the player exists, i.e. the player is in the world.
func _world_loaded() -> bool:
	if _world == null or not _world.has_method("is_ready_at"):
		return false
	return bool(_world.call("is_ready_at", _player.global_position.x))


## `Biome.display_name` under `world_x`, or "" when the world cannot answer
## (no generator, no biome there). Read on the way in, before the chunks go.
func _biome_name_at(world_x: float) -> String:
	if _world == null or not _world.has_method("biome_at_world_x"):
		return ""
	var biome = _world.call("biome_at_world_x", world_x)
	if biome == null:
		return ""
	return String(biome.get("display_name"))


## Empties the world for the dungeon: the chunks are freed (their terrain would
## collide with the dungeon at the origin) and the generator stops streaming.
func _unload_world() -> void:
	if _world == null:
		return
	_world.process_mode = Node.PROCESS_MODE_DISABLED
	_world.call("unload_chunks")
	# No biome to sample here: the walk dust goes stone grey inside (T-0102).
	_set_dust_color(Color(0.66, 0.63, 0.7, 0.75))
	if _ambient != null:
		_ambient.visible = false
	if _meters != null:
		# The meters are world X, which means nothing inside the dungeon.
		_meters.visible = false


## Frees the dungeon and rebuilds the world around the spot the player left.
func _close_dungeon() -> void:
	if _dungeon != null:
		# Drop the castle from the tree now: `queue_free()` alone keeps it painted
		# over the world for the rest of the frame.
		remove_child(_dungeon)
		_dungeon.queue_free()
		_dungeon = null
	_teleport(_world_position)
	_set_dust_color(Color(0, 0, 0, 0))
	if _world != null:
		_world.process_mode = Node.PROCESS_MODE_INHERIT
		# The streaming was locked on the way in: this is the only way back.
		_world.call("resume_streaming")
	if _ambient != null:
		_ambient.visible = true
	if _meters != null:
		_meters.visible = true
	_hide_boss_bar()
	_restore_world_view()


## The world must come back exactly where the player left it, not "below and
## frozen" (T-0102). A stale save without `world_position`, or a debug quick
## travel used inside the castle, can leave the return spot far above the
## terrain: it is snapped to the ground of the generator here. The camera drops
## its smoothing so the view lands on the player this frame, and if the chunk
## is still not built the refresh is repeated on the next idle frame instead of
## leaving an empty world.
func _restore_world_view() -> void:
	if _player == null:
		return
	if _world != null and _world.has_method("ground_y_at"):
		var ground: float = _world.call("ground_y_at", _player.global_position.x)
		var lift := float(int(_world.get("player_spawn_height_tiles"))) * 16.0
		if lift <= 0.0:
			lift = 96.0
		var target_y := ground - lift
		# Standing on the ground is ~27 px above it: only a far-off return spot
		# is pulled down, a normal one is left untouched.
		if absf(_player.global_position.y - target_y) > 120.0:
			_teleport(Vector2(_player.global_position.x, target_y))
	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	if not _world_loaded() and _world != null:
		_world.call_deferred("refresh_chunks")


## Pushes the dust tone to the shared `fx` node (no hard reference).
func _set_dust_color(color: Color) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null:
		fx.set("dust_color", color)


## Full-screen black rectangle above the HUD, transparent at rest.
func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "DungeonFade"
	layer.layer = 200
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## "F: enter" label in its own CanvasLayer, positioned every frame over the door.
func _build_prompt() -> void:
	var layer := CanvasLayer.new()
	layer.name = "DungeonPrompt"
	# Above the HUD (1) and the particles (5), below the inventory (10), pause
	# (20) and death (30) screens, so menus always cover it.
	layer.layer = 8
	add_child(layer)
	_prompt = Label.new()
	_prompt.text = GameSettings.get_instance().tr_key("prompt.enter")
	_prompt.visible = false
	_prompt.size = Vector2(80, 20)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.theme = UI_THEME
	_prompt.theme_type_variation = &"WorldPrompt"
	layer.add_child(_prompt)


func _set_fade(alpha: float) -> void:
	if _fade != null:
		_fade.color.a = alpha


## Reveals the scene that is already swapped in; it never gates the state.
func _fade_in() -> void:
	if _fade == null or fade_seconds <= 0.0:
		_set_fade(0.0)
		return
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, fade_seconds)


## The player's debug teleport also cuts inertia, the step offset and the cached
## camera Y, so entering and leaving never drags the camera.
func _teleport(target: Vector2) -> void:
	_player.set("door_transition", false)
	_player.modulate.a = 1.0
	_player.call("debug_teleport", target - _player.global_position)
