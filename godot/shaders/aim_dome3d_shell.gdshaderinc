// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) — the dome's SHELL drawn as the occlusion cutaway ghosts a wall: a
// screen-space 4x4 Bayer dither (`Board3DLive`'s `cut_bayer`), the share of pixels drawn being the shell's density, which climbs
// toward the silhouette (what makes a bubble read as one). The walls still cut it (`dome_reaches()`, the same rays as every pass).
// Two shaders include this: `aim_dome3d_shell` (depth-tested: the shell stands IN the world, a wall in front hides it) and
// `aim_dome3d_shell_ghost` (AIM_DOME_GHOST: a sparse copy over everything, so a dome behind a wall is never lost). The motion is a
// function of TIME, no CPU: `shell_motion` (AIM_DOME_MOTION) 1 curtain, 2 pulse, 3 shimmer.
#include "res://godot/shaders/aim_dome3d.gdshaderinc"
uniform float shell_density = 0.30;      // share of the shell's pixels drawn, mid-shell
uniform float shell_rim_density = 0.90;  // at the silhouette
uniform float shell_rim_power = 3.0;     // how fast the density climbs toward the silhouette
uniform float shell_alpha = 0.85;        // one drawn pixel's opacity
uniform float shell_cell_px = 1.0;       // the dither cell, screen pixels (the cutaway's is 1)
uniform int shell_motion = 1;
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

void vertex() {
	v_p = VERTEX * vertex_scale;
}

void fragment() {
	if (!dome_reaches(v_p)) {
		discard;
	}
	vec3 n = normalize(v_p);
	float facing = max(dot(normalize(NORMAL), VIEW), 0.0);
	float dens = mix(shell_density, shell_rim_density, pow(1.0 - facing, shell_rim_power));
	float h = clamp(v_p.y / radius, 0.0, 1.0);
	vec2 cell = floor(FRAGCOORD.xy / max(shell_cell_px, 1.0));
	if (shell_motion == 1) {
		// curtain: streaks running down the shell, each meridian strip at its own pace, as water down a curtain
		float strip = floor((atan(n.z, n.x) / TAU + 0.5) * 40.0);
		float ph = shell_hash(vec2(strip, 7.0));
		float wave = 0.5 + 0.5 * sin((h * 2.5 + TIME * (0.45 + 0.4 * ph) + ph) * TAU);
		dens *= mix(0.35, 1.45, wave);
	} else if (shell_motion == 2) {
		// pulse: a band climbs from the floor to the pole while the world's ring runs from the heart to the rim
		float ph = fract(TIME / 1.6);
		dens = mix(dens, 1.0, exp(-pow((h - ph) / 0.07, 2.0)) * (1.0 - 0.6 * ph));
	} else if (shell_motion == 3) {
		// shimmer: the density breathes and a few cells spark
		dens *= 0.85 + 0.15 * sin(TIME * 2.4);
		dens += step(0.985, shell_hash(cell + floor(TIME * 6.0))) * 0.8;
	}
#ifdef AIM_DOME_GHOST
	dens *= ghost_density;
#endif
	if (dens <= shell_bayer(cell)) {
		discard;
	}
	ALBEDO = dome_linear();
	ALPHA = shell_alpha;
}
