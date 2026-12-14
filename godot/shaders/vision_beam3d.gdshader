// A guard's vision beam (Director, 2026-12-13): it leaves the EYES and runs forward, translucent, in the grenade aim dome's
// language: the little LED crosses ("+" and "x", alternating) with a curtain of brightness, here running from the eyes out to
// the reach. No `discard` (a whole-screen transparent `discard` costs ~8-10 ms on the Mali floor device).
//
// UV.x = 0 at the eyes, 1 at the reach; UV.y = 0..1 across the field of view. UV2.x = how much this surface shows (0..1).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec3 beam_color = vec3(1.0, 0.86, 0.16);
uniform float fill_alpha = 0.07;    // the light itself, at the eyes
uniform float led_alpha = 0.55;     // a fully lit LED
uniform float led_pitch_px = 9.0;   // the LEDs' pitch on screen
uniform float edge_alpha = 0.45;    // the two sides of the field of view and the reach's rim
uniform float curtain_bands = 3.0;  // bands between the eyes and the reach
uniform float curtain_speed = 0.9;  // 0 freezes it (FREEZE_IDLE)

float line_at(float v, float at) {
	float w = max(fwidth(v), 1e-5) * 1.2;
	return 1.0 - smoothstep(0.0, w, abs(v - at));
}

void fragment() {
	float along = clamp(UV.x, 0.0, 1.0);
	float fade = 1.0 - smoothstep(0.55, 1.0, along) * 0.75;
	float wave = 0.5 + 0.5 * sin((along * curtain_bands - curtain_speed * TIME) * TAU);
	wave *= wave;
	// One cross per screen cell, "+" and "x" alternating.
	vec2 cell = floor(FRAGCOORD.xy / led_pitch_px);
	vec2 o = abs(floor(FRAGCOORD.xy - (cell + 0.5) * led_pitch_px) + 0.5);
	float plus = float((o.x < 2.0 && o.y < 1.0) || (o.x < 1.0 && o.y < 2.0));
	float ex = float(abs(o.x - o.y) < 0.5 && o.x < 2.0);
	float led = mix(plus, ex, mod(cell.x + cell.y, 2.0));
	float edge = max(max(line_at(UV.y, 0.0), line_at(UV.y, 1.0)), line_at(UV.x, 1.0) * 0.7);
	float a = fill_alpha * (0.6 + wave) + led * led_alpha * mix(0.12, 1.0, wave) + edge * edge_alpha;
	ALBEDO = beam_color * mix(0.9, 1.35, max(led * wave, edge));
	ALPHA = clamp(a * fade * UV2.x, 0.0, 1.0);
}
