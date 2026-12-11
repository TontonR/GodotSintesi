class_name ItemPickup
extends Area2D

## Half the sprite height (px): the item rests with its base on the ground
const HALF_HEIGHT: float = 16.0
## Rendered size (px) of every icon in the world: the scene scales the sprite ×2,
## which is right for the usual 16×16 icons but would draw the few 32×32 ones
## (`Icon12`, `Icon34`, `slime potion`, `sanguine_ruby`) twice as big as the rest.
const WORLD_ICON_SIZE: float = 32.0
## Maximum distance (px) searched downwards for the ground when spawning
const GROUND_SEARCH_DISTANCE: float = 1024.0
## Distance above the pickup searched when it was born inside a solid (an enemy
## or crate drop): the surface is looked up from above and the pickup placed on
## top of it instead of staying buried.
const GROUND_PROBE_ABOVE: float = 512.0
## Search attempts before settling in the air (no world under the drop at all).
const GROUND_SEARCH_TRIES: int = 90
## Seconds the pickup exists since it spawns (even if nobody sees it).
const SPAWN_LIFETIME: float = 60.0
## Seconds since first seen until the pickup starts blinking.
const BLINK_START: float = 25.0
## Seconds since first seen until the pickup disappears.
const SEEN_LIFETIME: float = 30.0
## Blink interval in seconds (sprite on/off).
const BLINK_INTERVAL: float = 0.2

@export_group("Item")
## Item this entity gives when picked up
@export var item: Items

@export_group("Physics")
## Falling acceleration (px/s²)
@export var fall_gravity: float = 900.0
## Initial upward hop on spawn (px/s): the drop arches and falls instead of
## appearing already still.
@export var drop_hop: float = 150.0
## Bounce restitution on ground impact (0 = no bounce)
@export var bounce: float = 0.45
## Minimum impact speed (px/s) allowed to bounce; below it the item settles
@export var min_bounce_speed: float = 35.0
## Height of the idle bob (px)
@export var float_height: float = 1.5
## Idle bob speed (radians/second)
@export var float_speed: float = 2.5

enum State { FALLING, FLOATING }

var _state: int = State.FALLING
var _velocity_y: float = 0.0
var _rest_y: float = 0.0
## Known ground surface height; negative until the spawn search succeeds
var _ground_y: float = -1.0
var _ground_tries: int = 0
var _phase: float = 0.0
var _time: float = 0.0
## Time alive since spawn (`SPAWN_LIFETIME` safety net).
var _spawn_age: float = 0.0
## Time the pickup has been visible on screen (`BLINK_START`/`SEEN_LIFETIME`).
var _seen_age: float = 0.0
var _blink_timer: float = 0.0
var _blink_visible: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var _proximity_area: Area2D = get_node_or_null("ProximityArea")
@onready var _tooltip: Control = get_node_or_null("Tooltip")

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_phase = randf() * TAU
	# Initial hop: the first tick has not searched for the ground yet, so it does
	# not settle abruptly and the fall is visible.
	_velocity_y = -drop_hop
	# Always above the tiles: the bob never ends up half hidden.
	z_index = 1
	if item and item.icon and sprite:
		sprite.texture = item.icon
		_fit_icon_to_world_size()
	_setup_tooltip()
	if _proximity_area:
		_proximity_area.body_entered.connect(_on_proximity_body_entered)
		_proximity_area.body_exited.connect(_on_proximity_body_exited)

func _physics_process(delta: float) -> void:
	if _update_expiry(delta):
		return

	# The ground is searched on the first ticks (with the real position already
	# assigned) and the landing is compared against that fixed height. It is
	# retried while the freshly painted chunk has no collision yet: settling in
	# the air left many items flying.
	if _ground_y < 0.0:
		_find_ground()
		if _ground_y < 0.0:
			return

	if _state == State.FLOATING:
		_time += delta
		global_position.y = _rest_y + sin(_time * float_speed + _phase) * float_height
		return

	_velocity_y += fall_gravity * delta
	var next_y := global_position.y + _velocity_y * delta
	if _velocity_y > 0.0 and next_y >= _ground_y - HALF_HEIGHT:
		global_position.y = _ground_y - HALF_HEIGHT
		if absf(_velocity_y) < min_bounce_speed:
			_settle(_ground_y - HALF_HEIGHT)
		else:
			_velocity_y = -_velocity_y * bounce
		return
	global_position.y = next_y

## Expiry: `SPAWN_LIFETIME` since it appears and `SEEN_LIFETIME` since it is
## first seen (blinks from `BLINK_START`). Returns true when the
## object has already been freed and should not keep processing.
func _update_expiry(delta: float) -> bool:
	_spawn_age += delta
	if _spawn_age >= SPAWN_LIFETIME:
		queue_free()
		return true
	if not _is_seen():
		return false
	_seen_age += delta
	if _seen_age >= SEEN_LIFETIME:
		queue_free()
		return true
	if _seen_age >= BLINK_START:
		_blink_timer += delta
		if _blink_timer >= BLINK_INTERVAL:
			_blink_timer = 0.0
			_blink_visible = not _blink_visible
			if sprite:
				sprite.visible = _blink_visible
	return false

## True when the pickup falls inside the camera (the 30 s clock does not run
## for what has not been seen yet; coins do not use this script).
func _is_seen() -> bool:
	if not is_inside_tree():
		return false
	var viewport := get_viewport()
	var camera := viewport.get_camera_2d()
	if camera == null:
		return true
	var half := viewport.get_visible_rect().size * 0.5 / camera.zoom
	var offset := global_position - camera.get_screen_center_position()
	return absf(offset.x) <= half.x + HALF_HEIGHT and absf(offset.y) <= half.y + HALF_HEIGHT


## Auto pickup: touching the item is enough (no key press)
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or item == null:
		return
	# The object decides where it goes (bar or passives); if it does not define
	# on_pickup, it goes to the inventory
	if item.has_method("on_pickup"):
		if item.on_pickup(body):
			_pickup_fx()
			queue_free()
		else:
			_show_pickup_full(body)
		return
	var inventory := body.get_node_or_null("Inventory")
	if inventory and inventory.call("add_item", item):
		_pickup_fx()
		queue_free()
	else:
		_show_pickup_full(body)


## T-0124: the pickup stays on the ground, so say why instead of doing nothing.
func _show_pickup_full(body: Node) -> void:
	if not body.has_method("show_toast"):
		return
	var key := "hud.inventory_full" if item is Consumable else "hud.cannot_pickup"
	body.call("show_toast", GameSettings.get_instance().tr_key(key))


## Sparks when picking up the object; the game FX draws them in the world.
func _pickup_fx() -> void:
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("item_pickup", global_position)

## Shows the tooltip when the player gets close
func _on_proximity_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and _tooltip:
		_tooltip.visible = true

## Hides the tooltip when the player walks away
func _on_proximity_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and _tooltip:
		_tooltip.visible = false

## Draws every icon at the same size on the ground, whatever its texture is:
## the scene's fixed ×2 fits a 16×16 icon (32 px), so a 32×32 one would show up
## twice as big as the rest of the drops.
func _fit_icon_to_world_size() -> void:
	var texture_size: Vector2 = item.icon.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var factor := WORLD_ICON_SIZE / maxf(texture_size.x, texture_size.y)
	sprite.scale = Vector2(factor, factor)


## Fills the tooltip with the item name and description
func _setup_tooltip() -> void:
	if _tooltip == null or item == null:
		return
	var name_label := _tooltip.get_node_or_null("VBox/NameLabel") as Label
	var desc_label := _tooltip.get_node_or_null("VBox/DescPanel/DescLabel") as Label
	if name_label:
		name_label.text = item.item_name
	if desc_label:
		desc_label.text = item.description

## Searches the real ground at spawn time. An item born inside the floor or a
## crate is lifted to the surface above it; settling at once when the item is
## already at (or below) rest height keeps it from sinking.
func _find_ground() -> void:
	var space := get_world_2d().direct_space_state
	var surface := GroundProbe.rest_surface(
		space, global_position, GROUND_PROBE_ABOVE, GROUND_SEARCH_DISTANCE
	)
	if is_nan(surface):
		_ground_tries += 1
		if _ground_tries >= GROUND_SEARCH_TRIES:
			_settle(global_position.y)
		return
	_ground_y = surface
	# It only settles if it is already falling: with the initial hop it is still rising.
	if _velocity_y >= 0.0 and global_position.y >= _ground_y - HALF_HEIGHT:
		_settle(_ground_y - HALF_HEIGHT)

## Stops the item at the given height and enables the idle bob
func _settle(y: float) -> void:
	global_position.y = y
	_rest_y = y
	_velocity_y = 0.0
	_state = State.FLOATING
