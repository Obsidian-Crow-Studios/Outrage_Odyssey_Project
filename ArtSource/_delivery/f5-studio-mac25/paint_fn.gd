func _paint_wall_modules(layer: TileMapLayer) -> void:
	const ID_SE := 0
	const ID_SW := 1
	const ID_DOOR := 2
	const ID_WIN := 3
	const ID_CIN := 4
	const ID_COUT := 5
	## mac25: ~64px 2-bay flat face + step 2 (every other diamond).
	## Faces abut at double Diamond Down pitch; posts ~every 2 tiles like SEP7.
	## Door/window/corners on exact cells. No UV plate warp.
	for gx in range(0, FLOOR_W, 2):
		layer.set_cell(Vector2i(gx, -1), ID_SE, Vector2i(0, 0))
		layer.set_cell(Vector2i(gx, FLOOR_H), ID_SE, Vector2i(0, 0))
	layer.set_cell(KITCHEN_WINDOW, ID_WIN, Vector2i(0, 0))
	layer.set_cell(Vector2i(DOOR_X, FLOOR_H), ID_DOOR, Vector2i(0, 0))
	for gy in range(0, FLOOR_H, 2):
		layer.set_cell(Vector2i(-1, gy), ID_SW, Vector2i(0, 0))
		layer.set_cell(Vector2i(FLOOR_W, gy), ID_SW, Vector2i(0, 0))
	layer.set_cell(Vector2i(-1, -1), ID_CIN, Vector2i(0, 0))
	layer.set_cell(Vector2i(FLOOR_W, -1), ID_CIN, Vector2i(0, 0))
	layer.set_cell(Vector2i(-1, FLOOR_H), ID_COUT, Vector2i(0, 0))
	layer.set_cell(Vector2i(FLOOR_W, FLOOR_H), ID_COUT, Vector2i(0, 0))
