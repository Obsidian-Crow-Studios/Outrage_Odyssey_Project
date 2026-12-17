	return ImageTexture.create_from_image(img)


func _paint_wall_modules(layer: TileMapLayer) -> void:
	const ID_SE := 0
	const ID_SW := 1
	const ID_DOOR := 2
	const ID_WIN := 3
	const ID_SOUTH := 4
	const ID_EAST := 5
	const ID_WEST := 6
	const ID_NORTH := 7
	## mac26: mac25 step-2 SE/SW bay runs + distinct native corner tips.
	## No TileMap rotate-as-fix. No UV plate warp. No continuous/span/volume.
	for gx in range(0, FLOOR_W, 2):
		layer.set_cell(Vector2i(gx, -1), ID_SE, Vector2i(0, 0))
		layer.set_cell(Vector2i(gx, FLOOR_H), ID_SE, Vector2i(0, 0))
	layer.set_cell(KITCHEN_WINDOW, ID_WIN, Vector2i(0, 0))
	layer.set_cell(Vector2i(DOOR_X, FLOOR_H), ID_DOOR, Vector2i(0, 0))
	for gy in range(0, FLOOR_H, 2):
		layer.set_cell(Vector2i(-1, gy), ID_SW, Vector2i(0, 0))
		layer.set_cell(Vector2i(FLOOR_W, gy), ID_SW, Vector2i(0, 0))
	## Distinct tips — Diamond Down screen map
	layer.set_cell(Vector2i(FLOOR_W, FLOOR_H), ID_SOUTH, Vector2i(0, 0))  ## south tip
	layer.set_cell(Vector2i(FLOOR_W, -1), ID_EAST, Vector2i(0, 0))         ## east tip
	layer.set_cell(Vector2i(-1, FLOOR_H), ID_WEST, Vector2i(0, 0))          ## west tip
	layer.set_cell(Vector2i(-1, -1), ID_NORTH, Vector2i(0, 0))              ## north tip

func _outset_seg(a: Vector2, b: Vector2, px: float) -> Array[Vector2]:
	var d := b - a
	var out: Array[Vector2] = []
