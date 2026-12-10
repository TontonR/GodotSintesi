class_name InventoryScreen
extends CanvasLayer

## Size of each slot button in pixels (consumables)
const SLOT_SIZE := Vector2(40, 40)
## Size of each collectible button (6 columns must fit the middle column)
const COLLECTIBLE_SLOT_SIZE := Vector2(32, 32)
## Rows of collectibles shown per page
const COLLECTIBLE_ROWS: int = 6

## Slot scene (assigned in the Inspector)
@export var slot_scene: PackedScene

## Flat list of selectable entries: [{ item, button }]
var _entries: Array[Dictionary] = []
## Index of the highlighted entry (-1 = none)
var _selected: int = -1
var _signals_bound: bool = false
## Index where the collectibles entries begin
var _collect_start: int = 0
## Active column: 0 = consumables, 1 = collectibles (preview is never selected)
var _focus_column: int = 0
## Number of collectible pages (1 when everything fits on screen)
var _collect_pages: int = 1
## Current collectibles page (0-based)
var _collect_page: int = 0

@onready var _portrait_box: Control = $Window/Layout/LeftPanel/LeftColumn/PortraitBox
@onready var _portrait: AnimatedSprite2D = $Window/Layout/LeftPanel/LeftColumn/PortraitBox/Portrait
@onready var _consumables_flow: FlowContainer = $Window/Layout/LeftPanel/LeftColumn/ConsumablesFlow
@onready var _collectibles_page: Label = $Window/Layout/CollectiblesPanel/CollectiblesColumn/CollectiblesHeaderRow/CollectiblesPage
@onready var _collectibles_grid: GridContainer = $Window/Layout/CollectiblesPanel/CollectiblesColumn/CollectiblesGrid
@onready var _prev_page_button: Button = $Window/Layout/CollectiblesPanel/CollectiblesColumn/CollectiblesHeaderRow/PrevPage
@onready var _next_page_button: Button = $Window/Layout/CollectiblesPanel/CollectiblesColumn/CollectiblesHeaderRow/NextPage
@onready var _item_icon: TextureRect = $Window/Layout/RightPanel/RightColumn/ItemIcon
@onready var _item_name: Label = $Window/Layout/RightPanel/RightColumn/ItemName
@onready var _item_stats: Label = $Window/Layout/RightPanel/RightColumn/ItemStats
@onready var _item_description: Label = $Window/Layout/RightPanel/RightColumn/ItemDescription

func _ready() -> void:
	visible = false
	GameSettings.get_instance().localize_tree(self)
	GameSettings.get_instance().language_changed.connect(_on_language_changed)
	_prev_page_button.pressed.connect(_change_page.bind(-1))
	_next_page_button.pressed.connect(_change_page.bind(1))
	_portrait_box.resized.connect(_layout_portrait)

func _unhandled_input(event: InputEvent) -> void:
	var key := _event_key(event)
	# Tab switches columns while the screen is open; otherwise it keeps opening the inventory
	if visible and key == KEY_TAB:
		_toggle_column()
		return
	if event.is_action_pressed("inventory"):
		if visible:
			close()
		else:
			open()
		return
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("ui_right"):
		_change_page(1)
	elif event.is_action_pressed("ui_left"):
		_change_page(-1)
	else:
		match key:
			KEY_Q:
				_change_page(-1)
			KEY_E:
				_change_page(1)
			KEY_W:
				_move_row(-1)
			KEY_S:
				_move_row(1)
			KEY_A:
				_move_selection(-1)
			KEY_D:
				_move_selection(1)

## Opens the screen and pauses the game
func open() -> void:
	visible = true
	get_tree().paused = true
	_bind_signals()
	_refresh()
	_select(0)
	_update_portrait()

## Closes the screen and resumes the game
func close() -> void:
	visible = false
	get_tree().paused = false

func _exit_tree() -> void:
	# Never leave the tree paused if the scene is unloaded with the screen open
	if get_tree() and get_tree().paused:
		get_tree().paused = false

func _bind_signals() -> void:
	if _signals_bound:
		return
	_signals_bound = true
	var inventory := _inventory()
	if inventory:
		inventory.slots_changed.connect(_on_data_changed)
	var passives := _passives()
	if passives:
		passives.passives_changed.connect(_on_data_changed)

func _on_data_changed() -> void:
	if visible:
		_refresh()
		_select(_selected)

func _refresh() -> void:
	_entries.clear()
	_clear_flow(_consumables_flow)
	_clear_flow(_collectibles_grid)
	_collect_start = 0

	var inventory := _inventory()
	if inventory:
		_fill_slots(_consumables_flow, inventory, 0, Inventory.MAX_SLOTS)
	_collect_start = _entries.size()

	# Only the collectibles on the current page (6 rows of 6)
	var list: Array[PassiveItems] = []
	var passives := _passives()
	if passives:
		for passive in passives.active_passives:
			if passive and passive.icon:
				list.append(passive)
	var per_page := COLLECTIBLE_ROWS * _collectibles_grid.columns
	_collect_pages = maxi(1, (list.size() + per_page - 1) / per_page)
	_collect_page = clampi(_collect_page, 0, _collect_pages - 1)
	var start := _collect_page * per_page
	for i in range(start, mini(start + per_page, list.size())):
		_add_slot(_collectibles_grid, list[i], COLLECTIBLE_SLOT_SIZE)
	_update_collectibles_header()

## Creates the buttons for a range of the inventory (empty slots included)
func _fill_slots(container: Container, inventory: Inventory, from: int, to: int) -> void:
	for i in range(from, to):
		_add_slot(container, inventory.get_slot(i))

## Adds a slot to the container; registers the entry only if it has an item
func _add_slot(container: Container, item: Items, size: Vector2 = SLOT_SIZE) -> void:
	var slot: InventorySlot = slot_scene.instantiate()
	slot.custom_minimum_size = size
	slot.set_item(item)
	if item:
		var index := _entries.size()
		_entries.append({"item": item, "button": slot})
		slot.pressed.connect(_select.bind(index))
	container.add_child(slot)

func _clear_flow(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

## Highlights the given entry and shows its info in the right panel
func _select(index: int) -> void:
	if _entries.is_empty():
		_selected = -1
		_focus_column = 0
		_clear_detail()
		return
	_selected = wrapi(index, 0, _entries.size())
	_focus_column = 0 if _selected < _collect_start else 1
	for i in _entries.size():
		var slot: InventorySlot = _entries[i].button
		slot.set_selected(i == _selected)
	var item: Items = _entries[_selected].item
	_item_icon.texture = item.icon
	_item_name.text = item.localized_name()
	_item_stats.text = _stats_text(item)
	_item_description.text = item.localized_description()

func _move_selection(step: int) -> void:
	if _entries.is_empty():
		return
	if _focus_column == 0:
		if _collect_start > 0:
			_select(wrapi(_selected + step, 0, _collect_start))
		return
	var count := _entries.size() - _collect_start
	if count > 0:
		_select(_collect_start + wrapi(_selected - _collect_start + step, 0, count))

## Moves one row up/down inside the active column (stays on the current page)
func _move_row(step: int) -> void:
	if _entries.is_empty() or _focus_column == 0:
		return
	if _selected < _collect_start:
		return
	var target := _selected + step * _collectibles_grid.columns
	if target >= _collect_start and target < _entries.size():
		_select(target)

## Tab toggles between the consumables and collectibles columns
func _toggle_column() -> void:
	if _focus_column == 0:
		if _collect_start < _entries.size():
			_select(_collect_start)
	elif _collect_start > 0:
		_select(0)

func _event_key(event: InputEvent) -> int:
	if not event is InputEventKey:
		return KEY_NONE
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return KEY_NONE
	return key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode

## Changes the collectibles page and selects the first one on the new page
func _change_page(step: int) -> void:
	if _collect_pages <= 1:
		return
	_collect_page = wrapi(_collect_page + step, 0, _collect_pages)
	_refresh()
	_select(_collect_start)

## A language switch relabels the preview in place, without closing the screen.
func _on_language_changed() -> void:
	if not visible:
		return
	if _entries.is_empty() or _selected < 0:
		_clear_detail()
	else:
		_select(_selected)


## Empty state: explains that the screen fills up as items are picked up,
## instead of leaving the preview column blank.
func _clear_detail() -> void:
	var settings := GameSettings.get_instance()
	_item_icon.texture = null
	_item_name.text = settings.tr_key("inv.empty")
	_item_stats.text = ""
	_item_description.text = settings.tr_key("inv.empty_hint")

## Updates the collectibles header and the pager buttons
func _update_collectibles_header() -> void:
	_collectibles_page.text = "%d/%d" % [_collect_page + 1, _collect_pages]
	var multiple := _collect_pages > 1
	_prev_page_button.disabled = not multiple
	_next_page_button.disabled = not multiple

## Item stats line (empty if it exposes no values)
func _stats_text(item: Items) -> String:
	var lines := PackedStringArray()
	var settings := GameSettings.get_instance()
	if item is Consumable:
		var consumable := item as Consumable
		if consumable.heal_amount > 0:
			lines.append(settings.tr_key("inv.stat_health") % consumable.heal_amount)
		if consumable.stamina_amount > 0:
			lines.append(settings.tr_key("inv.stat_stamina") % consumable.stamina_amount)
	elif item is PassiveItems:
		# Subclass properties: dynamic access so every passive shows its increase.
		if "bonus" in item:
			lines.append(settings.tr_key("inv.stat_bonus") % float(item.get("bonus")))
		if "bonus_attack" in item:
			lines.append(settings.tr_key("inv.stat_damage") % int(item.get("bonus_attack")))
		if "crit_chance" in item:
			lines.append(settings.tr_key("inv.stat_crit_chance") % roundi(
				float(item.get("crit_chance")) * 100.0
			))
		if "crit_multiplier" in item:
			lines.append(
				settings.tr_key("inv.stat_crit_damage") % float(item.get("crit_multiplier"))
			)
		if "speed_multiplier" in item:
			lines.append(settings.tr_key("inv.stat_speed_pct") % roundi(
				(float(item.get("speed_multiplier")) - 1.0) * 100.0
			))
		if "bonus_speed" in item:
			lines.append(settings.tr_key("inv.stat_speed_px") % float(item.get("bonus_speed")))
		if "bonus_max_health" in item:
			lines.append(settings.tr_key("inv.stat_max_health") % int(item.get("bonus_max_health")))
		if "max_health_bonus" in item:
			lines.append(settings.tr_key("inv.stat_max_health") % int(item.get("max_health_bonus")))
		if "bonus_max_stamina" in item:
			lines.append(
				settings.tr_key("inv.stat_max_stamina") % float(item.get("bonus_max_stamina"))
			)
		if "reduction" in item:
			lines.append(
				settings.tr_key("inv.stat_reduction") % roundi(float(item.get("reduction")) * 100)
			)
		if "damage_bonus" in item:
			if item is RangedMasteryPassive:
				lines.append(settings.tr_key("inv.stat_ranged_damage") % roundi(
					float(item.get("damage_bonus")) * 100.0
				))
			else:
				lines.append(settings.tr_key("inv.stat_damage_pct") % roundi(
					float(item.get("damage_bonus")) * 100.0
				))
		if "heal_per_hit" in item:
			lines.append(settings.tr_key("inv.stat_heal_on_hit") % int(item.get("heal_per_hit")))
		if "heal_per_tick" in item:
			lines.append(settings.tr_key("inv.stat_regen") % [
				int(item.get("heal_per_tick")),
				float(item.get("interval")),
			])
		if "burn_ratio" in item:
			lines.append(settings.tr_key("inv.stat_burn") % [
				roundi(float(item.get("burn_ratio")) * 100.0),
				float(item.get("burn_seconds")),
			])
		if "base_damage" in item and "fire_interval" in item:
			lines.append(settings.tr_key("inv.stat_arrow") % [
				float(item.get("base_damage")),
				float(item.get("fire_interval")),
			])
	return "  ·  ".join(lines)

## Copies the player's portrait (SpriteFrames + animation) into the left panel
func _update_portrait() -> void:
	var player := _player()
	if player == null:
		return
	var source := player.get_node_or_null("SpritePivot/AnimatedSprite2D") as AnimatedSprite2D
	if source == null or source.sprite_frames == null:
		return
	_portrait.sprite_frames = source.sprite_frames
	_portrait.scale = source.scale
	var names := _portrait.sprite_frames.get_animation_names()
	if names.is_empty():
		return
	var animation := "idle" if _portrait.sprite_frames.has_animation("idle") else names[0]
	_portrait.play(animation)
	_layout_portrait()

func _layout_portrait() -> void:
	_portrait.position = _portrait_box.size / 2.0

func _player() -> Node:
	return get_parent().get_node_or_null("player")

func _inventory() -> Inventory:
	var player := _player()
	if player == null:
		return null
	return player.get_node_or_null("Inventory") as Inventory

func _passives() -> PlayerPassives:
	var player := _player()
	if player == null:
		return null
	return player.get_node_or_null("PlayerPassives") as PlayerPassives