// Smooth 3D value noise and its fractal sum, for a sphere's surface: sampled at a point on the sphere, so there's
// no seam and no pinch at the poles. Every value from a whole-number hash (as the starfield's), never a float hash.

float n3_hash(vec3 p) {
	uvec3 q = uvec3(ivec3(floor(p)) + ivec3(1 << 20));
	q = q * 1664525u + 1013904223u;
	q.x += q.y * q.z; q.y += q.z * q.x; q.z += q.x * q.y;
	q ^= q >> 16u;
	q.x += q.y * q.z;
	return float(q.x & 0xFFFFu) / 65535.0;
}

float n3_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(n3_hash(i), n3_hash(i + vec3(1, 0, 0)), f.x), mix(n3_hash(i + vec3(0, 1, 0)), n3_hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(n3_hash(i + vec3(0, 0, 1)), n3_hash(i + vec3(1, 0, 1)), f.x), mix(n3_hash(i + vec3(0, 1, 1)), n3_hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float n3_fbm(vec3 p) {
	float total = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 5; i++) {
		total += amp * n3_noise(p);
		p = p * 2.03 + vec3(11.7);
		amp *= 0.5;
	}
	return total;
}
