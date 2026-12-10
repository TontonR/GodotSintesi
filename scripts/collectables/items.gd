class_name Items
extends Resource

@export_group("Basic Information")
@export var id: String = ""
@export var item_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
## Item quality used by loot tables and (later) UI colours.
@export_enum("Normal", "Rare") var quality: String = "Normal"
@export var max_stack: int = 99
@export var value: int = 10

## Item name in the language chosen in Settings (English when it has no key).
func localized_name() -> String:
	return GameSettings.get_instance().tr_key_or("item.%s.name" % id, item_name)


## Description in the language chosen in Settings.
func localized_description() -> String:
	return GameSettings.get_instance().tr_key_or("item.%s.desc" % id, description)


## Virtual method running the logic when the item is used
func use(target: Node = null) -> void:
	print("Using item: ", item_name)
