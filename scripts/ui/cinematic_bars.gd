class_name CinematicBars
extends CanvasLayer
## God of War style cinema look for grabs and finishers: black bars slide in at
## the top and bottom of the screen, and `flash()` whites the screen out for a
## blink on a big hit. One node lives under the tree root; it is made on first
## use and every caller shares it, so two grabs in a row never stack bars.

## Bar height as a fraction of the screen height, and seconds to slide.
const BAR_RATIO := 0.085
const SLIDE_SECONDS := 0.18
const GROUP := &"cinematic_bars"

var _show := 0.0
var _target := 0.0
var _flash := 0.0
var _flash_color := Color.WHITE
## Callers that want the bars right now (grab prompt, finisher...).
var _holders: Dictionary = {}
var _canvas: Control


## Shared node, created on first use.
static func get_instance(tree: SceneTree) -> CinematicBars:
	var node := tree.get_first_node_in_group(GROUP) as CinematicBars
	if node == null:
		node = CinematicBars.new()
		node.add_to_group(GROUP)
		tree.root.add_child(node)
	return node


## `holder` asks for the bars (true) or lets them go (false). They stay while
## anyone holds them.
func hold(holder: Object, on: bool) -> void:
	var id := holder.get_instance_id()
	if on:
		_holders[id] = true
	else:
		_holders.erase(id)
	_target = 1.0 if not _holders.is_empty() else 0.0
	set_process(true)


## A blink of colour over the whole screen (0-1 strength).
func flash(strength: float = 1.0, color: Color = Color.WHITE) -> void:
	_flash = maxf(_flash, strength)
	_flash_color = color
	set_process(true)


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Control.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_bars)
	add_child(_canvas)


func _process(delta: float) -> void:
	# Real time: a slow motion must not slow the bars down.
	var real := delta / maxf(Engine.time_scale, 0.001)
	# Holders that were freed without letting go.
	for id in _holders.keys():
		if not is_instance_id_valid(id):
			_holders.erase(id)
	_target = 1.0 if not _holders.is_empty() else 0.0
	_show = move_toward(_show, _target, real / SLIDE_SECONDS)
	_flash = move_toward(_flash, 0.0, real * 5.0)
	_canvas.queue_redraw()
	if _show == _target and _flash == 0.0:
		set_process(false)


func _draw_bars() -> void:
	var view := _canvas.get_viewport_rect().size
	if _show > 0.0:
		var h := roundf(view.y * BAR_RATIO * ease(_show, 0.5))
		_canvas.draw_rect(Rect2(0, 0, view.x, h), Color.BLACK)
		_canvas.draw_rect(Rect2(0, view.y - h, view.x, h), Color.BLACK)
	if _flash > 0.0:
		var color := _flash_color
		color.a = _flash * 0.75
		_canvas.draw_rect(Rect2(Vector2.ZERO, view), color)
