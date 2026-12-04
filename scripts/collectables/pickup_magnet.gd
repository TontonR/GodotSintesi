class_name PickupMagnet
extends RefCounted

# ==============================================================================
# PICKUP MAGNET (SPRITE FUSION `pickup` RECIPE)
# ==============================================================================
# Motion of the free (MIT) `pickup` effect from Sprite Fusion's VFX library:
#   https://www.spritefusion.com/pixel-art-vfx/pickup
# The recipe lives in assets/vfx/spritefusion/pickup.ts. The object hops 8 px in
# 0.1 s and then flies to the player's chest along a quadratic Bézier whose
# height grows with the distance, eased with 2.2 so the last stretch is the
# fastest: the pickup reads as sucked in instead of sliding in a straight line.
# The pixels of the effect live in `PickupSparkles`.

## Seconds of the vertical hop before the arc starts.
const LIFT_TIME := 0.1
## Seconds of the arc.
const FLY_TIME := 0.34
## Height of the hop (px).
const LIFT_HEIGHT := 8.0
## Exponent of the arc's ease (the recipe's 2.2).
const ARC_EASE := 2.2
## Minimum height of the arc over the straight line (px).
const ARC_MIN_HEIGHT := 40.0
## Share of the distance added to the arc's height.
const ARC_HEIGHT_SHARE := 0.35
## Seconds from the start of the flight until the pickup is at the player.
const TOTAL_TIME := LIFT_TIME + FLY_TIME

var _from := Vector2.ZERO
var _time := 0.0
var _started := false


## Starts the flight at `from`; `step()` drives it from then on.
func begin(from: Vector2) -> void:
	_from = from
	_time = 0.0
	_started = true


func is_flying() -> bool:
	return _started


## Seconds since the flight started (the coin spins using it).
func elapsed() -> float:
	return _time


## 0..1 of the arc: 1 when the pickup has reached the player.
func progress() -> float:
	return clampf((_time - LIFT_TIME) / FLY_TIME, 0.0, 1.0)


## Advances the flight and returns the next world position.
func step(delta: float, target: Vector2) -> Vector2:
	if not _started:
		return target
	_time += delta
	if _time < LIFT_TIME:
		return _from - Vector2(0.0, LIFT_HEIGHT * ease_out_cubic(_time / LIFT_TIME))
	var u := pow(progress(), ARC_EASE)
	var start := _from - Vector2(0.0, LIFT_HEIGHT)
	var reach := start.distance_to(target)
	var control := Vector2(
		(start.x + target.x) * 0.5,
		minf(start.y, target.y) - maxf(ARC_MIN_HEIGHT, reach * ARC_HEIGHT_SHARE)
	)
	return _quadratic(start, control, target, u)


## True once the arc is over: the pickup is inside the player.
func finished() -> bool:
	return _started and _time >= TOTAL_TIME


## Middle of the player's hurt box: where every pickup lands.
static func chest_point(player: Node2D) -> Vector2:
	if player == null:
		return Vector2.ZERO
	if player.has_method("hurt_rect"):
		var rect: Rect2 = player.call("hurt_rect")
		if rect.size != Vector2.ZERO:
			return rect.get_center()
	return player.global_position


## The player node, from the `player` group; null outside a game scene.
static func player_node(tree: SceneTree) -> Node2D:
	if tree == null:
		return null
	return tree.get_first_node_in_group("player") as Node2D


static func ease_out_cubic(t: float) -> float:
	var k := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - k, 3.0)


static func _quadratic(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	var inv := 1.0 - t
	return a * inv * inv + b * 2.0 * inv * t + c * t * t
