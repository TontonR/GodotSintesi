class_name DebugItemPicker
extends CanvasLayer

## Debug item picker (T-0206): a grid with every `Items` resource, so the
## player can take exactly the items wanted instead of a random draw. It only
## opens from `DebugTools` (KP .) with Debug tools enabled. Each click gives
## the item through `Inventory.debug_give_item()` and keeps the picker open so
## several items can be taken in a row. Esc or KP . again closes it.

const THEME := preload("res://resources/ui/game_theme.tres")
const SLOT_SCENE: PackedScene = preload("res://scenes/inventory/inventory_slot.tscn")
const ITEMS_DIR := "res://resources"
## Slots per row; 8 × 40 px fits the 688 px window with the theme margins.
const COLUMNS := 8

var _window: PanelContainer
var _title: Label
var _hint: Label
var _status: Label
var _grid: GridContainer
var _items: Array[Items] = []
var _built: bool = false


func _ready() -> void:
	_build()
	GameSettings.get_instance().language_changed.connect(_on_language_changed)


func _exit_tree() -> void:
	# Never leave the tree paused if the picker is freed while open.
	if is_inside_tree() and get_tree() != null and get_tree().paused:
		get_tree().paused = false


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
	_window.offset_left = -344.0
	_window.offset_top = -196.0
	_window.offset_right = 344.0
	_window.offset_bottom = 196.0
	add_child(_window)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_window.add_child(column)

	_title = Label.new()
	_title.theme_type_variation = &"SectionTitle"
	column.add_child(_title)

	_hint = Label.new()
	_hint.theme_type_variation = &"HudDebug"
	column.add_child(_hint)

	_status = Label.new()
	_status.theme_type_variation = &"HudSmall"
	_status.custom_minimum_size = Vector2(0.0, 16.0)
	column.add_child(_status)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	var key := int(key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode)
	if key == KEY_ESCAPE or (key == KEY_KP_PERIOD and not key_event.ctrl_pressed):
		close()
		get_viewport().set_input_as_handled()


## Builds the catalog, pauses the game and shows the window.
func open() -> void:
	if _inventory() == null:
		return
	_populate()
	_apply_texts()
	_status.text = ""
	visible = true
	get_tree().paused = true


## Hides the window and resumes the game, like the inventory screen.
func close() -> void:
	if not visible:
		return
	visible = false
	if is_inside_tree():
		get_tree().paused = false


## Every item `.tres` in `resources/`, sorted by its localized name.
func _populate() -> void:
	_items.clear()
	var seen := {}
	for file_name in DirAccess.get_files_at(ITEMS_DIR):
		if not file_name.ends_with(".tres"):
			continue
		var item := load("%s/%s" % [ITEMS_DIR, file_name]) as Items
		if item == null or item.icon == null:
			continue
		if seen.has(item.resource_path):
			continue
		seen[item.resource_path] = true
		_items.append(item)
	_items.sort_custom(func(a: Items, b: Items) -> bool:
		return a.localized_name().naturalnocasecmp_to(b.localized_name()) < 0
	)
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for item in _items:
		var slot: InventorySlot = SLOT_SCENE.instantiate()
		slot.custom_minimum_size = Vector2(40.0, 40.0)
		slot.set_item(item)
		slot.tooltip_text = item.localized_name() + "\n" + item.localized_description()
		slot.pressed.connect(_on_item_pressed.bind(item))
		_grid.add_child(slot)


func _on_item_pressed(item: Items) -> void:
	var inventory := _inventory()
	if inventory == null:
		return
	var settings := GameSettings.get_instance()
	if inventory.debug_give_item(item.resource_path):
		_status.text = settings.tr_key("debug.picker_given") % item.localized_name()
	else:
		_status.text = settings.tr_key("debug.picker_full")


func _apply_texts() -> void:
	var settings := GameSettings.get_instance()
	_title.text = settings.tr_key("debug.picker_title")
	_hint.text = settings.tr_key("debug.picker_hint")


func _on_language_changed() -> void:
	if not visible:
		return
	_populate()
	_apply_texts()
	_status.text = ""


func _inventory() -> Inventory:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return null
	return player.get_node_or_null("Inventory") as Inventory
