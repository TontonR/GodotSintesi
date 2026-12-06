class_name InventorySlot
extends Button

## Shared theme variations that paint the slot (normal/hover and selected).
const VARIATION_NORMAL := &"SlotButton"
const VARIATION_SELECTED := &"SlotButtonSelected"

func set_item(item: Items) -> void:
	icon = item.icon if item else null
	disabled = item == null

func set_selected(value: bool) -> void:
	theme_type_variation = VARIATION_SELECTED if value else VARIATION_NORMAL
