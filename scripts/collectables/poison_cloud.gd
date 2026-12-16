class_name PoisonCloud
extends Area2D
## Poison cloud of the cutaneous tubers (T-0145) and of the poison wizard's orb
## (T-0152): it stays still and keeps whatever walks inside poisoned.
##
## The tubers' cloud poisons enemies; the boss's one poisons the player through
## the normal damage path (`take_damage_from`), so guard and parry still eat it.

## Cloud radius in pixels.
@export var radius: float = 44.0
## Poison damage per second the cloud leaves on each body inside.
@export var poison_dps: float = 4.0
## Seconds of poison applied on each tick (renews while they stay inside).
@export var poison_seconds: float = 3.0
## Seconds between two applications.
@export var tick_seconds: float = 0.5
## Seconds the cloud lasts.
@export var lifetime: float = 4.0
## Whether each tick also deals `poison_dps * tick_seconds` as a direct hit.
## Off for the poison orb's burst: it only applies the status.
@export var deals_damage: bool = true
## Whether the cloud poisons the player (the boss's orbs).
@export var hits_player: bool = false
## Whether the cloud poisons enemies (the tubers' one).
@export var hits_enemies: bool = true
## Tone of the drawn gas.
@export var cloud_color: Color = Color(0.32, 0.62, 0.16, 0.28)
## Off when another FX already draws the cloud (the big poison orb's Sprite
## Fusion `cloud` recipe).
@export var draw_gas: bool = true

## Gas lobes around the centre (unit offsets, scaled by `radius`), so the cloud
## reads as a puff instead of a flat disc.
const LOBES: Array[Vector2] = [
	Vector2(0.0, 0.0), Vector2(-0.58, 0.08), Vector2(0.58, 0.04),
	Vector2(-0.34, -0.46), Vector2(0.38, -0.42), Vector2(0.02, 0.46),
	Vector2(-0.66, -0.18), Vector2(0.68, -0.14),
]
## Small bright specks rising through the gas.
const BUBBLE_COLOR := Color(0.8, 1.0, 0.55)

var _age: float = 0.0
var _tick: float = 0.0
var _time: float = 0.0


## Fields only: called before the node enters the tree, so `_ready()` builds the
## collision with the final numbers.
func setup(radius_px: float, dps: float, life: float, seconds_poison: float, player_only: bool) -> void:
	radius = maxf(radius_px, 4.0)
	poison_dps = maxf(dps, 0.0)
	lifetime = maxf(life, 0.1)
	poison_seconds = maxf(seconds_poison, 0.0)
	hits_player = player_only
	hits_enemies = not player_only


func _ready() -> void:
	collision_layer = 0
	# Enemies live on layer 4 and the player on layer 2.
	collision_mask = 0
	if hits_enemies:
		collision_mask |= 4
	if hits_player:
		collision_mask |= 2
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	modulate.a = clampf(1.0 - _age / lifetime, 0.0, 1.0)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = tick_seconds
	for body in get_overlapping_bodies():
		var is_player := body.is_in_group("player")
		if is_player and not hits_player:
			continue
		if not is_player and not hits_enemies:
			continue
		_dose(body, is_player)


## The status plus the small direct hit of the tick. The player's hit goes
## through `take_damage_from`, so the guard, the parry and the i-frames work as
## with any other attack; a perfect parry can snuff the cloud by matching
## `attacker == self`.
func _dose(body: Node2D, is_player: bool) -> void:
	if body.has_method("apply_poison"):
		body.call("apply_poison", poison_dps, poison_seconds)
	if not deals_damage:
		return
	var hit := roundi(poison_dps * tick_seconds)
	if is_player and body.has_method("take_damage_from"):
		body.call("take_damage_from", hit, global_position, 0.0, 0.1, 0.0, self)
	elif not body.has_method("apply_poison") and body.has_method("take_damage"):
		# Anything without the state (crates, projectiles) still takes a hit.
		body.call("take_damage", poison_dps * tick_seconds)


func _draw() -> void:
	if not draw_gas:
		return
	# Soft halo, then wobbling lobes and rising specks: layered gas instead of a
	# flat green disc. Cheaper than a texture and reads at any radius.
	var fade := clampf(1.0 - _age / maxf(lifetime, 0.01), 0.0, 1.0)
	var base := Color(cloud_color, cloud_color.a * fade)
	draw_circle(Vector2.ZERO, radius * 1.05, Color(base, base.a * 0.35))
	for i in LOBES.size():
		var phase := _time * 1.7 + float(i) * 1.3
		var off: Vector2 = LOBES[i] * radius
		off += Vector2(sin(phase), cos(phase * 0.8)) * radius * 0.06
		var lobe := radius * (0.4 + 0.06 * sin(phase * 1.4))
		draw_circle(off, lobe, Color(base, base.a * 0.34))
		draw_circle(off * 0.9, lobe * 0.58, Color(cloud_color.lightened(0.12), base.a * 0.26))
	var count := 7
	for i in count:
		var rise := fmod(_time * 0.8 + float(i) * 0.19, 1.0)
		var angle := float(i) * TAU / float(count) + _time * 0.2
		var at := Vector2(cos(angle), sin(angle) * 0.7) * radius * (0.35 + 0.6 * rise)
		at.y -= rise * radius * 0.8
		draw_circle(at, 1.0 + float(i % 3) * 0.6, Color(BUBBLE_COLOR, (1.0 - rise) * 0.55 * fade))
