class_name PickupSparkles
extends Node2D

# ==============================================================================
# PICKUP SPARKLES (SPRITE FUSION RECIPE)
# ==============================================================================
# Pixel side of the free (MIT) `pickup` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/pickup
# The recipe lives in assets/vfx/spritefusion/pickup.ts. The node is a child of
# the pickup, so the two specks orbiting the object, the twinkle and the shadow
# on the ground follow it for free; `pop()` moves it to the `fx` node before the
# pickup frees itself, so the ring, the sparks and the motes outlive it. Every
# pixel is drawn in code: no textures, scenes or node per spark.

## One art pixel, in world units (the camera has no zoom).
const PIXEL := 1.0
## Seconds between twinkles (the recipe's 1.3 s cycle) and start offset.
const TWINKLE_PERIOD := 1.3
const TWINKLE_START := 0.4
## Share of the cycle the twinkle is on screen (0.22 of 1.3 s).
const TWINKLE_SHARE := 0.22
## Flat ellipse the specks orbit on, and its speed (rad/s).
const ORBIT_RADIUS := Vector2(9.0, 2.6)
const ORBIT_SPEED := 2.6
## Points kept of the trail left while flying (recipe: 7).
const TRAIL_MAX := 7
## Ground shadow: the recipe's near-black.
const SHADOW_TONE := Color(0.043, 0.031, 0.078)

## Sparks thrown by the pop, their speed and their life.
const POP_SPARKS := 14
const POP_SPARK_SPEED_MIN := 150.0
const POP_SPARK_SPEED_MAX := 300.0
const POP_SPARK_LIFT := 40.0
const POP_SPARK_LIFE_MIN := 0.75
const POP_SPARK_LIFE_MAX := 1.05
## A spark flies free this long before it is pulled into the player, and it is
## absorbed at this distance (px).
const ABSORB_DELAY := 0.12
const ABSORB_DISTANCE := 9.0
## Ring and flash of the pop, and how long the node lingers afterwards.
const RING_LIFE := 0.4
const FLASH_TIME := 0.08
const POP_LIFE := 0.5
## Idle orbit/twinkle redraw cadence (T-0218): 30 fps instead of every frame.
const REDRAW_INTERVAL := 1.0 / 30.0

## Five tones: white, light, bright, mid, dark. The default is the recipe's gold
## (coin); the pickups pass their own.
var tones := PackedColorArray([
	Color(1.0, 0.984, 0.909),
	Color(1.0, 0.925, 0.573),
	Color(1.0, 0.824, 0.263),
	Color(0.957, 0.663, 0.137),
	Color(0.659, 0.376, 0.102),
])
## Half width of the pickup sprite (px): sizes the shadow.
var half_width := 6.0
## Half height of the pickup sprite (px): places the twinkle.
var half_height := 6.0
## Local y of the ground under the pickup (NAN while falling or flying).
var ground_y := NAN


class Spark:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var life := 1.0
	var total := 1.0
	var size := 1
	var color := Color.WHITE
	var trail: Array[Vector2] = []


var _time := 0.0
var _flying := false
var _trail: Array[Vector2] = []
var _popping := false
var _pop_time := 0.0
var _pop_at := Vector2.ZERO
var _target: Node2D
var _sparks: Array[Spark] = []
var _motes: Array[Spark] = []
var _rings: Array[Dictionary] = []
var _absorbed := 0
var _rng := RandomNumberGenerator.new()
var _redraw_wait := 0.0


func _ready() -> void:
	# The pickups are scaled (the coin is 0.72): cancel it so one effect pixel is
	# one screen pixel instead of a blurry 0.72 px.
	var parent := get_parent()
	if parent is CanvasItem:
		var parent_scale: Vector2 = parent.global_scale
		if parent_scale.x > 0.0 and parent_scale.y > 0.0:
			scale = Vector2.ONE / parent_scale
	# Over the pickup's own sprite (children draw on top); below its tooltip.
	z_index = 2
	_rng.randomize()


func _process(delta: float) -> void:
	_time += delta
	if _popping:
		if not _advance_pop(delta):
			queue_free()
			return
	elif _flying:
		_record_trail()
	_redraw_wait -= delta
	if _redraw_wait <= 0.0:
		_redraw_wait = REDRAW_INTERVAL
		queue_redraw()


## Starts the trail: the pickup's own motion is what it follows.
func begin_flight() -> void:
	_flying = true
	_trail.clear()
	ground_y = NAN
	_redraw_wait = 0.0


## The pickup went back to the ground (inventory full, player gone).
func stop_flight() -> void:
	_flying = false
	_trail.clear()
	_redraw_wait = 0.0


## The pickup reached the player: the sparkles detach from it (they have to
## outlive it) and the recipe's pop plays, its sparks curving into `target`.
func pop(target: Node2D) -> void:
	if _popping:
		return
	_popping = true
	_flying = false
	_trail.clear()
	_target = target
	_pop_at = global_position
	_redraw_wait = 0.0
	var host := get_tree().get_first_node_in_group("fx") as Node2D
	var parent := get_parent()
	if host != null and host != parent:
		parent.remove_child(self)
		host.add_child(self)
	# World pixels: the pickup's own scale must not stretch the pop. The `fx` node
	# draws over the world (z 60), so 3 lands over the terrain and below the blood
	# sprays (4).
	z_index = 3
	scale = Vector2.ONE
	rotation = 0.0
	global_position = _pop_at
	_add_ring(Vector2.ZERO, 20.0)
	_spawn_sparks()


# ==============================================================================
# DRAWING
# ==============================================================================

func _draw() -> void:
	if _popping:
		_draw_pop()
		return
	_draw_shadow()
	_draw_trail()
	_draw_orbit(false)
	_draw_twinkle()
	_draw_orbit(true)


## Shadow under the object: it shrinks as the pickup rises and its width fades
## towards the tips, like the recipe's dithered ellipse.
func _draw_shadow() -> void:
	if is_nan(ground_y):
		return
	var depth := clampf(ground_y / 80.0, 0.0, 1.0)
	var radius := (half_width + 1.0) * (1.0 - 0.35 * depth)
	if radius < 1.0:
		return
	var alpha := (0.8 - 0.4 * depth) * (0.86 + 0.14 * sin(_time * 3.4))
	for x in range(-floori(radius), ceili(radius) + 1):
		var t := float(x) / radius
		var fade := 1.0 - t * t
		if fade <= 0.0:
			continue
		_px(Vector2(x, ground_y), Color(SHADOW_TONE, alpha * fade))
		if absf(t) < 0.6:
			_px(Vector2(x, ground_y + 1.0), Color(SHADOW_TONE, alpha * fade * 0.6))


## Two specks orbiting the object: behind it when their sine is negative, in
## front when it is positive (the recipe's two passes).
func _draw_orbit(front: bool) -> void:
	for i in 2:
		var angle := _time * ORBIT_SPEED + float(i) * PI
		if (sin(angle) > 0.0) != front:
			continue
		var offset := Vector2(cos(angle) * ORBIT_RADIUS.x, sin(angle) * ORBIT_RADIUS.y - 1.0)
		_px(offset, tones[1] if front else tones[3])


## Star glint every 1.3 s, its arms growing and shrinking.
func _draw_twinkle() -> void:
	var phase := fmod(_time + TWINKLE_START, TWINKLE_PERIOD) / TWINKLE_PERIOD
	if phase >= TWINKLE_SHARE:
		return
	var arm := roundi(2.5 * sin(phase / TWINKLE_SHARE * PI))
	_star(Vector2(-half_width * 0.44, -half_height * 0.4), arm, tones[0])


## Trail of the flight: the last positions of the pickup, newest first.
func _draw_trail() -> void:
	for i in range(1, _trail.size()):
		var colour := tones[2] if i < 3 else tones[3]
		draw_line(to_local(_trail[i - 1]), to_local(_trail[i]), colour, PIXEL, false)


func _draw_pop() -> void:
	if _pop_time < FLASH_TIME:
		_disc(Vector2.ZERO, 7.0 * (1.0 - _pop_time / FLASH_TIME) + 1.0, Color.WHITE)
	for ring in _rings:
		_draw_ring(ring)
	for spark in _sparks:
		_draw_spark(spark)
	for mote in _motes:
		var fade := mote.life / mote.total
		if fade * (0.6 + 0.4 * sin(mote.life * 30.0)) > 0.25:
			_star(mote.pos, mote.size, mote.color)


func _draw_ring(ring: Dictionary) -> void:
	var k := (_time - float(ring["t"])) / RING_LIFE
	if k >= 1.0:
		return
	var radius := 2.0 + float(ring["radius"]) * PickupMagnet.ease_out_cubic(k) * 2.0
	var colour: Color = Color.WHITE if k < 0.3 else tones[2]
	colour.a = clampf(1.2 - k, 0.0, 1.0)
	var thick := maxf(1.0, 2.0 * (1.0 - k))
	var center: Vector2 = ring["at"]
	# Only the circumference is visited: a filled disc test would cost thousands
	# of pixels per frame.
	var steps := maxi(roundi(TAU * radius), 8)
	for i in steps:
		var angle := TAU * float(i) / float(steps)
		var unit := Vector2(cos(angle), sin(angle))
		_px(center + unit * radius, colour)
		if thick > 1.5:
			_px(center + unit * (radius + 1.0), colour)


func _draw_spark(spark: Spark) -> void:
	for i in range(1, spark.trail.size()):
		var colour := tones[2] if i < 2 else tones[3]
		colour.a = 1.0 - float(i) / 5.0
		_px(spark.trail[i], colour)
	_star(spark.pos, spark.size, spark.color)


# ==============================================================================
# POP SIMULATION
# ==============================================================================

## Returns false when the pop is over and the node can free itself.
func _advance_pop(delta: float) -> bool:
	_pop_time += delta
	var target := _target_point()
	_advance_sparks(delta, target)
	_advance_motes(delta)
	for i in range(_rings.size() - 1, -1, -1):
		if _time - float(_rings[i]["t"]) > RING_LIFE:
			_rings.remove_at(i)
	return _pop_time <= POP_LIFE or not _sparks.is_empty() or not _motes.is_empty()


## The player's chest in this node's space: the pop is anchored where the pickup
## died, and the player keeps moving.
func _target_point() -> Vector2:
	if not is_instance_valid(_target):
		return Vector2.ZERO
	return to_local(PickupMagnet.chest_point(_target))


func _spawn_sparks() -> void:
	for i in POP_SPARKS:
		var angle := TAU * float(i) / float(POP_SPARKS) + _rng.randf_range(-0.2, 0.2)
		var speed := _rng.randf_range(POP_SPARK_SPEED_MIN, POP_SPARK_SPEED_MAX)
		var spark := Spark.new()
		spark.vel = Vector2(cos(angle) * speed, sin(angle) * speed - POP_SPARK_LIFT)
		spark.life = _rng.randf_range(POP_SPARK_LIFE_MIN, POP_SPARK_LIFE_MAX)
		spark.total = POP_SPARK_LIFE_MAX
		spark.size = 2 if _rng.randf() < 0.4 else 1
		spark.color = tones[_rng.randi_range(0, 2)]
		_sparks.append(spark)


func _advance_sparks(delta: float, target: Vector2) -> void:
	for i in range(_sparks.size() - 1, -1, -1):
		var spark := _sparks[i]
		var age := spark.total - spark.life
		spark.trail.insert(0, spark.pos)
		if spark.trail.size() > 5:
			spark.trail.pop_back()
		spark.life -= delta
		if spark.life <= 0.0:
			_sparks.remove_at(i)
			continue
		if is_instance_valid(_target) and age > ABSORB_DELAY:
			# Curving into the player: the recipe speeds the pull up as the spark
			# gets older, so the cloud collapses instead of drifting.
			var to_target := target - spark.pos
			var distance := maxf(to_target.length(), 1.0)
			var want := to_target / distance * (380.0 + 900.0 * age)
			spark.vel = spark.vel.lerp(want, minf(1.0, delta * (3.0 + 22.0 * age)))
			if distance < ABSORB_DISTANCE:
				_sparks.remove_at(i)
				_absorbed += 1
				if _absorbed % 3 == 0:
					_add_ring(target, 12.0)
				_spawn_motes(target)
				continue
		else:
			spark.vel -= spark.vel * 3.0 * delta
			spark.vel.y += 60.0 * delta
		spark.pos += spark.vel * delta


func _spawn_motes(at: Vector2) -> void:
	for i in 2:
		var mote := Spark.new()
		mote.pos = at + Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-14.0, 10.0))
		mote.vel = Vector2(_rng.randf_range(-12.0, 12.0), -_rng.randf_range(30.0, 80.0))
		mote.life = _rng.randf_range(0.4, 0.8)
		mote.total = 0.8
		mote.size = 1 if _rng.randf() < 0.3 else 0
		mote.color = tones[1] if _rng.randf() < 0.5 else tones[2]
		_motes.append(mote)


func _advance_motes(delta: float) -> void:
	for i in range(_motes.size() - 1, -1, -1):
		var mote := _motes[i]
		mote.life -= delta
		if mote.life <= 0.0:
			_motes.remove_at(i)
			continue
		mote.vel.x -= mote.vel.x * 1.5 * delta
		mote.pos += mote.vel * delta


func _add_ring(at: Vector2, radius: float) -> void:
	_rings.append({"at": at, "radius": radius, "t": _time})


func _record_trail() -> void:
	_trail.insert(0, global_position)
	if _trail.size() > TRAIL_MAX:
		_trail.pop_back()


# ==============================================================================
# PIXEL HELPERS
# ==============================================================================

## One world pixel, rounded: the effect never lands between two screen pixels.
func _px(at: Vector2, colour: Color) -> void:
	draw_rect(Rect2(at.round(), Vector2(PIXEL, PIXEL)), colour, true)


## Four-point star of `arm` pixels per direction (0 = a single dot).
func _star(center: Vector2, arm: int, colour: Color) -> void:
	var at := center.round()
	if arm <= 0:
		_px(at, colour)
		return
	for d in range(1, arm + 1):
		var tone := colour if d < arm else colour.darkened(0.2)
		_px(at + Vector2(d, 0), tone)
		_px(at + Vector2(-d, 0), tone)
		_px(at + Vector2(0, d), tone)
		_px(at + Vector2(0, -d), tone)
	_px(at, Color.WHITE)


func _disc(center: Vector2, radius: float, colour: Color) -> void:
	if radius <= 0.5:
		_px(center, colour)
		return
	var limit := ceili(radius)
	for y in range(-limit, limit + 1):
		for x in range(-limit, limit + 1):
			if Vector2(x, y).length_squared() <= radius * radius:
				_px(center + Vector2(x, y), colour)
