class_name IsoHelper
extends RefCounted

## Pass 2 camera lock: diamond footprint, 45° / 2:1 iso.
## Do not flatten facing back to Pass 1 cardinals (S/E/W/N).
const TILE_W := 64
const TILE_H := 32
## Pass 2 lock used 4-dir. Art 8-dir (N/NE/E/SE/S/SW/W/NW) is preferred when files exist.
const FACINGS := ["sw", "se", "ne", "nw"]
const FACINGS_8 := ["n", "ne", "e", "se", "s", "sw", "w", "nw"]


static func facing_from_vector(dir: Vector2) -> String:
	if dir == Vector2.ZERO:
		return "se"
	## Screen-space 8-way. Diagonals are the iso axes (SE/SW/NE/NW);
	## near-equal components are N/E/S/W. Missing 8-dir sheets fall back in anim play.
	var se_nw := dir.x + dir.y
	var sw_ne := dir.y - dir.x
	var aa := absf(se_nw)
	var bb := absf(sw_ne)
	if absf(aa - bb) <= maxf(aa, bb) * 0.414:
		if absf(dir.x) >= absf(dir.y):
			return "e" if dir.x >= 0.0 else "w"
		return "s" if dir.y >= 0.0 else "n"
	if aa >= bb:
		return "se" if se_nw >= 0.0 else "nw"
	return "sw" if sw_ne >= 0.0 else "ne"


static func anim_fallbacks(dir: String) -> PackedStringArray:
	match dir:
		"n":
			return PackedStringArray(["n", "ne", "nw", "se"])
		"e":
			return PackedStringArray(["e", "se", "ne"])
		"s":
			return PackedStringArray(["s", "se", "sw"])
		"w":
			return PackedStringArray(["w", "sw", "nw"])
		"ne":
			return PackedStringArray(["ne", "n", "e", "se"])
		"nw":
			return PackedStringArray(["nw", "n", "w", "se"])
		"sw":
			return PackedStringArray(["sw", "s", "w", "se"])
		_:
			return PackedStringArray(["se", "s", "e"])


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
