class_name ForestForcePassive
extends PassiveItems
## Forest force: releases a rat every few seconds; each one runs along the floor
## to the nearest enemy, bites it once and moves on to the next one. White rats
## may leave a coin.

const RAT_SCRIPT := preload("res://scripts/collectables/forest_rat.gd")
## Spawn offset from the player: a step to the left, level with the floor.
const SPAWN_OFFSET := Vector2(-18.0, 2.0)

@export_group("Forest force")
## Seconds between rats.
@export var interval: float = 7.0
## Seconds each rat stays alive.
@export var lifetime: float = 8.0
## Fraction of the player's attack added to each bite (0.05 = 5 %).
@export var attack_ratio: float = 0.05
## Flat damage added on top of the attack scaling.
@export var base_damage: float = 3.0
## Run speed in px/s.
@export var speed: float = 180.0
## Chance that a white rat leaves a coin on the ground when it is summoned.
@export var gold_chance: float = 0.01

var _player: Node = null
var _timer: float = 0.0
## Rats still alive, kept only so unequipping the passive clears them.
var _rats: Array[Node2D] = []


func on_equip(player: Node) -> void:
	super.on_equip(player)
	_player = player
	_timer = 0.0


func on_unequip(_player: Node) -> void:
	for rat in _rats:
		if rat != null and is_instance_valid(rat):
			rat.queue_free()
	_rats.clear()
	_player = null


## The cadence runs on its own, so the next rat comes out every `interval`
## seconds even while the previous one is still alive.
func on_update(player: Node, delta: float) -> void:
	if not is_instance_valid(player):
		return
	_player = player
	_timer = maxf(_timer - delta, 0.0)
	if _timer > 0.0:
		return
	_timer = interval
	_spawn_rat()


func _spawn_rat() -> void:
	if not is_instance_valid(_player):
		return
	var player_2d := _player as Node2D
	var parent := _player.get_parent()
	if player_2d == null or parent == null:
		return
	_prune_rats()
	var rat := RAT_SCRIPT.new() as Node2D
	if rat == null:
		return
	rat.call(
		"setup",
		_player,
		player_2d.global_position + SPAWN_OFFSET,
		attack_ratio,
		base_damage,
		lifetime,
		speed,
		gold_chance
	)
	parent.add_child(rat)
	Sfx.play("rat_spawn", randf_range(0.95, 1.1))
	_rats.append(rat)


## Drops the rats that already expired from the cleanup list.
func _prune_rats() -> void:
	for i in range(_rats.size() - 1, -1, -1):
		if _rats[i] == null or not is_instance_valid(_rats[i]):
			_rats.remove_at(i)
