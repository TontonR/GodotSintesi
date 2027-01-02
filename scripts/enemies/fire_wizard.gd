class_name fire_wizard
extends basic_wizard
## Fire variant of the Bad Faith Wizard, *Wizard of the Embers* (T-0217):
## rebuilt from scratch with lightweight, grounded fire attacks (60+ FPS).
## Visual audit T-0217b raised every attack to ice/electric/poison quality:
##
##   * Fireball fan: 3 rolling ember orbs with halos, trails and aim guides;
##     the coals always land on the floor (never at chest height).
##   * Flame wave: a burning lane + start rune telegraph, then a layered wall of
##     fire sweeps the arena floor (dodge by jumping over it).
##   * Flame pillars: 3 bright ground seals with embers and a heat column that
##     erupt into tall layered fire pillars anchored to the floor.
##   * Solar repel: close-range knockback nova + phase-2 flare below 50 % HP.

const FIRE_TELL := Color(1.0, 0.55, 0.15)
const FIRE_CORE := Color(1.0, 0.92, 0.45)
const FIRE_MID := Color(1.0, 0.42, 0.08)
const FIRE_DARK := Color(0.65, 0.1, 0.02)

const EMBER_ORB_SCENE := preload("res://scenes/enemies/ember_orb.tscn")
const FLAME_WAVE_SCRIPT := preload("res://scripts/enemies/flame_wave.gd")
const FLAME_PILLARS_SCRIPT := preload("res://scripts/enemies/flame_pillars.gd")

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
## A burning lane telegraphs the run before the wall of fire starts moving.
func _cast_flame_wave() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var dir := signf(_player.global_position.x - global_position.x)
	if is_zero_approx(dir):
		dir = 1.0
	var start_x := global_position.x + dir * 28.0
	var travel := 440.0
	var end_x := start_x + dir * travel
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	if dungeon and dungeon.has_method("clamp_x_to_hall"):
		start_x = float(dungeon.call("clamp_x_to_hall", start_x, 34.0))
		end_x = float(dungeon.call("clamp_x_to_hall", end_x, 34.0))
	var ground_y := _ground_y_at(start_x)
	if is_nan(ground_y):
		ground_y = global_position.y
	var wave := FLAME_WAVE_SCRIPT.new() as Node2D
	if wave == null:
		return
	wave.call("setup", self, start_x, end_x, ground_y, 18, 0.55, 300.0)
	parent.add_child(wave)


## Spawns 3 telegraphed flame pillars directly on the arena floor with safe gaps.
func _cast_flame_pillars() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	var base_x := _player.global_position.x
	var sites: Array[Vector2] = []
	for offset_x: float in [-110.0, 0.0, 110.0]:
		var x: float = base_x + offset_x
		if dungeon and dungeon.has_method("clamp_x_to_hall"):
			x = float(dungeon.call("clamp_x_to_hall", x, 30.0))
		var y := _ground_y_at(x)
		if is_nan(y):
			y = _player.global_position.y
		sites.append(Vector2(x, y))
	var pillars := FLAME_PILLARS_SCRIPT.new() as Node2D
	if pillars == null:
		return
	pillars.call("setup", self, sites, 22, 0.95, 0.7, 26.0)
	parent.add_child(pillars)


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
	# A short Sprite Fusion fire patch gives the burst a visible body instead of
	# only loose sparks (phase break, repel, cast flash, death).
	var host := get_parent()
	if host == null:
		return
	var patch_size := clampf(float(amount) / 26.0, 0.55, 1.25)
	var half := 9.0 * patch_size
	var fire := SpriteFusionFire.new()
	host.add_child(fire)
	fire.play(Rect2(at.x - half, at.y - half, half * 2.0, half * 2.0), 0.3, 0.9 * patch_size, SpriteFusionFire.FIRE_RAMP, randi() % 9973 + 1)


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
