class_name viking
extends EnemyBase
## Ice-axe viking: stands, walks, swings and dies in place, chasing the player
## on sight. Every axe hit that really lands chills the target: attack and move
## speed are cut for `viking_curse_duration` and the timer restarts on each hit.


func _init() -> void:
	max_health = 45.0
	base_attack = 12.0
	speed_movement = 55.0
	attack_cooldown = 2.0
	grab_chance = 0.20

	idle_animation = &"idle"
	move_animation = &"walk"
	attack_animation = &"attack"

	attack_impact_delay = 0.15
	attack_duration = 0.4


func _make_grab() -> EnemyGrab:
	return VikingClashGrab.new()


func _ready() -> void:
	# Fallbacks in case the scene does not have the exports wired.
	if not sprite:
		sprite = get_node_or_null("Pivot/Viking")
	if not detection_area:
		detection_area = get_node_or_null("Pivot/detection_area")
	if not attack_range:
		attack_range = get_node_or_null("Pivot/attack_range")
	if not flip_pivot:
		flip_pivot = get_node_or_null("Pivot")

	super()


## Guard, parry and i-frames absorb a hit without moving health, so the chill
## only lands (and only refreshes) when the axe actually went through.
func _hit_cue() -> String:
	return "hit_armor"


func _perform_melee_hit() -> void:
	Sfx.play("viking_clash", randf_range(0.95, 1.05))
	super()


func _deal_damage_to(body: Node2D) -> void:
	var health_before := _cursed_health(body)
	super._deal_damage_to(body)
	if _cursed_health(body) < health_before:
		body.apply_viking_curse()


## Health of a curse-able target; `-1` when it cannot be chilled, which makes
## the comparison above never succeed.
func _cursed_health(body: Node2D) -> int:
	if not body.has_method("apply_viking_curse"):
		return -1
	return int(body.get("health"))


## Drops the body collider (the corpse no longer blocks) and plays `death`
## before freeing the node.
func _on_death() -> void:
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(&"death"):
		sprite.play(&"death")
		await sprite.animation_finished
	queue_free()
