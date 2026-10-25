class_name IsoHelper
extends RefCounted

## Pass 2 camera lock: diamond footprint, 45° / 2:1 iso.
## Do not flatten facing back to Pass 1 cardinals (S/E/W/N).
const TILE_W := 64
const TILE_H := 32
## Pass 2 lock used 4-dir. Art 8-dir (N/NE/E/SE/S/SW/W/NW) is preferred when files exist.
const FACINGS := ["sw", "se", "ne", "nw"]
const FACINGS_8 := ["n", "ne", "e", "se", "s", "sw", "w", "nw"]


## Screen direction each facing walks. Diagonals are the 45° keyboard
## diagonals the walk art faces (NE = up+right), not the 2:1 tile edges.
## A tile step that changes only gx or only gy is Vector2(±2, ±1): about
## 26.6° off the screen axis, which reads as East/North while the NE/SE
## sprite faces ~45°. See WALK_LOCK.md.
const SCREEN_FACING_VECTORS := {
	"e": Vector2(1, 0),
	"ne": Vector2(1, -1),
	"n": Vector2(0, -1),
	"nw": Vector2(-1, -1),
	"w": Vector2(-1, 0),
	"sw": Vector2(-1, 1),
	"s": Vector2(0, 1),
	"se": Vector2(1, 1),
}
## Drawn diagonals only match the sprite this close to the screen diagonal.
## The 2:1 tile step sits ~18.4° off that diagonal, so it stays a cardinal.
const DIAGONAL_HALF_RAD := 0.2617994 # 15 degrees


static func facing_from_vector(dir: Vector2) -> String:
	if dir == Vector2.ZERO:
		return "se"
	var ang := dir.angle()
	var best := "e"
	var best_d := PI
	for facing: String in SCREEN_FACING_VECTORS:
		var vec: Vector2 = SCREEN_FACING_VECTORS[facing]
		var d := absf(angle_difference(ang, vec.angle()))
		if d < best_d:
			best = facing
			best_d = d
	if is_diagonal_facing(best) and best_d > DIAGONAL_HALF_RAD:
		best = "e"
		best_d = PI
		for facing: String in ["e", "n", "w", "s"]:
			var vec: Vector2 = SCREEN_FACING_VECTORS[facing]
			var d := absf(angle_difference(ang, vec.angle()))
			if d < best_d:
				best = facing
				best_d = d
	return best


static func travel_vector(facing: String) -> Vector2:
	return SCREEN_FACING_VECTORS.get(facing, Vector2(1, 1))


static func is_diagonal_facing(facing: String) -> bool:
	return facing == "ne" or facing == "nw" or facing == "se" or facing == "sw"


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
	var c := Color(0.91, 0.55, 0.28) if checker else Color(0.94, 0.86, 0.70)
	var poly := make_diamond(c)
	# Subtle outline via darker twin underneath
	return poly
