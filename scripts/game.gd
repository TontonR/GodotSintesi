extends Node2D

# ==============================================================================
# GAME ROOT
# ==============================================================================
# Applies a pending save (Continue) once every child is ready: the world
# generator already used the saved seed and spawn state, and `FallIntro` skipped
# itself, so only the player state has to be put back here.
#
# It also owns the end of the run: the player emits `died`, the slot is erased
# right away (so Esc + "Save and quit" during the death animation cannot reload
# a previous state) and the death screen freezes the scene after the animation.

## Seconds the death animation gets before the screen freezes the game.
const DEATH_DELAY := 1.4
const DEATH_SCREEN_SCENE := "res://scenes/ui/death_screen.tscn"

## Seconds between music context checks (biome, night, castle, boss).
const MUSIC_CHECK_SECONDS := 1.0

## Shared HUD theme for labels created in code.
const UI_THEME := preload("res://resources/ui/game_theme.tres")

## Biome display name -> theme prefix. A biome without an entry keeps the
## meadow theme.
const BIOME_MUSIC := {
	"Meadow": "meadow",
	"Red Forest": "forest",
	"Cemetery": "cemetery",
	"Desert": "desert",
	"Snow": "snow",
}

## Biome display name -> ambience bed ("" = none); night adds insects where listed.
const BIOME_AMBIENCE := {
	"Meadow": ["", "night"],
	"Red Forest": ["", ""],
	"Cemetery": ["rain", "rain"],
	"Desert": ["wind", "wind"],
	"Snow": ["wind", "wind"],
}

var _music_timer := 0.0
var _day_label: Label
var _cycle_bar: ProgressBar


func _ready() -> void:
	_ensure_death_screen()
	_ensure_day_label()
	_ensure_cycle_bar()
	var cycle := get_node_or_null("day_night")
	if cycle != null and cycle.has_signal("day_changed"):
		cycle.connect("day_changed", _on_day_changed)
	var settings := GameSettings.get_instance()
	if not settings.language_changed.is_connected(_update_day_label):
		settings.language_changed.connect(_update_day_label)
	_update_day_label()
	var player_node := get_node_or_null("player")
	if player_node and player_node.has_signal("died"):
		player_node.connect("died", _on_player_died)

	if not SaveGame.pending_load:
		return
	SaveGame.pending_load = false

	var intro := get_node_or_null("fall_intro")
	if intro:
		intro.queue_free()

	player_node = get_node_or_null("player")
	if player_node == null:
		return

	# Passives first: their equip effects raise maxima before health is clamped.
	var passives := player_node.get_node_or_null("PlayerPassives")
	if passives:
		passives.call("restore_from_save", SaveGame.data.get("passives", []))
	var inventory := player_node.get_node_or_null("Inventory")
	if inventory:
		inventory.call("restore_from_save", SaveGame.data.get("items", []))

	player_node.set("global_position", SaveGame.data.get("position", player_node.get("global_position")))
	player_node.set("velocity", Vector2.ZERO)
	player_node.set("control_enabled", true)
	player_node.set("camera_follow_enabled", true)
	player_node.set("fall_speed_cap", 0.0)
	# Drop the cached camera Y so the follow doesn't drag from the spawn point.
	player_node.set("_cam_y", NAN)
	player_node.call("restore_run_state", SaveGame.data.get("health", 100), SaveGame.data.get("stamina", 100.0), SaveGame.data.get("coins", 0))

	var camera := player_node.get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.reset_smoothing()

	var world := get_node_or_null("map")
	if world:
		world.call("refresh_chunks")

	# Saved inside the dungeon: the world spot above is only the return point,
	# so the floor and the player's place in it are put back by DungeonLayer.
	var dungeon_state: Dictionary = SaveGame.data.get("dungeon", {})
	var dungeon_layer := get_node_or_null("DungeonLayer")
	if not dungeon_state.is_empty() and dungeon_layer:
		dungeon_layer.call("restore_from_save", dungeon_state)

	var ui := get_node_or_null("UILayer")
	if ui:
		ui.visible = true


## Death ends the run: the slot disappears so there is nothing to continue and
## the death screen offers only the main menu or quitting.
func _on_player_died() -> void:
	var world := get_node_or_null("map")
	var player := get_node_or_null("player")
	var run_seed := int(world.call("current_seed")) if world else 0
	var coins := int(player.get("current_coins")) if player else 0
	SaveGame.delete_slot(SaveGame.current_slot)
	SaveGame.current_slot = -1
	SaveGame.cancel_pending_load()

	await get_tree().create_timer(DEATH_DELAY).timeout
	if not is_inside_tree():
		return
	_ensure_death_screen()
	var death := get_node_or_null("DeathScreen")
	if death:
		death.call("show_death", run_seed, coins)


## Top-center meter counter: blocks traveled from the spawn point. Only the
## text is rewritten, and only when the block changes.
func _process(delta: float) -> void:
	_music_timer -= delta
	if _music_timer <= 0.0:
		_music_timer = MUSIC_CHECK_SECONDS
		_update_music()
	_update_cycle_bar()

	var dungeon_layer := get_node_or_null("DungeonLayer")
	if dungeon_layer != null and dungeon_layer.has_method("is_inside") and bool(dungeon_layer.call("is_inside")):
		return
	var label := get_node_or_null("UILayer/Meters") as Label
	if label == null:
		return
	var player := get_node_or_null("player")
	var world := get_node_or_null("map")
	if player == null or world == null:
		return
	var position: Vector2 = player.get("global_position")
	var text := "%d m" % int(world.call("meters_at", position.x))
	if label.text != text:
		label.text = text


## Top-center day counter, left of the meter panel: `DAY 1` / `DÍA 1`.
## Created in code because the open editor can drop hand-added HUD nodes.
func _ensure_day_label() -> void:
	var ui := get_node_or_null("UILayer") as CanvasLayer
	if ui == null:
		return
	var label := ui.get_node_or_null("DayLabel") as Label
	if label == null:
		label = Label.new()
		label.name = "DayLabel"
		ui.add_child(label)
	label.anchors_preset = Control.PRESET_CENTER_TOP
	label.anchor_left = 0.5
	label.anchor_right = 0.5
	label.offset_left = -154.0
	label.offset_top = 4.0
	label.offset_right = -54.0
	label.offset_bottom = 23.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.theme = UI_THEME
	label.theme_type_variation = &"HudMeter"
	_day_label = label


## Cycle bar under the day counter: fills from dawn to dawn and switches its
## fill from sun gold to night blue when the night half starts.
func _ensure_cycle_bar() -> void:
	var ui := get_node_or_null("UILayer") as CanvasLayer
	if ui == null:
		return
	var bar := ui.get_node_or_null("CycleBar") as ProgressBar
	if bar == null:
		bar = ProgressBar.new()
		bar.name = "CycleBar"
		ui.add_child(bar)
	bar.anchors_preset = Control.PRESET_CENTER_TOP
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.offset_left = -154.0
	bar.offset_top = 26.0
	bar.offset_right = -54.0
	bar.offset_bottom = 33.0
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = 0.0
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.theme = UI_THEME
	bar.theme_type_variation = &"HudCycleBar"
	_cycle_bar = bar


func _update_cycle_bar() -> void:
	if _cycle_bar == null:
		return
	var cycle := get_node_or_null("day_night")
	if cycle == null:
		return
	if cycle.has_method("cycle_progress"):
		_cycle_bar.value = float(cycle.call("cycle_progress"))
	var night := false
	if cycle.has_method("in_night_half"):
		night = bool(cycle.call("in_night_half"))
	var variation: StringName = &"HudCycleNightBar" if night else &"HudCycleBar"
	if _cycle_bar.theme_type_variation != variation:
		_cycle_bar.theme_type_variation = variation


func _on_day_changed(_day: int) -> void:
	_update_day_label()


func _update_day_label() -> void:
	if _day_label == null:
		return
	var cycle := get_node_or_null("day_night")
	var day := 1
	if cycle != null and cycle.has_method("current_day"):
		day = int(cycle.call("current_day"))
	var settings := GameSettings.get_instance()
	_day_label.text = settings.tr_key("hud.day") % day


## Picks the theme every second: boss or castle inside the dungeon, cemetery,
## night or day outside. `Music` ignores a request that is already playing.
func _update_music() -> void:
	var player := get_node_or_null("player")
	if player == null:
		return
	var dungeon_layer := get_node_or_null("DungeonLayer")
	if dungeon_layer != null and bool(dungeon_layer.call("is_inside")):
		var dungeon := get_tree().get_first_node_in_group("dungeon")
		if dungeon != null and bool(dungeon.call("is_boss_floor")):
			var boss = dungeon.call("boss")
			if boss != null and is_instance_valid(boss) and not boss.is_queued_for_deletion():
				var theme: Variant = boss.get("music_theme")
				Music.play(String(theme) if theme != null else "boss")
				Ambience.play("castle")
				return
		Music.play("castle")
		Ambience.play("castle")
		return
	var world := get_node_or_null("map")
	if world == null:
		return
	var player_position: Vector2 = player.get("global_position")
	var night := false
	var day_night := get_node_or_null("day_night")
	if day_night != null:
		night = float(day_night.call("night_factor")) >= 0.5
	var prefix := "meadow"
	var biome := world.call("biome_at_world_x", player_position.x) as Biome
	if biome != null:
		prefix = String(BIOME_MUSIC.get(biome.display_name, prefix))
	Music.play(prefix + ("_night" if night else "_day"))
	var beds: Array = BIOME_AMBIENCE.get(biome.display_name if biome != null else "Meadow", ["", "night"])
	Ambience.play(String(beds[1] if night else beds[0]))


## The editor resaves `game.tscn` (it adds `unique_id`/`node_paths`) and can
## drop nodes added by hand, so the screen is instanced here when the scene does
## not carry it. Without this the run ended in silence: the player died and
## nothing appeared.
func _ensure_death_screen() -> void:
	if get_node_or_null("DeathScreen") != null:
		return
	var scene := load(DEATH_SCREEN_SCENE) as PackedScene
	if scene == null:
		return
	var screen := scene.instantiate()
	if screen == null:
		return
	screen.name = "DeathScreen"
	add_child(screen)
