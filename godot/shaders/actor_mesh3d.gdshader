// R3D-ACTORS (`ACTOR` D64) — an actor's live skinned mesh lit the BOARD's way: no Godot light, only the cell planes the board's
// faces read (`mesh_planes.gdshaderinc`, shared with the props). Promoted from R3D-SPIKE-3D's spike_mesh_planes.gdshader at
// step 1: the light bucket of the floor cell under each pixel times a fixed key on the normal. Step 4 adds the soot: the
// same reading a mesh prop takes (the top ring of the floor cell's soot code, or the charred tone), so a figure standing
// in a scorched room darkens with it.
shader_type spatial;
render_mode unshaded, cull_back;
stencil_mode write, compare_always, 1;   // where a figure is seen: the reveal silhouette stripes nothing there

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float has_tex = 0.0;
// the leather's matte sheen (CHARACTER §7a; TripoFigure.SHEEN sets it per piece): 0 = none
uniform float sheen = 0.0;
uniform float sheen_power = 6.0;
// M6 F5 — what a liquid left ON the agent (`ActorMesh3D.set_status_tint`): rgb the colour, a how much (0 = none); `status_pulse` 1 makes it breathe
// (a fire on the agent), 0 holds it (a stain, a glow).
uniform vec4 status_tint = vec4(0.0);
uniform float status_pulse = 0.0;
// WORN UNDER THE COAT (`TripoFigure.UNDER_COAT`), in the skeleton's lengths: how much further from the camera the piece is taken to be, so that the coat hides a leg that comes through it by less.
// The board's camera is orthographic: moved along its line of sight nothing moves on the screen. `under_from`: none at the feet (the shoes), by how far up
// the nearer shin (`CoatPush3D` feeds the ankles and knees: on his knees the whole shin is as low as a shoe), nor at the neck, by height; and never so much that the floor covers the piece.
uniform float under_coat = 0.0;
uniform vec4 under_from = vec4(0.0);
uniform vec3 under_ankles[2];
uniform vec3 under_knees[2];
const vec2 UNDER_CLEAR = vec2(0.09, 0.12);   // this far from the ankle no shoe is near, whichever way the shin points
const float UNDER_PER_HEIGHT = 1.5;   // the line of sight meets the floor 2 heights further on (the camera looks 30 degrees down)
#include "res://godot/shaders/mesh_planes.gdshaderinc"
#include "res://godot/shaders/coat_push.gdshaderinc"

void vertex() {
	VERTEX = coat_push(VERTEX, NORMAL, COLOR);   // ACTOR D94: the legs push the coat's skirt (CoatPush3D drives it); every other piece returns at once
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	if (under_coat > 0.0 && !IN_SHADOW_PASS) {
		int near = distance(VERTEX, under_ankles[0]) < distance(VERTEX, under_ankles[1]) ? 0 : 1;
		vec3 off = VERTEX - under_ankles[near];
		float up = dot(off, normalize(under_knees[near] - under_ankles[near] + vec3(0.0, 1e-5, 0.0)));
		float by = under_coat * max(smoothstep(under_from.x, under_from.y, up), smoothstep(UNDER_CLEAR.x, UNDER_CLEAR.y, length(off))) * (1.0 - smoothstep(under_from.z, under_from.w, VERTEX.y));
		by = min(by, UNDER_PER_HEIGHT * max(VERTEX.y, 0.0));
		VERTEX -= normalize((vec4(INV_VIEW_MATRIX[2].xyz, 0.0) * MODEL_MATRIX).xyz) * by;
	}
}

void fragment() {
	bool inside;
	ivec3 cell;
	vec4 t = plane_texel(v_world, inside, cell);
	float lum = inside ? plane_lum(t) : 1.0;
	float soot = inside ? plane_soot(t, cell) : 1.0;
	float key = plane_key(v_normal);
	vec3 base = albedo.rgb;
	if (has_tex > 0.5) {
		base *= texture(albedo_tex, UV).rgb;
	}
	// the ladder is an sRGB multiplier (the board multiplies in sRGB); the albedo is already linear
	ALBEDO = base * pow(vec3(lum * key * soot), vec3(2.2)) * (inside ? plane_warm(t, cell) : vec3(1.0));
	if (sheen > 0.0) {
		ALBEDO += vec3(sheen * plane_sheen(v_normal, normalize(INV_VIEW_MATRIX[2].xyz), sheen_power) * pow(lum * soot, 2.2));
	}
	float breathe = mix(1.0, 0.55 + 0.45 * sin(TIME * 7.0 + v_world.y * 9.0), status_pulse);
	// the tint keeps the figure's own shading: the status colour at the pixel's brightness, never a flat fill
	vec3 tinted = status_tint.rgb * clamp(dot(ALBEDO, vec3(0.3333)) * 2.6, 0.18, 1.0);
	ALBEDO = mix(ALBEDO, tinted, clamp(status_tint.a * breathe, 0.0, 1.0));
}
