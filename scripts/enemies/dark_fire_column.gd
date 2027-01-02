class_name dark_fire_column
extends Area2D
## Zone of damage the boss wizard drops on the player's position, drawn with
## Sprite Fusion's **Energy** plasma orb (`assets/vfx/spritefusion/energy.ts`,
## kind `orb`): a magenta ball grows over the telegraph, then hovers above the
## ground throwing filaments and zapping the floor — every zap *is* one damage
## tick. Once it erupts it slides sideways, 50/50 left or right, so standing
## still is not enough to end the damage.
##
## The recipe draws on a pixel grid where 1 art px = `pixel_size` world px; the
## body is Bayer-dithered exactly like `orb()` so it keeps the pack's texture.

## Damage of the eruption itself, dealt once when the orb lands.
@export var eruption_damage: int = 20
## Damage of one tick while the player stays inside.
@export var damage_per_tick: int = 2
## Seconds between two ticks while the player is inside. The ground zap is
## timed from this, so the visual and the damage can never drift apart.
@export var tick_interval: float = 0.5
## Seconds the zone is visible before it erupts (the dodge window).
@export var telegraph_time: float = 0.75
## Seconds the zone stays up after erupting.
@export var burn_time: float = 1.6
## Fraction of the burn a perfect parry leaves behind (0.4 = 60 % shorter).
@export var parry_burn_scale: float = 0.4
## Radius of the plasma orb (world px).
@export var orb_radius: float = 20.0
## How far the orb hovers above the ground line (world px).
@export var orb_hover: float = 56.0
## World px per art pixel — the pack draws at this size and so does the port.
@export var pixel_size: float = 2.0
## Width of the ground warning ellipse (world px).
@export var column_width: float = 44.0
## Light-orange palette (fire wizard, T-0163) instead of the dark magenta one.
@export var fire_mode: bool = false
## Sideways speed of the zone once it erupts (world px/s). 0 nails it to the
## spot. The direction is rolled once, 50/50 left or right.
@export var drift_speed: float = 60.0

## Pink ramp from `RAMPS.pink` in energy.ts, light → dark. Pink is the pack's
## own orb palette and its dark end is purple, so it still reads as the wizard.
## `fire_mode` swaps this ramp for `FIRE` in `_ready()`.
var C0 := Color("#ffffff")
var C1 := Color("#ffd8f5")
var C2 := Color("#ff9ee4")
var C3 := Color("#ff5fd0")
var C4 := Color("#d43cc4")
var C5 := Color("#8a2bb0")
var C6 := Color("#4b1a7a")
var C7 := Color("#250d42")
## Ember ramp: white-hot to charcoal, the fire variant of the same orb.
const FIRE: Array[Color] = [
	Color("#fffdf0"), Color("#fff3c4"), Color("#ffd166"), Color("#ff9f45"),
	Color("#e8541f"), Color("#b83a12"), Color("#7a2410"), Color("#3a1108")
]
## Same 4×4 Bayer matrix the recipe dithers with.
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Seconds between two filament redraws (the recipe refreshes every 2 frames
## at 30 fps).
const FILAMENT_STEP := 0.0667
## Seconds a ground zap stays on screen.
const ZAP_LIFE := 0.12
## Seconds the orb takes to shrink away when the burn ends.
const SHRINK_TIME := 0.4

enum Phase { TELEGRAPH, BURN }

var _phase: Phase = Phase.TELEGRAPH
var _timer: float = 0.0
var _tick_timer: float = 0.0
var _caster: Node2D = null
var _player: Node2D = null
var _inside: bool = false
var _closing: bool = false
## Local Y of the ground, read from the collision shape so the warning ellipse
## and the orb sit exactly where the damage box ends.
var _base_y: float = 0.0
## Seconds since the node was born: drives the bob and the core pulse.
var _age: float = 0.0
## 0 → 1 growth of the orb; drops back to 0 while the zone burns out.
var _orb_size: float = 0.0
## Seconds left before the orb is gone for good.
var _shrink_left: float = -1.0
## Signed sideways speed, rolled once so the zone commits to a side.
var _drift: float = 0.0
var _filament_timer: float = 0.0
var _zap_left: float = -1.0
## Ground bolt of the tick currently on screen, in art pixels.
var _zap_paths: Array = []
var _filaments: Array = []
## Pulse tween on the telegraph ellipse; killed when the orb erupts.
var _pulse: Tween
var _rune_fill: Polygon2D
var _rune_ring: Line2D
var _sparks: CPUParticles2D


## Called by the wizard right after instantiating it. Fields only: `_ready()`
## has not run yet when this is called, so nothing here may touch the tree.
func setup(
	erupt: int,
	tick: int,
	caster: Node2D,
	telegraph: float,
	burn: float,
	interval: float
) -> void:
	eruption_damage = maxi(erupt, 0)
	damage_per_tick = maxi(tick, 0)
	_caster = caster
	telegraph_time = maxf(telegraph, 0.05)
	burn_time = maxf(burn, 0.1)
	tick_interval = maxf(interval, 0.05)


func _ready() -> void:
	if fire_mode:
		C0 = FIRE[0]
		C1 = FIRE[1]
		C2 = FIRE[2]
		C3 = FIRE[3]
		C4 = FIRE[4]
		C5 = FIRE[5]
		C6 = FIRE[6]
		C7 = FIRE[7]
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_connect_player_parry()
	_base_y = _measure_base()
	_drift = drift_speed if randf() < 0.5 else -drift_speed
	_build_rune()
	_build_sparks()
	_timer = telegraph_time
	_start_pulse()


func _physics_process(delta: float) -> void:
	_age += delta
	# The burn-out keeps ticking so the orb can shrink and redraw itself.
	if _shrink_left >= 0.0:
		_shrink_left -= delta
		_orb_size = maxf(_shrink_left / SHRINK_TIME, 0.0)
		queue_redraw()
		if _shrink_left <= 0.0:
			queue_free()
		return
	_timer -= delta
	_filament_timer -= delta
	if _filament_timer <= 0.0:
		_filament_timer = FILAMENT_STEP
		_refilament()
	if _phase == Phase.TELEGRAPH:
		_orb_size = 1.0 - clampf(_timer / maxf(telegraph_time, 0.05), 0.0, 1.0)
		queue_redraw()
		if _timer <= 0.0:
			_erupt()
		return
	# The zone slides once it is live: the telegraph marks where it starts and
	# the burn carries it across the floor. Everything inside (the warning
	# ellipse, the zaps, the sparks) is a child, so it all follows for free.
	global_position.x += _drift * delta
	_tick_timer -= delta
	if _tick_timer <= 0.0:
		_tick_timer = tick_interval
		_damage_player(damage_per_tick, 0.1)
		_zap()
	if _zap_left >= 0.0:
		_zap_left -= delta
		if _zap_left < 0.0:
			_zap_left = -1.0
	queue_redraw()
	if _timer <= 0.0:
		_burn_out()


# ---------------------------------------------------------------------------
# Telegraph and eruption
# ---------------------------------------------------------------------------

## Swallows the warning ellipse in a flash, pops the orb in and shakes the
## camera. The eruption lands the one-off burst the parry window is aimed at.
func _erupt() -> void:
	Sfx.play("fire_burst", randf_range(0.92, 1.05))
	_phase = Phase.BURN
	_timer = burn_time
	_tick_timer = tick_interval
	_orb_size = 1.0
	if _pulse:
		_pulse.kill()
	_rune_fill.visible = false
	_rune_ring.visible = false
	_refilament()
	var fx := _fx()
	if fx:
		fx.call("shake", 2.0, 0.18)
	# The burst lands after `_timer` is set, so a parry can already cut it.
	_damage_player(eruption_damage, 0.15)
	_zap()
	queue_redraw()


## Stops the ticks, shrinks the orb and frees the node once it is gone.
func _burn_out() -> void:
	if _closing:
		return
	_closing = true
	# 'monitoring' cannot change inside a physics callback.
	set_deferred("monitoring", false)
	_shrink_left = SHRINK_TIME


func _start_pulse() -> void:
	_pulse = create_tween()
	_pulse.set_loops()
	var step := maxf(telegraph_time, 0.1) * 0.35
	_pulse.tween_property(_rune_ring, "width", 4.0, step)
	_pulse.tween_property(_rune_ring, "width", 2.0, step)
	_pulse.tween_property(_rune_fill, "color:a", 0.12, step)
	_pulse.tween_property(_rune_fill, "color:a", 0.5, step)


## One ground zap: a jagged bolt from the orb to the floor plus a star burst.
## Refreshed every `tick_interval`, which is the damage cadence.
func _zap() -> void:
	var art := pixel_size
	var c := _orb_centre()
	var land := Vector2(randf_range(-14.0, 14.0), _base_y)
	_zap_left = ZAP_LIFE
	var origin := Vector2(c.x, c.y + orb_radius * _orb_size * 0.6)
	_zap_paths = _bolt(
		origin.x / art, origin.y / art,
		land.x / art, land.y / art,
		0.3, 0.5, 1.0, 0
	)
	_sparks.position = land
	_sparks.restart()


## Regenerates the six filaments that lick the orb, like the recipe does
## every other frame.
func _refilament() -> void:
	var art := pixel_size
	var c := _orb_centre()
	var rad := orb_radius * _orb_size / art
	_filaments.clear()
	for i in 6:
		var a := TAU * float(i) / 6.0 + _age * 1.5
		var end := Vector2(
			c.x / art + cos(a) * (rad - 0.8),
			c.y / art + sin(a) * (rad - 0.8)
		)
		var path := _bolt(c.x / art, c.y / art, end.x, end.y, 0.2, 0.5, 0.35, 0)
		for p in path:
			_filaments.append(p)


# ---------------------------------------------------------------------------
# Damage and parry
# ---------------------------------------------------------------------------

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player = body
		_inside = true


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_inside = false


## One-connect pattern (same as the wolf): a perfect parry against this
## zone is matched back through `attacker == self`.
func _connect_player_parry() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_signal("parried"):
		return
	var handler := Callable(self, "_on_player_parried")
	if not player.is_connected("parried", handler):
		player.connect("parried", handler)


## The parry snuffs the zone: whatever burn is left is cut to
## `parry_burn_scale` of itself, so a clean guard ends the hazard early.
func _on_player_parried(attacker: Node) -> void:
	if attacker != self or _phase != Phase.BURN or _closing:
		return
	_timer = maxf(_timer * parry_burn_scale, 0.0)


func _damage_player(amount: int, lock: float) -> void:
	if amount <= 0 or not _inside or not is_instance_valid(_player):
		return
	if not overlaps_body(_player):
		return
	var origin := global_position
	if is_instance_valid(_caster):
		origin = _caster.global_position
	# `self` is the attacker (same convention as `demon_fire`): the parry
	# notice then points straight back at this zone. The origin stays the
	# wizard so `is_attack_from_front` still reads a real direction.
	var applied := false
	if _player.has_method("take_damage_from"):
		applied = bool(_player.take_damage_from(amount, origin, 0.0, lock, 0.0, self))
	elif _player.has_method("take_damage"):
		_player.take_damage(amount)
		applied = true
	if applied and _player.has_method("show_burn_fx"):
		_player.call("show_burn_fx", 1.4)


func _fx() -> Node:
	return get_tree().get_first_node_in_group("fx")


# ---------------------------------------------------------------------------
# Drawing — port of `orb()` from assets/vfx/spritefusion/energy.ts
# ---------------------------------------------------------------------------

func _orb_centre() -> Vector2:
	# The recipe bobs the orb three art pixels; keep the same breath.
	return Vector2(0.0, _base_y - orb_hover + sin(_age * 1.7) * 3.0 * pixel_size)


func _draw() -> void:
	if _orb_size <= 0.01:
		return
	var art := pixel_size
	var c := _orb_centre()
	var cx := c.x / art
	var cy := c.y / art
	var rad := orb_radius * _orb_size / art
	if rad < 0.6:
		return

	# Body: Bayer-dithered dark ball, light rim on the outer band.
	var cells := int(ceil(rad))
	for gy in range(-cells, cells + 1):
		for gx in range(-cells, cells + 1):
			var dx := float(gx) + 0.5
			var dy := float(gy) + 0.5
			var d := sqrt(dx * dx + dy * dy) / rad
			if d > 1.0:
				continue
			if 0.15 + 0.55 * d * d > _bayer(gx, gy):
				_px(cx + gx, cy + gy, C6 if d > 0.8 else C7)

	# Filaments: jagged bolts licking out of the core.
	_stroke(_filaments, C1, C2)

	# Rings around the ball.
	_ring(cx, cy, rad + 0.3, 1.0, C3, 1.0)
	_ring(cx, cy, rad + 1.2, 1.0, C6, 1.0)

	# Core: white-hot centre with a pulsing halo.
	var pulse := 0.8 + 0.2 * sin(_age * 7.0)
	var cr := (2.4 + 1.2 * pulse) * _orb_size
	_disc(cx, cy, cr + 1.4, C3)
	_disc(cx, cy, cr, C1)
	_disc(cx, cy, cr * 0.55, C0)

	# Ground zap: the visible half of a damage tick.
	if _zap_left >= 0.0:
		var k := 1.0 - _zap_left / ZAP_LIFE
		_stroke(_zap_paths, C0 if k < 0.45 else C1, C2)


func _bayer(x: int, y: int) -> float:
	return (float(BAYER[((y & 3) << 2) | (x & 3)]) + 0.5) / 16.0


## One art pixel.
func _px(x: float, y: float, color: Color) -> void:
	draw_rect(
		Rect2(round(x) * pixel_size, round(y) * pixel_size, pixel_size, pixel_size),
		color
	)


## Filled disc in art-pixel coordinates (the recipe draws on a pixel grid).
func _disc(cx: float, cy: float, radius: float, color: Color) -> void:
	if radius <= 0.0:
		return
	var r2 := radius * radius
	var cells := int(ceil(radius))
	for y in range(int(floor(cy)) - cells, int(floor(cy)) + cells + 1):
		for x in range(int(floor(cx)) - cells, int(floor(cx)) + cells + 1):
			var dx := float(x) + 0.5 - cx
			var dy := float(y) + 0.5 - cy
			if dx * dx + dy * dy <= r2:
				_px(x, y, color)


## Annulus in art-pixel coordinates; `alpha` below 1 is Bayer-dithered, which
## is how the recipe fades its rings without going soft.
func _ring(cx: float, cy: float, radius: float, thickness: float, color: Color, alpha: float = 1.0) -> void:
	var ro := radius + thickness * 0.5
	var ri := maxf(radius - thickness * 0.5, 0.0)
	var ro2 := ro * ro
	var ri2 := ri * ri
	var cells := int(ceil(ro))
	for y in range(int(floor(cy)) - cells, int(floor(cy)) + cells + 1):
		for x in range(int(floor(cx)) - cells, int(floor(cx)) + cells + 1):
			var dx := float(x) + 0.5 - cx
			var dy := float(y) + 0.5 - cy
			var d2 := dx * dx + dy * dy
			if d2 > ro2 or d2 < ri2:
				continue
			if alpha >= 1.0 or alpha > _bayer(x, y):
				_px(x, y, color)


## Strokes bolt paths (art px) as one-art-pixel polylines.
func _stroke(paths: Array, thick_color: Color, thin_color: Color) -> void:
	if paths.is_empty():
		return
	for p in paths:
		var pts: Array = p.get("pts", [])
		if pts.size() < 2:
			continue
		var poly := PackedVector2Array()
		for v in pts:
			poly.append(Vector2(round(v.x) * pixel_size, round(v.y) * pixel_size))
		var col: Color = thick_color if float(p.get("w", 1.0)) > 0.3 else thin_color
		draw_polyline(poly, col, pixel_size, false)


## Jagged bolt: recursive midpoint displacement plus forks, a direct port of
## `bolt()` in energy.ts. Coordinates are art pixels.
func _bolt(x0: float, y0: float, x1: float, y1: float, jag: float, forks: float, w: float, depth: int) -> Array:
	var out: Array = []
	var l := Vector2(x1 - x0, y1 - y0).length()
	if l < 1.0:
		return out
	var pts: Array = [Vector2(x0, y0), Vector2(x1, y1)]
	var off := l * jag
	while pts.size() < 2 + int(l / 3.0):
		var nxt: Array = [pts[0]]
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var seg := b - a
			var sl := seg.length()
			if sl <= 0.001:
				nxt.append(b)
				continue
			var normal := Vector2(-seg.y, seg.x) / sl
			nxt.append((a + b) * 0.5 + normal * randf_range(-off, off))
			nxt.append(b)
		pts = nxt
		off *= 0.52
	out.append({"pts": pts, "w": w})
	if depth >= 2:
		return out
	for i in range(2, maxi(pts.size() - 3, 2)):
		if randf() >= forks / float(depth + 1) / maxf(4.0, float(pts.size()) / 6.0):
			continue
		var fa: Vector2 = pts[i]
		var fb: Vector2 = pts[mini(i + 3, pts.size() - 1)]
		var side := 1.0 if randf() < 0.5 else -1.0
		var ang := (fb - fa).angle() + side * randf_range(0.35, 0.9)
		var ll := (l - float(i) / float(pts.size()) * l) * randf_range(0.25, 0.55)
		out.append_array(
			_bolt(fa.x, fa.y, fa.x + cos(ang) * ll, fa.y + sin(ang) * ll, jag * 1.1, forks, w * 0.55, depth + 1)
		)
	return out


# ---------------------------------------------------------------------------
# Construction
# ---------------------------------------------------------------------------

## Distance from the node origin to the bottom edge of the damage box.
func _measure_base() -> float:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is RectangleShape2D:
		return shape_node.position.y + (shape_node.shape as RectangleShape2D).size.y * 0.5
	return 0.0


## Ground warning ellipse: the dodge window, in the pack's magenta.
func _build_rune() -> void:
	_rune_fill = Polygon2D.new()
	_rune_fill.polygon = _ellipse(column_width * 0.5, 7.0)
	_rune_fill.color = Color(C4.r, C4.g, C4.b, 0.45)
	_rune_fill.position = Vector2(0.0, _base_y)
	add_child(_rune_fill)

	_rune_ring = Line2D.new()
	_rune_ring.points = _ellipse(column_width * 0.55, 8.0)
	_rune_ring.closed = true
	_rune_ring.width = 2.0
	_rune_ring.default_color = Color(C3.r, C3.g, C3.b, 0.9)
	_rune_ring.position = Vector2(0.0, _base_y)
	add_child(_rune_ring)


## Star burst thrown up where the bolt meets the floor.
func _build_sparks() -> void:
	_sparks = CPUParticles2D.new()
	_sparks.texture = _dot_texture()
	_sparks.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sparks.one_shot = true
	_sparks.emitting = false
	_sparks.amount = 16
	_sparks.lifetime = 0.45
	_sparks.direction = Vector2.UP
	_sparks.spread = 85.0
	_sparks.gravity = Vector2(0.0, 240.0)
	_sparks.initial_velocity_min = 60.0
	_sparks.initial_velocity_max = 180.0
	_sparks.scale_amount_min = 0.8
	_sparks.scale_amount_max = 1.6
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ramp.colors = PackedColorArray([C0, C2, C4])
	_sparks.color_ramp = ramp
	add_child(_sparks)


## Same white pixel `fx` keeps for itself: a 2×2 square, nearest-filtered.
func _dot_texture() -> ImageTexture:
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


func _ellipse(radius_x: float, radius_y: float, points: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points:
		var angle := TAU * float(i) / float(points)
		out.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return out
