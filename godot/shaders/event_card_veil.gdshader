// The board behind an EVENT CARD (`INTERFACE` Part 8; Director, 2026-12-26: darker, but the board still seen, with the effect of the
// occlusion): a light tint, and over it black dots in the cutaway's own 4 x 4 Bayer pattern (`cut_bayer`, board3d_live.gd), in the
// screen's pixels as there. It never reads the screen.
shader_type canvas_item;

uniform float amount : hint_range(0.0, 1.0) = 0.0;   // 0 = nothing, 1 = the whole veil: the dots come in by number
uniform float tint : hint_range(0.0, 1.0) = 0.25;
uniform float fill : hint_range(0.0, 1.0) = 0.38;    // the share of the pixels that are dots
uniform float dot_dark : hint_range(0.0, 1.0) = 0.88;

float cut_bayer(vec2 frag) {
	int bx = int(mod(frag.x, 4.0));
	int by = int(mod(frag.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}

void fragment() {
	float a = tint * amount;
	COLOR = vec4(0.0, 0.0, 0.0, fill * amount > cut_bayer(FRAGCOORD.xy) ? max(a, dot_dark) : a);
}
