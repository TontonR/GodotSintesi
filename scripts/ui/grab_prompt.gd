class_name GrabPrompt
extends CanvasLayer
## Key prompt of an enemy grab (quick-time event). It only reads keys and
## reports; `EnemyGrab` decides what they mean. Kinds:
## - MASH: hit SPACE until the bar is full; it drains by itself.
## - ALTERNATE: the same bar, but only A and D in turns fill it.
## - TIMING: SPACE while the marker crosses the green zone, three times.
## - SEQUENCE: the shown keys in order.
## - REACT: one key at a time, each with its own short window; two misses fail.
## - PULL: hold the shown key (away from the enemy) to fill the bar.
## In TIMING and SEQUENCE a mistake costs time.

enum Kind { MASH, ALTERNATE, TIMING, SEQUENCE, REACT, PULL }

## Every key that counted, right or wrong.
signal pressed(key: Key, correct: bool)
## Once: true if the player escaped in time. The node frees itself.
signal finished(escaped: bool)

const THEME := preload("res://resources/ui/game_theme.tres")
const SECONDS := {
	Kind.MASH: 3.5, Kind.ALTERNATE: 3.8, Kind.TIMING: 5.0, Kind.SEQUENCE: 3.8,
	Kind.REACT: 6.0, Kind.PULL: 3.6,
}
const TITLES := {
	Kind.MASH: "grab.mash", Kind.ALTERNATE: "grab.alternate",
	Kind.TIMING: "grab.timing", Kind.SEQUENCE: "grab.sequence",
	Kind.REACT: "grab.react", Kind.PULL: "grab.pull",
}
const BAR_START := 0.15
const BAR_GAIN := {Kind.MASH: 0.1, Kind.ALTERNATE: 0.11}
const BAR_DRAIN := 0.2
const MISTAKE_SECONDS := 0.4
const SEQUENCE_LENGTH := 4
const SEQUENCE_KEYS: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]
const TIMING_HITS := 3
## REACT: keys to hit, seconds for each one and misses that end the hold.
const REACT_HITS := 4
const REACT_WINDOW := 0.9
const REACT_MISSES := 2
## PULL: bar per second while the key is held.
const PULL_GAIN := 0.42
## Bar lengths per second of the marker, and width of the green zone.
const MARKER_SPEED := 0.95
const ZONE_WIDTH := 0.24

## God of War look: round dark buttons with a gold rim, gold progress rings,
## no panel, a red vignette and the cinema bars (`CinematicBars`).
const COLOR_DISC := Color(0.07, 0.05, 0.08)
const COLOR_KEY := Color(0.96, 0.93, 0.86)
const COLOR_INK := Color(0.1, 0.07, 0.08)
const COLOR_GOOD := Color(1.0, 0.84, 0.4)
const COLOR_BAD := Color(0.92, 0.14, 0.1)
const COLOR_ACCENT := Color(0.85, 0.62, 0.24)
const COLOR_SHADOW := Color(0, 0, 0, 0.55)
## Red vignette: bands drawn inwards from the screen edge.
const VIGNETTE_BANDS := 12
const VIGNETTE_BAND := 7.0
## Size of the whole prompt (buttons, title, bars) around its centre.
const UI_SCALE := 1.5

var kind := Kind.MASH
## Keys of a SEQUENCE; set before `setup()` to make it longer (bosses).
var length := SEQUENCE_LENGTH
## Seconds of the whole prompt; 0 = the default of the kind.
var total_seconds := 0.0
## PULL: the key to hold; set before `setup()`.
var pull_key := KEY_D
## REACT: seconds left for the current key, and misses so far.
var window_left := 0.0
var misses := 0
var progress := BAR_START
var seconds_left := 0.0
## Keys of a sequence, or the two of ALTERNATE.
var sequence: Array[Key] = []
## Right answers so far (SEQUENCE and TIMING).
var index := 0
## TIMING: marker and left edge of the green zone, 0-1 along the bar.
var marker := 0.0
var zone := 0.5

var _marker_time := 0.0
var _last_key := KEY_NONE
var _player: Node2D
var _canvas: Control
var _pulse := 0.0
var _bad_flash := 0.0
var _done := false
var _pull_held := false
## Seconds since the prompt opened (animations) and the rings of the presses.
var _time := 0.0
var _bursts: Array[Dictionary] = []


func setup(player: Node2D, prompt_kind: Kind) -> void:
	_player = player
	kind = prompt_kind
	layer = 10
	if total_seconds <= 0.0:
		total_seconds = SECONDS[kind]
	seconds_left = total_seconds
	match kind:
		Kind.ALTERNATE:
			sequence = [KEY_A, KEY_D]
		Kind.TIMING:
			_move_zone()
		Kind.SEQUENCE:
			for _i in length:
				# Never the same key twice in a row: a double press is hard to read.
				var options := SEQUENCE_KEYS.duplicate()
				if not sequence.is_empty():
					options.erase(sequence.back())
				sequence.append(options.pick_random())
		Kind.REACT:
			_next_react_key()
		Kind.PULL:
			sequence = [pull_key]


## Key that counts right now in ALTERNATE: the one not pressed last.
func next_alternate() -> Key:
	return KEY_D if _last_key == KEY_A else KEY_A


func marker_in_zone() -> bool:
	return marker >= zone and marker <= zone + ZONE_WIDTH


func _ready() -> void:
	_canvas = Control.new()
	_canvas.theme = THEME
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_prompt)
	add_child(_canvas)
	CinematicBars.get_instance(get_tree()).hold(self, true)


func _exit_tree() -> void:
	if is_inside_tree():
		CinematicBars.get_instance(get_tree()).hold(self, false)


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if _done or key == null:
		return
	var code := key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
	if kind == Kind.PULL and code == pull_key:
		_pull_held = key.pressed
	if not key.pressed:
		return
	if code == KEY_ESCAPE:
		return
	# Held by an enemy there is no inventory and no consumables: only the pause
	# menu still gets its key.
	get_viewport().set_input_as_handled()
	if key.echo:
		return
	match kind:
		Kind.MASH:
			if code == KEY_SPACE:
				_fill(code)
		Kind.ALTERNATE:
			# The first key is free: either side works.
			if code in sequence and code != _last_key:
				_last_key = code
				_fill(code)
		Kind.TIMING:
			if code == KEY_SPACE:
				var hit := marker_in_zone()
				_answer(code, hit, TIMING_HITS)
				if hit:
					_move_zone()
		Kind.SEQUENCE:
			if code in SEQUENCE_KEYS:
				_answer(code, code == sequence[index], sequence.size())
		Kind.REACT:
			if code in SEQUENCE_KEYS:
				if code == sequence[0]:
					_answer(code, true, REACT_HITS)
					_next_react_key()
				else:
					_react_miss(code)
		Kind.PULL:
			if code == pull_key:
				_pulse = 1.0
				pressed.emit(code, true)


## A gold ring that grows out of the button for each good press.
func _burst(good: bool) -> void:
	_bursts.append({"t": 0.0, "good": good})


func _fill(key: Key) -> void:
	_burst(true)
	progress += BAR_GAIN[kind]
	_pulse = 1.0
	pressed.emit(key, true)
	if progress >= 1.0:
		_finish(true)


func _answer(key: Key, correct: bool, goal: int) -> void:
	_burst(correct)
	if correct:
		index += 1
		_pulse = 1.0
	else:
		seconds_left -= MISTAKE_SECONDS
		_bad_flash = 1.0
	pressed.emit(key, correct)
	if index >= goal:
		_finish(true)


## REACT: a new key (never the last one) with a fresh window.
func _next_react_key() -> void:
	var options := SEQUENCE_KEYS.duplicate()
	if not sequence.is_empty():
		options.erase(sequence[0])
	sequence = [options.pick_random()]
	window_left = REACT_WINDOW


## REACT: a wrong key or a window run out. `key` is KEY_NONE when late.
func _react_miss(key: Key) -> void:
	misses += 1
	_bad_flash = 1.0
	pressed.emit(key, false)
	if misses >= REACT_MISSES:
		_finish(false)
	else:
		_next_react_key()


## The next zone is always far from the last one, so it cannot be hit twice in
## the same pass.
func _move_zone() -> void:
	zone = randf_range(0.05, 0.22) if zone > 0.4 else randf_range(0.5, 1.0 - ZONE_WIDTH)


func _process(delta: float) -> void:
	if _done:
		return
	_time += delta
	for burst in _bursts:
		burst["t"] += delta
	_bursts = _bursts.filter(func(b: Dictionary) -> bool: return b["t"] < 0.35)
	_pulse = move_toward(_pulse, 0.0, delta * 7.0)
	_bad_flash = move_toward(_bad_flash, 0.0, delta * 4.0)
	progress = maxf(progress - BAR_DRAIN * delta, 0.0)
	if kind == Kind.PULL and _pull_held:
		progress += (PULL_GAIN + BAR_DRAIN) * delta
		if progress >= 1.0:
			_finish(true)
			return
	if kind == Kind.REACT:
		window_left -= delta
		if window_left <= 0.0:
			_react_miss(KEY_NONE)
			if _done:
				return
	_marker_time += delta
	marker = pingpong(_marker_time * MARKER_SPEED, 1.0)
	seconds_left -= delta
	if seconds_left <= 0.0:
		_finish(false)
	_canvas.queue_redraw()


func _finish(escaped: bool) -> void:
	if _done:
		return
	_done = true
	finished.emit(escaped)
	queue_free()


# ------------------------------------------------------------------------------
# Drawing
# ------------------------------------------------------------------------------

func _draw_prompt() -> void:
	if not is_instance_valid(_player):
		return
	var view := _canvas.get_viewport_rect().size
	_draw_vignette(view)
	var settings := GameSettings.get_instance()
	var head := _player.get_global_transform_with_canvas().origin + Vector2(0, -96)
	var c := head.clamp(Vector2(130, 80), view - Vector2(130, 80))
	# A mistake shakes everything for a moment.
	c = (c + Vector2(sin(_bad_flash * 30.0) * 4.0 * _bad_flash, 0)).round()
	# Everything below is drawn at UI_SCALE around `c` (c itself stays put).
	_canvas.draw_set_transform(c * (1.0 - UI_SCALE), 0.0, Vector2.ONE * UI_SCALE)
	_title(settings.tr_key(TITLES[kind]).to_upper(), c + Vector2(0, -36))
	match kind:
		Kind.MASH:
			var shake := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 1.5 * _pulse
			_capsule(c + shake, 34.0, settings.tr_key("grab.space").to_upper(), progress, _pulse)
		Kind.ALTERNATE:
			for i in 2:
				var lit := _last_key == KEY_NONE or sequence[i] == next_alternate()
				var at := c + Vector2(i * 46 - 23, 0)
				_button(at, 13.0 if lit else 10.0, OS.get_keycode_string(sequence[i]), "now" if lit else "dim", 0.0, _pulse if not lit else 0.0)
			_bar(Rect2(c + Vector2(-46, 20), Vector2(92, 3)), progress, COLOR_GOOD)
		Kind.TIMING:
			_draw_timing(Rect2(c + Vector2(-60, -6), Vector2(120, 12)))
			for i in TIMING_HITS:
				_diamond(c + Vector2((i - 1) * 14, 17), 4.0, COLOR_GOOD if i < index else Color(0.2, 0.15, 0.12))
		Kind.SEQUENCE:
			var step := 25.0
			for i in sequence.size():
				var x := (i - (sequence.size() - 1) * 0.5) * step
				var state := "next"
				if i < index:
					state = "done"
				elif i == index:
					state = "bad" if _bad_flash > 0.0 else "now"
				var radius := 10.5 if i == index else 8.0
				_button(c + Vector2(x, 0), radius, OS.get_keycode_string(sequence[i]), state, 0.0, _pulse if i == index - 1 else 0.0)
		Kind.REACT:
			var state := "bad" if _bad_flash > 0.0 else "now"
			var ratio := clampf(window_left / REACT_WINDOW, 0.0, 1.0)
			# The ring closes in on the button: press before it touches it.
			var ring := COLOR_KEY.lerp(COLOR_BAD, 1.0 - ratio)
			ring.a = 0.4 + 0.6 * (1.0 - ratio)
			_canvas.draw_arc(c, 18.0 + 22.0 * ratio, 0.0, TAU, 40, ring, 2.0, true)
			_button(c, 15.0, OS.get_keycode_string(sequence[0]), state, 0.0, _pulse)
			for i in REACT_HITS:
				_diamond(c + Vector2((i - 1.5) * 13, 26), 4.0, COLOR_GOOD if i < index else Color(0.2, 0.15, 0.12))
			for i in REACT_MISSES:
				_cross(c + Vector2(34 + i * 11, -16), 3.5, COLOR_BAD if i < misses else Color(0.25, 0.1, 0.1))
		Kind.PULL:
			var label := settings.tr_key("grab.hold").to_upper() + "  " + OS.get_keycode_string(pull_key)
			_capsule(c, 40.0, label, progress, 1.0 if _pull_held else 0.0)
			_chevrons(c, -1.0 if pull_key == KEY_A else 1.0)
	for burst in _bursts:
		var t: float = burst["t"] / 0.35
		var color := COLOR_GOOD if burst["good"] else COLOR_BAD
		color.a = 1.0 - t
		_canvas.draw_arc(c, 16.0 + 30.0 * t, 0.0, TAU, 40, color, 2.0 * (1.0 - t) + 0.5, true)
	var left := clampf(seconds_left / total_seconds, 0.0, 1.0)
	_bar(Rect2(c + Vector2(-50, 34), Vector2(100, 2)), left, COLOR_BAD if seconds_left < 1.0 else COLOR_ACCENT)
	_canvas.draw_set_transform(Vector2.ZERO)


## Red edges that beat faster and stronger as the time runs out.
func _draw_vignette(view: Vector2) -> void:
	var urgency := 1.0 - clampf(seconds_left / total_seconds, 0.0, 1.0)
	var beat := 0.5 + 0.5 * sin(_time * (5.0 + urgency * 9.0))
	var strength := 0.22 + 0.25 * urgency + 0.1 * beat + 0.3 * _bad_flash
	for i in VIGNETTE_BANDS:
		var inset := i * VIGNETTE_BAND
		var alpha := strength * pow(1.0 - float(i) / VIGNETTE_BANDS, 2.0)
		var color := Color(0.55, 0.02, 0.02, alpha)
		var size := view - Vector2(inset, inset) * 2.0
		_canvas.draw_rect(Rect2(Vector2(inset, inset), Vector2(size.x, VIGNETTE_BAND)), color)
		_canvas.draw_rect(Rect2(Vector2(inset, view.y - inset - VIGNETTE_BAND), Vector2(size.x, VIGNETTE_BAND)), color)
		_canvas.draw_rect(Rect2(Vector2(inset, inset + VIGNETTE_BAND), Vector2(VIGNETTE_BAND, size.y - VIGNETTE_BAND * 2.0)), color)
		_canvas.draw_rect(Rect2(Vector2(view.x - inset - VIGNETTE_BAND, inset + VIGNETTE_BAND), Vector2(VIGNETTE_BAND, size.y - VIGNETTE_BAND * 2.0)), color)


## Gold title in capitals between two thin lines with diamonds, as in God of War.
func _title(text: String, center: Vector2) -> void:
	var font := _canvas.get_theme_default_font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var box := Rect2(center - Vector2(width * 0.5 + 4, 6), Vector2(width + 8, 12))
	_text(text, Rect2(box.position + Vector2(1, 1), box.size), 11, COLOR_SHADOW)
	_text(text, box, 11, COLOR_GOOD)
	for side in [-1.0, 1.0]:
		var from := center + Vector2(side * (width * 0.5 + 6), 0)
		var to := from + Vector2(side * 22, 0)
		_canvas.draw_line(from, to, COLOR_ACCENT, 1.0)
		_diamond(to + Vector2(side * 3, 0), 2.5, COLOR_GOOD)


## Round button. `state`: now (lit, glowing), next (dim), done (gold), bad (red).
func _button(center: Vector2, radius: float, label: String, state: String, fill: float, pop: float) -> void:
	var r := radius * (1.0 + 0.25 * pop)
	var rim := COLOR_ACCENT
	var disc := COLOR_DISC
	var ink := COLOR_KEY
	match state:
		"now":
			rim = COLOR_GOOD
			var glow := COLOR_GOOD
			glow.a = 0.25 + 0.2 * sin(_time * 10.0)
			_canvas.draw_circle(center, r + 5.0, glow)
		"next":
			rim = COLOR_ACCENT.darkened(0.45)
			ink = COLOR_KEY.darkened(0.5)
		"done":
			disc = COLOR_GOOD
			rim = COLOR_KEY
			ink = COLOR_INK
		"bad":
			rim = COLOR_BAD
			disc = COLOR_BAD.darkened(0.6)
		"dim":
			rim = COLOR_ACCENT.darkened(0.5)
			ink = COLOR_KEY.darkened(0.55)
	_canvas.draw_circle(center + Vector2(0, 2), r + 2.0, COLOR_SHADOW)
	_canvas.draw_circle(center, r + 2.0, rim)
	_canvas.draw_circle(center, r, disc)
	_canvas.draw_arc(center, r - 2.5, 0.0, TAU, 32, Color(rim, 0.45), 1.0, true)
	if fill > 0.0:
		_canvas.draw_arc(center, r + 4.5, -PI * 0.5, -PI * 0.5 + TAU * clampf(fill, 0.0, 1.0), 40, COLOR_GOOD, 2.5, true)
	var size := 13 if r >= 12.0 else (11 if r >= 10.0 else 9)
	_text(label, Rect2(center - Vector2(r, r), Vector2(r, r) * 2.0), size, ink)


## Wide button (SPACE, HOLD A) that fills with gold from the left.
func _capsule(center: Vector2, half: float, label: String, fill: float, pop: float) -> void:
	var r := 11.0 * (1.0 + 0.15 * pop)
	var w := half * (1.0 + 0.08 * pop)
	var rim := COLOR_GOOD if pop > 0.0 else COLOR_ACCENT
	_pill(center + Vector2(0, 2), w + 2.0, r + 2.0, COLOR_SHADOW)
	_pill(center, w + 2.0, r + 2.0, rim)
	_pill(center, w, r, COLOR_DISC)
	var filled := clampf(fill, 0.0, 1.0)
	if filled > 0.0:
		var gold := COLOR_GOOD
		gold.a = 0.55
		var left := center.x - w - r + 2.0
		var full := (w + r) * 2.0 - 4.0
		_canvas.draw_rect(Rect2(Vector2(left, center.y - r + 3.0), Vector2(full * filled, (r - 3.0) * 2.0)), gold)
	_text(label, Rect2(center - Vector2(w + r, r), Vector2(w + r, r) * 2.0), 11, COLOR_KEY)


func _pill(center: Vector2, half: float, r: float, color: Color) -> void:
	_canvas.draw_rect(Rect2(center - Vector2(half, r), Vector2(half * 2.0, r * 2.0)), color)
	_canvas.draw_circle(center - Vector2(half, 0), r, color)
	_canvas.draw_circle(center + Vector2(half, 0), r, color)


## PULL: arrows that run towards the way to pull.
func _chevrons(center: Vector2, direction: float) -> void:
	for i in 3:
		var phase := fmod(_time * 2.2 + i / 3.0, 1.0)
		var x := center.x + direction * (60.0 + phase * 22.0)
		var color := COLOR_GOOD
		color.a = sin(phase * PI)
		var tip := Vector2(x + direction * 5.0, center.y)
		_canvas.draw_polyline(PackedVector2Array([tip + Vector2(-direction * 5.0, -6), tip, tip + Vector2(-direction * 5.0, 6)]), color, 2.0, true)


func _draw_timing(rect: Rect2) -> void:
	_canvas.draw_rect(Rect2(rect.position - Vector2(2, 2), rect.size + Vector2(4, 4)), COLOR_ACCENT)
	_canvas.draw_rect(rect, COLOR_DISC)
	var green := Rect2(rect.position + Vector2(rect.size.x * zone, 0), Vector2(rect.size.x * ZONE_WIDTH, rect.size.y))
	var zone_color := COLOR_GOOD if marker_in_zone() else COLOR_GOOD.darkened(0.45)
	_canvas.draw_rect(green, zone_color)
	_text(GameSettings.get_instance().tr_key("grab.space").to_upper(), Rect2(rect.position + Vector2(0, -16), Vector2(rect.size.x, 10)), 9, COLOR_KEY)
	var x := roundf(rect.position.x + rect.size.x * marker)
	var color := COLOR_BAD if _bad_flash > 0.0 else Color.WHITE
	_canvas.draw_rect(Rect2(x - 1, rect.position.y - 4, 3, rect.size.y + 8), color)
	_diamond(Vector2(x + 0.5, rect.position.y - 5), 3.0, color)


func _diamond(center: Vector2, r: float, color: Color) -> void:
	_canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(-r, 0)
	]), color)


func _cross(center: Vector2, r: float, color: Color) -> void:
	_canvas.draw_line(center + Vector2(-r, -r), center + Vector2(r, r), color, 2.0)
	_canvas.draw_line(center + Vector2(-r, r), center + Vector2(r, -r), color, 2.0)


func _bar(rect: Rect2, ratio: float, color: Color) -> void:
	_canvas.draw_rect(rect, Color(0, 0, 0, 0.6))
	_canvas.draw_rect(Rect2(rect.position, Vector2(roundf(rect.size.x * clampf(ratio, 0.0, 1.0)), rect.size.y)), color)


func _text(text: String, box: Rect2, font_size: int, color: Color) -> void:
	var font := _canvas.get_theme_default_font()
	var base := box.get_center().y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	_canvas.draw_string(
		font, Vector2(box.position.x, roundf(base)), text,
		HORIZONTAL_ALIGNMENT_CENTER, box.size.x, font_size, color
	)
