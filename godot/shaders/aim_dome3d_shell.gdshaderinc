// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) — the dome's SHELL as a pattern of marks. Three patterns (`shell_pattern`,
// AIM_DOME_PATTERN):
//   0  the occlusion cutaway's own: a screen-space 4x4 Bayer (`Board3DLive`'s `cut_bayer`). Flat: it does not follow the sphere, and an
//      image scaled by a factor that is not a whole number (a screenshot shrunk to fit, a sheet at 1.5x) turns its 1-px dots into square
//      moiré zones (Director, 2026-11-29: "não parece esférico. Consigo ver claramente zonas quadradas, onde o padrão muda").
//   1  DOTS on the sphere, a halftone: a dot's area is its cell's density x `dot_size` (round 3: "menorzinhas e menos densas").
//   2  LEDs on the sphere, the default (the Director's pick, 2026-11-29): the cutaway dither's little crosses ("+" and "x", 3 x 3
//      pixels), all the same, one per mark; only the mark's place on the sphere and its brightness change, the brightness carrying
//      the motion like an LED panel (Director, round 3). Round 5: sparser ("cruzinhas mais esparsas") and the brightness levels
//      parameterised (`led_*`, `curtain_*`; the AIM_DOME_GLOW presets).
// Marks sit on rings of latitude, each ring holding as many as its circumference fits, every other ring offset by half (`shell_mark`).
// With `shell_drift` (AIM_DOME_DRIFT) they slide along the meridians AGAINST the curtain instead: fixed columns, thinned toward the
// pole where the columns converge (the marks fade in and out there instead of popping).
// The density (pattern 1's size, pattern 2's brightness) climbs toward the silhouette, which is what makes a bubble read as one. The
// walls still cut the shell (`dome_reaches()`, the same rays as every pass). Two shaders include this: `aim_dome3d_shell` (depth-tested:
// the shell stands IN the world; it also draws the lat/long grid, `shell_grid`, on both faces) and `aim_dome3d_shell_ghost`
// (AIM_DOME_GHOST: a sparse copy where something hides the shell). The motion is a function of TIME, no CPU, decided per MARK so a
// mark is never cut: `shell_motion` (AIM_DOME_MOTION) 1 curtain (`shell_flow` 1 up, -1 down: AIM_DOME_FLOW), 2 pulse, 3 shimmer.
//
// THE ORDER OF THE WORK (Moto g04s, 2026-11-29: the shell cost 3.7 ms and its grid pass 3.4 while the LEDs and lines light a small
// share of the pixels): a pixel first decides whether it draws anything (its LED's glyph, a grid line), and only the pixels that do
// ask the walls (`dome_reaches()`: a loop over every wall near the dome) and compute the curtain. The mark's pixel comes from two
// rows of the model-to-pixel map handed down flat from the vertices (the camera is orthographic, so the map is affine), not from
// three matrix products per pixel; the latitude and longitude are computed once and shared by the marks and the grid.
#include "res://godot/shaders/aim_dome3d.gdshaderinc"
uniform float shell_density = 0.30;      // share of the shell drawn, mid-shell
uniform float shell_rim_density = 0.90;  // at the silhouette
uniform float shell_rim_power = 3.0;     // how fast the density climbs toward the silhouette
uniform float shell_alpha = 0.85;        // one drawn pixel's opacity
uniform int shell_pattern = 2;
uniform float shell_cell_px = 1.0;       // pattern 0: the dither cell, screen pixels (the cutaway's is 1)
uniform float dot_spacing_gu = 0.13;     // pattern 1: the dots' pitch, GU
uniform float dot_size = 0.45;           // pattern 1: the share of its cell's density a dot's area takes
uniform float led_spacing_gu = 0.13;     // pattern 2: the LEDs' pitch, GU (round 5, "mais esparsas": was 0.09)
uniform float led_arm_px = 1.0;          // pattern 2: a glyph's arm, pixels (1 = a 3 x 3 cross)
uniform int led_glyph = 2;               // pattern 2: 0 "+", 1 "x", 2 both, alternating as the cutaway's dither shows them
// Pattern 2's brightness: an LED's `lit` (0..1) is its density over `led_full`, raised to `led_curve`; its colour runs
// `led_dim`..`led_bright` times the dome's, its opacity `led_floor`..1 times `shell_alpha` (the AIM_DOME_GLOW presets set these).
uniform float led_full = 0.6;
uniform float led_curve = 1.0;
uniform float led_dim = 0.7;
uniform float led_bright = 1.5;
uniform float led_floor = 0.15;
uniform int shell_drift = 0;             // 1: the marks slide along the meridians against the curtain
uniform float drift_speed = 0.35;        // marks per second
uniform int shell_motion = 1;
uniform float shell_flow = 1.0;          // the curtain's direction: 1 up, -1 down
// The curtain: a mark's density times `curtain_low`..`curtain_high` as its band passes, the band's profile raised to
// `curtain_sharp` (above 1: narrower bright bands, a darker field between them); `curtain_speed` scales how fast the bands run.
uniform float curtain_low = 0.35;
uniform float curtain_high = 1.45;
uniform float curtain_sharp = 1.0;
uniform float curtain_speed = 1.0;
uniform float ghost_density = 0.35;      // the ghost draws this share of the main pass's density
// The lat/long grid in this pass (`shell_grid` 1, the main shell only): meridians and rings on both faces of the hemisphere.
uniform int shell_grid = 0;
uniform float grid_alpha = 0.45;
uniform float grid_width = 2.4;          // 2D canvas pixels at zoom 1, as every line of the dome
uniform float long_meridians = 12.0;
uniform float lat_rings = 5.0;

// The model-to-pixel map's x and y rows (pixels of the projection, the unit sphere's model space), the same for every vertex.
varying flat vec4 v_row_x;
varying flat vec4 v_row_y;

float shell_bayer(vec2 cell) {
	int bx = int(mod(cell.x, 4.0));
	int by = int(mod(cell.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}

float shell_hash(vec2 c) {
	return fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453);
}

// The density at a point of the shell: `h` its height on the unit sphere (0 at the floor, 1 at the pole), `theta` its longitude,
// `facing` N.V there; the climb toward the silhouette, then the motion. `spark` keys the shimmer's random sparks.
float shell_dens(float h, float theta, float facing, vec2 spark) {
	float dens = mix(shell_density, shell_rim_density, pow(1.0 - facing, shell_rim_power));
	if (shell_motion == 1) {
		// curtain: bands running along the meridians, each strip at its own pace, as water on a curtain
		float strip = floor((theta / TAU + 0.5) * 40.0);
		float ph = shell_hash(vec2(strip, 7.0));
		float wave = 0.5 + 0.5 * sin((h * 2.5 - shell_flow * curtain_speed * TIME * (0.45 + 0.4 * ph) + ph) * TAU);
		dens *= mix(curtain_low, curtain_high, pow(wave, curtain_sharp));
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

// The mark (a dot or an LED) a point of the shell at latitude `phi`, longitude `theta` belongs to: its centre on the unit sphere and
// its longitude, an id that stays with it, and a fade (1 = fully shown). `dphi` is the pitch in radians.
void shell_mark(float phi, float theta, float dphi, out vec3 n_c, out float theta_c, out vec2 id, out float fade) {
	float phi_c;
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

// A mark's density: ONE value, read at its centre (its own facing, its own motion), so a mark is never cut.
float mark_density(vec3 n_c, float theta_c, vec2 id, mat4 view, mat4 model, vec3 view_dir) {
	float facing_c = max(dot(normalize((view * (model * vec4(n_c, 0.0))).xyz), view_dir), 0.0);
	return clamp(shell_dens(clamp(n_c.y, 0.0, 1.0), theta_c, facing_c, id), 0.0, 1.0);
}

void vertex() {
	v_p = VERTEX * vertex_scale;
	// The projection of a unit-sphere point to the projection's own pixels, (clip.xy * 0.5 + 0.5) * viewport, as two rows: clip.w is
	// 1 under the orthographic camera, so the map is affine and a dot product with (p, 1) gives the pixel.
	mat4 mvp = PROJECTION_MATRIX * MODELVIEW_MATRIX;
	v_row_x = vec4(mvp[0][0], mvp[1][0], mvp[2][0], mvp[3][0]) * (0.5 * VIEWPORT_SIZE.x) + vec4(0.0, 0.0, 0.0, 0.5 * VIEWPORT_SIZE.x);
	v_row_y = vec4(mvp[0][1], mvp[1][1], mvp[2][1], mvp[3][1]) * (0.5 * VIEWPORT_SIZE.y) + vec4(0.0, 0.0, 0.0, 0.5 * VIEWPORT_SIZE.y);
}

void fragment() {
	vec3 n = normalize(v_p);
	float phi = asin(clamp(n.y, 0.0, 1.0));
	float theta = atan(n.z, n.x);
	// Every derivative before the first discard, so every lane of the quad still has them: which way the projection's pixels run
	// against FRAGCOORD (the LEDs), the dots' antialiasing, the grid's line widths.
	vec2 q = vec2(dot(v_row_x, vec4(n, 1.0)), dot(v_row_y, vec4(n, 1.0)));
	vec2 px_sign = vec2(dFdx(q.x) < 0.0 ? -1.0 : 1.0, dFdy(q.y) < 0.0 ? -1.0 : 1.0);
	float aa = 1e-5;
	if (shell_pattern == 1) {
		aa = max(length(fwidth(n)) * 0.7, 1e-5);
	}
	float grid_cov = 0.0;
	if (shell_grid == 1) {
		float w = grid_width * px_per_world(PROJECTION_MATRIX, VIEWPORT_SIZE) / px_per_unit_2d;
		// meridians every TAU / long_meridians (the zeros of sin(theta * long_meridians / 2)); rings every (PI / 2) / (lat_rings + 1),
		// the equator and the pole left out
		grid_cov = line_cov(sin(theta * long_meridians * 0.5), w);
		float step_phi = (PI * 0.5) / (lat_rings + 1.0);
		float ring_cov = line_cov(sin(phi * PI / step_phi), w);
		if (phi > step_phi * 0.5 && phi < PI * 0.5 - step_phi * 0.5) {
			grid_cov = max(grid_cov, ring_cov);
		}
	}
	// The mark this pixel belongs to and how much of it covers the pixel: the outside of the shell only (its inside keeps the grid).
	float mark_cov = 0.0;
	vec3 n_c = n;
	float theta_c = theta;
	vec2 id = vec2(0.0);
	float fade = 1.0;
	if (FRONT_FACING) {
		if (shell_pattern == 0) {
			vec2 cell = floor(FRAGCOORD.xy / max(shell_cell_px, 1.0));
			float facing = max(dot(normalize(NORMAL), VIEW), 0.0);
			mark_cov = shell_dens(clamp(n.y, 0.0, 1.0), theta, facing, cell) > shell_bayer(cell) ? 1.0 : 0.0;
		} else {
			float dphi = (shell_pattern == 2 ? led_spacing_gu : dot_spacing_gu) / radius;
			shell_mark(phi, theta, dphi, n_c, theta_c, id, fade);
			if (shell_pattern == 1) {
				float r = dphi * sqrt(mark_density(n_c, theta_c, id, VIEW_MATRIX, MODEL_MATRIX, VIEW) * dot_size / PI);
				mark_cov = (1.0 - smoothstep(r - aa, r + aa, length(n - n_c))) * fade;
			} else {
				// the LED's centre snapped to a pixel of the projection, so every fragment of a mark agrees on it
				vec2 c = floor(vec2(dot(v_row_x, vec4(n_c, 1.0)), dot(v_row_y, vec4(n_c, 1.0)))) + 0.5;
				vec2 f = vec2(px_sign.x > 0.0 ? FRAGCOORD.x : VIEWPORT_SIZE.x - FRAGCOORD.x,
						px_sign.y > 0.0 ? FRAGCOORD.y : VIEWPORT_SIZE.y - FRAGCOORD.y);
				vec2 o = abs(f - c);
				float arm = led_arm_px + 0.5;
				bool plus = (o.x < arm && o.y < 0.5) || (o.x < 0.5 && o.y < arm);
				bool ex = abs(o.x - o.y) < 0.5 && o.x < arm;
				bool use_plus = led_glyph == 0 || (led_glyph == 2 && mod(id.x + id.y, 2.0) < 0.5);
				mark_cov = (use_plus ? plus : ex) ? fade : 0.0;
			}
		}
	}
	if (mark_cov <= 0.001 && grid_cov <= 0.001) {
		discard;
	}
	// Only the pixels that draw ask the walls.
	if (!dome_reaches(v_p)) {
		discard;
	}
	vec3 rgb = dome_linear();
	float mark_a = 0.0;
	vec3 mark_rgb = rgb;
	if (mark_cov > 0.001) {
		if (shell_pattern == 2) {
			// the motion is the brightness: a lit LED is brighter and more opaque, an unlit one barely there
			float lit = pow(clamp(mark_density(n_c, theta_c, id, VIEW_MATRIX, MODEL_MATRIX, VIEW) / led_full, 0.0, 1.0), led_curve);
			mark_rgb = rgb * mix(led_dim, led_bright, lit);
			mark_a = shell_alpha * mix(led_floor, 1.0, lit) * mark_cov;
		} else {
			mark_a = shell_alpha * mark_cov;
		}
	}
	// the mark over the grid line, one hue
	float grid_a = grid_alpha * grid_cov;
	float a = over_alpha(grid_a, mark_a);
	ALBEDO = (mark_rgb * mark_a + rgb * grid_a * (1.0 - mark_a)) / max(a, 1e-4);
	ALPHA = a;
}
