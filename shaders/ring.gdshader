// A giant's rings (planet_look.gd): a flat square drawn only between the inner and outer radius, in thin bands of
// its colour with gaps, see-through, lit from both sides.
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_opaque;
#include "res://shaders/noise3d.gdshaderinc"

uniform vec3 colour : source_color = vec3(0.85, 0.8, 0.7);
uniform float inner = 0.55;
uniform float outer = 1.0;
uniform float seed = 0.0;

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	if (r < inner || r > outer) {
		discard;
	}
	float t = (r - inner) / (outer - inner);
	float bands = n3_noise(vec3(t * 40.0, seed, 0.0)) * 0.7 + n3_noise(vec3(t * 9.0, seed, 3.0)) * 0.5;
	ALBEDO = colour * (0.75 + 0.35 * bands);
	ALPHA = clamp(bands * 1.1 - 0.15, 0.0, 0.9) * smoothstep(0.0, 0.06, t) * smoothstep(1.0, 0.9, t);
	ROUGHNESS = 1.0;
}
