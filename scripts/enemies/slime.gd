class_name slime
extends EnemyBase
## Basic slime: chases the player and attacks in melee.
## All the AI (detection, chase, attack, damage, loot and death) lives in EnemyBase.


func _init() -> void:
	blood_color = Color(0.25, 0.85, 0.3)
	max_health = 20.0
	base_attack = 6.0
	# Its bite leaves no poison (T-0145: it was removed on 2026-12-04).
	speed_movement = 35.0
	attack_cooldown = 1.8
	grab_chance = 0.20

	idle_animation = &"idle"
	move_animation = &"walk"
	attack_animation = &"attack"

	attack_impact_delay = 0.5
	attack_duration = 1.2


func _make_grab() -> EnemyGrab:
	return SlimeSwallowGrab.new()


func _ready() -> void:
	# Fallbacks in case the scene does not have the exports wired.
	if not sprite:
		sprite = get_node_or_null("Pivot/Slime")
	if not detection_area:
		detection_area = get_node_or_null("Pivot/detection_area")
	if not attack_range:
		attack_range = get_node_or_null("Pivot/attack_range")
	if not flip_pivot:
		flip_pivot = get_node_or_null("Pivot")

	super()


func _hit_cue() -> String:
	return "hit_slime"


func _perform_melee_hit() -> void:
	Sfx.play("slime_squish", randf_range(0.92, 1.08))
	super()


func _on_death() -> void:
	Sfx.play("slime_squish", randf_range(0.8, 0.95))
	super()
