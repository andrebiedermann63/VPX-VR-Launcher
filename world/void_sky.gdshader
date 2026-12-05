// Deep blue void with sparse gold and white stars, seen through the sponge openings.
shader_type sky;

uniform vec3 color_top    : source_color = vec3(0.05, 0.06, 0.17);
uniform vec3 color_bottom : source_color = vec3(0.015, 0.018, 0.06);
uniform vec3 star_white   : source_color = vec3(0.95, 0.93, 0.85);
uniform vec3 star_gold    : source_color = vec3(0.95, 0.78, 0.35);
uniform float star_density = 0.012;   // share of cells with a star
uniform float star_scale = 180.0;
// true = in the reflections (radiance pass) the sky is a bright photo studio instead of the dark
// void, so polished metal (the golden wings) shines. The visible background does not change.
uniform bool studio_reflections = false;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

vec3 studio(vec3 d) {
	// dark floor, warm bright ceiling, two soft boxes left and right
	vec3 col = mix(vec3(0.03, 0.03, 0.04), vec3(0.95, 0.9, 0.8), smoothstep(-0.3, 0.9, d.y));
	float az = atan(d.x, d.z);
	float box1 = exp(-pow((az - 1.2) * 2.5, 2.0)) * smoothstep(-0.1, 0.4, d.y);
	float box2 = exp(-pow((az + 2.0) * 2.5, 2.0)) * smoothstep(-0.1, 0.4, d.y);
	return col + vec3(1.6, 1.5, 1.35) * box1 + vec3(1.1, 1.1, 1.2) * box2;
}

void sky() {
	// Note: Godot does not allow "return" in sky(), so this is an if/else (v17-v22 had a
	// return here: the shader did not compile at all, see HANDOFF history 43).
	vec3 d = normalize(EYEDIR);
	if (AT_CUBEMAP_PASS && studio_reflections) {
		COLOR = studio(d);
	} else {
		vec3 col = mix(color_bottom, color_top, smoothstep(-0.6, 0.8, d.y));

		vec3 p = d * star_scale;
		vec3 cell = floor(p);
		float h = hash(cell);
		if (h < star_density) {
			vec3 jitter = vec3(hash(cell + 11.3), hash(cell + 27.1), hash(cell + 41.7)) - 0.5;
			float dd = length(p - (cell + 0.5 + jitter * 0.6));
			float s = smoothstep(0.4, 0.0, dd);
			vec3 sc = (hash(cell + 5.9) > 0.6) ? star_gold : star_white;
			col += sc * s * (0.4 + 0.6 * hash(cell + 3.3));
		}
		COLOR = col;
	}
}
