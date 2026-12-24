// An engine's exhaust plume (made_ship.gd, on a cone pointing back from the ship's measured back): hot
// white at the nozzle fading into the engine's colour, streaming back with flowing noise and travelling
// bands, longer, brighter and faster with thrust. Added light, so it glows over the stars.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 tint : source_color = vec3(0.45, 0.75, 1.0);
uniform float power = 0.0;  // thrust, 0 to 1

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float along = UV.y;  // 0 at the nozzle, 1 at the plume's tip
	float fade = pow(1.0 - along, 1.6);
	float speed = 3.0 + 12.0 * power;
	float flow = noise(vec2(UV.x * 12.0, along * 6.0 - TIME * speed));
	float bands = 0.75 + 0.25 * sin(along * 30.0 - TIME * speed * 4.0);
	float facing_us = pow(abs(dot(NORMAL, VIEW)), 1.2);  // soft at the plume's sides
	vec3 hot = mix(tint, vec3(1.0), pow(1.0 - along, 5.0));
	float amount = fade * (0.45 + 0.55 * flow) * bands * facing_us * (0.35 + 0.9 * power);
	ALBEDO = hot * amount * 2.2;
}
