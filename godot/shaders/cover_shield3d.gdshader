// CoverShields3D: a shield standing still before a cover. The vertex colour's alpha is the part's (rim, filled half, empty half), its grey the part's light (the edge is darker). It breathes by the cutaway's own 4 x 4 Bayer (`cut_bayer`),
// on the screen as there: waves go out from the Agent over the perimeter, and as one passes a shield its dots thin out and come back (Director, 2026-12-27: *"deixa os escudos fixos
// [...] aplicar o dither e deixar eles respirando levemente, sumindo/aparecendo junto com as ondas"*). It is born the same way, out of its dots.
// Depth-tested, never depth-writing, no discard and no screen read (the Moto).
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix;

uniform vec4 tint : source_color = vec4(1.0);
uniform float now = 0.0;             // seconds, the clock the births are read off
uniform float breath_s = 3.0;        // from one wave to the next
uniform float wave_gu = 7.0;         // between two waves, over the floor
uniform float thin_fill = 0.10;      // the share of its dots left as a wave passes
uniform float thin_rim = 0.55;       // and of the rim's: the shield can always be read
uniform float dot_px = 2.0;          // a dot's side, in the screen's pixels
const float RISE = 0.35;             // seconds to be whole
const float RIM_PART = 0.9;               // a part as opaque as this is the rim

varying flat float v_wave;           // 0 = whole, 1 = the wave is on it
varying flat float v_born;

float cut_bayer(vec2 frag) {
	int bx = int(mod(frag.x, 4.0));
	int by = int(mod(frag.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}

void vertex() {
	v_born = clamp((now - INSTANCE_CUSTOM.x) / RISE, 0.0, 1.0);
	float swell = 0.5 + 0.5 * cos(TAU * (now / breath_s - INSTANCE_CUSTOM.y / wave_gu));
	v_wave = swell * swell;
}

void fragment() {
	float kept = mix(1.0, COLOR.a > RIM_PART ? thin_rim : thin_fill, v_wave) * v_born;
	// each dot fades over a little of the way instead of blinking
	float shown = smoothstep(-0.06, 0.06, kept - cut_bayer(floor(FRAGCOORD.xy / dot_px)) + 0.03);
	ALBEDO = tint.rgb * COLOR.rgb;
	ALPHA = COLOR.a * tint.a * shown;
}
