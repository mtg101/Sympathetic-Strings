// A wormhole in space (system_view.gd): a square always facing the view, drawn as a throat of light spiralling
// down to a dark middle (a glimpse of the star beyond, once it's known), a bright flickering rim, and round it
// whatever's behind (stars, the band, planets) bent outward by its pull, as light is round anything that heavy.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/noise3d.gdshaderinc"

uniform sampler2D behind : hint_screen_texture, filter_linear_mipmap;
uniform vec3 colour : source_color = vec3(0.45, 0.75, 1.0);
uniform vec3 beyond : source_color = vec3(0.05, 0.06, 0.12);  // the far side's star, once the wormhole's been taken
uniform float throat = 0.42;  // the throat's edge, as a share of the square's half-width
uniform float seed = 0.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);  // (turned to face the view)
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	if (r > 1.0) {
		discard;
	}
	float a = atan(p.y, p.x);
	float ux = dFdx(UV.x);
	float uy = dFdy(UV.y);
	vec2 per_uv = vec2(dFdx(SCREEN_UV.x) / (abs(ux) > 1e-6 ? ux : 1e-6), dFdy(SCREEN_UV.y) / (abs(uy) > 1e-6 ? uy : 1e-6));  // (screen distance per unit of the square, signed)
	vec3 col;
	float alpha = 1.0;
	if (r > throat) {
		// The pull: what's behind seen pushed outward, strongest at the rim, fading to nothing at the square's edge.
		float pull = throat * throat / r * 0.9 * smoothstep(1.0, throat, r);
		vec2 from = SCREEN_UV - normalize(p) * pull * 0.5 * per_uv;  // (seen here: what's really nearer the middle)
		col = textureLod(behind, from, 0.0).rgb;
		float halo = exp(-(r - throat) * 9.0);
		float flicker = 0.8 + 0.2 * n3_noise(vec3(a * 6.0, TIME * 3.0, seed));
		col += colour * halo * flicker * 1.4;
		alpha = smoothstep(1.0, 0.85, r);
	} else {
		// The throat: arms of light spiralling in, darker and faster towards the middle, the far star there.
		float depth = log(throat / max(r, 0.002));
		float spiral = a * 3.0 + depth * 5.0 - TIME * 1.6;
		float arms = n3_noise(vec3(cos(spiral) * 2.0, sin(spiral) * 2.0, depth * 3.0 + seed));
		arms = pow(arms, 2.0) * 1.8;
		float fall = exp(-depth * 1.2);
		col = mix(beyond * 3.0 * (1.0 - fall), colour * arms, fall);
		col += colour * smoothstep(throat - 0.03, throat, r) * 2.0;  // (the rim)
	}
	ALBEDO = col;
	ALPHA = alpha;
}
