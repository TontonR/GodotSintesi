class_name Inventory
extends Node

## Emitted when the content of any slot changes
signal slots_changed

## Total slots: all 3 for consumables (keys 1-3)
const MAX_SLOTS: int = 3

# DEBUG: debug keys and debug methods obey Ajustes → Debug tools
# (`GameSettings.debug_tools`), the same switch as the rest of the numpad
# tools, so cheating is one toggle away (T-0140). KP / clears everything;
# the item picker (KP .) lives in `DebugTools` and calls `debug_give_item()`.

## Debug loadout: the 11 passives and 3 consumables from T-0054.
const _T0054_PASSIVES: Array[String] = [
	"res://resources/arco_basico.tres",
	"res://resources/capa_caza.tres",
	"res://resources/maestria_distancia.tres",
	"res://resources/fuerza_bosque.tres",
	"res://resources/mangual.tres",
	"res://resources/venganza.tres",
	"res://resources/craneo.tres",
	"res://resources/codice_bromista.tres",
	"res://resources/alma_pena.tres",
	"res://resources/cenizas_sufrimiento.tres",
	"res://resources/pena.tres",
]
const _T0054_CONSUMABLES: Array[String] = [
	"res://resources/capa_inv.tres",
	"res://resources/teleport.tres",
	"res://resources/cadena_perpetua.tres",
]

## Stored items: one item per slot (null = empty slot)
var slots: Array[Items] = []

func _init() -> void:
	slots.resize(MAX_SLOTS)

func _ready() -> void:
	# Binds the UI bar (same pattern as player.gd with its bars)
	var player := get_parent()
	if player == null or player.get_parent() == null:
		return
	var bar := player.get_parent().get_node_or_null("UILayer/ConsumableBar")
	if bar:
		bar.call("bind", self)

func _unhandled_input(event: InputEvent) -> void:
	if GameSettings.get_instance().debug_tools and _handle_debug_key(event):
		get_viewport().set_input_as_handled()
		return
	for i in MAX_SLOTS:
		if event.is_action_pressed("use_slot_%d" % (i + 1)):
			use_slot(i, get_parent())
			return

## Debug: KP / clears the inventory and the active passives.
func _handle_debug_key(event: InputEvent) -> bool:
	if not event is InputEventKey:
		return false
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return false
	var key := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
	if key == KEY_KP_DIVIDE:
		_clear_debug_items()
		return true
	return false

## Debug: empties both the inventory and the active passives
func _clear_debug_items() -> void:
	for i in MAX_SLOTS:
		slots[i] = null
	slots_changed.emit()
	var passives := get_parent().get_node_or_null("PlayerPassives") as PlayerPassives
	if passives:
		while not passives.active_passives.is_empty():
			passives.remove_passive(passives.active_passives.back())

## Debug: gives the item directly (inventory for consumables, list for passives).
## Returns false when the path is gone or a consumable finds no free slot.
func debug_give_item(path: String) -> bool:
	var item := load(path) as Items
	if item == null:
		push_warning("Debug item not found: %s" % path)
		return false
	if item is PassiveItems:
		var passives := get_parent().get_node_or_null("PlayerPassives") as PlayerPassives
		if passives == null:
			return false
		passives.add_passive(item as PassiveItems)
		return true
	return add_item(item)


## Debug: clears the inventory and passives, then equips the full T-0054 loadout.
func debug_apply_t0054_loadout() -> void:
	_clear_debug_items()
	for path in _T0054_PASSIVES:
		debug_give_item(path)
	for path in _T0054_CONSUMABLES:
		debug_give_item(path)

## Stores the item in the first free slot.
## Returns false when all slots are full (the item is not picked up)
func add_item(item: Items) -> bool:
	for i in MAX_SLOTS:
		if slots[i] == null:
			slots[i] = item
			slots_changed.emit()
			return true
	return false

## Activates the item in the given slot (keys 1-3). Consumables are consumed.
func use_slot(index: int, target: Node) -> void:
	if index < 0 or index >= MAX_SLOTS or slots[index] == null:
		return
	var item := slots[index]
	slots[index] = null
	slots_changed.emit()
	item.use(target)

## Resource paths of the slots, in order ("" = empty slot). Used by the save.
func serialized_slots() -> PackedStringArray:
	var paths := PackedStringArray()
	for i in MAX_SLOTS:
		var item := slots[i]
		paths.append(item.resource_path if item and not item.resource_path.is_empty() else "")
	return paths


## Restores the slots from those paths (Continue).
func restore_from_save(paths: Array) -> void:
	for i in MAX_SLOTS:
		var path := String(paths[i]) if i < paths.size() else ""
		if path.is_empty():
			slots[i] = null
		else:
			slots[i] = load(path) as Items
	slots_changed.emit()


## Content of the given slot (null when empty)
func get_slot(index: int) -> Items:
	if index < 0 or index >= MAX_SLOTS:
		return null
	return slots[index]
