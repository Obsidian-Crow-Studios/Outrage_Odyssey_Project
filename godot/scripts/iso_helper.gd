class_name IsoHelper
extends RefCounted

## Pass 2 camera lock: diamond footprint, 45° / 2:1 iso.
## Do not flatten facing back to Pass 1 cardinals (S/E/W/N).
const TILE_W := 64
const TILE_H := 32
const FACINGS := ["sw", "se", "ne", "nw"]


static func facing_from_vector(dir: Vector2) -> String:
	if dir == Vector2.ZERO:
		return "se"
	var se_nw := dir.x + dir.y
	var sw_ne := dir.y - dir.x
	if absf(se_nw) >= absf(sw_ne):
		return "se" if se_nw >= 0.0 else "nw"
	return "sw" if sw_ne >= 0.0 else "ne"


static func grid_to_world(gx: int, gy: int) -> Vector2:
	return Vector2(
		(gx - gy) * (TILE_W * 0.5),
		(gx + gy) * (TILE_H * 0.5)
	)


static func make_diamond(color: Color, width: float = TILE_W, height: float = TILE_H) -> Polygon2D:
	var poly := Polygon2D.new()
	var hw := width * 0.5
	var hh := height * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(0, -hh),
		Vector2(hw, 0),
		Vector2(0, hh),
		Vector2(-hw, 0),
	])
	poly.color = color
	return poly


## 2:1 isometric diamond centered at origin. Footprint colliders for
## CharacterBody2D / StaticBody2D so blockers match sprite occupancy.
static func diamond_points(width: float, height: float) -> PackedVector2Array:
	var hw := width * 0.5
	var hh := height * 0.5
	return PackedVector2Array([
		Vector2(0.0, -hh),
		Vector2(hw, 0.0),
		Vector2(0.0, hh),
		Vector2(-hw, 0.0),
	])


static func make_floor_tile(checker: bool) -> Polygon2D:
	var c := Color(0.72, 0.55, 0.38) if checker else Color(0.62, 0.45, 0.30)
	var poly := make_diamond(c)
	# Subtle outline via darker twin underneath
	return poly
