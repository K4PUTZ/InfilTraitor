// A guard's vision beam (Director, 2026-12-13): it leaves the EYES and runs forward, translucent, in the grenade aim dome's
// language: a panel of little LED symbols with a curtain of brightness running from the eyes out to the reach.
// 2026-12-14 (Director): no contour lines, each plane has its own shade (yellow / orange / reddish) so the volume reads;
// the symbols are small (3 x 3 px), sparse and soft, and each cell changes symbol every cycle of the curtain, so no shape sits
// still on the screen while the beam turns. No `discard` (a whole-screen transparent `discard` costs ~8-10 ms on the Mali).
//
// UV.x = 0 at the eyes, 1 at the reach. UV2.x = how much this surface shows (0..1), UV2.y = which plane it is
// (0 top, 1 the floor side, 2 the far end, 3 one side, 4 the other).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec3 top_color = vec3(1.0, 0.92, 0.12);
uniform vec3 bottom_color = vec3(1.0, 0.66, 0.06);
uniform vec3 end_color = vec3(1.0, 0.18, 0.04);
uniform vec3 side_a_color = vec3(1.0, 0.44, 0.04);
uniform vec3 side_b_color = vec3(0.96, 0.32, 0.04);
uniform float fill_alpha = 0.16;    // the plane itself
uniform float led_alpha = 0.28;     // a fully lit symbol
uniform float led_pitch_px = 13.0;  // the symbols' pitch on screen
uniform float curtain_bands = 3.0;  // bands between the eyes and the reach
uniform float curtain_speed = 0.9;  // 0 freezes it (FREEZE_IDLE)

// 1 on the pixels of symbol `kind` inside its 3 x 3 square; `o` is the pixel's offset from the centre, in whole pixels.
float glyph(int kind, vec2 o) {
	vec2 a = abs(o);
	if (max(a.x, a.y) > 1.0) {
		return 0.0;
	}
	float ring = a.x + a.y;
	if (kind == 0) { return float(ring <= 1.0); }                 // plus
	if (kind == 1) { return float(a.x == a.y); }                  // x
	if (kind == 2) { return float(ring == 1.0); }                 // diamond
	if (kind == 3) { return float(max(a.x, a.y) == 1.0); }        // square
	return float(ring == 0.0 || (a.y == 0.0));                    // dash
}

void fragment() {
	float along = clamp(UV.x, 0.0, 1.0);
	float fade = 1.0 - smoothstep(0.55, 1.0, along) * 0.6;
	float phase = along * curtain_bands - curtain_speed * TIME;
	float wave = 0.5 + 0.5 * sin(phase * TAU);
	wave *= wave;
	vec2 cell = floor(FRAGCOORD.xy / led_pitch_px);
	vec2 o = floor(FRAGCOORD.xy) - floor((cell + 0.5) * led_pitch_px);
	// A new symbol each cycle of the curtain, swapped while the cell is at its darkest (phase .75).
	float cycle = floor(phase - 0.75);
	float pick = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453) * 5.0;
	int kind = int(mod(floor(pick) - cycle * 2.0, 5.0));
	float led = glyph(kind, o);
	int plane = int(UV2.y + 0.5);
	vec3 color = plane == 0 ? top_color : plane == 1 ? bottom_color : plane == 2 ? end_color
			: plane == 3 ? side_a_color : side_b_color;
	float a = fill_alpha * (0.8 + 0.5 * wave) + led * led_alpha * mix(0.1, 1.0, wave);
	ALBEDO = color * (1.0 + 0.3 * led * wave);
	ALPHA = clamp(a * fade * UV2.x, 0.0, 1.0);
}
