class_name poison_wizard
extends bad_faith_wizard
## Poison variant of the Bad Faith Wizard, *Wizard of the Rot* (T-0152): the boss
## of a meadow castle. Same body, phase break, damage cut while its summons live
## and arena portal as the base wizard; what changes is the kit:
##
##   * green robes (a sprite tint until there is art) and green blood,
##   * poison orbs that burst into a small cloud instead of the bolt fan,
##   * a telegraphed poison puddle that poisons and slows, instead of the dark
##     fire column (`Cast.FIRE` never comes out here),
##   * the repel nova, kept as it is but read in green,
##   * two normal slimes instead of the knights, with no dark fire on them.
##
## Nothing here is gated by an `element` flag: the base wizard is untouched, so
## the purple one keeps its own kit.

## Cast that drops the puddle. The base enum only has BURST/FIRE/REPEL.
const CAST_PUDDLE := 7

## Robe tint of the variant: a multiply over the purple sprite, the closest
## thing to green clothes without new art.
const ROBE_TINT := Color(0.62, 1.0, 0.6)
## Green of the repel tell, so the nova reads apart from the golden one.
const POISON_TELL := Color(0.6, 0.95, 0.4)
## Blood and spores of the variant.
const ROT_BLOOD := Color(0.35, 0.85, 0.3)
const SPORE := Color(0.55, 0.95, 0.35)

@export_group("Poison")
## Poison puddles that may be alive at the same time. The oldest one closes
## early when a new one would be the fourth.
@export var max_puddles: int = 3
## Chance of a puddle on a roll: the rest are orbs.
@export var puddle_chance: float = 0.4
## Spore particles around the body (0 = none).
@export var spore_amount: int = 18

## Puddles this wizard still owns, oldest first.
var _puddles: Array[Node2D] = []


func _init() -> void:
	super()
	music_theme = "boss_poison"
	blood_color = ROT_BLOOD
	# Small direct hit; the cloud behind it is the real threat.
	projectile_damage = 8.0
	projectile_speed = 140.0
	attack_cooldown = 2.4


func _ready() -> void:
	super()
	if sprite != null:
		sprite.modulate = ROBE_TINT
	_build_spores()


## Green while it is not poisoned (the purple one goes back to white), so the
## hit flash never washes the variant's colour away.
func _base_tint() -> Color:
	if has_poison():
		return super._base_tint()
	return ROBE_TINT


# ---------------------------------------------------------------------------
# Casts
# ---------------------------------------------------------------------------

## Same shape as the base: the nova is still the answer to a player glued to the
## wizard, and every other roll is either an orb or a puddle.
func _pick_cast() -> void:
	if _repel_cd_left <= 0.0 and (_player_is_close() or randf() < repel_chance):
		_pending_cast = Cast.REPEL
		attack_animation = &"attack2"
		_start_repel_tell()
		return
	_pending_cast = CAST_PUDDLE if randf() < puddle_chance else Cast.BURST
	attack_animation = &"attack"


func _perform_attack() -> void:
	match _pending_cast:
		Cast.REPEL:
			_repel_player()
		CAST_PUDDLE:
			_spawn_puddle()
		_:
			_shoot_burst()


## Green tell before the nova, the only change to the shared repel.
func _start_repel_tell() -> void:
	_set_tell(POISON_TELL, 0.12)


## Marks the player's spot and drops the puddle there, on the hall floor.
## Ownership is a plain list, pruned on every call, so a freed puddle can never
## block the next one.
func _spawn_puddle() -> void:
	if not is_instance_valid(_player):
		return
	var parent := get_parent()
	if parent == null:
		return
	_prune_puddles()
	while _puddles.size() >= max_puddles:
		var oldest := _puddles[0]
		_puddles.remove_at(0)
		if is_instance_valid(oldest) and oldest.has_method("close_early"):
			oldest.call("close_early")
	var puddle := PoisonPuddle.new()
	puddle.setup(self)
	parent.add_child(puddle)
	puddle.global_position = Vector2(
		_player.global_position.x,
		_ground_y_at(_player.global_position.x) - 2.0
	)
	_puddles.append(puddle)


func _prune_puddles() -> void:
	for i in range(_puddles.size() - 1, -1, -1):
		var puddle := _puddles[i]
		if not is_instance_valid(puddle) or puddle.is_queued_for_deletion():
			_puddles.remove_at(i)


# ---------------------------------------------------------------------------
# Summons: two normal slimes, no dark fire
# ---------------------------------------------------------------------------

## Slimes land one on each side of the wizard, grounded on the hall floor and
## announced by a puff of spores instead of the abyssal gateway. The damage cut
## and the second wave at 50 % are the base wizard's, untouched.
func _summon_wave() -> void:
	if not summon_scene:
		return
	var parent := get_parent()
	if parent == null:
		return
	var dungeon := get_tree().get_first_node_in_group("dungeon")
	for i in summon_count:
		var slime := summon_scene.instantiate() as EnemyBase
		if slime == null:
			continue
		var side := -1.0 if i % 2 == 1 else 1.0
		var at := global_position + Vector2(side * summon_offset, 0.0)
		if dungeon and dungeon.has_method("clamp_x_to_hall"):
			at.x = float(dungeon.call("clamp_x_to_hall", at.x, 24.0))
		at.y = _ground_y_at(at.x)
		parent.add_child(slime)
		slime.global_position = at
		# Fades out of the spores instead of popping mid-air.
		slime.modulate.a = 0.0
		var fade := slime.create_tween()
		fade.tween_property(slime, "modulate:a", 1.0, 0.3).set_delay(0.1)
		_spore_burst(at)
		_summons.append(slime)


## Green puff where a slime lands: the Sprite Fusion poison pool, small and
## short, plus its bubbles. Purely visual.
func _spore_burst(at: Vector2) -> void:
	var fx := _fx()
	if fx == null:
		return
	if fx.has_method("poison_pool"):
		fx.call("poison_pool", at, 0.8, 0.7)
	if fx.has_method("poison_tick"):
		fx.call("poison_tick", at + Vector2(0.0, -6.0), 0.0)


# ---------------------------------------------------------------------------
# Spores around the body
# ---------------------------------------------------------------------------

## Slow green spores around the wizard, the same trick as the base's dark fire:
## a 2×2 white pixel as particle texture. The root is scaled ×2, so every value
## is halved to keep the cloud at its intended size in world pixels.
func _build_spores() -> void:
	if spore_amount <= 0:
		return
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var spores := CPUParticles2D.new()
	spores.name = "Spores"
	spores.texture = ImageTexture.create_from_image(image)
	spores.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spores.amount = spore_amount
	spores.lifetime = 1.5
	spores.position = Vector2(0.0, -10.0)
	spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	spores.emission_rect_extents = Vector2(7.0, 6.0)
	spores.direction = Vector2.UP
	spores.spread = 45.0
	spores.gravity = Vector2(0.0, -18.0)
	spores.initial_velocity_min = 6.0
	spores.initial_velocity_max = 16.0
	spores.scale_amount_min = 0.3
	spores.scale_amount_max = 0.8
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([SPORE, Color(ROT_BLOOD, 0.0)])
	spores.color_ramp = ramp
	add_child(spores)


# ---------------------------------------------------------------------------
# Death
# ---------------------------------------------------------------------------

## A last green burst before the corpse plays, so the kill reads as rot.
func _on_death() -> void:
	_spore_burst(global_position)
	for puddle in _puddles:
		if is_instance_valid(puddle) and puddle.has_method("close_early"):
			puddle.call("close_early")
	_puddles.clear()
	super()
