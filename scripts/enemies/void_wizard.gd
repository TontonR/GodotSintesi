class_name void_wizard
extends basic_wizard
## Void variant of the Bad Faith Wizard, *Wizard of the Void* (T-0165): the boss
## of a cemetery castle, and the canonical purple wizard. Same body, summons,
## damage cut, phase break, teleport and arena portal as the base wizard; what
## changes is the kit:
##
##   * the base wizard's black hole, recovered from Jorge's work: it opens at
##     the arena centre, the wizard vanishes while it lives and respawns out of
##     its explosion. It only opens below 50 % health
##     (`black_hole_below_health_ratio`) and keeps its own cooldown,
##   * the base dark fire column stays, so the kit loses none of Jorge's casts,
##   * a smaller bolt fan (two bolts) to pay for the hole,
##   * the repel nova, kept as it is and read in violet.
##
## The two summoned knights stay: the cemetery is the biome with the most dead,
## and they carry the 75 % damage cut as in the base wizard.

## Violet of the repel tell, the base wizard's own colour.
const VOID_TELL := Color(0.72, 0.5, 1.0)
## Arcane highlight and deep void tail of the vortex/implosion bursts.
const VOID_BRIGHT := Color(0.78, 0.42, 1.0)
const VOID_DARK := Color(0.22, 0.04, 0.42)
const GHOST_SUMMON_SCENE := preload("res://scenes/enemies/ghost.tscn")
const HOLY_LIGHT_RADIUS := 34.0
const HOLY_LIGHT_DAMAGE := 24

## Violet-black ramp for Sprite Fusion's `fire` recipe (void bursts).
const VOID_RAMP: Array[Color] = [
	Color(0.93, 0.85, 1.0),
	Color(0.82, 0.62, 1.0),
	Color(0.72, 0.45, 1.0),
	Color(0.62, 0.3, 0.95),
	Color(0.5, 0.18, 0.82),
	Color(0.36, 0.1, 0.62),
	Color(0.24, 0.06, 0.44),
	Color(0.15, 0.03, 0.29),
	Color(0.08, 0.01, 0.16),
]
## World spot of the live hole: the boss respawns from its explosion there.
var _hole_origin: Vector2 = Vector2.INF


func _init() -> void:
	super()
	music_theme = "boss"
	# Two bolts instead of the base three: the hole is the new pressure.
	burst_count = 2
	burst_spread_deg = 30.0
	attack_cooldown = 2.2


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Violet tell before the nova, kept from the base colour.
func _cast_sound() -> String:
	match _pending_cast:
		Cast.FIRE:
			return "void_cast"
		Cast.BLACKHOLE:
			return "black_hole"
		Cast.REPEL:
			return "magic_cast_big"
		_:
			return "void_cast"


func _start_repel_tell() -> void:
	_set_tell(VOID_TELL, 0.12)


## The base `_pick_cast()` gates the hole below 50 % and only once its cooldown
## is over; the base `_cast_black_hole()` handles the vanish and the guaranteed
## return. The dark fire column stays exactly as the base wizard has it.


## Summons two void ghosts (instead of knights) flanking the wizard.
func _summon_wave() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	for i in summon_count:
		var ghost := GHOST_SUMMON_SCENE.instantiate() as EnemyBase
		if ghost == null:
			continue
		var side := -1.0 if i % 2 == 1 else 1.0
		var at := global_position + Vector2(side * summon_offset, 0.0)
		if dungeon and dungeon.has_method("clamp_x_to_hall"):
			at.x = float(dungeon.call("clamp_x_to_hall", at.x, 24.0))
		at.y = _ground_y_at(at.x) - 36.0
		parent.add_child(ghost)
		ghost.global_position = at
		ghost.scale *= 0.75
		ghost.max_health = 35.0
		ghost.health = 35.0
		ghost.base_attack = 4.0
		ghost.modulate = Color(summon_tint.r, summon_tint.g, summon_tint.b, 0.0)
		var fade := ghost.create_tween()
		fade.tween_property(ghost, "modulate:a", summon_tint.a, 0.35).set_delay(0.15)
		_spawn_portal(parent, Vector2(at.x, at.y + 36.0))
		_summons.append(ghost)


func _shoot_burst() -> void:
	super()
	_spawn_void_burst(_get_projectile_spawn_position(), 12, 80.0, 0.42, 0.9, 6.0, false)


## Replaces the base dark fire column with a void-paletted `holy-light` smite beam.
func _spawn_fire_column() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var target_x := _player.global_position.x
	var ground_y := _ground_y_at(target_x)
	if is_nan(ground_y):
		ground_y = _player.global_position.y
	var beam := SpriteFusionHolyLight.new()
	parent.add_child(beam)
	beam.play(
		Vector2(target_x, ground_y),
		fire_telegraph,
		0.45,
		VOID_RAMP,
		func() -> void:
			_strike_holy_light(Vector2(target_x, ground_y)),
		_elemental_vfx_enabled()
	)


func _strike_holy_light(at: Vector2) -> void:
	_shake(2.0, 0.14)
	if not is_instance_valid(_player):
		return
	if absf(_player.global_position.x - at.x) <= HOLY_LIGHT_RADIUS and absf(_player.global_position.y - at.y) <= 120.0:
		if _player.has_method("take_damage_from"):
			_player.take_damage_from(HOLY_LIGHT_DAMAGE, at, 110.0, 0.15, 0.0, self)
		elif _player.has_method("take_damage"):
			_player.take_damage(HOLY_LIGHT_DAMAGE)


## Drops the hole in the middle of the arena instead of at the wizard's feet:
## both doors stay equidistant and the explosion marks where he comes back.
func _cast_black_hole() -> void:
	super()
	if not is_instance_valid(_black_hole):
		return
	var at := _hole_center()
	_black_hole.global_position = at
	_hole_origin = at


## The boss respawns out of the explosion, not at the entry door: the player
## always sees him come back on screen.
func _return_from_black_hole() -> void:
	var was_vanished := _vanished
	var at := _hole_origin
	_hole_origin = Vector2.INF
	super()
	if not was_vanished or is_inf(at.x):
		return
	# 12 px up is the hole's centre; the wizard's feet stay on the floor.
	global_position = Vector2(at.x, at.y + 12.0)
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22)
	_spawn_void_burst(at, 34, 46.0, 0.6, 1.5, 30.0, true)
	_shake(2.4, 0.18)


## Middle of the arena, grounded: midpoint between the entry and the portal.
## Falls back to the wizard's own spot outside a dungeon.
func _hole_center() -> Vector2:
	var entry := _door_position("entry")
	var exit := _door_position("exit")
	if is_inf(entry.x) or is_inf(exit.x):
		return global_position - Vector2(0.0, 12.0)
	var x := (entry.x + exit.x) * 0.5
	var y := _ground_y_at(x)
	if is_nan(y):
		return Vector2(x, global_position.y - 12.0)
	return Vector2(x, y - 12.0)


# ---------------------------------------------------------------------------
# Phase break, death and FX
# ---------------------------------------------------------------------------

## Void implosion burst and camera punch when crossing into phase two.
func _phase_break() -> void:
	Sfx.play("void_implode", randf_range(0.92, 1.05))
	_spawn_void_burst(_body_center(), 28, 36.0, 0.5, 1.3, 24.0, true)
	_shake(2.2, 0.16)
	super()


## Void implosion burst before the death animation plays.
func _on_death() -> void:
	Sfx.play("void_implode", randf_range(0.85, 1.0))
	_spawn_void_burst(_body_center(), 32, 42.0, 0.55, 1.4, 28.0, true)
	_shake(2.2, 0.16)
	super()


func _spawn_void_burst(
	at: Vector2,
	amount: int,
	speed: float,
	lifetime: float,
	scale_max: float,
	radius: float,
	implosion: bool
) -> void:
	if not _elemental_vfx_enabled():
		return
	var parent := get_parent()
	if parent == null:
		return
	# Sprite Fusion `fire` recipe with the violet void ramp (MIT). `amount`,
	# `speed` and `implosion` stay in the signature so every call site is kept.
	var fire := SpriteFusionFire.new()
	var width := maxf(radius * 2.4, 22.0)
	var height := clampf(radius * 0.8, 8.0, 26.0)
	var burn := clampf(lifetime * (1.1 if implosion else 0.75), 0.18, 0.65)
	var fire_size := clampf(0.7 + scale_max * 0.15, 0.7, 1.4)
	parent.add_child(fire)
	fire.play(Rect2(at.x - width / 2.0, at.y - height, width, height), burn, fire_size, VOID_RAMP, randi() % 9973 + 1)
	if amount < 0 and speed < 0.0:
		pass


func _body_center() -> Vector2:
	return global_position + Vector2(0.0, -20.0)


func _elemental_vfx_enabled() -> bool:
	var fx := _fx()
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))


func _shake(strength: float, duration: float) -> void:
	var fx := _fx()
	if fx != null and fx.has_method("shake"):
		fx.call("shake", strength, duration)
