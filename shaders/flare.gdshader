// A light's flare (made_ship.gd: its lamps, its engines' cores and sparks): always facing the camera, a
// white-hot core, a soft halo in its colour and thin cross streaks. Added light; its energy is set from code
// each frame (a lamp's blink, a beacon's pulse, an engine's thrust).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 tint : source_color = vec3(1.0);
uniform float energy = 1.0;
uniform float streaks = 1.0;

void vertex() {
	// Face the camera, keeping the node's scale.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = length(d);
	float core = smoothstep(0.3, 0.0, r);
	float halo = exp(-r * 5.0) * 0.8;
	float across = exp(-abs(d.y) * 40.0) * exp(-abs(d.x) * 2.5) + exp(-abs(d.x) * 40.0) * exp(-abs(d.y) * 2.5);
	float amount = (core + halo + across * streaks * 0.6) * smoothstep(1.0, 0.75, r);
	ALBEDO = mix(tint, vec3(1.0), core * 0.7) * amount * energy;
}
