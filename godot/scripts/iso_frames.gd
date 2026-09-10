class_name IsoFrames
extends RefCounted

## Load Pass 2 character PNGs. Strip iso diamond crop guides in the foot box.
## Missing Desktop files stay null so callers can fall back.

const JADA_DIRS := ["res://assets/jada/pass2/", "res://assets/jada/actions/", "res://assets/jada/"]
## Smash sheets: Art may drop under actions/ (jada_smash_se_00..04) or pass2/.
const JADA_SMASH_DIRS := ["res://assets/jada/actions/", "res://assets/jada/pass2/", "res://assets/jada/"]
## Shippable Ep1 cast (waiter/manager) loads ONLY from assets/npc/.
## Blob fallback in assets/npcs/ is deferred-cast only (rival/thief/security).
const NPC_DIRS := ["res://assets/npc/"]
const NPC_BLOB_DIRS := ["res://assets/npcs/"]
const SHIP_ROLES := ["waiter", "manager"]
## 8-dir: `jada_idle_{n,ne,e,se,s,sw,w,nw}.png`, `jada_walk_{dir}_f0.png`,
## smash `jada_smash_se_00.png`..`_04.png` (actions/ then pass2/), waiter/manager.

static var _cache: Dictionary = {}
static var _actor_mat: ShaderMaterial

## Mac GL/Metal 2D uses premul blend (ONE, ONE_MINUS_SRC_ALPHA). Pass2 sheets
## store Aseprite magenta in RGB with a=0. Image.load() can also go through the
## importer (`fix_alpha_border`). Either path additive-blends the floor through
## Jada/staff. Decode PNG bytes, zero hole RGB, draw with an opaque-cut shader.
const ACTOR_OPAQUE_SHADER := """
shader_type canvas_item;
render_mode blend_mix, unshaded;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.5) {
		COLOR = vec4(0.0);
	} else {
		vec3 rgb = tex.rgb / max(tex.a, 1e-5);
		COLOR = vec4(rgb * COLOR.rgb, 1.0);
	}
}
"""


static func load_path(path: String) -> Texture2D:
	if path == "":
		return null
	if _cache.has(path):
		return _cache[path] as Texture2D
	var is_actor := path.contains("/jada/") or path.contains("/npc/")
	var img := _load_png_image(path)
	if img == null and ResourceLoader.exists(path):
		var loaded := load(path) as Texture2D
		if loaded:
			img = loaded.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if is_actor:
		_prepare_actor_image(img)
	var tex := ImageTexture.create_from_image(img)
	if not is_actor:
		tex = strip_guides(tex)
	_cache[path] = tex
	return tex


static func _load_png_image(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var img := Image.new()
	## Buffer decode never hits the Texture importer (Mac F5 default
	## `fix_alpha_border` bleeds magenta into the body).
	if img.load_png_from_buffer(f.get_buffer(f.get_length())) != OK:
		if img.load(path) != OK:
			return null
	return img


static func _load_png_raw(path: String) -> Texture2D:
	var img := _load_png_image(path)
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


static func actor_opaque_material() -> ShaderMaterial:
	if _actor_mat != null:
		return _actor_mat
	var sh := Shader.new()
	sh.code = ACTOR_OPAQUE_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_actor_mat = mat
	return mat


static func apply_actor_opaque_draw(ci: CanvasItem) -> void:
	if ci == null:
		return
	ci.use_parent_material = false
	ci.material = actor_opaque_material()
	ci.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ci.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED


static func load_jada(filename: String) -> Texture2D:
	var names := _aliases(filename)
	if filename.begins_with("walk_"):
		names.append("jada_" + filename)
	elif filename.begins_with("jada_walk_"):
		names.append(filename.substr(5))
	if filename.begins_with("idle_"):
		names.append("jada_" + filename)
	elif filename.begins_with("jada_idle_"):
		names.append(filename.substr(5))
	for folder in JADA_DIRS:
		for name in names:
			var tex := load_path(str(folder) + name)
			if tex:
				return fit_to_jada_height(tex)
	return null


## `res://assets/jada/actions/jada_smash_se_00.png` .. `_04.png`
## (pass2/ copies are fallbacks; other facings reuse SE until Art drops them).
const SMASH_DIRS_8 := ["n", "ne", "e", "se", "s", "sw", "w", "nw"]


static func load_jada_smash(dir: String) -> Array[Texture2D]:
	var files: Array[String] = [
		"jada_smash_%s_00.png" % dir,
		"jada_smash_%s_01.png" % dir,
		"jada_smash_%s_02.png" % dir,
		"jada_smash_%s_03.png" % dir,
		"jada_smash_%s_04.png" % dir,
		"jada_smash_%s_f0.png" % dir,
		"jada_smash_%s_f1.png" % dir,
		"jada_smash_%s_f2.png" % dir,
		"jada_smash_%s_f3.png" % dir,
		"jada_smash_%s_f4.png" % dir,
		"smash_%s_00.png" % dir,
		"smash_%s_01.png" % dir,
		"smash_%s_02.png" % dir,
		"smash_%s_03.png" % dir,
		"smash_%s_04.png" % dir,
		"jada_smash_%s.png" % dir,
		"smash_%s.png" % dir,
	]
	var loaded: Array[Texture2D] = []
	for filename in files:
		for folder in JADA_SMASH_DIRS:
			var tex := load_path(str(folder) + filename)
			if tex:
				loaded.append(fit_to_jada_height(tex))
				break
	var unique := _dedupe_tex(loaded)
	if unique.is_empty() and dir != "se":
		return load_jada_smash("se")
	return unique


static func load_jada_walk(dir: String) -> Array[Texture2D]:
	## Prefer `jada_walk_{dir}_f0` (8-dir). Do not mix in the old 4-dir walk_se_00 cycle.
	## (jada_walk_*_00 aliases to walk_*_00 via load_jada, which would blend sheets.)
	var preferred: Array[String] = [
		"jada_walk_%s_f0.png" % dir,
		"jada_walk_%s_f1.png" % dir,
		"jada_walk_%s_f2.png" % dir,
		"jada_walk_%s_f3.png" % dir,
	]
	var loaded := _dedupe(preferred, true)
	if not loaded.is_empty():
		return loaded
	var files: Array[String] = [
		"jada_walk_%s_00.png" % dir,
		"jada_walk_%s_01.png" % dir,
		"jada_walk_%s_02.png" % dir,
		"jada_walk_%s_03.png" % dir,
		"walk_%s_f0.png" % dir,
		"walk_%s_f1.png" % dir,
		"walk_%s_f2.png" % dir,
		"walk_%s_f3.png" % dir,
		"walk_%s_00.png" % dir,
		"walk_%s_01.png" % dir,
		"walk_%s_02.png" % dir,
		"walk_%s_03.png" % dir,
		"walk_%s_0.png" % dir,
		"walk_%s_1.png" % dir,
		"walk_%s_2.png" % dir,
		"walk_%s_3.png" % dir,
	]
	return _dedupe(files, true)


static func load_npc(role: String, pose: String, dir: String) -> Texture2D:
	var cycle := load_npc_cycle(role, pose, dir)
	if cycle.is_empty():
		return null
	return cycle[0]


static func load_npc_cycle(role: String, pose: String, dir: String) -> Array[Texture2D]:
	var files: Array[String] = [
		"%s_%s_%s_f0.png" % [role, pose, dir],
		"%s_%s_%s_f1.png" % [role, pose, dir],
		"%s_%s_%s_f2.png" % [role, pose, dir],
		"%s_%s_%s_f3.png" % [role, pose, dir],
		"%s_%s_%s.png" % [role, pose, dir],
		"%s_%s_%s_00.png" % [role, pose, dir],
		"%s_%s_%s_01.png" % [role, pose, dir],
		"%s_%s_%s_02.png" % [role, pose, dir],
		"%s_%s_%s_03.png" % [role, pose, dir],
		"%s_%s_%s_0.png" % [role, pose, dir],
		"%s_%s_%s_1.png" % [role, pose, dir],
		"%s_%s_%s_2.png" % [role, pose, dir],
		"%s_%s_%s_3.png" % [role, pose, dir],
	]
	# Waiter/manager: named Pass2 frames under assets/npc/ only. Never
	# assets/npcs/{role}.png blobs (those stay for deferred rival/thief/security).
	if role not in SHIP_ROLES:
		files.append("%s.png" % role)
	var loaded := _dedupe(files, false, role)
	if loaded.is_empty() and role == "rival":
		loaded = load_npc_cycle("waiter", pose, dir)
	return loaded


static func unique_count(textures: Array[Texture2D]) -> int:
	var seen: Dictionary = {}
	for tex in textures:
		if tex == null:
			continue
		seen[_pixel_key(tex)] = true
	return seen.size()


static func make_walk_cycle(walk_tex: Array[Texture2D], idle_tex: Texture2D) -> Array[Texture2D]:
	var unique := _dedupe_tex(walk_tex)
	if unique.size() >= 4:
		return unique
	if unique.size() >= 2:
		var beat: Array[Texture2D] = []
		beat.append(unique[0])
		beat.append(unique[1])
		beat.append(unique[0])
		beat.append(unique[1])
		return beat
	var seed: Texture2D = unique[0] if not unique.is_empty() else idle_tex
	if seed == null:
		return []
	return synthesize_walk(seed)


static func synthesize_walk(tex: Texture2D) -> Array[Texture2D]:
	var out: Array[Texture2D] = [tex]
	var img := tex.get_image()
	if img == null:
		return out
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	out.append(_shift_image(img, 0, 3))
	out.append(tex)
	out.append(_shift_image(img, 0, -3))
	return out


static func strip_guides(tex: Texture2D) -> Texture2D:
	# Desktop cleaned rival_idle_sw.png. Other NPC/Jada frames are clean enough.
	# Only punch leftover iso diamond / dashed crop guides in the foot box.
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var y0 := int(float(h) * 0.45)
	var seen := PackedByteArray()
	seen.resize(w * h)
	var changed := false
	for y in range(y0, h):
		for x in range(w):
			var idx := y * w + x
			if seen[idx] != 0:
				continue
			if not _is_guide_pixel(img.get_pixel(x, y)):
				continue
			var blob: Array[Vector2i] = []
			var stack: Array[Vector2i] = []
			stack.append(Vector2i(x, y))
			var min_x := x
			var max_x := x
			var min_y := y
			var max_y := y
			while not stack.is_empty():
				var p: Vector2i = stack.pop_back()
				if p.x < 0 or p.y < y0 or p.x >= w or p.y >= h:
					continue
				var i := p.y * w + p.x
				if seen[i] != 0:
					continue
				if not _is_guide_pixel(img.get_pixel(p.x, p.y)):
					continue
				seen[i] = 1
				blob.append(p)
				min_x = mini(min_x, p.x)
				max_x = maxi(max_x, p.x)
				min_y = mini(min_y, p.y)
				max_y = maxi(max_y, p.y)
				stack.append(Vector2i(p.x - 1, p.y))
				stack.append(Vector2i(p.x + 1, p.y))
				stack.append(Vector2i(p.x, p.y - 1))
				stack.append(Vector2i(p.x, p.y + 1))
			var bw := max_x - min_x + 1
			var bh := max_y - min_y + 1
			if blob.size() < 10 or bw < bh:
				continue
			for p2 in blob:
				img.set_pixel(p2.x, p2.y, Color(0, 0, 0, 0))
				changed = true
	if not changed:
		return tex
	return ImageTexture.create_from_image(img)


static func _is_guide_pixel(c: Color) -> bool:
	if c.a < 0.04:
		return false
	var mx: float = maxf(c.r, maxf(c.g, c.b))
	var mn: float = minf(c.r, minf(c.g, c.b))
	var lum: float = (c.r + c.g + c.b) / 3.0
	if mx - mn > 0.10:
		return false
	# Dashed white crop line or grey 2:1 diamond fill under feet.
	return lum >= 0.58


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
	elif filename.ends_with("_04.png"):
		names.append(filename.replace("_04.png", "_4.png"))
	elif filename.ends_with("_0.png"):
		names.append(filename.replace("_0.png", "_00.png"))
	elif filename.ends_with("_1.png"):
		names.append(filename.replace("_1.png", "_01.png"))
	elif filename.ends_with("_2.png"):
		names.append(filename.replace("_2.png", "_02.png"))
	elif filename.ends_with("_3.png"):
		names.append(filename.replace("_3.png", "_03.png"))
	elif filename.ends_with("_4.png"):
		names.append(filename.replace("_4.png", "_04.png"))
	return names


static func _dedupe(files: Array[String], jada: bool, role: String = "") -> Array[Texture2D]:
	var loaded: Array[Texture2D] = []
	for filename in files:
		var tex: Texture2D
		if jada:
			tex = load_jada(filename)
		else:
			tex = _load_npc_file(filename, role)
		if tex:
			loaded.append(tex)
	return _dedupe_tex(loaded)


static func _load_npc_file(filename: String, role: String = "") -> Texture2D:
	## Shippable Ep1 waiter/manager never search assets/npcs/, even if a
	## placeholder waiter.png / manager.png blob is still in the tree.
	if role in SHIP_ROLES:
		for folder in NPC_DIRS:
			var tex := load_path(str(folder) + filename)
			if tex:
				return fit_to_jada_height(tex)
		return null
	for folder in NPC_DIRS:
		var tex := load_path(str(folder) + filename)
		if tex:
			return fit_to_jada_height(tex)
	for folder in NPC_BLOB_DIRS:
		var tex := load_path(str(folder) + filename)
		if tex:
			return fit_to_jada_height(tex)
	return null


## Mutate the actor Image before ImageTexture so Mac never samples magenta-in-RGB
## holes. Body a>=0.5 → a=1. Holes → rgba 0 (GL_ONE premul cannot add the floor).
static func _prepare_actor_image(img: Image) -> void:
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if _is_chroma_magenta(c) or c.a < 0.5:
				if c.a != 0.0 or c.r != 0.0 or c.g != 0.0 or c.b != 0.0:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif c.a < 0.999:
				c.a = 1.0
				img.set_pixel(x, y, c)


## Aseprite magenta (#FF00FF) stays in RGB even when a=0. Import "fix alpha
## border" then fringes those pixels into the body and ghosts Jada.
static func punch_chroma_key(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	_prepare_actor_image(img)
	return ImageTexture.create_from_image(img)


static func _is_chroma_magenta(c: Color) -> bool:
	## Hot pink / magenta key, including leftover RGB under a=0.
	return c.r >= 0.85 and c.b >= 0.85 and c.g <= 0.22


## Pixel-art staff: body pixels must stay a=1. Import "fix alpha border"
## and LIVE modulate were the see-through waiters, not sheet holes.
static func harden_binary_alpha(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	_prepare_actor_image(img)
	return ImageTexture.create_from_image(img)


## Pass2 waiter/manager canvases are ~180×294 / ~64×180. Bake to Jada's 64px
## height so FOOT_OFFSET and iso diamonds stay correct (sprite.scale is not enough).
static func fit_to_jada_height(tex: Texture2D, target_h: int = 64) -> Texture2D:
	if tex == null:
		return null
	var h := tex.get_height()
	if h <= 72:
		return tex
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var nw := maxi(1, int(round(float(tex.get_width()) * float(target_h) / float(h))))
	img.resize(nw, target_h, Image.INTERPOLATE_NEAREST)
	_prepare_actor_image(img)
	return ImageTexture.create_from_image(img)


static func _dedupe_tex(textures: Array[Texture2D]) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	var seen: Dictionary = {}
	for tex in textures:
		if tex == null:
			continue
		var key := _pixel_key(tex)
		if seen.has(key):
			continue
		seen[key] = true
		out.append(tex)
	return out


static func _pixel_key(tex: Texture2D) -> String:
	var img := tex.get_image()
	if img == null:
		return str(tex.get_instance_id())
	if img.is_compressed():
		img.decompress()
	# PackedByteArray.hash() is not on Image in 4.7 — use the global hash().
	return "%s_%dx%d" % [str(hash(img.get_data())), img.get_width(), img.get_height()]


static func _shift_image(src: Image, dx: int, dy: int) -> Texture2D:
	var img := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.blit_rect(
		src,
		Rect2i(0, 0, src.get_width(), src.get_height()),
		Vector2i(dx, dy)
	)
	return ImageTexture.create_from_image(img)
