// A giant (planet_look.gd): bands across its latitude in the three colours its words picked (palest first),
// pushed about by noise and drifting slowly, a faint haze at its edge; lit by the star like anything else.
shader_type spatial;
#include "res://shaders/noise3d.gdshaderinc"

uniform vec3 pale : source_color = vec3(0.85, 0.75, 0.6);
uniform vec3 mid : source_color = vec3(0.7, 0.5, 0.35);
uniform vec3 dark : source_color = vec3(0.5, 0.32, 0.22);
uniform float bands = 13.0;
uniform float seed = 0.0;

varying vec3 local_n;

void vertex() {
	local_n = normalize(VERTEX);
}

void fragment() {
	vec3 n = local_n;
	float drift = TIME * 0.01;
	float warp = n3_fbm(vec3(n.x * 1.5 + drift, n.y * 7.0, n.z * 1.5) + seed) * 3.0;
	float b = sin(n.y * bands + warp + seed);
	float fine = n3_fbm(vec3(n.x * 3.0 - drift, n.y * 30.0, n.z * 3.0) + seed * 2.0);
	vec3 col = mix(mix(dark, mid, smoothstep(-1.0, 0.0, b)), pale, smoothstep(0.0, 1.0, b));
	col *= 0.88 + 0.24 * fine;
	ALBEDO = col;
	ROUGHNESS = 0.95;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = pale * rim * 0.12;
}
