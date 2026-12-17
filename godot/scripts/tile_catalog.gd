class_name TileCatalog
extends RefCounted

## Pass 2 diner kit: floors/walls in tiles/, furniture in props/.

const SEARCH_DIRS := ["res://assets/tiles/diner/", "res://assets/tiles/", "res://assets/props/"]

const FILES := {
	"floor_a": ["floor_a.png", "temp_floor_a.png"],
	"floor_b": ["floor_b.png", "temp_floor_b.png"],
	"floor_dirty": ["floor_dirty.png"],
	"floor_mat": ["floor_mat.png"],
	"floor_sidewalk": ["floor_sidewalk.png"],
	"wall_sw": ["wall_sw_continuous.png", "wall_sw.png"],
	"wall_se": ["wall_se_continuous.png", "wall_se.png"],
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
	"glass": ["glass.png"],
	"plate": ["plate.png"],
	"cup": ["cup.png"],
	"menu_sign": ["menu_sign.png"],
	"plant": ["plant.png"],
	# 1:1 outburst swaps (same diamond as intact counterparts).
	"booth_double_broken": ["booth_double_broken.png"],
	"booth_single_broken": ["booth_single_broken.png"],
	"table_cracked": ["table_cracked.png"],
	"counter_l_broken": ["counter_l_broken.png"],
	"counter_broken": ["counter_broken.png"],
	"register_broken": ["register_broken.png"],
	"hatch_broken": ["hatch_broken.png"],
	"block_broken": ["block_broken.png"],
	# Extra outburst scatter — new silhouettes, do not replace intact cells.
	"table_toppled": ["diner_prop_table_toppled.png", "table_toppled.png"],
	"chair_fallen": ["diner_chair_tipped.png", "diner_prop_chair_tipped.png", "chair_fallen.png"],
	"stool_snapped": ["diner_prop_stool_snapped.png", "stool_snapped.png"],
	"glass_shatter": ["diner_prop_glass_shards.png", "diner_prop_glass_shatter.png", "glass_shatter.png"],
	"plate_spill": ["diner_prop_plate_spill.png", "plate_spill.png"],
	"cup_spill": ["diner_prop_cup_spilled.png", "diner_prop_cup_spill.png", "cup_spill.png"],
	"menu_flat": ["diner_prop_menu_flat.png", "menu_flat.png"],
	"plant_dumped": ["diner_prop_plant_toppled.png", "diner_prop_plant_dumped.png", "plant_dumped.png"],
	"trash": ["diner_prop_trash.png", "trash.png"],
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
	# class_name static calls can miss in --script; try bare filenames.
	for folder in SEARCH_DIRS:
		var fallback := folder + tile_id + ".png"
		if ResourceLoader.exists(fallback):
			return load(fallback) as Texture2D
	return null


static func has_tile(tile_id: String) -> bool:
	return texture(tile_id) != null
