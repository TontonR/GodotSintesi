class_name BuffConsumable
extends Consumable
## Timed stat buff (frenzy, haste, iron skin): one or more multipliers that
## last `duration` seconds. The player owns the timers (`apply_*_buff`), so the
## buff never reaches the save or the passive bar. Stats from the base
## consumable (health, stamina) still apply first.

@export_group("Buff")
## Damage multiplier while it lasts (1.3 = +30 %; 1.0 = no change).
@export_range(0.1, 3.0, 0.05) var attack_factor: float = 1.0
## Move speed multiplier while it lasts (1.25 = +25 %; 1.0 = no change).
@export_range(0.1, 3.0, 0.05) var speed_factor: float = 1.0
## Attack speed multiplier while it lasts (1.3 = +30 %; 1.0 = no change).
@export_range(0.1, 3.0, 0.05) var attack_speed_factor: float = 1.0
## Damage taken multiplier while it lasts (0.7 = 30 % less; 1.0 = no change).
@export_range(0.05, 1.0, 0.05) var defense_factor: float = 1.0


func use(target: Node = null) -> void:
	super.use(target)
	if target == null:
		return
	var seconds: float = duration if duration > 0.0 else 15.0
	if attack_factor != 1.0 and target.has_method("apply_attack_buff"):
		target.call("apply_attack_buff", attack_factor, seconds)
	if speed_factor != 1.0 and target.has_method("apply_speed_buff"):
		target.call("apply_speed_buff", speed_factor, seconds)
	if attack_speed_factor != 1.0 and target.has_method("apply_attack_speed_buff"):
		target.call("apply_attack_speed_buff", attack_speed_factor, seconds)
	if defense_factor != 1.0 and target.has_method("apply_defense_buff"):
		target.call("apply_defense_buff", defense_factor, seconds)
