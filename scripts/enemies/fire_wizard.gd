class_name fire_wizard
extends basic_wizard
## Fire variant of the Bad Faith Wizard, *Wizard of the Embers* (T-0217):
## rebuilt from scratch with lightweight, grounded fire attacks (60+ FPS, no
## floating SpriteFusionFire grids):
##
##   * Fireball fan: 3 bright orange-red fireballs aimed at the player.
##   * Flame wave: a low, grounded wave of fire sweeping across the arena floor
##     (dodge by jumping over it).
##   * Flame pillars: 3 telegraphed ground runes that erupt into tall fire
##     pillars anchored to the floor, leaving safe gaps between them.
##   * Solar repel: close-range knockback nova + phase-2 flare below 50 % HP.

const FIRE_TELL := Color(1.0, 0.55, 0.15)
const FIRE_CORE := Color(1.0, 0.92, 0.45)
const FIRE_MID := Color(1.0, 0.42, 0.08)
const FIRE_DARK := Color(0.65, 0.1, 0.02)

const EMBER_ORB_SCENE := preload("res://scenes/enemies/ember_orb.tscn")

enum FireCast { FIREBALLS, WAVE, PILLARS, REPEL }

var _fire_cast: int = FireCast.FIREBALLS
var _wave_cd: float = 0.0
var _pillars_cd: float = 0.0
var _dot_tex: ImageTexture
var _aura: CPUParticles2D


func _init() -> void:
	super()
	music_theme = "boss"
	blood_color = Color(1.0, 0.42, 0.1)
	summon_scene = null
	summon_portal_scene = null
	burst_count = 3
	burst_spread_deg = 32.0
	attack_cooldown = 2.0
	projectile_speed = 260.0
	projectile_damage = 14.0


func _ready() -> void:
	super()
	projectile = EMBER_ORB_SCENE
	_build_aura()


func _physics_process(delta: float) -> void:
	_wave_cd = maxf(_wave_cd - delta, 0.0)
	_pillars_cd = maxf(_pillars_cd - delta, 0.0)
	super(delta)


func _cast_sound() -> String:
	match _fire_cast:
		FireCast.REPEL:
			return "magic_cast_big"
		FireCast.PILLARS:
			return "fire_burst"
		_:
			return "fire_cast"


func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_fire_cast = FireCast.REPEL
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_set_tell(FIRE_TELL, 0.12)
		return
	var roll := randf()
	if _pillars_cd <= 0.0 and roll < 0.36:
		_fire_cast = FireCast.PILLARS
		_pillars_cd = 6.5
	elif _wave_cd <= 0.0 and roll < 0.70:
		_fire_cast = FireCast.WAVE
		_wave_cd = 5.0
	else:
		_fire_cast = FireCast.FIREBALLS
	_pending_cast = Cast.BURST
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _fire_cast:
		FireCast.REPEL:
			_repel_player()
			_spawn_ember_burst(_body_center(), 22, 110.0)
		FireCast.PILLARS:
			_cast_flame_pillars()
		FireCast.WAVE:
			_cast_flame_wave()
		_:
			_shoot_burst()
			_spawn_ember_burst(_get_projectile_spawn_position(), 12, 75.0)


func _phase_break() -> void:
	_spawn_ember_burst(_body_center(), 30, 140.0)
	_shake(2.4, 0.18)
	super()


func _on_death() -> void:
	if _aura:
		_aura.emitting = false
	_spawn_ember_burst(_body_center(), 36, 150.0)
	_shake(2.4, 0.18)
	super()


# ---------------------------------------------------------------------------
# Grounded fire attacks
# ---------------------------------------------------------------------------

## Sweeping low flame wave anchored to the arena floor; dodge by jumping.
func _cast_flame_wave() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var dir := signf(_player.global_position.x - global_position.x)
	if is_zero_approx(dir):
		dir = 1.0
	var start_x := global_position.x + dir * 24.0
	var ground_y := _ground_y_at(start_x)
	if is_nan(ground_y):
		ground_y = global_position.y

	var wave := Area2D.new()
	wave.collision_layer = 0
	wave.collision_mask = 2
	wave.global_position = Vector2(start_x, ground_y)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28.0, 26.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -13.0)
	wave.add_child(shape)

	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(-14, 0), Vector2(-10, -22), Vector2(-2, -16),
		Vector2(4, -28), Vector2(12, -14), Vector2(14, 0)
	])
	poly.color = FIRE_MID
	wave.add_child(poly)

	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([
		Vector2(-8, 0), Vector2(-4, -14), Vector2(3, -18), Vector2(8, 0)
	])
	core.color = FIRE_CORE
	wave.add_child(core)

	parent.add_child(wave)

	var hit_done := false
	wave.body_entered.connect(func(body: Node2D) -> void:
		if hit_done or not body.is_in_group("player"):
			return
		hit_done = true
		if body.has_method("take_damage_from"):
			body.take_damage_from(18, wave.global_position, 140.0, 0.15, 0.0, self)
		elif body.has_method("take_damage"):
			body.take_damage(18)
	)

	var travel := dir * 360.0
	var tween := wave.create_tween()
	tween.tween_property(wave, "global_position:x", start_x + travel, 1.35)
	tween.tween_callback(wave.queue_free)


## Spawns 3 telegraphed flame pillars directly on the arena floor with safe gaps.
func _cast_flame_pillars() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	var base_x := _player.global_position.x
	for offset_x: float in [-110.0, 0.0, 110.0]:
		var x: float = base_x + offset_x
		if dungeon and dungeon.has_method("clamp_x_to_hall"):
			x = float(dungeon.call("clamp_x_to_hall", x, 28.0))
		var y := _ground_y_at(x)
		if is_nan(y):
			y = _player.global_position.y
		_spawn_single_pillar(parent, Vector2(x, y))


func _spawn_single_pillar(parent: Node, ground_pos: Vector2) -> void:
	var pillar := Area2D.new()
	pillar.collision_layer = 0
	pillar.collision_mask = 2
	pillar.global_position = ground_pos

	var rune := Polygon2D.new()
	rune.polygon = PackedVector2Array([
		Vector2(-18, -3), Vector2(18, -3), Vector2(18, 1), Vector2(-18, 1)
	])
	rune.color = Color(FIRE_TELL.r, FIRE_TELL.g, FIRE_TELL.b, 0.75)
	pillar.add_child(rune)

	var flame := Polygon2D.new()
	flame.polygon = PackedVector2Array([
		Vector2(-14, 0), Vector2(-10, -64), Vector2(0, -104), Vector2(10, -64), Vector2(14, 0)
	])
	flame.color = FIRE_MID
	flame.visible = false
	pillar.add_child(flame)

	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([
		Vector2(-7, 0), Vector2(-4, -48), Vector2(0, -78), Vector2(4, -48), Vector2(7, 0)
	])
	core.color = FIRE_CORE
	core.visible = false
	pillar.add_child(core)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28.0, 96.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -48.0)
	shape.disabled = true
	pillar.add_child(shape)

	parent.add_child(pillar)

	var tween := pillar.create_tween()
	tween.tween_property(rune, "color:a", 0.25, 0.25)
	tween.tween_property(rune, "color:a", 0.95, 0.25)
	tween.tween_property(rune, "color:a", 0.35, 0.25)
	tween.tween_callback(func() -> void:
		if not is_instance_valid(pillar):
			return
		rune.visible = false
		flame.visible = true
		core.visible = true
		shape.disabled = false
		_spawn_ember_burst(ground_pos + Vector2(0.0, -24.0), 14, 95.0)
		_shake(1.6, 0.12)
		for body in pillar.get_overlapping_bodies():
			if body.is_in_group("player"):
				if body.has_method("take_damage_from"):
					body.take_damage_from(22, ground_pos, 90.0, 0.15, 0.0, self)
				elif body.has_method("take_damage"):
					body.take_damage(22)
	)
	tween.tween_interval(0.55)
	tween.tween_callback(func() -> void:
		if is_instance_valid(pillar):
			pillar.queue_free()
	)


# ---------------------------------------------------------------------------
# Lightweight pixel-art ember FX
# ---------------------------------------------------------------------------

func _build_aura() -> void:
	if not _elemental_vfx_enabled():
		return
	_aura = CPUParticles2D.new()
	_aura.texture = _pixel_tex()
	_aura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_aura.amount = 14
	_aura.lifetime = 0.75
	_aura.position = Vector2(0.0, -16.0)
	_aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_aura.emission_rect_extents = Vector2(12.0, 14.0)
	_aura.direction = Vector2.UP
	_aura.spread = 22.0
	_aura.gravity = Vector2(0.0, -30.0)
	_aura.initial_velocity_min = 14.0
	_aura.initial_velocity_max = 32.0
	_aura.scale_amount_min = 1.0
	_aura.scale_amount_max = 2.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ramp.colors = PackedColorArray([FIRE_CORE, FIRE_MID, Color(FIRE_DARK.r, FIRE_DARK.g, FIRE_DARK.b, 0.0)])
	_aura.color_ramp = ramp
	add_child(_aura)


func _spawn_ember_burst(at: Vector2, amount: int, speed: float) -> void:
	if not _elemental_vfx_enabled():
		return
	var fx := _fx()
	if fx != null and fx.has_method("_burst"):
		fx.call("_burst", at, FIRE_MID, amount, speed, 0.45, 1.3, 180.0, 3.0)


func _pixel_tex() -> ImageTexture:
	if _dot_tex != null:
		return _dot_tex
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_dot_tex = ImageTexture.create_from_image(img)
	return _dot_tex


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
