shader_type canvas_item;
render_mode blend_mix, unshaded;

/// Compatibility / Apple GL: TEXTURE sampler is often LINEAR even when the
/// sprite is NEAREST. Sample texel centers, keep body a=1, drop only chroma
/// holes. blend_mix on GLES3 is SRC_ALPHA (straight), so COLOR.a=1 covers
/// the floor. Do NOT punch tex.a<0.5 — importer fringe would lace the body.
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
