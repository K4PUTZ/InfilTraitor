// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) — the WORLD inside the grenade aim dome.
//
// Pasted by `BoardLook.apply_aim_dome()` into a DOME TWIN of the board's face shaders (`Board3DLive`: opaque, solid twin, fresh, decal)
// and of the prop meshes' (`prop_mesh3d`), never into the shaders every face draws with: only the chunks the dome reaches draw with
// the twins, and only while the aim is open (`Board3DLive._dome_chunks`). Compiled into every board shader behind a uniform `if`, it
// cost the Moto g04s 3.0 ms a frame with the aim closed (2026-11-29). A face
// inside the bubble that the blast reaches (the same wall rays that cut the shell, `dome_reaches()`) and that looks at the blast's
// heart takes the dome's tint; where the sphere meets a face, a contact line. Both come from the fragment's WORLD position: no depth
// read (a material that reads the depth or the screen costs ~250-295 MiB of driver memory on the Galaxy A16,
// `PERFORMANCE_BUDGET_MASTER_PLAN`).
//
// THE WALLS' SECTION GRID (Director, 2026-11-29: "queremos manter o grid vertical do domo 2D que cobre as paredes"): the 2D dome's
// wall patch drew a grid `wall_grid_step_gu` apart on the wall's plane, OVER everything; seen from the side where a thick wall stands
// between the camera and its face toward the blast (the brick blocks of PLAYGROUND from view S), it read as painted on the near face.
// Here the grid lies on the face itself, a vertical face of the BOARD that looks at the heart, measured from the dome's centre as the
// patch measured it: the depth test hides it with its face. Prop meshes take the tint but not the grid (`aim_dome_grid_alpha` 0 on
// them, `Board3DLive`): the grid marks what cuts the dome.
//
// The uniforms come from `Board3DLive.set_aim_dome()` (every dome twin and swapped prop material) on each move of the aim;
// `aim_dome_on` 0 hands the colour back untouched.
#ifndef AIM_DOME3D_WORLD
#define AIM_DOME3D_WORLD
#include "res://godot/shaders/aim_dome3d_walls.gdshaderinc"
uniform int aim_dome_on = 0;
uniform vec3 aim_dome_center = vec3(0.0);             // the dome's floor centre, WORLD units
uniform float aim_dome_vscale = 1.0;                  // world units per storey (`Board3DLive.VERTICAL_SCALE`)
uniform vec3 aim_dome_color = vec3(1.0, 0.66, 0.30);  // display value
uniform int aim_dome_tone = 1;                        // AIM_DOME_TONE: 0 flat, 1 a light at the impact, 2 hatch
uniform int aim_dome_motion = 1;                      // AIM_DOME_MOTION: 0 still, 1 curtain, 2 pulse, 3 shimmer
uniform float aim_dome_strength = 0.55;               // how far a face inside the bubble goes toward the dome's tint
uniform float aim_dome_line_px = 3.0;                 // the contact line's width, screen pixels
uniform float aim_dome_line_alpha = 0.9;
uniform float aim_dome_heart = 0.5;                   // the blast's heart, storeys above the floor centre: what a face must look at
uniform float aim_dome_grid_step = 0.25;              // the walls' section grid: GU apart, along the face and up it
uniform float aim_dome_grid_width = 2.4;              // its lines, 2D canvas pixels at zoom 1, as every line of the dome
uniform float aim_dome_grid_alpha = 0.6;              // 0: no grid (the prop meshes)
uniform float aim_dome_px_2d = 112.0;                 // the 2D canvas's pixels per GU, to turn that width into render pixels

vec3 aim_dome_lin(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

// Screen pixels from a point to the nearest line of a grid `ad_step` apart along a coordinate `ad_u`, whose two screen derivatives
// are `ad_du`.
float aim_dome_grid_dist(float ad_u, vec2 ad_du, float ad_step) {
	return abs(fract(ad_u / ad_step + 0.5) - 0.5) * ad_step / max(length(ad_du), 1e-6);
}

// `ad_rgb` (linear) with the dome's tint where the face is inside the bubble. `ad_w` is the fragment's world position, `ad_n` its
// world normal, `ad_frag` FRAGCOORD.xy, `ad_t` TIME, `ad_px_world` render pixels per world unit. Every name here carries `ad_`: this
// lands inside other shaders (the board's, the props'), where a parameter sharing a uniform's name does not compile ("Redefinition
// of 'albedo'", `prop_mesh3d`).
vec3 aim_dome_apply(vec3 ad_rgb, vec3 ad_w, vec3 ad_n, vec2 ad_frag, float ad_t, float ad_px_world) {
	if (aim_dome_on == 0) {
		return ad_rgb;
	}
	vec3 ad_p = vec3(ad_w.x - aim_dome_center.x, (ad_w.y - aim_dome_center.y) / aim_dome_vscale, ad_w.z - aim_dome_center.z);
	// The position's screen derivatives, before any branch (a derivative needs every lane of the quad): the distance's (the contact
	// line, the rim) and the walls' grid coordinates' follow from them.
	vec3 ad_dx = dFdx(ad_p);
	vec3 ad_dy = dFdy(ad_p);
	float ad_d = length(ad_p);
	vec3 ad_dir = ad_p / max(ad_d, 1e-4);
	// GU per screen pixel along the distance
	float ad_g = max(length(vec2(dot(ad_dir, ad_dx), dot(ad_dir, ad_dy))), 1e-6);
	if (ad_d > radius + aim_dome_line_px * ad_g) {
		return ad_rgb;
	}
	// A face turned away from the blast keeps its look: a wall's far side, the underside of a slab below the heart.
	if (dot(ad_n, vec3(0.0, aim_dome_heart, 0.0) - ad_p) <= 0.0) {
		return ad_rgb;
	}
	if (!dome_reaches(ad_p)) {
		return ad_rgb;
	}
	vec3 ad_c = aim_dome_lin(aim_dome_color);
	float ad_inside = 1.0 - smoothstep(radius - ad_g, radius + ad_g, ad_d);
	float ad_s = aim_dome_strength;
	if (aim_dome_motion == 2) {
		// pulse: a ring leaves the heart and runs to the rim (the shell's band climbs in step)
		float ad_ph = fract(ad_t / 1.6);
		ad_s += 0.6 * exp(-pow((ad_d - ad_ph * radius) / 0.14, 2.0)) * (1.0 - ad_ph);
	} else if (aim_dome_motion == 3) {
		// shimmer: the tint breathes with the shell
		ad_s *= 0.85 + 0.15 * sin(ad_t * 2.4);
	}
	vec3 ad_tinted;
	if (aim_dome_tone == 2) {
		// hatch: every other pair of screen rows, as XCOM 2 marks what a grenade reaches
		float ad_row = step(0.5, fract(ad_frag.y / 4.0));
		ad_tinted = mix(ad_rgb, ad_c * 0.9 + ad_rgb * 0.2, ad_row * min(ad_s * 1.4, 1.0));
	} else if (aim_dome_tone == 1) {
		// a light at the impact: a pool of the dome's colour, hot at the heart and gone at the rim, over a lighter tint
		float ad_fall = 1.0 - smoothstep(0.0, radius, ad_d);
		ad_tinted = mix(ad_rgb, ad_rgb * ad_c * 2.2, min(ad_s * 0.4, 1.0)) + ad_c * (0.9 * ad_s * ad_fall * ad_fall);
	} else {
		ad_tinted = mix(ad_rgb, ad_rgb * ad_c * 2.2 + ad_c * 0.05, min(ad_s, 1.0));
	}
	vec3 ad_out = mix(ad_rgb, ad_tinted, ad_inside);
	// the walls' section grid: a vertical face, lines along it and up it, from the dome's centre and its floor
	if (aim_dome_grid_alpha > 0.0 && abs(ad_n.y) < 0.5) {
		bool ad_runs_z = abs(ad_n.x) > abs(ad_n.z);
		float ad_along = ad_runs_z ? ad_p.z : ad_p.x;
		vec2 ad_dalong = ad_runs_z ? vec2(ad_dx.z, ad_dy.z) : vec2(ad_dx.x, ad_dy.x);
		float ad_dist = min(aim_dome_grid_dist(ad_along, ad_dalong, aim_dome_grid_step),
			aim_dome_grid_dist(ad_p.y, vec2(ad_dx.y, ad_dy.y), aim_dome_grid_step));
		float ad_half = 0.5 * aim_dome_grid_width * ad_px_world / aim_dome_px_2d;
		float ad_grid = 1.0 - smoothstep(ad_half - 0.6, ad_half + 0.6, ad_dist);
		ad_out = mix(ad_out, ad_c * 1.15, ad_grid * aim_dome_grid_alpha * ad_inside);
	}
	// the contact line: where the sphere meets the face
	float ad_line = 1.0 - smoothstep(aim_dome_line_px * 0.5 - 0.6, aim_dome_line_px * 0.5 + 0.6, abs(ad_d - radius) / ad_g);
	return mix(ad_out, ad_c * 1.3, ad_line * aim_dome_line_alpha);
}
#endif
