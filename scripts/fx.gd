extends Node2D

# ==============================================================================
# COMBAT EFFECTS, PICKUPS AND UI
# ==============================================================================
# Particles and texts live in the world; the red flash, in a screen layer.
# Everything is created in code: this node needs no scenes or external textures.
# Other systems find it in the "fx" group.

## Default blood red. Every layer of the death burst is derived from it, so an
## enemy only has to set one `blood_color` to change its own.
const BLOOD_COLOR := Color(0.82, 0.11, 0.1)
const VFX_SETTINGS_SCRIPT := preload("res://scripts/vfx_settings.gd")
const PARRY_CUE_SCRIPT := preload("res://scripts/fx/parry_cue.gd")
## Live-effect budgets (T-0218): kept high enough for normal fights, the caps
## scale with Graphics quality and only kick in during large swarms.
const MAX_BLOOD_SPRAYS := 14
const MAX_POISON_FX := 8
const MAX_NUMBER_LABELS := 48
const MAX_BURST_NODES := 120

var _camera: Camera2D
var _shake_time := 0.0
var _shake_duration := 0.01
var _shake_strength := 0.0
## Camera's own framing (the player's brings (60, -102)); shake
## is added on top and this value is restored at the end, not zero.
var _camera_base_offset := Vector2.ZERO
var _flash: ColorRect
var _flash_tween: Tween
var _text_layer: CanvasLayer
var _dot_texture: ImageTexture
var _streak_texture: ImageTexture
var _vfx_settings: Node
## Cyan-white flash of the electric shock (T-0161) and its one-frame hitch.
var _shock: ColorRect
var _shock_tween: Tween
var _hit_stopping := false


func _ready() -> void:
	add_to_group("fx")
	_get_vfx_settings()
	_dot_texture = _solid_texture(2)
	_streak_texture = _make_streak_texture()
	_build_layers()


func _process(delta: float) -> void:
	if _shake_time <= 0.0:
		return
	_shake_time = maxf(_shake_time - delta, 0.0)
	var camera := _get_camera()
	if camera == null:
		return
	if _shake_time <= 0.0:
		camera.offset = _camera_base_offset
		_shake_strength = 0.0
		return
	var amount := _shake_strength * (_shake_time / _shake_duration)
	camera.offset = _camera_base_offset + Vector2(randf_range(-amount, amount), randf_range(-amount, amount))


# ==============================================================================
# API FOR THE REST OF THE GAME
# ==============================================================================

## Hit on an enemy: a directional blood jet, sparks and damage number. If
## critical, more golden sparks, bigger number and short shake.
func enemy_hit(
	world_position: Vector2,
	damage: float,
	critical: bool = false,
	blood_color: Color = BLOOD_COLOR,
	emit_blood: bool = true,
	shatter: bool = false,
	shatter_color: Color = Color(0.85, 0.85, 0.85),
	hit_cue: String = "hit_flesh"
) -> void:
	Sfx.play(hit_cue, randf_range(0.94, 1.06))
	if shatter:
		_shatter_hit(world_position, shatter_color)
	elif emit_blood:
		Sfx.play("blood_splat", randf_range(0.92, 1.08), -5.0)
		_blood_hit(world_position, blood_color)
	if critical:
		Sfx.play("hit_crit", randf_range(0.96, 1.04))
		_burst(world_position, Color(1.0, 0.8, 0.32), 14, 140.0, 0.45, 1.2, 280.0, 4.0)
		_burst(world_position, Color(1.0, 1.0, 0.9), 6, 90.0, 0.25, 0.8, 120.0, 2.0)
		shake(1.0, 0.06)
		if damage >= 1.0:
			_number(world_position + Vector2(0.0, -10.0), str(roundi(damage)), Color(1.0, 0.78, 0.28), 12)
		return
	_burst(world_position, Color(1.0, 0.85, 0.55), 8, 90.0, 0.35, 0.9)
	if damage >= 1.0:
		_number(world_position + Vector2(0.0, -10.0), str(roundi(damage)), Color(1.0, 0.93, 0.72))


## Directional spray for a normal hit. It flies away from the player and is
## lighter than the death burst, so every sword hit reads without covering the
## screen in blood.
func _shatter_hit(world_position: Vector2, shatter_color: Color) -> void:
	var shat := SpriteFusionShatter.new()
	shat.shatter_color = shatter_color
	add_child(shat)
	shat.play(world_position)


func _blood_hit(world_position: Vector2, blood_color: Color) -> void:
	if get_tree().get_nodes_in_group("blood_sprays").size() >= _budget(MAX_BLOOD_SPRAYS):
		return
	var direction := 1
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and absf(world_position.x - player.global_position.x) > 1.0:
		direction = 1 if world_position.x > player.global_position.x else -1
	var spray := SpriteFusionBlood.new()
	spray.blood_color = blood_color
	spray.amount = 0.55
	spray.size = 0.8
	add_child(spray)
	spray.play(world_position, direction)


## Damage-over-time tick: small ember burst and an orange number.
func burn_tick(world_position: Vector2, damage: float) -> void:
	_burst(world_position + Vector2(0.0, -4.0), Color(1.0, 0.45, 0.12, 0.9), 3, 28.0, 0.35, 0.6, -40.0, 2.0, 120.0)
	if damage > 0.0:
		_number(world_position + Vector2(0.0, -14.0), "%.1f" % damage, Color(1.0, 0.55, 0.16), 8)


## Poison damage-over-time tick (T-0145): a small green bubble burst and the
## damage number in the acid palette, so it reads apart from the burns.
func poison_tick(world_position: Vector2, damage: float) -> void:
	_burst(world_position + Vector2(0.0, -4.0), Color(0.62, 0.92, 0.35, 0.9), 3, 24.0, 0.35, 0.6, -50.0, 2.0, 110.0)
	if damage > 0.0 and poison_vfx_enabled():
		_number(world_position + Vector2(0.0, -14.0), "%.1f" % damage, Color(0.7, 0.95, 0.42), 8)


## Poison pool on the ground: the Sprite Fusion `poison` recipe, kind `puddle`.
func poison_pool(world_position: Vector2, lifetime: float = 3.0, size: float = 1.0) -> void:
	if not poison_vfx_enabled() or _poison_fx_full():
		return
	var pool := SpriteFusionPoison.new()
	add_child(pool)
	pool.play(world_position, lifetime, size)


## Poison gas burst on the ground: the Sprite Fusion `poison` recipe, kind `cloud`.
func poison_cloud(world_position: Vector2, lifetime: float = 6.0, size: float = 1.4) -> void:
	if not poison_vfx_enabled() or _poison_fx_full():
		return
	var cloud := SpriteFusionPoison.new()
	add_child(cloud)
	cloud.play_cloud(world_position, lifetime, size)


## Expanding bubble ring of an orb impact (T-0175).
func poison_burst(world_position: Vector2, max_radius: float = 26.0, big: bool = false) -> void:
	if not poison_vfx_enabled():
		return
	Sfx.play("poison_burst", randf_range(0.94, 1.08))
	var burst := PoisonBurst.new()
	add_child(burst)
	burst.play(world_position, max_radius, big)


## Optional combat FX follow Graphics quality (T-0190): High draws them, Low
## hides them. Damage, timing and hit tests never depend on this.
func _high_quality_fx() -> bool:
	return GameSettings.get_instance().quality == GameSettings.Quality.HIGH


## Live-node cap for this graphics quality (low quality halves each budget).
func _budget(base: int) -> int:
	return maxi(1, roundi(float(base) * GameSettings.get_instance().particle_scale()))


func _poison_fx_full() -> bool:
	return get_tree().get_nodes_in_group("poison_fx").size() >= _budget(MAX_POISON_FX)


## Whether the poison effects are drawn (high graphics quality). The status
## itself keeps working in low quality; only the drawing is skipped.
func poison_vfx_enabled() -> bool:
	return _high_quality_fx()


## Whether the storm effects are drawn (high graphics quality). Every electric
## attack keeps its damage and its timing; only the drawing and the shock flash
## go.
func lightning_vfx_enabled() -> bool:
	return _high_quality_fx()


## Whether the fire, frost and void kits are drawn (high graphics quality).
## Their attacks keep their damage and timing; only the drawing is skipped.
func elemental_vfx_enabled() -> bool:
	return _high_quality_fx()


## Enemy death: the Sprite Fusion blood spray (strands, drops, mist, drips and
## stains that dry on the ground) in the enemy's `blood_color`, a light spark
## burst and the camera hit. The spray is radial and heavier than a hit, so it
## reads as an explosion instead of a jet flying to one side.
func enemy_death(
	world_position: Vector2,
	blood_color: Color = BLOOD_COLOR,
	emit_blood: bool = true,
	shatter: bool = false,
	shatter_color: Color = Color(0.85, 0.85, 0.85)
) -> void:
	if shatter:
		Sfx.play("enemy_die_shatter", randf_range(0.95, 1.05))
	elif not emit_blood:
		Sfx.play("enemy_die_ghost", randf_range(0.95, 1.05))
	else:
		Sfx.play("enemy_die", randf_range(0.92, 1.06))
	if shatter:
		var shat := SpriteFusionShatter.new()
		shat.shatter_color = shatter_color
		add_child(shat)
		shat.play(world_position)
	elif emit_blood:
		Sfx.play("blood_splat", randf_range(0.9, 1.06), -2.0)
		if get_tree().get_nodes_in_group("blood_sprays").size() < _budget(MAX_BLOOD_SPRAYS):
			var spray := SpriteFusionBlood.new()
			spray.blood_color = blood_color
			add_child(spray)
			spray.play(world_position, 0)
		_burst(world_position, blood_color.lightened(0.75), 8, 120.0, 0.3, 0.7, 260.0, 4.0)
	shake(1.4, 0.12)


## Player damage: red number, sparks, camera shake and flash.
func player_hit(world_position: Vector2, damage: float) -> void:
	Sfx.play("player_hurt", randf_range(0.95, 1.05))
	_burst(world_position, Color(1.0, 0.3, 0.28), 10, 110.0, 0.4, 1.0)
	_number(world_position, str(-roundi(damage)), Color(1.0, 0.42, 0.38))
	shake(2.5, 0.18)
	damage_flash()


## Coin picked up: golden sparks and "+1".
func coin_pickup(world_position: Vector2) -> void:
	Sfx.play("coin", randf_range(0.96, 1.08))
	_burst(world_position, Color(1.0, 0.85, 0.3), 10, 80.0, 0.45, 0.9)
	_number(world_position + Vector2(0.0, -8.0), "+1", Color(1.0, 0.88, 0.35))


## Item picked up: green sparks.
func item_pickup(world_position: Vector2) -> void:
	Sfx.play("pickup")
	_burst(world_position, Color(0.55, 1.0, 0.65), 14, 70.0, 0.6, 1.0)


## Healing: the Sprite Fusion `heal` effect (floor light, rising columns,
## bands climbing the body and outlined crosses) plus the "+N" number, only for
## consumables (`big = true`). Otherwise a small burst of green particles from
## the player. `world_position` is the player's FEET.
func heal(world_position: Vector2, amount: int, big: bool = false) -> void:
	if big:
		Sfx.play("player_heal")
		var effect := SpriteFusionHeal.new()
		add_child(effect)
		effect.play(world_position)
	else:
		_burst(world_position + Vector2(0.0, -20.0), Color(0.55, 1.0, 0.65, 0.85), 6, 45.0, 0.45, 0.85)
	if amount > 0:
		_number(world_position + Vector2(0.0, -58.0), "+%d" % amount, Color(0.55, 1.0, 0.6))


## Forces the dust colour while the alpha is above 0; cleared with `Color(0,0,0,0)`.
## The castle interior sets its own stone tone here (T-0102).
var dust_color: Color = Color(0, 0, 0, 0)


## Dust (jumping, landing, running). `strength` scales size and speed.
## The caller passes the feet point: the cloud opens hugging the ground.
## The color comes from the biome's grass (lightened) so it reads as local soil.
func dust(world_position: Vector2, amount: int = 4, strength: float = 1.0) -> void:
	var color := Color(0.84, 0.8, 0.72, 0.75)
	if dust_color.a > 0.0:
		# No biome to read (inside the castle, T-0102): the caller's tone wins.
		color = dust_color
	else:
		var biome := _biome_at(world_position.x)
		if biome:
			color = biome.grass_color.lightened(0.35)
			color.a = 0.75
	_burst(world_position, color, amount, 38.0 * strength, 0.42, 1.1 * strength, 240.0, 4.0)


## Crate hit: wood splinters from the impact point plus a little dust, so a
## sword hit reads even without a damage number.
func crate_hit(world_position: Vector2) -> void:
	Sfx.play("crate_hit", randf_range(0.95, 1.08))
	_burst(world_position, Color(0.72, 0.52, 0.3), 6, 85.0, 0.35, 0.85, 420.0, 2.5, 140.0, true)
	_burst(world_position, Color(0.9, 0.84, 0.7, 0.7), 3, 35.0, 0.3, 1.0, 200.0, 3.0)


## Crate broken: the Sprite Fusion style burst of `SpriteFusionCrate` (white
## flash, tumbling planks bouncing on the crate's ground line, dithered dust
## and glints) plus a short camera shake.
func crate_break(world_position: Vector2) -> void:
	Sfx.play("crate_break", randf_range(0.95, 1.06))
	var burst := SpriteFusionCrate.new()
	add_child(burst)
	burst.play(world_position)
	shake(1.2, 0.09)


## Resolves the settings singleton without depending on the autoload identifier.
## The fallback keeps the toggle working while the editor has not reloaded an
## externally edited `project.godot` (T-0096).
func _get_vfx_settings() -> Node:
	if is_instance_valid(_vfx_settings):
		return _vfx_settings
	var tree := get_tree()
	if tree == null:
		return null
	_vfx_settings = tree.root.get_node_or_null("VfxSettings")
	if _vfx_settings == null:
		_vfx_settings = VFX_SETTINGS_SCRIPT.new()
		_vfx_settings.name = "VfxSettings"
		tree.root.add_child(_vfx_settings)
	return _vfx_settings


## Leaves shaken off a bush the player walks through: short, slow burst that
## falls with its own gravity.
func leaves(world_position: Vector2, color: Color, amount: int = 7) -> void:
	# Same global toggle as the ambient rain: bushes stop shedding too.
	var vfx := _get_vfx_settings()
	if vfx != null and not bool(vfx.get("leaves_enabled")):
		return
	_burst(world_position, color, amount, 45.0, 0.65, 0.9, 150.0, 2.5, 70.0)


## Parry: the Sprite Fusion `impact` clash plus the directional guard arc,
## rejection streaks and lingering embers, a popping notice, shake, flash and a
## short hitstop for the player. `tint` (transparent = default) recolours the
## whole impact, so an enemy parry reads as its own move with a smaller shake
## and flash and no hitstop. `aim` points from the guard to the attacker (rad);
## transparent with no aim keeps the recipe's random orientation. `text` is
## the floating notice (grabs use their own translated escape text).
func parry(
	world_position: Vector2,
	tint: Color = Color.TRANSPARENT,
	aim: float = INF,
	text: String = "PARRY!"
) -> void:
	Sfx.play("viking_clash" if tint.a > 0.0 else "player_parry", randf_range(0.97, 1.05))
	var tinted := tint.a > 0.0
	var notice := tint if tinted else Color(1.0, 0.95, 0.65)
	var flash := tint if tinted else Color(1.0, 0.95, 0.72)
	var impact := SpriteFusionParry.new()
	impact.tint = tint
	impact.size = 0.7
	add_child(impact)
	impact.play(world_position, aim)
	if tinted:
		_number(world_position + Vector2(0.0, -12.0), text, notice, 10, 1.15)
		shake(0.9, 0.1)
		damage_flash(flash, 0.12, 0.0, 0.2)
	else:
		_number(world_position + Vector2(0.0, -26.0), text, notice, 12, 1.35)
		shake(2.0, 0.13)
		damage_flash(flash, 0.26, 0.02, 0.18)
		_hit_stop(2)


## Parry window open: a persistent guard arc in front of the player that
## closes over `duration` (the real parry window), with no text, shake or
## flash. `tint` recolours it for the no-honour warrior.
func parry_ready(
	world_position: Vector2,
	tint: Color = Color.TRANSPARENT,
	aim: float = INF,
	duration: float = 0.2
) -> void:
	var angle := 0.0 if is_inf(aim) else aim
	var cue = PARRY_CUE_SCRIPT.new()
	add_child(cue)
	cue.play_ready(world_position, angle, tint, duration)


## Normal block outside the parry window: a short muted steel arc and sparks,
## with no flash, shake or text, so a perfect parry reads apart from a block.
func block(
	world_position: Vector2,
	tint: Color = Color.TRANSPARENT,
	aim: float = INF
) -> void:
	Sfx.play("player_block", randf_range(0.95, 1.06))
	var angle := 0.0 if is_inf(aim) else aim
	var cue = PARRY_CUE_SCRIPT.new()
	add_child(cue)
	cue.play_block(world_position, angle, tint)


## Shakes the camera without touching its position: only the offset, with gradual falloff.
func shake(strength: float, duration: float) -> void:
	var camera := _get_camera()
	if camera == null:
		return
	# Only captured at the start: if shakes chain, the current offset
	# already carries the tremor and must not become the new framing.
	if _shake_time <= 0.0:
		_camera_base_offset = camera.offset
	_shake_strength = maxf(_shake_strength, strength)
	_shake_duration = maxf(duration, 0.01)
	_shake_time = _shake_duration


## Full-screen flash (below the HUD). Red damage color by default. `hold` and
## `fade` let the storm strike keep its cold white flash on screen longer.
func damage_flash(color: Color = Color(1.0, 0.12, 0.12), alpha: float = 0.3, hold: float = 0.0, fade: float = 0.28) -> void:
	if _flash == null:
		return
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash.color = color
	_flash.color.a = 0.0
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", alpha, 0.04)
	if hold > 0.0:
		_flash_tween.tween_interval(hold)
	_flash_tween.tween_property(_flash, "color:a", 0.0, fade)


## Electric shock (T-0161): the screen freezes for a frame, flashes cold white
## for 0.3 s and fades out over 1.3 s. It is not a stun: no damage over time
## and no extra lock, only the hitch. Every impact restarts the flash instead of
## stacking, and the whole thing is skipped with the storm VFX off.
func shock_screen() -> void:
	if not lightning_vfx_enabled():
		return
	Sfx.play("lightning_zap", randf_range(0.96, 1.04))
	if _shock == null:
		_build_shock_layer()
	if _shock_tween and _shock_tween.is_valid():
		_shock_tween.kill()
	_shock.color = Color(0.86, 0.98, 1.0, 0.8)
	_shock_tween = create_tween()
	_shock_tween.tween_interval(0.3)
	_shock_tween.tween_property(_shock, "color:a", 0.0, 1.3)
	_hit_stop()


## One rendered frame at zero speed: a hitch, not a pause. Two `process_frame`
## waits are used because the signal fires before the frame is drawn, so a
## single one could restore the speed before anything freezes. Never fights
## with a paused tree or an already frozen clock; the previous time scale is
## restored so debug fast/slow modes survive the hitch.
func _hit_stop(frames: int = 2) -> void:
	if _hit_stopping or not is_inside_tree():
		return
	if get_tree().paused or Engine.time_scale <= 0.0:
		return
	_hit_stopping = true
	var previous_scale := Engine.time_scale
	Engine.time_scale = 0.0
	for _i in maxi(frames, 1):
		await get_tree().process_frame
	Engine.time_scale = previous_scale
	_hit_stopping = false


# ==============================================================================
# CONSTRUCTION
# ==============================================================================

## Number layer (8, below the HUD) and flash layer (9, also below the HUD).
func _build_layers() -> void:
	_text_layer = CanvasLayer.new()
	_text_layer.name = "DamageNumbers"
	_text_layer.layer = 8
	add_child(_text_layer)

	var flash_layer := CanvasLayer.new()
	flash_layer.name = "DamageFlash"
	flash_layer.layer = 9
	add_child(flash_layer)
	var root := Control.new()
	root.name = "FlashRoot"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash = ColorRect.new()
	_flash.name = "Color"
	_flash.color = Color(1.0, 0.12, 0.12, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Cold flash of the electric shock, on its own layer so it can stack above the
## red damage flash. Built on first use: the storm acts are the only ones that
## ever ask for it.
func _build_shock_layer() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ShockFlash"
	layer.layer = 9
	add_child(layer)
	var root := Control.new()
	root.name = "ShockRoot"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shock = ColorRect.new()
	_shock.name = "Color"
	_shock.color = Color(0.86, 0.98, 1.0, 0.0)
	_shock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_shock)
	_shock.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Floating number: rises and fades. Placed in screen coordinates
## so camera zoom does not change its size. `pop_scale` > 1 adds a short
## scale pop from that size, used by the "PARRY!" notice.
func _number(
	world_position: Vector2,
	text: String,
	color: Color,
	font_size: int = 9,
	pop_scale: float = 1.0
) -> void:
	if _text_layer == null or get_tree().get_nodes_in_group("number_labels").size() >= _budget(MAX_NUMBER_LABELS):
		return
	var label := Label.new()
	label.add_to_group("number_labels")
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	label.add_theme_constant_override("outline_size", 3)
	_text_layer.add_child(label)
	label.reset_size()
	label.position = (get_viewport().get_canvas_transform() * world_position).round()
	if pop_scale > 1.0:
		label.pivot_offset = label.size * 0.5
		label.position -= label.size * 0.5
		label.scale = Vector2(pop_scale, pop_scale)
	var target := label.position + Vector2(randf_range(-3.0, 3.0), -18.0)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", target, 0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.45).set_delay(0.2)
	if pop_scale > 1.0:
		tween.tween_property(label, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.finished.connect(label.queue_free)


## One-shot particle burst.
func _burst(
	world_position: Vector2,
	color: Color,
	amount: int,
	speed: float,
	lifetime: float,
	strength: float,
	gravity: float = 320.0,
	radius: float = 3.0,
	spread: float = 180.0,
	align_to_velocity: bool = false
) -> void:
	if get_tree().get_nodes_in_group("fx_bursts").size() >= _budget(MAX_BURST_NODES):
		return
	var particles := CPUParticles2D.new()
	particles.add_to_group("fx_bursts")
	particles.texture = _streak_texture if align_to_velocity else _dot_texture
	particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	particles.one_shot = true
	particles.emitting = false
	# Graphics quality (T-0101): low halves combat particles, never below one.
	particles.amount = maxi(roundi(amount * GameSettings.get_instance().particle_scale()), 1)
	particles.lifetime = lifetime
	particles.explosiveness = 1.0
	particles.direction = Vector2.UP
	particles.spread = spread
	particles.gravity = Vector2(0.0, gravity)
	particles.initial_velocity_min = speed * 0.45
	particles.initial_velocity_max = speed
	particles.scale_amount_min = 0.5 * strength
	particles.scale_amount_max = 1.0 * strength
	particles.color = color
	particles.particle_flag_align_y = align_to_velocity
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = radius
	add_child(particles)
	particles.global_position = world_position
	particles.emitting = true
	get_tree().create_timer(lifetime + 0.3).timeout.connect(particles.queue_free)


## White pixel reused by all particles (tinted with `color`).
func _solid_texture(size: int) -> ImageTexture:
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


## Elongated drop (2×5) for blood: with `particle_flag_align_y` it stretches in
## the jet's direction and reads as splatter, not as a square spark.
func _make_streak_texture() -> ImageTexture:
	var image := Image.create(2, 5, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


## Biome under a world X; null if the generator does not exist yet.
func _biome_at(world_x: float) -> Biome:
	var world := get_tree().get_first_node_in_group("world_generator")
	if world == null or not world.has_method("biome_at_world_x"):
		return null
	return world.call("biome_at_world_x", world_x) as Biome


func _get_camera() -> Camera2D:
	if _camera and is_instance_valid(_camera):
		return _camera
	_camera = get_viewport().get_camera_2d() as Camera2D
	return _camera
