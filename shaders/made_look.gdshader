// A made ship's look (scripts/ship/ship_looks.gd): the model's own colours (on its corners, or its
// picture), in a finish (how shiny, how metal), a wear (grime from noise in the model's own space,
// heavier underneath and in streaks) and a glow from within for its bright, strongly coloured parts.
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
uniform vec3 grime : source_color = vec3(0.24, 0.19, 0.13);
uniform float glow = 0.0;
uniform float scale = 6.0;            // noise across the model (set from its size)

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

void fragment() {
	vec3 base = colour.rgb * texture(picture, UV).rgb;
	if (use_corners) {
		base *= corners_srgb ? to_linear(COLOR.rgb) : COLOR.rgb;
	}
	float high = max(base.r, max(base.g, base.b));
	float low = min(base.r, min(base.g, base.b));
	float strong = high > 0.0001 ? (high - low) / high : 0.0;
	vec3 seen = base;
	float grey = dot(seen, vec3(0.2126, 0.7152, 0.0722));
	seen = mix(seen, mix(vec3(grey), seen, 0.4) * 0.6 + vec3(0.35), silver);
	// Grime: blotches, streaks running down, and more of it underneath.
	vec3 p = here * scale;
	float blotch = fbm(p);
	float streak = fbm(vec3(p.x * 2.0, p.y * 0.35, p.z * 2.0));
	float under = 0.5 - 0.5 * normalize(facing).y;
	float dirt = blotch * 0.55 + streak * 0.3 + under * 0.25;
	float caked = smoothstep(1.05 - wear, 1.25 - wear * 0.8, dirt) * step(0.001, wear);
	ALBEDO = mix(seen, seen * 0.35 + grime * 0.5, caked * 0.9);
	METALLIC = mix(metal, 0.0, caked);
	ROUGHNESS = mix(rough, 1.0, caked);
	CLEARCOAT = coat * (1.0 - caked);
	CLEARCOAT_ROUGHNESS = 0.1;
	float lit = smoothstep(0.35, 0.7, strong) * smoothstep(0.2, 0.55, high);
	EMISSION = base * lit * glow * 4.0;
}
