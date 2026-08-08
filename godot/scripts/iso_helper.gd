class_name IsoHelper
extends RefCounted

## 2:1 isometric helpers for the top-down 45° diner.
const TILE_W := 64
const TILE_H := 32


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


static func make_floor_tile(checker: bool) -> Polygon2D:
	var c := Color(0.72, 0.55, 0.38) if checker else Color(0.62, 0.45, 0.30)
	var poly := make_diamond(c)
	# Subtle outline via darker twin underneath
	return poly
