// A star's glow (system_view.gd): a square always facing the view, lit brightest at the star's edge and fading
// out, with faint rays that turn slowly: the light round a star that the eye (and a camera) sees.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 colour : source_color = vec3(1.0, 0.9, 0.7);
uniform float star = 0.33;  // the star's radius, as a share of the square's half-width
uniform float strength = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);  // (turned to face the view; its size is the mesh's)
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float out_from = max(r - star, 0.0) / (1.0 - star);
	float halo = exp(-out_from * 5.0) * (1.0 - smoothstep(0.85, 1.0, r));
	float a = atan(p.y, p.x);
	float rays = 0.75 + 0.25 * sin(a * 7.0 + TIME * 0.05) * sin(a * 3.0 - TIME * 0.03);
	ALBEDO = colour * halo * rays * strength;
	ALPHA = 1.0;
}
