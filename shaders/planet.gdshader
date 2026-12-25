// A rocky world (planet_look.gd): its painted map (the globe unwrapped, 2:1) wrapped once round the sphere, turning
// slowly; lit by the star's light like anything else, with an atmosphere's rim glowing on its sunward side,
// drifting clouds where it has air, and a molten world's hot parts glowing in the dark. Grey till it's painted.
shader_type spatial;
#include "res://shaders/noise3d.gdshaderinc"

uniform sampler2D map : source_color, filter_linear, repeat_enable;
uniform bool has_map = false;
uniform vec3 base : source_color = vec3(0.6);
uniform vec3 air : source_color = vec3(0.4, 0.6, 1.0);
uniform float air_strength = 0.0;
uniform float clouds = 0.0;
uniform float glow = 0.0;
uniform float spin = 0.015;

varying vec3 local_n;
varying vec3 world_pos;

void vertex() {
	local_n = normalize(VERTEX);
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float a = TIME * spin;
	vec3 n = vec3(local_n.x * cos(a) + local_n.z * sin(a), local_n.y, -local_n.x * sin(a) + local_n.z * cos(a));
	vec3 col = base;
	if (has_map) {
		vec2 uv = vec2(atan(n.x, n.z) / TAU + 0.5, 0.5 - asin(clamp(n.y, -1.0, 1.0)) / PI);
		col = textureLod(map, uv, 0.0).rgb;  // (no mipmaps: they'd draw a line where the map's edges meet)
	}
	if (clouds > 0.0) {
		float c = clamp((n3_fbm(n * 3.0 + vec3(TIME * 0.004, 0.0, 0.0)) - 0.52) * 3.5, 0.0, 0.85) * clouds;
		col = mix(col, vec3(0.95), c);
	}
	ALBEDO = col;
	ROUGHNESS = 0.85;
	vec3 to_star = normalize(-world_pos);  // (the star's at the system's centre)
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float sunward = clamp(dot(world_n, to_star) + 0.45, 0.0, 1.0);
	float hot = smoothstep(0.25, 0.6, col.r - col.b) * glow;
	EMISSION = air * rim * sunward * air_strength + col * hot * (1.0 - sunward * 0.6);
}
