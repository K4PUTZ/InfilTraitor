// THE GRENADE AIM DOME'S SHELL (AIM-DOME-3D, built and chosen 2026-11-29, adopted 2026-11-30): LEDs ON the sphere, the occlusion
// cutaway dither's little crosses ("+" and "x", 3 x 3 pixels, alternating), all the same, one per mark. Only a mark's place on the
// sphere and its brightness change, and the brightness carries a curtain that runs up the dome like an LED panel (Director: "o
// próprio brilho faz o movimento trocando de intensidade, como num painel de led"). The glow is the strong one: an unlit LED all but
// gone, a lit one hot and opaque, deep narrow bands (Director, after running a softer one in the game: "o efeito do brilho quase não
// dá pra ver"; then "Ficou bom"). Marks sit on rings of latitude, each ring holding as many as its circumference fits, every other
// ring offset by half (`shell_mark`). The density, the LEDs' brightness, climbs toward the silhouette, which is what makes a bubble
// read as one. The walls cut the shell (`dome_reaches()`, the same rays as the world tint). Two shaders include this:
// `aim_dome3d_shell` (depth-tested: the shell stands IN the world; it also draws the lat/long grid, on both faces) and
// `aim_dome3d_shell_ghost` (AIM_DOME_GHOST: a sparse copy where something hides the shell, no grid). The motion is a function of
// TIME, no CPU, decided per MARK so a mark is never cut. The variations tried while choosing (the cutaway's screen-space Bayer, dots,
// marks drifting against the curtain, other glows, other motions, the curtain running down) were removed at adoption; POLISH-01
// refines the effect (the last commit with all of them behind flags: fcaab708).
//
// THE ORDER OF THE WORK (Moto g04s, 2026-11-29: the shell cost 3.7 ms and its grid's own pass 3.4 while the LEDs and lines light a
// small share of the pixels): a pixel first decides whether it draws anything (its LED's glyph, a grid line), and only the pixels
// that do ask the walls (`dome_reaches()`: a loop over every wall near the dome) and compute the curtain. The mark's pixel comes
// from two rows of the model-to-pixel map handed down flat from the vertices (the camera is orthographic, so the map is affine),
// not from three matrix products per pixel; the latitude and longitude are computed once and shared by the marks and the grid.
#include "res://godot/shaders/aim_dome3d.gdshaderinc"
uniform float shell_density = 0.30;      // the density mid-shell
uniform float shell_rim_density = 0.90;  // at the silhouette
uniform float shell_rim_power = 3.0;     // how fast the density climbs toward the silhouette
uniform float shell_alpha = 1.0;         // a fully lit LED's opacity
uniform float led_spacing_gu = 0.13;     // the LEDs' pitch, GU
uniform float led_arm_px = 1.0;          // a glyph's arm, pixels (1 = a 3 x 3 cross)
// An LED's `lit` (0..1) is its density over `led_full`, raised to `led_curve`; its colour runs `led_dim`..`led_bright` times the
// dome's, its opacity `led_floor`..1 times `shell_alpha`.
uniform float led_full = 0.5;
uniform float led_curve = 2.0;
uniform float led_dim = 0.35;
uniform float led_bright = 2.4;
uniform float led_floor = 0.04;
// The curtain: a mark's density times `curtain_low`..`curtain_high` as its band passes, the band's profile raised to
// `curtain_sharp` (above 1: narrower bright bands, a darker field between them); `curtain_speed` scales how fast the bands run up.
uniform float curtain_low = 0.05;
uniform float curtain_high = 2.2;
uniform float curtain_sharp = 2.0;
uniform float curtain_speed = 1.6;
uniform float ghost_density = 0.35;      // the ghost draws this share of the main pass's density
// The lat/long grid (the main shell only): meridians and rings on both faces of the hemisphere.
uniform float grid_alpha = 0.45;
uniform float grid_width = 2.4;          // 2D canvas pixels at zoom 1, as every line of the dome
uniform float long_meridians = 12.0;
uniform float lat_rings = 5.0;

// The model-to-pixel map's x and y rows (pixels of the projection, the unit sphere's model space), the same for every vertex.
varying flat vec4 v_row_x;
varying flat vec4 v_row_y;

float shell_hash(vec2 c) {
	return fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453);
}

// The density at a point of the shell: `h` its height on the unit sphere (0 at the floor, 1 at the pole), `theta` its longitude,
// `facing` N.V there; the climb toward the silhouette, then the curtain: bands running up along the meridians, each strip at its own
// pace, as water on a curtain.
float shell_dens(float h, float theta, float facing) {
	float dens = mix(shell_density, shell_rim_density, pow(1.0 - facing, shell_rim_power));
	float strip = floor((theta / TAU + 0.5) * 40.0);
	float ph = shell_hash(vec2(strip, 7.0));
	float wave = 0.5 + 0.5 * sin((h * 2.5 - curtain_speed * TIME * (0.45 + 0.4 * ph) + ph) * TAU);
	dens *= mix(curtain_low, curtain_high, pow(wave, curtain_sharp));
#ifdef AIM_DOME_GHOST
	dens *= ghost_density;
#endif
	return dens;
}

// The LED a point of the shell at latitude `phi`, longitude `theta` belongs to: its centre on the unit sphere and its longitude, and an
// id that stays with it. `dphi` is the pitch in radians. Rings of latitude, each with as many marks as its circumference fits, every
// other ring offset by half a mark.
void shell_mark(float phi, float theta, float dphi, out vec3 n_c, out float theta_c, out vec2 id) {
	float ring = floor(phi / dphi);
	float phi_c = min((ring + 0.5) * dphi, PI * 0.5);
	float count = max(1.0, floor(TAU * cos(phi_c) / dphi + 0.5));
	float cell_w = TAU / count;
	float off = 0.5 * mod(ring, 2.0);
	float j = floor((theta + PI) / cell_w - off);
	theta_c = (j + 0.5 + off) * cell_w - PI;
	id = vec2(ring, j);
	n_c = vec3(cos(phi_c) * cos(theta_c), sin(phi_c), cos(phi_c) * sin(theta_c));
}

// A mark's density: ONE value, read at its centre (its own facing, its own motion), so a mark is never cut.
float mark_density(vec3 n_c, float theta_c, mat4 view, mat4 model, vec3 view_dir) {
	float facing_c = max(dot(normalize((view * (model * vec4(n_c, 0.0))).xyz), view_dir), 0.0);
	return clamp(shell_dens(clamp(n_c.y, 0.0, 1.0), theta_c, facing_c), 0.0, 1.0);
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
	// against FRAGCOORD (the LEDs) and the grid's line widths.
	vec2 q = vec2(dot(v_row_x, vec4(n, 1.0)), dot(v_row_y, vec4(n, 1.0)));
	vec2 px_sign = vec2(dFdx(q.x) < 0.0 ? -1.0 : 1.0, dFdy(q.y) < 0.0 ? -1.0 : 1.0);
	float grid_cov = 0.0;
#ifndef AIM_DOME_GHOST
	float w = grid_width * px_per_world(PROJECTION_MATRIX, VIEWPORT_SIZE) / px_per_unit_2d;
	// meridians every TAU / long_meridians (the zeros of sin(theta * long_meridians / 2)); rings every (PI / 2) / (lat_rings + 1),
	// the equator and the pole left out
	grid_cov = line_cov(sin(theta * long_meridians * 0.5), w);
	float step_phi = (PI * 0.5) / (lat_rings + 1.0);
	float ring_cov = line_cov(sin(phi * PI / step_phi), w);
	if (phi > step_phi * 0.5 && phi < PI * 0.5 - step_phi * 0.5) {
		grid_cov = max(grid_cov, ring_cov);
	}
#endif
	// The LED this pixel belongs to and whether the pixel is on its glyph: the outside of the shell only (its inside keeps the grid).
	bool led_px = false;
	vec3 n_c = n;
	float theta_c = theta;
	vec2 id = vec2(0.0);
	if (FRONT_FACING) {
		shell_mark(phi, theta, led_spacing_gu / radius, n_c, theta_c, id);
		// the LED's centre snapped to a pixel of the projection, so every fragment of a mark agrees on it
		vec2 c = floor(vec2(dot(v_row_x, vec4(n_c, 1.0)), dot(v_row_y, vec4(n_c, 1.0)))) + 0.5;
		vec2 f = vec2(px_sign.x > 0.0 ? FRAGCOORD.x : VIEWPORT_SIZE.x - FRAGCOORD.x,
				px_sign.y > 0.0 ? FRAGCOORD.y : VIEWPORT_SIZE.y - FRAGCOORD.y);
		vec2 o = abs(f - c);
		float arm = led_arm_px + 0.5;
		bool plus = (o.x < arm && o.y < 0.5) || (o.x < 0.5 && o.y < arm);
		bool ex = abs(o.x - o.y) < 0.5 && o.x < arm;
		led_px = mod(id.x + id.y, 2.0) < 0.5 ? plus : ex;
	}
	if (!led_px && grid_cov <= 0.001) {
		discard;
	}
	// Only the pixels that draw ask the walls.
	if (!dome_reaches(v_p)) {
		discard;
	}
	vec3 rgb = dome_linear();
	float led_a = 0.0;
	vec3 led_rgb = rgb;
	if (led_px) {
		// the motion is the brightness: a lit LED is brighter and opaque, an unlit one barely there
		float lit = pow(clamp(mark_density(n_c, theta_c, VIEW_MATRIX, MODEL_MATRIX, VIEW) / led_full, 0.0, 1.0), led_curve);
		led_rgb = rgb * mix(led_dim, led_bright, lit);
		led_a = shell_alpha * mix(led_floor, 1.0, lit);
	}
	// the LED over the grid line, one hue
	float grid_a = grid_alpha * grid_cov;
	float a = over_alpha(grid_a, led_a);
	ALBEDO = (led_rgb * led_a + rgb * grid_a * (1.0 - led_a)) / max(a, 1e-4);
	ALPHA = a;
}
