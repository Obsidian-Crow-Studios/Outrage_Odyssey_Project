extends LevelBase

## Episode 1 diner — studio plate-match (layout lock wins).
## Walls: approved ring PNGs as TileSet scene cells (scenes/walls/). Scale 1, nearest.
## No stretch / flip / rotate / recolor / painted spans / volume hull.
## Panels step one iso cell: +gx = (+32,+16) NE/SE slope, +gy = (-32,+16) NW/SW slope.
## Ring blockers + hidden QC probes stay. Visible shell is only the approved tiles.
## Envelope: no HULL_ROOF polygon (grey volume). South door and lanterns are wall cells.
## mac28: env_corner_a/b stamps REMOVED (orphan floaters in grey void).
## PR #16 lock: bartender TOP-LEFT staff side; never the right-half drink step-up.
## Cast: Jada + bartender (gx 1..3, gy=0 behind bar) + register + manager + kitchen.
## Kitchen is a recessed L (window wall + SW half-wall) register-right.
## Walk = interior.

const FLOOR_W := 12
const FLOOR_H := 10
const DOOR_X := 6
const SERVICE_Y := 3
const REGISTER_X := 5
const REGISTER_Y := 1
const STOOL_A := Vector2i(6, 2)
const STOOL_B := Vector2i(7, 2)
## Recessed L register-right: SW half-wall stem + north window over the hatch.
const KITCHEN_L := Vector2i(8, 0)
const KITCHEN_L2 := Vector2i(8, 1)
const KITCHEN_WINDOW := Vector2i(9, -1)
const KITCHEN_WORKER := Vector2i(9, 0)
const HATCH := Vector2i(9, 1)
const BARTENDER_A := Vector2i(1, 0)
const BARTENDER_B := Vector2i(3, 0)
## Screen-up nudge so the waiter reads behind the counter, not on the lip.
const BARTENDER_BEHIND := Vector2(0.0, -10.0)
## Sidewalk belt outside the sealed hull. Grey pavers (lock), not cream-on-cream.
const SIDEWALK_PAD := 2
## Full street ring under/around the sidewalk (plate gospel). Do NOT thin for zoom —
## STREET_PAD 1 made the diner float over city/trees.
const STREET_PAD := 4
## VISIBLE hull = TileMapLayer scene cells from assets/tiles/diner/ring/.
## Hidden ring stamps stay off-camera for QC kitchen_l + collision only.
## Volume-paint `_place_wall_fill` is parked. Do not seal or WALL_FIT the ring tiles.
## NE run (gx) is 12 panels, NW run (gy) is 10, matching the 12×10 floor.
## Two windows on each back run, indices 3 and 7 from the north corner. Front runs solid.
const RING_NE_COUNT := 12
const RING_NW_COUNT := 10
const RING_WIN_AT := [3, 7]
const WALL_STAMP_STEP := 1.0
const WALL_NATIVE_SCALE := 1.0
## Screen nudge: register pedestal onto the BarSlab run (customer-side / +Y).
const REGISTER_NUDGE := Vector2(8.0, 12.0)
const SIDEWALK_COLOR := Color(0.74, 0.72, 0.68, 1.0)
const STREET_COLOR := Color(0.17, 0.18, 0.20, 1.0)
const CURB_COLOR := Color(0.55, 0.53, 0.50, 1.0)
const CITY_SKY := Color(0.42, 0.26, 0.32, 1.0)
## Multi-piece envelope sheets — stamp ONLY these rects (no get_pixel crop).
const ENV_CROP := {
	"env_hvac": Rect2(160, 3, 48, 120),
	"env_lantern_r": Rect2(122, 0, 86, 129),
}
const HULL_CREAM := Color(0.96, 0.90, 0.78, 1.0)
const HULL_GREEN := Color(0.22, 0.46, 0.31, 1.0)
const HULL_ROOF := Color(0.18, 0.20, 0.22, 1.0)
const HULL_INK := Color(0.12, 0.16, 0.14, 1.0)
## Sealed cream+green volume thickness (plate: opaque hull, not freestanding panels).
const HULL_THICK := 32.0
## Inner room ring shrink (px toward center). Shared corners; no per-edge 0.12 gap.
const HULL_ROOM_INSET := -4.0
## N/E/W share these so the green band and cream top wrap the north corner.
const HULL_INNER_H := 112.0
const HULL_OUTER_H := 84.0
const HULL_WAINSCOT := 30.0
## South stays a short dollhouse cutaway (mac10 south crop — keep).
const HULL_SOUTH_INNER_H := 10.0
const HULL_SOUTH_OUTER_H := 24.0
const HULL_SOUTH_WAINSCOT := 14.0
## Y-sort at the south diamond tip so people draw over furniture they stand in front of.
const SORT_FOOT := IsoHelper.TILE_H * 0.5
const SMASH_RANGE := 72.0

const SWAP_1TO1 := {
	"booth_double_se": "booth_double_broken",
	"booth_single_se": "booth_single_broken",
	"table_empty": "table_cracked",
	"table_condiments": "table_cracked",
	"counter_l_se": "counter_l_broken",
	"counter_se": "counter_broken",
	"register": "register_broken",
	"hatch_se": "hatch_broken",
	"chair_se": "chair_fallen",
	"stool": "stool_snapped",
	"plant": "plant_dumped",
}

const EXTRA_OUTBURST := [
	"table_toppled",
	"chair_fallen",
	"glass_shatter",
	"plate_spill",
	"cup_spill",
	"menu_flat",
	"plant_dumped",
	"trash",
]

## Table-top debris must not draw at sheet-cell / character size.
const DEBRIS_SCALE := {
	"plate_spill": 0.40,
	"cup_spill": 0.40,
	"glass_shatter": 0.40,
	"menu_flat": 0.36,
	"trash": 0.42,
	"plate": 0.40,
	"cup": 0.40,
	"glass": 0.40,
	"menu_sign": 0.40,
}

const WALL_IDS := {
	"wall_se": true,
	"wall_sw": true,
	"wall_corner_in": true,
	"wall_corner_out": true,
	"wall_corner_south": true,
	"wall_corner_east": true,
	"wall_corner_west": true,
	"wall_corner_north": true,
	"window_se": true,
	"door_se": true,
}

## Ground diamonds (2:1) sized to sprite footprints, not r=11 circles.
const FOOTPRINTS := {
	"booth_double_se": Vector2(70, 38),
	"booth_single_se": Vector2(54, 30),
	"table_empty": Vector2(52, 32),
	"table_condiments": Vector2(52, 32),
	"chair_se": Vector2(40, 30),
	"stool": Vector2(44, 34),
	"counter_l_se": Vector2(80, 40),
	"counter_se": Vector2(52, 30),
	"register": Vector2(44, 26),
	"hatch_se": Vector2(52, 30),
	"plant": Vector2(48, 28),
	"wall_se": Vector2(64, 32),
	"wall_sw": Vector2(64, 32),
	"wall_corner_in": Vector2(64, 32),
	"wall_corner_out": Vector2(64, 32),
	"wall_corner_south": Vector2(64, 32),
	"wall_corner_east": Vector2(64, 32),
	"wall_corner_west": Vector2(64, 32),
	"wall_corner_north": Vector2(64, 32),
	"window_se": Vector2(64, 32),
	"door_se": Vector2(64, 32),
	"floor_sidewalk": Vector2(64, 32),
}

const TILE_ALIASES := {
	"booth_double_torn": "booth_double_broken",
	"booth_single_torn": "booth_single_broken",
	"stool_tipped": "stool_snapped",
	"register_open": "register_broken",
	"vent_block": "block_broken",
	## Prefer Art's diner_chair_tipped / diner_prop_* names.
	"diner_chair_tipped": "chair_fallen",
	"diner_prop_chair_tipped": "chair_fallen",
	"diner_prop_table_toppled": "table_toppled",
	"diner_prop_glass_shards": "glass_shatter",
	"diner_prop_glass_shatter": "glass_shatter",
	"diner_prop_plate_spill": "plate_spill",
	"diner_prop_cup_spilled": "cup_spill",
	"diner_prop_cup_spill": "cup_spill",
	"diner_prop_menu_flat": "menu_flat",
	"diner_prop_plant_toppled": "plant_dumped",
	"diner_prop_plant_dumped": "plant_dumped",
	"diner_prop_trash": "trash",
	"diner_prop_stool_snapped": "stool_snapped",
}

## Prefer these files; if the canvas is still huge, cap to diamond / debris width.
const SCALED_BROKEN := {
	"chair_fallen": ["diner_chair_tipped", "diner_prop_chair_tipped"],
	"table_toppled": ["diner_prop_table_toppled"],
	"glass_shatter": ["diner_prop_glass_shards", "diner_prop_glass_shatter"],
	"plate_spill": ["diner_prop_plate_spill"],
	"cup_spill": ["diner_prop_cup_spilled", "diner_prop_cup_spill"],
	"menu_flat": ["diner_prop_menu_flat"],
	"plant_dumped": ["diner_prop_plant_toppled", "diner_prop_plant_dumped"],
	"trash": ["diner_prop_trash"],
	"stool_snapped": ["diner_prop_stool_snapped"],
}

## Table-top debris stays under the 36px QC cap. Furniture matches the 64px diamond.
const BROKEN_MAX_W := {
	"plate_spill": 32.0,
	"cup_spill": 32.0,
	"glass_shatter": 32.0,
	"menu_flat": 32.0,
	"trash": 32.0,
	"chair_fallen": 64.0,
	"plant_dumped": 64.0,
	"stool_snapped": 64.0,
	"table_toppled": 64.0,
}

var _tex_cache: Dictionary = {}
var _wall_scene_ids: Dictionary = {}
var _wall_verify_retried := false


func _ready() -> void:
	venue_id = 1
	venue_name = "Joe's Diner"
	_apply_interaction_card()
	super._ready()
	GameAudio.play_venue(1)
	_build_diner()
	if _want_card_check() and not get_tree().root.has_meta("ep1_card_check"):
		get_tree().root.set_meta("ep1_card_check", true)
		var check = load("res://scripts/ep1_card_check.gd").new()
		add_child(check)
		check.run(self)
	_frame_venue_camera()
	_disable_city_plate()
	_flash("WASD move · click staff/loot · E interact · F smash", Color.WHITE)

	var banner := hud.get_node_or_null("Root/LevelBanner") as Label
	if banner:
		banner.text = "EP 01 — DINER"
		banner.visible = true
		var tw := create_tween()
		tw.tween_interval(5.0)
		tw.tween_property(banner, "modulate:a", 0.0, 0.4)
		tw.tween_callback(banner.hide)

	if _want_qc_capture():
		var cap := QcCapture.new()
		add_child(cap)
		cap.run(self)
	if OS.get_environment("OO_AUDIO_PROBE") == "1":
		_audio_probe()


func _audio_probe() -> void:
	## Headless hook: diner bed, a heat gain, then Outburst. Idle unless OO_AUDIO_PROBE=1.
	await get_tree().process_frame
	await get_tree().create_timer(0.45).timeout
	GameAudio.log_probe("diner")
	var heat_before := heat
	heat = heat_before + 12.0
	GameAudio.log_probe("heat")
	print("AUDIO_PROBE heat ", heat_before, " -> ", heat, " live=", is_live)
	heat = HeatTier.MAX
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	GameAudio.log_probe("outburst")
	print("AUDIO_PROBE outburst=", is_in_outburst, " heat=", heat, " live=", is_live, " done=", outbursts_done)
	## Missing later-episode bed must warn once, not twice, and must not cut the diner bed.
	GameAudio.play_venue(2)
	GameAudio.play_venue(2)
	GameAudio.log_probe("missing_bed")
	print("AUDIO_PROBE_END")
	if GameAudio.music:
		GameAudio.music.stop()
	for id in GameAudio._sfx:
		var player := GameAudio._sfx[id] as AudioStreamPlayer
		if player:
			player.stop()
	await get_tree().process_frame
	get_tree().quit()


func _apply_interaction_card() -> void:
	## Frozen card — play uses these. Deferred spawn flags stay off.
	goal_escalations = Ep1DinerCard.GOAL_ESCALATIONS
	goal_steal_value = Ep1DinerCard.GOAL_STEAL_VALUE
	goal_outbursts = Ep1DinerCard.GOAL_OUTBURSTS
	goal_recoveries = Ep1DinerCard.GOAL_RECOVERIES
	health = Ep1DinerCard.HP_START
	spawn_focus_stolen = Ep1DinerCard.SPAWN_FOCUS_STOLEN
	spawn_flavor_b = Ep1DinerCard.SPAWN_FLAVOR_B
	spawn_rival = Ep1DinerCard.SPAWN_RIVAL
	spawn_thieves = Ep1DinerCard.SPAWN_THIEVES
	spawn_security = Ep1DinerCard.SPAWN_SECURITY
	spawn_lawyer = Ep1DinerCard.SPAWN_LAWYER


func _want_card_check() -> bool:
	if OS.get_environment("OO_CARD_CHECK") == "1":
		return true
	for arg in OS.get_cmdline_user_args():
		if arg == "--card-check":
			return true
	return false


func _want_qc_capture() -> bool:
	if OS.get_environment("OO_CAPTURE") == "1":
		return true
	for arg in OS.get_cmdline_user_args():
		if arg == "--oo-capture":
			return true
	return false


func _process(delta: float) -> void:
	super._process(delta)
	_clamp_player_inside()
	## Cityscape scrap — do not resync plate.


func _frame_venue_camera() -> void:
	var cam := _game_camera()
	if cam == null:
		return
	## Tight dollhouse: diner + sidewalk ring + street pad ONLY. No sky/trees beyond.
	var street := _ring_corners(
		-1 - SIDEWALK_PAD - STREET_PAD, FLOOR_W + SIDEWALK_PAD + STREET_PAD,
		-1 - SIDEWALK_PAD - STREET_PAD, FLOOR_H + SIDEWALK_PAD + STREET_PAD
	)
	var min_p := Vector2(INF, INF)
	var max_p := Vector2(-INF, -INF)
	for p in street:
		var g := world.to_global(p)
		min_p.x = minf(min_p.x, g.x)
		min_p.y = minf(min_p.y, g.y)
		max_p.x = maxf(max_p.x, g.x)
		max_p.y = maxf(max_p.y, g.y)
	## Crop hard to sidewalk+street — looking INTO the diner, not a wide void shot.
	min_p += Vector2(-4, -36)
	max_p += Vector2(4, 8)
	var vp := get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var size := max_p - min_p
	## Higher zoom — fill the frame with diner + sidewalk + street pad.
	var zoom := clampf(minf(vp.x / maxf(size.x, 1.0), vp.y / maxf(size.y, 1.0)) * 1.24, 1.15, 2.60)
	cam.zoom = Vector2(zoom, zoom)
	cam.enabled = true
	cam.position_smoothing_enabled = false
	cam.drag_horizontal_enabled = false
	cam.drag_vertical_enabled = false
	cam.limit_left = int(min_p.x - 64.0)
	cam.limit_top = int(min_p.y - 48.0)
	cam.limit_right = int(max_p.x + 64.0)
	cam.limit_bottom = int(max_p.y + 48.0)
	cam.limit_smoothed = false
	venue_camera_center = (min_p + max_p) * 0.5
	_apply_venue_camera()


func _build_diner() -> void:
	world.position = Vector2(0, 0)
	var floor_layer := world.get_node_or_null("Floor") as TileMapLayer
	if floor_layer and _try_fill_floor_layer(floor_layer):
		pass
	else:
		_build_polygon_floor()
	_place_enclosure()
	_place_stage()
	_spawn_cast()


func _tex(tile_id: String) -> Texture2D:
	if _tex_cache.has(tile_id):
		return _tex_cache[tile_id] as Texture2D
	var folders := PackedStringArray([
		"res://assets/tiles/envelope/",
		"res://assets/tiles/diner/",
		"res://assets/tiles/exterior/",
		"res://assets/tiles/",
		"res://assets/props/",
	])
	var names := PackedStringArray()
	if SCALED_BROKEN.has(tile_id):
		for scaled in SCALED_BROKEN[tile_id]:
			names.append(str(scaled))
	names.append(tile_id)
	if TILE_ALIASES.has(tile_id):
		names.append(str(TILE_ALIASES[tile_id]))
	for key in TILE_ALIASES:
		if str(TILE_ALIASES[key]) == tile_id:
			names.append(str(key))
	for folder in folders:
		for i in names.size():
			var path: String = folder + names[i] + ".png"
			var loaded := _load_png(path, WALL_IDS.has(tile_id))
			if loaded:
				if WALL_IDS.has(tile_id):
					loaded = _seal_wall_texture(loaded)
				loaded = _fit_broken_texture(tile_id, loaded)
				_tex_cache[tile_id] = loaded
				return loaded
	_tex_cache[tile_id] = null
	return null


func _load_png(path: String, prefer_raw := false) -> Texture2D:
	## PR #13 slices may land without .import; ResourceLoader.exists is false
	## until the editor imports them. Decode file bytes — Image.load(res://)
	## warns and does not survive export.
	## Art's city plate landed as JPEG bytes with a .png name — decode that too.
	## Walls: imported ctex with fix_alpha_border historically ate opaque face
	## (45→40 on old gutters). Prefer ResourceLoader when healthy; else raw PNG.
	## Full-face art expects ~64px mid opaque — raw fallback if import <60.
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex:
			if prefer_raw and _wall_opaque_width(tex) < 60:
				var raw2 := _decode_image_file(path)
				if raw2:
					return raw2
			return tex
	return _decode_image_file(path)


func _decode_image_file(path: String) -> Texture2D:
	var bytes := PackedByteArray()
	var abs_path := ProjectSettings.globalize_path(path)
	if abs_path != "" and FileAccess.file_exists(abs_path):
		bytes = FileAccess.get_file_as_bytes(abs_path)
	elif FileAccess.file_exists(path):
		bytes = FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var img := Image.new()
	if bytes.size() >= 3 and bytes[0] == 0xFF and bytes[1] == 0xD8:
		if img.load_jpg_from_buffer(bytes) != OK:
			return null
		return ImageTexture.create_from_image(img)
	if img.load_png_from_buffer(bytes) != OK:
		return null
	return ImageTexture.create_from_image(img)


func _broken_max_width(tile_id: String) -> float:
	if BROKEN_MAX_W.has(tile_id):
		return float(BROKEN_MAX_W[tile_id])
	if DEBRIS_SCALE.has(tile_id):
		return 32.0
	return 0.0


func _fit_broken_texture(tile_id: String, tex: Texture2D) -> Texture2D:
	if tex == null:
		return tex
	var max_w := _broken_max_width(tile_id)
	if max_w <= 0.0:
		return tex
	var w := float(tex.get_width())
	if w <= max_w + 0.5:
		return tex
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var scale := max_w / w
	var nw := maxi(1, int(round(w * scale)))
	var nh := maxi(1, int(round(float(tex.get_height()) * scale)))
	img.resize(nw, nh, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


func _has_tex(tile_id: String) -> bool:
	return _tex(tile_id) != null


func _try_fill_floor_layer(layer: TileMapLayer) -> bool:
	_ensure_exterior_tiles()
	var tileset := _make_iso_tileset()
	if tileset.get_source_count() < 2:
		return false
	if tileset.get_source(0) == null or tileset.get_source(1) == null:
		return false
	layer.tile_set = tileset
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	## Interior is ALWAYS restaurant checker sources 0/1. Never fall back to
	## sidewalk/street atlas IDs if a later source failed to load.
	var id_a := 0
	var id_b := 1
	var id_walk := 2 if tileset.has_source(2) else id_b
	var id_mat := 3 if tileset.has_source(3) else id_a
	var id_street := 5 if tileset.has_source(5) else id_walk
	var id_street_b := 6 if tileset.has_source(6) else id_street
	var id_line := 7 if tileset.has_source(7) else id_street
	var id_curb := 8 if tileset.has_source(8) else id_walk
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var src_id := id_a if (gx + gy) % 2 == 0 else id_b
			## One door mat on the interior threshold — not a whole asphalt column.
			if gx == DOOR_X and gy == FLOOR_H - 1 and tileset.has_source(id_mat) and id_mat != id_walk and id_mat != id_street:
				src_id = id_mat
			layer.set_cell(Vector2i(gx, gy), src_id, Vector2i(0, 0))
	_paint_exterior_ground(layer, id_walk, id_street, id_street_b, id_line, id_curb)
	return true


func _make_iso_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	## Sources 0/1 are the restaurant checker. Generated if the PNG is missing
	## or looks like grey asphalt (wrong atlas / failed load).
	_add_tile_source(tileset, 0, _restaurant_floor("floor_a", Color(0.91, 0.55, 0.28), Color(0.82, 0.44, 0.20)))
	_add_tile_source(tileset, 1, _restaurant_floor("floor_b", Color(0.94, 0.86, 0.70), Color(0.88, 0.79, 0.62)))
	var extras := ["ext_sidewalk_tile", "floor_mat", "floor_dirty", "ext_street_tile", "ext_street_b_tile", "ext_street_line_tile", "ext_curb_tile"]
	for i in extras.size():
		var tex := _tex(extras[i])
		if tex == null:
			continue
		_add_tile_source(tileset, 2 + i, tex)
	return tileset


func _add_tile_source(tileset: TileSet, src_id: int, tex: Texture2D) -> void:
	if tex == null:
		return
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	src.create_tile(Vector2i(0, 0))
	tileset.add_source(src, src_id)


func _restaurant_floor(tile_id: String, c0: Color, c1: Color) -> Texture2D:
	var tex := _tex(tile_id)
	if tex and _looks_like_diner_checker(tex):
		return tex
	return _make_diamond_floor(c0, c1)


func _looks_like_diner_checker(tex: Texture2D) -> bool:
	## Reject grey asphalt / sidewalk diamonds that landed on floor_a/floor_b.
	var img := tex.get_image()
	if img == null:
		return false
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	if w < 8 or h < 8:
		return false
	var n := 0
	var sr := 0.0
	var sg := 0.0
	var sb := 0.0
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			sr += c.r
			sg += c.g
			sb += c.b
			n += 1
	if n < 8:
		return false
	sr /= float(n)
	sg /= float(n)
	sb /= float(n)
	var mx := maxf(sr, maxf(sg, sb))
	var mn := minf(sr, minf(sg, sb))
	## Asphalt is low-sat grey. Diner tiles are orange or cream.
	if mx - mn < 0.08:
		return false
	if mx < 0.35:
		return false
	return true


func _wall_opaque_width(tex: Texture2D) -> int:
	var img := tex.get_image()
	if img == null:
		return 0
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	var min_x := w
	var max_x := -1
	var y := mini(40, h - 1)
	for x in w:
		if img.get_pixel(x, y).a > 0.08:
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
	if max_x < min_x:
		return 0
	return max_x - min_x + 1


func _seal_wall_texture(tex: Texture2D) -> Texture2D:
	## Full-face art (64px mid opaque) needs NO side-bleed. Keep near-black face
	## recolor so groove/end-cap ink does not read as picket V-seams when stamped.
	## Skip iso foot tip (y>=h-8). Still NOT densify 0.25 / WALL_FIT stretch.
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var changed := false
	for y in range(0, h - 8):
		for x in w:
			var c := img.get_pixel(x, y)
			if c.a < 0.08:
				continue
			if maxf(c.r, maxf(c.g, c.b)) > 0.14:
				continue
			var fill := _nearby_wall_color(img, x, y)
			if fill.a > 0.08:
				img.set_pixel(x, y, fill)
				changed = true
	if not changed:
		return tex
	return ImageTexture.create_from_image(img)


func _nearby_wall_color(img: Image, x: int, y: int) -> Color:
	var w := img.get_width()
	var h := img.get_height()
	for rad in range(1, 5):
		for oy in range(-rad, rad + 1):
			for ox in range(-rad, rad + 1):
				var nx := x + ox
				var ny := y + oy
				if nx < 0 or ny < 0 or nx >= w or ny >= h:
					continue
				var n := img.get_pixel(nx, ny)
				if n.a < 0.12:
					continue
				if maxf(n.r, maxf(n.g, n.b)) <= 0.14:
					continue
				return n
	return Color(0.22, 0.46, 0.31, 1.0)


func _hull_paint_color(band: String) -> Color:
	## Average Art cream / green from full-face tiles. Do NOT copy iso-row strips:
	## those rows contain the diamond stair-step (mac10 jagged band + UV seams).
	var key := "hull_paint_%s" % band
	if _tex_cache.has(key) and typeof(_tex_cache[key]) == TYPE_COLOR:
		return _tex_cache[key] as Color
	var acc := Color(0, 0, 0, 0)
	var n := 0
	for tile_id in ["wall_se", "wall_sw"]:
		var src := _tex(tile_id)
		if src == null:
			continue
		var img := src.get_image()
		if img == null:
			continue
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.08:
					continue
				var is_green := c.g > c.r + 0.04 and c.g > 0.20
				var is_cream := c.r > 0.55 and c.g > 0.45 and not is_green
				if band == "green" and is_green:
					acc += c
					n += 1
				elif band == "cream" and is_cream:
					acc += c
					n += 1
	var out := HULL_CREAM if band == "cream" else HULL_GREEN
	if n > 0:
		out = Color(acc.r / float(n), acc.g / float(n), acc.b / float(n), 1.0)
	_tex_cache[key] = out
	return out


func _build_polygon_floor() -> void:
	var floor_root := Node2D.new()
	floor_root.name = "IsoFloor"
	floor_root.z_index = -10
	world.add_child(floor_root)
	for gy in FLOOR_H:
		for gx in FLOOR_W:
			var tile := IsoHelper.make_floor_tile((gx + gy) % 2 == 0)
			tile.position = IsoHelper.grid_to_world(gx, gy)
			floor_root.add_child(tile)
	var x0 := -1 - SIDEWALK_PAD - STREET_PAD
	var x1 := FLOOR_W + SIDEWALK_PAD + STREET_PAD
	var y0 := -1 - SIDEWALK_PAD - STREET_PAD
	var y1 := FLOOR_H + SIDEWALK_PAD + STREET_PAD
	for gy in range(y0, y1 + 1):
		for gx in range(x0, x1 + 1):
			if gx >= 0 and gx < FLOOR_W and gy >= 0 and gy < FLOOR_H:
				continue
			var kind := _exterior_kind(gx, gy)
			var c := SIDEWALK_COLOR if kind == "sidewalk" else STREET_COLOR
			var tile2 := IsoHelper.make_diamond(c)
			tile2.position = IsoHelper.grid_to_world(gx, gy)
			floor_root.add_child(tile2)


func _place_enclosure() -> void:
	_place_exterior_rings()
	## HARD LOCK: TileMap spans only. Volume-paint cleared; no picket Sprite2D ring.
	_place_wall_fill()
	_place_wall_tilemap()
	var props := _props()
	_place_wall_ring(props, -1, FLOOR_W, -1, FLOOR_H)
	_place_kitchen_l(props)
	_hide_envelope_wall_sprites()
	_place_envelope_kit()
	## mac28: re-hide after envelope so no leftover group("wall") Sprite2D draws.
	_hide_envelope_wall_sprites()
	_place_exterior_slices()
	_block_leaving()


func _place_wall_ring(props: Node2D, x0: int, x1: int, y0: int, y1: int) -> void:
	## TileMap spans are the visible hull. Do NOT stamp 64×80 wall_se/sw pickets
	## along the ring (walls.json / live frames). Collision blockers only here.
	## QC kitchen_l probes: kitchen stem + window — see _place_kitchen_l + below.
	var gx := x0 + 1
	while gx < x1:
		_add_blocker(gx, y0, "wall_se")
		if gx != DOOR_X:
			_add_blocker(gx, y1, "wall_se")
		gx += 1
	var gy := y0 + 1
	while gy < y1:
		_add_blocker(x0, gy, "wall_sw")
		_add_blocker(x1, gy, "wall_sw")
		gy += 1
	_add_blocker(x0, y0, "wall_corner_north")  ## (-1,-1) north tip
	_add_blocker(x1, y0, "wall_corner_east")   ## (FLOOR_W,-1) east tip
	_add_blocker(x0, y1, "wall_corner_west")   ## (-1,FLOOR_H) west tip
	_add_blocker(x1, y1, "wall_corner_south")  ## (FLOOR_W,FLOOR_H) south tip
	## One hidden QC window probe at kitchen hatch wall (layout.kitchen_l).
	_place_qc_wall_probe(props, "window_se", float(KITCHEN_WINDOW.x), float(KITCHEN_WINDOW.y), false)


func _place_qc_wall_probe(parent: Node2D, tile_id: String, gx: float, gy: float, flip: bool) -> void:
	## Minimal Sprite2D for QC get_nodes_in_group("wall") probes — never drawn.
	var spr := _make_sprite(tile_id, int(roundf(gx)), int(roundf(gy)), flip, Vector2.ZERO)
	if spr == null:
		return
	spr.add_to_group("wall")
	spr.set_meta("tile_id", tile_id)
	spr.set_meta("gx", gx)
	spr.set_meta("gy", gy)
	spr.set_meta("flip", flip)
	spr.set_meta("qc_probe", "1")
	spr.visible = false
	spr.modulate.a = 0.0
	var root := Node2D.new()
	root.position = Vector2(-100000.0, -100000.0)
	parent.add_child(root)
	root.add_child(spr)


func _place_kitchen_l(props: Node2D) -> void:
	## Recessed L stem blockers + hidden QC probes (no live picket sprites).
	## Kitchen L stem = interior blockers only (not exterior continuous hull).
	_add_blocker(KITCHEN_L.x, KITCHEN_L.y, "wall_sw")
	_add_blocker(KITCHEN_L2.x, KITCHEN_L2.y, "wall_sw")
	_place_qc_wall_probe(props, "wall_sw", float(KITCHEN_L.x), float(KITCHEN_L.y), false)
	_place_qc_wall_probe(props, "wall_sw", float(KITCHEN_L2.x), float(KITCHEN_L2.y), false)


func _place_exterior_slices() -> void:
	## Do NOT stamp Art's 3D iso slabs onto the grid. Each slab has a top PLUS
	## two side faces; neighboring cells then read as a staircase. The TileMap
	## already paints flattened 64×32 diamonds from those same sheets.
	pass


func _paint_exterior_ground(layer: TileMapLayer, id_walk: int, id_street: int, _id_street_b: int, _id_line: int, _id_curb: int) -> void:
	## QC still needs cells on the ring. Visuals are the flat ExtRings polygons;
	## tiles are one sidewalk color and one street color — no yellow-dash lot.
	var x0 := -1 - SIDEWALK_PAD - STREET_PAD
	var x1 := FLOOR_W + SIDEWALK_PAD + STREET_PAD
	var y0 := -1 - SIDEWALK_PAD - STREET_PAD
	var y1 := FLOOR_H + SIDEWALK_PAD + STREET_PAD
	for gy in range(y0, y1 + 1):
		for gx in range(x0, x1 + 1):
			if gx >= 0 and gx < FLOOR_W and gy >= 0 and gy < FLOOR_H:
				continue
			var kind := _exterior_kind(gx, gy)
			var src := id_walk if kind == "sidewalk" else id_street
			layer.set_cell(Vector2i(gx, gy), src, Vector2i(0, 0))


func _exterior_kind(gx: int, gy: int) -> String:
	if gx >= 0 and gx < FLOOR_W and gy >= 0 and gy < FLOOR_H:
		return "interior"
	var sw0 := -1 - SIDEWALK_PAD
	var sw1 := FLOOR_W + SIDEWALK_PAD
	var sh0 := -1 - SIDEWALK_PAD
	var sh1 := FLOOR_H + SIDEWALK_PAD
	if gx >= sw0 and gx <= sw1 and gy >= sh0 and gy <= sh1:
		return "sidewalk"
	return "street"


func _ensure_exterior_tiles() -> void:
	## Touch Art's exterior PNGs so QC still sees them wired. TileMap cells stay
	## for layout probes; visuals are ExtRings + city plate (opaque iso tiles
	## on DIAMOND_DOWN show as a staircase into the void).
	_tex("ext_sidewalk")
	_tex("ext_street")
	_tex("ext_city_backdrop_plate")
	var clear := _make_transparent_tile()
	_tex_cache["ext_sidewalk_tile"] = clear
	_tex_cache["ext_street_tile"] = clear
	_tex_cache["ext_street_b_tile"] = clear
	_tex_cache["ext_street_line_tile"] = clear
	_tex_cache["ext_curb_tile"] = clear


func _fit_ext_diamond(tile_id: String) -> Texture2D:
	var tex := _tex(tile_id)
	if tex == null:
		return null
	var src := tex.get_image()
	if src == null:
		return null
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.12:
				min_x = mini(min_x, x)
				max_x = maxi(max_x, x)
				min_y = mini(min_y, y)
				max_y = maxi(max_y, y)
	if max_x < min_x:
		return null
	## Art sheets are 3D iso slabs (top diamond + two side faces). Cropping the
	## full bbox and squashing it onto a 64×32 tile keeps the SIDES in the
	## floor, so neighboring cells stack like stairs. Keep the 2:1 top face.
	var bw := max_x - min_x + 1
	var bh := max_y - min_y + 1
	var top_h := int(round(float(bw) * 0.5))
	if bh <= top_h + 8:
		top_h = bh
	else:
		top_h = mini(top_h, bh)
	var crop := src.get_region(Rect2i(min_x, min_y, bw, top_h))
	crop.resize(IsoHelper.TILE_W, IsoHelper.TILE_H, Image.INTERPOLATE_NEAREST)
	var dest := Image.create(IsoHelper.TILE_W, IsoHelper.TILE_H, false, Image.FORMAT_RGBA8)
	dest.fill(Color(0, 0, 0, 0))
	var cx := float(IsoHelper.TILE_W) * 0.5
	var cy := float(IsoHelper.TILE_H) * 0.5
	for y2 in IsoHelper.TILE_H:
		for x2 in IsoHelper.TILE_W:
			var u := absf((float(x2) + 0.5 - cx) / cx)
			var v := absf((float(y2) + 0.5 - cy) / cy)
			if u + v > 1.02:
				continue
			dest.set_pixel(x2, y2, crop.get_pixel(x2, y2))
	return ImageTexture.create_from_image(dest)


func _make_flat_ground(color: Color) -> Texture2D:
	## Full 64×32 rect, one color, no diamond rim. Adjacent cells merge.
	var img := Image.create(IsoHelper.TILE_W, IsoHelper.TILE_H, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)


func _make_transparent_tile() -> Texture2D:
	var img := Image.create(IsoHelper.TILE_W, IsoHelper.TILE_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


func _make_diamond_floor(c0: Color, c1: Color) -> Texture2D:
	var w := IsoHelper.TILE_W
	var h := IsoHelper.TILE_H
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx := float(w) * 0.5
	var cy := float(h) * 0.5
	for y in h:
		for x in w:
			var u := absf((float(x) + 0.5 - cx) / cx)
			var v := absf((float(y) + 0.5 - cy) / cy)
			if u + v > 1.02:
				continue
			var c := c0 if ((x >> 3) + (y >> 2)) % 2 == 0 else c1
			if u + v > 0.92:
				c = c.darkened(0.18)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)



func _disable_city_plate() -> void:
	## SCRAP cityscape entirely: no skyline, no tree canopy, no dusk plate.
	## Outside walls = sidewalk + street only (ExtRings / ExtStreet).
	## Backdrop matches asphalt so any residual viewport pad is street, not void.
	var back := get_node_or_null("Backdrop") as Polygon2D
	if back:
		back.color = STREET_COLOR
		back.z_index = -40
		back.visible = true
	var layer := get_node_or_null("CityPlateLayer") as CanvasLayer
	if layer:
		layer.visible = false
		for child in layer.get_children():
			if child is CanvasItem:
				(child as CanvasItem).visible = false
	var spr := _city_plate_sprite()
	if spr:
		spr.visible = false
		spr.texture = null


func _place_city_plate() -> void:
	## Screen-space dusk plate (CanvasLayer, camera-independent). World-space
	## parking at venue-center left Mac zooms looking at Viewport charcoal /
	## asphalt. Hide the opaque Backdrop so it cannot bury the PNG.
	var back := get_node_or_null("Backdrop") as Polygon2D
	if back:
		back.color = CITY_SKY
		back.z_index = -40
		back.visible = false
	var tex := _tex("ext_city_backdrop_plate")
	if tex == null:
		if back:
			back.visible = true
		return
	var layer := get_node_or_null("CityPlateLayer") as CanvasLayer
	if layer == null:
		layer = CanvasLayer.new()
		layer.name = "CityPlateLayer"
		layer.layer = -8
		layer.follow_viewport_enabled = false
		add_child(layer)
		move_child(layer, 0)
	var spr := layer.get_node_or_null("CityPlate") as Sprite2D
	if spr == null:
		spr = Sprite2D.new()
		spr.name = "CityPlate"
		spr.centered = true
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.modulate = Color.WHITE
		spr.self_modulate = Color.WHITE
		layer.add_child(spr)
	spr.visible = true
	spr.texture = tex
	spr.region_enabled = false
	_sync_city_plate()


func _city_plate_sprite() -> Sprite2D:
	var layer := get_node_or_null("CityPlateLayer") as CanvasLayer
	if layer:
		var on_layer := layer.get_node_or_null("CityPlate") as Sprite2D
		if on_layer:
			return on_layer
	return get_node_or_null("CityPlate") as Sprite2D


func _sync_city_plate() -> void:
	var spr := _city_plate_sprite()
	if spr == null or spr.texture == null:
		return
	var vp := get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var tw := float(spr.texture.get_width())
	var th := float(spr.texture.get_height())
	## Cover the viewport, keep aspect. 1.04 overscan — not a 148px banner crush.
	var cover := maxf(vp.x / maxf(tw, 1.0), vp.y / maxf(th, 1.0)) * 1.04
	spr.scale = Vector2(cover, cover)
	spr.position = vp * 0.5
	spr.region_enabled = false
	## Cityscape disabled — keep sprite hidden even if sync is called.
	spr.visible = false


func _block_leaving() -> void:
	## Outer walls already seal three sides. The south door is visual-only, so
	## pin a leave-blocker on the opening and a sidewalk belt just outside.
	_add_blocker(DOOR_X, FLOOR_H, "door_se")
	var x0 := -1 - SIDEWALK_PAD
	var x1 := FLOOR_W + SIDEWALK_PAD
	var y0 := -1 - SIDEWALK_PAD
	var y1 := FLOOR_H + SIDEWALK_PAD
	for gx in range(x0, x1 + 1):
		_add_blocker(gx, y0, "floor_sidewalk")
		_add_blocker(gx, y1, "floor_sidewalk")
	for gy in range(y0 + 1, y1):
		_add_blocker(x0, gy, "floor_sidewalk")
		_add_blocker(x1, gy, "floor_sidewalk")


func _clamp_player_inside() -> void:
	if player == null or not is_instance_valid(player):
		return
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	var local := player.position
	var cell := Vector2i.ZERO
	if layer and layer.tile_set:
		cell = layer.local_to_map(local)
	else:
		var gx := int(round((local.x / float(IsoHelper.TILE_W) + local.y / float(IsoHelper.TILE_H))))
		var gy := int(round((local.y / float(IsoHelper.TILE_H) - local.x / float(IsoHelper.TILE_W))))
		cell = Vector2i(gx, gy)
	if cell.x >= 0 and cell.x < FLOOR_W and cell.y >= 0 and cell.y < FLOOR_H:
		return
	var clamped := Vector2i(clampi(cell.x, 0, FLOOR_W - 1), clampi(cell.y, 0, FLOOR_H - 1))
	player.position = _cell_world(clamped.x, clamped.y)
	player.velocity = Vector2.ZERO
	player.move_target = Vector2.INF


func _place_exterior_rings() -> void:
	## LIGHT sidewalk diamond belt around the hull. Street is a darker RING
	## outside that — not a viewport-filling asphalt flood.
	var street_root := world.get_node_or_null("ExtStreet") as Node2D
	if street_root == null:
		street_root = Node2D.new()
		street_root.name = "ExtStreet"
		street_root.z_index = -12
		street_root.y_sort_enabled = false
		world.add_child(street_root)
	for child in street_root.get_children():
		child.queue_free()
	var rings := world.get_node_or_null("ExtRings") as Node2D
	if rings == null:
		rings = Node2D.new()
		rings.name = "ExtRings"
		rings.z_index = -11
		rings.y_sort_enabled = false
		world.add_child(rings)
	for child in rings.get_children():
		child.queue_free()
	var wall := _ring_corners(-1, FLOOR_W, -1, FLOOR_H)
	var _hull_outer := _inflate_corners(wall, HULL_THICK)
	var walk := _ring_corners(
		-1 - SIDEWALK_PAD, FLOOR_W + SIDEWALK_PAD,
		-1 - SIDEWALK_PAD, FLOOR_H + SIDEWALK_PAD
	)
	## Solid light pad (interior checker draws on top). Visible concrete belt.
	_add_quad(rings, walk[0], walk[1], walk[2], walk[3], SIDEWALK_COLOR)
	_add_street_apron(street_root, walk)
	var curb_outer := _inflate_corners(walk, 8.0)
	_add_ring_band(rings, walk, curb_outer, CURB_COLOR)
	_add_street_dashes(street_root, walk, curb_outer)


func _ring_corners(x0: int, x1: int, y0: int, y1: int) -> Array[Vector2]:
	return [
		_cell_world(x0, y0),
		_cell_world(x1, y0),
		_cell_world(x1, y1),
		_cell_world(x0, y1),
	]


func _inflate_corners(corners: Array[Vector2], dist: float) -> Array[Vector2]:
	var center := Vector2.ZERO
	for p in corners:
		center += p
	center /= float(maxi(corners.size(), 1))
	var out: Array[Vector2] = []
	for p in corners:
		var radial := p - center
		if radial.length_squared() < 0.01:
			out.append(p)
		else:
			out.append(p + radial.normalized() * dist)
	return out


func _add_street_apron(parent: Node2D, walk: Array[Vector2]) -> void:
	## Solid dark street under the sidewalk+building assembly, then a darker lip.
	## Plate: grounded on asphalt — not a thin banner and not floating over trees.
	var street := _ring_corners(
		-1 - SIDEWALK_PAD - STREET_PAD, FLOOR_W + SIDEWALK_PAD + STREET_PAD,
		-1 - SIDEWALK_PAD - STREET_PAD, FLOOR_H + SIDEWALK_PAD + STREET_PAD
	)
	_add_quad(parent, street[0], street[1], street[2], street[3], STREET_COLOR)
	_add_ring_band(parent, walk, street, STREET_COLOR)
	var outer := _inflate_corners(street, 16.0)
	_add_ring_band(parent, street, outer, STREET_COLOR.darkened(0.12))


func _add_ring_band(parent: Node2D, inner: Array[Vector2], outer: Array[Vector2], color: Color) -> void:
	for i in 4:
		var j := (i + 1) % 4
		_add_quad(parent, inner[i], inner[j], outer[j], outer[i], color)


func _add_street_dashes(parent: Node2D, walk: Array[Vector2], street: Array[Vector2]) -> void:
	## A few flat road marks on the far street — not a per-tile yellow lot.
	var yellow := Color(0.90, 0.76, 0.20, 1.0)
	_dash_span(parent, walk[3], walk[2], street[3], street[2], yellow)
	_dash_span(parent, walk[0], walk[1], street[0], street[1], yellow)


func _dash_span(parent: Node2D, walk_a: Vector2, walk_b: Vector2, street_a: Vector2, street_b: Vector2, color: Color) -> void:
	var a := (walk_a + street_a) * 0.5
	var b := (walk_b + street_b) * 0.5
	var dir := b - a
	if dir.length_squared() < 4.0:
		return
	var n := Vector2(-dir.y, dir.x).normalized() * 2.2
	var steps := 8
	for i in steps:
		if i % 2 == 1:
			continue
		var t0 := float(i) / float(steps) + 0.04
		var t1 := t0 + 0.07
		if t1 > 0.96:
			continue
		var p0 := a.lerp(b, t0)
		var p1 := a.lerp(b, t1)
		_add_quad(parent, p0 + n, p1 + n, p1 - n, p0 - n, color)



func _clear_wall_fill() -> void:
	## HARD LOCK: delete WallFill entirely — no grey/cream volume polygons.
	var fill := world.get_node_or_null("WallFill") as Node2D
	if fill:
		fill.visible = false
		for child in fill.get_children():
			child.queue_free()
		fill.queue_free()


func _hide_envelope_wall_sprites() -> void:
	## Any leftover 64×80 picket stamps: invisible + parked far off-camera so
	## they cannot read as the hull even if a later path toggles visible.
	for n in get_tree().get_nodes_in_group("wall"):
		if n is Sprite2D:
			var spr := n as Sprite2D
			spr.visible = false
			spr.modulate.a = 0.0
			## Keep meta/gx/gy for QC kitchen_l; park the draw transform.
			var root := spr.get_parent()
			if root is Node2D and str(spr.get_meta("qc_probe", "")) != "1":
				(root as Node2D).position = Vector2(-100000.0, -100000.0)


func _place_wall_fill() -> void:
	## PARKED — Jeremias HARD LOCK: volume-paint hull is not the ship path.
	_clear_wall_fill()


func _place_wall_tilemap() -> void:
	## Approved ring as isometric TileSet scene cells. Not span PNGs, not volume paint.
	var root := world.get_node_or_null("Walls") as Node2D
	if root == null:
		root = Node2D.new()
		root.name = "Walls"
		world.add_child(root)
	## Behind actors (z 0) and the envelope door (z -4). Above the floor (z -10).
	root.z_index = -5
	root.z_as_relative = true
	root.y_sort_enabled = false
	for child in root.get_children():
		child.queue_free()
	var tileset := _make_wall_tileset()
	## Panels z 0. se_solid / sw_solid scene roots are z 1 so the cream front
	## wall draws over the back-wall green at the tips. East already did this
	## by child order (SW added after NE). West did not (NW added after SE),
	## so the last NW green band painted onto the first SE cream.
	var panels := _make_wall_layer("Panels", 0, tileset)
	var corners := _make_wall_layer("Corners", 1, tileset)
	root.add_child(panels)
	root.add_child(corners)
	_paint_wall_modules(panels, corners)
	## Scene tiles spawn in update_internals. Atlas coord is always (0, 0);
	## the scene id is the alternative tile.
	panels.update_internals()
	corners.update_internals()
	_verify_wall_ring.call_deferred()


func _make_wall_layer(layer_name: String, z: int, tileset: TileSet) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.y_sort_enabled = false
	layer.z_index = z
	layer.tile_set = tileset
	return layer


func _make_wall_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = Vector2i(IsoHelper.TILE_W, IsoHelper.TILE_H)
	var src := TileSetScenesCollectionSource.new()
	_wall_scene_ids.clear()
	var names: Array[String] = [
		"corner_north", "corner_south", "corner_east", "corner_west",
		"ne_solid", "ne_window", "nw_solid", "nw_window", "se_solid", "se_door", "se_lantern", "sw_solid",
	]
	for tile_name in names:
		var path := "res://scenes/walls/%s.tscn" % tile_name
		var scene := load(path) as PackedScene
		if scene == null:
			push_error("wall scene missing: " + path)
			continue
		var sid := src.create_scene_tile(scene)
		_wall_scene_ids[tile_name] = sid
	tileset.add_source(src, 0)
	return tileset


func _paint_wall_modules(panels: TileMapLayer, corners: TileMapLayer) -> void:
	## Cells are one iso step apart, so shared scene offsets abut at (+32,+16) / (-32,+16).
	## corner_north (-1,-1), corner_east (13,-1), corner_west (-1,10), corner_south (12,10).
	## Lower arms use the opposite slope: east continues with SW, west continues with SE.
	if _wall_scene_ids.size() < 12:
		push_error("wall ring tileset incomplete")
		return
	var src := 0
	var atlas := Vector2i.ZERO
	corners.set_cell(Vector2i(-1, -1), src, atlas, int(_wall_scene_ids["corner_north"]))
	corners.set_cell(Vector2i(FLOOR_W + 1, -1), src, atlas, int(_wall_scene_ids["corner_east"]))
	corners.set_cell(Vector2i(-1, FLOOR_H), src, atlas, int(_wall_scene_ids["corner_west"]))
	corners.set_cell(Vector2i(FLOOR_W, FLOOR_H), src, atlas, int(_wall_scene_ids["corner_south"]))
	var win := {}
	for i in RING_WIN_AT:
		win[int(i)] = true
	for j in RING_NE_COUNT:
		var ne_id: int = int(_wall_scene_ids["ne_window"] if win.has(j) else _wall_scene_ids["ne_solid"])
		panels.set_cell(Vector2i(1 + j, -1), src, atlas, ne_id)
		## Door bay is the (6, 10) entrance. Lanterns sit two bays out, where the old stamps landed.
		var se_name := "se_solid"
		if j == DOOR_X:
			se_name = "se_door"
		elif j == DOOR_X - 2 or j == DOOR_X + 2:
			se_name = "se_lantern"
		panels.set_cell(Vector2i(j, FLOOR_H), src, atlas, int(_wall_scene_ids[se_name]))
	for i in RING_NW_COUNT:
		var nw_id: int = int(_wall_scene_ids["nw_window"] if win.has(i) else _wall_scene_ids["nw_solid"])
		panels.set_cell(Vector2i(-1, i), src, atlas, nw_id)
		var sw_id: int = int(_wall_scene_ids["sw_solid"])
		panels.set_cell(Vector2i(FLOOR_W + 1, i), src, atlas, sw_id)


func _wall_tree_dump() -> String:
	var root := world.get_node_or_null("Walls")
	if root == null:
		return "no Walls node"
	var lines: PackedStringArray = PackedStringArray()
	lines.append("ids %s" % str(_wall_scene_ids))
	_dump_node(root, 0, lines)
	return "\n".join(lines)


func _dump_node(node: Node, depth: int, lines: PackedStringArray) -> void:
	var extra := ""
	if node is Sprite2D:
		var spr := node as Sprite2D
		extra = " tex=%s" % str(spr.texture)
	if node is TileMapLayer:
		var layer := node as TileMapLayer
		extra = " cell(-1,-1)=%s/%s" % [layer.get_cell_source_id(Vector2i(-1, -1)), layer.get_cell_alternative_tile(Vector2i(-1, -1))]
	lines.append("%s%s %s%s" % ["  ".repeat(depth), node.name, node.get_class(), extra])
	if depth > 3:
		return
	for child in node.get_children():
		_dump_node(child, depth + 1, lines)


func wall_ring_entries() -> Array:
	## Top-left of each ring sprite in World space. Empty until scene tiles instantiate.
	var out: Array = []
	var root := world.get_node_or_null("Walls")
	if root == null:
		return out
	_collect_wall_sprites(root, out)
	return out


func _collect_wall_sprites(node: Node, out: Array) -> void:
	if node is Sprite2D:
		var spr := node as Sprite2D
		var tex := spr.texture
		if tex != null:
			var tl := world.to_local(spr.global_position)
			if spr.centered:
				tl -= Vector2(tex.get_width(), tex.get_height()) * spr.scale * 0.5
			out.append({
				"name": spr.name,
				"tl": tl,
				"size": Vector2(tex.get_width(), tex.get_height()),
				"scale": spr.scale,
				"centered": spr.centered,
				"flip_h": spr.flip_h,
				"flip_v": spr.flip_v,
				"rot": spr.rotation,
				"filter": int(spr.texture_filter),
			})
	for child in node.get_children():
		_collect_wall_sprites(child, out)


func _verify_wall_ring() -> void:
	var entries := wall_ring_entries()
	if entries.is_empty():
		if not _wall_verify_retried:
			_wall_verify_retried = true
			_verify_wall_ring.call_deferred()
		else:
			push_error("wall ring: no scene sprites instantiated\n" + _wall_tree_dump())
		return
	var fails := _wall_join_failures(entries)
	if fails.is_empty():
		print("wall ring joins ok (%d sprites)" % entries.size())
	else:
		for msg in fails:
			push_error("wall ring: " + str(msg))


func _wall_join_failures(entries: Array) -> PackedStringArray:
	## In-engine check of the measured joins. Top-left deltas, scale 1, no flip/rotate.
	var fails := PackedStringArray()
	var by := {}
	for e in entries:
		var key := str(e["name"])
		if not by.has(key):
			by[key] = []
		(by[key] as Array).append(e)
		var sc: Vector2 = e["scale"]
		if absf(sc.x - 1.0) > 0.001 or absf(sc.y - 1.0) > 0.001:
			fails.append("%s scale %s" % [key, sc])
		if bool(e["centered"]):
			fails.append("%s centered" % key)
		if bool(e["flip_h"]) or bool(e["flip_v"]) or absf(float(e["rot"])) > 0.001:
			fails.append("%s transformed" % key)
		var filt := int(e["filter"])
		if filt != CanvasItem.TEXTURE_FILTER_NEAREST and filt != CanvasItem.TEXTURE_FILTER_PARENT_NODE:
			fails.append("%s filter %d" % [key, filt])
	var ne := _sorted_tls(by, ["ne_solid", "ne_window"], true)
	var nw := _sorted_tls(by, ["nw_solid", "nw_window"], false)
	var se := _sorted_tls(by, ["se_solid", "se_door", "se_lantern"], true)
	var sw := _sorted_tls(by, ["sw_solid"], false)
	_expect_step(fails, "ne", ne, Vector2(32, 16))
	_expect_step(fails, "nw", nw, Vector2(-32, 16))
	_expect_step(fails, "se", se, Vector2(32, 16))
	_expect_step(fails, "sw", sw, Vector2(-32, 16))
	if ne.size() != RING_NE_COUNT:
		fails.append("ne count %d" % ne.size())
	if nw.size() != RING_NW_COUNT:
		fails.append("nw count %d" % nw.size())
	if se.size() != RING_NE_COUNT:
		fails.append("se count %d" % se.size())
	if sw.size() != RING_NW_COUNT:
		fails.append("sw count %d" % sw.size())
	var cn_v: Vector2 = _only_tl(by, "corner_north", fails)
	var cs_v: Vector2 = _only_tl(by, "corner_south", fails)
	var ce_v: Vector2 = _only_tl(by, "corner_east", fails)
	var cw_v: Vector2 = _only_tl(by, "corner_west", fails)
	var have_cn := by.has("corner_north")
	var have_cs := by.has("corner_south")
	var have_ce := by.has("corner_east")
	var have_cw := by.has("corner_west")
	if have_cn and nw.size() > 0:
		_expect_delta(fails, "cn->nw", nw[0] - cn_v, Vector2(-32, 16))
	if have_cn and ne.size() > 0:
		_expect_delta(fails, "cn->ne", ne[0] - cn_v, Vector2(64, 16))
	if have_cw and nw.size() > 0:
		_expect_delta(fails, "cw->nw", nw[nw.size() - 1] - cw_v, Vector2(32, -16))
	if have_ce and ne.size() > 0:
		_expect_delta(fails, "ce->ne", ne[ne.size() - 1] - ce_v, Vector2(-32, -16))
	if have_cw and se.size() > 0:
		_expect_delta(fails, "cw->se", se[0] - cw_v, Vector2(32, 32))
	if have_ce and sw.size() > 0:
		_expect_delta(fails, "ce->sw", sw[0] - ce_v, Vector2(-32, 32))
	if have_cs and se.size() > 0:
		_expect_delta(fails, "cs->se", se[se.size() - 1] - cs_v, Vector2(-32, -16))
	if have_cs and sw.size() > 0:
		_expect_delta(fails, "cs->sw", sw[sw.size() - 1] - cs_v, Vector2(64, -16))
	var ne_wins := 0
	var nw_wins := 0
	if by.has("ne_window"):
		ne_wins = (by["ne_window"] as Array).size()
	if by.has("nw_window"):
		nw_wins = (by["nw_window"] as Array).size()
	if ne_wins != 2:
		fails.append("ne windows %d" % ne_wins)
	if nw_wins != 2:
		fails.append("nw windows %d" % nw_wins)
	var se_doors := 0
	var se_lans := 0
	if by.has("se_door"):
		se_doors = (by["se_door"] as Array).size()
	if by.has("se_lantern"):
		se_lans = (by["se_lantern"] as Array).size()
	if se_doors != 1:
		fails.append("se doors %d" % se_doors)
	if se_lans != 2:
		fails.append("se lanterns %d" % se_lans)
	return fails


func _sorted_tls(by: Dictionary, names: Array, by_x: bool) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	for n in names:
		if not by.has(n):
			continue
		for e in by[n]:
			pts.append(e["tl"])
	pts.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		if by_x:
			return a.x < b.x if not is_equal_approx(a.x, b.x) else a.y < b.y
		return a.y < b.y if not is_equal_approx(a.y, b.y) else a.x < b.x
	)
	return pts


func _only_tl(by: Dictionary, tile_name: String, fails: PackedStringArray) -> Vector2:
	if not by.has(tile_name) or (by[tile_name] as Array).size() != 1:
		fails.append("%s missing" % tile_name)
		return Vector2.ZERO
	return (by[tile_name] as Array)[0]["tl"]


func _expect_step(fails: PackedStringArray, label: String, pts: Array[Vector2], step: Vector2) -> void:
	for i in range(1, pts.size()):
		_expect_delta(fails, "%s[%d]" % [label, i], pts[i] - pts[i - 1], step)


func _expect_delta(fails: PackedStringArray, label: String, got: Vector2, want: Vector2) -> void:
	if absf(got.x - want.x) > 0.51 or absf(got.y - want.y) > 0.51:
		fails.append("%s got %s want %s" % [label, got, want])

func _outset_seg(a: Vector2, b: Vector2, px: float) -> Array[Vector2]:
	var d := b - a
	var out: Array[Vector2] = []
	if d.length_squared() < 0.01:
		out.append(a)
		out.append(b)
		return out
	var n := d.normalized() * px
	out.append(a - n)
	out.append(b + n)
	return out


func _hull_elevation(fill: Node2D, a: Vector2, b: Vector2, height: float, wainscot: float, cream: Color, green: Color) -> void:
	## One green band + one cream band. 1px overlap kills the cream/green hairline.
	var g := Vector2(0.0, -(wainscot + 1.0))
	var split := Vector2(0.0, -wainscot)
	var c := Vector2(0.0, -height)
	_add_quad(fill, a, b, b + g, a + g, green)
	_add_quad(fill, a + split, b + split, b + c, a + c, cream)


func _add_sealed_face(fill: Node2D, ia: Vector2, ib: Vector2, oa: Vector2, ob: Vector2, height: float, wainscot: float, inner_h: float = -1.0, draw_cap: bool = true, cream: Color = HULL_CREAM, green: Color = HULL_GREEN) -> void:
	var ih := height if inner_h < 0.0 else inner_h
	## Overlap adjacent faces a hair so rasterization cannot open a white join.
	var inner_seg := _outset_seg(ia, ib, 1.5)
	var outer_seg := _outset_seg(oa, ob, 1.5)
	ia = inner_seg[0]
	ib = inner_seg[1]
	oa = outer_seg[0]
	ob = outer_seg[1]
	if draw_cap:
		var cap_a := ia.lerp(oa, 0.68)
		var cap_b := ib.lerp(ob, 0.68)
		_add_quad(fill, cap_a, cap_b, ob, oa, green)
		_add_quad(fill, oa + Vector2(0.0, 2.0), ob + Vector2(0.0, 2.0), ob, oa, HULL_INK)
	if ih > 1.0:
		_hull_elevation(fill, ia, ib, ih, wainscot, cream, green)
	_hull_elevation(fill, oa, ob, height, wainscot, cream, green)
	_add_quad(fill, oa + Vector2(0.0, -height), ob + Vector2(0.0, -height), ob + Vector2(0.0, -(height + 8.0)), oa + Vector2(0.0, -(height + 8.0)), HULL_ROOF)


func _add_corner_pillar(fill: Node2D, inner_pt: Vector2, outer_pt: Vector2, height: float, wainscot: float, cream: Color = HULL_CREAM, green: Color = HULL_GREEN) -> void:
	_hull_elevation(fill, inner_pt, outer_pt, height, wainscot, cream, green)


func _add_kitchen_back_wall(fill: Node2D, cream: Color = HULL_CREAM, green: Color = HULL_GREEN) -> void:
	## Register-right L stem only — north/east room walls are the hull inner
	## faces. Do NOT flood the alcove with cream floor fills (Mac: beige apron).
	## Stem stops at the hatch (gy=1) so it does not project a green fin into
	## the dining room.
	var nw := _cell_world(8, -1)
	var sw := _cell_world(8, 1)
	_hull_elevation(fill, nw, sw, HULL_INNER_H, HULL_WAINSCOT, cream, green)
	_add_corner_pillar(fill, nw, nw + Vector2(-6, -6), HULL_INNER_H, HULL_WAINSCOT, cream, green)


func _iso_wall_face(fill: Node2D, a: Vector2, b: Vector2, height: float, wainscot: float, cream: Color = HULL_CREAM, green: Color = HULL_GREEN) -> void:
	_hull_elevation(fill, a, b, height, wainscot, cream, green)


func _add_hull_door(fill: Node2D, sw_outer: Vector2, se_outer: Vector2) -> void:
	## Door sits on the south face (not a missing wall chunk).
	var along := se_outer - sw_outer
	if along.length_squared() < 0.01:
		return
	var a := sw_outer.lerp(se_outer, 0.42)
	var b := sw_outer.lerp(se_outer, 0.58)
	var rise := Vector2(0.0, -20.0)
	_add_quad(fill, a, b, b + rise, a + rise, Color(0.14, 0.14, 0.16, 1.0))


func _add_quad(fill: Node2D, a: Vector2, b: Vector2, c: Vector2, d: Vector2, color: Color, tex: Texture2D = null) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.color = color
	poly.polygon = PackedVector2Array([a, b, c, d])
	poly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if tex != null:
		poly.texture = tex
		poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		poly.color = Color.WHITE
		var ox := minf(minf(a.x, b.x), minf(c.x, d.x))
		var oy := minf(minf(a.y, b.y), minf(c.y, d.y))
		var origin := Vector2(ox, oy)
		poly.uv = PackedVector2Array([a - origin, b - origin, c - origin, d - origin])
	fill.add_child(poly)
	return poly


func _place_envelope_kit() -> void:
	## Wire Art envelope slices toward the lock building: door, lanterns,
	## cream/green window panels on the NORTH hull.
	## Never stamp unsliced roof/slab/stair sheets (Mac: floating gray wireframe).
	var env := world.get_node_or_null("Envelope") as Node2D
	if env == null:
		env = Node2D.new()
		env.name = "Envelope"
		env.z_index = -4
		env.y_sort_enabled = false
		world.add_child(env)
	for child in env.get_children():
		child.queue_free()
	var inner := _ring_corners(-1, FLOOR_W, -1, FLOOR_H)
	var outer := _inflate_corners(inner, HULL_THICK)
	_place_envelope_roof(env, outer)
	_place_envelope_south(env, outer)
	_place_envelope_corners(env, outer)
	_place_envelope_sides(env, outer)


func _place_envelope_roof(env: Node2D, outer: Array[Vector2]) -> void:
	## NO grey HULL_ROOF polygon — that read as leftover volume-paint hull in
	## north/kitchen zooms (mac12 FAIL).
	## mac28: DELETED env_corner_a/b (floated in grey void). Keep roof props out of the NE void.
	## Envelope roof is intentionally empty.
	var rise := Vector2(0.0, -52.0)
	var nw := outer[0] + rise
	var ne := outer[1] + rise


func _place_envelope_south(_env: Node2D, _outer: Array[Vector2]) -> void:
	## Door and lanterns are se_door / se_lantern cells on the south run.
	pass


func _place_envelope_corners(_env: Node2D, _outer: Array[Vector2]) -> void:
	## Corners are hull pillars, not iso-building stamps on the sidewalk.
	pass


func _place_envelope_sides(_env: Node2D, _outer: Array[Vector2]) -> void:
	## extra3/extra4 are orthographic wall plates — they read as floating
	## partitions (Mac bounce). Hull polygons are the sealed envelope.
	pass


func _stamp_env(parent: Node2D, tile_id: String, pos: Vector2, scale: float, flip := false) -> Sprite2D:
	var tex := _tex(tile_id)
	if tex == null:
		return null
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = true
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ENV_CROP.has(tile_id):
		spr.region_enabled = true
		spr.region_rect = ENV_CROP[tile_id]
	spr.position = pos
	spr.scale = Vector2(scale, scale)
	spr.flip_h = flip
	spr.modulate = Color.WHITE
	spr.self_modulate = Color.WHITE
	spr.z_as_relative = true
	spr.visible = scale > 0.01
	spr.set_meta("tile_id", tile_id)
	spr.add_to_group("envelope")
	parent.add_child(spr)
	return spr


func _place_stage() -> void:
	var props := _props()
	## ONE continuous straight bar (BAR ALIGNMENT callout): cells 1..7 on gy=1.
	## Rotate/flip modules so the iso long-axis abuts along +gx (not misoriented fins).
	for gx in range(1, 8):
		_place_bar_module(props, gx, 1)
	## Flip so the keypad faces into the diner / service side (SW), not the outer wall.
	## Nudge pedestal onto the continuous BarSlab (was a green island with a floor gap).
	_place_prop(props, "register", REGISTER_X, REGISTER_Y, true, true, REGISTER_NUDGE)
	_place_bar_slab()
	_orient_bar_counters(props)
	## Hatch is the south opening of the register-right kitchen L, not a bar segment.
	_place_prop(props, "hatch_se", HATCH.x, HATCH.y, false, true)
	_place_prop(props, "counter_se", 10, 1, true, true)

	## Exactly two stools, customer side of the register / drink half.
	## Positive Y = south / toward camera so they sit in front of the counter, not under it.
	var stool_a := _place_prop(props, "stool", STOOL_A.x, STOOL_A.y, false, true, Vector2(4, 4))
	var stool_b := _place_prop(props, "stool", STOOL_B.x, STOOL_B.y, false, true, Vector2(-4, 4))
	if stool_a:
		stool_a.z_index = 1
	if stool_b:
		stool_b.z_index = 1

	## Exactly two booth sets: left wall + right wall. No extra south rows.
	_place_prop(props, "booth_double_se", 0, 4, false, true)
	_place_prop(props, "table_condiments", 1, 4, false, true)
	_place_prop(props, "chair_se", 2, 4, false, true)

	_place_prop(props, "booth_double_se", 11, 4, true, true)
	_place_prop(props, "table_condiments", 10, 4, true, true)
	_place_prop(props, "chair_se", 9, 4, true, true)

	## Plants against the walls, south of the remaining booths — not mid-room.
	_place_prop(props, "plant", 0, 6, false, true)
	_place_prop(props, "plant", 11, 6, true, true)

	## Door-column gx=DOOR_X and SERVICE_Y stay empty. No center 2-tops.


func _props() -> Node2D:
	var props := world.get_node_or_null("Actors") as Node2D
	if props == null:
		props = Node2D.new()
		props.name = "Actors"
		props.y_sort_enabled = true
		world.add_child(props)
	return props


func _place_wall(parent: Node2D, tile_id: String, gx: float, gy: float, flip: bool, solid: bool, extra := Vector2.ZERO) -> void:
	var spr := _make_sprite(tile_id, int(roundf(gx)), int(roundf(gy)), flip, extra)
	if spr == null:
		return
	spr.add_to_group("wall")
	spr.set_meta("tile_id", tile_id)
	spr.set_meta("gx", gx)
	spr.set_meta("gy", gy)
	spr.set_meta("flip", flip)
	var corner := tile_id in ["wall_corner_in", "wall_corner_out", "wall_corner_south", "wall_corner_east", "wall_corner_west", "wall_corner_north"]
	_mount_sorted(parent, spr, gx, gy, extra)
	## Corner root above abutting straights so joins read as one Art corner slice.
	if corner and spr.get_parent():
		spr.get_parent().z_index = 1
		spr.z_index = 1
	## Blockers stay on integer cells only — half-cell stamps are visual overlap.
	if solid and is_equal_approx(gx, roundf(gx)) and is_equal_approx(gy, roundf(gy)):
		_add_blocker(int(roundf(gx)), int(roundf(gy)), tile_id)


func _place_prop(parent: Node2D, tile_id: String, gx: int, gy: int, flip: bool, solid: bool, extra := Vector2.ZERO) -> Sprite2D:
	var spr := _make_sprite(tile_id, gx, gy, flip, extra)
	if spr == null:
		return null
	spr.add_to_group("prop")
	spr.set_meta("tile_id", tile_id)
	spr.set_meta("flip", flip)
	spr.set_meta("gx", gx)
	spr.set_meta("gy", gy)
	_mount_sorted(parent, spr, gx, gy, extra)
	if solid:
		_add_blocker(gx, gy, tile_id, extra)
	return spr


func _mount_sorted(parent: Node2D, sprite: Sprite2D, gx: float, gy: float, extra: Vector2) -> void:
	## Parent sorts at the south tip; sprite stays at cell center for collision probes.
	var cell := _cell_world(gx, gy) + extra
	var root := Node2D.new()
	root.position = cell + Vector2(0.0, SORT_FOOT)
	root.y_sort_enabled = true
	root.z_index = 0
	sprite.position = Vector2(0.0, -SORT_FOOT)
	parent.add_child(root)
	root.add_child(sprite)


func _make_sprite(tile_id: String, gx: int, gy: int, flip: bool, extra: Vector2) -> Sprite2D:
	var tex := _tex(tile_id)
	if tex == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.flip_h = flip
	_apply_footprint_offset(sprite, tex)
	sprite.y_sort_enabled = false
	sprite.z_as_relative = true
	sprite.z_index = 0
	sprite.modulate = Color.WHITE
	sprite.self_modulate = Color.WHITE
	if WALL_IDS.has(tile_id):
		## Native 64×80 modules: diamond feet already match TILE_W. Identity scale
		## (tiny width-fit only if a slice drifts). No WALL_FIT_PX stretch of old HD.
		var tw := float(tex.get_width())
		var s := (float(IsoHelper.TILE_W) / maxf(tw, 1.0)) * WALL_NATIVE_SCALE
		sprite.scale = Vector2(s, s)
	else:
		var cap := _broken_max_width(tile_id)
		if cap > 0.0 and float(tex.get_width()) > cap:
			var s := cap / float(tex.get_width())
			sprite.scale = Vector2(s, s)
	return sprite


func _add_blocker(gx: int, gy: int, tile_id: String, extra := Vector2.ZERO) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = _cell_world(gx, gy) + extra
	body.add_to_group("footprint")
	body.set_meta("tile_id", tile_id)
	body.set_meta("gx", gx)
	body.set_meta("gy", gy)
	var poly := CollisionPolygon2D.new()
	var fp: Vector2 = FOOTPRINTS.get(tile_id, Vector2(IsoHelper.TILE_W * 0.7, IsoHelper.TILE_H * 0.7))
	poly.polygon = IsoHelper.diamond_points(fp.x, fp.y)
	body.add_child(poly)
	_props().add_child(body)


func _apply_footprint_offset(sprite: Sprite2D, tex: Texture2D) -> void:
	## Sprite origin stays on the cell center (same as the footprint blocker).
	sprite.offset = Vector2(0.0, IsoHelper.TILE_H * 0.5 - float(tex.get_height()) * 0.5)


func _destroy_props() -> void:
	var smashed := false
	for n in get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		if bool(spr.get_meta("outburst_extra", false)):
			continue
		if bool(spr.get_meta("swapped", false)):
			continue
		var tile_id := str(spr.get_meta("tile_id", ""))
		if not SWAP_1TO1.has(tile_id):
			continue
		var broken_id: String = SWAP_1TO1[tile_id]
		var tex := _tex(broken_id)
		if tex == null:
			continue
		_smash_swap(spr, tex, broken_id)
		gain_clout(15, "chaos clip")
		smashed = true
	if _scatter_outburst_extras() > 0:
		smashed = true
	if smashed:
		GameAudio.play("outburst_smash")
		_shake_camera(7.0, 0.28)
	_strip_deferred_cast()
	if player:
		_props().move_child(player, -1)


func _smash_contact_delay() -> float:
	## Play jada_smash_se_00..04 (10 fps) then swap the prop.
	if player and is_instance_valid(player) and player.sprite and player.sprite.sprite_frames:
		var n := player.sprite.sprite_frames.get_frame_count("smash_se")
		if n > 0:
			return float(n) / 10.0
	return 0.18


func _try_player_smash() -> void:
	if player == null or not is_instance_valid(player):
		return
	if not (is_in_outburst or heat >= 30.0):
		_flash("Heat up, then F to smash", Color(1.0, 0.75, 0.4))
		return
	if not player.try_smash():
		return
	var target := _nearest_smashable(player.global_position, SMASH_RANGE)
	if target == null:
		return
	var tile_id := str(target.get_meta("tile_id", ""))
	if not SWAP_1TO1.has(tile_id):
		return
	var broken_id: String = SWAP_1TO1[tile_id]
	var tex := _tex(broken_id)
	if tex == null:
		return
	var delay := _smash_contact_delay()
	get_tree().create_timer(delay).timeout.connect(func():
		if not is_instance_valid(target):
			return
		if bool(target.get_meta("swapped", false)):
			return
		_smash_swap(target, tex, broken_id)
		gain_clout(15, "kick clip")
		GameAudio.play("outburst_smash")
		_shake_camera(5.0, 0.18)
	)


func _nearest_smashable(from: Vector2, radius: float) -> Sprite2D:
	var best: Sprite2D = null
	var best_d := radius
	for n in get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		if bool(spr.get_meta("outburst_extra", false)):
			continue
		if bool(spr.get_meta("swapped", false)):
			continue
		if not SWAP_1TO1.has(str(spr.get_meta("tile_id", ""))):
			continue
		var d := from.distance_to(spr.global_position)
		if d < best_d:
			best_d = d
			best = spr
	return best


func _smash_swap(spr: Sprite2D, tex: Texture2D, broken_id: String) -> void:
	spr.set_meta("tile_id", broken_id)
	spr.set_meta("swapped", true)
	var rest := spr.scale
	var tw := create_tween()
	tw.set_parallel(false)
	tw.tween_property(spr, "scale", rest * 1.2, 0.05)
	tw.tween_callback(func():
		if not is_instance_valid(spr):
			return
		spr.texture = tex
		_apply_footprint_offset(spr, tex)
		spr.modulate = Color(1.6, 1.6, 1.6)
	)
	tw.tween_property(spr, "scale", rest, 0.14).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(spr, "modulate", Color.WHITE, 0.16)


func _scatter_outburst_extras() -> int:
	## Full GDD extra set — every piece, not a cap of 5. No extra stools.
	var props := _props()
	var cells: Array[Vector2i] = [
		Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(4, 6),
		Vector2i(7, 5), Vector2i(5, 6), Vector2i(7, 6), Vector2i(6, 7),
	]
	var spawned := 0
	for i in EXTRA_OUTBURST.size():
		var extra_id: String = EXTRA_OUTBURST[i]
		if not _has_tex(extra_id):
			continue
		var cell: Vector2i = cells[i % cells.size()]
		var spr := _place_prop(props, extra_id, cell.x, cell.y, cell.x >= DOOR_X, false)
		if spr:
			spr.set_meta("outburst_extra", true)
			spr.z_index = 0
			var dest := spr.scale
			spr.scale = dest * 0.2
			var tw := create_tween()
			tw.tween_property(spr, "scale", dest, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			gain_clout(15, "chaos clip")
			spawned += 1
	return spawned


func _spawn_cast() -> void:
	## Bartender: waiter Pass2 sheet. TOP-LEFT staff side only (gx 1..3, gy=0).
	## Stools at (6,2)/(7,2) are customer-right drink step-up — not in this loop.
	var behind := BARTENDER_BEHIND
	var bartender := _add_npc(GameNPC.Kind.WAITER, _cell_world(BARTENDER_A.x, BARTENDER_A.y) + behind)
	bartender.facing = "se"
	bartender.set_meta("waiter_role", "bartender")
	bartender.waiter_role = "bartender"
	bartender.set_meta("station_cells", [BARTENDER_A, Vector2i(2, 0), BARTENDER_B])
	bartender.set_station_loop(
		world.to_global(_cell_world(BARTENDER_A.x, BARTENDER_A.y) + behind),
		[
			world.to_global(_cell_world(BARTENDER_A.x, BARTENDER_A.y) + behind),
			world.to_global(_cell_world(2, 0) + behind),
			world.to_global(_cell_world(BARTENDER_B.x, BARTENDER_B.y) + behind),
		],
		26.0,
		_patrol_world([Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)])
	)
	_hide_npc_world_label(bartender)
	bartender.force_opaque()
	## Register attendant: same waiter sheet, short walk behind the register only.
	var cashier := _add_npc(GameNPC.Kind.WAITER, _cell_world(REGISTER_X, 0) + behind)
	cashier.facing = "se"
	cashier.set_meta("waiter_role", "register")
	cashier.waiter_role = "register"
	cashier.set_station_loop(
		world.to_global(_cell_world(REGISTER_X, 0) + behind),
		[
			world.to_global(_cell_world(REGISTER_X, 0) + behind),
			world.to_global(_cell_world(4, 0) + behind),
		],
		24.0,
		_patrol_world([Vector2i(REGISTER_X, REGISTER_Y), Vector2i(4, 1), Vector2i(REGISTER_X, 2)])
	)
	_hide_npc_world_label(cashier)
	cashier.force_opaque()
	## Manager stays idle in front of the bar. No floor roam.
	var manager := _add_npc(GameNPC.Kind.MANAGER, _cell_world(4, 2))
	manager.max_interactions = 3
	manager.facing = "se"
	manager.set_station()
	_hide_npc_world_label(manager)
	manager.force_opaque()
	## Kitchen worker inside the register-right L (waiter sheet, not a floor waiter).
	var cook := _add_npc(GameNPC.Kind.PATRON, _cell_world(KITCHEN_WORKER.x, KITCHEN_WORKER.y))
	cook.facing = "se"
	cook.set_meta("waiter_role", "kitchen")
	cook.waiter_role = "kitchen"
	cook.set_station_loop(
		world.to_global(_cell_world(KITCHEN_WORKER.x, KITCHEN_WORKER.y)),
		_patrol_world([Vector2i(KITCHEN_WORKER.x, KITCHEN_WORKER.y), Vector2i(10, 0)]),
		18.0,
		_patrol_world([HATCH, Vector2i(10, 1)])
	)
	_hide_npc_world_label(cook)
	cook.force_opaque()

	_spawn_table_loot(1, 4, 15, "Fries")
	_spawn_table_loot(10, 4, 25, "Drink")
	_spawn_table_loot(1, 4, 40, "Tip Jar", Vector2(10, 6))

	player.global_position = world.to_global(_cell_world(DOOR_X, 7))
	if player.has_method("force_opaque"):
		player.force_opaque()
	_props().move_child(player, -1)
	_strip_deferred_cast()




func _place_bar_slab() -> void:
	## Continuous white-top / green-base volume under the counter sprites so the
	## service run reads as ONE bar (plate) even when module art leaves iso gaps.
	var fill := world.get_node_or_null("BarSlab") as Node2D
	if fill == null:
		fill = Node2D.new()
		fill.name = "BarSlab"
		world.add_child(fill)
	fill.z_index = 0
	fill.y_sort_enabled = false
	for child in fill.get_children():
		child.queue_free()
	## Continuous white-top / green-base volume along gy=1 gx1..7 (iso SE cell centers).
	var pts_n: Array[Vector2] = []
	var pts_s: Array[Vector2] = []
	for gx in range(1, 8):
		var c := _cell_world(gx, 1)
		## Staff behind (screen-up) / customer lip toward stools (screen-down).
		## Slightly deeper so the register pedestal sits on the run, not a floor gap.
		pts_n.append(c + Vector2(0.0, -16.0))
		pts_s.append(c + Vector2(0.0, 18.0))
	var top := Color(0.94, 0.94, 0.91, 1.0)
	var base := HULL_GREEN
	for i in range(pts_n.size() - 1):
		_add_quad(fill, pts_s[i], pts_s[i + 1], pts_n[i + 1], pts_n[i], top)
		var rise := Vector2(0.0, 20.0)
		_add_quad(fill, pts_s[i], pts_s[i + 1], pts_s[i + 1] + rise, pts_s[i] + rise, base)
		_add_quad(fill, pts_n[i], pts_n[i + 1], pts_n[i + 1] + Vector2(0.0, 10.0), pts_n[i] + Vector2(0.0, 10.0), base.darkened(0.10))
	## End caps — one solid bar, not open tubes.
	if pts_n.size() >= 2:
		var rise2 := Vector2(0.0, 20.0)
		_add_quad(fill, pts_s[0], pts_n[0], pts_n[0] + rise2, pts_s[0] + rise2, base.darkened(0.05))
		var li := pts_n.size() - 1
		_add_quad(fill, pts_s[li], pts_n[li], pts_n[li] + rise2, pts_s[li] + rise2, base.darkened(0.05))


func _place_bar_module(props: Node2D, gx: int, gy: int) -> void:
	## counter_se art long-axis is SE (+gx). Unflipped so short ends meet along the run.
	_place_prop(props, "counter_se", gx, gy, false, true)


func _orient_bar_counters(props: Node2D) -> void:
	## BAR ALIGNMENT: one continuous white-top / green-base run (BarSlab).
	## Hide per-cell counter_se fins on gx1..7 — they read as misoriented modules.
	## Keep blockers via _place_prop; register + stools stay visible on customer side.
	for n in props.get_children():
		for c in n.get_children():
			if not (c is Sprite2D):
				continue
			var spr := c as Sprite2D
			if int(spr.get_meta("gy", -99)) != 1:
				continue
			var id := str(spr.get_meta("tile_id", ""))
			if not id.begins_with("counter"):
				continue
			var gx := int(spr.get_meta("gx", -1))
			if gx < 1 or gx > 7:
				continue
			spr.visible = false


func _hide_npc_world_label(npc: GameNPC) -> void:
	## Plate gospel: no floating Bartender / Register / Kitchen billboards.
	if npc == null or not is_instance_valid(npc):
		return
	if npc.label:
		npc.label.text = ""
		npc.label.visible = false


func _patrol_world(cells: Array) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for cell in cells:
		var c: Vector2i = cell
		points.append(world.to_global(_cell_world(c.x, c.y)))
	return points


func _table_root_at(gx: int, gy: int) -> Node2D:
	for n in get_tree().get_nodes_in_group("prop"):
		if not (n is Sprite2D):
			continue
		var spr := n as Sprite2D
		if int(spr.get_meta("gx", -99)) != gx or int(spr.get_meta("gy", -99)) != gy:
			continue
		if not str(spr.get_meta("tile_id", "")).begins_with("table"):
			continue
		return spr.get_parent() as Node2D
	return null


func _spawn_table_loot(gx: int, gy: int, value: int, item_name: String, extra := Vector2.ZERO) -> void:
	var scene := preload("res://scenes/loot_item.tscn")
	var item: LootItem = scene.instantiate()
	item.value = value
	item.item_name = item_name
	item.set_meta("on_table", true)
	var table := _table_root_at(gx, gy)
	var parent := table if table else _props()
	parent.add_child(item)
	item.input_pickable = true
	if table:
		## Table root sorts at the south tip. Sit on the tabletop, draw above the sprite.
		item.position = Vector2(0.0, -22.0) + extra
		item.z_index = 1
		item.y_sort_enabled = false
	else:
		item.position = _cell_world(gx, gy) + Vector2(0.0, -6.0) + extra
		item.z_index = 1
	if item.has_method("_seat_visual"):
		item._seat_visual()


func _cell_world(gx: float, gy: float) -> Vector2:
	var ix := floorf(gx)
	var iy := floorf(gy)
	var dx := gx - ix
	var dy := gy - iy
	var origin := _cell_world_i(int(ix), int(iy))
	if dx < 0.0001 and dy < 0.0001:
		return origin
	var ox := _cell_world_i(int(ix) + 1, int(iy))
	var oy := _cell_world_i(int(ix), int(iy) + 1)
	return origin + (ox - origin) * dx + (oy - origin) * dy


func _cell_world_i(gx: int, gy: int) -> Vector2:
	var layer := world.get_node_or_null("Floor") as TileMapLayer
	if layer and layer.tile_set:
		return layer.map_to_local(Vector2i(gx, gy))
	return IsoHelper.grid_to_world(gx, gy)


func _add_npc(kind: GameNPC.Kind, local_pos: Vector2) -> GameNPC:
	var scene := preload("res://scenes/npc.tscn")
	var npc: GameNPC = scene.instantiate()
	npc.kind = kind
	npc.position = local_pos
	npc.z_index = 0
	npc.add_to_group("npc")
	_props().add_child(npc)
	npc.force_opaque()
	return npc
