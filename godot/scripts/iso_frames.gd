class_name IsoFrames
extends RefCounted

## Load Pass 2 character PNGs. Strip iso diamond crop guides in the foot box.
## Missing Desktop files stay null so callers can fall back.
## Walk cycles are the hand-cut cells in assets/jada/walk/ only: numeric order,
## no bob, no per-frame scale, no dedupe. See WALK_LOCK.md.

const JADA_DIRS := ["res://assets/jada/pass2/", "res://assets/jada/actions/", "res://assets/jada/"]
## Smash sheets: Art may drop under actions/ (jada_smash_se_00..04) or pass2/.
const JADA_SMASH_DIRS := ["res://assets/jada/actions/", "res://assets/jada/pass2/", "res://assets/jada/"]
## Shippable Ep1 cast (waiter/manager) loads ONLY from assets/npc/.
## Blob fallback in assets/npcs/ is deferred-cast only (rival/thief/security).
const NPC_DIRS := ["res://assets/npc/"]
const NPC_BLOB_DIRS := ["res://assets/npcs/"]
const SHIP_ROLES := ["waiter", "manager"]
## 8-dir idle: `jada_idle_{n,ne,e,se,s,sw,w,nw}.png`.
## Walk cells: `assets/jada/walk/` (48×64, feet on row y=61).
## Locked LIVE SE phone plants stay `se_0.png` `se_1.png` plus rest `se_2.png`.
## No-phone walks are `normal/{dir}_N.png`. LIVE NE/NW phone walks are `live/{dir}_N.png`.
## Smash: `jada_smash_se_00.png`..`_04.png` (actions/ then pass2/).
## Classic walk cell. Bottom edge of row WALK_FOOT_Y is the floor contact.
const WALK_CELL_W := 48
const WALK_CELL_H := 64
const WALK_FOOT_Y := 61

static var _cache: Dictionary = {}
static var _actor_mat: Material

## PR #18 failed on Mac Compatibility because:
## 1) Runtime blend_mix shader sampled TEXTURE with a LINEAR sampler and
##    punched tex.a<0.5 — importer fringe became holes through the body.
## 2) img.load(res://) still hits the Texture importer (fix_alpha_border).
## 3) GLES3 mix is SRC_ALPHA (straight), not GL_ONE premul — COLOR.a must
##    stay 1 for body pixels. Decode PNG bytes only, restore body alpha,
##    draw with a file shader that snaps UVs to texel centers.
const ACTOR_SHADER_PATH := "res://shaders/actor_opaque.gdshader"
const ACTOR_OPAQUE_SHADER := """
shader_type canvas_item;
render_mode blend_mix, unshaded;
void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE;
	vec2 uv = UV;
	if (ps.x > 0.0000001 && ps.y > 0.0000001) {
		uv = (floor(UV / ps) + 0.5) * ps;
	}
	vec4 tex = texture(TEXTURE, uv);
	bool magenta = tex.r > 0.84 && tex.b > 0.84 && tex.g < 0.24;
	if (magenta || tex.a < 0.02) {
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
	if img == null and is_actor and ResourceLoader.exists(path):
		## Last resort: imported tex, then CPU-restore body alpha. Never
		## draw the CompressedTexture2D itself (Mac fix_alpha_border).
		var loaded := ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
		if loaded:
			img = loaded.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if is_actor:
		img = _harden_actor_bytes(img)
	var tex := ImageTexture.create_from_image(img)
	if not is_actor:
		tex = strip_guides(tex)
	_cache[path] = tex
	return tex


static func _load_png_image(path: String) -> Image:
	## Never Image.load(res://): Mac F5 remaps that through the importer.
	var bytes := _png_bytes(path)
	if bytes.is_empty() or bytes.size() < 8:
		return null
	if bytes[0] != 0x89 or bytes[1] != 0x50:
		return null
	var img := Image.new()
	if img.load_png_from_buffer(bytes) != OK:
		return null
	return img


static func _png_bytes(path: String) -> PackedByteArray:
	var abs_path := ProjectSettings.globalize_path(path)
	if abs_path != "" and abs_path != path and FileAccess.file_exists(abs_path):
		var b := FileAccess.get_file_as_bytes(abs_path)
		if not b.is_empty() and b[0] == 0x89:
			return b
	if FileAccess.file_exists(path):
		var b2 := FileAccess.get_file_as_bytes(path)
		if not b2.is_empty() and b2[0] == 0x89:
			return b2
	return PackedByteArray()


static func _load_png_raw(path: String) -> Texture2D:
	var img := _load_png_image(path)
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


static func actor_opaque_material() -> Material:
	if _actor_mat != null:
		return _actor_mat
	var sh := _load_actor_shader()
	if sh != null and sh.code.strip_edges() != "":
		var sm := ShaderMaterial.new()
		sm.shader = sh
		_actor_mat = sm
		return _actor_mat
	## Shader compile can no-op on some Compatibility devices. Straight-alpha
	## mix + unshaded still covers the floor once CPU alpha is binary.
	var cim := CanvasItemMaterial.new()
	cim.blend_mode = CanvasItemMaterial.BLEND_MODE_MIX
	cim.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_actor_mat = cim
	return _actor_mat


static func _load_actor_shader() -> Shader:
	if ResourceLoader.exists(ACTOR_SHADER_PATH):
		var res := load(ACTOR_SHADER_PATH) as Shader
		if res and res.code.strip_edges() != "":
			return res
	var code := ""
	var abs_path := ProjectSettings.globalize_path(ACTOR_SHADER_PATH)
	if FileAccess.file_exists(abs_path):
		code = FileAccess.get_file_as_string(abs_path)
	elif FileAccess.file_exists(ACTOR_SHADER_PATH):
		code = FileAccess.get_file_as_string(ACTOR_SHADER_PATH)
	if code.strip_edges() == "":
		code = ACTOR_OPAQUE_SHADER
	var sh := Shader.new()
	sh.code = code
	return sh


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


## Centered sprite offset that plants row y=61 on the body origin (the floor point).
static func walk_foot_offset() -> float:
	return float(WALK_CELL_H) * 0.5 - float(WALK_FOOT_Y + 1)


static func load_jada_walk(dir: String, folder: String = "res://assets/jada/walk/") -> Array[Texture2D]:
	## `{folder}{dir}_N.png` in numeric order until the first missing index.
	## Do not fit_to_jada_height, do not _dedupe_tex, do not synthesize a bob.
	## NW is its own cut. Never mirror NE to make NW.
	var out: Array[Texture2D] = []
	var base := folder
	if not base.ends_with("/"):
		base += "/"
	for i in 16:
		var path := "%s%s_%d.png" % [base, dir, i]
		if _png_bytes(path).is_empty():
			break
		var tex := _load_walk_cell(path)
		if tex == null:
			break
		out.append(tex)
	return out


static func load_walk_file(path: String) -> Texture2D:
	## One derived 48×64 cell. No height fit. Same loader the walk sets use.
	return _load_walk_cell(path)


static func _load_walk_cell(path: String) -> Texture2D:
	## Exact cell bytes. No height fit, no silhouette stroke, no rescale.
	if _cache.has(path):
		return _cache[path] as Texture2D
	var img := _load_png_image(path)
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if img.get_width() != WALK_CELL_W or img.get_height() != WALK_CELL_H:
		push_error("walk cell %s is %dx%d, expected %dx%d" % [path, img.get_width(), img.get_height(), WALK_CELL_W, WALK_CELL_H])
	var tex := ImageTexture.create_from_image(img)
	_cache[path] = tex
	return tex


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
	## Walk frames stay in listed order. _dedupe_tex must not drop or reorder them.
	var loaded := _dedupe(files, false, role, pose == "walk")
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
	## Keep every supplied frame, in order. One frame is not a cycle: hold idle.
	## No ±3px shift and no doubled 2-beat.
	var frames: Array[Texture2D] = []
	for tex in walk_tex:
		if tex != null:
			frames.append(tex)
	if frames.size() <= 1:
		if idle_tex != null:
			return [idle_tex]
		return frames
	return frames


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


static func _dedupe(files: Array[String], jada: bool, role: String = "", keep_all: bool = false) -> Array[Texture2D]:
	var loaded: Array[Texture2D] = []
	for filename in files:
		var tex: Texture2D
		if jada:
			tex = load_jada(filename)
		else:
			tex = _load_npc_file(filename, role)
		if tex:
			loaded.append(tex)
	if keep_all:
		return loaded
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


## Mutate in place (callers that still hold a Texture2D). Prefer _harden_actor_bytes.
static func _prepare_actor_image(img: Image) -> void:
	if img == null:
		return
	var hardened := _harden_actor_bytes(img)
	if hardened == null or hardened == img:
		return
	img.copy_from(hardened)


## Rebuild RGBA8 from raw bytes so Mac ImageTexture cannot keep importer flags.
## Magenta / a≈0 → hole. Any other pixel is BODY (a=1) — do not punch a<0.5;
## that is what laces Jada after fix_alpha_border fringe on Apple GL.
static func _harden_actor_bytes(img: Image) -> Image:
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var n := data.size()
	var i := 0
	while i + 3 < n:
		var r := int(data[i])
		var g := int(data[i + 1])
		var b := int(data[i + 2])
		var a := int(data[i + 3])
		var magenta := r >= 214 and b >= 214 and g <= 61
		if magenta or a <= 5:
			data[i] = 0
			data[i + 1] = 0
			data[i + 2] = 0
			data[i + 3] = 0
		else:
			data[i + 3] = 255
		i += 4
	_fill_interior_holes(data, w, h)
	_stroke_actor_silhouette(data, w, h)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)


static func _fill_interior_holes(data: PackedByteArray, w: int, h: int) -> void:
	## NEAREST downsample can leave 1px magenta speckles inside the skirt.
	if w < 3 or h < 3:
		return
	var copy := data.duplicate()
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var idx := (y * w + x) * 4
			if copy[idx + 3] != 0:
				continue
			var nb := 0
			var sr := 0
			var sg := 0
			var sb := 0
			var dirs: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
			for d in dirs:
				var nidx: int = ((y + d.y) * w + (x + d.x)) * 4
				if copy[nidx + 3] != 255:
					continue
				nb += 1
				sr += int(copy[nidx])
				sg += int(copy[nidx + 1])
				sb += int(copy[nidx + 2])
			if nb >= 3:
				data[idx] = int(sr / nb)
				data[idx + 1] = int(sg / nb)
				data[idx + 2] = int(sb / nb)
				data[idx + 3] = 255


## 1px silhouette from the sprite's own darkest body pixels. Peach tank sits on
## orange floor diamonds; without a matte edge QC reads the floor "through" her
## even when a=1. Does not rewrite Pass2 PNG files.
static func _stroke_actor_silhouette(data: PackedByteArray, w: int, h: int) -> void:
	if w < 3 or h < 3:
		return
	var or_ := 12
	var og := 2
	var ob := 2
	var best := 999
	var n := w * h
	for p in n:
		var idx: int = p * 4
		if data[idx + 3] != 255:
			continue
		var lum: int = int(data[idx]) + int(data[idx + 1]) + int(data[idx + 2])
		if lum < best:
			best = lum
			or_ = int(data[idx])
			og = int(data[idx + 1])
			ob = int(data[idx + 2])
	var copy := data.duplicate()
	var dirs: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var idx: int = (y * w + x) * 4
			if copy[idx + 3] != 0:
				continue
			var edge := false
			for d in dirs:
				var nidx: int = ((y + d.y) * w + (x + d.x)) * 4
				if copy[nidx + 3] == 255:
					edge = true
					break
			if edge:
				data[idx] = or_
				data[idx + 1] = og
				data[idx + 2] = ob
				data[idx + 3] = 255


## Aseprite magenta (#FF00FF) stays in RGB even when a=0. Import "fix alpha
## border" then fringes those pixels into the body and ghosts Jada.
static func punch_chroma_key(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	return ImageTexture.create_from_image(_harden_actor_bytes(img))


static func _is_chroma_magenta(c: Color) -> bool:
	## Hot pink / magenta key, including leftover RGB under a=0.
	return c.r >= 0.85 and c.b >= 0.85 and c.g <= 0.22


## Pixel-art staff: body pixels must stay a=1. Import "fix alpha border"
## fringe must be restored to opaque, not punched (that ghosts Jada on Mac).
static func harden_binary_alpha(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	return ImageTexture.create_from_image(_harden_actor_bytes(img))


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
	return ImageTexture.create_from_image(_harden_actor_bytes(img))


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

