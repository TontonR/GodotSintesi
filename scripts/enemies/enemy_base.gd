class_name EnemyBase
extends CharacterBody2D
## Emitted on death; the world generator uses it to avoid respawning the enemy.
signal died
## Base enemy: chases the player, attacks (melee or ranged),
## can flee when the player gets too close, and drops loot on death.
## Flying enemies (flying_enemy) move freely in 2D with no gravity.

@export_group("Basic Stats")
## Maximum hit points.
@export var max_health: float = 10.0
## Base damage dealt on hit.
@export var base_attack: float = 5.0
## Flat defense that reduces incoming damage.
@export var base_defense: float = 0.0
## Resistance to knockback force.
@export var knockback_defense: float = 0.0
## Movement speed in pixels per second.
@export var speed_movement: float = 50.0
## Seconds between two consecutive attacks.
@export var attack_cooldown: float = 2.0
## Automatic step-up of 1 tile (16px) for ground enemies.
@export var step_height: float = 16.0
## Vertical offset (px) when spawning into the world; positive moves it up.
@export var spawn_y_offset: float = 0.0

@export_group("FX")
## Whether this enemy emits blood on hit and death (disable for skeletons, ghosts, etc.).
@export var has_blood: bool = true
## Blood color of this enemy's death burst; the burst layers derive from it.
@export var blood_color: Color = Color(0.82, 0.11, 0.1)
## If true, the enemy shatters into many pixels on hit/death instead of bleeding.
## Incompatible with `has_blood`; used by bone/stone enemies (skeleton, etc.).
@export var shatters: bool = false
## Base color of the shatter pixels; the burst layers derive from it.
@export var shatter_color: Color = Color(0.85, 0.85, 0.85)

@export_group("Difficulty")
## Health multiplier applied on spawn (1 = scene stats).
@export var health_multiplier: float = 1.35
## Damage multiplier applied on spawn (1 = scene stats).
@export var attack_multiplier: float = 1.25

@export_group("Enemy Config")
## No gravity; moves freely on X and Y.
@export var flying_enemy: bool = false
@export_subgroup("Ranged")
## Attack spawns a projectile instead of a melee hit.
@export var ranged_enemy: bool = false
## Projectile scene. Must implement setup(direction, speed, damage, shooter).
@export var projectile: PackedScene
## Projectile speed in pixels per second.
@export var projectile_speed: float = 200.0
## Projectile damage. Negative value uses base_attack.
@export var projectile_damage: float = -1.0
## Where the projectile spawns. Null = enemy center. Child of flip_pivot to auto-flip.
@export var projectile_spawn: Node2D
@export_subgroup("Flee")
## Enemy flees when the player gets too close.
@export var flee_enemy: bool = false
## "Too close" zone: if the player enters, the enemy flees.
@export var flee_area: Area2D

@export_group("Attack")
## Seconds from animation start until the hit (or shot) lands.
@export var attack_impact_delay: float = 0.5
## Total attack length; the enemy stands still during this time.
@export var attack_duration: float = 1.0

const DEFAULT_COIN: PackedScene = preload("res://scenes/collectables/coin.tscn")
const ITEM_PICKUP_SCENE: PackedScene = preload("res://item_pickup.tscn")


@export_group("Grab")
## Chance (0-1) that an attack is a grab instead; 0 = this enemy never grabs.
@export_range(0.0, 1.0, 0.05) var grab_chance: float = 0.0
## Seconds before the same enemy can try another grab.
@export var grab_cooldown: float = 8.0


@export_group("Finisher")
## Health ratio (0-1) at or under which the player can finish this enemy off
## with Q (`PlayerFinisher`); 0 = never (bosses).
@export_range(0.0, 1.0, 0.05) var finisher_health_ratio: float = 0.4
## Which scripted finisher `PlayerFinisher` plays on this enemy: generic,
## crush (orc), shatter (skeleton), launch (viking), burst (slime), slide
## (werewolf) or pin (toad).
@export var finisher_style: StringName = &"generic"


@export_group("Loot")
## Chance to drop a coin on death (deliberately low: coins are scarce).
@export_range(0.0, 1.0, 0.05) var coin_drop_chance: float = 0.45
## Coins dropped when the coin roll succeeds.
@export var coin_drop_amount: int = 1
## Item table specific to this enemy. Chances are added up into a single
## roll and, if it succeeds, one item is picked weighted by them.
@export var item_drops: Array[LootEntry] = []
## Horizontal spread (px) when dropping loot.
@export var loot_drop_spread: float = 15.0
## Vertical spread (px) when dropping loot.
@export var loot_drop_y: float = 15.0


@export_group("Nodes")
## Main sprite of the enemy.
@export var sprite: AnimatedSprite2D
## Area that detects the player.
@export var detection_area: Area2D
## Zone where the enemy can attack. For ranged, set it large (shot range).
@export var attack_range: Area2D
## Node scaled on X to flip sprite, hitbox and markers together (optional).
@export var flip_pivot: Node2D

@export_group("Animations")
## Animation name for idle / standing still.
@export var idle_animation: StringName = &"idle"
## Animation name for walking / chasing.
@export var move_animation: StringName = &"walk"
## Animation name for attacking.
@export var attack_animation: StringName = &"attack"
## True if the sprite's default facing is to the right.
@export var sprite_faces_right: bool = true

@export_group("Poison")
## Poison this enemy leaves on whoever it hits (0 = it is not poisonous): damage
## per second and seconds the status lasts (T-0145).
@export var poison_dps: float = 0.0
## Seconds of poison applied on hit (paired with `poison_dps`).
@export var poison_seconds: float = 0.0


## Radius (px) around a merchant where enemies hold their fire (T-0104).
const SHOP_SAFE_RADIUS := 96.0

## Global spawn difficulty (T-0128; exponential-ish, no cap since T-0210):
## distance factor grows ~exp(km / 30) (so it stays near 1 until ~30 km and
## becomes very noticeable from there), days factor grows +6% per completed
## day with no cap, x1.15 at night. No total cap.
const DIFFICULTY_DISTANCE_SCALE_KM := 30.0
const DIFFICULTY_PER_DAY := 0.06
const DIFFICULTY_NIGHT := 1.15

var health: float = 0.0
var defence: float = 0.0
## Global difficulty applied to this enemy when it spawned (1 = base).
var difficulty_multiplier: float = 1.0
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

var _player: CharacterBody2D = null
var _player_in_attack_range: bool = false
var _player_in_flee_range: bool = false
var _is_attacking: bool = false
var _can_attack: bool = true
var _attack_timer: Timer
var _attack_range_offset_x: float = 0.0
var _projectile_spawn_offset_x: float = 0.0
var _is_dead: bool = false
var _is_facing_left: bool = false
## Active slow (frog tongue): factor and remaining seconds.
var _slow_factor: float = 1.0
var _slow_timer: float = 0.0
## Active burns: each entry has `dps`, `remaining` and `special`.
var _burns: Array[Dictionary] = []
var _dot_tick: float = 0.0
## Poison status (T-0145): it refreshes instead of stacking, so the strongest
## dose and the longest time win and repeated hits do not snowball.
const POISON_TINT := Color(0.74, 1.0, 0.6)
var _poison_dps: float = 0.0
var _poison_timer: float = 0.0
var _poison_tick: float = 0.0
var _poison_aura: PoisonAura
## Movement is blocked while this is above zero.
var _immobilize_timer: float = 0.0
var _hit_tween: Tween
## Cached body collider for the step assist.
var _step_shape: CollisionShape2D
## Only exists when `grab_chance` is above zero.
var _grab: EnemyGrab
## True while the player is finishing this enemy off: no AI, no attacks.
var _being_finished := false
## One-off velocity the finisher gives the body (launched, knocked back).
var _finisher_impulse := Vector2.ZERO


func _ready() -> void:
	# The ambient leaves query this group to react to enemies walking through.
	add_to_group("enemies")
	# Global difficulty adjustment: children set their stats in `_init()` and
	# scenes may override them, so it is applied here, at the end. The global
	# spawn multiplier is frozen here: enemies already alive never rescale.
	difficulty_multiplier = _spawn_difficulty()
	max_health = maxf(max_health * health_multiplier * difficulty_multiplier, 1.0)
	base_attack = maxf(base_attack * attack_multiplier * difficulty_multiplier, 0.0)
	health = max_health
	defence = base_defense

	# Floating mode: no floor and no "up/down", ideal for flying enemies.
	if flying_enemy:
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	# Cooldown timer: when it finishes, the enemy can attack again.
	_attack_timer = Timer.new()
	_attack_timer.one_shot = true
	_attack_timer.wait_time = attack_cooldown
	_attack_timer.timeout.connect(func(): _can_attack = true)
	add_child(_attack_timer)

	if grab_chance > 0.0:
		_grab = _make_grab()
	if _grab != null:
		_grab.name = "EnemyGrab"
		_grab.setup(self)
		add_child(_grab)

	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)

	if attack_range:
		# Store the original offset so it can be mirrored when turning.
		_attack_range_offset_x = absf(attack_range.position.x)
		attack_range.body_entered.connect(_on_attack_range_body_entered)
		attack_range.body_exited.connect(_on_attack_range_body_exited)

	if flee_area:
		flee_area.body_entered.connect(_on_flee_area_body_entered)
		flee_area.body_exited.connect(_on_flee_area_body_exited)

	if projectile_spawn:
		_projectile_spawn_offset_x = absf(projectile_spawn.position.x)


## Difficulty for a spawn at `meters` from the start, after `days` completed
## cycles and at night. Shared by the probe and the debug overlay.
static func difficulty_for(meters: int, days: int, night: bool) -> float:
	var distance_km := maxf(float(meters), 0.0) / 1000.0
	# Exponential-ish growth that stays near 1 until ~30 km and becomes very
	# noticeable from there (no cap, T-0210).
	var distance_factor := exp(distance_km / DIFFICULTY_DISTANCE_SCALE_KM)
	var day_factor := 1.0 + DIFFICULTY_PER_DAY * float(maxi(days, 0))
	var total := distance_factor * day_factor
	if night:
		total *= DIFFICULTY_NIGHT
	return total


## Reads the run state at spawn: distance, completed days and whether it is
## night. Falls back to 1.0 outside `game.tscn` (tests, dungeon scenes).
func _spawn_difficulty() -> float:
	var scene := get_tree().current_scene
	if scene == null:
		return 1.0
	var meters := 0
	var world := scene.get_node_or_null("map")
	if world != null and world.has_method("meters_at"):
		meters = int(world.call("meters_at", global_position.x))
	var days := 0
	var night := false
	var cycle := scene.get_node_or_null("day_night") as DayNightCycle
	if cycle != null:
		days = cycle.days_elapsed()
		night = cycle.is_night()
	return difficulty_for(meters, days, night)


func _physics_process(delta: float) -> void:
	if _is_dead:
		return

	if _slow_timer > 0.0:
		_slow_timer = maxf(_slow_timer - delta, 0.0)
		if _slow_timer <= 0.0:
			_slow_factor = 1.0
	if _immobilize_timer > 0.0:
		_immobilize_timer = maxf(_immobilize_timer - delta, 0.0)
	_update_dots(delta)
	_update_poison(delta)
	if _is_dead:
		return

	# Flying enemies are not affected by gravity.
	if not flying_enemy and not is_on_floor():
		velocity.y += gravity * delta

	if _being_finished:
		if _finisher_impulse != Vector2.ZERO:
			velocity = _finisher_impulse
			_finisher_impulse = Vector2.ZERO
		elif is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		move_and_slide()
		return

	if _grab != null and _grab.is_busy():
		_grab.step(delta)
		# A charge also climbs one-tile steps, like walking does.
		if not flying_enemy and is_on_floor() and velocity.x != 0.0:
			_try_step_up(signf(velocity.x))
		move_and_slide()
		return

	# Merchant safe zone (T-0104): no chasing and no attacking near a stall.
	if _in_shop_zone():
		_is_attacking = false
		_decelerate()
		_play_animation(idle_animation)
		move_and_slide()
		return

	# While attacking it brakes; otherwise it decides what to do.
	if _is_attacking:
		_decelerate()
	elif _immobilize_timer > 0.0:
		_stop()
		_play_animation(idle_animation)
	else:
		_update_behavior(delta)

	# Automatic step-up for ground enemies.
	if not flying_enemy and is_on_floor() and velocity.x != 0.0:
		_try_step_up(signf(velocity.x))

	move_and_slide()


func _try_step_up(direction: float) -> void:
	# Same check as the player: real body shape, not rays at mid-height
	# (the origin is above the feet). The lift is validated with a shape query
	# so a body that ends up glued to the step face does not lift and fall in a
	# loop (T-0129).
	if flying_enemy or not is_on_floor() or direction == 0.0:
		return
	if _step_shape == null:
		_step_shape = _find_step_shape()
	if _step_shape == null:
		return
	# First contact ahead, up to the distance advanced this frame.
	var delta := get_physics_process_delta_time()
	var lookahead := clampf(absf(velocity.x) * delta, 2.0, step_height) + 1.0
	var forward_distance := 0.0
	for px in range(1, int(ceil(lookahead)) + 1):
		if test_move(global_transform, Vector2(direction * float(px), 0.0)):
			forward_distance = minf(float(px) + 1.0, lookahead)
			break
	if forward_distance <= 0.0 or forward_distance >= lookahead - 0.001:
		return
	var forward := Vector2(direction * forward_distance, 0.0)
	# Lowest lift that clears the step both vertically and horizontally, with a
	# real surface under the new position.
	for px in range(1, int(step_height) + 2):
		var probe := global_transform
		probe.origin.y -= float(px)
		if _shape_overlaps_solid(probe):
			continue
		var destination := probe
		destination.origin.x += forward.x
		if _shape_overlaps_solid(destination):
			continue
		if not test_move(destination, Vector2.DOWN * 2.0, null, 0.0, false):
			continue
		global_position.y -= float(px)
		velocity.y = 0.0
		return


## Body collider used by the step assist (first rectangular shape of the tree).
func _find_step_shape() -> CollisionShape2D:
	for node in find_children("*", "CollisionShape2D", true, false):
		var shape_node := node as CollisionShape2D
		if shape_node != null and shape_node.shape is RectangleShape2D:
			return shape_node
	return null


## True when the body collider at `probe` overlaps a solid (touching the floor
## does not count). `test_move` cannot answer this: a body already 1 px inside
## the step is reported as "recovering", not as a collision (T-0129).
func _shape_overlaps_solid(probe: Transform2D) -> bool:
	if _step_shape == null or _step_shape.shape == null:
		return false
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _step_shape.shape
	params.transform = probe * _step_shape.transform
	params.collide_with_areas = false
	params.collide_with_bodies = true
	params.exclude = [get_rid()]
	var space := get_world_2d().direct_space_state
	return not space.intersect_shape(params, 1).is_empty()


# ---------------------------------------------------------------------------
# Movement (split by type: ground = X only, flying = X and Y)
# ---------------------------------------------------------------------------

## Brakes gradually.
func _decelerate() -> void:
	if flying_enemy:
		velocity = velocity.move_toward(Vector2.ZERO, speed_movement)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed_movement)


## Stops abruptly (used when attacking or while in range).
func _stop() -> void:
	if flying_enemy:
		velocity = Vector2.ZERO
	else:
		velocity.x = 0.0


## to_player: vector from the enemy to the player.
func _chase(to_player: Vector2) -> void:
	if flying_enemy:
		velocity = to_player.normalized() * _current_speed()
	else:
		velocity.x = signf(to_player.x) * _current_speed()
	_play_animation(move_animation)


## Moves away from the player (opposite direction to to_player).
func _flee(to_player: Vector2) -> void:
	if flying_enemy:
		velocity = - to_player.normalized() * _current_speed()
	else:
		velocity.x = - signf(to_player.x) * _current_speed()
	_play_animation(move_animation)


# ---------------------------------------------------------------------------
# Behavior
# ---------------------------------------------------------------------------

## Re-checks the areas against the player.
## Useful after teleports or other sudden position changes,
## because body_entered/exited signals become stale.
func _refresh_area_flags() -> void:
	if not is_instance_valid(_player):
		return
	if attack_range:
		_player_in_attack_range = attack_range.overlaps_body(_player)
	if flee_area:
		_player_in_flee_range = flee_area.overlaps_body(_player)


## Priority: flee > attack > chase.
func _update_behavior(_delta: float) -> void:
	if _immobilize_timer > 0.0:
		_stop()
		_play_animation(idle_animation)
		return
	if not is_instance_valid(_player):
		_decelerate()
		_play_animation(idle_animation)
		return

	var to_player := _player.global_position - global_position
	# The enemy always looks at the player (the margin avoids flicker when overlapping).
	if absf(to_player.x) > 5.0:
		_set_facing_direction(to_player.x < 0.0)

	if flee_enemy and _player_in_flee_range:
		_flee(to_player)
	elif _player_in_attack_range:
		_stop()
		if _can_attack:
			if _grab == null or not _grab.try_start(_player):
				_start_attack()
		else:
			_play_animation(idle_animation)
	else:
		_chase(to_player)


## True when the enemy hurts with its own contact hitbox (wolf), so the player
## does not add the generic body-contact hit on top of it.
func uses_custom_contact_damage() -> bool:
	# A grab leaps onto the player: its touch is the grab, not a hit.
	return _grab != null and _grab.is_busy()


## True while crossing this body must not apply the generic body-contact hit
## (the storm wizard's dash is only a reposition, T-0195).
func is_harmless_contact() -> bool:
	return false


# ---------------------------------------------------------------------------
# Ambient leaves (T-0096)
# ---------------------------------------------------------------------------

func is_attacking_now() -> bool:
	return _is_attacking


## Approximate world box of the body, used to nudge ground and falling leaves.
func hurt_rect() -> Rect2:
	var rect := Rect2(global_position - Vector2(14.0, 28.0), Vector2(28.0, 56.0))
	for node in find_children("*", "CollisionShape2D", true, false):
		var shape_node := node as CollisionShape2D
		if shape_node == null or shape_node.shape == null or _under_area(shape_node):
			continue
		var shape_rect := _collision_rect(shape_node)
		if shape_rect.size != Vector2.ZERO:
			rect = rect.merge(shape_rect)
	return rect


## World box of the body collider alone.
func body_rect() -> Rect2:
	if _step_shape == null:
		_step_shape = _find_step_shape()
	var rect := _collision_rect(_step_shape)
	return rect if rect.size != Vector2.ZERO else hurt_rect()


## World rectangles of the attack area while the attack is active.
func attack_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if not _is_attacking:
		return rects
	# Ranged enemies have no melee box: their `attack_range` is only the
	# targeting radius (the archer's is a 180 px circle scaled ×2), so feeding it
	# to the leaf FX flipped every leaf in a 720 px square (T-0132).
	if ranged_enemy:
		return rects
	if attack_range != null:
		for node in attack_range.find_children("*", "CollisionShape2D", true, false):
			var shape_rect := _collision_rect(node as CollisionShape2D)
			if shape_rect.size != Vector2.ZERO:
				rects.append(shape_rect)
	if rects.is_empty():
		# Fallback for enemies whose attack is a contact/timer hit.
		rects.append(Rect2(global_position - Vector2(30.0, 34.0), Vector2(60.0, 68.0)))
	return rects


func _collision_rect(shape_node: CollisionShape2D) -> Rect2:
	if shape_node == null or shape_node.shape == null:
		return Rect2()
	var shape_scale := shape_node.global_transform.get_scale()
	if shape_node.shape is RectangleShape2D:
		# attack_range lives under flip_pivot, whose scale.x is -1 when the
		# enemy faces left. Keep the world size positive or Godot rejects the
		# rectangle in has_point()/get_center().
		var size := (shape_node.shape as RectangleShape2D).size * shape_scale
		size = Vector2(absf(size.x), absf(size.y))
		return Rect2(shape_node.global_position - size * 0.5, size)
	if shape_node.shape is CircleShape2D:
		var radius := absf(
			(shape_node.shape as CircleShape2D).radius * maxf(shape_scale.x, shape_scale.y)
		)
		return Rect2(shape_node.global_position - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
	return Rect2()


func _under_area(shape_node: CollisionShape2D) -> bool:
	var parent := shape_node.get_parent()
	while parent != null:
		if parent is Area2D:
			return true
		parent = parent.get_parent()
	return false


# ---------------------------------------------------------------------------
# Attack
# ---------------------------------------------------------------------------

## Grab move of this enemy (`scripts/enemies/grabs/`); null = it has none.
func _make_grab() -> EnemyGrab:
	return null


func _start_attack() -> void:
	_is_attacking = true
	_can_attack = false
	_attack_timer.start(attack_cooldown)
	_play_animation(attack_animation, true)

	# Wait for the impact moment (synced with the animation).
	await get_tree().create_timer(attack_impact_delay).timeout
	if _is_dead:
		return
	_perform_attack()

	# Wait for the animation to finish before releasing the enemy.
	var remaining := attack_duration - attack_impact_delay
	if remaining > 0.0:
		await get_tree().create_timer(remaining).timeout
	if _is_dead:
		return

	_is_attacking = false


## Decision point: projectile if ranged, direct hit if not.
func _perform_attack() -> void:
	if ranged_enemy:
		_shoot_projectile()
	else:
		_perform_melee_hit()


func _perform_melee_hit() -> void:
	if not attack_range:
		return
	for body in attack_range.get_overlapping_bodies():
		if _is_valid_target(body):
			_deal_damage_to(body)


## Instantiates the projectile and passes it direction, speed and damage.
## The projectile is responsible for colliding and dealing damage.
func _shoot_projectile() -> void:
	if not projectile:
		push_warning("%s is a ranged_enemy but has no 'projectile' assigned." % name)
		return

	var parent := get_parent()
	if parent == null:
		return

	var proj := projectile.instantiate() as Node2D
	if not proj:
		push_warning("The root of the 'projectile' scene must be a Node2D.")
		return

	# Add to the tree first, then position it, so global_position is reliable.
	parent.add_child(proj)
	var spawn_pos := _get_projectile_spawn_position()
	proj.global_position = spawn_pos
	var dir := _get_projectile_direction(spawn_pos)

	# Expected contract: setup(direction: Vector2, speed: float, damage: float, shooter: Node2D)
	if proj.has_method("setup"):
		proj.setup(dir, projectile_speed, _get_projectile_damage(), self)
	elif "direction" in proj:
		# Compatibility with old projectiles that only expose the 'direction' property.
		proj.set("direction", dir)
		proj.rotation = dir.angle()
	else:
		push_warning("The projectile scene has neither setup(direction, speed, damage, shooter) nor 'direction'.")


func _get_projectile_spawn_position() -> Vector2:
	if projectile_spawn:
		return projectile_spawn.global_position
	return global_position


## Aims at the player if still detected; otherwise shoots where the enemy faces.
func _get_projectile_direction(from: Vector2) -> Vector2:
	if is_instance_valid(_player):
		return (_player.global_position - from).normalized()
	return Vector2.LEFT if _is_facing_left else Vector2.RIGHT


func _get_projectile_damage() -> float:
	return base_attack if projectile_damage < 0.0 else projectile_damage


func _deal_damage_to(body: Node2D) -> void:
	# If the target supports knockback we pass our position and ourselves so
	# passives such as Life Sentence or Skull can identify the attacker.
	if body.has_method("take_damage_from"):
		body.take_damage_from(base_attack, global_position, 0.0, 0.0, 0.0, self)
	else:
		body.take_damage(base_attack)
	# A poisonous enemy leaves the status on whoever it hits (T-0145).
	if poison_dps > 0.0 and poison_seconds > 0.0 and body.has_method("apply_poison"):
		body.call("apply_poison", poison_dps, poison_seconds)


# ---------------------------------------------------------------------------
# Facing and animation
# ---------------------------------------------------------------------------

func _set_facing_direction(look_left: bool) -> void:
	if _is_facing_left == look_left:
		return
	_is_facing_left = look_left

	# If the original sprite faces left, the flip logic is reversed.
	var flipped := look_left if sprite_faces_right else not look_left

	# With flip_pivot everything is flipped at once.
	if flip_pivot:
		flip_pivot.scale.x = -1.0 if flipped else 1.0
		return

	# No pivot: flip the sprite and mirror the hitbox and spawn point by hand.
	if sprite:
		sprite.flip_h = flipped
	if attack_range:
		attack_range.position.x = - _attack_range_offset_x if look_left else _attack_range_offset_x
	if projectile_spawn:
		projectile_spawn.position.x = - _projectile_spawn_offset_x if look_left else _projectile_spawn_offset_x


## With force = true it restarts the animation even if it is already the current one (useful when attacking).
func _play_animation(anim_name: StringName, force: bool = false) -> void:
	if _is_attacking and not force:
		return
	if not sprite or not sprite.sprite_frames:
		return
	if not sprite.sprite_frames.has_animation(anim_name):
		return

	if sprite.animation != anim_name or force:
		sprite.play(anim_name)


# ---------------------------------------------------------------------------
# Detection
# ---------------------------------------------------------------------------

## Checks whether the body is a valid target (mainly the player).
func _is_valid_target(body: Node2D) -> bool:
	return body.is_in_group("player")


func _on_detection_area_body_entered(body: Node2D) -> void:
	if _is_valid_target(body):
		_player = body as CharacterBody2D


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_player_in_attack_range = false
		_player_in_flee_range = false


func _on_attack_range_body_entered(body: Node2D) -> void:
	if _is_valid_target(body):
		_player_in_attack_range = true


func _on_attack_range_body_exited(body: Node2D) -> void:
	if _is_valid_target(body):
		_player_in_attack_range = false


func _on_flee_area_body_entered(body: Node2D) -> void:
	if _is_valid_target(body):
		_player_in_flee_range = true


func _on_flee_area_body_exited(body: Node2D) -> void:
	if _is_valid_target(body):
		_player_in_flee_range = false


# ---------------------------------------------------------------------------
# Health and death
# ---------------------------------------------------------------------------

func take_damage(amount: float, critical: bool = false) -> void:
	if _is_dead:
		return
	var damage := amount * (amount / (amount + defence))
	health = maxf(health - damage, 0.0)
	var fx := _fx()
	if fx:
		fx.call("enemy_hit", global_position + Vector2(0.0, -20.0), damage, critical, blood_color, has_blood and not shatters, shatters, shatter_color)
	if health <= 0.0:
		_die()
	else:
		_flash_hit()


func _die() -> void:
	_is_dead = true
	_clear_poison()
	var fx := _fx()
	if fx:
		fx.call("enemy_death", global_position + Vector2(0.0, -20.0), blood_color, has_blood and not shatters, shatters, shatter_color)
	if _grab != null:
		_grab.cancel()
	died.emit()
	_is_attacking = false
	_can_attack = false
	_player = null
	_player_in_attack_range = false
	_player_in_flee_range = false
	velocity = Vector2.ZERO
	if sprite:
		sprite.stop()
	# set_deferred because 'monitoring' cannot be changed during a physics callback.
	if detection_area:
		detection_area.set_deferred("monitoring", false)
	if attack_range:
		attack_range.set_deferred("monitoring", false)
	if flee_area:
		flee_area.set_deferred("monitoring", false)
	_notify_player_kill()
	_drop_loot()
	_on_death()


# ---------------------------------------------------------------------------
# Finisher (`PlayerFinisher`)
# ---------------------------------------------------------------------------

## True when the player may finish this enemy off right now.
func can_be_finished() -> bool:
	if finisher_health_ratio <= 0.0 or _is_dead or _being_finished or flying_enemy:
		return false
	if _grab != null and _grab.is_busy():
		return false
	return health <= max_health * finisher_health_ratio


## The finisher starts: the enemy freezes in place and stops any attack.
func begin_finisher() -> void:
	_being_finished = true
	_is_attacking = false
	_can_attack = false
	velocity = Vector2.ZERO
	if _grab != null:
		_grab.cancel()
	_play_animation(idle_animation, true)
	if sprite:
		sprite.pause()


## The finisher was interrupted (the player died, left...): back to the fight.
func end_finisher() -> void:
	if not _being_finished or _is_dead:
		return
	_being_finished = false
	_can_attack = true
	if sprite:
		sprite.play()


## Finisher: throws the body (it flies with gravity and lands on the floor).
func finisher_push(push: Vector2) -> void:
	_finisher_impulse = push


## The last blow of the finisher: always lethal, whatever the defence.
## `show_hit` false when the finisher already showed the blow itself.
func finish_off(show_hit: bool = true) -> void:
	if _is_dead:
		return
	var dealt := health
	health = 0.0
	var fx := _fx()
	if fx and show_hit:
		fx.call("enemy_hit", global_position + Vector2(0.0, -20.0), dealt, true, blood_color, has_blood and not shatters, shatters, shatter_color)
	_die()


## Children can override it for death animations.
func _on_death() -> void:
	queue_free()


## Slows the enemy (frog tongue): 0.5 = half speed.
func apply_slow(multiplier: float, seconds: float) -> void:
	if _is_dead:
		return
	_slow_factor = clampf(multiplier, 0.1, 1.0)
	_slow_timer = maxf(seconds, 0.0)


## Adds a burn. Normal burns respect `max_stacks`; a special burn is separate.
func apply_burn(dps: float, seconds: float, max_stacks: int = 5, special: bool = false) -> void:
	if _is_dead or dps <= 0.0 or seconds <= 0.0:
		return
	if special:
		if has_special_burn():
			return
	else:
		if get_burn_count() >= max_stacks:
			return
	_burns.append({
		"dps": dps,
		"remaining": seconds,
		"special": special,
	})


## Number of normal burns (special burns are excluded).
func get_burn_count() -> int:
	var count := 0
	for burn in _burns:
		if not bool(burn.get("special", false)):
			count += 1
	return count


func has_special_burn() -> bool:
	for burn in _burns:
		if bool(burn.get("special", false)):
			return true
	return false


## Any damage-over-time effect is active.
func has_dot() -> bool:
	return not _burns.is_empty() or has_poison()


## Poison damage per second in effect right now (0 = not poisoned).
func poison_dps_now() -> float:
	return _poison_dps


func has_poison() -> bool:
	return _poison_timer > 0.0


## Applies poison (T-0145). It does not stack: the strongest dose and the
## longest time win, so a hit renews the status instead of piling up.
func apply_poison(dps: float, seconds: float) -> void:
	if _is_dead or dps <= 0.0 or seconds <= 0.0:
		return
	var fresh := not has_poison()
	_poison_dps = maxf(_poison_dps, dps)
	_poison_timer = maxf(_poison_timer, seconds)
	if fresh:
		_start_poison_fx()
	_apply_poison_tint()


## Green pool under the body and the aura over it, when the VFX are on.
func _start_poison_fx() -> void:
	var fx := _fx()
	if fx != null and fx.has_method("poison_pool"):
		fx.call("poison_pool", global_position + Vector2(0.0, 20.0), 2.5, 0.7)
	if sprite == null or _poison_aura != null:
		return
	var fx_node := _fx()
	if fx_node != null and fx_node.has_method("poison_vfx_enabled") and not bool(fx_node.call("poison_vfx_enabled")):
		return
	_poison_aura = PoisonAura.new()
	_poison_aura.name = "PoisonAura"
	add_child(_poison_aura)
	_poison_aura.play(sprite)


func _update_poison(delta: float) -> void:
	if _poison_timer <= 0.0:
		return
	_poison_timer = maxf(_poison_timer - delta, 0.0)
	_poison_tick += delta
	if _poison_tick >= 1.0:
		var damage := _poison_dps * _poison_tick
		_poison_tick = 0.0
		_apply_poison_damage(damage)
	if _poison_timer <= 0.0:
		_clear_poison()


func _apply_poison_damage(amount: float) -> void:
	if _is_dead or amount <= 0.0:
		return
	var fx := _fx()
	if fx:
		fx.call("poison_tick", global_position + Vector2(0.0, -20.0), amount)
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		_die()


func _clear_poison() -> void:
	_poison_dps = 0.0
	_poison_timer = 0.0
	_poison_tick = 0.0
	if _poison_aura != null and is_instance_valid(_poison_aura):
		_poison_aura.stop()
	_poison_aura = null
	_apply_poison_tint()


## Green while poisoned; the damage flash comes back to this, not to white.
func _apply_poison_tint() -> void:
	if sprite == null:
		return
	if _hit_tween != null and _hit_tween.is_valid():
		return
	sprite.modulate = _base_tint()


func _base_tint() -> Color:
	return POISON_TINT if has_poison() else Color.WHITE


func apply_immobilize(seconds: float) -> void:
	if _is_dead:
		return
	_immobilize_timer = maxf(_immobilize_timer, seconds)


func _update_dots(delta: float) -> void:
	if _burns.is_empty():
		_dot_tick = 0.0
		return
	for i in range(_burns.size() - 1, -1, -1):
		_burns[i]["remaining"] = float(_burns[i]["remaining"]) - delta
		if float(_burns[i]["remaining"]) <= 0.0:
			_burns.remove_at(i)
	if _burns.is_empty():
		_dot_tick = 0.0
		return
	_dot_tick += delta
	if _dot_tick < 1.0:
		return
	var total := 0.0
	for burn in _burns:
		total += float(burn["dps"]) * _dot_tick
	_dot_tick = 0.0
	if total > 0.0:
		_apply_dot_damage(total)


## DOT damage ignores defence and does not flash the sprite on every tick.
func _apply_dot_damage(amount: float) -> void:
	if _is_dead:
		return
	var fx := _fx()
	if fx:
		fx.call("burn_tick", global_position + Vector2(0.0, -20.0), amount)
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		_die()


func _current_speed() -> float:
	return speed_movement * _slow_factor


## Items it can still drop: invalid ones, zero-chance ones and passives the
## player already has are excluded (collectables do not repeat).
func _available_drops() -> Array[LootEntry]:
	var available: Array[LootEntry] = []
	for entry in item_drops:
		if entry == null or entry.item == null or entry.drop_chance <= 0.0:
			continue
		if entry.item is PassiveItems and _player_has_passive(entry.item):
			continue
		available.append(entry)
	return available


## True if the player already has that passive equipped.
func _player_has_passive(item: PassiveItems) -> bool:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return false
	var passives := player.get_node_or_null("PlayerPassives")
	if passives == null or not passives.has_method("has_passive"):
		return false
	return bool(passives.call("has_passive", item))


## Notifies the player's passives (vampirism, greed...).
func _notify_player_kill() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var passives := player.get_node_or_null("PlayerPassives")
	if passives and passives.has_method("trigger_kill_passives"):
		passives.call("trigger_kill_passives", player, self)


func _drop_loot() -> void:
	var parent := get_parent()
	if parent == null:
		return
	_drop_coins(parent)
	_drop_item(parent)


## Coins always use their own roll and can be several.
func _drop_coins(parent: Node) -> void:
	var chance := minf(coin_drop_chance + _luck_drop_bonus() + _coin_drop_bonus(), 1.0)
	if randf() > chance:
		return
	for _i in coin_drop_amount:
		_spawn_pickup(DEFAULT_COIN, parent, null)


## A single roll for all items: the total chance is the sum of the
## entries. If it succeeds, one is picked weighted by its chance.
func _drop_item(parent: Node) -> void:
	var available := _available_drops()
	var total := 0.0
	for entry in available:
		total += entry.drop_chance
	if available.is_empty():
		return
	if randf() > minf(total + _luck_drop_bonus(), 1.0):
		return

	var roll := randf() * total
	var chosen: LootEntry = available.back()
	for entry in available:
		roll -= entry.drop_chance
		if roll <= 0.0:
			chosen = entry
			break
	for _i in randi_range(chosen.min_amount, chosen.max_amount):
		_spawn_pickup(ITEM_PICKUP_SCENE, parent, chosen.item)


## Instantiates a pickup and assigns the item before it enters the scene.
func _spawn_pickup(scene: PackedScene, parent: Node, item: Items) -> void:
	var pickup := scene.instantiate()
	if pickup == null:
		return
	if item != null and "item" in pickup:
		pickup.set("item", item)
	var offset_x := randf_range(-loot_drop_spread, loot_drop_spread)
	var offset_y := randf_range(-loot_drop_y, loot_drop_y)
	# The enemy origin is at its feet: a positive offset was born inside the
	# floor and the pickup settled buried. Drops always pop out upwards.
	var drop_position := global_position + Vector2(offset_x, -absf(offset_y) - 4.0)
	# Drops happen inside a physics callback (the death hit): adding an Area2D
	# during the query flush errors, so the pickup enters and is placed on the
	# next idle turn, still before its first physics tick. Assigning
	# global_position after parenting avoids adding the chunk offset twice.
	parent.add_child.call_deferred(pickup)
	pickup.set_deferred("global_position", drop_position)


## Extra drop percentage points given by the player's luck (luck = 5 → +5 %).
func _luck_drop_bonus() -> float:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not ("luck" in player):
		return 0.0
	return maxf(float(player.luck) * 0.01, 0.0)


## Extra coin chance contributed by the current player's passives.
func _coin_drop_bonus() -> float:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return 0.0
	var passives := player.get_node_or_null("PlayerPassives")
	if passives == null:
		return 0.0
	var list = passives.get("active_passives")
	if not (list is Array):
		return 0.0
	var bonus := 0.0
	for passive in list:
		if passive and passive.has_method("get_coin_drop_bonus"):
			bonus += float(passive.call("get_coin_drop_bonus"))
	return bonus


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


## Close enough to a merchant stall to be under its calm area (T-0104).
func _in_shop_zone() -> bool:
	for node in get_tree().get_nodes_in_group("merchant"):
		var merchant := node as Node2D
		if merchant == null or not is_instance_valid(merchant):
			continue
		if merchant.global_position.distance_to(global_position) <= SHOP_SAFE_RADIUS:
			return true
	return false


## Red flash when taking damage.
func _flash_hit() -> void:
	if not sprite:
		return
	if _hit_tween:
		_hit_tween.kill()
	sprite.modulate = Color(1.0, 0.2, 0.2)
	_hit_tween = create_tween()
	# Back to green while poisoned, white otherwise (T-0145).
	_hit_tween.tween_property(sprite, "modulate", _base_tint(), 0.15)
