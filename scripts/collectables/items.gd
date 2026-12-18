class_name Items
extends Resource

@export_group("Basic Information")
@export var id: String = ""
@export var item_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
## Item quality used by loot tables and UI colours.
@export_enum("Normal", "Rare", "Boss") var quality: String = "Normal"
@export var max_stack: int = 99
@export var value: int = 10

## Exclusive cyan of the `Boss` quality (same ramp as the storm lightning).
const BOSS_QUALITY_COLOR := Color(0.639, 0.863, 1.0)


## UI colour for this quality; transparent means the theme default is used.
func quality_color() -> Color:
	if quality == "Boss":
		return BOSS_QUALITY_COLOR
	return Color.TRANSPARENT

## Item name in the language chosen in Settings (English when it has no key).
func localized_name() -> String:
	return GameSettings.get_instance().tr_key_or("item.%s.name" % id, item_name)


## Description in the language chosen in Settings.
func localized_description() -> String:
	return GameSettings.get_instance().tr_key_or("item.%s.desc" % id, description)


## Virtual method running the logic when the item is used
func use(target: Node = null) -> void:
	print("Using item: ", item_name)
