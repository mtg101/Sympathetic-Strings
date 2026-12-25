// The wormhole's tunnel (tunnel.gd): streaks of light rushing out from the middle of the screen, as if falling
// through a tube, twisting slowly, a bright throat ahead, dark at the edges. fade takes it in and out.
shader_type canvas_item;
#include "res://shaders/noise3d.gdshaderinc"

uniform vec3 colour : source_color = vec3(0.45, 0.75, 1.0);
uniform float fade = 0.0;
uniform float speed = 1.6;
uniform vec2 aspect = vec2(1.78, 1.0);

void fragment() {
	vec2 p = (UV - 0.5) * aspect;
	float r = max(length(p), 0.001);
	float a = atan(p.y, p.x);
	float depth = 0.35 / r + TIME * speed;  // (further down the tube as r shrinks; rushing towards the view)
	float twist = a + TIME * 0.25 + depth * 0.15;
	float streaks = n3_noise(vec3(cos(twist) * 3.0, sin(twist) * 3.0, depth * 2.0));
	streaks = pow(streaks, 3.0) * 2.4 + n3_noise(vec3(cos(twist) * 9.0, sin(twist) * 9.0, depth * 5.0)) * 0.35;
	float throat = exp(-r * 7.0) * 1.6;
	float edge = smoothstep(1.0, 0.25, r);
	vec3 col = colour * streaks * smoothstep(0.02, 0.25, r) * edge + mix(colour, vec3(1.0), 0.6) * throat;
	COLOR = vec4(col * fade, fade);
}
