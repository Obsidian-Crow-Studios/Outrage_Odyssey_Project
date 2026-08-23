class_name TileCatalog
extends RefCounted

## Pass 2 diner kit: floors/walls in tiles/, furniture in props/.

const SEARCH_DIRS := ["res://assets/tiles/", "res://assets/props/"]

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
	"booth_double_se": ["booth_double_se.png"],
	"booth_single_se": ["booth_single_se.png"],
	"table_empty": ["table_empty.png"],
	"table_condiments": ["table_condiments.png"],
	"chair_se": ["chair_se.png"],
	"stool": ["stool.png"],
	"counter_l_se": ["counter_l_se.png"],
	"counter_se": ["counter_se.png"],
	"register": ["register.png"],
	"hatch_se": ["hatch_se.png"],
	"trash": ["trash.png"],
	"glass": ["glass.png"],
	"plate": ["plate.png"],
	"cup": ["cup.png"],
	"menu_sign": ["menu_sign.png"],
	"plant": ["plant.png"],
}


static func texture(tile_id: String) -> Texture2D:
	var names: Array = FILES.get(tile_id, [tile_id + ".png"])
	for folder in SEARCH_DIRS:
		for filename in names:
			var path := folder + str(filename)
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				if tex:
					return tex
	return null


static func has_tile(tile_id: String) -> bool:
	return texture(tile_id) != null
