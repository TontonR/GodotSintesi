class_name ForestRat
extends CharacterBody2D
## Summoned forest rat: runs along the floor to the nearest enemy, climbs
## 1-tile steps like the player, bites each enemy once and moves on until its
## lifetime runs out. It cannot be hurt and never chases enemies through the air.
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
## The sprite is centered on its node, so its bottom row lands on the node
## origin (the floor) when raised by half the 32 px frame.
const FEET_OFFSET := FRAME_SIZE * 0.5
## Gravity and automatic step-up matching the player/enemy ground movement.
const GRAVITY := 1400.0
const STEP_HEIGHT := 16.0
## Enemy layers bitten by the rat: enemies (4) and flying ghosts (8), the same
## mask the previous Area2D used.
const ENEMY_LAYER := 12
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
var _bite_area: Area2D = null
var _age: float = 0.0
var _frame_index: int = 0
var _frame_timer: float = 1.0 / WALK_FPS
var _target: Node2D = null
## Instance ids of the enemies already bitten: one hit per enemy.
var _bitten: Dictionary = {}


func _ready() -> void:
	global_position = _spawn_position
	collision_layer = 0
	# World only: the rat walks on the terrain and is not blocked by bodies.
	collision_mask = 1
	floor_snap_length = 4.0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	# Bottom edge at the node origin so the feet rest on the floor.
	rect.size = Vector2(8.0, 6.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -3.0)
	add_child(shape)
	_bite_area = Area2D.new()
	_bite_area.collision_layer = 0
	_bite_area.collision_mask = ENEMY_LAYER
	_bite_area.monitoring = true
	var bite_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	bite_shape.shape = circle
	_bite_area.add_child(bite_shape)
	add_child(_bite_area)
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
	velocity.x = 0.0
	var moving := _target != null
	if moving:
		var dx := _target.global_position.x - global_position.x
		if absf(dx) > 0.5:
			_sprite.flip_h = dx < 0.0
			var direction := signf(dx)
			velocity.x = direction * speed
			_try_step_up(direction)
		else:
			moving = false
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	move_and_slide()
	if moving and absf(velocity.x) > 1.0:
		_advance_walk(delta)


## Auto step-up of 1-tile ledges, like the player: look at the first wall ahead
## within this frame's travel and lift by the lowest height that clears it and
## leaves ground under the body. Bigger walls still stop the rat.
func _try_step_up(direction: float) -> void:
	if not is_on_floor() or direction == 0.0:
		return
	var delta := get_physics_process_delta_time()
	var lookahead := clampf(absf(velocity.x) * delta, 2.0, STEP_HEIGHT) + 1.0
	var forward_distance := 0.0
	for px in range(1, int(ceil(lookahead)) + 1):
		if test_move(global_transform, Vector2(direction * float(px), 0.0)):
			forward_distance = minf(float(px) + 1.0, lookahead)
			break
	if forward_distance <= 0.0 or forward_distance >= lookahead - 0.001:
		return
	var forward := Vector2(direction * forward_distance, 0.0)
	for lift in range(1, int(STEP_HEIGHT) + 2):
		var probe := global_transform
		probe.origin.y -= float(lift)
		if test_move(probe, forward, null, 0.0, true):
			continue
		var destination := probe
		destination.origin.x += forward.x
		if not test_move(destination, Vector2.DOWN * 2.0, null, 0.0, false):
			continue
		global_position.y -= float(lift)
		velocity.y = 0.0
		return


## Damage of a single bite: 5 % of the player's attack + 3, read on every hit so
## attack bonuses (Mace, amulets...) count.
func hit_damage() -> float:
	var attack := 0.0
	if _player != null and "hitbox_damage" in _player:
		attack = float(_player.hitbox_damage)
	return attack * attack_ratio + base_damage


## One bite per enemy: the ones already bitten are remembered and skipped.
func _bite_overlapping_enemies() -> void:
	for body in _bite_area.get_overlapping_bodies():
		if body == null or body == _player or body.is_in_group("player"):
			continue
		var id := body.get_instance_id()
		if _bitten.has(id) or not body.has_method("take_damage"):
			continue
		_bitten[id] = true
		Sfx.play("rat_bite", randf_range(0.95, 1.12))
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
