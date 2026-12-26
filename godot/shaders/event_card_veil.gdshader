// The board behind an EVENT CARD (`INTERFACE` Part 8; Director, 2026-12-26: darker, but the board still seen, with the effect of the
// occlusion): a light tint, and over it black dots in the cutaway's own 4 x 4 Bayer pattern (`cut_bayer`, board3d_live.gd), on the
// screen as there, each dot 2 x 2 pixels. It never reads the screen.
//
// IT BREATHES (Director, the same day: "o preto ficar transparente e o transparente ficar preto"): the dots fade out while the clear
// pixels between them darken, and back. At `fill` 0.5 every pixel changes places with its neighbour and the whole keeps one brightness. The change runs outward from the card in
// rings (his choice of four).
shader_type canvas_item;

uniform float amount : hint_range(0.0, 1.0) = 0.0;   // 0 = nothing, 1 = the whole veil: the dots come in by number
uniform float tint : hint_range(0.0, 1.0) = 0.25;
uniform float fill : hint_range(0.0, 0.5) = 0.5;     // the share of the pixels that are dots
uniform float dot_dark : hint_range(0.0, 1.0) = 0.74;
uniform float breath_s = 2.4;                        // one breath, there and back, in seconds; 0 = still
uniform float wave = 1.5;                            // breaths across one screen's height: 0 = all at once, more = rings going out
uniform float dot_px = 2.0;                          // a dot's side, in the screen's pixels

float cut_bayer(vec2 frag) {
	int bx = int(mod(frag.x, 4.0));
	int by = int(mod(frag.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}

void fragment() {
	float b = cut_bayer(floor(FRAGCOORD.xy / dot_px));
	float swapped = 0.0;
	if (breath_s > 0.0) {
		float out_there = length((UV - 0.5) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0));
		swapped = 0.5 - 0.5 * cos(TAU * (TIME / breath_s - wave * out_there));
	}
	float low = tint * amount;
	float high = max(low, dot_dark);
	float a = low;
	if (b < fill * amount) {
		a = mix(high, low, swapped);
	} else if (1.0 - b < fill * amount) {
		a = mix(low, high, swapped);
	}
	COLOR = vec4(0.0, 0.0, 0.0, a);
}
