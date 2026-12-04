extends Area2D

## Emitted on pickup; the world generator uses it so it does not respawn.
signal collected

## Maximum distance (px) searched downwards for the ground on spawn.
const GROUND_SEARCH_DISTANCE: float = 1024.0
## Distance above the coin searched when it was born inside a solid (a crate
## drop): the helper walks up to the top of that same solid (a cast from far
## above would land on the ceiling over the room).
const GROUND_PROBE_ABOVE: float = 512.0
## Search attempts before giving up (the TileMap may take a frame or two to
## register the collision of the freshly painted chunk).
const GROUND_SEARCH_TRIES: int = 90
## Palette of the pickup glints and its pop: the `coin` recipe's five golds.
const SPARKLE_TONES: Array[Color] = [
	Color(1.0, 0.984, 0.909),
	Color(1.0, 0.925, 0.573),
	Color(1.0, 0.824, 0.263),
	Color(0.957, 0.663, 0.137),
	Color(0.659, 0.376, 0.102),
]

# Value this coin adds to the player counter
@export var coin_value: int = 1

@export_group("Physics")
## Fall acceleration (px/s²).
@export var fall_gravity: float = 900.0
## Bounce when touching the ground (0 = no bounce).
@export var bounce: float = 0.4
## Minimum impact speed (px/s) to bounce; below it the coin settles.
@export var min_bounce_speed: float = 40.0
## Bob height once resting (px).
@export var float_height: float = 1.0
## Bob speed (rad/s).
@export var float_speed: float = 2.5

@export_group("Pickup")
## Distance (px) at which the coin lifts and flies into the player (0 = off).
## Generous on purpose: coins are picked up from afar, unlike items.
@export var magnet_radius: float = 64.0

var _velocity_y: float = 0.0
var _ground_y: float = -1.0
var _ground_tries: int = 0
var _rest_y: float = 0.0
var _settled: bool = false
var _phase: float = 0.0
var _time: float = 0.0
## X of the spot it settled on: a cancelled flight puts it back there.
var _rest_x: float = 0.0
## Flight into the player (null while it rests or falls) and its target.
var _magnet: PickupMagnet
var _player: Node2D
## Glints, shadow and pop (Sprite Fusion `pickup` recipe).
var _glints: PickupSparkles

@onready var _shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# The group lets the zone generator locate them to delete them on unload
	add_to_group("coins")
	body_entered.connect(_on_body_entered)
	_phase = randf() * TAU
	_build_sparkles()

func _physics_process(delta: float) -> void:
	if _magnet != null:
		_fly(delta)
		return
	if _settled:
		_time += delta
		global_position.y = _rest_y + sin(_time * float_speed + _phase) * float_height
		_update_shadow()
		_try_magnet()
		return

	# The ground is searched with the real position already assigned; if the chunk
	# has no collision yet, it retries on the following frames.
	if _ground_y < 0.0:
		_find_ground()
		if _ground_y < 0.0:
			return

	_velocity_y += fall_gravity * delta
	var next_y := global_position.y + _velocity_y * delta
	if _velocity_y > 0.0 and next_y >= _ground_y - _half_height():
		global_position.y = _ground_y - _half_height()
		if absf(_velocity_y) < min_bounce_speed:
			_settle(_ground_y - _half_height())
		else:
			_velocity_y = -_velocity_y * bounce
		return
	global_position.y = next_y

func _on_body_entered(body: Node2D) -> void:
	# While it flies the coin is already going into the player: touching it again
	# must not pay twice.
	if _magnet != null:
		return
	_collect(body)

## Real half height of the sprite (node scale included): the base stays on the ground.
func _half_height() -> float:
	if _shape and _shape.shape is RectangleShape2D:
		var rect := _shape.shape as RectangleShape2D
		return rect.size.y * 0.5 * _shape.scale.y * scale.y
	return 7.0

## Searches the real surface below; a coin born inside a solid is lifted to
## the top of it instead of settling underground. After several failed attempts
## (no world at all) it stays floating where it appeared.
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
	if global_position.y >= _ground_y - _half_height():
		_settle(_ground_y - _half_height())

func _settle(y: float) -> void:
	# Never rest inside a solid: a ray cast while a fresh chunk is still
	# registering its collision can cache a tile below the real surface.
	var space := get_world_2d().direct_space_state
	var surface := GroundProbe.rest_surface(
		space, Vector2(global_position.x, y + _half_height()),
		GROUND_PROBE_ABOVE, GROUND_SEARCH_DISTANCE
	)
	if not is_nan(surface):
		y = minf(y, surface - _half_height())
	global_position.y = y
	_rest_y = y
	_velocity_y = 0.0
	_rest_x = global_position.x
	_settled = true


# ==============================================================================
# MAGNET (SPRITE FUSION `pickup` RECIPE)
# ==============================================================================

## Idle glints, shadow and pop, as a child so they follow the coin.
func _build_sparkles() -> void:
	_glints = PickupSparkles.new()
	_glints.tones = PackedColorArray(SPARKLE_TONES)
	_glints.half_width = 6.0
	_glints.half_height = 6.0
	add_child(_glints)


## The shadow belongs on the ground, not on the sprite that bobs.
func _update_shadow() -> void:
	if _glints != null:
		_glints.ground_y = _rest_y + _half_height() - global_position.y


## The player came close enough: lift the coin and fly into him.
func _try_magnet() -> void:
	if magnet_radius <= 0.0:
		return
	var player := PickupMagnet.player_node(get_tree())
	if player == null:
		return
	if global_position.distance_squared_to(player.global_position) > magnet_radius * magnet_radius:
		return
	_player = player
	_magnet = PickupMagnet.new()
	_magnet.begin(global_position)
	if _glints != null:
		_glints.begin_flight()


func _fly(delta: float) -> void:
	if not is_instance_valid(_player):
		_abort_flight()
		return
	global_position = _magnet.step(delta, PickupMagnet.chest_point(_player))
	_spin()
	if _magnet.finished():
		_collect(_player)


## The recipe spins the coin on its Y axis while it flies: the arc then reads as
## a coin turning instead of a sprite sliding.
func _spin() -> void:
	var sprite := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null:
		return
	var squash := 1.0 - 0.25 * _magnet.progress()
	sprite.scale = Vector2(maxf(0.15, absf(cos(_magnet.elapsed() * 5.2))) * squash, squash)


## Gives the coin to the player and plays the pop. Without a player (it vanished
## mid-flight) the coin goes back to the ground instead of disappearing.
func _collect(body: Node) -> void:
	var target := _coin_owner(body)
	if target == null:
		_abort_flight()
		return
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		fx.call("coin_pickup", global_position)
	target.add_coin(coin_value)
	collected.emit()
	if _glints != null:
		_glints.pop(target as Node2D)
	queue_free()


## The detected body may be the player or one of its child nodes.
func _coin_owner(body: Node) -> Node:
	if body != null and body.has_method("add_coin"):
		return body
	if body != null and body.get_parent() != null and body.get_parent().has_method("add_coin"):
		return body.get_parent()
	return null


func _abort_flight() -> void:
	_magnet = null
	_player = null
	global_position.x = _rest_x
	_settle(_rest_y)
	var sprite := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null:
		sprite.scale = Vector2.ONE
	if _glints != null:
		_glints.stop_flight()
