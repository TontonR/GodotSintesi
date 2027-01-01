class_name IceCrystal
extends Area2D
## Ice crystal cluster of the frost wizard (T-0196): ice sparkles warn the
## spot (no ring since T-0204), then a Sprite Fusion `ice` `crystals` cluster
## erupts and stays for a few seconds. Anyone standing on it when it erupts is
## frozen; after that, touching the crystals only deals damage. A perfect parry
## shatters it early.

## Seconds the sparkles are visible before the crystals erupt (the dodge window).
@export var telegraph_time: float = 1.1
## Seconds the crystals stay after erupting.
@export var lifetime: float = 3.0
## Cluster radius (px).
@export var radius: float = 32.0
## Damage of one contact tick after the eruption.
@export var tick_damage: int = 2
## Seconds between two contact ticks.
@export var tick_seconds: float = 0.5
## Visual scale of the Sprite Fusion `crystals` recipe.
@export var visual_size: float = 1.0

## Ice sparkle tones, warm white core to deep cyan tips.
const SPARKLE_TONES: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.86, 0.97, 1.0),
	Color(0.55, 0.86, 1.0),
	Color(0.28, 0.64, 0.96),
]

var _caster: Node2D = null
var _time: float = 0.0
var _tick: float = 0.0
var _opened := false
var _closing := false
## Sprite Fusion `ice` `crystals` recipe (world space) once it erupts.
var _vis: SpriteFusionIce = null
## Ice sparkles that mark the spot while the telegraph runs (T-0204).
var _telegraph_fx: CPUParticles2D = null


## The wizard only tells it who cast it (for the parry notice and the direction
## of the hit); every value stays in the exports.
func setup(caster: Node2D, damage: int = tick_damage) -> void:
	_caster = caster
	tick_damage = maxi(damage, 0)


func _ready() -> void:
	z_index = 4
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	_connect_player_parry()
	if _vfx_enabled():
		_build_telegraph_fx()


func _physics_process(delta: float) -> void:
	_time += delta
	if not _opened:
		if _time >= telegraph_time:
			_open()
		return
	if _time - telegraph_time >= lifetime:
		close_early()
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = tick_seconds
	_hit_player()


## Sparkles give way to the crystals and the first test is made right away.
func _open() -> void:
	Sfx.play("ice_burst", randf_range(0.95, 1.05))
	_opened = true
	_tick = tick_seconds
	_stop_telegraph_fx()
	var player := _player()
	if player != null and overlaps_body(player) and player.has_method("apply_freeze"):
		player.call("apply_freeze")
	_open_crystals()


## Opens the recipe cluster (Sprite Fusion `ice`, kind `crystals`, MIT) on this
## spot for the whole lifetime.
func _open_crystals() -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_vis = SpriteFusionIce.new()
	host.add_child(_vis)
	_vis.setup_crystals(global_position, visual_size, "shatter", maxf(lifetime - 0.5, 0.1), randi() % 9973 + 1)


## Shatters the crystals, stops the damage and frees the node. Also called
## when the wizard needs the slot for a fourth cluster or dies.
func close_early() -> void:
	if _closing:
		return
	_closing = true
	Sfx.play("ice_shatter", randf_range(0.95, 1.08))
	_stop_telegraph_fx()
	set_physics_process(false)
	# `monitoring` cannot change inside a physics callback.
	set_deferred("monitoring", false)
	if _vis != null and is_instance_valid(_vis):
		_vis.stop()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)


## Contact damage only: the freeze already happened at the eruption.
func _hit_player() -> void:
	var player := _player()
	if player == null or not overlaps_body(player):
		return
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


## Pretty ice sparkles over the spot (no ring/circle): a 7 px four-point star
## texture (white core, pale cyan arms, deep cyan tips) rising slowly from the
## ground patch, with a soft in/out fade.
func _build_telegraph_fx() -> void:
	_telegraph_fx = CPUParticles2D.new()
	_telegraph_fx.name = "TelegraphSparkles"
	_telegraph_fx.texture = _sparkle_texture()
	_telegraph_fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_telegraph_fx.amount = 30
	_telegraph_fx.lifetime = 0.85
	_telegraph_fx.preprocess = 0.4
	_telegraph_fx.randomness = 0.5
	_telegraph_fx.local_coords = false
	_telegraph_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_telegraph_fx.emission_rect_extents = Vector2(radius * 0.85, 3.0)
	_telegraph_fx.direction = Vector2(0.0, -1.0)
	_telegraph_fx.spread = 45.0
	_telegraph_fx.gravity = Vector2(0.0, -16.0)
	_telegraph_fx.initial_velocity_min = 12.0
	_telegraph_fx.initial_velocity_max = 30.0
	_telegraph_fx.damping_min = 6.0
	_telegraph_fx.damping_max = 12.0
	_telegraph_fx.scale_amount_min = 0.7
	_telegraph_fx.scale_amount_max = 1.6
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.7, 1.0])
	ramp.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(0.93, 0.99, 1.0, 1.0),
		Color(0.55, 0.86, 1.0, 0.9),
		Color(0.35, 0.7, 1.0, 0.0),
	])
	_telegraph_fx.color_ramp = ramp
	add_child(_telegraph_fx)
	_telegraph_fx.emitting = true


func _stop_telegraph_fx() -> void:
	if _telegraph_fx == null or not is_instance_valid(_telegraph_fx):
		_telegraph_fx = null
		return
	_telegraph_fx.emitting = false
	_telegraph_fx.queue_free()
	_telegraph_fx = null


## Small pixel star used by the telegraph sparkles.
static func _sparkle_texture() -> ImageTexture:
	var image := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	for i in 7:
		var d := absi(i - 3)
		var tone := clampi(d, 0, SPARKLE_TONES.size() - 1)
		image.set_pixel(3, i, SPARKLE_TONES[tone])
		image.set_pixel(i, 3, SPARKLE_TONES[tone])
	for dx in [-1, 1]:
		for dy in [-1, 1]:
			image.set_pixel(3 + dx, 3 + dy, SPARKLE_TONES[2])
	return ImageTexture.create_from_image(image)


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _connect_player_parry() -> void:
	var player := _player()
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


func _on_player_parried(attacker: Node) -> void:
	if attacker == self:
		close_early()


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("elemental_vfx_enabled"):
		return true
	return bool(fx.call("elemental_vfx_enabled"))
