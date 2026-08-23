class_name TileCatalog
extends RefCounted

## Drop-in tile paths. Pass 2 (2:1 diamond) sheets replace TEMP bitmaps.
## Prefer an unprefixed name (floor_a.png) when the approved tile exists.
## Do not import Pass 1 ortho/HD tiles as the ship look.

const TILE_DIR := "res://assets/tiles/"

## Logical tile id -> filenames to try, first hit wins.
const FILES := {
	"floor_a": ["floor_a.png", "temp_floor_a.png"],
	"floor_b": ["floor_b.png", "temp_floor_b.png"],
	"floor_dirty": ["floor_dirty.png"],
	"floor_mat": ["floor_mat.png"],
	"floor_sidewalk": ["floor_sidewalk.png"],
	"wall_center": ["wall_center.png"],
	"wall_left": ["wall_left.png"],
	"wall_right": ["wall_right.png"],
	"door": ["door.png"],
	"window": ["window.png"],
	"booth_left": ["booth_left.png"],
	"booth_right": ["booth_right.png"],
	"booth_table": ["booth_table.png"],
	"table": ["table.png"],
	"chair": ["chair.png"],
	"counter": ["counter.png"],
	"counter_end": ["counter_end.png"],
	"register": ["register.png"],
	"stool": ["stool.png"],
	"plant": ["plant.png"],
	"open_sign": ["open_sign.png"],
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
