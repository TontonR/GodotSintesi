class_name Consumable
extends Collectable

@export_group("Consumable Effects")
@export var heal_amount: int = 0
@export var stamina_amount: int = 0
@export var duration: float = 0.0

func use(target: Node = null) -> void:
	super.use(target) # Calls the base method

	if target == null:
		return
	Sfx.play("potion")

	if heal_amount > 0 and target.has_method("heal"):
		target.heal(heal_amount, true)
		print("Restored ", heal_amount, " health to ", target.name)

	if stamina_amount > 0 and target.has_method("restore_stamina"):
		target.restore_stamina(stamina_amount)
		print("Restored ", stamina_amount, " stamina to ", target.name)

## Takes the first free slot in the bar; nothing happens when it is full
func on_pickup(player: Node) -> bool:
	var inventory := player.get_node_or_null("Inventory") as Inventory
	if inventory == null:
		return false
	return inventory.add_item(self)
