// The sky round every system (concept: "The sky"): background stars coloured by temperature, a few
// bright, and the galaxy's band, a glowing strip with dark dust lanes, lying the same way from every
// system. Drawn here from settings code's dice choose (galaxy.gd), so a sky costs nothing to make.
// Nebulae, clusters and the rare headline objects come with the AI's sky layer.
shader_type sky;

uniform vec3 band_normal = vec3(0.3, 0.9, 0.2);
uniform float star_density : hint_range(0.0, 1.0) = 0.6;
uniform float band_strength : hint_range(0.0, 2.0) = 0.55;
uniform vec3 band_colour : source_color = vec3(0.78, 0.72, 0.88);
uniform float seed = 0.0;

// Whole-number hashes (pcg3d): every cell corner gets exactly the same value whichever cell asks.
// The old float hash (fract of big numbers) came out a little different when the compiler reordered
// its sums, so neighbouring cells disagreed about a shared corner: sharp triangles in the band's clouds.
uvec3 pcg3d(uvec3 v) {
	v = v * 1664525u + 1013904223u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	v ^= v >> 16u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	return v;
}

uvec3 cell_key(vec3 p) {
	return uvec3(ivec3(floor(p))) + uvec3(uint(seed * 1000.0));
}

float hash13(vec3 p) {
	uvec3 h = pcg3d(cell_key(p));
	return float(h.x ^ h.y ^ h.z) / 4294967295.0;
}

vec3 hash33(vec3 p) {
	return vec3(pcg3d(cell_key(p))) / 4294967295.0;
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// One layer of stars: at most one in each cell of a grid laid over the sky.
vec3 stars(vec3 dir, float scale, float chance, float bright) {
	vec3 p = dir * scale;
	vec3 cell = floor(p);
	if (hash13(cell) > chance) {
		return vec3(0.0);
	}
	vec3 at = 0.2 + 0.6 * hash33(cell);
	float d = length(fract(p) - at);
	float size = 0.1 + 0.12 * hash13(cell + 7.0);
	float b = pow(smoothstep(size, 0.0, d), 1.6);
	float temperature = hash13(cell + 3.0);
	vec3 tint = mix(vec3(1.0, 0.72, 0.52), vec3(0.68, 0.8, 1.0), temperature);
	tint = mix(tint, vec3(1.0), 0.45);
	return tint * b * bright * (0.4 + 2.2 * pow(hash13(cell + 11.0), 8.0));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float across = dot(dir, normalize(band_normal));
	float band = exp(-across * across / (0.2 * 0.2));
	float clouds = fbm(dir * 3.5);
	float dust = smoothstep(0.48, 0.72, fbm(dir * 6.5 + 5.0));
	vec3 col = vec3(0.004, 0.005, 0.013);
	col += band_colour * band * band_strength * (0.2 + 0.8 * clouds) * (1.0 - 0.8 * dust);
	col += stars(dir, 55.0, 0.03 + 0.03 * star_density, 1.6);
	col += stars(dir, 130.0, 0.06 + 0.12 * star_density, 0.9) * (1.0 + 1.5 * band * (1.0 - dust));
	col += stars(dir, 260.0, 0.05 + 0.2 * star_density, 0.55) * (0.6 + 2.5 * band * (1.0 - dust));
	COLOR = col;
}
