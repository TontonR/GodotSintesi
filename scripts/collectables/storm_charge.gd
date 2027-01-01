class_name StormCharge
extends Node2D
## Special electric charge stuck to an enemy by StormChargePassive (T-0199).
## It is a top-level child of the enemy so it follows the body without
## inheriting its ×2 scale. The passive owns its timer and firing cadence; this
## node draws the charge and plays the looping crackle from Sprite Fusion.

## Cyan ramp of the storm wizard, shared with the lightning VFX.
const CORE := Color(1.0, 1.0, 1.0)
const LIGHT := Color(0.639, 0.863, 1.0)
const MID := Color(0.369, 0.69, 1.0)
const DEEP := Color(0.357, 0.424, 1.0)
## Core ring redraw cadence and cap on looping crackle children (T-0218):
## beyond the cap the charge still draws its core ring, without the extra
## 30 fps arc node.
const REDRAW_INTERVAL := 1.0 / 30.0
const MAX_CRACKLES := 24

## Enemy carrying the charge.
var enemy: Node2D = null
## Seconds left before the charge fades; the passive ticks it.
var remaining: float = 6.0
## Seconds until this charge may fire again; the passive ticks it.
var fire_timer: float = 0.0

var _age: float = 0.0
var _pulse: float = 0.0
var _crackle: SpriteFusionLightning
var _redraw_wait := 0.0


## Called before adding the node: target enemy and charge duration.
func setup(target: Node2D, seconds: float) -> void:
	enemy = target
	remaining = maxf(seconds, 0.1)


func _ready() -> void:
	top_level = true
	z_index = 5
	_build_crackle()


func _process(delta: float) -> void:
	_age += delta
	_pulse = maxf(_pulse - delta * 4.0, 0.0)
	_redraw_wait -= delta
	if _redraw_wait <= 0.0:
		_redraw_wait = REDRAW_INTERVAL
		queue_redraw()


## Renewed by another hit: back to full duration with a visible pulse.
func refresh(seconds: float) -> void:
	remaining = maxf(seconds, 0.1)
	_pulse = 1.0


## Small pop when the charge fires.
func pulse() -> void:
	_pulse = 1.0


func _build_crackle() -> void:
	if not _vfx_enabled():
		return
	if get_tree().get_nodes_in_group("lightning_fx").size() >= MAX_CRACKLES:
		return
	_crackle = SpriteFusionLightning.new()
	_crackle.name = "Crackle"
	add_child(_crackle)
	_crackle.play_crackle(9.0)


func _draw() -> void:
	if not _vfx_enabled():
		return
	var breath := 0.5 + 0.5 * sin(_age * 18.0)
	var radius := 7.0 + breath * 1.5 + _pulse * 4.0
	draw_circle(Vector2.ZERO, radius, Color(DEEP, 0.18 + 0.2 * _pulse))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 20, Color(MID, 0.55 + 0.35 * _pulse), 1.5, false)
	# Four sparks orbiting the core, so the charge reads over any sprite.
	for i in 4:
		var angle := _age * 5.0 + TAU * float(i) / 4.0
		var dir := Vector2(cos(angle), sin(angle))
		draw_line((dir * (radius - 1.0)).round(), (dir * (radius + 3.0)).round(), Color(LIGHT, 0.75), 1.0, false)
	draw_circle(Vector2.ZERO, 2.4 + _pulse * 1.6, Color(LIGHT, 0.9))
	draw_circle(Vector2.ZERO, 1.2, CORE)


func _vfx_enabled() -> bool:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx == null or not fx.has_method("lightning_vfx_enabled"):
		return true
	return bool(fx.call("lightning_vfx_enabled"))
