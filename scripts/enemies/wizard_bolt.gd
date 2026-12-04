class_name wizard_bolt
extends archer_projectile
## The boss wizard's fan bolt, drawn with Sprite Fusion's **Energy** recipe
## `bolt` (`assets/vfx/spritefusion/energy.ts`, `projectile()`): four rotating
## spikes around a four-disc core, dragging a tapering glow, and a 0.35 s
## flash where it lands instead of vanishing on the spot.
##
## The recipe draws on a pixel grid where 1 art px = `PX` world px, the same
## grid the rest of the game uses. Its head is drawn at 4.2/3.3/2.3/1.3 art px
## on its own scale; ours is fitted to the 5-world-px hitbox, so every length
## goes through `FIT` and the bolt stays the size of the sprite it replaced.

## Pink ramp from `RAMPS.pink` in energy.ts, light → dark.
const C0 := Color("#ffffff")
const C1 := Color("#ffd8f5")
const C2 := Color("#ff9ee4")
const C3 := Color("#ff5fd0")
const C4 := Color("#d43cc4")

## World px per art pixel.
const PX := 2.0
## Scales the recipe's own sizes down onto our hitbox.
const FIT := 0.6
## Head discs, art px, outermost first — the recipe's 4.2/3.3/2.3/1.3 × FIT.
const HEAD := [2.5, 2.0, 1.4, 0.8]
const HEAD_COLORS: Array = [C4, C2, C1, C0]
## Trail samples kept behind the head and the longest the trail may get.
const TRAIL_POINTS := 7
const TRAIL_LENGTH := 34.0
## Seconds the impact flash stays on screen (the recipe's 0.35).
const HIT_FLASH := 0.35

## Newest sample first: `_trail[0]` is the head.
var _trail: Array[Vector2] = []
## Seconds left of the impact flash; negative while the bolt is still flying.
var _hit_left: float = -1.0
var _age: float = 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	if _hit_left >= 0.0:
		_hit_left -= delta
		queue_redraw()
		if _hit_left <= 0.0:
			queue_free()
		return
	super(delta)
	if _spent:
		return
	_push_trail()
	queue_redraw()


## The arrow just disappears on impact; this one stops, goes transparent to
## the world and burns the recipe's flash instead.
func _impact() -> void:
	_spent = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	_hit_left = HIT_FLASH
	queue_redraw()


## Drops a sample of where the bolt has been and trims it back to
## `TRAIL_LENGTH`, so the trail reads the same whatever the speed is.
func _push_trail() -> void:
	_trail.push_front(to_local(global_position))
	while _trail.size() > TRAIL_POINTS:
		_trail.pop_back()
	var total := 0.0
	for i in range(1, _trail.size()):
		total += (_trail[i] - _trail[i - 1]).length()
	while _trail.size() > 2 and total > TRAIL_LENGTH:
		total -= (_trail[_trail.size() - 1] - _trail[_trail.size() - 2]).length()
		_trail.pop_back()


func _draw() -> void:
	if _hit_left >= 0.0:
		_draw_impact()
		return
	if _trail.is_empty():
		return
	_draw_trail()
	_draw_head()


## Tapering glow: thickest and palest at the head, a bare magenta thread at
## the tail (recipe: `w = 0.6 + 2.6 * (u - 0.1 + d * 0.1)`).
func _draw_trail() -> void:
	var n := _trail.size()
	if n < 2:
		return
	for i in range(n - 1):
		var u := 1.0 - float(i) / float(maxi(n - 1, 1))
		var a: Vector2 = _trail[i]
		var b: Vector2 = _trail[i + 1]
		var w := (0.36 + 1.56 * (u - 0.05)) * FIT * PX
		if w > 0.96 * FIT * PX:
			draw_line(a, b, C3, w)
		draw_line(a, b, C1 if u > 0.6 else C2, maxf(w * 0.55, PX * 0.5))


## Four spikes orbiting a four-disc core, spinning as fast as the recipe's.
func _draw_head() -> void:
	var head: Vector2 = _trail[0]
	var dir_spin := _age * 22.0
	for i in 4:
		var a := dir_spin + TAU * float(i) / 4.0
		var arm := (3.0 + 0.9 * sin(_age * 50.0 + float(i))) * FIT * PX
		var dir := Vector2(cos(a), sin(a))
		draw_line(head + dir * 1.8 * FIT * PX, head + dir * arm, C1, PX)
	for i in HEAD.size():
		_disc(head, HEAD[i], HEAD_COLORS[i])


## Impact: white pop, a cross and an expanding ring — the recipe's 0.35 s
## tail, eased with `outCubic` so it leaves fast and settles slow.
func _draw_impact() -> void:
	var q := clampf(1.0 - _hit_left / HIT_FLASH, 0.0, 1.0)
	var c := Vector2.ZERO
	if q < 0.15:
		var r := 9.0 * (1.0 - q * 3.0) * FIT
		_disc(c, r + 1.5 * FIT, C3)
		_disc(c, r, C0)
	if q < 0.4:
		var arm := (18.0 * (1.0 - q / 0.4) + 3.0) * FIT * PX
		for i in 4:
			var dir := Vector2(cos(TAU * float(i) / 4.0), sin(TAU * float(i) / 4.0))
			draw_line(c, c + dir * arm, C0 if i % 2 == 0 else C1, PX)
	var ring_r := (3.0 + 22.0 * (1.0 - pow(1.0 - q, 3.0))) * FIT * PX
	var fade := maxf(1.2 - q, 0.0)
	draw_arc(
		c, ring_r, 0.0, TAU, 32,
		Color(C0 if q < 0.3 else C2, fade),
		maxf(3.0 * (1.0 - q), 1.0) * PX
	)


## Filled disc snapped to the art-pixel grid; `radius` is in art px.
func _disc(center: Vector2, radius: float, color: Color) -> void:
	if radius <= 0.0:
		return
	var cx := center.x / PX
	var cy := center.y / PX
	var r2 := radius * radius
	var cells := int(ceil(radius))
	for y in range(int(floor(cy)) - cells, int(floor(cy)) + cells + 1):
		for x in range(int(floor(cx)) - cells, int(floor(cx)) + cells + 1):
			var dx := float(x) + 0.5 - cx
			var dy := float(y) + 0.5 - cy
			if dx * dx + dy * dy <= r2:
				draw_rect(Rect2(float(x) * PX, float(y) * PX, PX, PX), color)
