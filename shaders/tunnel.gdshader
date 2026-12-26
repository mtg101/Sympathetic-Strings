// The wormhole's tunnel (tunnel.gd): streaks of light rushing out from the throat, as if falling through a tube,
// twisting slowly, a bright throat ahead, dark at the edges. The tube bends as it goes (its throat wanders up,
// down, left and right), the player turns and rolls the view, its colour shifts along its length, and each
// wormhole has its own effects (rings, sparks, coils, flat sides). fade takes it in and out.
shader_type canvas_item;
#include "res://shaders/noise3d.gdshaderinc"

uniform vec3 colour : source_color = vec3(0.45, 0.75, 1.0);
// Each wormhole's own (jump.gd's tunnel_look): the throat's colour, how it twists, how fine its streaks, rings along it.
uniform vec3 throat_colour : source_color = vec3(0.7, 0.85, 1.0);
uniform float twist_rate = 0.25;
uniform float fineness = 3.0;
uniform float rings = 0.0;
// How far the tube wanders (0 straight), how quickly, and where on its own path it starts.
uniform float bend = 0.0;
uniform float bend_rate = 0.4;
uniform float bend_seed = 0.0;
// The colour it shifts to and back along its length, and how far (0 not at all).
uniform vec3 shift_colour : source_color = vec3(1.0, 0.6, 0.9);
uniform float shift = 0.0;
// More effects, each 0 for none: bright sparks flying past; this many coils of light winding down it
// (a whole number, its sign the way they wind); this many flat sides (3 and up).
uniform float sparks = 0.0;
uniform float coils = 0.0;
uniform float sides = 0.0;
// The player's view: turned (in screen heights) and rolled (radians).
uniform vec2 look = vec2(0.0);
uniform float roll = 0.0;
uniform float fade = 0.0;
// How the wormhole opens for this ship (tunnel_take.gd's OPENINGS: 0 it fades in, 1 iris, 2 tear, 3 fold,
// 4 pierce, 5 spin, 6 swallow), and how far open it is (0 shut to 1 wide open).
uniform int opening = 0;
uniform float open = 1.0;
uniform float speed = 1.6;
uniform vec2 aspect = vec2(1.78, 1.0);

// Where the tube's heading at a point along its path: a slow wander, never repeating soon.
vec2 wander(float t) {
	return vec2(sin(t + bend_seed) + 0.6 * sin(t * 2.3 + bend_seed * 1.7), sin(t * 1.3 + bend_seed * 2.1 + 1.0) + 0.6 * cos(t * 1.9 + bend_seed));
}

float spark_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// How far inside the opening's edge a point of the screen is (in screen heights; under 0 still shut), for
// each way of opening. Every one's wide open, past the screen's corners, by the time open is 1.
float inside(vec2 s) {
	float o = open * open * (3.0 - 2.0 * open);
	float reach = length(aspect) * 0.5 + 0.1;
	float a = atan(s.y, s.x);
	if (opening == 1) {  // (iris: a round hole widening from the middle, its rim scalloped like blades)
		return o * reach - length(s) * (1.0 + 0.04 * (1.0 - o) * cos(a * 8.0 + o * 6.0));
	}
	if (opening == 2) {  // (tear: a ragged rip from corner to corner, pulled apart)
		vec2 across = normalize(vec2(0.45, 1.0));
		float along_it = dot(s, vec2(across.y, -across.x));
		float ragged = (n3_noise(vec3(along_it * 7.0, 3.0, 1.0)) - 0.5) * 0.3 + (n3_noise(vec3(along_it * 23.0, 9.0, 4.0)) - 0.5) * 0.08;
		float tips = 1.0 - smoothstep(0.0, 1.0, abs(along_it) / (o * reach * 2.5 + 0.001));  // (it starts short and runs out to the corners)
		return o * reach * 1.25 * max(tips, o) - abs(dot(s, across) + ragged * (1.0 - o));
	}
	if (opening == 3) {  // (fold: a square doorway, turning a quarter as it unfolds)
		float turn = (1.0 - o) * 1.5708;
		vec2 t = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * s;
		return o * reach - max(abs(t.x), abs(t.y));
	}
	if (opening == 4) {  // (pierce: a thin slit stabbed top to bottom, then widening)
		float tall = smoothstep(0.0, 0.3, open) * 0.75;
		float wide = 0.006 + smoothstep(0.3, 1.0, open) * reach;
		return min(wide - abs(s.x), tall + wide - abs(s.y));
	}
	if (opening == 5) {  // (spin: a hoop that grows, its rim thrown out in arms as it spins)
		return o * reach * (1.0 + 0.22 * (1.0 - o) * sin(a * 3.0 - TIME * 9.0)) - length(s);
	}
	return 1.0;
}

void fragment() {
	vec2 p = (UV - 0.5) * aspect;
	vec2 on_screen = p;
	float cr = cos(roll);
	float sr = sin(roll);
	p = mat2(vec2(cr, sr), vec2(-sr, cr)) * p + look;
	// The bend: the further down the tube, the further its middle has wandered from where the view points.
	float along = TIME * bend_rate;
	vec2 here = wander(along);
	vec2 q = p;
	for (int i = 0; i < 2; i++) {
		float far = exp(-length(q) * 2.5);
		q = p - bend * (wander(along + far * 1.6) - here);
	}
	float a = atan(q.y, q.x);
	float r = max(length(q), 0.001);
	float corner = 0.0;
	if (sides >= 3.0) {  // (flat sides: the tube's wall a polygon, turning slowly, its corners lit)
		float part = 6.2832 / floor(sides);
		float within = mod(a + TIME * twist_rate * 0.5, part) - part * 0.5;
		r *= cos(within) / cos(part * 0.5);
		corner = pow(abs(within) / (part * 0.5), 10.0);
	}
	float depth = 0.35 / r + TIME * speed;  // (further down the tube as r shrinks; rushing towards the view)
	float twist = a + TIME * twist_rate + depth * twist_rate * 0.6;
	float streaks = n3_noise(vec3(cos(twist) * fineness, sin(twist) * fineness, depth * 2.0));
	streaks = pow(streaks, 3.0) * 2.4 + n3_noise(vec3(cos(twist) * fineness * 3.0, sin(twist) * fineness * 3.0, depth * 5.0)) * 0.35;
	streaks += rings * pow(0.5 + 0.5 * sin(depth * 6.2832), 12.0) * 0.8;  // (bright hoops rushing past)
	streaks += step(0.5, abs(coils)) * pow(0.5 + 0.5 * sin(a * floor(coils + 0.5) + depth * 1.5 + TIME * twist_rate), 6.0) * 0.7;  // (coils winding down it)
	streaks += corner * 0.6;
	float throat = exp(-r * 7.0) * 1.6;
	float edge = smoothstep(1.0, 0.25, r);
	float walls = smoothstep(0.02, 0.25, r) * edge;
	vec3 tube = mix(throat_colour, colour, smoothstep(0.05, 0.6, r));  // (the far star's colour deep in, the near one's at the walls)
	tube = mix(tube, shift_colour, shift * (0.5 + 0.5 * sin(depth * 0.7)));  // (another colour coming and going down its length)
	vec3 col = tube * streaks * walls + mix(throat_colour, vec3(1.0), 0.6) * throat;
	if (sparks > 0.0) {  // (sparks: a bright mote in some of the cells round and along the tube)
		vec2 cell = vec2(a / 6.2832 * 24.0, depth * 1.2);
		vec2 id = floor(cell);
		id.x = mod(id.x, 24.0);
		float lit = step(0.72, spark_hash(id));
		vec2 at = vec2(spark_hash(id + 7.0), spark_hash(id + 13.0)) * 0.6 + 0.2;
		float mote = smoothstep(0.16, 0.0, length(fract(cell) - at));
		col += mix(vec3(1.0), throat_colour, 0.3) * mote * lit * sparks * 2.0 * walls;
	}
	float show = 1.0;
	float dark = 0.0;
	if (opening == 6) {  // (swallow: the dark closes in from the edges, then the tunnel lights inside it)
		dark = smoothstep(0.0, 0.12, length(on_screen) - (1.0 - smoothstep(0.0, 0.55, open)) * (length(aspect) * 0.5 + 0.15));
		show = smoothstep(0.45, 1.0, open);
	} else if (opening > 0 && open < 1.0) {
		float within = inside(on_screen);
		show = smoothstep(0.0, 0.03, within);
		float rim = exp(-abs(within) * 26.0) * (1.0 - open) * step(0.001, open);  // (the edge of the opening, lit)
		col = col * show + mix(throat_colour, vec3(1.0), 0.5) * rim * 1.6;
		show = max(show, min(rim, 1.0));
		COLOR = vec4(col * fade, show * fade);
	}
	if (opening == 6 || opening == 0 || open >= 1.0) {
		COLOR = vec4(col * show * fade, max(show, dark) * fade);
	}
}
