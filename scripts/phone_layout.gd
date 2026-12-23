extends RefCounted
## Fit the reference canvas inside the physical safe area. Changing the logical
## viewport, rather than scaling physics nodes, keeps movement identical on phones.
const DESIGN = Vector2(863,1823)

static func safe_rect(physical: Vector2, requested: Rect2) -> Rect2:
	var bounds=Rect2(Vector2.ZERO,physical)
	if requested.size.x<=0 or requested.size.y<=0: return bounds
	var clipped=bounds.intersection(requested)
	return clipped if clipped.size.x>0 and clipped.size.y>0 else bounds

static func viewport_size(physical: Vector2, requested: Rect2) -> Vector2i:
	var safe=safe_rect(physical,requested)
	var factor=minf(safe.size.x/DESIGN.x,safe.size.y/DESIGN.y)
	return Vector2i((physical/maxf(factor,0.001)).ceil())

static func origin(viewport: Vector2, physical: Vector2, requested: Rect2) -> Vector2:
	var safe=safe_rect(physical,requested)
	var ratio=viewport/physical
	return safe.position*ratio+(safe.size*ratio-DESIGN)/2.0
