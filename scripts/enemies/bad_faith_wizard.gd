class_name bad_faith_wizard
extends EnemyBase
## Bad Faith Wizard: the boss of the trio. It stands at range and answers
## with three casts (bolt fan, dark fire column, repel), and it pulls two
## small dark `no_honour_warrior`s the moment it is seen and again when it
## drops below `summon_below_health_ratio`. While one of its own knights
## stands it takes only `damage_taken_multiplier` of every hit, and when it
## dies they die with it.

enum Cast { BURST, FIRE, REPEL, BLACKHOLE }

@export_group("Summons")
## Scene the wizard calls. Only these count for the damage cut: the list is
## its own, so nothing ever scans the map for warriors it did not summon.
@export var summon_scene: PackedScene
## Gateway each knight steps out of, so nobody appears out of nowhere.
@export var summon_portal_scene: PackedScene
## Knights called on the pull and again on the second wave.
@export var summon_count: int = 2
## Health ratio (0.5 = 50 %) that triggers the second wave.
@export var summon_below_health_ratio: float = 0.5
## Damage taken while at least one own summon is still standing.
@export var damage_taken_multiplier: float = 0.75
## px each side of the wizard where a knight lands.
@export var summon_offset: float = 72.0
## Root tint that keeps the summoned knights darker than the wild ones.
@export var summon_tint: Color = Color(0.5, 0.4, 0.68)
## Size of the summons relative to a wild knight. 0.8 lands them at ~92 % of
## the player's height instead of ~80 %, so they read as minions of the same
## build rather than as small enemies.
@export var summon_scale: float = 0.8
## Damage of a summoned knight's swing (a wild one lands 13.75).
@export var summon_base_attack: float = 8.0
## Seconds between two swings — slower than a wild knight's 2.0.
@export var summon_attack_cooldown: float = 2.6
## Wind-up of a summoned swing — slower than a wild knight's 0.15.
@export var summon_attack_impact: float = 0.3

@export_group("Bolt fan")
## Bolts in a single cast.
@export var burst_count: int = 3
## Total angle of the fan in degrees (0 = a single line).
@export var burst_spread_deg: float = 46.0

@export_group("Dark fire")
## Column of dark fire dropped on the player's position.
@export var fire_column_scene: PackedScene
## Seconds the rune is visible before the eruption (the dodge window).
@export var fire_telegraph: float = 0.75
## Seconds the flame stays up after erupting.
@export var fire_duration: float = 1.6
## Seconds between two ticks while the player stands inside.
@export var fire_tick: float = 0.5
## Damage of the one-off eruption burst.
@export var fire_erupt_damage: float = 20.0
## Damage of each tick after the burst.
@export var fire_tick_damage: float = 2.0

@export_group("Repel")
## px from the wizard where the repel is forced instead of rolled: any closer
## and the nova is the only cast that can come out.
@export var repel_forced_range: float = 70.0
## Seconds of control lock the shove applies, so it cannot be steered away.
@export var repel_lock: float = 0.2
## Chance the nova comes out on a roll, when the player is not hugging it.
@export var repel_chance: float = 0.15
## Seconds the nova must recharge. Gates *both* the roll and the forced
## trigger, so it can never chain while the player stays in melee.
@export var repel_cooldown: float = 6.0
## Ceiling on how far the shove aims, world px. It used to read
## `detection_area` directly, which is fine while that radius is the arena's
## reach — once the wizard can see further, growing it would turn the nova
## into a cross-arena launch. 400 keeps the shove exactly where it was.
@export var repel_max_distance: float = 400.0
## Damage of the nova. 0 = the shove is the whole attack.
@export var repel_damage: float = 0.0

@export_group("Phase break")
## Seconds nothing can hurt the wizard when it crosses `summon_below_health_ratio`.
@export var phase_invuln_time: float = 0.5
## Seconds of golden beat between the health crossing and the nova.
@export var phase_telegraph: float = 0.35

@export_group("Black hole")
## Scene of the third cast: the hole that hunts the player and drags them in.
@export var black_hole_scene: PackedScene
## Chance a cast picks the hole once `black_hole_cooldown` is over.
@export var black_hole_chance: float = 0.3
## Health fraction the hole waits for. It is the fight's second phase, so it
## never comes out above this, however the roll goes.
@export var black_hole_below_health_ratio: float = 0.5
## Seconds between two holes.
@export var black_hole_cooldown: float = 14.0
## While the hole lives the wizard leaves the screen and cannot be hurt, and
## comes back when it explodes. Off keeps him on the field, where the rotation
## is then locked to the shove alone.
@export var black_hole_vanish: bool = true

## Golden beat the player reads before a nova lands.
const REPEL_TELL := Color(1.0, 0.82, 0.32)
## World radius of `detection_area` when it cannot be read (r=200 ×2).
const VISION_FALLBACK := 400.0

## Cast chosen by `_pick_cast()` and consumed by `_perform_attack()`.
var _pending_cast: int = Cast.BURST
## Remaining seconds before the nova may come out again.
var _repel_cd_left: float = 0.0
## Remaining seconds of the phase-break invulnerability.
var _phase_invuln: float = 0.0
## Tween driving the golden tell, killed before every new one.
var _tell_tween: Tween
## Own knights still standing; dead and freed ones drop out of the list.
var _summons: Array[Node2D] = []
## Set once the second wave has been pulled, so it never fires twice.
var _second_wave_done: bool = false
## The live hole, while there is one. Its `finished` is what brings the wizard
## back, so the two lifetimes can never drift apart.
var _black_hole: black_hole
## Remaining seconds before the hole may come out again.
var _black_hole_cd_left: float = 0.0
## True from the cast until the hole explodes: off screen, immune and frozen.
var _vanished: bool = false


func _init() -> void:
	blood_color = Color(0.58, 0.22, 0.98)
	max_health = 750.0
	base_attack = 15.0
	speed_movement = 45.0
	attack_cooldown = 2.0
	projectile_speed = 240.0
	# Fan damage: 12 per bolt, not the full 18.75 of a melee swing.
	projectile_damage = 12.0

	idle_animation = &"idle"
	move_animation = &"walk"
	attack_animation = &"attack"

	attack_impact_delay = 0.4
	attack_duration = 0.8
	ranged_enemy = true


func _ready() -> void:
	# Fallbacks in case the scene does not have the exports wired.
	if not sprite:
		sprite = get_node_or_null("Pivot/BadFaithWizard")
	if not detection_area:
		detection_area = get_node_or_null("Pivot/detection_area")
	if not attack_range:
		attack_range = get_node_or_null("Pivot/attack_range")
	if not flip_pivot:
		flip_pivot = get_node_or_null("Pivot")

	super()

	# The pull: two dark knights answer as soon as the fight starts.
	_summon_wave()


func _physics_process(delta: float) -> void:
	_repel_cd_left = maxf(_repel_cd_left - delta, 0.0)
	_phase_invuln = maxf(_phase_invuln - delta, 0.0)
	_black_hole_cd_left = maxf(_black_hole_cd_left - delta, 0.0)
	# Safety net: if the hole is ever freed without exploding (a scene change,
	# a debug free), the wizard still comes back instead of staying gone.
	if _vanished and not is_instance_valid(_black_hole):
		_return_from_black_hole()
	super(delta)


# ---------------------------------------------------------------------------
# Summons
# ---------------------------------------------------------------------------

## Knights land one on each side, grounded through the world generator so
## they never pop mid-air when the wizard is on a slope.
func _summon_wave() -> void:
	if not summon_scene:
		return
	var parent := get_parent()
	if parent == null:
		return
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	for i in summon_count:
		var knight := summon_scene.instantiate() as no_honour_warrior
		if knight == null:
			continue
		var side := -1.0 if i % 2 == 1 else 1.0
		var at := global_position + Vector2(side * summon_offset, 0.0)
		if dungeon and dungeon.has_method("clamp_x_to_hall"):
			at.x = float(dungeon.call("clamp_x_to_hall", at.x, 24.0))
		at.y = _ground_y_at(at.x)
		parent.add_child(knight)
		knight.global_position = at
		# Smaller and softer than a wild one; set after `_ready()` so the
		# x1.25 attack multiplier does not touch `summon_base_attack`.
		knight.scale *= summon_scale
		knight.base_attack = summon_base_attack
		knight.attack_cooldown = summon_attack_cooldown
		knight.attack_impact_delay = summon_attack_impact
		knight.attack_duration = summon_attack_impact + 0.25
		# The root tint survives the hit flash (that one tweens the sprite);
		# alpha starts at 0 so the knight fades out of the gateway.
		knight.modulate = Color(summon_tint.r, summon_tint.g, summon_tint.b, 0.0)
		var fade := knight.create_tween()
		fade.tween_property(knight, "modulate:a", summon_tint.a, 0.35).set_delay(0.15)
		_dress_in_dark_fire(knight)
		_spawn_portal(parent, at)
		_summons.append(knight)


## The abyssal gateway the knight steps out of.
func _spawn_portal(parent: Node, at: Vector2) -> void:
	if not summon_portal_scene:
		return
	var portal := summon_portal_scene.instantiate() as Node2D
	if portal == null:
		return
	parent.add_child(portal)
	portal.global_position = at


## Own knights still on their feet. The list prunes itself, so the wizard
## never has to read the map for warriors that are not its own.
func _living_summons() -> int:
	var alive := 0
	for i in range(_summons.size() - 1, -1, -1):
		var knight := _summons[i]
		if not is_instance_valid(knight):
			_summons.remove_at(i)
			continue
		# `get()` reads EnemyBase's flag; `knight._is_dead` on a Node2D-typed
		# slot would only raise an unsafe-access warning anyway.
		if knight.is_queued_for_deletion() or bool(knight.get("_is_dead")):
			_summons.remove_at(i)
			continue
		alive += 1
	return alive


## A slow violet flame licking each knight. `fx` keeps its white pixel
## private, so the summon carries a small copy of the same trick. The knight
## root is scaled, so the flame scales with it for free.
func _dress_in_dark_fire(knight: Node2D) -> void:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var fire := CPUParticles2D.new()
	fire.texture = ImageTexture.create_from_image(image)
	fire.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fire.amount = 14
	fire.lifetime = 0.8
	# Knights are scaled ×2 at the root: every value below is halved so the
	# flame ends up at its intended size in world px.
	fire.position = Vector2(0.0, -9.0)
	fire.direction = Vector2.UP
	fire.spread = 26.0
	fire.gravity = Vector2(0.0, -20.0)
	fire.initial_velocity_min = 12.0
	fire.initial_velocity_max = 26.0
	fire.scale_amount_min = 0.3
	fire.scale_amount_max = 0.7
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([Color(0.75, 0.3, 1.0), Color(0.3, 0.08, 0.55)])
	fire.color_ramp = ramp
	knight.add_child(fire)


## Ground Y under `world_x`, or this wizard's own Y if the generator is gone.
func _ground_y_at(world_x: float) -> float:
	# Inside a castle the world is unloaded: the dungeon's flat arena owns the
	# ground, so the summoned knights land on its floor instead of the old noise.
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	if dungeon and dungeon.has_method("ground_y_at"):
		var dungeon_y := float(dungeon.call("ground_y_at", world_x))
		if not is_nan(dungeon_y):
			return dungeon_y
	var world := get_tree().get_first_node_in_group("world_generator")
	if world and world.has_method("ground_y_at"):
		var world_y := float(world.call("ground_y_at", world_x))
		# The overworld is unloaded while the castle is open, and answers NAN
		# for it. Falling through keeps the caller's own Y instead of a NaN
		# position, which is not something a body can come back from.
		if not is_nan(world_y):
			return world_y
	return global_position.y


# ---------------------------------------------------------------------------
# Health and the phase break
# ---------------------------------------------------------------------------

## The knights are the shield: with one standing the hit is cut to
## `damage_taken_multiplier` before defence. The phase break is checked once
## the damage has landed, so a killing blow never triggers it.
func take_damage(amount: float, critical: bool = false) -> void:
	if _is_dead or _phase_invuln > 0.0 or _vanished:
		return
	if _living_summons() > 0:
		amount *= damage_taken_multiplier
	super.take_damage(amount, critical)
	if _is_dead:
		return
	if not _second_wave_done and health <= max_health * summon_below_health_ratio:
		_phase_break()


## The 50 % break: a golden beat where nothing can hurt the wizard, then the
## nova fires and the second wave answers. Runs as its own coroutine so the
## beat is real time instead of a frame.
func _phase_break() -> void:
	_second_wave_done = true
	_phase_invuln = phase_invuln_time
	# Freeze the AI so `_update_behavior` cannot overwrite the cue, and put
	# the nova on cooldown so the break cannot chain into another one.
	_is_attacking = true
	_can_attack = false
	_attack_timer.start(attack_cooldown)
	_set_tell(REPEL_TELL, 0.06)
	await get_tree().create_timer(phase_telegraph).timeout
	if _is_dead:
		return
	attack_animation = &"attack2"
	_play_animation(&"attack2", true)
	_repel_player()
	_summon_wave()
	_is_attacking = false


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Picks the cast *before* the base starts the wind-up, so the nova can play
## `attack2` from the very first frame instead of swapping mid-swing.
func _start_attack() -> void:
	_pick_cast()
	super._start_attack()


func _pick_cast() -> void:
	# While the hole is up the rotation collapses to the shove: no fan, no
	# zone. With the wizard off screen nothing comes out of it, but the lock is
	# what keeps the hole phase from ever being overloaded.
	if _black_hole != null:
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	# The nova is rare: `repel_chance` of the rolls, plus a forced one while
	# the player hugs the wizard, both gated by `repel_cooldown`.
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	# The hole fills whatever is left of the roll, but only as the second
	# phase: below `black_hole_below_health_ratio`, and only once its
	# cooldown is over. Short-circuiting on the health test keeps the roll
	# from burning a random number before the fight reaches that point.
	var second_phase := health <= max_health * black_hole_below_health_ratio
	if second_phase and _black_hole_cd_left <= 0.0 and randf() < black_hole_chance:
		_pending_cast = Cast.BLACKHOLE
		attack_animation = &"attack"
		return
	_pending_cast = Cast.BURST if randf() < 0.5 else Cast.FIRE
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		Cast.FIRE:
			_spawn_fire_column()
		Cast.BLACKHOLE:
			_cast_black_hole()
		_:
			_shoot_burst()


## True when the player has closed inside the forced-repel radius.
func _player_is_close() -> bool:
	if not is_instance_valid(_player):
		return false
	return absf(_player.global_position.x - global_position.x) < repel_forced_range


## Golden beat the player can read before the nova lands.
func _start_repel_tell() -> void:
	_set_tell(REPEL_TELL, 0.12)


func _end_repel_tell() -> void:
	_set_tell(Color.WHITE, 0.3)


func _set_tell(color: Color, seconds: float) -> void:
	if _tell_tween:
		_tell_tween.kill()
	_tell_tween = create_tween()
	_tell_tween.tween_property(self, "modulate", color, seconds)


## Fan of bolts along the aim: `burst_count` projectiles spread over
## `burst_spread_deg`, each under the archer's projectile contract.
func _shoot_burst() -> void:
	if not projectile:
		return
	var parent := get_parent()
	if parent == null:
		return
	var spawn := _get_projectile_spawn_position()
	var aim := _get_projectile_direction(spawn)
	for i in burst_count:
		var t := 0.0
		if burst_count > 1:
			t = float(i) / float(burst_count - 1) - 0.5
		var bolt := projectile.instantiate() as Node2D
		if bolt == null:
			continue
		# Add to the tree first, then position it, so global_position is reliable.
		parent.add_child(bolt)
		bolt.global_position = spawn
		var dir := aim.rotated(deg_to_rad(t * burst_spread_deg))
		if bolt.has_method("setup"):
			bolt.setup(dir, projectile_speed, _get_projectile_damage(), self)
		else:
			bolt.set("direction", dir)
			bolt.rotation = dir.angle()


## Marks where the player stands and drops the column on it. `setup()` runs
## before the node enters the tree, so the telegraph charges with the
## wizard's own numbers instead of the scene defaults.
func _spawn_fire_column() -> void:
	if not fire_column_scene or not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var column := fire_column_scene.instantiate() as Node2D
	if column == null:
		return
	if column.has_method("setup"):
		column.call(
			"setup",
			int(fire_erupt_damage),
			int(fire_tick_damage),
			self,
			fire_telegraph,
			fire_duration,
			fire_tick
		)
	parent.add_child(column)
	column.global_position = _player.global_position


## Shoves the player out to the outer edge of `detection_area`. The
## knockback is fitted from the player's own friction, so the slide lands on
## the vision radius instead of overshooting it. The hit goes through the
## normal path (a guard can eat it) but the shove is applied afterwards,
## because the whole point of the attack is the displacement.
func _repel_player() -> void:
	if not is_instance_valid(_player):
		return
	_repel_cd_left = repel_cooldown
	var dx := _player.global_position.x - global_position.x
	var away := signf(dx)
	if is_zero_approx(away):
		away = -1.0 if _player.is_facing_right() else 1.0
	var gap := maxf(minf(_vision_range(), repel_max_distance) - absf(dx), 0.0)
	var friction := 1000.0
	if "friction" in _player:
		friction = maxf(float(_player.friction), 1.0)
	var shove := sqrt(2.0 * friction * gap)

	if _player.has_method("take_damage_from"):
		_player.take_damage_from(int(repel_damage), global_position, 0.0, repel_lock, 0.0, self)
	elif _player.has_method("take_damage"):
		_player.take_damage(int(repel_damage))
	if is_instance_valid(_player) and shove > 0.0:
		_player.velocity.x = away * shove
	_end_repel_tell()


## World radius of `detection_area`: the outer edge the shove aims for.
func _vision_range() -> float:
	if detection_area:
		for child in detection_area.get_children():
			var shape_node := child as CollisionShape2D
			if shape_node and shape_node.shape is CircleShape2D:
				return (shape_node.shape as CircleShape2D).radius * detection_area.global_scale.x
	return VISION_FALLBACK


# ---------------------------------------------------------------------------
# Black hole
# ---------------------------------------------------------------------------

## Third cast: the hole is dropped at the wizard's feet and starts hunting the
## player. Connecting to its `finished` is what schedules the return, so the
## wizard is never gone for longer than the hole lives.
func _cast_black_hole() -> void:
	_black_hole_cd_left = black_hole_cooldown
	if not black_hole_scene:
		return
	var parent := get_parent()
	if parent == null:
		return
	var hole := black_hole_scene.instantiate() as black_hole
	if hole == null:
		return
	parent.add_child(hole)
	# Ground level, right where the wizard stands: it hunts from the cast
	# instead of popping out of the projectile socket in mid-air.
	hole.global_position = global_position
	hole.finished.connect(_return_from_black_hole)
	_black_hole = hole
	if not black_hole_vanish:
		return
	_vanished = true
	visible = false
	# Frozen rather than idle: `_update_behavior` would otherwise walk an
	# invisible body across the arena chasing the player.
	apply_immobilize(float(black_hole.LIFE))
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		# Invisible and solid is a wall you cannot see, so the body steps aside
		# too. `take_damage` is already refusing hits while `_vanished`.
		shape.set_deferred("disabled", true)


## Back on the far side of the player, grounded and hittable again. Runs either
## from the hole's explosion or from the safety net in `_physics_process`.
func _return_from_black_hole() -> void:
	_black_hole = null
	if not _vanished:
		return
	_vanished = false
	_immobilize_timer = 0.0
	# Show first: coming back is the promise, the new spot is only a nicety.
	# If the grounding below ever misbehaves, a wizard where he vanished beats
	# one nobody can find.
	visible = true
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", false)
	_refresh_area_flags()
	if not is_instance_valid(_player):
		return
	# The Y he vanished at: still valid, and the fallback for everything below.
	var safe_y := global_position.y
	var mirrored := _mirror_x(_player.global_position.x)
	var grounded := _ground_y_at(mirrored)
	global_position.x = mirrored
	# `ground_y_at` answers NAN while no hall is painted, and its overworld
	# fallback can hand back a height from the unloaded world. Neither may
	# reach the body: NaN strands the wizard forever, a stale height parks him
	# off screen. Both are far more than one floor away from where he stood.
	if not is_nan(grounded) and absf(grounded - safe_y) < 400.0:
		global_position.y = grounded


## The opposite side of where the player stands: if the wizard was left of
## them it comes back right of them, so the fight forces a turn instead of a
## wait. Clamped into the hall so it cannot land inside an arena wall.
func _mirror_x(player_x: float) -> float:
	var dx := global_position.x - player_x
	if absf(dx) < 16.0:
		dx = 96.0
	var mirrored := player_x - dx
	var tree := get_tree()
	if tree == null:
		return mirrored
	var dungeon := tree.get_first_node_in_group("dungeon")
	if dungeon != null and dungeon.has_method("clamp_x_to_hall"):
		mirrored = float(dungeon.call("clamp_x_to_hall", mirrored, 24.0))
	return mirrored


# ---------------------------------------------------------------------------
# Death
# ---------------------------------------------------------------------------

## Drops the body collider (the corpse no longer blocks) and plays `death`
## before freeing the node. The knights were called for this fight, so when
## the master falls they fall with him.
func _on_death() -> void:
	for knight in _summons:
		if not is_instance_valid(knight):
			continue
		if bool(knight.get("_is_dead")) or not knight.has_method("_die"):
			continue
		knight.call("_die")
	_summons.clear()

	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(&"death"):
		sprite.play(&"death")
		await sprite.animation_finished
	super._on_death()
