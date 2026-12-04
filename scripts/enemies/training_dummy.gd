extends EnemyBase

## Immortal training dummy for the T-0054 debug loadout.
## It stands still, never attacks, takes no contact damage and never dies.

const DUMMY_HEALTH := 1000000.0


func _ready() -> void:
	# Enforce the dummy stats even if the inherited scene carries other values.
	max_health = DUMMY_HEALTH
	base_attack = 0.0
	speed_movement = 0.0
	attack_cooldown = 9999.0
	health_multiplier = 1.0
	attack_multiplier = 1.0
	coin_drop_chance = 0.0
	coin_drop_amount = 0
	item_drops.clear()
	# No detection or attack areas: the base does not connect them.
	detection_area = null
	attack_range = null
	flee_area = null
	if not sprite:
		sprite = $Pivot/Orc
	super()


func _update_behavior(_delta: float) -> void:
	_stop()
	_play_animation(idle_animation)


## The dummy has no contact hitbox, so the player can walk through it unharmed.
func uses_custom_contact_damage() -> bool:
	return true


func take_damage(amount: float, critical: bool = false) -> void:
	if _is_dead:
		return
	super.take_damage(amount, critical)
	health = max_health


func _die() -> void:
	pass
