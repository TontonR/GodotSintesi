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


## Surface a body at `point` has to rest on. A point buried inside a solid makes
## the downward ray start inside the shape and miss everything, so the surface is
## then looked up from above: the body pops out of the floor instead of staying
## inside it. NAN only when there is no solid at all.
static func rest_surface(
		space: PhysicsDirectSpaceState2D,
		point: Vector2,
		probe_above: float = 512.0,
		search_down: float = 1024.0
) -> float:
	var below := cast_down(space, point, search_down)
	if not is_nan(below):
		return below
	return cast_down(space, point - Vector2(0.0, probe_above), probe_above + search_down)
