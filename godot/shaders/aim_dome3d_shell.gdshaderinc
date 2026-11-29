// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) — the dome's SHELL as a pattern of dots. Two patterns (`shell_pattern`,
// AIM_DOME_PATTERN):
//   0  the occlusion cutaway's own: a screen-space 4x4 Bayer (`Board3DLive`'s `cut_bayer`). Flat: it does not follow the sphere, and an
//      image scaled by a factor that is not a whole number (a screenshot shrunk to fit, a sheet at 1.5x) turns its 1-px dots into square
//      moiré zones (Director, 2026-11-29: "não parece esférico. Consigo ver claramente zonas quadradas, onde o padrão muda").
//   1  dots ON the sphere: rings of latitude `dot_spacing_gu` apart, each holding as many dots as its circumference fits, every other
//      ring offset by half a dot; a dot's area is the density of its cell (a halftone). The dots are world-sized and antialiased: they
//      narrow toward the silhouette with the sphere, and scaling the image does not break them up.
// The density climbs toward the silhouette (what makes a bubble read as one). The walls still cut the shell (`dome_reaches()`, the same
// rays as every pass). Two shaders include this: `aim_dome3d_shell` (depth-tested: the shell stands IN the world, a wall in front hides
// it) and `aim_dome3d_shell_ghost` (AIM_DOME_GHOST: a sparse copy over everything, so a dome behind a wall is never lost). The motion
// is a function of TIME, no CPU, and on pattern 1 it is decided per DOT so a dot is never cut: `shell_motion` (AIM_DOME_MOTION)
// 1 curtain (`shell_flow` 1 up, -1 down: AIM_DOME_FLOW), 2 pulse, 3 shimmer.
#include "res://godot/shaders/aim_dome3d.gdshaderinc"
uniform float shell_density = 0.30;      // share of the shell drawn, mid-shell
uniform float shell_rim_density = 0.90;  // at the silhouette
uniform float shell_rim_power = 3.0;     // how fast the density climbs toward the silhouette
uniform float shell_alpha = 0.85;        // one drawn pixel's opacity
uniform int shell_pattern = 1;
uniform float shell_cell_px = 1.0;       // pattern 0: the dither cell, screen pixels (the cutaway's is 1)
uniform float dot_spacing_gu = 0.10;     // pattern 1: the dots' pitch, GU
uniform int shell_motion = 1;
uniform float shell_flow = 1.0;          // the curtain's direction: 1 up, -1 down
uniform float ghost_density = 0.35;      // the ghost draws this share of the main pass's density

float shell_bayer(vec2 cell) {
	int bx = int(mod(cell.x, 4.0));
	int by = int(mod(cell.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}

float shell_hash(vec2 c) {
	return fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453);
}

// The density at a point of the shell (`n`, its unit direction in model space) seen at `facing` (N.V): the climb toward the
// silhouette, then the motion. `spark` keys the shimmer's random sparks.
float shell_dens(vec3 n, float facing, vec2 spark) {
	float dens = mix(shell_density, shell_rim_density, pow(1.0 - facing, shell_rim_power));
	float h = clamp(n.y, 0.0, 1.0);
	if (shell_motion == 1) {
		// curtain: bands running along the meridians, each strip at its own pace, as water on a curtain
		float strip = floor((atan(n.z, n.x) / TAU + 0.5) * 40.0);
		float ph = shell_hash(vec2(strip, 7.0));
		float wave = 0.5 + 0.5 * sin((h * 2.5 - shell_flow * TIME * (0.45 + 0.4 * ph) + ph) * TAU);
		dens *= mix(0.35, 1.45, wave);
	} else if (shell_motion == 2) {
		// pulse: a band climbs from the floor to the pole while the world's ring runs from the heart to the rim
		float ph = fract(TIME / 1.6);
		dens = mix(dens, 1.0, exp(-pow((h - ph) / 0.07, 2.0)) * (1.0 - 0.6 * ph));
	} else if (shell_motion == 3) {
		// shimmer: the density breathes and a few sparks flash
		dens *= 0.85 + 0.15 * sin(TIME * 2.4);
		dens += step(0.985, shell_hash(spark + floor(TIME * 6.0))) * 0.8;
	}
#ifdef AIM_DOME_GHOST
	dens *= ghost_density;
#endif
	return dens;
}

void vertex() {
	v_p = VERTEX * vertex_scale;
}

void fragment() {
	vec3 n = normalize(v_p);
	// The dots' antialiasing: the screen rate of the continuous direction (not of a dot's distance, which jumps at a cell's edge),
	// taken before any discard so every lane of the quad still has it.
	float aa = max(length(fwidth(n)) * 0.7, 1e-5);
	if (!dome_reaches(v_p)) {
		discard;
	}
	if (shell_pattern == 0) {
		vec2 cell = floor(FRAGCOORD.xy / max(shell_cell_px, 1.0));
		float facing = max(dot(normalize(NORMAL), VIEW), 0.0);
		if (shell_dens(n, facing, cell) <= shell_bayer(cell)) {
			discard;
		}
		ALBEDO = dome_linear();
		ALPHA = shell_alpha;
	} else {
		// The dot this fragment belongs to: its ring of latitude, then its place along the ring.
		float dphi = dot_spacing_gu / radius;
		float ring = floor(asin(clamp(n.y, 0.0, 1.0)) / dphi);
		float phi_c = min((ring + 0.5) * dphi, PI * 0.5);
		float count = max(1.0, floor(TAU * cos(phi_c) / dphi + 0.5));
		float cell_w = TAU / count;
		float off = 0.5 * mod(ring, 2.0);
		float j = floor((atan(n.z, n.x) + PI) / cell_w - off);
		float theta_c = (j + 0.5 + off) * cell_w - PI;
		vec3 n_c = vec3(cos(phi_c) * cos(theta_c), sin(phi_c), cos(phi_c) * sin(theta_c));
		// The dot's size is ONE value, read at its centre: its own facing, its own motion.
		float facing_c = max(dot(normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n_c, 0.0)).xyz), VIEW), 0.0);
		float dens = clamp(shell_dens(n_c, facing_c, vec2(ring, j)), 0.0, 1.0);
		float r = dphi * sqrt(dens / PI);  // a halftone: the dot's area is its cell's density
		float dist = length(n - n_c);
		float cov = 1.0 - smoothstep(r - aa, r + aa, dist);
		if (cov <= 0.001) {
			discard;
		}
		ALBEDO = dome_linear();
		ALPHA = shell_alpha * cov;
	}
}
