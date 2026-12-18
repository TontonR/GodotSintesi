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

const COLOR_PANEL := Color(0.07, 0.05, 0.1, 0.86)
const COLOR_KEY := Color(0.93, 0.9, 0.82)
const COLOR_KEY_SIDE := Color(0.55, 0.5, 0.5)
const COLOR_INK := Color(0.12, 0.09, 0.16)
const COLOR_GOOD := Color(0.42, 0.86, 0.36)
const COLOR_BAD := Color(0.95, 0.24, 0.2)
const COLOR_ACCENT := Color(1.0, 0.78, 0.3)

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


func _fill(key: Key) -> void:
	progress += BAR_GAIN[kind]
	_pulse = 1.0
	pressed.emit(key, true)
	if progress >= 1.0:
		_finish(true)


func _answer(key: Key, correct: bool, goal: int) -> void:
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
	var settings := GameSettings.get_instance()
	var size := Vector2(138, 58)
	var head := _player.get_global_transform_with_canvas().origin + Vector2(0, -84)
	var view := _canvas.get_viewport_rect().size
	var at := (head - Vector2(size.x * 0.5, size.y)).clamp(Vector2(6, 6), view - size - Vector2(6, 6))
	at = (at + Vector2(sin(_bad_flash * 24.0) * 3.0 * _bad_flash, 0)).round()

	_canvas.draw_rect(Rect2(at, size), COLOR_PANEL)
	_text(settings.tr_key(TITLES[kind]), Rect2(at + Vector2(0, 4), Vector2(size.x, 12)), 10, COLOR_ACCENT)
	var row := at + Vector2(size.x * 0.5, 30)
	var bar := Rect2(at + Vector2(8, 44), Vector2(size.x - 16, 5))
	match kind:
		Kind.MASH:
			_key(settings.tr_key("grab.space"), row, 70.0, COLOR_KEY, _pulse)
			_bar(bar, progress, COLOR_GOOD)
		Kind.ALTERNATE:
			for i in 2:
				var lit := _last_key == KEY_NONE or sequence[i] == next_alternate()
				_key(
					OS.get_keycode_string(sequence[i]), row + Vector2(i * 56 - 28, 0), 26.0,
					COLOR_KEY if lit else COLOR_KEY.darkened(0.5), 0.0 if lit else 1.0
				)
			_bar(bar, progress, COLOR_GOOD)
		Kind.TIMING:
			_draw_timing(Rect2(at + Vector2(8, 21), Vector2(size.x - 16, 13)))
			for i in TIMING_HITS:
				var dot := Rect2(row + Vector2((i - 1) * 12 - 3, 11), Vector2(6, 6))
				_canvas.draw_rect(dot, COLOR_GOOD if i < index else Color(0, 0, 0, 0.6))
		Kind.SEQUENCE:
			for i in sequence.size():
				var color := COLOR_KEY
				if i < index:
					color = COLOR_GOOD
				elif i > index:
					color = COLOR_KEY.darkened(0.45)
				elif _bad_flash > 0.0:
					color = COLOR_BAD
				var x := (i - (sequence.size() - 1) * 0.5) * 26.0
				_key(
					OS.get_keycode_string(sequence[i]), row + Vector2(x, 0), 20.0, color,
					_pulse if i == index - 1 else 0.0
				)
		Kind.REACT:
			var react_color := COLOR_BAD if _bad_flash > 0.0 else COLOR_KEY
			_key(OS.get_keycode_string(sequence[0]), row + Vector2(-24, 0), 30.0, react_color, _pulse)
			_bar(Rect2(row + Vector2(-4, -2), Vector2(44, 4)), window_left / REACT_WINDOW, COLOR_ACCENT)
			for i in REACT_HITS:
				var dot := Rect2(row + Vector2(i * 11 - 4, 6), Vector2(6, 6))
				_canvas.draw_rect(dot, COLOR_GOOD if i < index else Color(0, 0, 0, 0.6))
			for i in REACT_MISSES:
				var mark := Rect2(row + Vector2(-60 + i * 8, -8), Vector2(5, 5))
				_canvas.draw_rect(mark, COLOR_BAD if i < misses else Color(0, 0, 0, 0.4))
		Kind.PULL:
			var held := 1.0 if _pull_held else 0.0
			_key(settings.tr_key("grab.hold") + " " + OS.get_keycode_string(pull_key), row, 70.0, COLOR_KEY, held)
			_bar(bar, progress, COLOR_GOOD)
	_bar(
		Rect2(at + Vector2(8, 52), Vector2(size.x - 16, 3)),
		seconds_left / total_seconds, COLOR_BAD if seconds_left < 1.0 else COLOR_ACCENT
	)


func _draw_timing(rect: Rect2) -> void:
	_canvas.draw_rect(rect, Color(0, 0, 0, 0.6))
	var green := Rect2(rect.position + Vector2(rect.size.x * zone, 0), Vector2(rect.size.x * ZONE_WIDTH, rect.size.y))
	_canvas.draw_rect(green, COLOR_GOOD if marker_in_zone() else COLOR_GOOD.darkened(0.3))
	_text(GameSettings.get_instance().tr_key("grab.space"), rect, 9, COLOR_KEY)
	var x := roundf(rect.position.x + rect.size.x * marker)
	var color := COLOR_BAD if _bad_flash > 0.0 else Color.WHITE
	_canvas.draw_rect(Rect2(x - 1, rect.position.y - 2, 3, rect.size.y + 4), color)


func _key(text: String, center: Vector2, width: float, color: Color, down: float) -> void:
	var drop := roundf(down * 3.0)
	var top := Rect2((center - Vector2(width * 0.5, 10)).round() + Vector2(0, drop), Vector2(width, 17))
	_canvas.draw_rect(Rect2(top.position, top.size + Vector2(0, 3 - drop)), COLOR_KEY_SIDE)
	_canvas.draw_rect(top, color)
	_text(text, top, 12, COLOR_INK)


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
