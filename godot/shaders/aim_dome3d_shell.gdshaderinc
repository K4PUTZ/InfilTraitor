// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) — the dome's SHELL as a pattern of marks. Three patterns (`shell_pattern`,
// AIM_DOME_PATTERN):
//   0  the occlusion cutaway's own: a screen-space 4x4 Bayer (`Board3DLive`'s `cut_bayer`). Flat: it does not follow the sphere, and an
//      image scaled by a factor that is not a whole number (a screenshot shrunk to fit, a sheet at 1.5x) turns its 1-px dots into square
//      moiré zones (Director, 2026-11-29: "não parece esférico. Consigo ver claramente zonas quadradas, onde o padrão muda").
//   1  DOTS on the sphere, a halftone: a dot's area is its cell's density x `dot_size` (round 3: "menorzinhas e menos densas").
//   2  LEDs on the sphere, the default (the Director's pick, 2026-11-29): the cutaway dither's little crosses ("+" and "x", 3 x 3
//      pixels), all the same, one per mark; only the mark's place on the sphere and its brightness change, the brightness carrying
//      the motion like an LED panel (Director, round 3).
// Marks sit on rings of latitude, each ring holding as many as its circumference fits, every other ring offset by half (`shell_mark`).
// With `shell_drift` (AIM_DOME_DRIFT) they slide along the meridians AGAINST the curtain instead: fixed columns, thinned toward the
// pole where the columns converge (the marks fade in and out there instead of popping).
// The density (pattern 1's size, pattern 2's brightness) climbs toward the silhouette, which is what makes a bubble read as one. The
// walls still cut the shell (`dome_reaches()`, the same rays as every pass). Two shaders include this: `aim_dome3d_shell` (depth-tested:
// the shell stands IN the world) and `aim_dome3d_shell_ghost` (AIM_DOME_GHOST: a sparse copy where something hides the shell). The
// motion is a function of TIME, no CPU, decided per MARK so a mark is never cut: `shell_motion` (AIM_DOME_MOTION) 1 curtain
// (`shell_flow` 1 up, -1 down: AIM_DOME_FLOW), 2 pulse, 3 shimmer.
#include "res://godot/shaders/aim_dome3d.gdshaderinc"
uniform float shell_density = 0.30;      // share of the shell drawn, mid-shell
uniform float shell_rim_density = 0.90;  // at the silhouette
uniform float shell_rim_power = 3.0;     // how fast the density climbs toward the silhouette
uniform float shell_alpha = 0.85;        // one drawn pixel's opacity
uniform int shell_pattern = 2;
uniform float shell_cell_px = 1.0;       // pattern 0: the dither cell, screen pixels (the cutaway's is 1)
uniform float dot_spacing_gu = 0.13;     // pattern 1: the dots' pitch, GU
uniform float dot_size = 0.45;           // pattern 1: the share of its cell's density a dot's area takes
uniform float led_spacing_gu = 0.09;     // pattern 2: the LEDs' pitch, GU
uniform float led_arm_px = 1.0;          // pattern 2: a glyph's arm, pixels (1 = a 3 x 3 cross)
uniform int led_glyph = 2;               // pattern 2: 0 "+", 1 "x", 2 both, alternating as the cutaway's dither shows them
uniform float led_floor = 0.15;          // pattern 2: an unlit LED's share of the light
uniform int shell_drift = 0;             // 1: the marks slide along the meridians against the curtain
uniform float drift_speed = 0.35;        // marks per second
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

// The mark (a dot or an LED) a point of the shell belongs to: its centre on the unit sphere, an id that stays with it, and a fade
// (1 = fully shown). `dphi` is the pitch in radians.
void shell_mark(vec3 n, float dphi, out vec3 n_c, out vec2 id, out float fade) {
	float phi = asin(clamp(n.y, 0.0, 1.0));
	float theta = atan(n.z, n.x);
	float phi_c;
	float theta_c;
	fade = 1.0;
	if (shell_drift == 0) {
		// rings of latitude, each with as many marks as its circumference fits, every other ring offset by half a mark
		float ring = floor(phi / dphi);
		phi_c = min((ring + 0.5) * dphi, PI * 0.5);
		float count = max(1.0, floor(TAU * cos(phi_c) / dphi + 0.5));
		float cell_w = TAU / count;
		float off = 0.5 * mod(ring, 2.0);
		float j = floor((theta + PI) / cell_w - off);
		theta_c = (j + 0.5 + off) * cell_w - PI;
		id = vec2(ring, j);
	} else {
		// fixed columns, as many as the equator holds; along each, marks slide against the curtain (it runs `shell_flow`)
		float cols = max(1.0, floor(TAU / dphi + 0.5));
		float cell_w = TAU / cols;
		float col = floor((theta + PI) / cell_w);
		theta_c = (col + 0.5) * cell_w - PI;
		float shift = shell_flow * drift_speed * TIME + shell_hash(vec2(col, 3.0));
		float k = floor(phi / dphi + shift);
		phi_c = (k + 0.5 - shift) * dphi;
		id = vec2(col, k);
		// the columns converge at the pole: a mark is kept with the chance cos(latitude), fading at the edge of its chance
		float keep = shell_hash(id + 0.37);
		fade = smoothstep(keep - 0.08, keep + 0.08, cos(phi_c));
	}
	n_c = vec3(cos(phi_c) * cos(theta_c), sin(phi_c), cos(phi_c) * sin(theta_c));
}

// A point of the unit shell (model space) in the projection's own pixels (its y may run either way; `px_sign` says which).
vec2 shell_px(vec3 p, mat4 proj, mat4 view, mat4 model, vec2 vp) {
	vec4 clip = proj * (view * (model * vec4(p, 1.0)));
	return (clip.xy / clip.w * 0.5 + 0.5) * vp;
}

void vertex() {
	v_p = VERTEX * vertex_scale;
}

void fragment() {
	vec3 n = normalize(v_p);
	// Taken before any discard, so every lane of the quad still has them: the dots' antialiasing (the screen rate of the continuous
	// direction, not of a mark's distance, which jumps at a cell's edge) and which way the projection's pixels run against FRAGCOORD.
	float aa = max(length(fwidth(n)) * 0.7, 1e-5);
	vec2 px_self = shell_px(n, PROJECTION_MATRIX, VIEW_MATRIX, MODEL_MATRIX, VIEWPORT_SIZE);
	vec2 px_sign = vec2(dFdx(px_self.x) < 0.0 ? -1.0 : 1.0, dFdy(px_self.y) < 0.0 ? -1.0 : 1.0);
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
		float dphi = (shell_pattern == 2 ? led_spacing_gu : dot_spacing_gu) / radius;
		vec3 n_c;
		vec2 id;
		float fade;
		shell_mark(n, dphi, n_c, id, fade);
		// The mark's density is ONE value, read at its centre: its own facing, its own motion.
		float facing_c = max(dot(normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n_c, 0.0)).xyz), VIEW), 0.0);
		float dens = clamp(shell_dens(n_c, facing_c, id), 0.0, 1.0);
		if (shell_pattern == 1) {
			float r = dphi * sqrt(dens * dot_size / PI);  // a halftone: the dot's area follows its cell's density
			float cov = (1.0 - smoothstep(r - aa, r + aa, length(n - n_c))) * fade;
			if (cov <= 0.001) {
				discard;
			}
			ALBEDO = dome_linear();
			ALPHA = shell_alpha * cov;
		} else {
			// The LED's centre snapped to a pixel, both read in the projection's own pixels, so every fragment of a mark agrees on it.
			vec2 c = floor(shell_px(n_c, PROJECTION_MATRIX, VIEW_MATRIX, MODEL_MATRIX, VIEWPORT_SIZE)) + 0.5;
			vec2 f = vec2(px_sign.x > 0.0 ? FRAGCOORD.x : VIEWPORT_SIZE.x - FRAGCOORD.x,
					px_sign.y > 0.0 ? FRAGCOORD.y : VIEWPORT_SIZE.y - FRAGCOORD.y);
			vec2 o = abs(f - c);
			float arm = led_arm_px + 0.5;
			bool plus = (o.x < arm && o.y < 0.5) || (o.x < 0.5 && o.y < arm);
			bool ex = abs(o.x - o.y) < 0.5 && o.x < arm;
			bool use_plus = led_glyph == 0 || (led_glyph == 2 && mod(id.x + id.y, 2.0) < 0.5);
			if (!(use_plus ? plus : ex) || fade <= 0.001) {
				discard;
			}
			// the motion is the brightness: a lit LED is brighter and more opaque, an unlit one barely there
			float lit = clamp(dens / 0.6, 0.0, 1.0);
			ALBEDO = dome_linear() * mix(0.7, 1.5, lit);
			ALPHA = shell_alpha * mix(led_floor, 1.0, lit) * fade;
		}
	}
}
