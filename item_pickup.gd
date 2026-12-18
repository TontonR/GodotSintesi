class_name ItemPickup
extends Area2D

## Emitted when the item goes into the player. World consumables use it to
## remember the spot was already taken.
signal picked_up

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
## Palette of the pickup glints and its pop: the `orb` recipe's five greens.
const SPARKLE_TONES: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.902, 1.0, 0.878),
	Color(0.549, 1.0, 0.478),
	Color(0.184, 0.788, 0.353),
	Color(0.082, 0.478, 0.275),
]

@export_group("Item")
## Item this entity gives when picked up
@export var item: Items
## Expire after `SPAWN_LIFETIME` / `SEEN_LIFETIME` (enemy and crate drops).
## World consumables set it false: they wait on the ground until picked up.
@export var expires: bool = true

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

@export_group("Pickup")
## Distance (px) at which the item lifts and flies into the player (0 = off).
## Kept short: an object should be almost stepped on, unlike a coin.
@export var magnet_radius: float = 24.0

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
## X of the spot it settled on: a refused pickup puts it back there.
var _rest_x: float = 0.0
## Flight into the player (null while it rests or falls) and its target.
var _magnet: PickupMagnet
var _player: Node2D
## Glints, shadow and pop (Sprite Fusion `pickup` recipe).
var _glints: PickupSparkles
## Tooltip labels, kept so a language switch can relabel them in place.
var _tooltip_name: Label
var _tooltip_desc: Label
## Set when the player has no room: it is not offered again until he walks away.
var _magnet_disarmed: bool = false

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
	_build_sparkles()
	if item and item.icon and sprite:
		sprite.texture = item.icon
		_fit_icon_to_world_size()
	_setup_tooltip()
	if _proximity_area:
		_proximity_area.body_entered.connect(_on_proximity_body_entered)
		_proximity_area.body_exited.connect(_on_proximity_body_exited)

func _physics_process(delta: float) -> void:
	if _magnet != null:
		_fly(delta)
		return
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
		_update_shadow()
		_try_magnet()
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
	if not expires:
		return false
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
	# While it flies the item is already going into the player.
	if _magnet != null:
		return
	_try_collect(body)


## Gives the item to the player. Returns false (and leaves it on the ground)
## when it cannot be stored: full inventory or a passive it already has (T-0124).
func _try_collect(body: Node2D) -> bool:
	if body == null or not body.is_in_group("player") or item == null:
		return false
	# The object decides where it goes (bar or passives); if it does not define
	# on_pickup, it goes to the inventory
	if item.has_method("on_pickup"):
		if not item.on_pickup(body):
			_show_pickup_full(body)
			_refuse_flight()
			return false
	else:
		var inventory := body.get_node_or_null("Inventory")
		if inventory == null or not inventory.call("add_item", item):
			_show_pickup_full(body)
			_refuse_flight()
			return false
	_pickup_fx()
	if _glints != null:
		_glints.pop(body)
	picked_up.emit()
	queue_free()
	return true


## Not stored: the item goes back to its spot and is not offered again until
## the player walks away, so a full inventory cannot toast on a loop.
func _refuse_flight() -> void:
	_magnet_disarmed = true
	if _magnet == null:
		return
	_magnet = null
	_player = null
	global_position = Vector2(_rest_x, _rest_y)
	_state = State.FLOATING
	if _glints != null:
		_glints.stop_flight()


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
	_tooltip_name = _tooltip.get_node_or_null("VBox/NameLabel") as Label
	_tooltip_desc = _tooltip.get_node_or_null("VBox/DescPanel/DescLabel") as Label
	_refresh_tooltip_text()
	var settings := GameSettings.get_instance()
	if not settings.language_changed.is_connected(_refresh_tooltip_text):
		settings.language_changed.connect(_refresh_tooltip_text)


## Item text in the current language; a switch rewrites a tooltip on the ground.
func _refresh_tooltip_text() -> void:
	if item == null:
		return
	if _tooltip_name != null and is_instance_valid(_tooltip_name):
		_tooltip_name.text = item.localized_name()
		_apply_quality_color(_tooltip_name)
	if _tooltip_desc != null and is_instance_valid(_tooltip_desc):
		_tooltip_desc.text = item.localized_description()

## Boss items tint the tooltip name with the exclusive quality colour.
func _apply_quality_color(label: Label) -> void:
	var color := Color.TRANSPARENT
	if item != null:
		color = item.quality_color()
	if color.a > 0.0:
		label.add_theme_color_override("font_color", color)
	else:
		label.remove_theme_color_override("font_color")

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
	_rest_x = global_position.x
	_state = State.FLOATING


# ==============================================================================
# MAGNET (SPRITE FUSION `pickup` RECIPE)
# ==============================================================================

## Idle glints, shadow and pop, as a child so they follow the item.
func _build_sparkles() -> void:
	_glints = PickupSparkles.new()
	_glints.tones = PackedColorArray(SPARKLE_TONES)
	_glints.half_width = 16.0
	_glints.half_height = 16.0
	add_child(_glints)


## The shadow belongs on the ground, not on the sprite that bobs.
func _update_shadow() -> void:
	if _glints != null:
		_glints.ground_y = _rest_y + HALF_HEIGHT - global_position.y


## The player came close enough: lift the item and fly into him.
func _try_magnet() -> void:
	if magnet_radius <= 0.0:
		return
	var player := PickupMagnet.player_node(get_tree())
	if player == null:
		return
	if global_position.distance_squared_to(player.global_position) > magnet_radius * magnet_radius:
		_magnet_disarmed = false
		return
	# Already refused while he stays here: keep it on the ground.
	if _magnet_disarmed:
		return
	_player = player
	_magnet = PickupMagnet.new()
	_magnet.begin(global_position)
	if _tooltip:
		_tooltip.visible = false
	if _glints != null:
		_glints.begin_flight()


func _fly(delta: float) -> void:
	if not is_instance_valid(_player):
		_magnet = null
		_player = null
		if _glints != null:
			_glints.stop_flight()
		return
	global_position = _magnet.step(delta, PickupMagnet.chest_point(_player))
	if _glints != null:
		_glints.ground_y = NAN
	if _magnet.finished():
		_try_collect(_player)
