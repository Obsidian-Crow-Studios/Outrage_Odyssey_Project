class_name TileCatalog
extends RefCounted

## Pass 2 diner tiles. Floors + walls are shipped.
## Furniture ids stay for later — do not place them until approved.

const TILE_DIR := "res://assets/tiles/"

const FILES := {
	"floor_a": ["floor_a.png", "temp_floor_a.png"],
	"floor_b": ["floor_b.png", "temp_floor_b.png"],
	"floor_dirty": ["floor_dirty.png"],
	"floor_mat": ["floor_mat.png"],
	"floor_sidewalk": ["floor_sidewalk.png"],
	"wall_sw": ["wall_sw.png"],
	"wall_se": ["wall_se.png"],
	"wall_corner_in": ["wall_corner_in.png"],
	"wall_corner_out": ["wall_corner_out.png"],
	"door_se": ["door_se.png"],
	"window_se": ["window_se.png"],
	# Not approved — catalog only, diner must not place these yet.
	"booth_left": ["booth_left.png"],
	"booth_right": ["booth_right.png"],
	"booth_table": ["booth_table.png"],
	"table": ["table.png"],
	"chair": ["chair.png"],
	"counter": ["counter.png"],
	"register": ["register.png"],
}


static func texture(tile_id: String) -> Texture2D:
	for filename in FILES.get(tile_id, [tile_id + ".png"]):
		var path := TILE_DIR + str(filename)
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex:
				return tex
	return null


static func has_tile(tile_id: String) -> bool:
	return texture(tile_id) != null
