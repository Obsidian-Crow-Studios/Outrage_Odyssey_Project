#!/usr/bin/env python3
"""Patch diner_level.gd for Jeremias bounce: real walls, no cityscape, tight cam, bar rotate."""
from pathlib import Path
import sys
import re

path = Path(sys.argv[1] if len(sys.argv) > 1 else "godot/scripts/diner_level.gd")
text = path.read_text()
orig = text

# --- A) Walls: restore sprite ring, kill WallFill as visible, no hide ---

old_enclosure = '''func _place_enclosure() -> void:
	_place_exterior_rings()
	_place_wall_fill()
	var props := _props()
	## One outer ring, snapped to the iso grid. Per-face world nudges put the
	## SE corner on three planes (folded paper). Extra=ZERO keeps each face
	## collinear and the four corners as shared joints.
	_place_wall_ring(props, -1, FLOOR_W, -1, FLOOR_H)
	_place_kitchen_l(props)
	_hide_envelope_wall_sprites()
	_place_envelope_kit()
	_place_exterior_slices()
	_block_leaving()'''

new_enclosure = '''func _place_enclosure() -> void:
	_place_exterior_rings()
	## Real wall sprites are the visible envelope (gospel slices). Do NOT draw
	## polygon WallFill as the hull — Jeremias bounce: walls must look like walls.
	_clear_wall_fill()
	var props := _props()
	## One outer ring of cream+green iso wall tiles (wall_se / wall_sw).
	_place_wall_ring(props, -1, FLOOR_W, -1, FLOOR_H)
	_place_kitchen_l(props)
	## Keep wall sprites visible — never call _hide_envelope_wall_sprites().
	_place_envelope_kit()
	_place_exterior_slices()
	_block_leaving()'''

if old_enclosure not in text:
    raise SystemExit("FAILED: _place_enclosure block not found")
text = text.replace(old_enclosure, new_enclosure)

old_ring = '''func _place_wall_ring(props: Node2D, x0: int, x1: int, y0: int, y1: int) -> void:
	## Art lock: wall_se sits on the NE edge (+gx); wall_sw on the NW edge (+gy).
	## Stamping those 3D panels on every ring cell is what reads as a zigzag of
	## freestanding partitions. The thick hull is the sealed envelope; only
	## corners / windows / door stay as sprites.
	## Corners are hull geometry — extra corner sprites read as leftover partitions.
	for gx in range(x0 + 1, x1):
		if gx in [3, KITCHEN_WINDOW.x]:
			_place_wall(props, "window_se", gx, y0, false, true)
		else:
			_add_blocker(gx, y0, "wall_se")
	_add_blocker(x0, y0, "wall_corner_in")
	_add_blocker(x1, y0, "wall_corner_in")
	for gy in range(y0 + 1, y1):
		_add_blocker(x0, gy, "wall_sw")
		_add_blocker(x1, gy, "wall_sw")
	for gx2 in range(x0 + 1, x1):
		if gx2 == DOOR_X:
			_place_wall(props, "door_se", gx2, y1, false, false)
		else:
			_add_blocker(gx2, y1, "wall_se")
	_add_blocker(x0, y1, "wall_corner_out")
	_add_blocker(x1, y1, "wall_corner_out")'''

new_ring = '''func _place_wall_ring(props: Node2D, x0: int, x1: int, y0: int, y1: int) -> void:
	## Gospel slices: wall_se on NE edge (+gx); wall_sw on NW edge (+gy).
	## Stamp REAL cream+green iso panels on every ring cell (not polygon fills).
	_place_wall(props, "wall_corner_in", x0, y0, false, true)
	_place_wall(props, "wall_corner_in", x1, y0, true, true)
	for gx in range(x0 + 1, x1):
		if gx in [3, KITCHEN_WINDOW.x]:
			_place_wall(props, "window_se", gx, y0, false, true)
		else:
			_place_wall(props, "wall_se", gx, y0, false, true)
	for gy in range(y0 + 1, y1):
		_place_wall(props, "wall_sw", x0, gy, false, true)
		_place_wall(props, "wall_sw", x1, gy, true, true)
	for gx2 in range(x0 + 1, x1):
		if gx2 == DOOR_X:
			_place_wall(props, "door_se", gx2, y1, false, false)
		else:
			_place_wall(props, "wall_se", gx2, y1, false, true)
	_place_wall(props, "wall_corner_out", x0, y1, false, true)
	_place_wall(props, "wall_corner_out", x1, y1, true, true)'''

if old_ring not in text:
    raise SystemExit("FAILED: _place_wall_ring block not found")
text = text.replace(old_ring, new_ring)

# Scale gospel wall slices (~194x273) down onto the 64x32 diamond.
old_make_wall_scale = '''	if WALL_IDS.has(tile_id):
		## Native 64×80 on the 64×32 diamond. Overscale made neighboring
		## pillars miss their joints and read as folded-paper steps.
		sprite.scale = Vector2(1.0, 1.0)'''

new_make_wall_scale = '''	if WALL_IDS.has(tile_id):
		## Gospel slices are ~180–220px wide; fit long face to one iso cell (~64).
		var tw := float(tex.get_width())
		var s := 64.0 / maxf(tw, 1.0)
		## Slightly taller read so cream+green panels feel like walls, not chips.
		sprite.scale = Vector2(s * 1.05, s * 1.08)'''

if old_make_wall_scale not in text:
    raise SystemExit("FAILED: wall scale block not found")
text = text.replace(old_make_wall_scale, new_make_wall_scale)

# Add _clear_wall_fill near _hide_envelope / _place_wall_fill
if "func _clear_wall_fill()" not in text:
    clear_fn = '''
func _clear_wall_fill() -> void:
	## Remove / hide polygon WallFill so only real wall sprites read as the hull.
	var fill := world.get_node_or_null("WallFill") as Node2D
	if fill:
		for child in fill.get_children():
			child.queue_free()
		fill.visible = false


'''
    text = text.replace("func _hide_envelope_wall_sprites() -> void:", clear_fn + "func _hide_envelope_wall_sprites() -> void:")

# --- B) Cityscape: disable completely ---

old_ready_city = '''	_frame_venue_camera()
	_place_city_plate()'''

new_ready_city = '''	_frame_venue_camera()
	_disable_city_plate()'''

if old_ready_city not in text:
    raise SystemExit("FAILED: ready city call not found")
text = text.replace(old_ready_city, new_ready_city)

old_process = '''	_clamp_player_inside()
	_sync_city_plate()'''

new_process = '''	_clamp_player_inside()
	## Cityscape scrap — do not resync plate.'''

if old_process not in text:
    raise SystemExit("FAILED: process city sync not found")
text = text.replace(old_process, new_process)

disable_fn = '''
func _disable_city_plate() -> void:
	## SCRAP cityscape entirely: no skyline, no tree canopy, no dusk plate.
	## Outside walls = sidewalk + street only (ExtRings / ExtStreet).
	var back := get_node_or_null("Backdrop") as Polygon2D
	if back:
		back.visible = false
		back.color = Color(0.12, 0.12, 0.14, 1.0)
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


'''

if "func _disable_city_plate()" not in text:
    text = text.replace("func _place_city_plate() -> void:", disable_fn + "func _place_city_plate() -> void:")

# Make _place_city_plate / _sync_city_plate no-ops if still called
# (keep functions for QC probes but force hidden)

old_sync_end = '''	spr.region_enabled = false
	spr.visible = true


func _block_leaving()'''

new_sync_end = '''	spr.region_enabled = false
	## Cityscape disabled — keep sprite hidden even if sync is called.
	spr.visible = false


func _block_leaving()'''

if old_sync_end not in text:
    raise SystemExit("FAILED: sync city end not found")
text = text.replace(old_sync_end, new_sync_end)

# --- C) Camera: tighter, sidewalk+street only ---

old_cam = '''func _frame_venue_camera() -> void:
	var cam := _game_camera()
	if cam == null:
		return
	## Dollhouse frame: sidewalk ring + street pad in view (layout lock). City/trees
	## stay on the screen-space plate BEYOND the street — never a floating island.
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
	min_p += Vector2(-18, -96)
	max_p += Vector2(18, 24)
	var vp := get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var size := max_p - min_p
	var zoom := clampf(minf(vp.x / maxf(size.x, 1.0), vp.y / maxf(size.y, 1.0)) * 0.96, 0.68, 1.85)
	cam.zoom = Vector2(zoom, zoom)
	cam.enabled = true
	cam.position_smoothing_enabled = false
	cam.drag_horizontal_enabled = false
	cam.drag_vertical_enabled = false
	## Loose limits so bar/kitchen zooms do not clamp into void.
	cam.limit_left = int(min_p.x - 480.0)
	cam.limit_top = int(min_p.y - 360.0)
	cam.limit_right = int(max_p.x + 480.0)
	cam.limit_bottom = int(max_p.y + 240.0)
	cam.limit_smoothed = false
	venue_camera_center = (min_p + max_p) * 0.5
	_apply_venue_camera()'''

new_cam = '''func _frame_venue_camera() -> void:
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
	## Small pad so walls/roof stay in frame without opening a sky void.
	min_p += Vector2(-8, -52)
	max_p += Vector2(8, 12)
	var vp := get_viewport_rect().size
	if vp.x < 8.0 or vp.y < 8.0:
		vp = Vector2(1280, 720)
	var size := max_p - min_p
	## Higher zoom — looking INTO the diner, not a wide city plate shot.
	var zoom := clampf(minf(vp.x / maxf(size.x, 1.0), vp.y / maxf(size.y, 1.0)) * 1.08, 0.92, 2.35)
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
	_apply_venue_camera()'''

if old_cam not in text:
    raise SystemExit("FAILED: camera block not found")
text = text.replace(old_cam, new_cam)

# --- D) Bar: rotate / flip so long faces abut into one continuous run ---

old_stage_bar = '''	## ONE continuous straight bar (plate / BAR ALIGNMENT callout): cells 1..7 on gy=1.
	## No counter_l_se L-piece — that read as a broken L / island gap.
	_place_prop(props, "counter_se", 1, 1, false, true)
	_place_prop(props, "counter_se", 2, 1, false, true)
	_place_prop(props, "counter_se", 3, 1, false, true)
	_place_prop(props, "counter_se", 4, 1, false, true)
	_place_prop(props, "counter_se", REGISTER_X, REGISTER_Y, false, true)
	## Flip so the keypad faces into the diner / service side (SW), not the outer wall.
	_place_prop(props, "register", REGISTER_X, REGISTER_Y, true, true)
	_place_prop(props, "counter_se", 6, 1, false, true)
	_place_prop(props, "counter_se", 7, 1, false, true)
	_place_bar_slab()
	_scale_bar_counters(props)'''

new_stage_bar = '''	## ONE continuous straight bar (BAR ALIGNMENT callout): cells 1..7 on gy=1.
	## Rotate/flip modules so the iso long-axis abuts along +gx (not misoriented fins).
	for gx in range(1, 8):
		_place_bar_module(props, gx, 1)
	## Flip so the keypad faces into the diner / service side (SW), not the outer wall.
	_place_prop(props, "register", REGISTER_X, REGISTER_Y, true, true)
	_place_bar_slab()
	_orient_bar_counters(props)'''

if old_stage_bar not in text:
    raise SystemExit("FAILED: stage bar block not found")
text = text.replace(old_stage_bar, new_stage_bar)

# Replace _scale_bar_counters with orient + place_bar_module helpers
old_scale = '''func _scale_bar_counters(props: Node2D) -> void:
	## Widen counter modules on the gy=1 run so neighboring iso cells abut.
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
			if int(spr.get_meta("gx", -1)) > 7:
				continue
			spr.scale = Vector2(1.35, 1.12)'''

new_scale = '''func _place_bar_module(props: Node2D, gx: int, gy: int) -> void:
	## counter_se long axis is SE (+gx). Place unflipped so short ends meet along the run.
	_place_prop(props, "counter_se", gx, gy, false, true)


func _orient_bar_counters(props: Node2D) -> void:
	## Force one continuous run: abut long faces along +gx, green lip toward customer (south).
	## counter_se art is SE-long; if it still reads as fins, rotate onto the iso SE axis.
	var se_axis := atan2(float(IsoHelper.TILE_H) * 0.5, float(IsoHelper.TILE_W) * 0.5)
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
			if int(spr.get_meta("gx", -1)) > 7:
				continue
			## Widen so neighboring modules kiss; keep upright iso (no screen-horizontal slab look).
			spr.rotation = 0.0
			spr.flip_h = false
			spr.scale = Vector2(1.55, 1.18)
			## Nudge along SE so gaps close without stacking.
			var gx := int(spr.get_meta("gx", 0))
			spr.position += Vector2(float(gx - 4) * 0.15, float(gx - 4) * 0.08)
			spr.set_meta("bar_axis", se_axis)'''

if old_scale not in text:
    raise SystemExit("FAILED: scale bar block not found")
text = text.replace(old_scale, new_scale)

# Header comment update
text = text.replace(
    "## Episode 1 diner — studio plate-match (layout lock wins).\n## Fail list: street under building, solid hull, continuous bar, no world labels,\n## dollhouse camera. Envelope kit (roof/HVAC/door/lanterns) stays on the volume.",
    "## Episode 1 diner — studio plate-match (layout lock wins).\n## Bounce: REAL wall sprites (gospel slices), scrap cityscape, tight cam, continuous bar.\n## Envelope kit (roof/HVAC/door/lanterns) stays; WallFill polygons are NOT the hull.",
)

if text == orig:
    raise SystemExit("FAILED: no changes applied")

path.write_text(text)
print(f"Patched {path} ({len(orig)} -> {len(text)} bytes)")
