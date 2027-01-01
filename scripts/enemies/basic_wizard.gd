class_name basic_wizard
extends EnemyBase
## Bad Faith Wizard: the boss of the trio. It stands at range and answers
## with three casts (bolt fan, dark fire column, repel), and it pulls two
## small dark `no_honour_warrior`s the moment it is seen and again when it
## drops below `summon_below_health_ratio`. While one of its own knights
## stands it takes only `damage_taken_multiplier` of every hit, and when it
## dies they die with it.

enum Cast { BURST, FIRE, REPEL, BLACKHOLE }

const BLACK_HOLE_SCRIPT := preload("res://scripts/enemies/wizard_black_hole.gd")

## Music group this boss asks for (see `Music.GROUPS`). Variants point it at
## their own theme, so every wizard sounds like itself.
var music_theme := "boss"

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
## Multiply tint of each bolt, so a variant recolours the shared projectile.
@export var projectile_tint: Color = Color.WHITE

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

@export_group("Teleport")
## Seconds between teleports: slower than the ghost's 8 s. Only used when the
## door shuttle is off; with shuttle_enabled he holds the arena's two doors.
@export var teleport_cooldown: float = 15.0
## Distance (px) from the player where it reappears.
@export var teleport_min_distance: float = 120.0
## Upper bound of that distance.
@export var teleport_max_distance: float = 240.0
## Seconds of each fade, out and back in.
@export var teleport_fade: float = 0.16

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
## Seconds past the hole's own life before the safety net brings the wizard
## back anyway. `finished` is the normal path; this only exists so a hole that
## never explodes cannot lose the boss for the rest of the fight.
@export var black_hole_return_grace: float = 1.0

@export_group("Door shuttle")
## Seconds between two teleports. The ghost teleports on a trigger and can do
## it again almost at once; this is a cooldown instead, so the fight keeps a
## readable beat.
@export var shuttle_cooldown: float = 10.0
## The boss never walks: the entry door and the violet portal are the only two
## posts he holds, and the shuttle is the only way he moves between them.
@export var shuttle_enabled: bool = true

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
## Remaining seconds before the next teleport.
var _teleport_cd_left: float = 0.0
## True from the fade-out until the fade-in finishes: the AI stands still.
var _teleporting: bool = false
## The live hole, while there is one. Its `finished` is what brings the wizard
## back, so the two lifetimes can never drift apart.
var _black_hole: Area2D
## Remaining seconds before the hole may come out again.
var _black_hole_cd_left: float = 0.0
## True from the cast until the hole explodes: off screen, immune and frozen.
var _vanished: bool = false
## Remaining seconds until the next shuttle teleport.
var _shuttle_cd_left: float = 0.0
## Seconds left before the safety net returns the wizard even if the hole never
## finishes. Loaded with `black_hole.LIFE` + the grace on every cast.
var _vanished_left: float = 0.0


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
	# Telekinetic grip, only rolled while the player hugs the wizard.
	grab_chance = 0.20
	grab_cooldown = 10.0


func _make_grab() -> EnemyGrab:
	return WizardGripGrab.new()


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
	_teleport_cd_left = teleport_cooldown

	# The first shuttle waits a full beat, so the fight opens on the portal
	# instead of on an instant blink.
	_shuttle_cd_left = shuttle_cooldown


func _physics_process(delta: float) -> void:
	_repel_cd_left = maxf(_repel_cd_left - delta, 0.0)
	_phase_invuln = maxf(_phase_invuln - delta, 0.0)
	_teleport_cd_left = maxf(_teleport_cd_left - delta, 0.0)
	_black_hole_cd_left = maxf(_black_hole_cd_left - delta, 0.0)
	_shuttle_cd_left = maxf(_shuttle_cd_left - delta, 0.0)
	_vanished_left = maxf(_vanished_left - delta, 0.0)
	if _teleporting:
		return
	# Safety net, and it runs *before* `super()` so the base can never be what
	# stops it: the hole being gone without exploding, or simply outliving its
	# own life plus the grace, both bring the wizard back.
	if _vanished and (not is_instance_valid(_black_hole) or _vanished_left <= 0.0):
		_return_from_black_hole()
	# Holding the player in a grip, he stays where he is.
	if _grab != null and _grab.is_busy():
		super(delta)
		return
	if shuttle_enabled and not _vanished and _shuttle_cd_left <= 0.0:
		_shuttle()
	elif not shuttle_enabled and _teleport_cd_left <= 0.0 and _can_teleport():
		_teleport()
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


## A slow violet flame licking each knight, from Sprite Fusion's `fire` recipe
## with its violet-black ramp (MIT, assets/vfx/spritefusion/fire.ts). The node
## lives in world space under the knight's parent and follows it, so the
## knight's ×2 root scale never doubles the pixels.
func _dress_in_dark_fire(knight: Node2D) -> void:
	var host := knight.get_parent()
	if host == null:
		return
	var fire := SpriteFusionFire.new()
	host.add_child(fire)
	fire.play(Rect2(-11.0, -42.0, 22.0, 38.0), 9999.0, 0.55, SpriteFusionFire.DARK_FIRE_RAMP, randi() % 9973 + 1, knight)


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
# Teleport (like the ghost, but rarer and always grounded)
# ---------------------------------------------------------------------------

func _can_teleport() -> bool:
	return (
		not _is_dead
		and not _is_attacking
		and not _vanished
		and _phase_invuln <= 0.0
		and is_instance_valid(_player)
	)


## Fades out, reappears on the far side of the player and fades back in. The
## invulnerability window is the ghost's: short, so it cannot be farmed.
func _teleport() -> void:
	Sfx.play("portal", randf_range(0.95, 1.05))
	var at := _teleport_target()
	if not at.is_finite():
		_teleport_cd_left = teleport_cooldown * 0.5
		return
	_teleport_cd_left = teleport_cooldown
	_phase_invuln = teleport_fade * 2.0 + 0.05
	_teleporting = true
	velocity = Vector2.ZERO
	_dust(global_position)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, teleport_fade)
	tween.tween_callback(_land_from_teleport.bind(at))
	tween.tween_property(self, "modulate:a", 1.0, teleport_fade)
	tween.tween_callback(_end_teleport)


func _end_teleport() -> void:
	_teleporting = false


func _land_from_teleport(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	_dust(at)


## Farthest side of the player, clamped inside the hall and standing on its floor.
func _teleport_target() -> Vector2:
	var player_x := _player.global_position.x
	var distance := randf_range(teleport_min_distance, teleport_max_distance)
	var left := _clamp_hall_x(player_x - distance)
	var right := _clamp_hall_x(player_x + distance)
	var x := left if absf(left - player_x) >= absf(right - player_x) else right
	if absf(x - player_x) < teleport_min_distance * 0.5:
		return Vector2.INF
	return Vector2(x, _ground_y_at(x))


func _clamp_hall_x(x: float) -> float:
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	if dungeon and dungeon.has_method("clamp_x_to_hall"):
		return float(dungeon.call("clamp_x_to_hall", x, 24.0))
	return x


func _dust(at: Vector2) -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx != null and fx.has_method("dust"):
		fx.call("dust", at, 6, 1.2)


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
	Sfx.play("boss_phase", randf_range(0.95, 1.05))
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


## Sound for the cast picked in `_pick_cast()`.
func _cast_sound() -> String:
	match _pending_cast:
		Cast.FIRE:
			return "fire_cast"
		Cast.BLACKHOLE:
			return "black_hole"
		Cast.REPEL:
			return "magic_cast_big"
		_:
			return "magic_cast"


func _perform_attack() -> void:
	Sfx.play(_cast_sound(), randf_range(0.95, 1.08))
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		Cast.FIRE:
			_spawn_fire_column()
		Cast.BLACKHOLE:
			_cast_black_hole()
		_:
			_shoot_burst()


# ---------------------------------------------------------------------------
# The two doors
# ---------------------------------------------------------------------------

## The boss does not walk: the entry door and the violet portal are the only
## two places he stands, and `_shuttle()` is the only way he moves. Same shape
## as the base behaviour with `_chase()` swapped for `_stop()`, because the
## chase would walk him off his post the moment the player left the box.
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
	if absf(to_player.x) > 5.0:
		_set_facing_direction(to_player.x < 0.0)
	_stop()
	# Hugged: sometimes the grip instead of the nova (never the first cast).
	if _can_attack and _black_hole == null and _player_is_close() and _grab != null and _grab.try_start(_player):
		_can_attack = false
		_attack_timer.start(attack_cooldown)
		return
	if _player_in_attack_range and _can_attack:
		_start_attack()
	else:
		_play_animation(idle_animation)


## The only movement: blink to whichever of the two doors he is not standing
## on. The target is *measured*, not tracked in a flag, so a failed lookup or
## the black hole's own return can never leave the alternation pointing the
## wrong way. The arena floor is one flat block, so only X moves.
func _shuttle() -> void:
	_shuttle_cd_left = shuttle_cooldown
	if _is_dead or _vanished:
		return
	var entry := _door_position("entry")
	var exit := _door_position("exit")
	if is_inf(entry.x) or is_inf(exit.x):
		return
	var target := exit
	if absf(global_position.x - exit.x) >= absf(global_position.x - entry.x):
		target = entry
	global_position.x = target.x
	# The attack and flee areas keep stale overlaps across a jump like this.
	_refresh_area_flags()


## World position of a dungeon door, or `Vector2.INF` when there is no dungeon
## (out in the open world) or this floor has no door with that role.
func _door_position(role: String) -> Vector2:
	var tree := get_tree()
	if tree == null:
		return Vector2.INF
	var dungeon := tree.get_first_node_in_group("dungeon")
	if dungeon == null or not dungeon.has_method("door_position"):
		return Vector2.INF
	var found: Variant = dungeon.call("door_position", role)
	if found is Vector2:
		return found
	return Vector2.INF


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
		bolt.modulate = projectile_tint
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
	var hole := black_hole_scene.instantiate() as Area2D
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
	_vanished_left = float(BLACK_HOLE_SCRIPT.LIFE) + black_hole_return_grace
	_vanished = true
	visible = false
	# Frozen rather than idle: without it the base would keep playing the walk
	# animation on a body that is not there.
	apply_immobilize(float(BLACK_HOLE_SCRIPT.LIFE))
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		# Invisible and solid is a wall you cannot see, so the body steps aside
		# too. `take_damage` is already refusing hits while `_vanished`.
		shape.set_deferred("disabled", true)


## Back on screen at the entry door, hittable again. Runs either from the
## hole's explosion or from the safety net in `_physics_process`.
func _return_from_black_hole() -> void:
	_black_hole = null
	if not _vanished:
		return
	_vanished = false
	_immobilize_timer = 0.0
	# Show first: coming back is the promise, the new spot is only a nicety.
	# A wizard where he vanished beats one nobody can find.
	visible = true
	var shape := get_node_or_null("body_hitbox") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", false)
	_refresh_area_flags()
	# Hold the entry door for a full beat: the shuttle must not blink him away
	# from the spot the black hole just put him on.
	_shuttle_cd_left = shuttle_cooldown
	# The entry door: the far post from the violet portal he started on, and a
	# spot the player can always find instead of wherever the mirror around
	# them happened to land. The arena floor is one flat block, so only X has
	# to move — Y stays at the ground he vanished from.
	var door := _door_position("entry")
	if not is_inf(door.x):
		global_position.x = door.x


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
