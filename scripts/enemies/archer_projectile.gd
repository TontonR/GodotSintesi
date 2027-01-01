class_name archer_projectile
extends Area2D
## Straight-line projectile shared by the archer and by the boss wizard's
## bolt fan (`wizard_projectile.tscn`): it flies until it touches the player,
## and the player's own hits destroy it — unless `destructible` is off, which
## is the wizard's case: guard or parry stops it, nothing destroys it. The
## cropped regions of All_Fire_Bullet point left, so `setup()` adds PI to the
## aim; the wizard's orb is round, so that one ignores the extra turn.

## How far it flies per second (world px).
@export var speed: float = 240.0
## Damage dealt to the player on contact.
@export var damage: int = 8
## Maximum lifetime before disappearing (s).
@export var lifetime: float = 4.0
## Player hits can knock it out of the air. The wizard's orb sets this to
## false, so it can only be blocked (guard or parry), never destroyed.
@export var destructible: bool = true

var direction: Vector2 = Vector2.RIGHT

var _shooter: Node2D = null
var _spent: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime).timeout.connect(_on_lifetime_timeout)


## Called by EnemyBase right after instantiating the projectile.
func setup(dir: Vector2, projectile_speed: float, projectile_damage: float, shooter: Node2D) -> void:
	direction = dir.normalized()
	speed = projectile_speed
	damage = roundi(projectile_damage)
	_shooter = shooter
	# The original texture points left: compensate with PI.
	rotation = direction.angle() + PI


func _physics_process(delta: float) -> void:
	if _spent:
		return
	global_position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if _spent or body == _shooter or not body.is_in_group("player"):
		return

	if body.has_method("take_damage_from"):
		body.take_damage_from(damage, global_position, 0.0, 0.15, 0.0, self)
	elif body.has_method("take_damage"):
		body.take_damage(damage)

	Sfx.play("arrow_hit", randf_range(0.95, 1.05))
	_impact()


## Hits end the flight. The arrow just disappears; the wizard's bolt overrides
## this to burn the pack's impact flash before it goes away.
func _impact() -> void:
	_spent = true
	_spawn_destroy_fx()
	queue_free()


## Lets the player's hits destroy the arrow. `destructible = false` (the
## wizard's orb) shrugs them off, so only guard or parry ever stops it.
func take_damage(_amount: float) -> void:
	if _spent or not destructible:
		return
	_impact()


## Read by the player's hits before they register: an indestructible shot is
## not a target at all, so it neither wastes an arrow nor steals the bow
## lock-on.
func is_destructible() -> bool:
	return destructible


func _on_lifetime_timeout() -> void:
	if is_instance_valid(self):
		_spawn_destroy_fx()
		queue_free()


func _spawn_destroy_fx() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null:
		return
	# Wizard/void bolts are tinted purple/violet; normal arrows use wood/dust.
	var color := Color(0.85, 0.78, 0.62)
	if modulate.b > modulate.g + 0.15:
		color = Color(0.72, 0.35, 1.0)
	fx.call("_burst", global_position, color, 8, 95.0, 0.35, 1.0, 180.0, 3.0)
