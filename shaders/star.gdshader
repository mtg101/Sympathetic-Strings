// A star's surface (system_view.gd): its class's colour, churning slowly in cells (granulation), with darker
// spots now and then, darker and redder at its edge (limb darkening), bright enough to glow.
shader_type spatial;
render_mode unshaded;
#include "res://shaders/noise3d.gdshaderinc"

uniform vec3 colour : source_color = vec3(1.0, 0.9, 0.7);
uniform float energy = 3.0;
uniform float seed = 0.0;

varying vec3 local_n;

void vertex() {
	local_n = normalize(VERTEX);
}

void fragment() {
	vec3 n = local_n * 6.0 + seed;
	float t = TIME * 0.06;
	float cells = n3_fbm(n + vec3(t, -t, t * 0.5));
	float spots = smoothstep(0.66, 0.74, n3_fbm(local_n * 2.0 + seed + vec3(t * 0.1)));
	float edge = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float limb = 0.55 + 0.45 * pow(edge, 0.5);
	vec3 col = colour * (0.7 + 0.6 * cells) * limb * (1.0 - spots * 0.55);
	col = mix(col * vec3(1.0, 0.75, 0.55), col, edge);
	ALBEDO = col;
	EMISSION = col * energy;
}
