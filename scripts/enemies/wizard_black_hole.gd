class_name WizardBlackHole
extends Area2D
## The boss wizard's third cast: a black hole built from Sprite Fusion's
## **Black Hole** recipe (`assets/vfx/spritefusion/black-hole.ts`), recoloured
## onto the wizard's own pink ramp so it reads as one of his projectiles
## instead of the pack's orange.
##
## The recipe draws on a grid where 1 art px = `PX` world px, exactly like the
## rest of the game: a black core with a bright event horizon, an accretion
## disk squashed to `DISK_SQUASH` and tilted, and an implosion burst. Ours is
## simplified where the recipe spends pixels on things nobody sees at this size
## (the Doppler shift and the jets), and keeps the parts that sell it: the
## squashed disk crossing in front of the core, the texture streaks and the
## Bayer-dithered ramp.
##
## It drifts towards the player, drags them in with `Player.pull_x` /
## `Player.pull_y` and discharges `CORE_DAMAGE` once if they stay inside the
## core. `finished` fires on the implosion, which is what brings the wizard
## back on screen.

## Pink ramp from `RAMPS.pink` in energy.ts, dark → light. The recipe's own
## ramp is nine oranges; these are the pack's eight purples, so the dark end
## stays purple and the whole effect sits with the wizard.
const RAMP: Array[Color] = [
	Color("#250d42"), Color("#4b1a7a"), Color("#8a2bb0"), Color("#d43cc4"),
	Color("#ff5fd0"), Color("#ff9ee4"), Color("#ffd8f5"), Color("#ffffff"),
]
## Inside of the hole: a purple-black, never pure black, so it still reads on
## the dark arena floor (recipe `VOID`).
const HOLE_DARK := Color("#0a0514")
## Glow under the disk (recipe `HOLE_LIGHT`, re-pinked).
const GLOW := Color("#ff9ee4")
## Implosion burst, bright → dim (recipe `JET_CORE` / `BLUE_WHITE` / `VIOLET`,
## with the cyan pushed onto the pink ramp).
const BURST: Array[Color] = [Color("#fff6fd"), Color("#ffd8f5"), Color("#b37bff")]
## 4×4 Bayer matrix, same as the recipe, for the ramp's dithering.
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## World px per art pixel.
const PX := 2.0
## Radius of the black core in world px. It is also the `CORE_DAMAGE` zone, so
## it is sized to swallow the player's 28 px body and no more.
const CORE_RADIUS := 20.0
## Disk bounds in multiples of the core radius (recipe `rin` / `rout`).
const DISK_IN := 1.4
const DISK_OUT := 3.5
## How flat the disk is squashed (recipe `q`).
const DISK_SQUASH := 0.2
## Disk tilt in radians; it wobbles on top of this while alive.
const TILT := -0.26
## How far the hole reaches for the player, world px.
const PULL_RADIUS := 150.0
## Speed the pull asks for at the very centre, px/s. Divided by the player's
## own move speed to become `pull_x`, and capped below 1 so holding the
## opposite key still walks you out.
const PULL_SPEED := 130.0
## Vertical pull in px/s² (recipe gravity for the player).
const PULL_ACCEL := 2200.0
## Damage if the player stays in the centre. One discharge per hole.
const CORE_DAMAGE := 80
## Drift speed towards the player, px/s — slower than the player's run, so the
## hole can be kited while the wizard is off screen.
const HOLE_SPEED := 90.0
## Seconds the direction takes to swing around (1/s).
const HOMING_RATE := 3.0
## Total lifetime, split into the recipe's `FORM` and `COLLAPSE`.
const LIFE := 3.8
const FORM := 0.4
const COLLAPSE := 0.42

## Fires on the implosion: the wizard's cue to come back.
signal finished

## Seconds alive.
var _age: float = 0.0
## Set once the core has hit, so one hole only ever lands `CORE_DAMAGE` once.
var _discharged: bool = false
## Unit vector the hole is drifting along.
var _dir: Vector2 = Vector2.RIGHT
## The player last pulled, so the pull can be taken back on the way out even
## when the tree is already going down.
var _pulled: CharacterBody2D = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	if _baked == null:
		_bake_art()


func _exit_tree() -> void:
	# Never leave the player stuck mid-pull if the hole is freed early.
	_release_pull()


func _physics_process(delta: float) -> void:
	_age += delta
	_homing(delta)
	global_position += _dir * HOLE_SPEED * delta
	_pull_player()
	_check_core()
	queue_redraw()
	if _age >= LIFE:
		finished.emit()
		queue_free()


# ------------------------------------------------------------------------------
# Behaviour
# ------------------------------------------------------------------------------

## Turns towards the player without snapping, so it reads as a seeker and not
## as a laser.
func _homing(delta: float) -> void:
	var player := _player()
	if player == null:
		return
	var want := player.global_position - global_position
	if want.length_squared() < 1.0:
		return
	_dir = _dir.lerp(want.normalized(), clampf(HOMING_RATE * delta, 0.0, 1.0)).normalized()


## Drags the player in. The horizontal half goes through `Player.pull_x`, which
## is folded into the movement direction, so the keys fight it instead of the
## hole teleporting the body; the vertical half is integrated like gravity.
func _pull_player() -> void:
	var player := _player()
	if player == null:
		return
	var offset := global_position - player.global_position
	var distance := offset.length()
	if distance >= PULL_RADIUS or distance <= 0.5:
		# Out of reach: hand the movement back, or the last frame's pull would
		# keep dragging the player long after the hole stopped caring.
		_release_pull()
		return
	var closeness := 1.0 - distance / PULL_RADIUS
	var wanted := offset / distance * PULL_SPEED * closeness
	var move_speed := maxf(player.effective_move_speed(), 1.0)
	player.pull_x = clampf(wanted.x / move_speed, -0.7, 0.7)
	player.pull_y = (offset.y / distance) * PULL_ACCEL * closeness
	_pulled = player


## The one hit: 80 damage for standing in the middle, spent afterwards so the
## hole does not machine-gun through the player's invulnerability frames.
func _check_core() -> void:
	if _discharged:
		return
	var player := _player()
	if player == null:
		return
	if global_position.distance_to(player.global_position) > CORE_RADIUS:
		return
	_discharged = true
	# `attacker` stays null on purpose: the black hole is not an enemy, and
	# the passives that read it expect one.
	player.take_damage_from(CORE_DAMAGE, global_position, 0.0, 0.0, 0.0)


## Hands the movement back to the player. The target is remembered instead of
## looked up, so it also works from `_exit_tree`, when the tree may already be
## tearing down.
func _release_pull() -> void:
	if _pulled != null and is_instance_valid(_pulled):
		_pulled.pull_x = 0.0
		_pulled.pull_y = 0.0
	_pulled = null


func _player() -> CharacterBody2D:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("player") as CharacterBody2D


# ------------------------------------------------------------------------------
# Drawing
# ------------------------------------------------------------------------------

## The recipe baked once, in art px at full radius, and shared by every hole
## for the whole session. The per-pixel pass is far too expensive to run at
## frame rate, but it only depends on constants, so it never changes.
static var _baked: ImageTexture = null
## Half-size of `_baked` in art px; the pattern's origin is its centre.
static var _baked_ext: int = 0


## Renders the recipe into `_baked`. One-off: the first hole of the session
## pays for it, every hole after that just transforms it.
func _bake_art() -> void:
	var rs := CORE_RADIUS / PX
	var ext := int(ceil(rs * DISK_OUT * 1.05)) + 2
	var side := ext * 2 + 1
	var img := Image.create(side, side, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_paint_hole(img, ext, rs)
	_baked_ext = ext
	# Last, so a failed bake leaves the hole blank instead of half-painted.
	_baked = ImageTexture.create_from_image(img)


## Radius of the black core: eased in over `FORM`, held, then imploded over
## `COLLAPSE` so the burst has something to replace.
func _radius() -> float:
	if _age < FORM:
		return CORE_RADIUS * _smooth(0.0, FORM, _age)
	if _age < LIFE - COLLAPSE:
		return CORE_RADIUS
	var k := clampf((_age - (LIFE - COLLAPSE)) / COLLAPSE, 0.0, 1.0)
	return CORE_RADIUS * maxf(0.0, 1.0 - k * k)


## Seconds into the implosion, or a negative value while it is not collapsing.
func _collapse_k() -> float:
	if _age < LIFE - COLLAPSE:
		return -1.0
	return clampf((_age - (LIFE - COLLAPSE)) / COLLAPSE, 0.0, 1.0)


func _draw() -> void:
	var rw := _radius()
	var k := _collapse_k()
	var bright := _smooth(0.0, FORM, _age) * (1.0 + 2.2 * maxf(k, 0.0))
	_draw_glow(rw, bright)
	# The burst outlives the core: it has to keep drawing while the core is
	# already too small to show, or the explosion would pop out early.
	if k >= 0.0:
		_draw_burst(k)
	if rw < 0.6:
		return
	_draw_hole(rw, bright)


## The baked recipe, drawn as a single transformed texture. The original ran
## the whole per-pixel pass every frame — about 6 k cells of `sin`/`pow`/
## `atan2` plus one `draw_rect` each — and that is what made the hole eat the
## frame budget. Everything cheap enough to keep live stays live: the form and
## collapse scale, the wobble, the collapse shake, the horizon flicker and the
## brightness.
func _draw_hole(rw: float, bright: float) -> void:
	if _baked == null:
		return
	var t := _age
	var wobble := sin(t * 1.7) * 0.04
	var shake := (0.9 + 0.8 * maxf(_collapse_k(), 0.0)) * 0.35
	var ax := sin(t * 71.0) * shake
	var ay := cos(t * 63.0) * shake
	var flicker := 1.0 + sin(t * 23.0) * 0.04 + sin(t * 57.0) * 0.03
	var lit := bright * flicker
	# Fading in through alpha below one; above one the collapse pushes it
	# white-hot, and the framebuffer clamps the ramp the way `_tone` used to.
	var tint := Color(1.0, 1.0, 1.0, clampf(lit, 0.0, 1.0))
	if lit > 1.0:
		tint = Color(lit, lit, lit, 1.0)
	# The bake is in art px at full radius, so this scale carries both the
	# world size of an art px and how far the live radius is from full.
	var zoom := (rw / CORE_RADIUS) * PX
	# The pattern's origin is the bake's centre, so the scaling and the wobble
	# both happen around the hole itself.
	draw_set_transform(Vector2(ax * PX, ay * PX), wobble, Vector2(zoom, zoom))
	draw_texture(_baked, Vector2(-float(_baked_ext), -float(_baked_ext)), tint)


## The whole recipe in one pass over the art-pixel grid: the disk behind the
## hole, the hole itself, and the near half of the disk crossing in front of
## it. That crossing is what makes it read as a hole and not as a ring. Runs
## once into `_baked`, so the swirl is frozen at the start of the lifetime —
## the wobble, the flicker and the scale are re-applied per frame instead, by
## `_draw_hole`, because those are cheap and this is not.
func _paint_hole(img: Image, ext: int, rs: float) -> void:
	var t := 0.0
	var tilt := TILT
	var ct := cos(tilt)
	var st := sin(tilt)
	var ax := 0.0
	var ay := 0.0
	var flicker := 1.0
	var bright := 1.0

	for py in range(-ext, ext + 1):
		for px in range(-ext, ext + 1):
			var dx := (float(px) + 0.5 - ax) / rs
			var dy := (float(py) + 0.5 - ay) / rs
			var u := dx * ct + dy * st
			var v := -dx * st + dy * ct
			var r := sqrt(u * u + v * v)
			if r > DISK_OUT * 1.05:
				continue

			var intensity := 0.0
			var lit := false
			var shadow := r < 1.0

			if r >= 1.0:
				# Far side of the disk: broad and bright.
				var s := maxf(0.0, -v / r)
				var hh := 0.1 + 0.62 * pow(s, 1.3)
				var e := (r - 1.0) / hh
				if v < 0.25 and e < 1.0:
					intensity = maxf(
						intensity,
						pow(1.0 - e, 1.6)
							* (0.72 + 0.28 * _tex(DISK_IN + e * 1.5, atan2(v, u), t))
							* 0.9
					)
					lit = true
				# Near side: thin and half as bright.
				var s2 := maxf(0.0, v / r)
				var h2 := 0.04 + 0.2 * pow(s2, 1.3)
				var e2 := (r - 1.0) / h2
				if v > -0.25 and e2 < 1.0:
					intensity = maxf(intensity, pow(1.0 - e2, 1.4) * 0.5)
					lit = true
				# The event horizon itself.
				if r < 1.075:
					intensity = maxf(intensity, 1.05 * flicker * 0.9)
					lit = true

			# The flat accretion disk, squashed by DISK_SQUASH.
			var rho := sqrt(u * u + (v / DISK_SQUASH) * (v / DISK_SQUASH))
			if rho >= DISK_IN and rho <= DISK_OUT and (v >= 0.0 or r >= 1.0):
				var kk := (rho - DISK_IN) / (DISK_OUT - DISK_IN)
				var disk := (
					1.25 * pow(1.0 - kk, 1.1)
					* (0.7 + 0.3 * _smooth(0.0, 0.05, kk))
					* (1.0 - _smooth(0.72, 1.0, kk))
					* _tex(rho, atan2(v / DISK_SQUASH, u), t)
				)
				if v >= 0.0:
					if disk > 0.08:
						intensity = disk
						shadow = false
						lit = true
				elif disk > intensity:
					intensity = disk
					lit = true

			var color := Color(0, 0, 0, 0)
			if not (shadow or not lit):
				color = _tone(intensity * bright, px, py)
			if color.a <= 0.0:
				if r < 1.0:
					img.set_pixel(px + ext, py + ext, HOLE_DARK)
				continue
			img.set_pixel(px + ext, py + ext, color)


## Expanding dithered shell plus eight spikes on the disk's axis: the recipe's
## `drawBurst`, re-pinked.
func _draw_burst(k: float) -> void:
	var e := 1.0 - pow(1.0 - k, 3.0)
	var fade := 1.0 - k
	# Measured from the full core, not from the shrinking one: the shell has
	# to grow while the core implodes, not shrink along with it.
	var rc := (CORE_RADIUS / PX) * (0.5 + 1.3 * e)
	if rc <= 0.0:
		return
	var cells := int(ceil(rc))
	for py in range(-cells, cells + 1):
		for px in range(-cells, cells + 1):
			var d := sqrt(float(px * px + py * py)) / rc
			if d > 1.0:
				continue
			var a := fade * (1.0 - d * d)
			if a < _bayer(px, py):
				continue
			_px(px, py, BURST[0] if a > 0.55 else (BURST[1] if a > 0.3 else BURST[2]))

	var tilt := TILT
	var ct := cos(tilt)
	var st := sin(tilt)
	# Typed on purpose: an untyped literal would hand `dir` to the loop as a
	# Variant and `length := ...` could not infer its type.
	var spikes: Array[Vector2] = [
		Vector2(ct, st), Vector2(-ct, -st), Vector2(-st, ct), Vector2(st, -ct),
		Vector2(ct - st, st + ct) * 0.7, Vector2(-ct + st, -st - ct) * 0.7,
		Vector2(ct + st, st - ct) * 0.7, Vector2(-ct - st, -st + ct) * 0.7,
	]
	for dir in spikes:
		var length := rc * 0.6 + rc * (2.0 + 6.0 * fade) * dir.length() * 0.5
		var steps := maxi(int(ceil(length)), 1)
		for i in range(steps):
			var f := float(i) / float(steps)
			if f > fade * 1.2 or (f > 0.6 and _bayer(i, i) < f - 0.4):
				continue
			var at := dir.normalized() * (rc * 0.6 + f * (length - rc * 0.6))
			_px(int(round(at.x)), int(round(at.y)), BURST[0] if f < 0.35 else BURST[1])


## Soft bloom drawn *behind* everything, so it never greys out the core.
func _draw_glow(rw: float, bright: float) -> void:
	var alpha := 0.09 * bright
	if alpha <= 0.001:
		return
	for i in 3:
		var radius := rw * (4.6 - float(i) * 1.3)
		draw_circle(Vector2.ZERO, radius, Color(GLOW, alpha * (0.5 + 0.25 * float(i))))


## Recipe `tex()`: the streaks, lanes and knots that make the disk swirl.
func _tex(rho: float, theta: float, t: float) -> float:
	var a := theta + 5.0 * pow(maxf(rho, 0.001), -1.5) * t
	var streak := 0.66 + 0.2 * sin(a * 6.0 + rho * 9.5) + 0.14 * sin(a * 13.0 - rho * 21.0 + 1.7)
	var lane := 0.78 + 0.22 * cos(rho * 12.5 + sin(a * 2.0) * 0.6)
	var knot := maxf(
		0.0,
		sin(a * 3.0 + rho * 7.0 + sin(t * 1.3) * 2.0) * sin(a * 5.0 - rho * 11.0 + t * 0.9)
	)
	return streak * lane + knot * knot * knot * 0.55


## Recipe `tone()`: intensity onto the ramp, dithered so the edges dissolve
## into the background instead of banding. Transparent below the threshold.
func _tone(intensity: float, px: int, py: int) -> Color:
	var dither := _bayer(px, py)
	if intensity < 0.08 and dither > intensity / 0.08:
		return Color(0, 0, 0, 0)
	var n := RAMP.size() - 1
	var f := clampf(intensity / 1.12 * float(n), 0.0, float(n))
	var idx := int(floor(f))
	if f - float(idx) > dither:
		idx = mini(idx + 1, n)
	return RAMP[idx]


func _bayer(x: int, y: int) -> float:
	return float(BAYER[posmod(x, 4) + posmod(y, 4) * 4]) / 16.0


## Smooth ramp between two values, same shape as the recipe's `smooth()`.
func _smooth(from: float, to: float, value: float) -> float:
	if is_equal_approx(from, to):
		return 0.0
	var t := clampf((value - from) / (to - from), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## One art pixel, snapped to the game's grid.
func _px(px: int, py: int, color: Color) -> void:
	draw_rect(Rect2(float(px) * PX, float(py) * PX, PX, PX), color)
