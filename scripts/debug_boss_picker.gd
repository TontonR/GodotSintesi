class_name DebugBossPicker
extends CanvasLayer

## Debug bossfight picker: a small menu listing every boss variant so the
## tester can jump straight to the arena of the one they want. Opened by
## DebugTools (key 1) with Debug tools enabled. Pauses the game while open;
## selecting a boss enters the tower's top floor with that biome's boss.

const THEME := preload("res://resources/ui/game_theme.tres")

## (biome display name, label). Empty biome = base wizard.
const BOSS_OPTIONS := [
	["", "Bad Faith Wizard"],
	["Meadow", "Poison Wizard"],
	["Red Forest", "Electric Wizard"],
	["Desert", "Fire Wizard"],
	["Snow", "Ice Wizard"],
	["Cemetery", "Void Wizard"],
]

var _window: PanelContainer
var _title: Label
var _buttons: Array[Button] = []
var _built: bool = false
var _on_selected: Callable = Callable()


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 11
	visible = false

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.55)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dimmer)

	_window = PanelContainer.new()
	_window.theme = THEME
	_window.theme_type_variation = &"ScreenWindow"
	_window.anchor_left = 0.5
	_window.anchor_top = 0.5
	_window.anchor_right = 0.5
	_window.anchor_bottom = 0.5
	_window.offset_left = -140.0
	_window.offset_top = -160.0
	_window.offset_right = 140.0
	_window.offset_bottom = 160.0
	add_child(_window)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_window.add_child(column)

	_title = Label.new()
	_title.theme_type_variation = &"SectionTitle"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_title)

	for option in BOSS_OPTIONS:
		var biome: String = option[0]
		var label: String = option[1]
		var btn := Button.new()
		btn.text = label
		btn.focus_mode = Control.FOCUS_NONE
		btn.theme = THEME
		btn.pressed.connect(_select.bind(biome))
		column.add_child(btn)
		_buttons.append(btn)

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.theme = THEME
	close_btn.pressed.connect(close)
	column.add_child(close_btn)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	var key := int(key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode)
	if key == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


func open(on_selected: Callable) -> void:
	_on_selected = on_selected
	_apply_texts()
	visible = true
	get_tree().paused = true


func close() -> void:
	if not visible:
		return
	visible = false
	_on_selected = Callable()
	if is_inside_tree():
		get_tree().paused = false


func _select(biome: String) -> void:
	var cb := _on_selected
	close()
	if cb.is_valid():
		cb.call(biome)


func _apply_texts() -> void:
	_title.text = "Bossfight"


func _exit_tree() -> void:
	if is_inside_tree() and get_tree() != null and get_tree().paused:
		get_tree().paused = false
