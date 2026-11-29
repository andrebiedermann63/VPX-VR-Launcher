// Menger sponge walls. Colors after the blue / violet / gold look of the reference picture.
// CUSTOM0.r per vertex = face id (0..5) + baked shading (0..1) * 0.99
//   face id: 0 = +X, 1 = -X, 2 = +Y (floors), 3 = -Y (ceilings), 4 = +Z, 5 = -Z
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 color_side  : source_color = vec3(0.22, 0.27, 0.62);   // walls facing left/right
uniform vec3 color_front : source_color = vec3(0.31, 0.26, 0.58);   // walls facing front/back
uniform vec3 color_up    : source_color = vec3(0.74, 0.61, 0.27);   // floors (gold)
uniform vec3 color_down  : source_color = vec3(0.45, 0.38, 0.19);   // ceilings (dark gold)
uniform vec3 fog_color   : source_color = vec3(0.035, 0.04, 0.12);
uniform float fog_density = 0.07;
uniform float voxel_size = 0.444444;
uniform float line_strength = 0.3;

varying flat float v_face;
varying float v_shade;
varying vec3 v_local;

void vertex() {
	float c = CUSTOM0.r;
	v_face = floor(c);
	v_shade = (c - v_face) / 0.99;
	v_local = VERTEX;
}

void fragment() {
	int f = int(v_face + 0.5);
	vec3 col = color_front;
	vec2 uv = v_local.xy;
	if (f <= 1) {
		col = color_side;
		uv = v_local.yz;
	} else if (f == 2) {
		col = color_up;
		uv = v_local.xz;
	} else if (f == 3) {
		col = color_down;
		uv = v_local.xz;
	}

	float dist = length(VERTEX);

	// Thin tile lines on the finest cubes, faded out with distance (no shimmer in VR).
	// The sponge has an odd number of cubes per edge, so cube borders sit at x.5.
	vec2 cell = abs(fract(uv / voxel_size + 0.5) - 0.5);
	float edge = max(cell.x, cell.y);
	float w = fwidth(edge) * 1.5;
	float line = smoothstep(0.45 - w, 0.47 + w, edge);
	float fade = 1.0 - smoothstep(3.0, 12.0, dist);
	col *= 1.0 - line * line_strength * fade;

	col *= v_shade;

	float fog = 1.0 - exp(-dist * fog_density);
	ALBEDO = mix(col, fog_color, fog);
}
