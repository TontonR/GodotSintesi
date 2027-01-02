extends CharacterBody2D

## Emitted once when the player dies; the game root ends the run with it.
signal died
## Emitted when a perfect parry stops a hit, passing the attacker so it can
## react (the wolf stuns its charge).
signal parried(attacker: Node)
## Emitted after a normal jump starts (Trickster Codex charges).
signal jumped

# ==============================================================================
# CONFIGURATION AND VARIABLES
# ==============================================================================
# region Movement
@export_group("Movement")
@export var move_speed: float = 130.0
@export var acceleration: float = 750.0
@export var friction: float = 1000.0
@export var jump_velocity: float = -340.0
@export var gravity: float = 1400.0
@export var fall_gravity_multiplier: float = 1.6
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.12
## Maximum step height for auto step-up (1 tile = 16px).
@export var step_height: float = 16.0
## Duration of the visual step-up smoothing (s).
@export var step_duration: float = 0.08
## Most pixels the body travels in one physics call when the frame is long
## (debug x64 / a frame spike): gravity and speed then cover hundreds of pixels
## and `move_and_slide` can tunnel through the 16 px ground. Frames of 1/30 s
## or shorter never use it, so normal play keeps its speed.
const MAX_MOVE_PX_PER_FRAME := 16.0
## Shared UI theme for the HUD nodes this script builds when the scene lacks them.
const UI_THEME := preload("res://resources/ui/game_theme.tres")
## Anchor for the parry/block FX: slightly ahead of the torso, matched to the
## guard stance's shield front and mirrored with the facing direction.
const PARRY_FX_OFFSET := Vector2(4.0, 2.0)
## Horizontal pixels walked between two footsteps.
const STEP_DISTANCE := 44.0

## Poison status (T-0145): it refreshes instead of stacking, ticks once per
## second, ignores guard and shows "POISONED" in the HUD.
const POISON_TINT := Color(0.78, 1.0, 0.62)
var _poison_dps: float = 0.0
var _poison_timer: float = 0.0
var _poison_tick: float = 0.0
var _poison_aura: PoisonAura
## Burning visual when hit by a fire attack (Sprite Fusion `fire` on the
## player silhouette). Visual only: fire ticks stay direct damage.
var _burn_fx: SpriteFusionFire
var _poison_label: Label

# Sprite offset when stepping up: the body jumps up, the drawing does not.
var _visual_step_offset: float = 0.0
# Integer camera Y; steps are spread over several frames.
var _cam_y: float = NAN
## Player control; the fall intro disables it until landing.
var control_enabled: bool = true
## If false the camera does not follow the player (used by the fall intro).
var camera_follow_enabled: bool = true
## Castle door transition: gravity, collisions and input are off (the door
## layer carries the player between floors) and the run cycle keeps looping on
## the spot, as if walking inside the doorway.
var door_transition: bool = false
## Fall speed cap with control disabled (0 = no cap, px/s).
var fall_speed_cap: float = 0.0
## Spawn intro: keep the run cycle while control is off, so the appearance is
## the player running instead of an idle frame (`FallIntro`).
var spawn_run_animation: bool = false
## Spawn intro: while control is off, the body walks itself to the right until
## it is out of the bush (`FallIntro`, T-0142).
var spawn_auto_walk: bool = false
## Debug immortality (KP5): while active, takes no damage.
var immortal: bool = false
## Horizontal pull from an external source as a fraction of the move speed
## (-1..1): folded into the movement direction so the keys can still resist it
## and it can never outrun the player's own top speed. The wizard's black hole
## writes it every frame it is alive and clears it on the way out.
var pull_x: float = 0.0
## Vertical pull in px/s², added like gravity: the black hole drags you down
## when it sits below you, and it stacks with gravity instead of fighting the
## movement code.
var pull_y: float = 0.0
# Seconds of control lock after a knockup (wolf).
var _control_lock_timer: float = 0.0
# Temporary jump multiplier (mucus potion).
var _jump_bonus_factor: float = 1.0
var _jump_bonus_timer: float = 0.0
# Temporary additive movement-speed bonus (0.15 = +15%).
var _temporary_speed_bonus: float = 0.0
# Remaining seconds of the ice-axe chill (viking).
var _viking_curse_timer: float = 0.0
# Slow left by a hazard (poison puddle, T-0152): factor and remaining seconds.
var _slow_factor: float = 1.0
var _slow_timer: float = 0.0
# Ice freeze (Sprite Fusion freeze): while frozen, horizontal movement is
# locked until the ice breaks. Every freeze rolls 2-5 jumps (`_freeze_hits`);
# each jump cracks the shell and the last one thaws. The shell never times
# out. Attacks deal +40 % while frozen.
const FREEZE_JUMPS_MIN := 2
const FREEZE_JUMPS_MAX := 5
## Fraction of jump velocity kept while frozen: the knight hops inside the block.
const FREEZE_JUMP_FACTOR := 0.05
var _frozen: bool = false
var _freeze_hits: int = 0
var _freeze_hits_max: int = 0
var _freeze_vfx: Node2D
# Horizontal drag from a black hole (T-0165): px/s and remaining seconds.
var _pull_velocity: float = 0.0
var _pull_timer: float = 0.0
# Mucus particle emitter; created by passives and the slime potion.
var _moco_emitter: Node2D
# Run dust cadence and HUD pulse at low health.
var _run_dust_timer: float = 0.0
var _step_distance: float = 0.0
var _hud_pulse: float = 0.0
var _coins_tween: Tween
# endregion

# region Stats and Economy
@export_group("Stats and Economy")
@export var max_health: int = 100
@export var max_stamina: float = 100.0
@export var current_coins: int = 0
@export var initial_coins: int = 0

var health: int
var stamina: float
# endregion

# region Combat stats
@export_group("Combat stats")
## Attack speed multiplier (1 = normal; 1.25 = 25% faster).
@export var attack_speed: float = 1.0
## Base crit chance (0-1). Crit passives roll separately.
@export_range(0.0, 1.0, 0.01) var crit_chance: float = 0.05
## Damage multiplier for critical hits.
@export var crit_damage: float = 2.0
## Luck in percentage points: raises enemy drop chance.
@export var luck: float = 0.0
## Stats panel on the left of the HUD. On by default again (T-0151): it was
## hidden in T-0133, but it is part of the HUD the player expects.
@export var show_stats_panel: bool = true

@export_group("Viking curse")
## Seconds the ice-axe chill lasts; every new viking hit restarts the timer.
@export var viking_curse_duration: float = 3.0
## Attack speed multiplier while the chill is active.
@export var viking_curse_attack_speed: float = 0.6
## Move speed multiplier while the chill is active (it also slows
## attack-move, which is 38% of move speed).
@export var viking_curse_move_speed: float = 0.75
# endregion

# region Stamina mechanics
@export_group("Stamina costs")
@export var run_speed_multiplier: float = 1.7
@export var run_acceleration_multiplier: float = 1.3
@export var run_initial_cost: float = 7.0
@export var run_drain_per_second: float = 6.0
@export var guard_initial_cost: float = 10.0
@export var guard_drain_per_second: float = 14.4
## Fraction of max stamina taken when guard blocks a hit outside the perfect
## parry window (0.4 = 40 %).
@export_range(0.0, 1.0, 0.05) var guard_block_stamina_fraction: float = 0.4
@export var stamina_regen_per_second: float = 10.0
# endregion

# region Combat
@export_group("Combat")
@export var hitbox_damage: int = 20
@export var combo_window: float = 0.35
## Parry window when raising guard (s): a frontal hit inside
## this window is stopped with sparks and deals no damage.
@export var parry_window: float = 0.2
## Cooldown between parry windows (s): cannot re-arm before.
@export var parry_cooldown: float = 0.3
## Stamina returned by a parry (compensates the cost of raising guard).
@export var parry_stamina_refund: float = 30.0
## Health taken when walking through an enemy body (0 = no contact damage).
@export var body_contact_damage: int = 5
## Seconds before the same enemy can hurt the player again by contact.
@export var body_contact_cooldown: float = 1.0

const _ATTACK_ANIMS: Array[String] = ["attack_1", "attack_2", "attack_3"]
## Physics layer of the enemy bodies; the player only collides with the world.
const ENEMY_LAYER: int = 4
const STAMINA_COLOR: Color = Color(0.35, 0.82, 0.29, 1)
# endregion

# region OnReady nodes
@onready var sprite_pivot: Node2D = $SpritePivot
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var animated_sprite: AnimatedSprite2D = $SpritePivot/AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var attack_hitboxes: Array[Area2D] = [$AttackHitbox1, $AttackHitbox2, $AttackHitbox3]
@onready var hitbox_shapes: Array[CollisionShape2D] = [
	$AttackHitbox1/CollisionShape2D,
	$AttackHitbox2/CollisionShape2D,
	$AttackHitbox3/CollisionShape2D,
]
@onready var passives: PlayerPassives = get_node_or_null("PlayerPassives")
# endregion

# Internal state variables
var health_bar: ProgressBar
var health_label: Label
var stamina_bar: ProgressBar
var stamina_label: Label
var coins_label: Label
## Brief HUD notice under the meters (T-0124).
var _toast_label: Label
var _toast_tween: Tween

var _hitbox_offsets: Array[Vector2] = []
var _hitbox_shape_offsets: Array[Vector2] = []
var _active_hitbox: int = 0
var _hit_targets: Array = []

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_was_pressed: bool = false
var _facing_right: bool = true
var _is_attacking: bool = false
var _is_guarding: bool = false
var _is_running: bool = false
var _is_dead: bool = false
var _combo_index: int = 0
var _combo_timer: float = 0.0
# Remaining parry time since the guard was raised.
var _parry_timer: float = 0.0
# Cooldown that prevents re-arming the parry window by spamming guard.
var _parry_cooldown_timer: float = 0.0
# Brief visual reaction (sprite flash + recoil) of a perfect parry.
var _parry_react_tween: Tween
# Invisibility cloak: ignores hits while this is above zero.
var _invulnerability_timer: float = 0.0
# Attack button debounce between `_input` and `_unhandled_input`.
var _attack_button_down: bool = false
# Life sentence: next enemy that hits the player gets burned.
var _chain_armed: bool = false
var _chain_timer: float = 0.0
var _chain_burn_dps: float = 0.0
var _chain_burn_seconds: float = 0.0
var _chain_immobilize_seconds: float = 0.0
var _stats_values: Array[Label] = []
## Gold for the base value; red while the crit chance includes an item bonus.
var _stats_crit_bonus: bool = false
# Contact damage: seconds left before each enemy can hit again (instance id → time).
var _contact_cooldowns: Dictionary = {}
# Squash, lean and air frames of the sprite; never touches the physics.
var _motion: PlayerMotion
# Enemy holding the player right now, and seconds before another one can.
var _grabber: Node2D
var _grab_immunity: float = 0.0
## Written by the enemy that holds the player: sideways push in px/s and the
## animation to show.
var drag_speed: float = 0.0
var held_animation: StringName = &"hurt"
var _grab_zoom_tween: Tween


# ==============================================================================
# MAIN METHODS
# ==============================================================================
func _ready() -> void:
	health = max_health
	stamina = max_stamina
	current_coins = initial_coins
	
	animated_sprite.animation_finished.connect(_on_attack_finished)
	_motion = PlayerMotion.new(self, animated_sprite)
	jumped.connect(_motion.jump)
	
	for i in attack_hitboxes.size():
		_hitbox_offsets.append(attack_hitboxes[i].position + hitbox_shapes[i].position)
		_hitbox_shape_offsets.append(hitbox_shapes[i].position)
		attack_hitboxes[i].set_deferred("monitoring", false)
		attack_hitboxes[i].body_entered.connect(_on_attack_hitbox_body_entered)
		attack_hitboxes[i].area_entered.connect(_on_attack_hitbox_area_entered)
		
	_ensure_health_ui()
	_ensure_stamina_ui()
	_ensure_coins_ui()
	_ensure_stats_ui()
	_ensure_toast_ui()
	_update_health_ui()
	_update_stamina_ui()
	_update_coins_ui()
	_update_stats_ui()


func _process(delta: float) -> void:
	_update_stats_ui()
	var still := _is_dead or _is_attacking or _is_guarding or door_transition or is_grabbed()
	_motion.update(delta, _facing_right, still)
	# Low health: the bar pulses red so it's noticeable without looking at the number.
	if health_bar == null:
		return
	var ratio := float(health) / float(maxi(max_health, 1))
	if health > 0 and ratio <= 0.3:
		_hud_pulse += delta
		var pulse := 0.5 + 0.5 * sin(_hud_pulse * 7.0)
		health_bar.modulate = Color(1.0, 1.0 - 0.45 * pulse, 1.0 - 0.45 * pulse)
	elif health_bar.modulate != Color.WHITE:
		_hud_pulse = 0.0
		health_bar.modulate = Color.WHITE


func _try_step_up(direction: float) -> void:
	# Checked with the body's real shape: rays at mid height did not
	# see 1-tile steps (the origin is ~27 px above the feet).
	if not is_on_floor() or direction == 0.0:
		return
	# Look far enough ahead for the distance the body will cover this frame.
	# Use the *first* collision, not the whole frame: at high time scales the
	# frame reaches two steps and a single probe saw the second one, rejecting
	# the first. Climbing one step per frame lets the next frame handle the next.
	# The lookahead is capped to the same travel the body is allowed per call on
	# very long frames, so x64 still probes the first 16 px step instead of two.
	var lookahead := clampf(
		absf(velocity.x) * get_physics_process_delta_time(), 2.0, MAX_MOVE_PX_PER_FRAME
	) + 1.0
	var forward_distance := 0.0
	for px in range(1, int(ceil(lookahead)) + 1):
		if test_move(global_transform, Vector2(direction * float(px), 0.0)):
			# +1 px so the raised body actually overlaps the step for the
			# support probe instead of only touching its vertical face.
			forward_distance = minf(float(px) + 1.0, lookahead)
			break
	if forward_distance <= 0.0:
		return
	# If the first contact is at the very end of the frame's travel, lifting now
	# would leave the body level with the step edge but not on top of it. Let
	# `move_and_slide` stop against the face and step next frame, when the probe
	# has room to overlap the surface.
	if forward_distance >= lookahead - 0.001:
		return
	var forward := Vector2(direction * forward_distance, 0.0)
	# Lowest lift that frees the space ahead, in 1 px steps: a half block (the
	# ruins' half-height and half-width tiles) needs ~8, a whole tile ~16.
	# `safe_margin` 0 is what makes it exact: at that height the body rests
	# right on the surface instead of 1 px above it, so the player never leaves
	# the floor and consecutive half blocks can be climbed without falling.
	# Before (2026-11-24) the blind 17 px lift floated over half blocks, and the
	# first fix lifted the minimum plus 1 px, which made every step airborne.
	var lift := 0.0
	for px in range(1, int(step_height) + 2):
		var probe := global_transform
		probe.origin.y -= float(px)
		# `probe` has to clear the whole horizontal motion, not just the
		# step face: at high speed the body advances several pixels in a frame.
		# `recovery_as_collision` makes a body that already overlaps the step count
		# as blocked; without it a 15 px lift for a 16 px step passed the horizontal
		# test and left the feet 1 px inside the block (T-0121).
		if test_move(probe, forward, null, 0.0, true):
			continue
		# The raised body must have headroom both now and at the destination.
		var destination := probe
		destination.origin.x += forward.x
		# `test_move` cannot see a body that is already 1 px inside the step
		# (there is no motion left to collide with), and the ground at 7000 m
		# ended up accepting a 15 px lift for a 16 px step: the player climbed
		# half a pixel, fell back and repeated forever (T-0129). The destination
		# is checked with a real shape query instead.
		if _shape_overlaps_solid(destination):
			continue
		if test_move(probe, Vector2.UP, null, 0.0, true):
			continue
		if test_move(destination, Vector2.UP, null, 0.0, true):
			continue
		# Check support where the body will land. Checking under the current
		# position rejected every real step: once raised, the old floor is no
		# longer below the feet, even though the step ahead is solid.
		if not test_move(destination, Vector2.DOWN * 2.0, null, 0.0, false):
			continue
		lift = float(px)
		break
	if lift <= 0.0:
		return
	global_position += Vector2(0.0, -lift)
	# The body is resting on the new surface now. Keeping the gravity velocity
	# accumulated this frame would move it back into the step in `move_and_slide`
	# (noticeable at high time scales), leaving it 1 px below the next edge.
	velocity.y = 0.0
	_visual_step_offset += lift


## True when the body collider, moved to `probe`, overlaps any solid. Touching
## the surface of the step (feet exactly on top) does not count as overlap.
func _shape_overlaps_solid(probe: Transform2D) -> bool:
	if body_collision.shape == null:
		return false
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = body_collision.shape
	params.transform = probe * body_collision.transform
	params.collide_with_areas = false
	params.collide_with_bodies = true
	params.exclude = [get_rid()]
	var space := get_world_2d().direct_space_state
	return not space.intersect_shape(params, 1).is_empty()


## Splits a long physics frame into sub-steps that each advance at most
## `MAX_MOVE_PX_PER_FRAME`, so the body never tunnels through the 16 px ground.
## The velocity is restored afterwards: the player keeps the speed of the frame
## instead of being clamped to one step (T-0129). Frames of 1/30 s or shorter
## (normal play) are a single `move_and_slide`.
func _move_and_slide_substepped() -> void:
	var frame := get_physics_process_delta_time()
	var travel := maxf(absf(velocity.x), absf(velocity.y)) * frame
	var steps := clampi(ceili(travel / MAX_MOVE_PX_PER_FRAME), 1, 64)
	if frame <= 1.0 / 30.0 or steps <= 1:
		move_and_slide()
		return
	var real := velocity
	velocity = real / float(steps)
	for _i in steps:
		move_and_slide()
		if is_on_wall():
			break
	velocity.x = real.x
	# Vertical speed is only restored when it is not pressing into the floor
	# (same rule as the old clamp): otherwise the body would sink 1 px and the
	# next step-up would start from inside the ground.
	velocity.y = real.y if real.y <= 0.0 or not is_on_floor() else 0.0


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		_on_attack_button(true)
	elif event.is_action_released("attack"):
		_on_attack_button(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		_on_attack_button(true)
	elif event.is_action_released("attack"):
		_on_attack_button(false)


## Melee attack on press; the bow fires on its own after locking a target.
func _on_attack_button(pressed: bool) -> void:
	if not pressed:
		_attack_button_down = false
		return
	if _attack_button_down:
		return
	_attack_button_down = true
	if _is_dead or not control_enabled or is_grabbed():
		return
	_try_attack()


func _bow_passive() -> PassiveItems:
	if passives == null:
		return null
	for passive in passives.active_passives:
		if passive != null and passive.has_method("can_fire") and passive.has_method("fire_arrow"):
			return passive
	return null


## Tells the equipped bow which enemy the player just hit in melee.
func _lock_bow_target(target: Node) -> void:
	var bow := _bow_passive()
	if bow != null and bow.has_method("lock_target"):
		bow.call("lock_target", target)


## Debug: toggles immortality and returns the new state (KP5).
func toggle_immortal() -> bool:
	immortal = not immortal
	return immortal


## Debug: dry jump to test far zones. Cuts inertia and resets
## camera and visual step-up so the trip leaves no offsets.
func debug_teleport(offset: Vector2) -> void:
	global_position += offset
	velocity = Vector2.ZERO
	_visual_step_offset = 0.0
	sprite_pivot.position.y = 0.0
	_cam_y = NAN
	_update_camera()


func _physics_process(delta: float) -> void:
	if _is_dead:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.y += gravity * delta
		move_and_slide()
		return

	_update_poison(delta)
	if _is_dead:
		return

	if door_transition:
		# Castle floor change: the door layer tweens the position, so there is
		# no physics and no collision here. The walk cycle loops in place and
		# the camera follows the body exactly (no step smoothing).
		velocity = Vector2.ZERO
		_cam_y = NAN
		if camera_follow_enabled:
			_update_camera()
		animated_sprite.speed_scale = 1.0
		animated_sprite.play("run_right")
		return

	_grab_immunity = maxf(_grab_immunity - delta, 0.0)
	if is_grabbed():
		# Held by an enemy: no input at all, the prompt reads the keys.
		velocity.x = drag_speed
		velocity.y += gravity * delta
		_move_and_slide_substepped()
		_update_camera()
		_motion.track(delta, _facing_right)
		animated_sprite.speed_scale = 1.0
		animated_sprite.play(held_animation)
		return

	# No control (fall intro): no input, jump, attack or guard; the
	# fall speed is capped with `fall_speed_cap` so it's predictable.
	if not control_enabled:
		# Spawn intro: no input, but once on the ground the body runs himself to
		# the right until he leaves the bush (T-0142).
		var walk_speed := effective_move_speed() if spawn_auto_walk and is_on_floor() else 0.0
		velocity.x = move_toward(velocity.x, walk_speed, acceleration * delta)
		velocity.y += gravity * delta * fall_gravity_multiplier
		if fall_speed_cap > 0.0:
			velocity.y = minf(velocity.y, fall_speed_cap)
		_move_and_slide_substepped()
		if camera_follow_enabled:
			_update_camera()
		_motion.track(delta, _facing_right)
		_update_animation()
		return

	_control_lock_timer = maxf(_control_lock_timer - delta, 0.0)
	_jump_bonus_timer = maxf(_jump_bonus_timer - delta, 0.0)
	_viking_curse_timer = maxf(_viking_curse_timer - delta, 0.0)
	_slow_timer = maxf(_slow_timer - delta, 0.0)
	if _slow_timer <= 0.0:
		_slow_factor = 1.0
	_pull_timer = maxf(_pull_timer - delta, 0.0)
	_parry_timer = maxf(_parry_timer - delta, 0.0)
	_parry_cooldown_timer = maxf(_parry_cooldown_timer - delta, 0.0)
	_invulnerability_timer = maxf(_invulnerability_timer - delta, 0.0)
	_chain_timer = maxf(_chain_timer - delta, 0.0)
	if _chain_timer <= 0.0:
		_chain_armed = false
	if _jump_bonus_timer <= 0.0:
		_jump_bonus_factor = 1.0

	_update_stamina(delta)

	# For dust on landing: check if it came from the air before moving.
	var was_on_floor := is_on_floor()

	# Combo clock
	if not _is_attacking and _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo_index = 0

	# Gravity
	var current_gravity: float = gravity
	if velocity.y > 0.0:
		current_gravity *= fall_gravity_multiplier
	velocity.y += current_gravity * delta

	# Horizontal movement (A/D; arrows are left for the UI)
	var raw_direction: float = 0.0
	if Input.is_key_pressed(KEY_D):
		raw_direction += 1.0
	if Input.is_key_pressed(KEY_A):
		raw_direction -= 1.0

	var direction: float = raw_direction
	if _control_lock_timer > 0.0:
		direction = 0.0
	elif _is_guarding:
		direction = 0.0
	elif _is_attacking:
		if (_facing_right and raw_direction < 0.0) or (not _facing_right and raw_direction > 0.0):
			direction = 0.0
	elif _frozen:
		direction = 0.0

	# External pull (the wizard's black hole): folded into the direction as a
	# fraction of the move speed, so the player fights it with the keys instead
	# of being teleported, and it is capped by `effective_speed` like any walk.
	direction = clampf(direction + pull_x, -1.0, 1.0)

	# Auto step-up of 1-tile steps (before applying velocity)
	if is_on_floor() and direction != 0.0:
		_try_step_up(direction)

	# Sprite smoothing after step-up: the body is already up.
	if _visual_step_offset > 0.0:
		_visual_step_offset = move_toward(_visual_step_offset, 0.0, step_height / step_duration * delta)
		sprite_pivot.position.y = _visual_step_offset

	var effective_speed: float = effective_move_speed() * (1.0 + _temporary_speed_bonus) * (0.38 if _is_attacking else 1.0)
	var effective_accel: float = acceleration * (0.38 if _is_attacking else 1.0)
	
	if _is_running:
		effective_speed *= run_speed_multiplier
		effective_accel *= run_acceleration_multiplier
		
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * effective_speed, effective_accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	# Sprite and hitbox orientation
	if not _is_attacking:
		if direction > 0.0:
			_facing_right = true
		elif direction < 0.0:
			_facing_right = false
			
	sprite_pivot.scale.x = 1.0 if _facing_right else -1.0
	animated_sprite.flip_h = false

	var mirror: float = 1.0 if _facing_right else -1.0
	for i in attack_hitboxes.size():
		attack_hitboxes[i].position = Vector2(
			_hitbox_offsets[i].x * mirror - _hitbox_shape_offsets[i].x,
			_hitbox_offsets[i].y - _hitbox_shape_offsets[i].y
		)

	# Jump
	if _is_attacking or _is_guarding:
		_jump_buffer_timer = 0.0
		_jump_was_pressed = Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W)
	else:
		var jump_pressed: bool = Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W)
		var jump_just_pressed: bool = jump_pressed and not _jump_was_pressed

		if jump_just_pressed:
			_jump_buffer_timer = jump_buffer_time
		else:
			_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

		if is_on_floor():
			_coyote_timer = coyote_time
		else:
			_coyote_timer = maxf(_coyote_timer - delta, 0.0)

		if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
			velocity.y = jump_velocity * _jump_bonus_factor * (FREEZE_JUMP_FACTOR if _frozen else 1.0)
			_jump_buffer_timer = 0.0
			_coyote_timer = 0.0
			_dust_at(_feet_offset(), 4, 0.7)
			Sfx.play("player_jump", randf_range(0.95, 1.06))
			jumped.emit()
			_crack_freeze()

		if not jump_pressed and _jump_was_pressed and velocity.y < 0.0:
			velocity.y *= 0.45
			
		_jump_was_pressed = jump_pressed

	# External vertical pull (the wizard's black hole), integrated like gravity
	# so it stacks over the frames instead of fighting `move_toward`.
	velocity.y += pull_y * delta

	var landing_speed := velocity.y
	# A black hole keeps pulling for as long as it renews this every frame;
	# walking or jumping against it is still possible.
	if _pull_timer > 0.0:
		velocity.x += _pull_velocity
	# Debug x16-x64 / frame spikes: the frame is split into sub-steps of 16 px,
	# so the body cannot tunnel through the ground and still covers the real
	# distance (T-0129). Before, the velocity was clamped instead and the player
	# crawled at x64.
	_move_and_slide_substepped()
	if not was_on_floor and is_on_floor() and landing_speed > 140.0:
		Sfx.play("player_land", randf_range(0.94, 1.08))
		_dust_at(_feet_offset(), clampf(landing_speed / 70.0, 3.0, 9.0), 1.0)
	# Run dust: small and spaced so it doesn't cover the ground.
	if _is_running and is_on_floor() and absf(velocity.x) > 40.0:
		_run_dust_timer = maxf(_run_dust_timer - delta, 0.0)
		if _run_dust_timer <= 0.0:
			_run_dust_timer = 0.14
			_dust_at(_feet_offset() + Vector2(-signf(velocity.x) * 6.0, 0.0), 2, 0.55)
	_update_footsteps(delta)
	_update_camera()
	_motion.track(delta, _facing_right)
	_update_animation()
	_update_body_contact(delta)


## Distance-based footsteps; the surface follows the biome under the feet.
func _update_footsteps(delta: float) -> void:
	if not is_on_floor() or absf(velocity.x) < 30.0:
		_step_distance = 0.0
		return
	_step_distance += absf(velocity.x) * delta
	if _step_distance < STEP_DISTANCE:
		return
	_step_distance = 0.0
	Sfx.play(_step_cue(), randf_range(0.93, 1.07), -2.0)


func _step_cue() -> String:
	var dungeon := get_tree().get_first_node_in_group("dungeon_layer")
	if dungeon != null and bool(dungeon.call("is_inside")):
		return "step_stone"
	var world := get_tree().get_first_node_in_group("world_generator")
	if world != null and world.has_method("biome_at_world_x"):
		var biome := world.call("biome_at_world_x", global_position.x) as Biome
		if biome != null:
			match biome.display_name:
				"Desert":
					return "step_sand"
				"Snow":
					return "step_snow"
				"Cemetery":
					return "step_stone"
	return "step_grass"


# ==============================================================================
# COMBAT AND DAMAGE
# ==============================================================================
func _try_attack() -> void:
	if _is_dead or _is_attacking or _frozen:
		return
	# Combo passive hook (projectiles, empowered hits...).
	if passives:
		passives.trigger_attack_started_passives(
			self, _combo_index + 1, Vector2(1.0 if _facing_right else -1.0, 0.0)
		)
	var anim: String = _ATTACK_ANIMS[_combo_index]
	_is_attacking = true
	_active_hitbox = _combo_index
	set_hitbox_active(true)
	# Attack speed: accelerates the animation (and with it the combo cadence).
	animated_sprite.speed_scale = effective_attack_speed()
	animated_sprite.play(anim)
	Sfx.play("swing_%d" % (_combo_index + 1), randf_range(0.95, 1.08))
	_spawn_slash(_active_hitbox, anim)


## Sprite Fusion `slash` (T-0139, three shapes T-0149): attack 1 rises, 2 falls
## and 3 thrusts. The geometry is the artist's own smear of each swing (see
## `PlayerSlash`), so the arc sits on the blade instead of on the hitbox, and the
## duration is the animation's own. Player only.
func _spawn_slash(index: int, anim: String) -> void:
	if index < 0 or index >= hitbox_shapes.size():
		return
	var slash := PlayerSlash.new()
	slash.name = "PlayerSlash"
	add_child(slash)
	var swing: int = [PlayerSlash.SHAPE_UP, PlayerSlash.SHAPE_DOWN, PlayerSlash.SHAPE_THRUST][index]
	slash.play(_facing_right, _attack_seconds(anim), swing)


## Real duration of an attack animation with the current attack speed (s).
func _attack_seconds(anim: String) -> float:
	var frames := animated_sprite.sprite_frames
	if frames == null:
		return 0.3
	var count := frames.get_frame_count(anim)
	var speed := frames.get_animation_speed(anim)
	if count <= 0 or speed <= 0.0:
		return 0.3
	return float(count) / speed / maxf(animated_sprite.speed_scale, 0.05)


func _on_attack_finished() -> void:
	_is_attacking = false
	animated_sprite.speed_scale = 1.0
	set_hitbox_active(false)
	if animated_sprite.animation in _ATTACK_ANIMS:
		_combo_index = (_combo_index + 1) % _ATTACK_ANIMS.size()
		_combo_timer = combo_window
		_update_animation()


func set_hitbox_active(active: bool) -> void:
	for i in attack_hitboxes.size():
		attack_hitboxes[i].set_deferred("monitoring", active and i == _active_hitbox)
	if active:
		_hit_targets.clear()


## Read-only state and boxes for other systems (ambient leaves, T-0096).
func is_attacking_now() -> bool:
	return _is_attacking


func is_running_now() -> bool:
	return _is_running


func is_frozen_now() -> bool:
	return _frozen


func hurt_rect() -> Rect2:
	return _shape_rect(body_collision)


## World rectangles of the active sword hitbox(es).
func attack_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if not _is_attacking:
		return rects
	for i in attack_hitboxes.size():
		if not attack_hitboxes[i].monitoring:
			continue
		var rect := _shape_rect(hitbox_shapes[i])
		if rect.size != Vector2.ZERO:
			rects.append(rect)
	return rects


func _shape_rect(shape_node: CollisionShape2D) -> Rect2:
	if shape_node == null or shape_node.shape == null:
		return Rect2()
	var shape_scale := shape_node.global_transform.get_scale()
	if shape_node.shape is RectangleShape2D:
		# A mirrored parent (negative scale.x) used to return a Rect2 with a
		# negative width; Godot rejects those in has_point()/get_center().
		var size := (shape_node.shape as RectangleShape2D).size * shape_scale
		size = Vector2(absf(size.x), absf(size.y))
		return Rect2(shape_node.global_position - size * 0.5, size)
	if shape_node.shape is CircleShape2D:
		var radius := absf(
			(shape_node.shape as CircleShape2D).radius * maxf(shape_scale.x, shape_scale.y)
		)
		return Rect2(shape_node.global_position - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
	return Rect2()


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	_register_hit(body)


func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	_register_hit(area)


func _register_hit(target: Node) -> void:
	if not _is_attacking or target == self or _hit_targets.has(target):
		return
	# Armour a swing cannot dent (the wizard's orb): not a hit at all, so it
	# neither burns a slot in `_hit_targets` nor steals the bow lock-on.
	if target.has_method("is_destructible") and not target.is_destructible():
		return
	_hit_targets.append(target)
	_deal_damage(target)


## Lets player projectiles run the same damage passives as melee hits,
## plus the ranged-only ones (`trigger_projectile_passives`).
func modify_projectile_damage(target: Node, damage: float) -> float:
	if passives:
		var result := passives.trigger_attack_passives(target, damage)
		return passives.trigger_projectile_passives(target, result)
	return damage


func _deal_damage(target: Node) -> void:
	# Active passives can modify the hit damage.
	var damage := float(hitbox_damage)
	if passives:
		damage = passives.trigger_attack_passives(target, damage)
	# Player base crit: own roll, separate from crit passives.
	var critical := randf() < crit_chance
	if critical:
		damage *= crit_damage
	var final_damage := roundi(damage)
	_lock_bow_target(target)
	if target.has_method("take_damage"):
		if target is EnemyBase:
			target.take_damage(final_damage, critical)
		else:
			target.take_damage(final_damage)
	else:
		var parent := target.get_parent()
		if parent and parent.has_method("take_damage"):
			if parent is EnemyBase:
				parent.take_damage(final_damage, critical)
			else:
				parent.take_damage(final_damage)
	# Melee-only hit notification (Venom Bloom and other on-hit passives).
	if passives != null:
		passives.trigger_melee_hit_passives(
			target, _active_hitbox + 1, Vector2(1.0 if _facing_right else -1.0, 0.0)
		)


func take_damage(amount: int) -> void:
	_apply_damage(amount, true)


## New enemies (wolf, toad, demon) also send knockback, knockup and
## control lock; those that don't pass them behave as before.
## Returns true only when the hit removed health: guard, parry, i-frames and
## immortality return false, so a projectile can tell a clean hit from a stop.
func take_damage_from(
	amount: int,
	attacker_position: Vector2,
	knockback: float = 0.0,
	knockup_lock: float = 0.0,
	knockup: float = 0.0,
	attacker: Node = null,
	unblockable: bool = false
) -> bool:
	# Held by one enemy, the others wait: no damage and no push from them.
	if is_grabbed() and attacker != _grabber:
		return false
	var from_front := is_attack_from_front(attacker_position)
	# If guard (or parry) or the cloak stops the hit, there is no knockback.
	# Debug immortality does not change knockback: it still applies.
	var invulnerable := _invulnerability_timer > 0.0
	var applied := _apply_damage(amount, from_front, attacker, unblockable, attacker_position)
	if not applied and ((from_front and _is_guarding) or invulnerable):
		return false
	var away := signf(global_position.x - attacker_position.x)
	if is_zero_approx(away):
		away = -1.0 if _facing_right else 1.0
	if knockback > 0.0:
		velocity.x = away * knockback
	if knockup > 0.0:
		velocity.y = -knockup
	if knockup_lock > 0.0:
		_control_lock_timer = maxf(_control_lock_timer, knockup_lock)
	return applied


# --- Enemy grabs (`EnemyGrab`) ------------------------------------------------

func is_grabbed() -> bool:
	return _grabber != null and is_instance_valid(_grabber)


func grabber() -> Node2D:
	return _grabber if is_grabbed() else null


func can_be_grabbed() -> bool:
	return (
		control_enabled and not door_transition and not _is_dead and not is_grabbed()
		and not _frozen and _grab_immunity <= 0.0 and _invulnerability_timer <= 0.0
	)


## True inside the perfect guard window and facing `attacker_position`.
func is_parrying_from(attacker_position: Vector2) -> bool:
	return _is_guarding and _parry_timer > 0.0 and is_attack_from_front(attacker_position)


func begin_grab(enemy: Node2D, facing_right: bool) -> void:
	_grabber = enemy
	drag_speed = 0.0
	held_animation = &"hurt"
	_is_attacking = false
	_is_guarding = false
	_is_running = false
	_combo_index = 0
	set_hitbox_active(false)
	_facing_right = facing_right
	sprite_pivot.scale.x = 1.0 if _facing_right else -1.0
	_visual_step_offset = 0.0
	sprite_pivot.position.y = 0.0
	_tween_grab_zoom(1.25)


func end_grab() -> void:
	if _grabber == null:
		return
	if is_instance_valid(_grabber):
		# Both bodies still overlap: the contact hit must not follow at once.
		_contact_cooldowns[_grabber.get_instance_id()] = body_contact_cooldown * 1.5
	_grabber = null
	drag_speed = 0.0
	_motion.release()
	_grab_immunity = 4.0
	# The last SPACE of the prompt is still down: it is not a jump.
	_jump_was_pressed = true
	_jump_buffer_timer = 0.0
	_tween_grab_zoom(1.0)


## One key press against the grab: the body jerks.
func struggle(amount: float) -> void:
	_motion.jolt(amount)


## Moves and turns only the drawing while held (lifted, shaken, swallowed): world
## px from where he stands and radians. `snap` skips the smoothing.
func hold_pose(offset: Vector2, angle: float, snap: bool = false) -> void:
	_motion.hold(offset, angle, snap)


func _tween_grab_zoom(zoom: float) -> void:
	if not is_inside_tree():
		camera.zoom = Vector2.ONE
		return
	if _grab_zoom_tween and _grab_zoom_tween.is_valid():
		_grab_zoom_tween.kill()
	_grab_zoom_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_grab_zoom_tween.tween_property(camera, "zoom", Vector2(zoom, zoom), 0.22)


## Used by the demon's jet to know if guard stops the hit.
func is_guarding() -> bool:
	return _is_guarding


## True from `_die()` on: the run is over and nothing can be saved or revived.
func is_dead() -> bool:
	return _is_dead


func is_attack_from_front(attacker_position: Vector2) -> bool:
	if is_equal_approx(attacker_position.x, global_position.x):
		return true
	return (attacker_position.x > global_position.x) == _facing_right


## Which way the sprite looks right now (the no-honour warrior rolls to the
## side the player is not facing).
func is_facing_right() -> bool:
	return _facing_right


## Enemies are not solid, so crossing a body costs a contact hit: the space is
## queried with the player's own collider (its `collision_mask` is only the
## world) and each enemy can only hit again after `body_contact_cooldown`.
func _update_body_contact(delta: float) -> void:
	for id in _contact_cooldowns.keys():
		var left: float = _contact_cooldowns[id] - delta
		if left <= 0.0:
			_contact_cooldowns.erase(id)
		else:
			_contact_cooldowns[id] = left
	if body_contact_damage <= 0 or body_collision == null or body_collision.shape == null:
		return
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_collision.shape
	query.transform = body_collision.global_transform
	query.collision_mask = ENEMY_LAYER
	query.collide_with_areas = false
	query.collide_with_bodies = true
	for hit in get_world_2d().direct_space_state.intersect_shape(query, 12):
		var enemy := hit["collider"] as EnemyBase
		if enemy == null:
			continue
		# Enemies that already hurt with their own hitbox (wolf) must not take
		# a second contact hit on top of it.
		if enemy.uses_custom_contact_damage() or enemy.is_harmless_contact():
			continue
		var id := enemy.get_instance_id()
		if _contact_cooldowns.has(id):
			continue
		_contact_cooldowns[id] = body_contact_cooldown
		# Same path as an enemy hit, so a frontal guard or parry still stops it.
		take_damage_from(body_contact_damage, enemy.global_position, 0.0, 0.0, 0.0, enemy)


## Applies damage and returns true only if the hit actually removed health (guard
## and parry return false so the attacker does not push the player).
func _apply_damage(
	amount: int,
	from_front: bool,
	attacker: Node = null,
	unblockable: bool = false,
	attacker_position: Vector2 = Vector2.INF
) -> bool:
	if _is_dead or immortal or (is_grabbed() and attacker != _grabber):
		return false
	if _is_guarding and from_front and not unblockable:
		var aim := _parry_aim(attacker_position, attacker)
		var fx := _fx()
		# Parry: the hit lands inside the perfect guard window.
		if _parry_timer > 0.0:
			_parry_timer = 0.0
			_parry_cooldown_timer = parry_cooldown
			# Parrying returns stamina: keeps guard alive and rewards timing.
			restore_stamina(parry_stamina_refund)
			if fx:
				fx.call("parry", _parry_fx_position(), Color.TRANSPARENT, aim)
			_play_parry_react(aim)
			if attacker != null:
				parried.emit(attacker)
		else:
			# Normal block (not a perfect parry): costs a share of max stamina.
			spend_stamina(max_stamina * guard_block_stamina_fraction)
			if fx:
				fx.call("block", _parry_fx_position(), Color.TRANSPARENT, aim)
			if stamina <= 0.0:
				_is_guarding = false
				_parry_timer = 0.0
				Sfx.play("guard_break")
		# Guard stops the frontal hit (notice for block passives).
		if passives:
			passives.trigger_blocked_passives(self)
		return false
	if _invulnerability_timer > 0.0:
		_invulnerability_timer = 0.0
		return false
	# Frozen targets take 40 % more damage.
	var amount2 := amount
	if _frozen:
		amount2 = roundi(float(amount) * 1.4)
	# Active passives can reduce (or increase) incoming damage
	var final_amount := amount2
	if passives:
		final_amount = maxi(roundi(passives.trigger_take_damage_passives(float(amount), attacker)), 0)
	# Compact mucus eats flat damage (more particles, more defense).
	final_amount = maxi(final_amount - moco_defense(), 0)
	health = maxi(health - final_amount, 0)
	_update_health_ui()
	if final_amount > 0:
		_trigger_chain_perpetua(attacker)
		var fx := _fx()
		if fx:
			fx.call("player_hit", global_position + Vector2(0.0, -26.0), final_amount)
	if health <= 0:
		_die()
	return true


func heal(amount: int, big_fx: bool = false) -> void:
	health = mini(health + amount, max_health)
	_update_health_ui()
	if amount > 0:
		var fx := _fx()
		if fx:
			# Feet point: the heal VFX opens its floor light there and climbs the body.
			fx.call("heal", global_position + Vector2(0.0, 27.0), amount, big_fx)


## Invisibility cloak: ignores the next hit while the window is open.
func apply_invulnerability(seconds: float) -> void:
	_invulnerability_timer = maxf(_invulnerability_timer, seconds)


## Used by the teleport cast and other effects that briefly block input.
func apply_control_lock(seconds: float) -> void:
	_control_lock_timer = maxf(_control_lock_timer, seconds)


## Teleport item (T-0196): short hops stop before a wall; long teleports
## jump to the destination's ground and stream the chunks there first.
func teleport_forward(distance: float) -> void:
	if _is_dead:
		return
	Sfx.play("player_teleport")
	var direction := 1.0 if _facing_right else -1.0
	var total := maxf(distance, 0.0)
	var root := get_parent()
	var dungeon := root.get_node_or_null("DungeonLayer") if root != null else null
	var world := root.get_node_or_null("map") if root != null else null
	var in_dungeon := dungeon != null and dungeon.has_method("is_inside") and bool(dungeon.call("is_inside"))
	if total <= 96.0 or in_dungeon or world == null or not world.has_method("ground_y_at"):
		var remaining := total
		var step := 4.0
		while remaining > 0.0:
			var motion := Vector2(direction * minf(step, remaining), 0.0)
			if test_move(global_transform, motion):
				break
			global_position += motion
			remaining -= step
		velocity = Vector2.ZERO
		_visual_step_offset = 0.0
		sprite_pivot.position.y = 0.0
		_cam_y = NAN
		_update_camera()
		return
	var target_x := global_position.x + direction * total
	var target_y := float(world.call("ground_y_at", target_x)) - 4.0 * 16.0
	debug_teleport(Vector2(target_x - global_position.x, target_y - global_position.y))
	if world.has_method("refresh_chunks"):
		world.call("refresh_chunks")


## Life sentence: stores the effect that will hit the next enemy attacker.
func arm_chain_perpetua(
	burn_dps: float,
	burn_seconds: float,
	immobilize_seconds: float,
	arm_seconds: float
) -> void:
	_chain_armed = true
	_chain_timer = maxf(arm_seconds, 0.1)
	_chain_burn_dps = maxf(burn_dps, 0.0)
	_chain_burn_seconds = maxf(burn_seconds, 0.0)
	_chain_immobilize_seconds = maxf(immobilize_seconds, 0.0)


func _trigger_chain_perpetua(attacker: Node) -> void:
	if not _chain_armed or attacker == null:
		return
	var enemy := attacker
	for _i in 4:
		if enemy == null:
			return
		if enemy.has_method("apply_burn"):
			break
		enemy = enemy.get_parent()
	if enemy == null or not enemy.has_method("apply_burn"):
		return
	var burns := 0
	if enemy.has_method("get_burn_count"):
		burns = int(enemy.call("get_burn_count"))
	enemy.call("apply_burn", _chain_burn_dps, _chain_burn_seconds, 5, false)
	if burns > 0 and enemy.has_method("apply_immobilize"):
		enemy.call("apply_immobilize", _chain_immobilize_seconds)
	_chain_armed = false
	_chain_timer = 0.0


# ==============================================================================
# STATS (passives)
# ==============================================================================
## Raises max health without healing: the new gap stays empty.
func add_max_health(amount: int) -> void:
	max_health = maxi(max_health + amount, 1)
	health = mini(health, max_health)
	_update_health_ui()


## Raises max stamina; the current bar is clipped if needed.
func add_max_stamina(amount: float) -> void:
	max_stamina = maxf(max_stamina + amount, 1.0)
	stamina = minf(stamina, max_stamina)
	_update_stamina_ui()


## Flat extra damage per hit (mace or fang type passives).
func add_attack_bonus(amount: int) -> void:
	hitbox_damage = maxi(hitbox_damage + amount, 0)


## Flat extra speed in px/s (ogre nail type passives).
func add_speed_bonus(amount: float) -> void:
	move_speed = maxf(move_speed + amount, 0.0)


## Speed multiplier (light feet type passives).
func multiply_move_speed(factor: float) -> void:
	move_speed = maxf(move_speed * factor, 0.0)


## Temporary additive speed bonus (0.15 = +15%); the passive owns its timer.
func set_temporary_speed_bonus(bonus: float) -> void:
	_temporary_speed_bonus = maxf(bonus, 0.0)


## Extra attack speed multiplier (1.25 = +25%).
func add_attack_speed(amount: float) -> void:
	attack_speed = maxf(attack_speed + amount, 0.1)


## Attack speed as the combo should actually run it: the base stat, cut while
## the ice-axe chill (viking) is active.
func effective_attack_speed() -> float:
	return attack_speed * (viking_curse_attack_speed if _viking_curse_timer > 0.0 else 1.0)


## Move speed as the body should actually move it: the base stat, cut while the
## ice-axe chill (viking) is active or a hazard slow is on (T-0152). Everything
## derived from `move_speed` (including attack-move) follows automatically.
func effective_move_speed() -> float:
	var curse := viking_curse_move_speed if _viking_curse_timer > 0.0 else 1.0
	return move_speed * _slow_factor * curse


## Ice-axe chill: slows attack and move speed for `viking_curse_duration`.
## Re-applied by every viking hit, so it restarts instead of stacking.
func apply_viking_curse() -> void:
	_viking_curse_timer = viking_curse_duration


## Hazard slow (poison puddle): `multiplier` 0.8 = 20 % slower. It only touches
## the move speed, it never stacks (the strongest one wins) and it is renewed
## while the player stays inside, so walking out clears it.
func apply_slow(multiplier: float, seconds: float) -> void:
	if seconds <= 0.0:
		return
	var factor := clampf(multiplier, 0.1, 1.0)
	if _slow_timer > 0.0:
		factor = minf(factor, _slow_factor)
	_slow_factor = factor
	_slow_timer = maxf(_slow_timer, seconds)


## Ice freeze (Sprite Fusion freeze): locks horizontal movement and attacks
## until the player shatters the shell with jumps. The shell holds forever
## (no timer) and the number of jumps is rolled from 2-5 unless `hits` is
## given; while frozen every jump keeps only 5 % of its force. Frozen targets
## take 40 % more damage.
func apply_freeze(_seconds: float = 0.0, hits: int = 0) -> void:
	if _frozen:
		return
	if hits <= 0:
		hits = randi_range(FREEZE_JUMPS_MIN, FREEZE_JUMPS_MAX)
	hits = maxi(hits, 1)
	_frozen = true
	Sfx.play("ice_cast")
	_freeze_hits = hits
	_freeze_hits_max = hits
	_spawn_freeze_vfx()


func _spawn_freeze_vfx() -> void:
	if _freeze_vfx and is_instance_valid(_freeze_vfx):
		return
	var vfx: Node2D = load("res://scripts/player_freeze.gd").new()
	if vfx == null:
		return
	if vfx.has_method("setup"):
		vfx.call("setup", _freeze_hits)
	add_child(vfx)
	_freeze_vfx = vfx


func _crack_freeze() -> void:
	if not _frozen:
		return
	_freeze_hits = maxi(_freeze_hits - 1, 0)
	Sfx.play("freeze_crack", randf_range(0.95, 1.08))
	if _freeze_vfx and is_instance_valid(_freeze_vfx) and _freeze_vfx.has_method("crack"):
		_freeze_vfx.call("crack")
	if _freeze_hits <= 0:
		_thaw()


func _thaw() -> void:
	_frozen = false
	Sfx.play("ice_shatter")
	_freeze_hits = 0
	if _freeze_vfx and is_instance_valid(_freeze_vfx) and _freeze_vfx.has_method("shatter"):
		_freeze_vfx.call("shatter")
	_freeze_vfx = null

## Pull of the void wizard's black hole: adds horizontal speed towards `point`
## while the hole keeps renewing it. The player can fight it walking away.
func pull_towards(point: Vector2, strength: float, seconds: float = 0.05) -> void:
	if _is_dead or seconds <= 0.0:
		return
	var dir := signf(point.x - global_position.x)
	_pull_velocity = dir * maxf(strength, 0.0)
	_pull_timer = maxf(_pull_timer, seconds)


## Extra crit chance (0-1).
func add_crit_chance(amount: float) -> void:
	crit_chance = clampf(crit_chance + amount, 0.0, 1.0)


## Extra crit damage multiplier.
func add_crit_damage(amount: float) -> void:
	crit_damage = maxf(crit_damage + amount, 0.0)


## Extra luck percentage points.
func add_luck(amount: float) -> void:
	luck = maxf(luck + amount, 0.0)


## Jump multiplied for `seconds` (mucus potion).
func apply_jump_bonus(factor: float, seconds: float) -> void:
	_jump_bonus_factor = maxf(factor, 0.1)
	_jump_bonus_timer = maxf(seconds, 0.0)


## Creates (if needed) the mucus emitter and returns the current level.
func moco_emitter() -> Node2D:
	if _moco_emitter != null and is_instance_valid(_moco_emitter):
		return _moco_emitter
	var emitter_script := preload("res://scripts/collectables/moco_emitter.gd")
	_moco_emitter = emitter_script.new()
	_moco_emitter.name = "MocoEmitter"
	add_child(_moco_emitter)
	return _moco_emitter


## Flat defense given by mucus particles (compact mucus).
func moco_defense() -> float:
	if _moco_emitter == null or not is_instance_valid(_moco_emitter):
		return 0.0
	return float(_moco_emitter.call("get_defense"))


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


## Feet height above the body origin (the hitbox is 16×54 px and
## centered): dust must spawn at ground level, not mid height.
func _feet_offset() -> Vector2:
	var feet_y := 25.0
	if body_collision and body_collision.shape is RectangleShape2D:
		feet_y = (body_collision.shape as RectangleShape2D).size.y * 0.5 * body_collision.scale.y - 2.0
	return Vector2(0.0, feet_y)


func _dust_at(offset: Vector2, amount: float, strength: float = 1.0) -> void:
	var fx := _fx()
	if fx:
		fx.call("dust", global_position + offset, int(round(amount)), strength)


func _die() -> void:
	if _is_dead:
		return
	_is_dead = true
	Sfx.play("player_death")
	_clear_poison()
	_is_guarding = false
	_is_running = false
	_is_attacking = false
	_combo_index = 0
	_combo_timer = 0.0
	animated_sprite.speed_scale = 1.0
	set_hitbox_active(false)
	velocity = Vector2.ZERO
	animated_sprite.play("death")
	died.emit()


# ==============================================================================
# STAMINA AND COINS
# ==============================================================================
func add_coin(amount: int = 1) -> void:
	current_coins += amount
	_update_coins_ui()
	_pop_coins_ui()


## Restores the run stats from a save, clamped to the current maxima.
func restore_run_state(saved_health: int, saved_stamina: float, saved_coins: int) -> void:
	health = clampi(saved_health, 1, max_health)
	stamina = clampf(saved_stamina, 0.0, max_stamina)
	current_coins = maxi(saved_coins, 0)
	_update_health_ui()
	_update_stamina_ui()
	_update_coins_ui()


## Coin counter pop: grows and returns to its size.
func _pop_coins_ui() -> void:
	if coins_label == null:
		return
	coins_label.pivot_offset = coins_label.size * 0.5
	if _coins_tween and _coins_tween.is_valid():
		_coins_tween.kill()
	coins_label.scale = Vector2(1.28, 1.28)
	_coins_tween = create_tween()
	_coins_tween.tween_property(coins_label, "scale", Vector2.ONE, 0.18)


func spend_coins(amount: int) -> bool:
	if current_coins < amount:
		return false
	current_coins -= amount
	_update_coins_ui()
	return true


func has_stamina(amount: float) -> bool:
	return stamina >= amount


func can_run() -> bool:
	return not _is_dead and not _is_guarding and not _is_attacking and is_on_floor() and has_stamina(run_initial_cost)


func can_guard() -> bool:
	return not _is_dead and not _is_attacking and has_stamina(guard_initial_cost)


func spend_stamina(amount: float) -> void:
	stamina = maxf(stamina - amount, 0.0)
	_update_stamina_ui()


func restore_stamina(amount: float) -> void:
	stamina = minf(stamina + amount, max_stamina)
	_update_stamina_ui()


func _update_stamina(delta: float) -> void:
	var guard_input: bool = Input.is_action_pressed("guard")
	var run_input: bool = Input.is_key_pressed(KEY_SHIFT)

	if _is_guarding:
		if not guard_input:
			_is_guarding = false
			_parry_timer = 0.0
		else:
			spend_stamina(guard_drain_per_second * delta)
			if stamina <= 0.0:
				_is_guarding = false
				_parry_timer = 0.0
	elif guard_input and can_guard():
		_is_guarding = true
		Sfx.play("guard_raise", randf_range(0.96, 1.05))
		spend_stamina(guard_initial_cost)
		# Only opens the window if not on cooldown: holding or
		# spamming guard doesn't chain parries, and each attempt costs stamina.
		if _parry_cooldown_timer <= 0.0:
			_parry_timer = parry_window
			_parry_cooldown_timer = parry_window + parry_cooldown
			_parry_ready_cue()
		else:
			_parry_timer = 0.0

	# Jumping does not cancel the run: keeping `_is_running` holds the 1.7×
	# speed in the air and avoids paying `run_initial_cost` again on landing.
	if _is_running:
		if not run_input or _is_guarding or _is_attacking:
			_is_running = false
		else:
			spend_stamina(run_drain_per_second * delta)
			if stamina <= 0.0:
				_is_running = false
	elif not _is_guarding and not _is_attacking and run_input and is_on_floor() and has_stamina(run_initial_cost):
		_is_running = true
		spend_stamina(run_initial_cost)

	if not _is_running and not _is_guarding:
		restore_stamina(stamina_regen_per_second * delta)


# ==============================================================================
# ANIMATIONS AND UI
# ==============================================================================
func _update_camera() -> void:
	# X in whole pixels: the background stops shaking. Y too, but a
	# 1-tile step (16 px) is climbed over several frames so the view doesn't jolt.
	if is_nan(_cam_y):
		_cam_y = global_position.y
	# The target is the player, not the camera: using the camera, the
	# accumulated offset would be permanent and the player would end up off the top.
	var dy := global_position.y - _cam_y
	if is_on_floor() and absf(dy) <= step_height + 2.0:
		dy = clampf(dy, -6.0, 6.0)
	_cam_y = roundf(_cam_y + dy)
	camera.global_position = Vector2(roundf(global_position.x), _cam_y)


func _update_animation() -> void:
	if _is_dead or _is_attacking:
		return
	# Spawn intro: the run cycle plays even in the air and with no input.
	if spawn_run_animation:
		animated_sprite.play("run_right")
		return
	if _is_guarding:
		animated_sprite.speed_scale = 1.0
		animated_sprite.play("defend")
	elif _motion.is_airborne():
		_motion.play_air()
	elif absf(velocity.x) > 10.0:
		_motion.play_ground(&"run_right" if _is_running else &"movement_right")
	elif _motion.is_landing():
		_motion.play_landing()
	else:
		animated_sprite.speed_scale = 1.0
		animated_sprite.play("idle")


func _ensure_health_ui() -> void:
	var root = get_parent()
	if root == null:
		root = get_tree().current_scene
	health_bar = root.get_node_or_null("UILayer/HealthBar") as ProgressBar
	if health_bar == null:
		health_bar = get_node_or_null("../UILayer/HealthBar") as ProgressBar
	if health_bar == null and root:
		var ui_layer = root.get_node_or_null("UILayer")
		if ui_layer == null:
			ui_layer = CanvasLayer.new()
			ui_layer.name = "UILayer"
			ui_layer.layer = 10
			root.add_child(ui_layer)
		var bar = ProgressBar.new()
		bar.name = "HealthBar"
		bar.theme = UI_THEME
		bar.theme_type_variation = &"HudHealthBar"
		bar.anchor_left = 1.0
		bar.anchor_top = 0.0
		bar.anchor_right = 1.0
		bar.anchor_bottom = 0.0
		bar.offset_left = -220.0
		bar.offset_top = 12.0
		bar.offset_right = -12.0
		bar.offset_bottom = 36.0
		bar.max_value = max_health
		bar.value = health
		bar.show_percentage = false
		ui_layer.add_child(bar)
		health_bar = bar
	health_label = null
	if health_bar:
		health_label = _get_or_create_bar_label(health_bar, "%d / %d" % [health, max_health])


func _ensure_stamina_ui() -> void:
	var root = get_parent()
	if root == null:
		root = get_tree().current_scene
	stamina_bar = root.get_node_or_null("UILayer/StaminaBar") as ProgressBar
	if stamina_bar == null:
		stamina_bar = get_node_or_null("../UILayer/StaminaBar") as ProgressBar
	if stamina_bar == null and root:
		var ui_layer = root.get_node_or_null("UILayer")
		if ui_layer == null:
			ui_layer = CanvasLayer.new()
			ui_layer.name = "UILayer"
			ui_layer.layer = 10
			root.add_child(ui_layer)
		var bar = ProgressBar.new()
		bar.name = "StaminaBar"
		bar.theme = UI_THEME
		bar.theme_type_variation = &"HudStaminaBar"
		bar.anchor_left = 1.0
		bar.anchor_top = 0.0
		bar.anchor_right = 1.0
		bar.anchor_bottom = 0.0
		bar.offset_left = -220.0
		bar.offset_top = 36.0
		bar.offset_right = -12.0
		bar.offset_bottom = 60.0
		bar.show_percentage = false
		ui_layer.add_child(bar)
		stamina_bar = bar
	stamina_label = null
	if stamina_bar:
		stamina_label = _get_or_create_bar_label(stamina_bar, "%d / %d" % [roundi(stamina), roundi(max_stamina)])


func _ensure_coins_ui() -> void:
	var root = get_parent()
	if root == null:
		root = get_tree().current_scene
	coins_label = root.get_node_or_null("UILayer/coins") as Label
	if coins_label == null:
		coins_label = get_node_or_null("../UILayer/coins") as Label
	if coins_label == null and root:
		var ui_layer = root.get_node_or_null("UILayer")
		if ui_layer == null:
			ui_layer = CanvasLayer.new()
			ui_layer.name = "UILayer"
			ui_layer.layer = 10
			root.add_child(ui_layer)
		var lbl = Label.new()
		lbl.name = "coins"
		lbl.layout_mode = 0
		# Fixed rect in the top-left corner: with full-screen anchors the text
		# drifted with the viewport size and ended up over the stats panel.
		lbl.offset_left = 26.0
		lbl.offset_top = 26.0
		lbl.offset_right = 120.0
		lbl.offset_bottom = 42.0
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.theme = UI_THEME
		lbl.theme_type_variation = &"HudGold"
		ui_layer.add_child(lbl)
		coins_label = lbl


## One label reused for every notice; it fades after a moment so repeated
## pickups do not stack messages forever.
func _ensure_toast_ui() -> void:
	var root = get_parent()
	if root == null:
		root = get_tree().current_scene
	if root == null:
		return
	var ui_layer := root.get_node_or_null("UILayer") as CanvasLayer
	if ui_layer == null:
		ui_layer = CanvasLayer.new()
		ui_layer.name = "UILayer"
		ui_layer.layer = 10
		root.add_child(ui_layer)
	_toast_label = ui_layer.get_node_or_null("Toast") as Label
	if _toast_label != null:
		return
	var lbl := Label.new()
	lbl.name = "Toast"
	lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	lbl.offset_left = -110.0
	lbl.offset_top = 30.0
	lbl.offset_right = 110.0
	lbl.offset_bottom = 46.0
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.theme = UI_THEME
	lbl.theme_type_variation = &"HudToast"
	ui_layer.add_child(lbl)
	_toast_label = lbl


## Shows a short notice under the meter counter, e.g. "Inventory full".
func show_toast(text: String) -> void:
	if text.is_empty() or _is_dead:
		return
	_ensure_toast_ui()
	if _toast_label == null:
		return
	if _toast_label.text == text and _toast_label.modulate.a > 0.0:
		return
	_toast_label.text = text
	_toast_label.modulate.a = 1.0
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.1)
	_toast_tween.tween_property(_toast_label, "modulate:a", 0.0, 0.35)


func _get_or_create_bar_label(bar: ProgressBar, text: String) -> Label:
	var lbl: Label = bar.get_node_or_null("Label") as Label
	if lbl == null:
		lbl = Label.new()
		lbl.name = "Label"
		lbl.layout_mode = 1
		lbl.anchors_preset = 15
		lbl.anchor_right = 1.0
		lbl.anchor_bottom = 1.0
		lbl.grow_horizontal = 2
		lbl.grow_vertical = 2
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.theme = UI_THEME
		lbl.theme_type_variation = &"HudSmall"
		bar.add_child(lbl)
	lbl.text = text
	return lbl


# ==============================================================================
# POISON (T-0145)
# ==============================================================================

## Applies poison. It refreshes instead of stacking: the strongest dose and the
## longest time win, so staying inside a cloud does not snowball the damage.
func apply_poison(dps: float, seconds: float) -> void:
	if _is_dead or dps <= 0.0 or seconds <= 0.0:
		return
	var fresh := not has_poison()
	_poison_dps = maxf(_poison_dps, dps)
	_poison_timer = maxf(_poison_timer, seconds)
	if fresh:
		_start_poison_fx()
	_update_poison_ui()


func has_poison() -> bool:
	return _poison_timer > 0.0


func poison_dps_now() -> float:
	return _poison_dps


## Shows the player on fire for `seconds`, using the Sprite Fusion `fire`
## recipe driven by the player's own silhouette (heat pixels on the body,
## tongues from head and shoulders, licks, embers and smoke). Calling it again
## restarts the effect. Visual only; damage and states are unchanged.
func show_burn_fx(seconds: float = 1.2) -> void:
	if _is_dead:
		return
	var fx := _fx()
	if fx != null and fx.has_method("elemental_vfx_enabled") and not bool(fx.call("elemental_vfx_enabled")):
		return
	if _burn_fx != null and is_instance_valid(_burn_fx):
		_burn_fx.stop()
	var burn := SpriteFusionFire.new()
	burn.name = "BurnFx"
	add_child(burn)
	burn.play_on_actor(self, maxf(seconds, 0.2), 1.15, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)
	_burn_fx = burn


## Green pool at the feet and the aura over the body, if the VFX are on.
func _start_poison_fx() -> void:
	var fx := _fx()
	if fx != null and fx.has_method("poison_pool"):
		fx.call("poison_pool", global_position + Vector2(0.0, 27.0), 2.0, 0.7)
	if animated_sprite == null or _poison_aura != null:
		return
	if fx != null and fx.has_method("poison_vfx_enabled") and not bool(fx.call("poison_vfx_enabled")):
		return
	_poison_aura = PoisonAura.new()
	_poison_aura.name = "PoisonAura"
	add_child(_poison_aura)
	_poison_aura.play(animated_sprite)


func _update_poison(delta: float) -> void:
	if _poison_timer <= 0.0:
		return
	_poison_timer = maxf(_poison_timer - delta, 0.0)
	_poison_tick += delta
	if _poison_tick >= 1.0:
		var damage := _poison_dps * _poison_tick
		_poison_tick = 0.0
		_apply_poison_damage(damage)
	_update_poison_ui()
	if _poison_timer <= 0.0:
		_clear_poison()


## Poison is a status, not a hit: it skips guard, defence and invulnerability.
func _apply_poison_damage(amount: float) -> void:
	if _is_dead or amount <= 0.0:
		return
	var fx := _fx()
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position + Vector2(0.0, -20.0), amount)
	health = maxi(health - roundi(amount), 0)
	_update_health_ui()
	if health <= 0:
		_die()


func _clear_poison() -> void:
	_poison_dps = 0.0
	_poison_timer = 0.0
	_poison_tick = 0.0
	if _poison_aura != null and is_instance_valid(_poison_aura):
		_poison_aura.stop()
	_poison_aura = null
	_update_poison_ui()


## "POISONED 2s" at the bottom of the HUD while the status lasts.
func _update_poison_ui() -> void:
	if _poison_label == null or not is_instance_valid(_poison_label):
		_ensure_poison_ui()
	if _poison_label == null:
		return
	_poison_label.visible = has_poison()
	if _poison_label.visible:
		_poison_label.text = (
			GameSettings.get_instance().tr_key("hud.poisoned") % ceili(_poison_timer)
		)


func _ensure_poison_ui() -> void:
	var root: Node = get_parent()
	if root == null:
		root = get_tree().current_scene
	if root == null:
		return
	var ui_layer := root.get_node_or_null("UILayer") as CanvasLayer
	if ui_layer == null:
		return
	var existing := ui_layer.get_node_or_null("Poison") as Label
	if existing != null:
		_poison_label = existing
		return
	var lbl := Label.new()
	lbl.name = "Poison"
	lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	lbl.offset_left = -90.0
	lbl.offset_top = -44.0
	lbl.offset_right = 90.0
	lbl.offset_bottom = -28.0
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.theme = UI_THEME
	lbl.theme_type_variation = &"HudSmall"
	lbl.add_theme_color_override("font_color", Color(0.68, 0.95, 0.4))
	lbl.visible = false
	ui_layer.add_child(lbl)
	_poison_label = lbl


func _update_health_ui() -> void:
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = health
	if health_label:
		health_label.text = "%d / %d" % [health, max_health]


func _update_stamina_ui() -> void:
	if stamina_bar:
		stamina_bar.max_value = max_stamina
		stamina_bar.value = stamina
	if stamina_label:
		stamina_label.text = "%d / %d" % [roundi(stamina), roundi(max_stamina)]


func _update_coins_ui() -> void:
	if coins_label:
		coins_label.text = str(current_coins)


## Direction from the player to the blow (rad) for the parry FX, falling back
## to the facing direction when the attacker has no usable position.
func _parry_aim(attacker_position: Vector2, attacker: Node) -> float:
	var origin := attacker_position
	if origin == Vector2.INF:
		if is_instance_valid(attacker) and attacker is Node2D:
			origin = (attacker as Node2D).global_position
	if origin != Vector2.INF:
		var delta := origin - global_position
		if delta.length_squared() >= 1.0:
			return delta.angle()
	return 0.0 if _facing_right else PI


## Visual reaction to a perfect parry: a two-frame gold flash on the sprite
## and a small recoil away from the blow, without touching physics or velocity.
func _play_parry_react(aim: float) -> void:
	if _parry_react_tween and _parry_react_tween.is_valid():
		_parry_react_tween.kill()
	var away_x := -cos(aim)
	var local_x := away_x * (1.0 if _facing_right else -1.0)
	animated_sprite.modulate = Color(1.0, 0.96, 0.78)
	sprite_pivot.position.x = local_x * 3.0
	_parry_react_tween = create_tween()
	_parry_react_tween.set_parallel(true)
	_parry_react_tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.12)
	_parry_react_tween.tween_property(sprite_pivot, "position:x", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Notice that the parry window is open: a guard arc that lasts the real window.
func _parry_ready_cue() -> void:
	var fx := _fx()
	if fx:
		var aim := 0.0 if _facing_right else PI
		fx.call("parry_ready", _parry_fx_position(), Color.TRANSPARENT, aim, parry_window)


## Parry/block FX anchor in world space, mirrored with the facing direction.
func _parry_fx_position() -> Vector2:
	var face := 1.0 if _facing_right else -1.0
	return global_position + Vector2(PARRY_FX_OFFSET.x * face, PARRY_FX_OFFSET.y)


## Stats panel on the left; translucent and only built when the export is on.
func _ensure_stats_ui() -> void:
	if not show_stats_panel:
		return
	var root = get_parent()
	if root == null:
		root = get_tree().current_scene
	var ui_layer = root.get_node_or_null("UILayer")
	if ui_layer == null:
		ui_layer = get_node_or_null("../UILayer")
	if ui_layer == null:
		return
	var grid := ui_layer.get_node_or_null("StatsPanel") as GridContainer
	if grid == null:
		grid = GridContainer.new()
		grid.name = "StatsPanel"
		grid.columns = 2
		grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Below the coin line (top-left, y 26..42): the panel starts at 82.
		grid.position = Vector2(5.0, 82.0)
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 0)
		# Translucent so it doesn't cover the game.
		grid.modulate = Color(1.0, 1.0, 1.0, 0.6)
		ui_layer.add_child(grid)
	if not _stats_values.is_empty():
		return
	var stat_keys: Array[String] = [
		"stats.damage",
		"stats.attack_speed",
		"stats.crit_damage",
		"stats.crit_chance",
		"stats.speed",
		"stats.luck",
	]
	var settings := GameSettings.get_instance()
	for stat_key in stat_keys:
		var key := Label.new()
		# The locale key lets a language switch relabel the panel in place.
		key.text = settings.tr_key(stat_key)
		key.set_meta("locale_key", stat_key)
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		key.theme = UI_THEME
		key.theme_type_variation = &"HudStats"
		grid.add_child(key)
		var value := Label.new()
		value.text = "0"
		value.custom_minimum_size.x = 34.0
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		value.theme = UI_THEME
		value.theme_type_variation = &"HudStats"
		value.add_theme_color_override("font_color", _stats_value_color(false))
		grid.add_child(value)
		_stats_values.append(value)
	_stats_crit_bonus = false


func _update_stats_ui() -> void:
	# Self-heal: if UILayer was not ready during _ready(), build the panel now.
	if _stats_values.is_empty():
		_ensure_stats_ui()
	if _stats_values.size() < 6:
		return
	_set_stats_text(0, "%d" % hitbox_damage)
	_set_stats_text(1, "%d%%" % roundi(effective_attack_speed() * 100.0))
	_set_stats_text(2, "%d%%" % roundi(crit_damage * 100.0))
	_set_stats_text(3, "%d%%" % roundi(_display_crit_chance() * 100.0))
	_set_stats_text(4, "%d" % roundi(effective_move_speed() * (1.0 + _temporary_speed_bonus)))
	_set_stats_text(5, "%d%%" % roundi(luck))
	_update_crit_color()


## The crit row turns red while the shown chance is above the base stat,
## so the player can see the bonus is not part of the base value.
func _update_crit_color() -> void:
	var has_bonus := _display_crit_chance() > crit_chance + 0.0001
	if has_bonus == _stats_crit_bonus:
		return
	_stats_crit_bonus = has_bonus
	_stats_values[3].add_theme_color_override("font_color", _stats_value_color(has_bonus))


func _stats_value_color(bonus: bool) -> Color:
	return Color(1.0, 0.35, 0.3, 1.0) if bonus else Color(1.0, 0.95, 0.7, 1.0)


## Rewrites a label only when its value changed; `_process()` calls this every frame.
func _set_stats_text(index: int, text: String) -> void:
	if _stats_values[index].text != text:
		_stats_values[index].text = text


## Combined chance of any critical hit from the base roll and equipped passives.
func _display_crit_chance() -> float:
	var chance := clampf(crit_chance, 0.0, 1.0)
	if passives != null:
		for passive in passives.active_passives:
			if passive == null or not passive.has_method("display_crit_chance"):
				continue
			var extra := clampf(float(passive.call("display_crit_chance")), 0.0, 1.0)
			chance = 1.0 - (1.0 - chance) * (1.0 - extra)
	return chance
