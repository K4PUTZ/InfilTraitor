// CoverShields3D: a shield floating in front of a cover. The vertex colour's alpha is the part's (rim, filled half, empty half); it grows out of nothing when it is born and then breathes
// a little up and down. Depth-tested, never depth-writing, no discard and no screen read (the Moto).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 tint : source_color = vec4(1.0);
uniform float now = 0.0;        // seconds, the clock the births are read off
const float RISE = 0.22;        // seconds to its full size
const float FLOAT = 0.05;       // of its size, up and down

void vertex() {
	float grown = clamp((now - INSTANCE_CUSTOM.x) / RISE, 0.0, 1.0);
	grown = 1.0 - (1.0 - grown) * (1.0 - grown);
	VERTEX *= grown;
	VERTEX.y += FLOAT * sin(now * 2.2 + float(INSTANCE_ID) * 0.9);
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = COLOR.a * tint.a;
}
