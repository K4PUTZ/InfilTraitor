// R3D-ACTORS step 4 — a revealed actor's LIVE MESH seen through a wall: the billboard's silhouette (actor_silhouette3d,
// R3D-7) on real geometry. One pass, chained as the `next_pass` of every board-lit surface while gameplay reveals the
// actor: it draws only where something opaque is NEARER than the mesh, as scrolling diagonal stripes, with the outline
// taken from the mesh's own rim (where the surface turns away from the eye) instead of the sprite's alpha edge, which a
// mesh does not have.
// 2026-12-30: what covers him must be the BOARD. Every figure's own shader writes the stencil where it is seen, and nothing
// is striped there: neither himself (an arm before his trunk) nor another actor standing in front of him. The covered test
// is the depth test itself, inverted, so the pass reads no screen texture.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, depth_test_inverted, blend_mix;
stencil_mode read, compare_not_equal, 1;

uniform vec4 stripe_a : source_color = vec4(0.62, 0.58, 0.95, 1.0);
uniform vec4 stripe_b : source_color = vec4(0.20, 0.18, 0.40, 1.0);
uniform vec4 outline_color : source_color = vec4(0.62, 0.28, 0.95, 1.0);
uniform float stripe_px = 5.0;
uniform float scroll_px_per_s = 14.0;
uniform float phase = 0.0;
// World units toward the eye at which the mesh is tested: what covers him by less is not revealed (the floor under his soles,
// a prop he touches). A wall stands at least half a GU from an actor at its GU's centre.
uniform float depth_bias = 0.3;
uniform float fill_alpha = 0.9;
// 1 - |N.V| above this is the outline: the last sliver of the silhouette before the surface turns away.
uniform float rim_threshold = 0.6;

void vertex() {
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += depth_bias;   // the board's camera is orthographic: along its line of sight nothing moves on the screen
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (rim > rim_threshold) {
		ALBEDO = outline_color.rgb;
		ALPHA = 1.0;
	} else {
		float across = (FRAGCOORD.x + FRAGCOORD.y) * 0.70710678 / stripe_px;
		float band = step(0.5, fract((across + TIME * scroll_px_per_s / stripe_px + phase) * 0.5));
		ALBEDO = mix(stripe_a.rgb, stripe_b.rgb, band);
		ALPHA = fill_alpha;
	}
}
