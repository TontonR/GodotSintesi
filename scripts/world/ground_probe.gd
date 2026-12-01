class_name GroundProbe
extends RefCounted
## Queries against the real world collision (physics layer 1).
##
## Pickups and ambient VFX used to trust the analytic height of the chunked
## terrain. That height knows nothing about crates, castle tiles or the frame in
## which a fresh chunk has no collision registered yet, so drops ended up buried
## or floating. Every placement now asks for the real surface instead: the first
## solid tile below the point, or the top of the solid that contains it.

## Physics layer of the terrain, the castle floors and the breakable crates.
const WORLD_LAYER := 1


## Y of the first surface below `from`, or NAN when the layer is empty there.
## A ray that starts inside a collider does not hit it (`hit_from_inside`), so
## NAN here can also mean "the point is buried".
static func cast_down(space: PhysicsDirectSpaceState2D, from: Vector2, distance: float) -> float:
	if space == null or distance <= 0.0:
		return NAN
	var query := PhysicsRayQueryParameters2D.create(
		from, from + Vector2(0.0, distance), WORLD_LAYER
	)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return NAN
	return float(hit["position"].y)


## True when `point` is inside a solid of the world layer (a tile, a crate).
static func is_inside(space: PhysicsDirectSpaceState2D, point: Vector2) -> bool:
	if space == null:
		return false
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = WORLD_LAYER
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return not space.intersect_point(query).is_empty()


## Top of the solid that contains `point`, walking up until the point is out of
## it. Casting from far above instead would land on a ceiling over the room (the
## castle hall has one) and park the body on the roof. NAN if still inside after
## `max_up` px.
static func _top_of_solid(
		space: PhysicsDirectSpaceState2D, point: Vector2, max_up: float
) -> float:
	var y := point.y
	while y > point.y - max_up:
		y -= 1.0
		if not is_inside(space, Vector2(point.x, y)):
			var surface := cast_down(space, Vector2(point.x, y - 1.0), point.y - y + 2.0)
			return surface if not is_nan(surface) else y
	return NAN


## Surface a body at `point` has to rest on. A buried point has to be lifted to
## the top of the solid that contains it: a downward ray from inside skips the
## shape it starts in and would hit the *next tile below* (castle floors and the
## desert fill are stacks of solid tiles), leaving the body one block under the
## surface. NAN only when there is no solid at all.
static func rest_surface(
		space: PhysicsDirectSpaceState2D,
		point: Vector2,
		probe_above: float = 512.0,
		search_down: float = 1024.0
) -> float:
	if is_inside(space, point):
		return _top_of_solid(space, point, probe_above)
	var below := cast_down(space, point, search_down)
	if not is_nan(below):
		return below
	return cast_down(space, point - Vector2(0.0, probe_above), probe_above + search_down)
