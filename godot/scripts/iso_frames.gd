class_name IsoFrames
extends RefCounted

## Load Pass 2 character PNGs. Strip iso diamond crop guides in the foot box.
## Missing Desktop files stay null so callers can fall back.

const JADA_DIRS := ["res://assets/jada/pass2/", "res://assets/jada/"]
const NPC_DIRS := ["res://assets/npc/", "res://assets/npcs/"]


static func load_path(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	return strip_guides(tex)


static func load_jada(filename: String) -> Texture2D:
	var names := _aliases(filename)
	if filename.begins_with("walk_"):
		names.append("jada_" + filename)
	elif filename.begins_with("jada_walk_"):
		names.append(filename.substr(5))
	for folder in JADA_DIRS:
		for name in names:
			var tex := load_path(str(folder) + name)
			if tex:
				return tex
	return null


static func load_npc(role: String, pose: String, dir: String) -> Texture2D:
	var names: Array[String] = [
		"%s_%s_%s.png" % [role, pose, dir],
		"%s_%s_%s_00.png" % [role, pose, dir],
		"%s_%s_%s_0.png" % [role, pose, dir],
	]
	if pose == "idle" and dir == "se":
		names.append("%s.png" % role)
	for folder in NPC_DIRS:
		for name in names:
			var tex := load_path(str(folder) + name)
			if tex:
				return tex
	return null


static func strip_guides(tex: Texture2D) -> Texture2D:
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var y0 := int(float(h) * 0.48)
	var changed := false
	for y in range(y0, h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.a < 0.04:
				continue
			var mx: float = maxf(c.r, maxf(c.g, c.b))
			var mn: float = minf(c.r, minf(c.g, c.b))
			var lum: float = (c.r + c.g + c.b) / 3.0
			# Dashed white / grey 2:1 diamond under feet. Leave dark shoes.
			if mx - mn <= 0.12 and lum >= 0.56:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				changed = true
	if not changed:
		return tex
	return ImageTexture.create_from_image(img)


static func _aliases(filename: String) -> Array[String]:
	var names: Array[String] = [filename]
	if filename.ends_with("_00.png"):
		names.append(filename.replace("_00.png", "_0.png"))
	elif filename.ends_with("_01.png"):
		names.append(filename.replace("_01.png", "_1.png"))
	elif filename.ends_with("_02.png"):
		names.append(filename.replace("_02.png", "_2.png"))
	elif filename.ends_with("_03.png"):
		names.append(filename.replace("_03.png", "_3.png"))
	elif filename.ends_with("_0.png"):
		names.append(filename.replace("_0.png", "_00.png"))
	elif filename.ends_with("_1.png"):
		names.append(filename.replace("_1.png", "_01.png"))
	elif filename.ends_with("_2.png"):
		names.append(filename.replace("_2.png", "_02.png"))
	elif filename.ends_with("_3.png"):
		names.append(filename.replace("_3.png", "_03.png"))
	return names
