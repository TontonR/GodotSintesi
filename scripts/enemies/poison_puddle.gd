class_name PoisonPuddle
extends Area2D
## Poison puddle of the poison wizard (T-0152): a rune telegraphs the spot,
## then a bubbling pool stays for a few seconds poisoning and slowing whoever
## stands inside. Everything is drawn in code (no texture), the damage keeps
## working with the poison VFX off and a perfect parry snuffs it early.

## Seconds the rune is visible before the pool opens (the dodge window).
@export var telegraph_time: float = 1.1
## Seconds the pool deals damage after opening.
@export var lifetime: float = 3.0
## Pool radius (px).
@export var radius: float = 34.0
## Damage of one tick inside.
@export var tick_damage: int = 2
## Seconds between two ticks.
@export var tick_seconds: float = 0.5
## Poison left by each tick (dps and seconds).
@export var poison_dps: float = 2.0
@export var poison_seconds: float = 3.0
## Movement multiplier while inside (0.8 = 20 % slower).
@export var slow_multiplier: float = 0.8
## Seconds the slow lasts; every tick renews it, so walking out clears it.
@export var slow_seconds: float = 0.3

## Telegraph particles in the poison palette of Sprite Fusion's `poison` recipe.
const TELEGRAPH_BODY := Color(0.74, 1.0, 0.42, 1.0)
const TELEGRAPH_BRIGHT := Color(0.88, 1.0, 0.55, 1.0)
const TELEGRAPH_DARK := Color(0.14, 0.33, 0.18, 0.0)

var _caster: Node2D = null
var _time: float = 0.0
var _tick: float = 0.0
var _telegraph_fx_timer: float = 0.0
var _opened := false
var _closing := false
## Sprite Fusion poison `puddle` recipe (world space) once the pool opens.
var _pool: SpriteFusionPoison = null
var _telegraph_particles: CPUParticles2D = null


## The wizard only tells it who cast it (for the parry notice and the direction
## of the hit); every value stays in the exports.
func setup(caster: Node2D) -> void:
	_caster = caster


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	_connect_player_parry()
	_build_telegraph_particles()


func _physics_process(delta: float) -> void:
	_time += delta
	if not _opened:
		_telegraph_fx_timer -= delta
		if _telegraph_fx_timer <= 0.0 and _vfx_enabled():
			_telegraph_fx_timer = 0.08
			_emit_telegraph_tick()
			_emit_telegraph_tick()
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


## Gas particles and rising bubbles in the spawn zone instead of a bright ring.
func _build_telegraph_particles() -> void:
	if not _vfx_enabled():
		return
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var particles := CPUParticles2D.new()
	particles.name = "SpawnBubbles"
	particles.texture = ImageTexture.create_from_image(image)
	particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	particles.amount = 42
	particles.lifetime = 0.8
	particles.preprocess = 0.45
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = maxf(radius * 0.9, 4.0)
	particles.direction = Vector2.UP
	particles.spread = 55.0
	particles.gravity = Vector2(0.0, -22.0)
	particles.initial_velocity_min = 14.0
	particles.initial_velocity_max = 42.0
	particles.scale_amount_min = 0.8
	particles.scale_amount_max = 2.2
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.22, 0.65, 1.0])
	ramp.colors = PackedColorArray([
		Color(TELEGRAPH_BODY, 0.0),
		TELEGRAPH_BRIGHT,
		TELEGRAPH_BODY,
		TELEGRAPH_DARK,
	])
	particles.color_ramp = ramp
	particles.z_index = 3
	add_child(particles)
	_telegraph_particles = particles


func _emit_telegraph_tick() -> void:
	var fx := _fx()
	if fx == null or not fx.has_method("poison_tick"):
		return
	var angle := randf() * TAU
	var r := sqrt(randf()) * radius * 0.8
	fx.call(
		"poison_tick",
		global_position + Vector2(cos(angle) * r, sin(angle) * r * 0.35),
		0.0
	)


func _stop_telegraph() -> void:
	if _telegraph_particles != null and is_instance_valid(_telegraph_particles):
		_telegraph_particles.emitting = false


## Rune gives way to the pool: bubbles start, the camera gets a small push and
## the first tick is queued right away.
func _open() -> void:
	_opened = true
	_tick = tick_seconds
	_stop_telegraph()
	_open_pool()
	var fx := _fx()
	if fx != null and fx.has_method("poison_tick"):
		fx.call("poison_tick", global_position, 0.0)


## Opens the recipe pool (Sprite Fusion `poison`, kind `puddle`, MIT) on this
## spot for the whole lifetime. Raw size 14 px half-width at 1.0.
func _open_pool() -> void:
	if not _vfx_enabled():
		return
	var host := get_parent()
	if host == null:
		return
	_pool = SpriteFusionPoison.new()
	host.add_child(_pool)
	_pool.play(global_position, lifetime, maxf(radius / 14.0, 0.4))


## Stops the damage, lets the last bubbles drift and frees the node. Also called
## when the wizard needs the slot for a fourth puddle.
func close_early() -> void:
	if _closing:
		return
	_closing = true
	set_physics_process(false)
	_stop_telegraph()
	# `monitoring` cannot change inside a physics callback.
	set_deferred("monitoring", false)
	if _pool != null and is_instance_valid(_pool):
		_pool.stop()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not overlaps_body(player):
		return
	if player.has_method("apply_poison"):
		player.call("apply_poison", poison_dps, poison_seconds)
	if player.has_method("apply_slow"):
		player.call("apply_slow", slow_multiplier, slow_seconds)
	if player.has_method("take_damage_from"):
		var origin := global_position
		if is_instance_valid(_caster):
			origin = _caster.global_position
		player.call("take_damage_from", tick_damage, origin, 0.0, 0.1, 0.0, self)
	elif player.has_method("take_damage"):
		player.call("take_damage", tick_damage)


## Stops the hazard when a perfect parry lands against this puddle.
func _connect_player_parry() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


func _on_player_parried(attacker: Node) -> void:
	if attacker == self:
		close_early()


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


func _vfx_enabled() -> bool:
	var fx := _fx()
	if fx == null or not fx.has_method("poison_vfx_enabled"):
		return true
	return bool(fx.call("poison_vfx_enabled"))
