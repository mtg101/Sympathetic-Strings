// A made ship's look (scripts/ship/ship_looks.gd): the model's own colours (on its corners, or its
// picture), in a finish (how shiny, how metal), a wear (grime, rust, soot or moss from noise in the
// model's own space, each where it gathers: underneath, in streaks, at the back, on top) and a glow (from
// within its bright parts, pulsing, an aura at its edges, glowing seams, a shimmer, embers in cracks).
// The Look stage's sliders (Russell, 26 Dec 2026) drive the same numbers, and three more on the colours
// themselves: brighter or darker, greyer or more vivid, warmer or cooler; their glow is kind 7.
// All code's (golden rule 3): the AI made the shape and its colours; this only dresses them.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform bool use_corners = true;      // colours on the model's corners (TRELLIS.2's)
uniform bool corners_srgb = true;     // corner colours stored as painted, not in linear light
uniform vec4 colour : source_color = vec4(1.0);
uniform sampler2D picture : source_color, filter_linear_mipmap, hint_default_white;
uniform float metal = 0.0;
uniform float rough = 0.75;
uniform float coat = 0.0;             // a clear coat over the paint
uniform float silver = 0.0;           // how far the colour goes towards bright metal
uniform float wear = 0.0;             // 0 clean, up to 1 caked
uniform int wear_kind = 0;            // 0 grime, 1 rust, 2 soot (at the back), 3 moss (on top)
uniform vec3 grime : source_color = vec3(0.24, 0.19, 0.13);
uniform int glow_kind = 0;            // 0 none, 1 within, 2 pulsing, 3 aura, 4 seams, 5 shimmer, 6 embers, 7 the slider's
uniform float glow_amount = 0.0;      // the Glow slider, 0 to 1 (glow_kind 7)
uniform vec3 glow_tint : source_color = vec3(0.5, 0.8, 1.0);  // the glow's colour, chosen (glow_kind 7)
uniform float bright = 1.0;           // the Brightness slider: the model's colours darker or brighter
uniform float vivid = 1.0;            // the Colour slider: 0 grey, 1 as painted, 2 twice as strong
uniform vec3 tint : source_color = vec3(1.0);  // the Tint slider: warm to cool
uniform vec3 accent : source_color = vec3(0.5, 0.8, 1.0);  // the model's own strongest colour (measured)
uniform float scale = 6.0;            // noise across the model (set from its size)
uniform vec3 centre = vec3(0.0);      // the model's middle and half its length, in its own space
uniform float half_length = 1.0;

varying vec3 here;
varying vec3 facing;

void vertex() {
	here = VERTEX;
	facing = NORMAL;
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float sum = 0.0;
	float part = 0.5;
	for (int i = 0; i < 4; i++) {
		sum += part * noise(p);
		p *= 2.03;
		part *= 0.5;
	}
	return sum;
}

vec3 to_linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

vec3 rainbow(float h) {
	return 0.5 + 0.5 * cos(6.28318 * (h + vec3(0.0, 0.33, 0.67)));
}

void fragment() {
	vec3 base = colour.rgb * texture(picture, UV).rgb;
	if (use_corners) {
		base *= corners_srgb ? to_linear(COLOR.rgb) : COLOR.rgb;
	}
	base = max(mix(vec3(dot(base, vec3(0.2126, 0.7152, 0.0722))), base, vivid), vec3(0.0)) * bright * tint;
	float high = max(base.r, max(base.g, base.b));
	float low = min(base.r, min(base.g, base.b));
	float strong = high > 0.0001 ? (high - low) / high : 0.0;
	vec3 seen = base;
	float grey = dot(seen, vec3(0.2126, 0.7152, 0.0722));
	seen = mix(seen, mix(vec3(grey), seen, 0.4) * 0.6 + vec3(0.35), silver);
	vec3 n = normalize(facing);
	vec3 p = here * scale;
	float blotch = fbm(p);
	float streak = fbm(vec3(p.x * 2.0, p.y * 0.35, p.z * 2.0));
	float along = clamp((here.z - centre.z) / max(half_length, 0.0001), -1.0, 1.0);  // -1 nose, +1 tail
	// Where each wear gathers.
	float gathers = 0.5 - 0.5 * n.y;                       // grime: underneath
	if (wear_kind == 1) { gathers = 0.4 * gathers + 0.6 * streak; }          // rust: in runs
	if (wear_kind == 2) { gathers = smoothstep(-0.3, 1.0, along); }          // soot: towards the back
	if (wear_kind == 3) { gathers = smoothstep(-0.1, 0.8, n.y); }            // moss: on top
	float dirt = blotch * 0.6 + streak * 0.2 + gathers * 0.45;
	float edge = mix(1.0, 0.5, wear);
	float caked = smoothstep(edge, edge + 0.12, dirt) * step(0.001, wear);
	vec3 crust = grime * (0.6 + 0.8 * noise(p * 4.0));
	seen *= mix(1.0, 0.82, wear);                           // dulled all over as it ages
	seen += vec3(step(0.86, noise(p * 14.0)) * 0.12 * wear * (1.0 - caked));  // scratches through the paint
	ALBEDO = mix(seen, crust, caked * 0.92);
	METALLIC = mix(metal, wear_kind == 1 ? 0.2 : 0.0, caked);
	ROUGHNESS = mix(rough, 1.0, caked);
	CLEARCOAT = coat * (1.0 - caked);
	CLEARCOAT_ROUGHNESS = 0.1;
	// Glows.
	float lit = smoothstep(0.35, 0.7, strong) * smoothstep(0.2, 0.55, high);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 shine = vec3(0.0);
	if (glow_kind == 1) {
		shine = base * lit * 4.0;
	} else if (glow_kind == 2) {
		shine = base * lit * 5.0 * (0.25 + 0.75 * (0.5 + 0.5 * sin(TIME * 2.0)));
	} else if (glow_kind == 3) {
		shine = accent * rim * (2.5 + 0.5 * sin(TIME * 1.3));
	} else if (glow_kind == 4) {
		vec3 g = 0.5 - abs(fract(p * 0.7) - 0.5);           // how far from the nearest seam on each axis
		float seam = 1.0 - smoothstep(0.0, 0.035, min(min(g.x, g.y), g.z));
		float run = 0.55 + 0.45 * sin(TIME * 1.5 - along * 6.0);  // a pulse running nose to tail
		ALBEDO = mix(ALBEDO, ALBEDO * 0.4, seam);
		shine = accent * seam * run * 3.5;
	} else if (glow_kind == 5) {
		vec3 film = rainbow(rim * 1.5 + dot(n, vec3(0.3, 0.6, 0.2)) + TIME * 0.08);
		ALBEDO = mix(ALBEDO, ALBEDO * film * 1.4, 0.5);
		shine = film * rim * 1.4;
	} else if (glow_kind == 6) {
		float crack = 1.0 - smoothstep(0.0, 0.03, abs(fbm(p * 1.3) - 0.5));
		float flicker = 0.65 + 0.35 * sin(TIME * 3.0 + blotch * 25.0);
		ALBEDO = mix(ALBEDO, ALBEDO * 0.3, crack);
		shine = vec3(1.0, 0.35, 0.08) * crack * flicker * 4.0;
	}
	if (glow_kind == 7) {  // its bright parts lit from inside and a soft edge, both in the chosen colour
		shine = (mix(base, glow_tint, 0.6) * lit * 5.0 + glow_tint * rim * 1.6) * glow_amount;
	}
	EMISSION = shine;
}
