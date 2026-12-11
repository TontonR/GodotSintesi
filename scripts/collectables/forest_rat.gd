class_name ForestRat
extends Area2D
## Summoned forest rat: runs along the floor to the nearest enemy, bites it once
## and moves on to the next one until its lifetime runs out. It cannot be hurt.
## Every coat behaves the same; only the white one has a chance to leave a coin.

## Walk sheets (128×32 = 4 frames of 32 px), one per coat, in scene order.
const COAT_PATHS: Array[String] = [
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-Blonde-Walk.png",
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-Chocolate-Walk.png",
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-Cinnamon-Walk.png",
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-DarkGrey-Walk.png",
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-LightGrey-Walk.png",
	"res://assets/items/iconos/force of nature/PixelRats_Free_Carysaurus/Rat-White-Walk.png",
]
## Index of the white coat inside `COAT_PATHS`.
const WHITE_COAT := 5
const FRAME_SIZE := 32.0
const FRAME_COUNT := 4
const WALK_FPS := 8.0
## The sheet is 32 px tall and the rat's feet sit on its last row, so the sprite
## is raised by this much: the feet land on the node's origin, which is the floor.
const FEET_OFFSET := 31.0
## Max distance (px) between the rat and the floor where it still snaps onto it.
const FLOOR_SNAP := 20.0
const COIN_SCENE: PackedScene = preload("res://scenes/collectables/coin.tscn")

@export_group("Rat")
## Fraction of the player's attack added to each hit (0.05 = 5 %).
@export var attack_ratio: float = 0.05
## Flat damage added on top of the attack scaling.
@export var base_damage: float = 3.0
## Seconds the rat stays alive.
@export var lifetime: float = 8.0
## Run speed in px/s.
@export var speed: float = 180.0
## Chance that a white rat leaves a coin on the ground when it is summoned.
@export var gold_chance: float = 0.01

var _player: Node2D = null
var _spawn_position := Vector2.ZERO
var _sprite: AnimatedSprite2D = null
var _age: float = 0.0
var _frame_index: int = 0
var _frame_timer: float = 1.0 / WALK_FPS
var _target: Node2D = null
## Instance ids of the enemies already bitten: one hit per enemy.
var _bitten: Dictionary = {}


func _ready() -> void:
	global_position = _spawn_position
	collision_layer = 0
	collision_mask = 12
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	shape.shape = circle
	add_child(shape)
	_sprite = AnimatedSprite2D.new()
	_sprite.position = Vector2(0.0, -FEET_OFFSET)
	_sprite.sprite_frames = _build_frames(_pick_coat())
	add_child(_sprite)
	_sprite.frame = 0


## All the tuning comes from the passive before the rat enters the tree, so the
## coin roll and the sprite exist from the very first frame.
func setup(
	player: Node,
	spawn_position: Vector2,
	ratio: float,
	base: float,
	life: float,
	move_speed: float,
	gold: float
) -> void:
	_player = player as Node2D
	_spawn_position = spawn_position
	attack_ratio = ratio
	base_damage = base
	lifetime = life
	speed = move_speed
	gold_chance = gold


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		queue_free()
		return
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	_bite_overlapping_enemies()
	_refresh_target()
	if _target == null:
		global_position.y = _hug_floor(global_position.y)
		return
	var toward := _target.global_position - global_position
	if absf(toward.x) > 0.5:
		_sprite.flip_h = toward.x < 0.0
	var next := global_position.move_toward(_target.global_position, speed * delta)
	next.y = _hug_floor(next.y)
	global_position = next
	_advance_walk(delta)


## Damage of a single bite: 5 % of the player's attack + 3, read on every hit so
## attack bonuses (Mace, amulets...) count.
func hit_damage() -> float:
	var attack := 0.0
	if _player != null and "hitbox_damage" in _player:
		attack = float(_player.hitbox_damage)
	return attack * attack_ratio + base_damage


## One bite per enemy: the ones already bitten are remembered and skipped.
func _bite_overlapping_enemies() -> void:
	for body in get_overlapping_bodies():
		if body == null or body == _player or body.is_in_group("player"):
			continue
		var id := body.get_instance_id()
		if _bitten.has(id) or not body.has_method("take_damage"):
			continue
		_bitten[id] = true
		body.call("take_damage", hit_damage())


func _refresh_target() -> void:
	if _target != null and is_instance_valid(_target) and not _bitten.has(_target.get_instance_id()):
		if _is_bitable(_target):
			return
	_target = _nearest_enemy()


func _nearest_enemy() -> Node2D:
	var closest: Node2D = null
	var closest_distance := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or _bitten.has(enemy.get_instance_id()) or not _is_bitable(enemy):
			continue
		var distance := enemy.global_position.distance_squared_to(global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = enemy
	return closest


func _is_bitable(enemy: Node) -> bool:
	if not enemy.has_method("take_damage") or enemy.is_queued_for_deletion():
		return false
	return not ("health" in enemy) or float(enemy.health) > 0.0


## Walk cycle stepped with the physics tick that moves the rat, so the legs can
## never freeze while the body slides (`WALK_FPS` frames per second).
func _advance_walk(delta: float) -> void:
	_frame_timer = maxf(_frame_timer - delta, 0.0)
	if _frame_timer > 0.0:
		return
	_frame_timer = 1.0 / WALK_FPS
	_frame_index = (_frame_index + 1) % FRAME_COUNT
	_sprite.frame = _frame_index


## Keeps the rat on the floor: the real surface within ±`FLOOR_SNAP` px wins, so
## it hugs the slope instead of cutting through a hill or sinking into it. Any
## further than that (ledges, stairs, an enemy above) and it keeps the straight
## line to the target.
func _hug_floor(y: float) -> float:
	var space := get_world_2d().direct_space_state
	var surface := GroundProbe.rest_surface(
		space, Vector2(global_position.x, y), FLOOR_SNAP, FLOOR_SNAP
	)
	if is_nan(surface) or absf(surface - y) > FLOOR_SNAP:
		return y
	return surface


## Random coat; the white one rolls the coin chance.
func _pick_coat() -> int:
	var coat := randi() % COAT_PATHS.size()
	if coat == WHITE_COAT and randf() <= gold_chance:
		_drop_coin()
	return coat


func _drop_coin() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var coin := COIN_SCENE.instantiate() as Node2D
	if coin == null:
		return
	parent.add_child(coin)
	coin.global_position = global_position + Vector2(0.0, -4.0)


## Builds the walk animation from the sheet: one AtlasTexture per 32 px frame.
func _build_frames(coat: int) -> SpriteFrames:
	var texture := load(COAT_PATHS[coat]) as Texture2D
	var frames := SpriteFrames.new()
	frames.add_animation("walk")
	frames.remove_animation("default")
	frames.set_animation_loop("walk", true)
	frames.set_animation_speed("walk", WALK_FPS)
	if texture != null:
		for i in FRAME_COUNT:
			var frame := AtlasTexture.new()
			frame.atlas = texture
			frame.region = Rect2(float(i) * FRAME_SIZE, 0.0, FRAME_SIZE, FRAME_SIZE)
			frames.add_frame("walk", frame)
	return frames
