shader_type sky;

uniform vec4 space_color : source_color = vec4(0.012, 0.016, 0.032, 1.0);
uniform vec4 nebula_color_a : source_color = vec4(0.10, 0.16, 0.34, 1.0);
uniform vec4 nebula_color_b : source_color = vec4(0.30, 0.11, 0.26, 1.0);
uniform float nebula_strength : hint_range(0.0, 1.0) = 0.35;
uniform float star_brightness : hint_range(0.0, 4.0) = 1.4;
uniform float star_amount : hint_range(0.0, 1.0) = 0.13;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = smoothstep(0.0, 1.0, fract(p));
	return mix(
		mix(mix(hash(cell), hash(cell + vec3(1, 0, 0)), f.x),
			mix(hash(cell + vec3(0, 1, 0)), hash(cell + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(cell + vec3(0, 0, 1)), hash(cell + vec3(1, 0, 1)), f.x),
			mix(hash(cell + vec3(0, 1, 1)), hash(cell + vec3(1, 1, 1)), f.x), f.y),
		f.z);
}

float cloud(vec3 p) {
	return noise(p) * 0.55 + noise(p * 2.1) * 0.28 + noise(p * 4.3) * 0.17;
}

// Each grid cell crossed by the sky sphere may hold one star. Stars stay near the middle of
// their cell, so a star is never cut off at a cell edge and no neighbours need checking.
vec3 stars(vec3 direction, float grid, float size, float amount) {
	vec3 cell = floor(direction * grid);
	vec3 seed = cell + grid;
	if (hash(seed) > amount) {
		return vec3(0.0);
	}
	vec3 star = cell + 0.4 + 0.2 * vec3(hash(seed + 11.0), hash(seed + 23.0), hash(seed + 37.0));
	if (abs(length(star) - grid) > 0.2) {
		return vec3(0.0);
	}
	float glow = smoothstep(size, 0.0, distance(direction * grid, normalize(star) * grid));
	float magnitude = mix(0.12, 1.0, pow(hash(seed + 51.0), 4.0));
	vec3 tint = mix(vec3(1.0, 0.82, 0.66), vec3(0.68, 0.82, 1.0), hash(seed + 67.0));
	return tint * glow * magnitude;
}

void sky() {
	float band = smoothstep(0.42, 0.78, cloud(EYEDIR * 1.7 + 4.0));
	vec3 nebula = mix(nebula_color_a.rgb, nebula_color_b.rgb, noise(EYEDIR * 2.3 + 19.0));
	COLOR = space_color.rgb + nebula * band * nebula_strength;
	COLOR += stars(EYEDIR, 90.0, 0.17, star_amount) * star_brightness;
	COLOR += stars(EYEDIR, 37.0, 0.10, star_amount) * star_brightness * 2.0;
}
