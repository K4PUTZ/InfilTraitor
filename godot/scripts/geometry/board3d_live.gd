## Board3DLive — THE board: the voxel world as depth-tested 3D meshes under the 2D game.
##
## DIAG-21 (DEVICE_DIAGNOSTICS_MASTER_PLAN §15.7–§15.10) built this as a spike under `spikes/`; RENDER3D R3D-3 (2026-09-17)
## moved it here. Since R3D-END (2026-09-24/25) it is the ONLY board: the 2D `TileMapLayer` board was deleted (the last commit
## that builds it is `34881f81`) and `VoxelBoard` — the class that used to render it — holds only the state this file draws.
## It is built after a real map load. Actors, props, fog, the overlays and the HUD still draw in 2D, on top of it, until
## R3D-ACTORS / R3D-PROPS.
##
## WHAT IT READS: the `VoxelStore` (visible claims, glass state, decal state) and the registries the real load built (every
## Slice with its half thickness and material bands, every junction corner column, every floor, deep-floor and roof Slab), plus
## the light and soot cell planes `VoxelBoard` keeps. It reads, it never writes game state — and it never writes a tile
## (the R8 hook keeps it so).
##
## THE LOOK, and how it maps from the 2D lattice:
##  - voxel (grid x, level, grid y) → world (x/8, (level − ground plane)/8, y/8), so a
##    GU is one world unit and a storey one unit tall (the 30° camera's cube);
##  - only the three faces the camera can see are emitted — top (+Y), SE (+X) and
##    SW (+Z) — the same three `VoxelLightField.surface_factor()` names;
##  - a material is `base_color × facade luminance` (MULTIPLY), sampled in world space at 16 texels per voxel with
##    mirrored repeat;
##  - LIGHT AND SOOT ARE PER CELL, NOT PER VERTEX. The fragment finds its own voxel from its world position and reads
##    bucket and soot code from a `Texture2DArray` holding the cell planes, one layer per level, so faces merge by MATERIAL
##    only and a soot or light change is a layer upload instead of a remesh (a remesh for colour changes cost ~240 ms on the
##    Moto, §15.9);
##  - the terms are applied in a fixed order: face tone × bucket luminance × per-face soot × floor depth dim, all in sRGB,
##    the product decoded once (`BoardLook` owns the constants).
##
## ⚠️ NOT A PARITY CLAIM against the deleted 2D board: facade continuity is world-space (not per wall run), a true cube
## projects 19.6 px per level where the 2D sprites expect 20, and R3D-LOOK owns whatever else differs. Compare against the 2D
## board only from a worktree of `34881f81`.
extends Node3D

## R3D-WORLD — the view turned (`set_view()`): what is drawn as a camera-facing ribbon (`WorldCanvas3D`) is rebuilt.
signal view_changed(direction: String)
## G-D55 — emitted right after a remesh's chunks are swapped in (in that same process step), so whatever replaces the removed voxels
## (a glass fall) shows in the SAME drawn frame the board stops drawing them: no frame with neither.
signal remesh_committed()

## RENDER3D R3D-3 step 3 — 16 vs 32, chosen by measurement on the Moto (DevFlags
## `RENDER3D_CHUNK`, read at `build()`, before any chunk math runs). 16 wins: initial
## load is a wash (collect/mesh ~1013-1056 ms either way — dominated by the store walk,
## not chunk count), but a blast's remesh — the part that stalls the main thread on the
## impact frame, before R3D-3 step 4 threads it — dropped from 108.4/104.4 ms (32) to
## 38.9/0.2 ms (16) across both PLAYGROUND grenades: a smaller chunk means less
## unaffected geometry gets re-merged alongside the cells a blast actually touched.
static var CHUNK_VOXELS: int = 16

## RENDER3D R3D-1c step 5 — the board meshes straight from the `VoxelStore` (R3D-13 deleted the `STORE_BOARD3D` switch).
## Without an active store the object path runs.
##
## One semantic difference, ratified: a cell two claims hold stays occupied while EITHER
## stands (the store's `occ`). The object path erased the cell when a destroyed claim was
## folded in, even with the other claim standing — the Director's option A (2026-09-16,
## "the voxels are the truth") for the same corner cells in the light's occupancy.
const PickMathRef = preload("res://godot/scripts/geometry/pick_math.gd")
const ParticleMathRef = preload("res://godot/scripts/geometry/particle_math.gd")

## RENDER3D R3D-3 step 2 — the vertical-scale spike. A true cube in this camera projects
## 32 px/√2 × cos 30° = 19.6 px/level (156.8 px/storey), but the 2D board's sprites and
## bakes expect `WALL_FLOOR_STEP_PX` = 158 px/storey — a ~0.8% gap. `VERTICAL_SCALE`
## stretches the mesh (not the camera — see `_geometry_root`) by this ratio when set to
## `VERTICAL_SCALE_MATCHED`; `1.0` (default) is the true-cube variant. DevFlags
## `RENDER3D_VSCALE`, read at `build()`. A Director look-call, not a code decision — see
## `RENDER3D_MASTER_PLAN` R3D-3 step 2.
static var VERTICAL_SCALE: float = 1.0
## PB-6: the load's chunk merge on the WorkerThreadPool (`build()`); `RENDER3D_LOAD_PARALLEL=0` is the serial A/B.
static var LOAD_PARALLEL: bool = true
## Whether a floor top blends the soot tone of its four nearest cells (4 cell-plane fetches per fragment) or reads one cell.
static var SOOT_SMOOTH: bool = true
const VERTICAL_SCALE_MATCHED: float = 158.0 / 156.8
## Dev-only, off by default (DevFlags `RENDER3D_VSCALE_MARKER`) — a bright box spanning
## exactly one storey (8 levels) at a fixed cell, so the look-call has a fixed reference
## that stretches WITH the board instead of a bespoke overlay.
static var VSCALE_MARKER: bool = false
## Facade texels per voxel is ART_SPECIFICATIONS' TEX_AUTHORING_N (16), so a
## 1024×512 facade spans 64×32 voxels.
const FACADE_SPAN_VOXELS: Vector2 = Vector2(64.0, 32.0)
## The five faces a voxel can show. TOP, SE (+x) and SW (+z) are the three the N view sees; NW (-x) and NE (-z) are the
## two the other views turn toward the camera (R3D-ROT-2). Names are base-grid faces, never screen sides.
enum Dir { TOP, SE, SW, NW, NE }
const DIR_STEP: Array[Vector3i] = [Vector3i(0, 1, 0), Vector3i(1, 0, 0), Vector3i(0, 0, 1), Vector3i(-1, 0, 0), Vector3i(0, 0, -1)]
const DIR_NORMAL: Array[Vector3] = [Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]
## R3D-ROT (Director, 2026-10-01: "one truth, turned by the camera alone, every face built up front") — the board meshes
## EVERY face a voxel can show, once, whatever the view: a rotation is the camera's yaw and two uniforms, nothing re-meshed.
## The faces turned away from the camera are culled by the GPU (`cull_back`), never by the mesher.
const ALL_DIRS: Array = [Dir.TOP, Dir.SE, Dir.SW, Dir.NW, Dir.NE]
## The shader's face SLOT (1 = the view's SE side, 2 = its SW side) of an x-facing and of a z-facing face, per view: the
## tone and the soot digit are the screen side's, never the world face's, so a wall keeps its tone through a rotation.
const VIEW_FACE_SLOTS: Dictionary = {
	"N": Vector2i(1, 2), "E": Vector2i(2, 1), "S": Vector2i(1, 2), "W": Vector2i(2, 1),
}
## The camera's yaw about the map per view, degrees added to D26's 45.
const VIEW_YAW_DEG: Dictionary = {"N": 0.0, "E": 90.0, "S": 180.0, "W": 270.0}
## ⚠️ THE MATHS HAPPENS IN sRGB, AND ONLY THE PRODUCT IS LINEARISED. The 2D path
## multiplies on sRGB-encoded values because a 2D canvas never converts; a spatial
## shader's ALBEDO is linear. Measured on the first desktop capture: fed raw, the board
## came out pale grey where 2D is dark. The facade sampler carries no `source_color`
## hint for the same reason — its luminance is a multiplier in sRGB space.
const OPAQUE_SHADER: String = """
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D facade : filter_nearest_mipmap, repeat_disable;
uniform vec3 base_color = vec3(0.6);
uniform float has_facade = 0.0;
// R3D-SURFACES — a photographic top-face plane for organic ground (has_facade == false, D34's other
// branch), REPEAT-tiled in world space at one texel-density (`TEX_AUTHORING_N`) per 8 GU, no mirroring
// (a mirrored tile hides seams a photograph cannot hide; a world-space plane only has to match at its
// own two borders). Side faces of a photo-surface material stay flat (D34: organic ground has no wall).
uniform sampler2D surface_tex : filter_linear_mipmap, repeat_enable;
// One flag per ROLE of an upward face (R3D-SURFACES S1): `rel < 0` is the floor stack (FLOOR_TOP / FLOOR_DEEP), every
// other upward face (a roof, a wall top, a crate top) is the roof role. A wall's side faces never read it: the wall is a facade.
uniform float has_surface_floor = 0.0;
uniform float has_surface_roof = 0.0;
// R3D-SURFACES macro modulation — one small (~256^2), shared, synthetic (not photographed, so no CC0
// sourcing question) low-frequency noise map that breaks up the plane's own repeat over a whole map: its
// period (61 GU) is coprime-ish to the plane's 8 GU and larger than any authored map, so it reads as one
// slow brightness/hue drift, never a second visible tile. R/G channels modulate brightness together,
// B modulates a faint warm/cool drift independently (see ASSETS/materials/_generic/macro_ground.png).
uniform sampler2D surface_macro : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray cell_plane : filter_linear, repeat_disable;  // texelFetch ignores the filter; only the soot blur reads it bilinear (B)
uniform int level_base = 0;
uniform int level_count = 1;
uniform int mesh_ground_level = 80;
uniform int rel_offset = -80;
uniform ivec2 plane_origin = ivec2(64, 64);
uniform ivec2 plane_size = ivec2(512, 512);
uniform float bucket_lum[12];
uniform vec4 soot_mult = vec4(0.38, 0.60, 0.76, 0.90);
uniform vec2 soot_char_range = vec2(0.10, 0.30);
uniform vec3 face_tone = vec3(1.0, 0.975, 0.945);
// R3D-ROT-2 — which face slot (1 = the view's SE side, 2 = its SW side) an x-facing and a z-facing face is, set per view.
uniform int face_x_slot = 1;
uniform int face_z_slot = 2;
uniform float depth_dim[5];
uniform float soot_smooth = 1.0;  // 1: a floor top's soot tone is the cell plane's B channel read bilinear (no square edges); 0: one cell, hard
// FIRE LIGHT (2026-10-18): the cell plane's A channel is how much of a cell's light is a fire's; it tints the face warm and the tint breathes
// (a flicker of `fire_time`, a phase per voxel column). Arithmetic only (no branch: an untaken branch costs on the Mali).
uniform float fire_time = 0.0;
uniform vec3 warm_color = vec3(1.40, 0.84, 0.50);
uniform vec3 cool_color = vec3(0.72, 1.30, 0.70);
// The A byte holds one hue: 0..127 warm (it breathes), 128..255 cool (a phosphorescent glow, steady). Arithmetic, no branch.
vec3 fire_tint(float a, ivec3 vv) {
	float ph = fract(float(vv.x * 7 + vv.z * 13) * 0.137) * 6.2831;
	float flick = 1.0 + 0.22 * sin(fire_time * 9.0 + ph) * sin(fire_time * 4.3 + ph * 1.7);
	float cool = step(0.5, a);
	float amount = (a - 0.502 * cool) * 2.0;
	return mix(vec3(1.0), mix(warm_color, cool_color, cool), clamp(amount * mix(flick, 1.0, cool), 0.0, 1.0));
}
uniform float pit_dark = 0.60;     // the inside of a crater (side faces and the tops below the walkable floor) is darkened by this
// ROOF R-D9 (Director 2026-10-12): a face looking INTO a hole a wall took (the material's FRESH twin, `_fresh_twin`) is freshly broken
// material: most of its cell's soot is taken off and it reads a little lighter; the wall's outer face around the opening keeps the
// soot. Arithmetic, no branch (an untaken branch costs on the Mali): 0 / 1 on every other material.
uniform float fresh_clean = 0.0;
uniform float fresh_lift = 1.0;
// A fresh face reads the cell IN FRONT of it (the hole), not its own: the light field holds a wall's inside unlit, so a hole's back
// drew black; the hole's cell carries the light that reaches the opening, so the face follows the room's light (a lamp put out darkens
// it too). One fetch either way: 0 = the face's own cell (every other material), 1 = the cell it looks into.
uniform float fresh_probe = 0.0;
varying vec3 v_world;
varying vec3 v_normal;
// R3D-7 — the cutaway, driven by the OcclusionSet: one texel per grid
// column holds (min level, max level, ring + 1). From min to max a voxel is ghosted; the levels below
// min (the wall's 2-voxel base) are untouched. A ghosted voxel dithers into discarded pixels and ghost
// diamonds, the diamonds' density being the ring's fill opacity.
uniform sampler2D occ_tex : filter_nearest, repeat_disable;
uniform int occ_on = 0;
// Roof GUs (R3D-7): the same texel, one per GU (8 x 8 columns), for a revealed roof's core. A column that has its own
// texel above (a wall, a roof's border, or their merge with a roof) wins; only a column without one asks the GU.
uniform sampler2D roof_tex : filter_nearest, repeat_disable;
uniform int roof_on = 0;
float cut_bayer(vec2 frag) {
	int bx = int(mod(frag.x, 4.0));
	int by = int(mod(frag.y, 4.0));
	float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (bayer[by * 4 + bx] + 0.5) / 16.0;
}
// 0 = keep, 1 = discard, 2 = ghost.
int cut_state(ivec3 v, vec2 frag) {
	if (occ_on == 0) {
		return 0;
	}
	ivec2 pc = ivec2(v.x, v.z) + plane_origin;
	if (pc.x < 0 || pc.y < 0 || pc.x >= plane_size.x || pc.y >= plane_size.y) {
		return 0;
	}
	vec4 t = texelFetch(occ_tex, pc, 0);
	int ring = int(floor(t.b * 255.0 + 0.5)) - 1;
	if (ring < 0) {
		if (roof_on == 0) {
			return 0;
		}
		ivec2 gc = ivec2(floor(vec2(float(v.x), float(v.z)) / 8.0)) + plane_origin / 8;
		if (gc.x < 0 || gc.y < 0 || gc.x >= plane_size.x / 8 || gc.y >= plane_size.y / 8) {
			return 0;
		}
		t = texelFetch(roof_tex, gc, 0);
		ring = int(floor(t.b * 255.0 + 0.5)) - 1;
		if (ring < 0) {
			return 0;
		}
	}
	int lvl = v.y + mesh_ground_level;
	if (lvl < int(floor(t.r * 255.0 + 0.5)) || lvl > int(floor(t.g * 255.0 + 0.5))) {
		return 0;
	}
	float fill = ring == 0 ? 0.14 : (ring == 1 ? 0.24 : 0.36);
	return fill > cut_bayer(frag) ? 2 : 1;
}
// A stable hash of a voxel in [0, 1): what makes charred tones vary from voxel to voxel. World (base) coordinates, so the
// pattern is the same from every view.
float char_hash(ivec3 c) {
	uint x = uint(c.x) * 73856093u ^ uint(c.y) * 19349663u ^ uint(c.z) * 83492791u;
	x = (x ^ (x >> 13u)) * 1274126177u;
	x = x ^ (x >> 16u);
	return float(x & 65535u) / 65536.0;
}
// The tone one cell's soot code gives a face: a ring of the ladder, or a charred voxel's own tone.
float soot_tone(float code, int face, ivec3 vv) {
	float ring = face == 0 ? floor(code / 36.0)
			: (face == 1 ? floor(mod(code, 36.0) / 6.0) : mod(code, 6.0));
	if (ring < 3.5) {
		return soot_mult[int(ring)];
	}
	if (ring > 4.5) {
		// charred: a tone per voxel (the hash runs only here, never on a clean or lightly sooted fragment)
		float ch = char_hash(vv);
		return mix(soot_char_range.x, soot_char_range.y, ch * ch);
	}
	return 1.0;
}
// PB-6 (2026-10-09): the sRGB curve as a cubic (the usual fit, within ~0.003 of the exact piecewise curve on [0, 1]) instead of
// three pow()s and a mix of both branches: 3.4 ms of GPU per frame on the Moto g04s at idle (SEG_BASE), for no visible change.
vec3 srgb_to_linear(vec3 c) {
	return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878);
}
void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_normal = NORMAL;
}
void fragment() {
	// The voxel this pixel belongs to: half a voxel back along the face normal.
	ivec3 v = ivec3(floor(v_world * 8.0 - v_normal * 0.01 + v_normal * fresh_probe));
	int cs = cut_state(v, FRAGCOORD.xy);
	if (cs == 1) {
		discard;
	}
	bool ghost = cs == 2; // GHOST_TOP
	int level = v.y + mesh_ground_level;
	ivec2 pc = ivec2(v.x, v.z) + plane_origin;
	int layer = level - level_base;
	float code = 172.0;
	int bucket = 255;
	float own_tone = 1.0;  // the plane's B: this cell's floor-top tone
	float warm = 0.0;      // the plane's A: how much of the light is a fire's
	bool in_plane = false;
	if (layer >= 0 && layer < level_count && pc.x >= 0 && pc.y >= 0
			&& pc.x < plane_size.x && pc.y < plane_size.y) {
		vec4 t = texelFetch(cell_plane, ivec3(pc, layer), 0);
		code = clamp(floor(t.r * 255.0 + 0.5), 0.0, 215.0);
		bucket = int(floor(t.g * 255.0 + 0.5));
		own_tone = t.b;
		warm = t.a;
		in_plane = true;
	}
	int face = v_normal.y > 0.5 ? 0 : (abs(v_normal.x) > 0.5 ? face_x_slot : face_z_slot);
	float f = face_tone[face] * bucket_lum[clamp(bucket, 0, 11)];
	float tone = soot_tone(code, face, v);
	if (face == 0 && soot_smooth > 0.5) {
		// The soot is one value per cell, so a scorch on a floor is a field of squares. The plane's B channel holds each cell's
		// floor-top tone, and ONE bilinear fetch at the pixel's own position blends it with the neighbours (Director 2026-10-05: no
		// square edges). The cell's own tone is swapped for the blend, so a charred voxel keeps its hashed variety. At a cell edge the
		// weight is 0.5 on each side, so the tone is continuous across it. (Two integer fetches of the neighbours' codes cost +3.6 ms
		// on the Moto at idle, four cost +5.8 ms; the tone is baked into the plane at write time instead.)
		if (in_plane) {
			float blur = texture(cell_plane, vec3((v_world.xz * 8.0 + vec2(plane_origin)) / vec2(plane_size), float(layer))).b;
			tone += blur - own_tone;
		}
	}
	f *= mix(tone, 1.0, fresh_clean) * fresh_lift;
	int rel = level + rel_offset;
	if (rel < 0) {
		f *= depth_dim[min(-rel - 1, 4)];
	}
	vec2 fr = mod(UV, 2.0);
	vec2 mirrored = mix(fr, 2.0 - fr, step(1.0, fr));
	// A side face BELOW the ground plane (a crater's walls, the map's cut) is the material's flat colour: the facade pattern
	// (brick courses, planks) belongs to what you walk on and to standing walls, not to the inside of a pit (Director 2026-10-05).
	// The walkable floor (rel -1) keeps its top texture; everything deeper in a crater is flat, tops and sides alike, or the pit reads as a
	// second floor of the same material under the first.
	bool flat_pit = rel < -1 || (rel < 0 && face != 0);
	float lum = (has_facade > 0.5 && !flat_pit) ? texture(facade, mirrored).r : 1.0;
	if (flat_pit) {
		f *= pit_dark;
	}
	vec3 warm_mult = fire_tint(warm, v);
	ALBEDO = srgb_to_linear(base_color * lum * f * warm_mult);
	if (face == 0 && !flat_pit && (rel < 0 ? has_surface_floor : has_surface_roof) > 0.5) {
		vec3 macro_n = texture(surface_macro, v_world.xz / 61.0).rgb;
		vec3 macro_mult = vec3(mix(0.85, 1.15, macro_n.r), mix(0.85, 1.15, macro_n.g), mix(0.90, 1.05, macro_n.b));
		ALBEDO = srgb_to_linear(texture(surface_tex, v_world.xz / 8.0).rgb * macro_mult * f * warm_mult);
	}
	if (ghost) {
		float tone = face == 0 ? 1.0 : (face == 1 ? 0.80 : 0.60);
		ALBEDO = srgb_to_linear(vec3(0.62, 0.67, 1.0) * tone * 0.85);
	}
}
"""
## PB-6 (2026-10-09): the same shader with the cutaway compiled OUT, for the faces the cutaway can never reach (the floor stack and
## the bottom `OcclusionSet.BASE_VISIBLE_LEVELS` of every wall: the ghost starts above them). A shader that CAN `discard` turns off the
## Mali's early hidden-surface removal (Forward Pixel Kill) for every pixel it draws, used or not: on the Moto g04s the board's
## `discard` alone was 9.5 ms of GPU per frame at idle (SEG_BASE 27.9 -> 18.4 with it removed). Each non-glass material gets a twin
## with this shader (`_solid_twin`), and the mesher gives the never-cut faces to the twin.
static var SOLID_SHADER: String = OPAQUE_SHADER \
	.replace("""	int cs = cut_state(v, FRAGCOORD.xy);
	if (cs == 1) {
		discard;
	}
	bool ghost = cs == 2; // GHOST_TOP""", "	bool ghost = false;")
## R3D-6 item 3 — damage decals: the opaque face shader's lighting and soot, with the face's colour
## replaced by one layer of the decal array (COLOR.r * 255 = the layer). The quad sits 0.02 voxel off
## its face, so the voxel lookup steps back 0.06 instead of 0.01 to stay in the voxel it decorates.
const DECAL_TAIL: String = """
	vec3 warm_mult = fire_tint(warm, v);
	vec4 d = texture(decals, vec3(UV, v_layer));
	// A bullet's mark (the first `bullet_layers` layers of the array) is stronger than a blast's: a DENTED or CRACKED
	// voxel keeps its face, so this decal is the only thing that says a round landed.
	float bullet = v_layer < bullet_layers ? 1.0 : 0.0;
	// A blast's mark on the FLOOR (a top-face decal) is burnt, whatever material the art was drawn for: pale clay or concrete
	// dust on a scorched floor read as another material (Director 2026-10-05). One rule, no per-material art.
	vec3 mark = d.rgb * mix(1.0, floor_char, v_burnt);
	ALBEDO = srgb_to_linear(mark * mix(1.0, bullet_darken, bullet) * f * warm_mult);
	ALPHA = clamp(d.a * mix(1.0, bullet_alpha_gain, bullet), 0.0, 1.0);
}
"""
## Tuning for the bullet family only (Rule 1: `var`, numbers). NEUTRAL (1.0 / 1.0) since 2026-10-02: ×2.5 / ×0.7 was tried for a
## weak mark and the Director saw the struck voxel read LIGHTER than its neighbours, so the decal is back to its own art; the
## knob stays for the day the art is redrawn to fill its voxel.
static var BULLET_DECAL_ALPHA_GAIN: float = 1.0
static var BULLET_DECAL_DARKEN: float = 1.0
static var DECAL_SHADER: String = OPAQUE_SHADER \
	.replace("render_mode unshaded, cull_back;", "render_mode unshaded, cull_back, depth_draw_never, blend_mix;") \
	.replace("varying vec3 v_normal;", "varying vec3 v_normal;\nvarying float v_layer;\nvarying float v_burnt;\nuniform float floor_char = 0.30;\nuniform sampler2DArray decals : filter_linear_mipmap, repeat_disable;\nuniform float bullet_layers = 0.0;\nuniform float bullet_alpha_gain = 1.0;\nuniform float bullet_darken = 1.0;") \
	.replace("	v_normal = NORMAL;", "	v_normal = NORMAL;\n	v_layer = floor(COLOR.r * 255.0 + 0.5);\n	v_burnt = 1.0 - COLOR.g;") \
	.replace("v_normal * 0.01", "v_normal * 0.06") \
	.replace("	bool ghost = cs == 2; // GHOST_TOP\n", "	if (cs == 2) {\n		discard;\n	}\n") \
	.replace("""	vec2 fr = mod(UV, 2.0);
	vec2 mirrored = mix(fr, 2.0 - fr, step(1.0, fr));
	// A side face BELOW the ground plane (a crater's walls, the map's cut) is the material's flat colour: the facade pattern
	// (brick courses, planks) belongs to what you walk on and to standing walls, not to the inside of a pit (Director 2026-10-05).
	// The walkable floor (rel -1) keeps its top texture; everything deeper in a crater is flat, tops and sides alike, or the pit reads as a
	// second floor of the same material under the first.
	bool flat_pit = rel < -1 || (rel < 0 && face != 0);
	float lum = (has_facade > 0.5 && !flat_pit) ? texture(facade, mirrored).r : 1.0;
	if (flat_pit) {
		f *= pit_dark;
	}
	vec3 warm_mult = fire_tint(warm, v);
	ALBEDO = srgb_to_linear(base_color * lum * f * warm_mult);
	if (face == 0 && !flat_pit && (rel < 0 ? has_surface_floor : has_surface_roof) > 0.5) {
		vec3 macro_n = texture(surface_macro, v_world.xz / 61.0).rgb;
		vec3 macro_mult = vec3(mix(0.85, 1.15, macro_n.r), mix(0.85, 1.15, macro_n.g), mix(0.90, 1.05, macro_n.b));
		ALBEDO = srgb_to_linear(texture(surface_tex, v_world.xz / 8.0).rgb * macro_mult * f * warm_mult);
	}
	if (ghost) {
		float tone = face == 0 ? 1.0 : (face == 1 ? 0.80 : 0.60);
		ALBEDO = srgb_to_linear(vec3(0.62, 0.67, 1.0) * tone * 0.85);
	}
}
""", DECAL_TAIL)

## One material's geometry for one chunk. The Packed arrays are MEMBERS on purpose:
## a Packed array is a value type, so `(dict["v"] as PackedVector3Array).append()`
## appends to a copy — measured on the first run: every surface came out empty and
## `add_surface_from_arrays` failed 139 times.
class SurfaceData:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	## Glass only: COLOR.r is the per-plane dim (R3D-6 item 2). Empty for every other material.
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	func add_quad(corners: Array[Vector3], unit: float, normal: Vector3,
			face_uvs: Array[Vector2], dim: float = -1.0, burnt: bool = false) -> void:
		var base_index: int = vertices.size()
		for i: int in range(4):
			vertices.append(corners[i] * unit)
			normals.append(normal)
			uvs.append(face_uvs[i])
			if dim >= 0.0:
				colors.append(Color(dim, 0.0 if burnt else 1.0, 1.0, 1.0))  ## g = 0: a decal the shader chars (a blast's floor mark)
		for offset: int in [0, 1, 2, 0, 2, 3]:
			indices.append(base_index + offset)

	## One triangle, wound so its front faces `normal` (a `cull_back` material draws only that side). G-D54's rim prisms.
	## `broken` (2026-10-10): a wall of a hole's RIM (COLOR.b = 0): the glass edge shader draws the crack's ink on it.
	func add_tri(corners: Array, unit: float, normal: Vector3, dim: float = -1.0, broken: bool = false) -> void:
		var a: Vector3 = corners[0]
		var b: Vector3 = corners[1]
		var c: Vector3 = corners[2]
		if (b - a).cross(c - a).dot(normal) > 0.0:   ## the quads' convention (`_dent_quad`): flip a triangle that faces +normal this way
			var swap: Vector3 = b
			b = c
			c = swap
		var base_index: int = vertices.size()
		for p: Vector3 in [a, b, c]:
			vertices.append(p * unit)
			normals.append(normal)
			uvs.append(Vector2.ZERO)
			if dim >= 0.0:
				colors.append(Color(dim, 1.0, 0.0 if broken else 1.0, 1.0))
		indices.append_array([base_index, base_index + 1, base_index + 2])


var _room: Node = null
var _cell_to_world: Callable
var _camera: Camera3D = null
## RENDER3D R3D-3 step 2 — every chunk mesh (and the vscale marker) parents here, not
## directly under `self`, so `VERTICAL_SCALE` stretches only the geometry: `_camera` stays
## a direct child of `self` and is unaffected by this node's non-uniform scale.
var _geometry_root: Node3D = null
## R3D-6 item 2 — one quad per live 2D crack sprite.
const GlassCrackMirror3DClass = preload("res://godot/scripts/geometry/glass_crack_mirror3d.gd")
const GlassVoxelFall3DRef = preload("res://godot/scripts/geometry/glass_voxel_fall3d.gd")
const ShardField3DRef = preload("res://godot/scripts/geometry/shard_field3d.gd")
const PaneFrameRef = preload("res://godot/scripts/systems/destruction/pane_frame.gd")
var _crack_mirror: Node3D = null
var _ground_level: int = 0
## Vector3i(grid x, level, grid y) → index into _material_ids.
var _occ: Dictionary = {}
var _by_chunk: Dictionary = {}  ## Vector2i → {Vector3i: true}
var _chunk_nodes: Dictionary = {}  ## Vector2i → MeshInstance3D
## The chunks and levels the last blast commit touched, so the soot and light beats
## that follow re-upload the same levels.
var _blast_chunks: Dictionary = {}
var _blast_levels: Dictionary = {}
var _material_ids: PackedStringArray = PackedStringArray()
## R3D-6 item 3 — "family|material|variant" → layer of `_decal_array`; the pseudo-material that draws them.
const DECAL_MATERIAL_ID: String = "__decals__"
const DECAL_LIFT_VOXELS: float = 0.02
var _decal_layer: Dictionary = {}
var _decal_array: Texture2DArray = null
var _decal_material_index: int = -1
## R3D-SURFACES — one shared macro-modulation texture, lazily resolved and reused by every
## photographic-surface material (it is not per-material art, see the shader uniform's comment).
## Q5 (2026-10-09): per RUN, like the facades and surfaces below (static): one file, the same for every map.
static var _surface_macro_tex: ImageTexture = null
static var _surface_macro_tried: bool = false
var _material_index: Dictionary = {}
## PB-6: material index -> its SOLID twin's index (the same material without the cutaway, see `SOLID_SHADER`), -1 for glass, the
## decals and the twins themselves. The twin sits in `_material_ids` (id + `SOLID_SUFFIX`), `_material_glass` and `_shader_materials`
## like any material, so every loop that sets uniforms reaches it; it is never in `_material_index`.
var _solid_twin: PackedInt32Array = PackedInt32Array()
## ROOF R-D9: material index -> its FRESH twin (the faces that look into a hole in a wall; `fresh_clean` / `fresh_lift`), -1 for none.
## A fresh twin has its own solid twin (`_solid_twin`), so the cutaway swap works on it as on any material.
var _fresh_twin: PackedInt32Array = PackedInt32Array()
## Director 2026-10-12: the concrete inside a hole is fresh — no soot, lit by the light at the opening (never brighter than the room
## allows: a dark room keeps it dark). No lift (1.0, was 1.3 until the inside lost its texture, 2026-10-12): the flat material colour already
## sets it apart from the textured wall, and it is also the front-to-back ramp of a rubble block.
static var FRESH_CLEAN: float = 1.0
static var FRESH_LIFT: float = 1.0
## Wood keeps the concrete model (Director, 2026-10-12): the inside of its hole is the SAME texture, lighter (`FRESH_LIFT_TEXTURED`).
static var FRESH_KEEPS_FACADE: Array[String] = ["wood", "plywood", "cardboard", "fabric"]
static var FRESH_LIFT_TEXTURED: float = 1.3
## Per material (Director 2026-10-12): wood's hole is lighter, plywood's has the NORMAL shade (no artificial lightening), same texture.
static var FRESH_LIFT_OF: Dictionary = {"wood": 1.3, "plywood": 1.0, "cardboard": 0.6, "fabric": 0.6}
## Cardboard and fabric have no FRESH inside to their opening (Director, 2026-10-12): the zone around the hole is SCORCHED instead, so it keeps the
## soot (`fresh_clean` 0) and reads darker (lift 0.6).
static var FRESH_CLEAN_OF: Dictionary = {"cardboard": 0.0, "fabric": 0.0}
const FRESH_SUFFIX: String = "#fresh"
var _warned_cut_below: bool = false
## PB-6: the chunks the cutaway currently reaches (a ghosted column or a revealed roof GU in them): only these draw the
## cuttable shader; every other chunk's surfaces point at the solid twins. Switched per occlusion update by material swap
## (`_apply_chunk_cut`), never a remesh. `_chunk_surface_materials`: chunk -> the base material index of each mesh surface.
var _cut_chunks: Dictionary = {}
var _chunk_surface_materials: Dictionary = {}
const SOLID_SUFFIX: String = "#solid"
var _material_glass: Array[bool] = []
## ROOF_MASTER_PLAN v0.30 (Director, 2026-10-16: a cloth has no thickness): per claim, 1 = a voxel of a SOFT roof (a ceiling slab of a material that has a
## `SoftSheetPresets` row). The voxel stays the INDEX (damage, hole, fire, support, light, shots) but is DRAWN as one flat plane, the underside of its
## level (resting on a wall's top), and hides nothing beside it. Built once per store in `_collect_store`; read-only for the mesher's worker threads.
var _sheet_claim: PackedByteArray = PackedByteArray()
## ROOF_MASTER_PLAN v0.41: the room draws every soft roof as a `SoftSheet3D` at rest from the load (`Room.soft_roofs_rest`), so the mesher draws no flat plane for it.
var _sheet_is_drawn: bool = false
var _shader_materials: Array[ShaderMaterial] = []
## R3D-PROPS: prop-mesh materials (`prop_mesh3d.gdshader`) kept lit by the same pass as the board's
## own materials, without joining `_shader_materials` (which other code indexes 1:1 against
## `_material_glass`/`_material_index`). A prop registers on spawn, unregisters on despawn.
var _prop_materials: Array[ShaderMaterial] = []
var _light_ladder: Array[float] = []
var _soot_mult: Array[float] = []

## R3D-PROPS Tier 3/4 — one `PropMesh3D` per `VoxelBoard.mesh_props()` entry, keyed by the
## instance's own id so `Room` can find and remove one after `spawn_prop_shatter()` fires.
var _mesh_prop_nodes: Dictionary = {}
var _fragment_nodes: Array = []   ## PropFragments3D: the voxel fragments / piles of broken Tier 4 props
var _tone: Array[float] = []
var _px_per_unit: float = 1.0
## CAPTURE_RAILS §7.4 — a rail's ORBIT turns the camera through yaws the game never has. NAN = off (the view's own yaw). Camera only:
## the face slots, the cutaway and the actors' light follow the LOGICAL view, which the rail switches at each half quarter-turn.
var capture_yaw: float = NAN
## R3D-ROT-2 — the view the board is turned to (the camera's yaw; the mesh does not depend on it).
var _view: String = "N"
var _origin_2d: Vector2 = Vector2.ZERO
var _to_gu: Transform2D = Transform2D.IDENTITY
var _plane: Texture2DArray = null
var _level_min: int = 0
var _level_max: int = -1
## Per-remesh phase clocks (usec), reset by _remesh().
var _store: VoxelStore = null
## Claims grouped by chunk: `_chunk_claims[_chunk_start[c] .. _chunk_start[c + 1]]`, chunk
## c = cy * _chunk_cols + cx over the store's padded bounds.
var _chunk_claims := PackedInt32Array()
var _chunk_start := PackedInt32Array()
var _chunk_cols: int = 0
var _chunk_rows: int = 0
var _chunk_x0: int = 0
var _chunk_y0: int = 0
## Store material index → this board's material index.
var _store_material := PackedInt32Array()
var _t_collect: int = 0
var _t_merge: int = 0
var _t_commit: int = 0

## RENDER3D R3D-3 step 4 — the remesh's collect+merge phase (pure data, no scene-tree or
## RenderingServer touch) runs on a `WorkerThreadPool` task; only the mesh commit (making
## `ArrayMesh`/`MeshInstance3D` and adding them under `_geometry_root`) stays on the main
## thread, in `_process()`. `-1` = idle. Only ONE remesh task is ever in flight: a request
## that arrives while one is running is coalesced into `_remesh_queue` instead of starting
## a second task, since both would read `_store`'s arrays while nothing else in this
## turn-based model writes them mid-remesh — a second concurrent WRITER is the actual
## hazard this avoids, not a second reader.
var _remesh_task_id: int = -1
var _remesh_result: Array = []  ## [{chunk, surfaces, faces, quads}], written by the task
var _remesh_task_end_us: int = 0  ## set by the task itself, off-thread, when its loop ends
var _remesh_meta: Dictionary = {}
var _remesh_queue: Dictionary = {}  ## chunk -> true, merged into the next task on completion
var _remesh_queue_meta: Dictionary = {}


## PB-2 (2026-10-08): `BOARD_STEP_MS=<ms>` holds the main thread that long after each phase of `build()`, so the host's
## `dumpsys meminfo` polls (`device_run.py --mem-poll 1`) can tell WHICH phase the driver's memory (GL mtrack) grows in; the
## engine's own allocator total is printed beside it. 0 (the default) is a no-op. Diagnostic only: it stalls the load.
var _step_ms: int = 0


func _diag_step(label: String) -> void:
	if _step_ms <= 0:
		return
	var rd: RenderingDevice = RenderingServer.get_rendering_device()
	print("[BOARD-STEP] %s — engine vram %.1f MiB, %d node(s)" % [label,
		float(rd.get_memory_usage(RenderingDevice.MEMORY_TOTAL)) / 1048576.0 if rd != null else -1.0, get_tree().get_node_count()])
	OS.delay_msec(_step_ms)


## Build the whole board. `cell_to_world` is Room's own GU-centre → 2D world point
## (it carries VISUAL_GRID_OFFSET, which this file must never know).
func build(room: Node, cell_to_world: Callable) -> void:
	_room = room
	_cell_to_world = cell_to_world
	_ground_level = GeometryCoords.PLAYABLE_LEVEL
	var t0: int = Time.get_ticks_usec()
	CHUNK_VOXELS = int(str(room.call("_dev_flag", "RENDER3D_CHUNK", "16")))
	LOAD_PARALLEL = str(room.call("_dev_flag", "RENDER3D_LOAD_PARALLEL", "1")) != "0"
	GLASS_RIM_ON = str(room.call("_dev_flag", "GLASS_RIM", "1")) != "0"   ## G-D54's A/B
	VERTICAL_SCALE = _read_vertical_scale(room)
	VSCALE_MARKER = str(room.call("_dev_flag", "RENDER3D_VSCALE_MARKER", "0")) != "0"
	## Instruments (R3D-LOOK handset A/B, 2026-10-05): the floor's soot smoothing and the crater darkening, switchable on a release APK
	## through `dev_flags.cfg`. Defaults are the shipped look.
	SOOT_SMOOTH = str(room.call("_dev_flag", "SOOT_SMOOTH", "1")) != "0"
	_geometry_root = Node3D.new()
	_geometry_root.name = "Geometry"
	_geometry_root.scale.y = VERTICAL_SCALE
	add_child(_geometry_root)
	_store = VoxelStore.active
	var counts: Dictionary = _collect_store(_store) if _store != null else _collect()
	var t1: int = Time.get_ticks_usec()
	_step_ms = int(str(room.call("_dev_flag", "BOARD_STEP_MS", "0")))
	_diag_step("a collected")
	_read_look()
	var tp0: int = Time.get_ticks_usec()
	_build_plane()
	var tp1: int = Time.get_ticks_usec()
	_diag_step("b plane array")
	_make_camera()
	_crack_mirror = GlassCrackMirror3DClass.new()
	_crack_mirror.name = "GlassCracks"
	_geometry_root.add_child(_crack_mirror)
	_crack_mirror.call("setup", room._voxel_board, _ground_level)
	for i: int in range(_shader_materials.size()):
		## The edge twins too (their shader is built at run time, so it has no path): an opening must cut a pane's edge faces.
		if _material_glass[i] and (_is_glass_edge[i] or _shader_materials[i].shader.resource_path.get_file().begins_with("glass_pane3d")):
			_crack_mirror.pane_materials.append(_shader_materials[i])
			if _shader_materials[i].next_pass is ShaderMaterial:  ## the add pass is cut by the same openings
				_crack_mirror.pane_materials.append(_shader_materials[i].next_pass)
	_diag_step("c camera + crack mirror")
	_warm_glass_fall.call_deferred()
	_warm_rubble.call_deferred()
	var quads: int = 0
	var faces: int = 0
	var chunk_list: Array = _store_chunks() if _store != null else _by_chunk.keys()
	var chunk_n: int = 0
	var tp2: int = Time.get_ticks_usec()
	var tp3: int = tp2
	if _store != null and _step_ms <= 0 and LOAD_PARALLEL:
		## PB-6 (2026-10-09): the load's chunks are collected and merged on the WorkerThreadPool, all at once, then committed
		## here in order. `_collect_and_merge_chunk()` only READS the store and this board's tables (the threaded remesh has
		## always run it off the main thread); each task fills its own Dictionary, so no container is written by two threads.
		## Desktop SEG_HEAVY: the serial merge was ~760 ms of the board's ~1.7 s; the Moto's eight cores take the same split.
		var holders: Array = []
		for i: int in range(chunk_list.size()):
			holders.append({})
		var group: int = WorkerThreadPool.add_group_task(
			func(i: int) -> void: (holders[i] as Dictionary).merge(_collect_and_merge_chunk(chunk_list[i])),
			chunk_list.size(), -1, true, "board3d load merge")
		WorkerThreadPool.wait_for_group_task_completion(group)
		tp3 = Time.get_ticks_usec()
		for i: int in range(chunk_list.size()):
			var collected: Dictionary = holders[i]
			var t2c: int = Time.get_ticks_usec()
			_commit_chunk_mesh(chunk_list[i], collected["surfaces"])
			_t_collect += int(collected["collect_us"])
			_t_merge += int(collected["merge_us"])
			_t_commit += Time.get_ticks_usec() - t2c
			faces += int(collected["faces"])
			quads += int(collected["quads"])
	else:
		for chunk: Vector2i in chunk_list:
			var built: Vector2i = _build_chunk(chunk)
			faces += built.x
			quads += built.y
			chunk_n += 1
			if chunk_n % maxi(1, chunk_list.size() / 4) == 0:
				_diag_step("d chunks %d/%d (%d materials so far)" % [chunk_n, chunk_list.size(), _shader_materials.size()])
	var tp4: int = Time.get_ticks_usec()
	if VSCALE_MARKER:
		_add_vscale_marker()
	_build_mesh_props()
	_diag_step("e mesh props")
	var tp5: int = Time.get_ticks_usec()
	_build_prop_shadows()
	_diag_step("f prop shadows")
	var t2: int = Time.get_ticks_usec()
	var fields: Dictionary = {
		"voxels": int(counts.get("cells", _occ.size())), "slice_voxels": counts["slices"],
		"column_voxels": counts["columns"], "slab_voxels": counts["slabs"],
		"faces": faces, "quads": quads,
		"chunks": int(counts.get("chunks", _by_chunk.size())),
		"materials": _material_ids.size(), "collect_ms": float(t1 - t0) / 1000.0,
		"mesh_ms": float(t2 - t1) / 1000.0, "plane_levels": _level_max - _level_min + 1,
	}
	print("[BOARD3D] %d voxel(s) (slices %d, columns %d, slabs %d) → %d face(s) → %d quad(s) in %d chunk(s), %d material(s), plane levels %d..%d; collect %.0f ms, mesh %.0f ms; source %s"
		% [fields["voxels"], fields["slice_voxels"], fields["column_voxels"],
		fields["slab_voxels"], faces, quads, fields["chunks"],
		fields["materials"], _level_min, _level_max, fields["collect_ms"],
		fields["mesh_ms"],
		"store" if _store != null else "objects"])
	Telemetry.event("board3d.built", fields)
	on_occlusion(_room._occlusion_set)
	print("[LOAD-SPLIT] board3d.build: plane %.0f ms, camera+mirror %.0f, chunks parallel %.0f (worker collect %.0f + merge %.0f summed), commit %.0f, mesh props %.0f, prop shadows %.0f, occlusion %.0f"
		% [float(tp1 - tp0) / 1000.0, float(tp2 - tp1) / 1000.0, float(tp3 - tp2) / 1000.0, float(_t_collect) / 1000.0,
		float(_t_merge) / 1000.0, float(tp4 - tp3) / 1000.0, float(tp5 - tp4) / 1000.0, float(t2 - tp5) / 1000.0,
		float(Time.get_ticks_usec() - t2) / 1000.0])


## RENDER3D R3D-4b — what an actor's billboard needs from the board, and nothing else. The 2D
## world point is the same one Room hands `build()` (VISUAL_GRID_OFFSET included), so an actor's
## `global_position` lands on the ground exactly where its 2D feet do.
func ground_point(point_2d: Vector2) -> Vector3:
	var gu: Vector2 = _to_gu * (point_2d - _origin_2d)
	return Vector3(gu.x + 0.5, 0.0, gu.y + 0.5)


## UNIVERSAL GRAVITY for actors (Director, 2026-10-18: "todos os atores sujeitos a gravidade, alem dos props e outros objetos"): the height (board-local y)
## an actor standing at `p` rests at. What is under its feet decides: the top of the highest STANDING voxel at or below the floor top (a dug pit's bed, a
## crater's bottom; the floor top itself is y = 0), or, over a body of liquid, what the room says the liquid holds up (a crust's plate, ice, a quicksand
## the agent sank into: `Room.liquid_stand_y`). Never above the ground plane: an actor does not climb onto what stands on the floor. 0 outside the store.
func stand_height(p: Vector3, actor: Node = null) -> float:
	if _room != null and _room.has_method("liquid_stand_y"):
		var on_liquid: float = _room.liquid_stand_y(Vector2i(floori(p.x), floori(p.z)), actor)
		if not is_nan(on_liquid):
			return on_liquid
	var store: VoxelStore = VoxelStore.active
	if store == null:
		return 0.0
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var x: int = floori(p.x / unit)
	var y: int = floori(p.z / unit)
	for lv in range(_ground_level - 1, store.l0 - 1, -1):
		if store.has_solid(x, y, lv):
			return float(lv + 1 - _ground_level) * unit * VERTICAL_SCALE
	return 0.0


## ROOF RF-2 (Director, 2026-10-14: the grenade's smoke rose THROUGH the roof): the height (board-local y) of the underside of the first
## standing ROOF voxel (a CEILING slab's) above the point `p`, or INF when no roof covers its column (or it is outside the store). A puff
## stops climbing there. Walls do not count: a puff born in a wall's hole keeps rising past the wall above it, as it always did.
func ceiling_above(p: Vector3) -> float:
	var store: VoxelStore = VoxelStore.active
	if store == null or p == ParticleMath.NO_ANCHOR:
		return INF
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var x: int = floori(p.x / unit)
	var y: int = floori(p.z / unit)
	var from: int = _ground_level + floori(p.y / (unit * VERTICAL_SCALE)) + 1
	for lv in range(maxi(from, store.l0), store.l0 + store.nl):
		if not store.has_cell(x, y, lv):
			continue
		var claim: int = store.owner[store.cell_index(x, y, lv)]
		var slab: Slab = store.container_of(claim) as Slab if claim >= 0 else null
		if slab != null and slab.role == Slab.Role.CEILING:
			return float(lv - _ground_level) * unit * VERTICAL_SCALE
	return INF


## The world point at the CENTRE of one face of a voxel (`normal`: the face's outward direction, base coordinates). The one place a
## shot's tracer, sparks, chips and dent decal take their impact point from, so the three can never land on different spots
## (Director, 2026-10-05: "o traçante, a faísca e o decal estão batendo em 3 pontos diferentes").
## The cloths this board draws (`SoftSheet3D`), registered by `Room.release_roof_sheet`: a fire still creeping over a roof that has since let go glows ON the cloth.
var _soft_sheets: Array = []


func register_soft_sheet(sheet: Node3D) -> void:
	_soft_sheets.append(sheet)


## The roof GUs the cutaway has open now (last `on_occlusion`), for a cloth that appears while the agent stands under its roof.
var _roof_gus_open: Dictionary = {}


var _cut_columns_open: Dictionary = {}


func sheet_reveal_state(sheet: SoftSheet3D) -> void:
	sheet.set_revealed(sheet.covers_any_column(_cut_columns_open) if sheet.is_wall() else sheet.covers_any_gu(_roof_gus_open))


func voxel_face_point(grid_pos: Vector2i, level: int, normal: Vector3) -> Vector3:
	if normal == Vector3.UP:
		for sheet in _soft_sheets:
			if is_instance_valid(sheet) and (sheet as SoftSheet3D).visible and (sheet as SoftSheet3D).covers(grid_pos):
				var on_cloth: Vector3 = (sheet as SoftSheet3D).column_point(grid_pos)
				return Vector3(on_cloth.x, on_cloth.y * VERTICAL_SCALE, on_cloth.z)
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var centre := Vector3((float(grid_pos.x) + 0.5) * unit, (float(level - _ground_level) + 0.5) * unit * VERTICAL_SCALE,
		(float(grid_pos.y) + 0.5) * unit)
	return centre + Vector3(normal.x, normal.y * VERTICAL_SCALE, normal.z) * (0.5 * unit)


## The 2D particle pair (`pos`, `floor`) that `particle_origin()` turns back into `world_point`: the inverse of that map, for a caller
## whose emitters take 2D positions (the tracer, the debris and smoke overlays). `ground_point()` is (gu + 0.5), the height is the
## 2D vertical offset over `px_per_unit * cos 30`.
func particle_pair(world_point: Vector3) -> Array[Vector2]:
	var floor_2d: Vector2 = _origin_2d + _to_gu.affine_inverse() * Vector2(world_point.x - 0.5, world_point.z - 0.5)
	var pos_2d: Vector2 = floor_2d + Vector2(0.0, -world_point.y * _px_per_unit * ParticleMathRef.COS_ELEVATION)
	return [pos_2d, floor_2d]


## RENDER3D R3D-4e-1 — the 3D point a VFX emission at `world_pos` (2D) comes from. `floor_pos` is the 2D
## point of the ground beneath it (the detonation calls carry both); the difference is the height.
func particle_origin(world_pos: Vector2, floor_pos: Vector2) -> Vector3:
	return ParticleMathRef.origin_from_floor(
		ground_point(floor_pos), floor_pos, world_pos, lattice_basis(), _px_per_unit)


## HERITAGE T2 W4 — the inverse of `particle_origin()` for a GLOBAL point: [its 2D point, the 2D floor point under it],
## the pair every emitter and the tracer still take (the 2D contract), so an effect lands back on exactly `p`.
func lift_pair_of_global(p: Vector3) -> Array:
	var w: Vector3 = to_local(p)
	var floor_2d: Vector2 = _origin_2d + _to_gu.affine_inverse() * Vector2(w.x - 0.5, w.z - 0.5)
	var lifted: Vector2 = floor_2d - Vector2(0.0, w.y * _px_per_unit * ParticleMathRef.COS_ELEVATION)
	return [lifted, floor_2d]


## RENDER3D R3D-5b — the 2D→ground map itself, for a `GroundCanvas3D` that carries thousands of vertices
## and cannot afford a method call each: ground_point(p) = (gu.x + 0.5, 0, gu.y + 0.5) with
## gu = ground_affine() * (p - ground_origin()).
func ground_affine() -> Transform2D:
	return _to_gu


## The absolute level the board's ground plane sits at (Rule 9: asked, never typed).
func ground_level() -> int:
	return _ground_level


func ground_origin() -> Vector2:
	return _origin_2d


## RENDER3D R3D-5a — PICKING. The cell under a screen position, by a camera ray against the ground plane.
## The world's ground unit IS the room's cell (`ground_point()` puts cell (i, j) at (i + 0.5, j + 0.5)), so
## the cell is `(floor(x), floor(z))` of where the ray meets y = 0: no lattice, no tilemap, and no 2D canvas
## transform in the picking path. `screen_pos` is in viewport coordinates, as an input event carries it.
## Returns `INVALID` (-9999, -9999) when the ray does not reach the plane (a camera looking away from it).
const INVALID_PICK := Vector2i(-9999, -9999)


func pick_ground(screen_pos: Vector2) -> Vector3:
	var origin: Vector3 = _camera.project_ray_origin(screen_pos)
	var dir: Vector3 = _camera.project_ray_normal(screen_pos)
	if absf(dir.y) < 1e-6:
		return Vector3(INF, INF, INF)
	var t: float = -origin.y / dir.y
	return origin + dir * t


func pick_cell(screen_pos: Vector2) -> Vector2i:
	var hit: Vector3 = pick_ground(screen_pos)
	## R3D-PROPS (2026-09-29): a prop has a HEIGHT, and the ground-plane hit lands on whatever is BEHIND it on screen —
	## clicking a crate's face selected the cell past the crate. So the ray is also asked about each prop's box, and the
	## nearest wins: what the eye sees under the cursor is what is picked. Walls are not asked (their cut-away and ghost
	## views are what let the player click past them).
	var prop_hit: Vector2i = _pick_prop_cell(screen_pos, hit)
	if prop_hit != INVALID_PICK:
		return prop_hit
	if not is_finite(hit.x):
		return INVALID_PICK
	return Vector2i(floori(hit.x), floori(hit.z))


## The GU of the standing prop the camera ray meets BEFORE it meets the ground (or the ground at all), else INVALID_PICK.
## Boxes are one GU wide and `storeys` (or a mesh prop's `mesh_size.y`) tall in world units, stretched by
## `VERTICAL_SCALE` like the geometry.
func _pick_prop_cell(screen_pos: Vector2, ground_hit: Vector3) -> Vector2i:
	var board: VoxelBoard = _room._voxel_board
	if board == null:
		return INVALID_PICK
	var origin: Vector3 = _camera.project_ray_origin(screen_pos)
	var dir: Vector3 = _camera.project_ray_normal(screen_pos)
	var best_t: float = origin.distance_to(ground_hit) if is_finite(ground_hit.x) else INF
	var best: Vector2i = INVALID_PICK
	var per_axis: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	for block: PropBlock in board.prop_blocks():
		if block.voxels.is_empty():
			continue
		var first: Vector2i = block.voxels[0].grid_pos
		var gu := Vector2i(first.x >> 3, first.y >> 3)
		## The cheap test first: the box of the block as built. Only a ray that meets it pays for the scan of its voxels,
		## which finds the top that is actually still standing (`_pick_prop_cell()` runs on every pointer move).
		var full: float = float(block.voxels.back().level + 1 - _ground_level) / float(per_axis) * VERTICAL_SCALE
		if PickMathRef.ray_box(origin, dir, gu, full) < 0.0:
			continue
		var top: int = -1
		for v: Voxel in block.voxels:
			if v.damage_state != Voxel.DamageState.DESTROYED:
				top = maxi(top, v.level)
		if top < 0:
			continue
		var height: float = float(top + 1 - _ground_level) / float(per_axis) * VERTICAL_SCALE
		var t: float = PickMathRef.ray_box(origin, dir, gu, height)
		if t >= 0.0 and t < best_t:
			best_t = t
			best = gu
	for inst: MeshPropInstance in board.mesh_props():
		if inst.shattered:
			continue
		var t: float = PickMathRef.ray_box(origin, dir, inst.cell, inst.mesh_size.y * VERTICAL_SCALE)
		if t >= 0.0 and t < best_t:
			best_t = t
			best = inst.cell
	return best


## Where a world point is on screen, in viewport coordinates (dev probes and tests; the ground version is below).
func screen_of_world(p: Vector3) -> Vector2:
	return _camera.unproject_position(p)


## The inverse of `pick_cell()`: where cell `cell`'s centre is on screen, in viewport coordinates.
func cell_screen_center(cell: Vector2i) -> Vector2:
	return _camera.unproject_position(Vector3(float(cell.x) + 0.5, 0.0, float(cell.y) + 0.5))


## R3D-ROT — a screen displacement (viewport pixels) as the displacement it is on the 2D lattice the camera follows: two
## camera rays against the ground, carried back through the lattice map. Equals `delta / zoom` in the N view.
func lattice_delta(screen_delta: Vector2) -> Vector2:
	var centre: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var a: Vector3 = pick_ground(centre)
	var b: Vector3 = pick_ground(centre + screen_delta)
	if not (is_finite(a.x) and is_finite(b.x)):
		return screen_delta
	return _to_gu.affine_inverse().basis_xform(Vector2(b.x - a.x, b.z - a.z))


func camera_basis() -> Basis:
	return _camera.global_transform.basis


## R3D-WORLD — the viewport pixel `world` is drawn at in the live view.
func screen_of(world: Vector3) -> Vector2:
	return _camera.unproject_position(world) if _camera != null else Vector2.ZERO


## R3D-WORLD — where `world` appears on screen in the live view, in `item`'s CANVAS coordinates (the 2D camera's world
## space): for a 2D element that stays a screen-space drawing (a UI marker) but has to stand over a world point. In view
## N it is the 2D lattice point of that world point.
func canvas_point(world: Vector3, item: CanvasItem) -> Vector2:
	if _camera == null:
		return Vector2.ZERO
	return item.get_canvas_transform().affine_inverse() * _camera.unproject_position(world)


## R3D-WORLD — the camera basis of the BASE view (N): what a 2D-lattice displacement means in the world.
##
## The 2D lattice is the N lattice in every view (R3D-ROT), so a 2D simulation (every VFX overlay, R3D-4e) runs in the N
## view's screen plane whatever the camera shows. Carried into the world through THIS basis — not the live camera's — a
## particle's path is world state: it stays put when the view turns, and the camera merely sees it from another side.
## Only a particle's SHAPE (a disc, a chip) is turned to face the live camera (`camera_basis()`). Identical to
## `camera_basis()` in view N, so nothing changes there.
func lattice_basis() -> Basis:
	return ParticleMathRef.lattice_basis()


## Screen pixels per world unit at 2D zoom 1: the scale every baked actor frame was drawn at.
func px_per_unit() -> float:
	return _px_per_unit


## RENDER3D R3D-3 step 2 — `RENDER3D_VSCALE=matched` (or any float string) selects the
## vertical-scale variant for the look-call; anything else (including unset) is the
## true-cube default.
func _read_vertical_scale(room: Node) -> float:
	var raw: String = str(room.call("_dev_flag", "RENDER3D_VSCALE", "1.0"))
	if raw == "matched":
		return VERTICAL_SCALE_MATCHED
	var parsed: float = raw.to_float()
	return parsed if parsed > 0.0 else 1.0


## A bright, unshaded box spanning exactly one storey (8 levels, one world Y-unit in
## `_geometry_root`'s local space, so it stretches with `VERTICAL_SCALE` exactly like the
## board's own geometry) at a fixed, open PLAYGROUND cell — the Director's fixed reference
## for the look-call, standing in for a baked agent this stage doesn't have wired in yet.
func _add_vscale_marker() -> void:
	var marker := MeshInstance3D.new()
	marker.name = "VScaleMarker"
	var box := BoxMesh.new()
	box.size = Vector3(0.06, 1.0, 0.06)
	marker.mesh = box
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.0, 1.0)
	marker.material_override = mat
	marker.position = Vector3(5.5, 0.5, 5.5)
	_geometry_root.add_child(marker)


## Guards against the node leaving the tree (a map reload/rotation freeing this board to
## build a fresh one) while a remesh task is still reading `self` on a background thread —
## a background task holding an implicit `self` reference outliving this Node's free would
## be a use-after-free. Blocks briefly only in that rare case; a normal frame never hits it.
func _exit_tree() -> void:
	if _remesh_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_remesh_task_id)
		_remesh_task_id = -1


## FIRE LIGHT: while a fire burns the warm tint breathes, a flicker of this clock in the face and mesh shaders (no repaint: the planes do not move).
var fire_flicker: bool = false


func _process(_delta: float) -> void:
	if _remesh_task_id != -1 and WorkerThreadPool.is_task_completed(_remesh_task_id):
		_finish_remesh_task()
	if fire_flicker:
		var fire_clock: float = float(Time.get_ticks_msec()) / 1000.0
		for i: int in range(_shader_materials.size()):
			if not _material_glass[i]:
				(_shader_materials[i] as ShaderMaterial).set_shader_parameter("fire_time", fire_clock)
		for pm: ShaderMaterial in _prop_materials:
			pm.set_shader_parameter("fire_time", fire_clock)
	if _camera == null or _room == null:
		return
	var cam2d: Camera2D = _room.camera
	var centre: Vector2 = cam2d.get_screen_center_position()
	var gu: Vector2 = _to_gu * (centre - _origin_2d)
	var target := Vector3(gu.x + 0.5, 0.0, gu.y + 0.5)
	_camera.size = get_viewport().get_visible_rect().size.y / cam2d.zoom.y / _px_per_unit
	if not is_nan(capture_yaw):
		_camera.rotation_degrees = Vector3(-30.0, 45.0 + capture_yaw, 0.0)
	_camera.position = target + _camera.basis.z * 200.0


## R3D-7 spike — the dither cutaway. `CUTAWAY_RADIUS` (world units, default 1.4) sizes it. VIEW, never state: it writes shader
## uniforms and nothing else.


## R3D-7 — the cutaway. The occlusion SET is the 2D board's own (`OcclusionSet`, O1: view, never state); this
## only draws it: a column texture the face shader ghosts by, and the wireframe's edges as white lines.
const OCC_BLOCK: int = 4
var _solid_top := PackedInt32Array()
var _solid_top_bw: int = 0
var _occ_image: Image = null
var _roof_image: Image = null
var _roof_texture: ImageTexture = null
var _occ_texture: ImageTexture = null
var _occ_lines: MeshInstance3D = null
var _occ_fill: MeshInstance3D = null
var _line_material: StandardMaterial3D = null


## Instrument (R3D-7 Moto): usec of the last `on_occlusion()` by phase — column texture + uniforms, outline edges,
## side fills, caps + rims, merge, segment ray march, mesh build.
## Digest of the last outline + cap geometry (identity gate for changes to how it is built).
var last_occ_digest: int = 0
## Same geometry, order-independent: every outline segment and every cap vertex (with its colour) sorted, then hashed. What
## a change that reorders the emission (a different set representation) is judged by. Both digests are only computed
## when `occ_digest_on` is set (the `occ_bench` scenario step): they cost a `hex_encode` of the arrays otherwise.
var last_occ_canon: int = 0
var occ_digest_on: bool = false
var _digest_points := PackedVector3Array()
var _digest_cap := PackedVector3Array()
var _digest_cap_colors := PackedColorArray()


## Computes `last_occ_digest` and `last_occ_canon` from the geometry of the last rebuild (bench only; see `occ_digest_on`).
func finish_occ_digests() -> void:
	var points: PackedVector3Array = _digest_points
	var cap: PackedVector3Array = _digest_cap
	last_occ_digest = hash([points.to_byte_array().hex_encode(), cap.to_byte_array().hex_encode()])
	var pieces: PackedStringArray = PackedStringArray()
	for k: int in range(0, points.size() - 1, 2):
		var a: String = str(points[k])
		var b: String = str(points[k + 1])
		pieces.append(a + "|" + b if a < b else b + "|" + a)
	pieces.sort()
	var verts: PackedStringArray = PackedStringArray()
	for k: int in range(cap.size()):
		verts.append("%s %s" % [str(cap[k]), str(_digest_cap_colors[k])])
	verts.sort()
	last_occ_canon = hash([hash(pieces), hash(verts)])
var last_occ_usec: PackedInt64Array = PackedInt64Array([0, 0, 0, 0, 0, 0, 0])


## The set the board shows now, and a number that changes with it: an actor asks `cut_shows` again when it does.
var _occ_set: OcclusionSet = null
var cut_serial: int = 0


func on_occlusion(occ_set) -> void:
	if occ_set == null or _geometry_root == null:
		return
	_occ_set = occ_set
	cut_serial += 1
	var oc0: int = Time.get_ticks_usec()
	var size: Vector2i = VoxelBoard.plane_size()
	if _occ_image == null or _occ_image.get_width() != size.x or _occ_image.get_height() != size.y:
		_occ_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		_occ_texture = ImageTexture.create_from_image(_occ_image)
	## Two textures (R3D-7): one texel per COLUMN for what needs column resolution (walls, junctions, a roof's border and
	## their merges), one texel per GU for a revealed roof's core. Built as bytes and handed over once.
	var columns: Dictionary = occ_set.get_column_entries()
	var bytes := PackedByteArray()
	bytes.resize(size.x * size.y * 4)
	var never_cut: int = _never_cut_below()
	for column: Vector2i in columns:
		var entry: Dictionary = columns[column]
		if int(entry["min_level"]) < never_cut and not _warned_cut_below:
			_warned_cut_below = true
			push_warning("[Board3DLive] the cutaway ghosts level %d at column %s, below the solid-face line %d: those faces are on the SOLID twin and will not ghost (a wall standing below the ground plane?)" % [int(entry["min_level"]), column, never_cut])
		var px: Vector2i = column + VoxelBoard.plane_origin()
		if px.x < 0 or px.y < 0 or px.x >= size.x or px.y >= size.y:
			continue
		var at: int = (px.y * size.x + px.x) * 4
		bytes[at] = clampi(int(entry["min_level"]), 0, 255)
		bytes[at + 1] = clampi(int(entry["max_level"]), 0, 255)
		bytes[at + 2] = clampi(int(entry["ring"]) + 1, 1, 255)
		bytes[at + 3] = 255
	_occ_image.set_data(size.x, size.y, false, Image.FORMAT_RGBA8, bytes)
	_occ_texture.update(_occ_image)
	var gu_size: Vector2i = size / 8
	if _roof_image == null or _roof_image.get_width() != gu_size.x or _roof_image.get_height() != gu_size.y:
		_roof_image = Image.create(gu_size.x, gu_size.y, false, Image.FORMAT_RGBA8)
		_roof_texture = ImageTexture.create_from_image(_roof_image)
	var roof_gus: Dictionary = occ_set.get_roof_gus()
	var roof_bytes := PackedByteArray()
	roof_bytes.resize(gu_size.x * gu_size.y * 4)
	var gu_origin: Vector2i = VoxelBoard.plane_origin() / 8
	for gu: Vector2i in roof_gus:
		var roof_entry: Dictionary = roof_gus[gu]
		var gp: Vector2i = gu + gu_origin
		if gp.x < 0 or gp.y < 0 or gp.x >= gu_size.x or gp.y >= gu_size.y:
			continue
		var gat: int = (gp.y * gu_size.x + gp.x) * 4
		roof_bytes[gat] = clampi(int(roof_entry["min_level"]), 0, 255)
		roof_bytes[gat + 1] = clampi(int(roof_entry["max_level"]), 0, 255)
		roof_bytes[gat + 2] = clampi(int(roof_entry["ring"]) + 1, 1, 255)
		roof_bytes[gat + 3] = 255
	_roof_image.set_data(gu_size.x, gu_size.y, false, Image.FORMAT_RGBA8, roof_bytes)
	_roof_texture.update(_roof_image)
	for i: int in range(_shader_materials.size()):
		if _material_glass[i]:
			continue
		var material: ShaderMaterial = _shader_materials[i] as ShaderMaterial
		material.set_shader_parameter("occ_tex", _occ_texture)
		material.set_shader_parameter("roof_tex", _roof_texture)
		material.set_shader_parameter("occ_on", 1 if not occ_set.is_empty() else 0)
		material.set_shader_parameter("roof_on", 1 if not roof_gus.is_empty() else 0)
	_update_cut_chunks(columns, roof_gus)
	_roof_gus_open = roof_gus
	_cut_columns_open = columns
	for sheet in _soft_sheets:
		if is_instance_valid(sheet) and (sheet as SoftSheet3D).is_resting():
			sheet_reveal_state(sheet as SoftSheet3D)   ## a cloth at rest hides with its roof
	last_occ_usec[0] = Time.get_ticks_usec() - oc0
	_rebuild_occlusion_lines(occ_set)


## The occlusion volume's geometry, in one mesh with two surfaces: the wireframe as lines, and a cap on the
## base. Lines: the set's own lattice lines (already merged across walls and hidden-face culled) plus the rim
## the 2D wireframe never drew, along the bottom of the ghosted volume; a line that is not near-facing is
## dashed (the far edges and the junctions). The cap: the top of the 2-voxel base, whose faces the mesher
## hides under the ghosted voxels above, so without it the base reads hollow.
const OCC_DASH_VOXELS: float = 1.0
const OCC_FACE_DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var _cap_material: StandardMaterial3D = null


func _occ_add_edge(edges: Dictionary, p: Vector3i, q: Vector3i, solid: bool) -> void:
	if p == q:
		return
	var lo: Vector3i = p
	var hi: Vector3i = q
	if q.x < p.x or (q.x == p.x and (q.y < p.y or (q.y == p.y and q.z < p.z))):
		lo = q
		hi = p
	var key: Array = [lo, hi]
	if edges.has(key):
		edges[key] = bool(edges[key]) or solid
	else:
		edges[key] = solid


## Joins collinear unit edges that touch end to start (same axis, same nearness) into runs: [start, end, solid].
## Same result and order as the original (groups in first-seen order, runs ascending along the axis). The group key
## is one integer (axis, nearness and the two fixed coordinates) and the sort is a packed-integer sort, because the
## Array keys and the `sort_custom` lambda were what cost time on the Moto.
func _occ_merge_edges(edges: Dictionary) -> Array:
	const OFFSET: int = 1024
	const SPAN: int = 4096
	var groups: Dictionary = {}  ## int group key -> [axis, solid, Array of [lo, hi]]
	for key: Array in edges:
		var lo: Vector3i = key[0]
		var hi: Vector3i = key[1]
		var d: Vector3i = hi - lo
		var axis: int = 0 if d.x != 0 else (1 if d.y != 0 else 2)
		var solid: bool = bool(edges[key])
		var fixed: Vector3i = lo
		fixed[axis] = 0
		var gk: int = ((((fixed.x + OFFSET) * SPAN + (fixed.y + OFFSET)) * SPAN + (fixed.z + OFFSET)) * 3 + axis) * 2 \
			+ (1 if solid else 0)
		if not groups.has(gk):
			groups[gk] = [axis, solid, []]
		((groups[gk] as Array)[2] as Array).append([lo, hi])
	var out: Array = []
	for gk: int in groups:
		var group: Array = groups[gk]
		var axis: int = group[0]
		var list: Array = group[2]
		var order := PackedInt64Array()
		order.resize(list.size())
		for k: int in range(list.size()):
			order[k] = (int((list[k][0] as Vector3i)[axis]) + OFFSET) * 1048576 + k
		order.sort()
		var first: Array = list[int(order[0]) & 1048575]
		var start: Vector3i = first[0]
		var end: Vector3i = first[1]
		for k: int in range(1, order.size()):
			var seg: Array = list[int(order[k]) & 1048575]
			if seg[0] == end:
				end = seg[1]
			else:
				out.append([start, end, group[1]])
				start = seg[0]
				end = seg[1]
		out.append([start, end, group[1]])
	return out


## What stands between a point and the camera (`_occ_ray`): nothing, only the ghosted volume, or a real wall.
enum Seen {OPEN, THROUGH_CUT, HIDDEN}


## HIDDEN when a real, solid, non-ghosted voxel stands between `world` and the camera. The ray is marched through
## the store half a voxel at a time; ghosted voxels (the volume itself) and glass do not stop it.
func _occ_ray(world: Vector3, toward: Vector3, occ_set) -> Seen:
	if _store == null:
		return Seen.OPEN
	var seen: Seen = Seen.OPEN
	var p := Vector3(world.x * 8.0, world.y * 8.0 + float(_ground_level), world.z * 8.0) + toward * 0.75
	## R3D-7 (Moto): this loop ran ~9 000 steps per rebuild, each through three calls into the store. The reads are
	## inlined below with the same arithmetic (`p` stays a Vector3: float32 rounding decides the floors), and a ray
	## that has been inside the store's box and left it is done, because a straight line cannot re-enter a box.
	var store: VoxelStore = _store
	var occ: PackedByteArray = store.occ
	var owner: PackedInt32Array = store.owner
	var mat: PackedByteArray = store.mat
	var x0: int = store.x0
	var y0: int = store.y0
	var l0: int = store.l0
	var w: int = store.w
	var h: int = store.h
	var x1: int = x0 + w
	var y1: int = y0 + h
	var l1: int = l0 + store.nl
	var top: int = _level_max + 1
	var step: Vector3 = toward * 0.5
	var entered: bool = false
	## Empty-space skip: above the highest solid cell of the OCC_BLOCK-wide block of columns it is in, the ray cannot hit
	## anything until it leaves the block, so it only adds `step` (the same float32 sequence) that many times. Needs the
	## ray to rise, or "above the block" would stop being true.
	var rising: bool = step.y > 0.0
	var sx: float = absf(step.x)
	var sz: float = absf(step.z)
	var bw: int = _solid_top_bw
	var i: int = 0
	while i < 160:
		i += 1
		p += step
		var level: int = floori(p.y)
		if level > top:
			return seen
		var cx: int = floori(p.x)
		var cy: int = floori(p.z)
		if cx < x0 or cy < y0 or level < l0 or cx >= x1 or cy >= y1 or level >= l1:
			if entered:
				return seen
			continue
		entered = true
		if rising:
			var bx: int = (cx - x0) / OCC_BLOCK
			var by: int = (cy - y0) / OCC_BLOCK
			if level > _solid_top[by * bw + bx]:
				var n: int = 160 - i
				if sx > 0.0001:
					var edge_x: float = float(x0 + (bx + 1) * OCC_BLOCK) - p.x if step.x > 0.0 else p.x - float(x0 + bx * OCC_BLOCK)
					n = mini(n, int(edge_x / sx) - 1)
				if sz > 0.0001:
					var edge_z: float = float(y0 + (by + 1) * OCC_BLOCK) - p.z if step.z > 0.0 else p.z - float(y0 + by * OCC_BLOCK)
					n = mini(n, int(edge_z / sz) - 1)
				for _k: int in range(n):
					p += step
				i += maxi(n, 0)
				continue
		var idx: int = ((level - l0) * h + (cy - y0)) * w + (cx - x0)
		if occ[idx] == 0 or _material_glass[_store_material[mat[owner[idx]]]]:
			continue
		var column := Vector2i(cx, cy)
		var entry: Variant = occ_set.entry_at(column)
		if entry != null and level >= int((entry as Dictionary)["min_level"]) and level <= int((entry as Dictionary)["max_level"]):
			seen = Seen.THROUGH_CUT
			continue  ## part of the ghosted volume: the ray passes through it
		return Seen.HIDDEN
	return seen


## Whether an actor with these `points` (world) is shown by the cut-away: more of them are seen through the ghosted volume than are behind a wall
## that still stands. The cut or the silhouette, never both (Director, 2026-12-30).
func cut_shows(points: PackedVector3Array) -> bool:
	if _occ_set == null or _occ_set.is_empty() or _camera == null:
		return false
	var toward: Vector3 = _camera.global_transform.basis.z.normalized()
	var balance: int = 0
	for point: Vector3 in points:
		match _occ_ray(point, toward, _occ_set):
			Seen.THROUGH_CUT:
				balance += 1
			Seen.HIDDEN:
				balance -= 1
	return balance > 0


## One edge of the outline, cut into pieces; a piece is dropped when a real wall hides it, and a far edge (not
## `solid`) keeps only its dashes. Each piece is tested on its own, so an edge half behind a wall is half drawn.
func _occ_segment(points: PackedVector3Array, a: Vector3, b: Vector3, solid: bool, occ_set,
		toward: Vector3) -> void:
	var length: float = a.distance_to(b)
	if length <= 0.0:
		return
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var piece: float = (2.0 if solid else OCC_DASH_VOXELS) * unit
	var step: float = piece if solid else piece * 2.0
	var t: float = 0.0
	while t < length:
		var t1: float = minf(t + piece, length)
		var p0: Vector3 = a.lerp(b, t / length)
		var p1: Vector3 = a.lerp(b, t1 / length)
		if _occ_ray((p0 + p1) * 0.5, toward, occ_set) != Seen.HIDDEN:
			points.append(p0)
			points.append(p1)
		t += step


const OCC_CAP_TOP: Color = Color(0.36, 0.33, 0.56)


## One filled side of the volume: the face of `column` toward `dir`, from level `lo` to `hi` inclusive, shaded
## by which way it faces (the same contrast the ghost diamonds use).
func _occ_side_quad(tris: PackedVector3Array, colors: PackedColorArray, column: Vector2i, dir: Vector2i,
		lo: int, hi: int, unit: float, ground: float) -> void:
	var y0: float = (float(lo) - ground) * unit
	var y1: float = (float(hi + 1) - ground) * unit
	var p0: Vector3
	var p1: Vector3
	var p2: Vector3
	var p3: Vector3
	if dir.x != 0:
		var x: float = float(column.x + (1 if dir.x == 1 else 0)) * unit
		var z0: float = float(column.y) * unit
		var z1: float = float(column.y + 1) * unit
		p0 = Vector3(x, y0, z0)
		p1 = Vector3(x, y0, z1)
		p2 = Vector3(x, y1, z1)
		p3 = Vector3(x, y1, z0)
	else:
		var z: float = float(column.y + (1 if dir.y == 1 else 0)) * unit
		var x0: float = float(column.x) * unit
		var x1: float = float(column.x + 1) * unit
		p0 = Vector3(x0, y0, z)
		p1 = Vector3(x1, y0, z)
		p2 = Vector3(x1, y1, z)
		p3 = Vector3(x0, y1, z)
	var tone: float = 0.85 if dir.x == 1 else (0.70 if dir.y == 1 else 0.55)
	var colour := Color(OCC_CAP_TOP.r * tone, OCC_CAP_TOP.g * tone, OCC_CAP_TOP.b * tone)
	tris.append_array([p0, p1, p2, p0, p2, p3])
	for k: int in range(6):
		colors.append(colour)


func _rebuild_occlusion_lines(occ_set) -> void:
	for node: MeshInstance3D in [_occ_lines, _occ_fill]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	_occ_lines = null
	_occ_fill = null
	var oc1: int = Time.get_ticks_usec()
	var by_level: Dictionary = occ_set.get_wireframe_lines_by_level()
	var columns: Dictionary = occ_set.get_column_entries()
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var ground: float = float(_ground_level)
	var toward: Vector3 = _camera.global_transform.basis.z.normalized() if _camera != null else Vector3.UP
	var points := PackedVector3Array()
	## Every unit edge of the outline, on the integer voxel lattice as (x, level, grid y). A corner is emitted once
	## per face that shares it, so equal edges merge (near-facing if any of them is); collinear neighbours are joined
	## into runs afterwards, because a dash is longer than one voxel and would otherwise never break a line.
	var edges: Dictionary = {}
	for level: int in by_level:
		for line: Dictionary in (by_level[level] as Dictionary)["lines"]:
			var a: Vector2i = line["a"]
			var b: Vector2i = line["b"]
			_occ_add_edge(edges, Vector3i(a.x, int(line["level_a"]), a.y), Vector3i(b.x, int(line["level_b"]), b.y),
				bool(line["solid"]))
	var oc2: int = Time.get_ticks_usec()
	var cap := PackedVector3Array()
	var cap_colors := PackedColorArray()
	## Which faces of the ghosted volume are painted: a side face is filled wherever the cell across it holds a
	## SOLID, non-glass voxel (a wall that carries on behind it, a frame), per level, and left transparent
	## where it holds glass or nothing. The mesher hid that neighbour's own face under the ghosted voxel.
	## The store is read inline (one index per level from the across column's base), as in `_occ_ray`.
	var store: VoxelStore = _store
	var s_occ: PackedByteArray = store.occ
	var s_owner: PackedInt32Array = store.owner
	var s_mat: PackedByteArray = store.mat
	var s_x0: int = store.x0
	var s_y0: int = store.y0
	var s_l0: int = store.l0
	var s_w: int = store.w
	var s_h: int = store.h
	var s_l1: int = s_l0 + store.nl
	var layer: int = s_w * s_h
	## The set's own exposure, computed once per set (see `OcclusionSet.get_exposure`): bit i is OCC_FACE_DIRS[i].
	var exposure: Dictionary = occ_set.get_exposure()
	assert(OCC_FACE_DIRS == occ_set.FACE_DIRS)
	for column: Vector2i in exposure:
		var mask: int = exposure[column]
		var entry: Dictionary = occ_set.entry_at(column)
		var lo_level: int = entry["min_level"]
		var hi_level: int = entry["max_level"]
		for dir_index: int in range(4):
			if not (mask & (1 << dir_index)):
				continue
			var dir: Vector2i = OCC_FACE_DIRS[dir_index]
			var ax: int = column.x + dir.x
			var ay: int = column.y + dir.y
			if ax < s_x0 or ay < s_y0 or ax >= s_x0 + s_w or ay >= s_y0 + s_h:
				continue  ## the column across lies outside the store: nothing solid there, at any level
			var base: int = (ay - s_y0) * s_w + (ax - s_x0)
			var run_start: int = -1
			for level: int in range(lo_level, hi_level + 2):
				var solid: bool = false
				if level <= hi_level and level >= s_l0 and level < s_l1:
					var idx: int = (level - s_l0) * layer + base
					solid = s_occ[idx] != 0 and not _material_glass[_store_material[s_mat[s_owner[idx]]]]
				if solid and run_start < 0:
					run_start = level
				elif not solid and run_start >= 0:
					_occ_side_quad(cap, cap_colors, column, dir, run_start, level - 1, unit, ground)
					run_start = -1
	var oc3: int = Time.get_ticks_usec()
	for column: Vector2i in columns:
		var entry: Dictionary = columns[column]
		## Only a WALL has a base to cap: its ghosting starts 2 levels above the storey's base. A roof slab
		## starts at a storey boundary itself and has nothing solid under it.
		if posmod(int(entry["min_level"]) - _ground_level, 8) != 2:
			continue
		var y: float = (float(int(entry["min_level"])) - ground) * unit
		var x0: float = float(column.x) * unit
		var x1: float = float(column.x + 1) * unit
		var z0: float = float(column.y) * unit
		var z1: float = float(column.y + 1) * unit
		cap.append_array([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1),
			Vector3(x0, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)])
		for k: int in range(6):
			cap_colors.append(OCC_CAP_TOP)
		## The bottom rim of the volume, on the base's top, along each exposed side.
		var rim_mask: int = exposure.get(column, 0)
		for dir_index: int in range(4):
			if not (rim_mask & (1 << dir_index)):
				continue
			var dir: Vector2i = OCC_FACE_DIRS[dir_index]
			var p1: Vector2i
			var p2: Vector2i
			if dir.x == 1:
				p1 = Vector2i(column.x + 1, column.y)
				p2 = Vector2i(column.x + 1, column.y + 1)
			elif dir.x == -1:
				p1 = Vector2i(column.x, column.y)
				p2 = Vector2i(column.x, column.y + 1)
			elif dir.y == 1:
				p1 = Vector2i(column.x, column.y + 1)
				p2 = Vector2i(column.x + 1, column.y + 1)
			else:
				p1 = Vector2i(column.x, column.y)
				p2 = Vector2i(column.x + 1, column.y)
			var base_level: int = int(entry["min_level"])
			_occ_add_edge(edges, Vector3i(p1.x, base_level, p1.y), Vector3i(p2.x, base_level, p2.y),
				dir.x == 1 or dir.y == 1)
	var oc4: int = Time.get_ticks_usec()
	var merged: Array = _occ_merge_edges(edges)
	var oc5: int = Time.get_ticks_usec()
	for run: Array in merged:
		_occ_segment(points,
			Vector3(float(run[0].x), float(run[0].y) - ground, float(run[0].z)) * unit,
			Vector3(float(run[1].x), float(run[1].y) - ground, float(run[1].z)) * unit,
			bool(run[2]), occ_set, toward)
	var oc6: int = Time.get_ticks_usec()
	last_occ_usec[1] = oc2 - oc1
	last_occ_usec[2] = oc3 - oc2
	last_occ_usec[3] = oc4 - oc3
	last_occ_usec[4] = oc5 - oc4
	last_occ_usec[5] = oc6 - oc5
	last_occ_usec[6] = 0
	if occ_digest_on:
		## Only the arrays are kept; the digests are computed by `finish_occ_digests()`, after the step is timed.
		_digest_points = points
		_digest_cap = cap
		_digest_cap_colors = cap_colors
	if points.is_empty() and cap.is_empty():
		return
	if _line_material == null:
		_line_material = StandardMaterial3D.new()
		_line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_line_material.albedo_color = Color(1, 1, 1)
		## The lines are their own node, drawn over everything and independent of the fill: which pieces to draw
		## (front = full, back of the volume = dashed, hidden behind a real wall = none) is decided when the
		## outline is built (`_occ_segment`), not by the depth buffer.
		_line_material.no_depth_test = true
		_line_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_line_material.render_priority = 127
		_line_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cap_material = StandardMaterial3D.new()
		_cap_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_cap_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cap_material.vertex_color_use_as_albedo = true
		## Opaque pass, after the world (a higher `render_priority` draws later), writing depth so the ground overlays
		## (the hovered cell's outline) do not show through it.
		_cap_material.render_priority = 10
	if not cap.is_empty():
		var cap_arrays: Array = []
		cap_arrays.resize(Mesh.ARRAY_MAX)
		cap_arrays[Mesh.ARRAY_VERTEX] = cap
		cap_arrays[Mesh.ARRAY_COLOR] = cap_colors
		var fill_mesh := ArrayMesh.new()
		fill_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cap_arrays)
		fill_mesh.surface_set_material(0, _cap_material)
		_occ_fill = MeshInstance3D.new()
		_occ_fill.name = "OcclusionFill"
		_occ_fill.mesh = fill_mesh
		_occ_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_geometry_root.add_child(_occ_fill)
	if not points.is_empty():
		var line_arrays: Array = []
		line_arrays.resize(Mesh.ARRAY_MAX)
		line_arrays[Mesh.ARRAY_VERTEX] = points
		var line_mesh := ArrayMesh.new()
		line_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, line_arrays)
		line_mesh.surface_set_material(0, _line_material)
		_occ_lines = MeshInstance3D.new()
		_occ_lines.name = "OcclusionLines"
		_occ_lines.mesh = line_mesh
		_occ_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_geometry_root.add_child(_occ_lines)
	last_occ_usec[6] = Time.get_ticks_usec() - oc6


# ── data ──────────────────────────────────────────────────────────────────────

func _collect() -> Dictionary:
	var slices: int = 0
	var columns: int = 0
	var slabs: int = 0
	for slice: Slice in _room._edge_registry.all_slices():
		var base: int = GeometryCoords.storey_level_base(slice.start_storey)
		for voxel: Voxel in slice.voxels:
			if voxel.visible:
				_put(voxel.grid_pos, voxel.level, slice.material_at(voxel.level - base))
				slices += 1
	for column in _room._junction_columns:
		var column_material: String = column.override_material \
			if column.override_material != "" else column.material
		for voxel: Voxel in column.voxels:
			if voxel.visible:
				_put(voxel.grid_pos, voxel.level, column_material)
				columns += 1
	for slab: Slab in _room._slab_registry.all_slabs():
		for voxel: Voxel in slab.voxels:
			if voxel.visible:
				_put(voxel.grid_pos, voxel.level, slab.material)
				slabs += 1
	return {"slices": slices, "columns": columns, "slabs": slabs}


## Every damage decal on disk as one Texture2DArray (`ART_SPECIFICATIONS` §7: 256x256 RGBA, three
## variants per family per material). A family with NO file (metal has no `crack`) is legitimate and draws nothing.
##
## ⚠️ B6, LOUD (R3D-14, measured 2026-09-24): a PARTIAL family is not legitimate, and used to be silent. The 2D board's
## "missing decal asset" error lives on the baked path, which is off by default, so one of three variants gone, or a file
## that is not 256x256, or one that will not load, dropped the marks of every voxel whose hash landed on it with no message
## on either board. `check_decal.py` and `voxel_decal_selftest` catch it in the pipeline; this is the one that catches it
## on the board that ships.
var _bullet_layer_count: int = 0


## PB-6 (2026-10-09): the catalogue is the same for every map (it reads the shipped decal art only), so it is built ONCE per run and
## shared by every board after it: 42 PNG loads + 42 CPU mipmap chains were 100-540 ms of each map load on the desktop, paid again on
## every segment load.
static var _decal_cache: Dictionary = {}


func _build_decal_catalog() -> void:
	if not _decal_cache.is_empty():
		_decal_array = _decal_cache["array"]
		_decal_layer = (_decal_cache["layers"] as Dictionary).duplicate()
		_bullet_layer_count = int(_decal_cache["bullet"])
		return
	var images: Array[Image] = []
	_bullet_layer_count = 0
	for family: String in ["bullet", "dent", "crack"]:
		if family != "bullet" and _bullet_layer_count == 0:
			_bullet_layer_count = images.size()   ## the bullet family is the first block of layers (the shader tells them apart by index)
		for material_id: String in VoxelBoard.IMPACT_DECAL_MATERIALS + [VoxelBoard.IMPACT_FLOOR_MATERIAL]:
			var loaded: int = 0
			for variant: int in range(VoxelBoard.IMPACT_DECAL_VARIANTS):
				var path: String = "res://ASSETS/materials/%s/decals/decal_%s_%s_%d.png" % [
					material_id, family, material_id, variant]
				if not ResourceLoader.exists(path):
					continue
				var texture: Texture2D = load(path) as Texture2D
				if texture == null:
					push_error("[Board3DLive] decal %s did not load as a texture: its marks are dropped" % path)
					continue
				var image: Image = texture.get_image()
				if image == null or image.get_size() != Vector2i(256, 256):
					push_error("[Board3DLive] decal %s is %s, not 256x256 (ART_SPECIFICATIONS §7): its marks are dropped"
						% [path, "unreadable" if image == null else str(image.get_size())])
					continue
				image.convert(Image.FORMAT_RGBA8)
				image.generate_mipmaps()
				_decal_layer["%s|%s|%d" % [family, material_id, variant]] = images.size()
				images.append(image)
				loaded += 1
			if loaded > 0 and loaded < VoxelBoard.IMPACT_DECAL_VARIANTS:
				push_error("[Board3DLive] decal family %s|%s has %d of %d variants on disk: every voxel whose hash lands on a missing one draws no mark"
					% [family, material_id, loaded, VoxelBoard.IMPACT_DECAL_VARIANTS])
	if images.is_empty() or images.size() > 255:
		_decal_layer.clear()
		return
	_decal_array = Texture2DArray.new()
	var err: int = _decal_array.create_from_images(images)
	if err != OK:
		push_error("[Board3DLive] decal Texture2DArray failed (%s) — no damage decals" % error_string(err))
		_decal_layer.clear()
		_decal_array = null
		return
	_decal_cache = {"array": _decal_array, "layers": _decal_layer.duplicate(), "bullet": _bullet_layer_count}


## Per material index: its glass EDGE twin's index, or -1 (not a pane material, or a twin itself).
var _glass_edge_twin := PackedInt32Array()
## Per material index: true for a glass EDGE twin (its surfaces go to the chunk's edge instance).
var _is_glass_edge: Array[bool] = []
var _chunk_edge_nodes: Dictionary = {}  ## chunk -> MeshInstance3D holding that chunk's pane edge faces
const GLASS_EDGE_SUFFIX: String = "#glass_edge"
const GLASS_EDGE_SORT_OFFSET: float = 0.2  ## world units: below the spacing of real chunk depths, above the whole tie-break range
const CHUNK_SORT_STEP: float = 1.0e-4


func _chunk_rank(chunk: Vector2i) -> int:
	return (chunk.y - _chunk_y0) * _chunk_cols + (chunk.x - _chunk_x0)
## The edge twin's shader: the pane's own code with BOTH sides drawn, so the far edge of a pane (its back-facing end) shows
## through the pane like the near one (Director, 2026-10-09). Built once from the pane's source text.
static var _glass_edge_shader: Shader = null


static func _edge_shader(pane: Shader) -> Shader:
	if _glass_edge_shader == null:
		_glass_edge_shader = Shader.new()
		_glass_edge_shader.code = pane.code.replace("cull_back", "cull_disabled")
	return _glass_edge_shader


## This board's index for a material, registering it (and its shader material) on first use.
func _material(material_id: String) -> int:
	if not _material_index.has(material_id):
		var first: int = _shader_materials.size()
		_material_index[material_id] = _material_ids.size()
		_material_ids.append(material_id)
		_material_glass.append(GlassMaterials.is_glass(material_id))
		_shader_materials.append(_make_material(material_id))
		_solid_twin.append(-1)
		_fresh_twin.append(-1)
		var index: int = _shader_materials.size() - 1
		_glass_edge_twin.append(-1)
		_is_glass_edge.append(false)
		if _material_glass[index] and _shader_materials[index].shader.resource_path.get_file().begins_with("glass_pane3d"):
			## 2026-10-09: the pane's EDGE faces (its thickness, its top) draw with this twin, darker and denser (`glass_edge`).
			var edge := _shader_materials[index].duplicate() as ShaderMaterial
			edge.shader = _edge_shader(_shader_materials[index].shader)
			edge.set_shader_parameter("glass_edge", 1.0)
			## The ink a broken rim wall draws: the blast fracture sheet, sampled in world space (one tile per GU, as the decal's field).
			var ink := load(GLASS_RIM_INK_PATH) as Texture2D
			if ink == null:
				push_error("[Board3DLive] %s failed to load: hole rims draw without the crack's ink" % GLASS_RIM_INK_PATH)
			else:
				edge.set_shader_parameter("glass_rim_ink_tex", ink)
			_material_ids.append(material_id + GLASS_EDGE_SUFFIX)
			_material_glass.append(true)
			_shader_materials.append(edge)
			_solid_twin.append(-1)
			_fresh_twin.append(-1)
			_glass_edge_twin.append(-1)
			_is_glass_edge.append(true)
			_glass_edge_twin[index] = _shader_materials.size() - 1
		if not _material_glass[index] and material_id != DECAL_MATERIAL_ID:
			var twin := _shader_materials[index].duplicate() as ShaderMaterial
			twin.shader = BoardLook.shared_shader(SOLID_SHADER)
			_material_ids.append(material_id + SOLID_SUFFIX)
			_material_glass.append(false)
			_shader_materials.append(twin)
			_solid_twin.append(-1)
			_fresh_twin.append(-1)
			_glass_edge_twin.append(-1)
			_is_glass_edge.append(false)
			_solid_twin[index] = _shader_materials.size() - 1
			## ROOF R-D9: the fresh twin (cuttable) and ITS solid twin, both with the fresh uniforms.
			var fresh := _shader_materials[index].duplicate() as ShaderMaterial
			var fresh_solid := twin.duplicate() as ShaderMaterial
			for fm: ShaderMaterial in [fresh, fresh_solid]:
				fm.set_shader_parameter("fresh_clean", float(FRESH_CLEAN_OF.get(material_id, FRESH_CLEAN)))
				var keeps: bool = FRESH_KEEPS_FACADE.has(material_id)
				fm.set_shader_parameter("fresh_lift", float(FRESH_LIFT_OF.get(material_id, FRESH_LIFT_TEXTURED)) if keeps else FRESH_LIFT)
				fm.set_shader_parameter("fresh_probe", 1.0)
				if not keeps:
					fm.set_shader_parameter("has_facade", 0.0)   ## the inside of a hole is the material's flat colour (Director 2026-10-12: the pattern does not continue inward)
			for k: int in range(2):
				_material_ids.append(material_id + FRESH_SUFFIX + (SOLID_SUFFIX if k == 1 else ""))
				_material_glass.append(false)
				_shader_materials.append(fresh if k == 0 else fresh_solid)
				_solid_twin.append(-1)
				_fresh_twin.append(-1)
				_glass_edge_twin.append(-1)
				_is_glass_edge.append(false)
			_fresh_twin[index] = _shader_materials.size() - 2
			_solid_twin[_shader_materials.size() - 2] = _shader_materials.size() - 1
		_add_dome_twins(first)
	return int(_material_index[material_id])


func _put(grid: Vector2i, level: int, material_id: String) -> void:
	_material(material_id)
	var key := Vector3i(grid.x, level, grid.y)
	if not _occ.has(key):
		var chunk: Vector2i = _chunk_of(key)
		if not _by_chunk.has(chunk):
			_by_chunk[chunk] = {}
		(_by_chunk[chunk] as Dictionary)[key] = true
		if _level_max < _level_min:
			_level_min = level
			_level_max = level
		else:
			_level_min = mini(_level_min, level)
			_level_max = maxi(_level_max, level)
	_occ[key] = _material_index[material_id]


## The look terms, from `BoardLook` (R3D-9).
func _read_look() -> void:
	## R3D-9: `BoardLook` owns these; the 2D renderer's ground-layer ShaderMaterial is no longer asked.
	_light_ladder = BoardLook.light_ladder()
	_soot_mult = BoardLook.SOOT_FACE_MULT.duplicate()
	_tone = BoardLook.FACE_TONE.duplicate()


## One Texture2DArray layer per occupied level, filled from the 2D renderer's cell
## plane for that level (or a clean, unwritten plane when the renderer has none), and
## every opaque material pointed at it.
func _build_plane() -> void:
	var renderer: VoxelBoard = _room._voxel_board
	var images: Array[Image] = []
	for level in range(_level_min, _level_max + 1):
		images.append(_plane_image(level))
	_plane = Texture2DArray.new()
	var err: int = _plane.create_from_images(images)
	if err != OK:
		push_error("[Board3DLive] Texture2DArray.create_from_images failed (%s) — faces will read full light, no soot" % error_string(err))
	var ladder := PackedFloat32Array(_light_ladder)
	var dims := PackedFloat32Array(VoxelBoard.FLOOR_DEPTH_DIM)
	var rel_offset: int = renderer.relative_level(_ground_level) - _ground_level
	for i: int in range(_shader_materials.size()):
		if _material_glass[i]:
			continue
		var m: ShaderMaterial = _shader_materials[i]
		m.set_shader_parameter("cell_plane", _plane)
		m.set_shader_parameter("level_base", _level_min)
		m.set_shader_parameter("level_count", _level_max - _level_min + 1)
		m.set_shader_parameter("mesh_ground_level", _ground_level)
		m.set_shader_parameter("rel_offset", rel_offset)
		m.set_shader_parameter("plane_origin", VoxelBoard.plane_origin())
		m.set_shader_parameter("plane_size", VoxelBoard.plane_size())
		m.set_shader_parameter("bucket_lum", ladder)
		m.set_shader_parameter("soot_mult", Vector4(_soot_mult[0], _soot_mult[1], _soot_mult[2], _soot_mult[3]))
		m.set_shader_parameter("soot_char_range", Vector2(BoardLook.SOOT_CHAR_MIN, BoardLook.SOOT_CHAR_MAX))
		m.set_shader_parameter("face_tone", Vector3(_tone[0], _tone[1], _tone[2]))
		m.set_shader_parameter("depth_dim", dims)
		m.set_shader_parameter("soot_smooth", 1.0 if SOOT_SMOOTH else 0.0)
	for pm: ShaderMaterial in _prop_materials:
		pm.set_shader_parameter("cell_plane", _plane)
		pm.set_shader_parameter("level_base", _level_min)
		pm.set_shader_parameter("level_count", _level_max - _level_min + 1)
		pm.set_shader_parameter("mesh_ground_level", _ground_level)
		pm.set_shader_parameter("plane_origin", VoxelBoard.plane_origin())
		pm.set_shader_parameter("plane_size", VoxelBoard.plane_size())
		pm.set_shader_parameter("bucket_lum", ladder)
		pm.set_shader_parameter("soot_mult", Vector4(_soot_mult[0], _soot_mult[1], _soot_mult[2], _soot_mult[3]))
		pm.set_shader_parameter("soot_char_range", Vector2(BoardLook.SOOT_CHAR_MIN, BoardLook.SOOT_CHAR_MAX))
	for om: ShaderMaterial in _overlay_materials:
		_apply_overlay_uniforms(om)


## R3D-PROPS: a prop mesh's `ShaderMaterial` (`prop_mesh3d.gdshader`) asks to be kept lit by every
## future light/soot rebuild, the same way the board's own opaque materials are. Applies the current
## plane immediately so a prop spawned between rebuilds is not dark for one frame.
func register_prop_light_material(mat: ShaderMaterial) -> void:
	if _prop_materials.has(mat):
		return
	_prop_materials.append(mat)
	if _plane != null:
		mat.set_shader_parameter("cell_plane", _plane)
		mat.set_shader_parameter("level_base", _level_min)
		mat.set_shader_parameter("level_count", _level_max - _level_min + 1)
		mat.set_shader_parameter("mesh_ground_level", _ground_level)
		mat.set_shader_parameter("plane_origin", VoxelBoard.plane_origin())
		mat.set_shader_parameter("plane_size", VoxelBoard.plane_size())
		mat.set_shader_parameter("bucket_lum", PackedFloat32Array(_light_ladder))
		mat.set_shader_parameter("soot_mult", Vector4(_soot_mult[0], _soot_mult[1], _soot_mult[2], _soot_mult[3]))
		mat.set_shader_parameter("soot_char_range", Vector2(BoardLook.SOOT_CHAR_MIN, BoardLook.SOOT_CHAR_MAX))
	if not _aim_dome.is_empty():
		_prop_dome(mat)


## R3D-SURFACES — a flat overlay lying on the floor (the ground transitions, `GroundTransitions3D`) is lit and sooted from the same
## cell planes as the floor under it, so it joins every future plane rebuild like the board's own materials. Applies the current
## plane at once.
var _overlay_materials: Array[ShaderMaterial] = []


func register_overlay_material(mat: ShaderMaterial) -> void:
	if _overlay_materials.has(mat):
		return
	_overlay_materials.append(mat)
	if _plane != null:
		_apply_overlay_uniforms(mat)


func unregister_overlay_material(mat: ShaderMaterial) -> void:
	_overlay_materials.erase(mat)


func _apply_overlay_uniforms(mat: ShaderMaterial) -> void:
	mat.set_shader_parameter("cell_plane", _plane)
	mat.set_shader_parameter("level_base", _level_min)
	mat.set_shader_parameter("level_count", _level_max - _level_min + 1)
	mat.set_shader_parameter("mesh_ground_level", _ground_level)
	mat.set_shader_parameter("rel_offset", (_room._voxel_board as VoxelBoard).relative_level(_ground_level) - _ground_level)
	mat.set_shader_parameter("plane_origin", VoxelBoard.plane_origin())
	mat.set_shader_parameter("plane_size", VoxelBoard.plane_size())
	mat.set_shader_parameter("bucket_lum", PackedFloat32Array(_light_ladder))
	mat.set_shader_parameter("face_tone", Vector3(_tone[0], _tone[1], _tone[2]))
	mat.set_shader_parameter("depth_dim", PackedFloat32Array(VoxelBoard.FLOOR_DEPTH_DIM))


func unregister_prop_light_material(mat: ShaderMaterial) -> void:
	_prop_materials.erase(mat)
	_prop_plain_shader.erase(mat)


## AIM-DOME-3D (built 2026-11-29, adopted 2026-11-30): the grenade aim dome's sphere and walls, so the faces inside the bubble take its
## tint (`aim_dome3d_world.gdshaderinc`). `params` holds the uniforms by name (`AimBubbleOverlay._push_world`); empty = no dome. View,
## never state: it writes uniforms and swaps materials, nothing else. The tint is in a TWIN of each material (`_dome_twin`,
## `BoardLook.dome_shader`), and only the chunks the dome reaches draw with the twins (`_dome_chunks`, `_apply_chunk_materials`): an
## untaken uniform `if` costs on the Mali, and compiled into every board shader behind one the tint cost the Moto g04s 3.0 ms a frame
## with the aim closed (2026-11-29). The prop meshes swap their shader to its dome twin while the aim is open; they take the tint but
## not the walls' section grid (`aim_dome_grid_alpha` 0): the grid marks what cuts the dome, and a table does not. Kept, so a material
## made or registered while the aim is open gets it too.
var _aim_dome: Dictionary = {}
## Per material index: its dome twin's index, -1 for none (glass, the dome twins themselves).
var _dome_twin: PackedInt32Array = PackedInt32Array()
## The chunks the dome reaches now (chunk -> true).
var _dome_chunks: Dictionary = {}
## True while `warm_aim_dome` draws every chunk with its twins.
var _dome_warm: bool = false
const DOME_SUFFIX: String = "#dome"
## A prop mesh material -> its own shader, while the aim is open and the material draws with the dome twin.
var _prop_plain_shader: Dictionary = {}


func set_aim_dome(params: Dictionary) -> void:
	_aim_dome = params
	for twin: int in _dome_twin:
		if twin >= 0:
			_apply_aim_dome_to(_shader_materials[twin] as ShaderMaterial, false)
	for pm: ShaderMaterial in _prop_materials:
		_prop_dome(pm)
	_update_dome_chunks()


## The dome twins of the materials from index `first` on (the ones `_material()` just made): each non-glass material, duplicated with
## its shader's dome twin, appended to every per-material array as the solid and fresh twins are.
func _add_dome_twins(first: int) -> void:
	var last: int = _shader_materials.size()
	while _dome_twin.size() < last:
		_dome_twin.append(-1)
	for i: int in range(first, last):
		if _material_glass[i]:
			continue
		var twin := _shader_materials[i].duplicate() as ShaderMaterial
		twin.shader = BoardLook.dome_shader(_shader_materials[i].shader)
		_material_ids.append(_material_ids[i] + DOME_SUFFIX)
		_material_glass.append(false)
		_shader_materials.append(twin)
		_solid_twin.append(-1)
		_fresh_twin.append(-1)
		_glass_edge_twin.append(-1)
		_is_glass_edge.append(false)
		_dome_twin.append(-1)
		_dome_twin[i] = _shader_materials.size() - 1
		if not _aim_dome.is_empty():
			_apply_aim_dome_to(twin, false)


## The chunks whose square meets the dome's circle (its contact line a quarter GU past the sphere) draw with the dome twins; a chunk
## that joins or leaves the set swaps its surfaces' materials.
func _update_dome_chunks() -> void:
	var wanted: Dictionary = {}
	if not _aim_dome.is_empty():
		var centre: Vector3 = to_local(_aim_dome["aim_dome_center"] as Vector3)
		var c := Vector2(centre.x, centre.z)
		var reach: float = float(_aim_dome["radius"]) + 0.25
		var side: float = float(CHUNK_VOXELS) / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
		for cy: int in range(floori((c.y - reach) / side), floori((c.y + reach) / side) + 1):
			for cx: int in range(floori((c.x - reach) / side), floori((c.x + reach) / side) + 1):
				var lo := Vector2(float(cx), float(cy)) * side
				var nearest := Vector2(clampf(c.x, lo.x, lo.x + side), clampf(c.y, lo.y, lo.y + side))
				if nearest.distance_to(c) <= reach:
					wanted[Vector2i(cx, cy)] = true
	var previous: Dictionary = _dome_chunks
	_dome_chunks = wanted
	for chunk: Vector2i in previous:
		if not wanted.has(chunk):
			_apply_chunk_materials(chunk)
	for chunk: Vector2i in wanted:
		if not previous.has(chunk):
			_apply_chunk_materials(chunk)


## The dome twins' shaders compile on their first draw: drawn first when the aim opened, they cost a session's first aim a hitch
## (Moto g04s, 2026-11-29: its worst frame 158-171 ms against 80-85). At the map's load (`AimBubbleOverlay._warm`) every chunk draws
## with its twins for `frames` frames, and every prop mesh with its shader's twin, the tint off (`aim_dome_on` 0: the same picture).
func warm_aim_dome(frames: int) -> void:
	_dome_warm = true
	for chunk: Vector2i in _chunk_nodes:
		_apply_chunk_materials(chunk)
	var props: Array[ShaderMaterial] = []
	for pm: ShaderMaterial in _prop_materials:
		if not _prop_plain_shader.has(pm):
			_prop_plain_shader[pm] = pm.shader
			pm.shader = BoardLook.dome_shader(pm.shader)
			props.append(pm)
	for _f: int in range(frames):
		await get_tree().process_frame
	_dome_warm = false
	for chunk: Vector2i in _chunk_nodes:
		_apply_chunk_materials(chunk)
	if _aim_dome.is_empty():   ## an aim opened meanwhile keeps its twins
		for pm: ShaderMaterial in props:
			if is_instance_valid(pm) and _prop_plain_shader.has(pm):
				pm.shader = _prop_plain_shader[pm] as Shader
				_prop_plain_shader.erase(pm)


## A prop mesh's material: its shader's dome twin while the aim is open (with the uniforms), its own shader back after.
func _prop_dome(pm: ShaderMaterial) -> void:
	if _aim_dome.is_empty():
		if _prop_plain_shader.has(pm):
			pm.shader = _prop_plain_shader[pm] as Shader
			_prop_plain_shader.erase(pm)
		return
	if not _prop_plain_shader.has(pm):
		_prop_plain_shader[pm] = pm.shader
		pm.shader = BoardLook.dome_shader(pm.shader)
	_apply_aim_dome_to(pm, true)


func _apply_aim_dome_to(m: ShaderMaterial, prop: bool) -> void:
	if _aim_dome.is_empty():
		m.set_shader_parameter("aim_dome_on", 0)
		return
	for key: String in _aim_dome:
		m.set_shader_parameter(key, _aim_dome[key])
	if prop:
		m.set_shader_parameter("aim_dome_grid_alpha", 0.0)
	m.set_shader_parameter("aim_dome_on", 1)


## R3D-PROPS Tier 3/4 — one `PropMesh3D` (a plain `BoxMesh`, `mesh_size` wide, tinted by the
## instance's material) per live `MeshPropInstance`. Lit and sooted the same way every other
## prop mesh is (`register_prop_light_material()`, called from `PropMesh3D.setup()` itself) —
## this is why a Tier 3/4 prop's proximity soot needs NO code of its own: the shader already
## reads the real `_soot_map` cell beneath it, and a blast already stamps that cell by its own
## true 3D distance to the epicentre (`DetonationPlanBuilder._soot_ring_by_distance()`), the
## same mechanism a wall gets its ring-proportional soot from.
func _build_mesh_props() -> void:
	for node: Node3D in _mesh_prop_nodes.values():
		if is_instance_valid(node):
			node.queue_free()
	_mesh_prop_nodes.clear()
	var board: VoxelBoard = _room._voxel_board
	if board == null:
		return
	for inst: MeshPropInstance in board.mesh_props():
		if inst.shattered:
			continue
		var definition = Registries.get_material_registry().get_material(inst.material_id)
		var colour: Color = definition.base_color if definition != null else Color(0.6, 0.6, 0.6)
		## A Tier 4 prop will be voxelized when it breaks: do it now, once per model (cached), so the blast's frame does not pay for it.
		if inst.mesh_tier == 4:
			PropVoxelizer.for_model(inst.model_path, inst.model_rotation_deg, inst.mesh_size, inst.fragment_division)
		var node := PropMesh3D.new()
		node.name = inst.id
		_geometry_root.add_child(node)
		## `setup()` takes a VOXEL cell and the level the prop rests ON TOP of; `inst.cell` is a GU and `inst.level` is
		## the storey's first level, whose own top is one level above the ground. Handing them over as they were
		## drew every mesh prop within a GU of the map origin and a level up in the air (found 2026-09-29, on the
		## first capture that looked for them). So: rest it on the level below, and centre it on its GU.
		if inst.model_path != "":
			node.setup_model(self, inst.model_path, inst.model_rotation_deg, inst.mesh_size, inst.cell, inst.level - 1,
				inst.surface_materials, inst.material_id)
		else:
			var mesh := BoxMesh.new()
			mesh.size = inst.mesh_size
			node.setup(self, mesh, inst.cell, inst.level - 1, colour, inst.mesh_size.y * 0.5)
		node.position.x = float(inst.cell.x) + 0.5
		node.position.z = float(inst.cell.y) + 0.5
		_mesh_prop_nodes[inst.id] = node
		if DevFlag.on("PROP_DEBUG"):
			print("[PROP-DEBUG] mesh prop %s gu=%s placed at world %s" % [inst.id, inst.cell, node.position])


## ── PROP CONTACT SHADOWS (PROPS_TIER4_PLAN P6, `ACTOR` D68) ─────────────────────────────────────────────────────────────────────
## One flat multiplied quad per mesh prop, per GU of voxel prop and per pile (`PropShadow`: built from the prop's voxels, projected
## along the key light, no shadow map). A mesh prop's goes with its mesh; a voxel prop's is rebuilt when its standing voxel count
## changes (`refresh_prop_shadows()`, called from every blast and shot commit); a pile throws a small one of its own.
var _prop_shadows: Dictionary = {}          ## key -> MeshInstance3D
var _prop_shadow_counts: Dictionary = {}    ## "gu:x:y" -> standing voxels the shadow was built from


func _build_prop_shadows() -> void:
	for node in _prop_shadows.values():
		if is_instance_valid(node):
			(node as Node).queue_free()
	_prop_shadows.clear()
	_prop_shadow_counts.clear()
	var board: VoxelBoard = _room._voxel_board
	if board == null:
		return
	var per: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
	var ts0: int = Time.get_ticks_usec()
	var t_vox: int = 0
	var jobs: Array = []
	for inst: MeshPropInstance in board.mesh_props():
		if inst.shattered or not _mesh_prop_nodes.has(inst.id):
			continue
		var node: Node3D = _mesh_prop_nodes[inst.id]
		var tv: int = Time.get_ticks_usec()
		var vox: Dictionary = PropVoxelizer.for_model(inst.model_path, inst.model_rotation_deg, inst.mesh_size, inst.fragment_division)
		t_vox += Time.get_ticks_usec() - tv
		## The cells are on the fragment lattice (the board voxel divided by `division`): so is the offset, and so is the shadow's unit.
		var division: int = int(vox["division"])
		var ox: int = int(round(node.position.x * float(per * division)))
		var oz: int = int(round(node.position.z * float(per * division)))
		var cells: Array = []
		for c: Vector3i in vox["cells"]:
			cells.append(Vector3i(ox + c.x, c.y, oz + c.z))
		jobs.append(["mesh:" + inst.id, cells, node.position.y, float(vox["voxel"])])
	_set_prop_shadows(jobs)
	var ts1: int = Time.get_ticks_usec()
	refresh_prop_shadows(true)
	print("[LOAD-SPLIT] prop shadows: mesh props %.0f ms (voxelize %.0f), voxel props %.0f" % [float(ts1 - ts0) / 1000.0,
		float(t_vox) / 1000.0, float(Time.get_ticks_usec() - ts1) / 1000.0])


## The shadow of every GU of voxel prop, rebuilt where the number of standing voxels changed (or everywhere when `force`); `only_gus`
## (when given) limits the look to those GUs.
func refresh_prop_shadows(force: bool = false, only_gus: Dictionary = {}) -> void:
	var board: VoxelBoard = _room._voxel_board if _room != null else null
	if board == null or _geometry_root == null:
		return
	var by_gu: Dictionary = {}   ## Vector2i -> {"cells": Array, "floor": int}
	for block: PropBlock in board.prop_blocks():
		if block.voxels.is_empty():
			continue
		var first: Vector2i = block.voxels[0].grid_pos
		var gu := Vector2i(first.x >> 3, first.y >> 3)
		if not only_gus.is_empty() and not only_gus.has(gu):
			continue
		if not by_gu.has(gu):
			by_gu[gu] = {"cells": [], "floor": 1 << 30}
		var entry: Dictionary = by_gu[gu]
		var floor_level: int = block.floor_level if block.floor_level >= 0 else block.voxels[0].level
		for v: Voxel in block.voxels:
			if block.floor_level < 0:
				floor_level = mini(floor_level, v.level)
			if v.damage_state != Voxel.DamageState.DESTROYED:
				(entry["cells"] as Array).append(Vector3i(v.grid_pos.x, v.level, v.grid_pos.y))
		entry["floor"] = mini(int(entry["floor"]), floor_level)
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var jobs: Array = []
	for gu: Vector2i in by_gu:
		var entry: Dictionary = by_gu[gu]
		var key := "gu:%d:%d" % [gu.x, gu.y]
		var count: int = (entry["cells"] as Array).size()
		if not force and int(_prop_shadow_counts.get(key, -1)) == count:
			continue
		_prop_shadow_counts[key] = count
		var cells: Array = []
		for c: Vector3i in entry["cells"]:
			cells.append(Vector3i(c.x, c.y - int(entry["floor"]), c.z))
		jobs.append([key, cells, float(int(entry["floor"]) - _ground_level) * unit, unit])
	_set_prop_shadows(jobs)


func _add_pile_shadow(pile_name: String, records: Array, y0: float, unit: float) -> void:
	var cells: Array = []
	for r: Dictionary in records:
		var col: Vector2i = r["column"]
		cells.append(Vector3i(col.x, int(r["level"]), col.y))
	_set_prop_shadow("pile:" + String(pile_name), cells, y0, unit)


## `_set_prop_shadow()` for many: `jobs` = [[key, cells, floor_y, unit], ...]. Q5 (2026-10-09): the images (`PropShadow.build_image()`,
## pure) are built on the WorkerThreadPool, the nodes here in order — the map load builds every prop's shadow at once (Moto SEG_HEAVY:
## ~850 ms serial).
func _set_prop_shadows(jobs: Array) -> void:
	var built: Array = []
	built.resize(jobs.size())
	if jobs.size() > 1:
		var group: int = WorkerThreadPool.add_group_task(
			func(i: int) -> void: built[i] = PropShadow.build_image((jobs[i] as Array)[1]),
			jobs.size(), -1, true, "prop shadow images")
		WorkerThreadPool.wait_for_group_task_completion(group)
	for i: int in range(jobs.size()):
		var job: Array = jobs[i]
		_set_prop_shadow(String(job[0]), job[1], float(job[2]), float(job[3]), built[i] if built[i] != null else {})


## `unit`: the edge of one cell in world units (the board voxel, 1/8, unless the cells are a fragment lattice).
func _set_prop_shadow(key: String, cells: Array, floor_y: float, unit: float = 0.125, built: Dictionary = {}) -> void:
	_drop_prop_shadow(key)
	if built.is_empty() and not cells.is_empty():
		built = PropShadow.build_image(cells)
	var node: MeshInstance3D = PropShadow.make(cells, floor_y, unit, built)
	if node == null:
		return
	_geometry_root.add_child(node)
	_prop_shadows[key] = node


func _drop_prop_shadow(key: String) -> void:
	var node = _prop_shadows.get(key, null)
	if node != null and is_instance_valid(node):
		(node as Node).queue_free()
	_prop_shadows.erase(key)


## R3D-PROPS Tier 4 voxel replacement (PROPS_TIER4_PLAN P2). The world position of a live mesh prop's base (its floor point, on
## a voxel boundary in X/Z), or null when there is none: what a fragment simulation is anchored to. Read BEFORE `remove_mesh_prop()`.
func mesh_prop_position(id: String) -> Variant:
	var node: Node3D = _mesh_prop_nodes.get(id, null)
	if node != null and is_instance_valid(node):
		return node.position
	return null


## The voxel fragments of a broken prop: one node, one draw call, stepping `sim` every frame and keeping the landed cubes as a pile.
## `rubble` (ROOF R-D9, a shot's sub-voxels): no contact shadow (cubes this small throw none worth a square under them), and the cubes
## read the light of the cell they are in (`PropFragments3D` `rubble`).
func spawn_prop_fragments(sim: PropFragmentSim, zone_materials: Array, rubble: bool = false) -> PropFragments3D:
	var node := PropFragments3D.new()
	node.name = "PropFragments_%d" % _fragment_nodes.size()
	_geometry_root.add_child(node)
	node.setup(self, sim, zone_materials, rubble)
	_fragment_nodes.append(node)
	if rubble:
		return node
	## When the cubes have landed, the pile throws its own (small) shadow.
	node.settled.connect(func(records: Array) -> void: _add_pile_shadow(node.name, records, node.floor_y(), node.voxel_size()))
	return node


## A pile laid back from records (after a rotation rebuilt the board, or a restore).
func spawn_prop_pile(records: Array, y0: float, zone_materials: Array, division: int = 1, rubble: bool = false) -> PropFragments3D:
	var node: PropFragments3D = PropFragments3D.make_pile(self, records, y0, zone_materials, division, rubble)
	_geometry_root.add_child(node)
	_fragment_nodes.append(node)
	if rubble:
		return node
	_add_pile_shadow(node.name, records, y0, node.voxel_size())
	return node


## The fragment nodes whose simulation has not finished (a rotation, a save: they are run to their end first).
func running_prop_fragments() -> Array:
	var out: Array = []
	for node in _fragment_nodes:
		if is_instance_valid(node) and not (node as PropFragments3D).is_finished():
			out.append(node)
	return out


## R3D-PROPS Tier 4 — `Room` calls this right after `spawn_prop_shatter()` so the intact mesh
## does not keep standing where the fragment burst just played.
func remove_mesh_prop(id: String) -> void:
	_drop_prop_shadow("mesh:" + id)
	var node: Node3D = _mesh_prop_nodes.get(id, null)
	if node != null and is_instance_valid(node):
		node.queue_free()
	elif DevFlag.on("PROP_DEBUG"):
		print("[PROP-DEBUG] remove_mesh_prop(%s): no live node found (known ids: %s)"
			% [id, _mesh_prop_nodes.keys()])
	_mesh_prop_nodes.erase(id)


func _plane_image(level: int) -> Image:
	var image: Image = (_room._voxel_board as VoxelBoard).cell_plane_image(level)
	if image != null:
		return image
	var blank := Image.create(VoxelBoard.plane_size().x, VoxelBoard.plane_size().y,
		false, Image.FORMAT_RGBA8)
	blank.fill(Color8(VoxelBoard.FACE_SOOT_CODE_CLEAN, VoxelBoard.BUCKET_UNWRITTEN, 255, 0))
	return blank


## Re-upload the plane layers for these levels — the whole cost of a soot or light
## change on this board.
func _sync_levels(levels: Dictionary, reason: String) -> void:
	if _plane == null:
		return
	var t0: int = Time.get_ticks_usec()
	var uploaded: int = 0
	for level: int in levels:
		if level < _level_min or level > _level_max:
			continue
		_plane.update_layer(_plane_image(level), level - _level_min)
		uploaded += 1
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	print("[BOARD3D] recolour %s — %d level(s) uploaded in %.1f ms" % [reason, uploaded, ms])
	Telemetry.event("board3d.recolour", {"reason": reason, "levels": uploaded, "ms": ms})


# ── detonation (DIAG-21 step 2 / 2c) ──────────────────────────────────────────

## The presenter's commit frame: the frame the 2D board shows the blast's damage.
## Folds every touched voxel's new visibility into the occupancy, rebuilds the chunks
## whose faces can have changed, and uploads the levels the commit wrote soot into.
func on_blast_commit(delta) -> void:
	_commit_touched(delta.touched_voxels + delta.reaped_voxels, "commit", false)


## A firearm round's commit (R3D-7, 2026-09-21). `AgentShotController` mutates the voxels
## and drives the 2D board's own render pass, but it never told this board: a shot on a
## wall left the 3D wall intact (holes, dents, bullet decals and scorch all absent) while the
## packed store and the 2D board agreed with each other, so no identity gate could see it. The
## same fold as a blast, on the exact set the shot wrote. Its scorch and light reach the planes
## at every level from the floor stack up to the highest voxel it touched, not only the touched
## levels: a round into a wall base sooted the floor rows beneath it.
## G-D55 — true while a remesh runs or waits: a falling glass piece stays hidden until the chunks it left have been rebuilt
## without it, so the pane is never drawn twice (the board's copy and the piece) nor missing for a frame.
func remesh_pending() -> bool:
	return _remesh_task_id != -1 or not _remesh_queue.is_empty()


## G-D55 — the materials a FALLING glass voxel draws with (`GlassVoxelFall3D`): copies of the pane's material and of its edge twin,
## with the opening cut off (a falling voxel is no longer in the pane the cut belongs to) and the rim ink read in model space.
## [] when the material is not a pane.
func glass_fall_materials(material: int) -> Array:
	if material < 0 or material >= _shader_materials.size() or material >= _glass_edge_twin.size() or _glass_edge_twin[material] < 0:
		return []
	var out: Array = []
	for m: ShaderMaterial in [_shader_materials[material], _shader_materials[_glass_edge_twin[material]]]:
		var d := m.duplicate() as ShaderMaterial
		d.set_shader_parameter("open_count", 0)
		d.set_shader_parameter("glass_ink_local", true)
		out.append(d)
	return out


## G-D55 — the falling glass's materials drawn ONCE at load, out of sight under the floor, so their pipelines exist before the first
## collapse ("seria melhor já calcular antes", 2026-10-11). One voxel per glass material with one crack layer, shown three frames.
func _warm_glass_fall() -> void:
	var entries: Array = []
	for i: int in range(_shader_materials.size()):
		if i < _glass_edge_twin.size() and _glass_edge_twin[i] >= 0:
			entries.append({"x": 0, "y": 0, "level": _ground_level - 8, "material": i, "face": 3, "score": 0.5, "floor_y": -1000.0,
				"landing": {}})
	if entries.is_empty() or not is_inside_tree():
		return
	var fake_crack: Dictionary = {"id": 0, "visible": true, "run_axis": 0, "face": Face.SW, "impact_cell": Vector2i(0, 0),
		"impact_level": _ground_level - 8, "params": {"crack_span": Vector2(4, 4), "crack_pane_lo": Vector2(-1, -1),
		"crack_pane_hi": Vector2(1, 1)}}
	## And the glass rain's shard field (its procedural atlas, its shader, its pipeline): the first rain of a map paid them in its flash
	## frame (22 ms of the Moto's 2026-10-11 GLASS blast; a later rain 0.5 ms). One shard under the floor for the same three frames.
	var shards = ShardField3DRef.new()
	shards.attach(self, 5)
	shards.begin_on_board(1)
	shards.push(_geometry_root.transform * voxel_centre_local(0, 0, _ground_level - 8), 8.0, 0.0, 0, Color(1, 1, 1, 1))
	shards.flush()
	var warm: Node3D = GlassVoxelFall3DRef.new()
	_geometry_root.add_child(warm)
	warm.call("setup", self, entries, [fake_crack], Callable())
	warm.call("show_cracks")
	for n: Node in warm.get_children():
		(n as Node3D).visible = true
	for _f: int in range(3):
		await get_tree().process_frame
		if not is_instance_valid(warm):
			shards.detach()
			return
	warm.queue_free()
	shards.detach()


## RF-S — the rubble's material (the prop shader with `BAKED_LIGHT`, a shot's or a blast's sub-voxels) drawn ONCE at load, one cube far under
## the floor for three frames, so its pipeline exists before the first break: the Moto paid it in a blast's flash frame (2026-10-13).
func _warm_rubble() -> void:
	if not is_inside_tree():
		return
	var warm: PropFragments3D = PropFragments3D.make_pile(self, [{"column": Vector2i(0, 0), "level": 0, "mult": 1.0, "zone": 0}],
		-1000.0, ["concrete"], 4, true)
	_geometry_root.add_child(warm)
	for _f: int in range(3):
		await get_tree().process_frame
		if not is_instance_valid(warm):
			return
	warm.queue_free()


## The geometry root's transform (this board's space <- the meshes' space).
func geometry_root_transform() -> Transform3D:
	return _geometry_root.transform


func geometry_root() -> Node3D:
	return _geometry_root


## The material index (into the board's materials) a store claim draws with.
func store_material_of(claim: int) -> int:
	return _store_material[_store.mat[claim]] if _store != null else -1


## The geometry root's position of a voxel's centre (x, level, y): the space the board's meshes are in.
func voxel_centre_local(x: int, y: int, level: int) -> Vector3:
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	return Vector3(float(x) + 0.5, float(level - _ground_level) + 0.5, float(y) + 0.5) * unit



## How much lighter a fresh face (inside a hole) is than the light at the opening (`FRESH_LIFT`).
## The lift of a material whose hole keeps its texture (wood).
func fresh_lift_textured(material_id: String = "wood") -> float:
	return float(FRESH_LIFT_OF.get(material_id, FRESH_LIFT_TEXTURED))


func fresh_lift() -> float:
	return FRESH_LIFT


## ROOF R-D9 (Director, 2026-10-12): the shade one SIDE face of a voxel draws with, as `OPAQUE_SHADER` computes it (the face's tone
## for this view x the cell's light bucket, x its soot ring on that face when `with_soot`), so a broken voxel's sub-voxels can take
## over its look. `x_normal`: the face looks along x (else along z, the board's y). The facade and the material colour are not in it.
func face_shade(x: int, y: int, level: int, x_normal: bool, with_soot: bool = true) -> float:
	var board: VoxelBoard = _room._voxel_board if _room != null else null
	if board == null or _tone.size() < 3 or _light_ladder.is_empty():
		return 1.0
	var slots: Vector2i = VIEW_FACE_SLOTS[_view]
	var slot: int = slots.x if x_normal else slots.y
	var bucket: int = board.cell_bucket_at(level, Vector2i(x, y))
	var light: float = _light_ladder[clampi(bucket, 0, _light_ladder.size() - 1)]   ## the shader's clamp(bucket, 0, 11)
	if not with_soot:
		return _tone[slot] * light
	var code: int = board.cell_soot_at(level, Vector2i(x, y))
	var ring: int = int(float(code % 36) / 6.0) if slot == 1 else code % 6
	var soot: float = 1.0
	if ring <= 3 and _soot_mult.size() > ring:
		soot = _soot_mult[ring]
	elif ring == 5:
		soot = (BoardLook.SOOT_CHAR_MIN + BoardLook.SOOT_CHAR_MAX) * 0.5
	return _tone[slot] * light * soot


## ROOF_MASTER_PLAN v0.28 — the shade the TOP face of a voxel draws with, as `OPAQUE_SHADER` computes it for face 0 (the top tone x the cell's
## light bucket x the soot ring of the top, the base-6 code's first digit), so a soft roof's skin takes over exactly the look of the roof it replaces.
func top_shade(x: int, y: int, level: int, soot_amount: float = 1.0) -> float:
	var board: VoxelBoard = _room._voxel_board if _room != null else null
	if board == null or _tone.size() < 3 or _light_ladder.is_empty():
		return 1.0
	var light: float = _light_ladder[clampi(board.cell_bucket_at(level, Vector2i(x, y)), 0, _light_ladder.size() - 1)]
	var ring: int = int(float(board.cell_soot_at(level, Vector2i(x, y))) / 36.0)
	var soot: float = 1.0
	if ring <= 3 and _soot_mult.size() > ring:
		soot = _soot_mult[ring]
	elif ring == 5:
		soot = (BoardLook.SOOT_CHAR_MIN + BoardLook.SOOT_CHAR_MAX) * 0.5
	return _tone[0] * light * lerpf(1.0, soot, soot_amount)   ## `soot_amount` < 1: a cloth's own fire (the shader) draws the soot near an opening, not this plane's squares


## The voxels a shot (or any single commit: a collapse, a release) just touched, for what draws them in its own way: a cloth sheet that has to show the hole.
signal shot_touched(touched: Array)


func on_shot_commit(touched: Array) -> void:
	shot_touched.emit(touched)
	_commit_touched(touched, "shot", true)


## SOOT-STAMP: the levels a soot write touched (`Room._paint_soot()`: a shot's stamp, a
## re-projection of the soot map), re-uploaded. `levels` is keyed by level. `reason`
## names the log line (`tools/persistent/shot_3d_gate.py` reads "shot soot").
func sync_soot_levels(levels: Dictionary, reason: String) -> void:
	_sync_levels(levels, reason)


func _commit_touched(touched: Array, reason: String, whole_stack: bool) -> void:
	cut_serial += 1   ## a wall that hid an actor may be gone
	var t0: int = Time.get_ticks_usec()
	## A voxel prop that lost voxels throws a smaller shadow: only the GUs this commit touched are looked at.
	var touched_gus: Dictionary = {}
	for tv: Voxel in touched:
		touched_gus[Vector2i(tv.grid_pos.x >> 3, tv.grid_pos.y >> 3)] = true
	refresh_prop_shadows(false, touched_gus)
	_blast_chunks = {}
	_blast_levels = {}
	for voxel: Voxel in touched:
		var key := Vector3i(voxel.grid_pos.x, voxel.level, voxel.grid_pos.y)
		var chunk: Vector2i = _chunk_of(key)
		_blast_levels[voxel.level] = true
		if _store != null:
			## R3D-1c step 5 — the store already holds the commit (every write mirrors), so
			## there is nothing to fold: only which chunks to rebuild.
			_blast_chunks[chunk] = true
			_blast_chunks[_chunk_of(key - Vector3i(1, 0, 0))] = true
			_blast_chunks[_chunk_of(key - Vector3i(0, 0, 1))] = true
			continue
		if voxel.visible:
			var material_id: String = _material_for(voxel)
			if material_id.is_empty():
				continue
			_put(voxel.grid_pos, voxel.level, material_id)
		elif _occ.has(key):
			_occ.erase(key)
			(_by_chunk.get(chunk, {}) as Dictionary).erase(key)
		_blast_chunks[chunk] = true
		## An emptied cell exposes the +X face of its −X neighbour and the +Z face of
		## its −Z neighbour, which live in the previous chunk at a chunk boundary.
		_blast_chunks[_chunk_of(key - Vector3i(1, 0, 0))] = true
		_blast_chunks[_chunk_of(key - Vector3i(0, 0, 1))] = true
	if whole_stack:
		var top_touched: int = _level_min
		for level: int in _blast_levels.keys():
			top_touched = maxi(top_touched, level)
		for level in range(_level_min, top_touched + 1):
			_blast_levels[level] = true
	else:
		## The deep floor a blast reveals sits one level down; its plane row was written too.
		for level: int in _blast_levels.keys():
			_blast_levels[level - 1] = true
	var t1: int = Time.get_ticks_usec()
	_remesh(_blast_chunks, reason, touched.size(), float(t1 - t0) / 1000.0)
	_sync_levels(_blast_levels, reason)


## After the soot fade: the same levels, re-uploaded with the settled scorch.
func on_blast_soot(extra_levels: Dictionary = {}) -> void:
	if extra_levels.is_empty():
		_sync_levels(_blast_levels, "soot")
		return
	var levels: Dictionary = _blast_levels.duplicate()
	levels.merge(extra_levels)
	_sync_levels(levels, "soot")


## After the consequence light: the blast's levels plus every level holding a cell
## whose light moved.
func on_blast_light(delta) -> void:
	var levels: Dictionary = _blast_levels.duplicate()
	if delta != null:
		for k: Vector3i in delta.light_changed_cells:
			## light_changed_cells keys are (cell.x, cell.y, level).
			levels[k.z] = true
	_sync_levels(levels, "light")


## RENDER3D R3D-3 step 4 — queues a remesh on the `WorkerThreadPool`; never blocks the
## caller. If a task is already in flight, the requested chunks are coalesced into
## `_remesh_queue` and picked up the moment the running task finishes — never a second
## concurrent task, since both would read `_store`'s arrays while this turn-based game
## never writes them mid-remesh (a second concurrent WRITER is the hazard avoided, not a
## second reader).
func _remesh(chunks: Dictionary, reason: String, voxels: int, fold_ms: float) -> void:
	if _remesh_task_id != -1:
		for chunk: Vector2i in chunks:
			_remesh_queue[chunk] = true
		_remesh_queue_meta = {"reason": reason, "voxels": voxels, "fold_ms": fold_ms}
		return
	_start_remesh_task(chunks, reason, voxels, fold_ms)


func _start_remesh_task(chunks: Dictionary, reason: String, voxels: int, fold_ms: float) -> void:
	_remesh_meta = {"reason": reason, "voxels": voxels, "fold_ms": fold_ms,
		"t0": Time.get_ticks_usec()}
	_remesh_result = []
	var chunk_list: Array = chunks.keys()
	_remesh_task_id = WorkerThreadPool.add_task(
		func() -> void: _remesh_task_body(chunk_list))


## Runs OFF the main thread. Writes into `_remesh_result` (this `Board3DLive` instance
## isn't touched by anything else while a task is in flight — `_remesh_task_id != -1`
## blocks a second task, and nothing else in this turn-based model mutates the store mid-
## remesh) and never touches the scene tree or a `RenderingServer` resource.
func _remesh_task_body(chunk_list: Array) -> void:
	for chunk: Vector2i in chunk_list:
		var collected: Dictionary = _collect_and_merge_chunk(chunk)
		_remesh_result.append({"chunk": chunk, "surfaces": collected["surfaces"],
			"faces": collected["faces"], "quads": collected["quads"],
			"collect_us": collected["collect_us"], "merge_us": collected["merge_us"]})
	## Measured OFF-thread, so `_finish_remesh_task()` can tell real background work
	## apart from however long the main thread took to notice `is_task_completed()` —
	## the two were conflated the first time this shipped and made an ordinary poll
	## delay read as an 1100 ms merge on the Moto (2026-09-17).
	_remesh_task_end_us = Time.get_ticks_usec()


## Called from `_process()` once `WorkerThreadPool.is_task_completed()` is true. Commits
## every collected chunk's mesh on the main thread, prints the same line and records the
## same telemetry event the synchronous path always has, then starts the queued
## follow-up task if one coalesced while this one ran.
func _finish_remesh_task() -> void:
	WorkerThreadPool.wait_for_task_completion(_remesh_task_id)
	_remesh_task_id = -1
	_t_collect = 0
	_t_merge = 0
	_t_commit = 0
	var quads: int = 0
	var t_commit_start: int = Time.get_ticks_usec()
	for entry: Dictionary in _remesh_result:
		_commit_chunk_mesh(entry["chunk"], entry["surfaces"])
		quads += int(entry["quads"])
		_t_collect += int(entry["collect_us"])
		_t_merge += int(entry["merge_us"])
	var t3: int = Time.get_ticks_usec()
	_t_commit = t3 - t_commit_start
	## The background work's own span (accurate, timed on its own thread) vs however
	## long the main thread took to poll and notice — reported separately so a busy
	## main thread's poll delay is never mistaken for background cost.
	var background_ms: float = float(_remesh_task_end_us - int(_remesh_meta["t0"])) / 1000.0
	var poll_latency_ms: float = float(t_commit_start - _remesh_task_end_us) / 1000.0
	var mesh_ms: float = float(t3 - int(_remesh_meta["t0"])) / 1000.0
	var reason: String = str(_remesh_meta["reason"])
	var voxels: int = int(_remesh_meta["voxels"])
	var fold_ms: float = float(_remesh_meta["fold_ms"])
	print("[BOARD3D] remesh %s — %d chunk(s), %d quad(s), %d voxel(s) folded in %.1f ms, mesh %.1f ms (faces %.1f · merge %.1f · upload %.1f · poll-latency %.1f) [threaded, background %.1f ms]"
		% [reason, _remesh_result.size(), quads, voxels, fold_ms, mesh_ms,
		float(_t_collect) / 1000.0, float(_t_merge) / 1000.0, float(_t_commit) / 1000.0,
		poll_latency_ms, background_ms])
	Telemetry.event("board3d.remesh", {"reason": reason, "chunks": _remesh_result.size(),
		"quads": quads, "voxels": voxels, "fold_ms": fold_ms, "mesh_ms": mesh_ms,
		"faces_ms": float(_t_collect) / 1000.0, "merge_ms": float(_t_merge) / 1000.0,
		"upload_ms": float(_t_commit) / 1000.0, "poll_latency_ms": poll_latency_ms,
		"background_ms": background_ms, "threaded": true})
	if not _remesh_queue.is_empty():
		var next_chunks: Dictionary = _remesh_queue
		var next_meta: Dictionary = _remesh_queue_meta
		_remesh_queue = {}
		_remesh_queue_meta = {}
		_start_remesh_task(next_chunks, str(next_meta.get("reason", "commit")),
			int(next_meta.get("voxels", 0)), float(next_meta.get("fold_ms", 0.0)))
	remesh_committed.emit()


func _chunk_of(key: Vector3i) -> Vector2i:
	return Vector2i(floori(float(key.x) / float(CHUNK_VOXELS)),
		floori(float(key.z) / float(CHUNK_VOXELS)))


## R3D-1c step 5 — the store's claims, grouped by chunk with one counting sort, and its
## materials mapped onto this board's. Chunks are `_chunk_of()`'s WORLD chunks
## (floor(x / 32), floor(y / 32)), so a blast's dirty-chunk keys mean the same thing on
## both paths. Every claim is listed, visible or not: a claim hidden at load can only
## become visible through a rebuild, but the list must not depend on that.
## Reports `_collect()`'s counts from the claims' visible bits; `cells` counts each
## occupied cell once, by its owner.
## `_sheet_claim` for `store`: empty (nothing to look up) when no material of the map is a soft one.
func _mark_sheet_claims(store: VoxelStore) -> void:
	_sheet_claim = PackedByteArray()
	var soft: bool = false
	for id: String in store.material_ids:
		if SoftSheetPresets.has(id):
			soft = true
			break
	if not soft:
		return
	var of_container := PackedByteArray()
	of_container.resize(store.container_count())
	var any: bool = false
	for ordinal in range(store.container_count()):
		var container = store.containers[ordinal]
		if container is Slab and (container as Slab).role == Slab.Role.CEILING and (container as Slab).pane_id == "" and SoftSheetPresets.has((container as Slab).material):
			of_container[ordinal] = 1
			any = true
		elif container is Slice and (container as Slice).pane_id == "" and SoftSheetPresets.has((container as Slice).material) and _room != null and bool(_room.get("soft_walls_rest")):
			of_container[ordinal] = 1   ## a soft WALL (v0.43): a candidate for its `SoftSheet3D`; a wall voxel the room does not give a sheet is drawn as ever
			any = true
	if not any:
		return
	_sheet_is_drawn = _room != null and bool(_room.get("soft_roofs_rest"))
	var drawn_by_sheet: Dictionary = (_room.get("soft_sheet_voxels") as Dictionary) if _sheet_is_drawn else {}
	_sheet_claim.resize(store.claims)
	var flagged: int = 0
	var by_sheet: int = 0
	for claim in range(store.claims):
		if of_container[store.claim_container[claim]] == 1:
			## 1: a soft roof drawn as one flat plane (as ever); 2: a voxel the room's `SoftSheet3D` draws, so the board draws nothing for it. A soft voxel that no sheet
			## covers (a block's own roof) keeps the flat plane: it must not vanish.
			if _sheet_is_drawn and drawn_by_sheet.has(Vector3i(store.xyz[claim * 3], store.xyz[claim * 3 + 1], store.xyz[claim * 3 + 2])):
				_sheet_claim[claim] = 2
				by_sheet += 1
			else:
				_sheet_claim[claim] = 1
			flagged += 1
	print("[SOFT-SHEET] %d voxel(s) of soft materials: %d drawn by a cloth at rest (SoftSheet3D), %d as one flat plane" % [flagged, by_sheet, flagged - by_sheet])


func _collect_store(store: VoxelStore) -> Dictionary:
	var tm0: int = Time.get_ticks_usec()
	_store_material.resize(store.material_ids.size())
	for i in range(store.material_ids.size()):
		_store_material[i] = _material(store.material_ids[i])
	_mark_sheet_claims(store)
	var tmd: int = Time.get_ticks_usec()
	if _decal_array == null:
		_build_decal_catalog()
	print("[LOAD-SPLIT] board3d.materials: %d material(s) %.0f ms, decal catalogue %.0f" % [store.material_ids.size(),
		float(tmd - tm0) / 1000.0, float(Time.get_ticks_usec() - tmd) / 1000.0])
	if _decal_array != null:
		_decal_material_index = _material(DECAL_MATERIAL_ID)
	var tm: int = Time.get_ticks_usec()
	var n: int = store.claims
	var xyz: PackedInt32Array = store.xyz
	var state: PackedByteArray = store.state
	_chunk_x0 = floori(float(store.x0) / float(CHUNK_VOXELS))
	_chunk_y0 = floori(float(store.y0) / float(CHUNK_VOXELS))
	_chunk_cols = floori(float(store.x0 + store.w - 1) / float(CHUNK_VOXELS)) - _chunk_x0 + 1
	_chunk_rows = floori(float(store.y0 + store.h - 1) / float(CHUNK_VOXELS)) - _chunk_y0 + 1
	_chunk_start.resize(_chunk_cols * _chunk_rows + 1)
	_chunk_start.fill(0)
	var owner: PackedInt32Array = store.owner
	var x0: int = store.x0
	var y0: int = store.y0
	var l0: int = store.l0
	var w: int = store.w
	var h: int = store.h
	## The highest solid non-glass cell of every OCC_BLOCK x OCC_BLOCK block of columns (by the cell's owner, the very claim
	## `_occ_ray` reads). Only ever an upper bound after a blast: destruction removes cells, never adds one.
	_solid_top_bw = (w + OCC_BLOCK - 1) / OCC_BLOCK
	var solid_n: int = _solid_top_bw * ((h + OCC_BLOCK - 1) / OCC_BLOCK)
	var s_mat: PackedByteArray = store.mat
	var chunk_count: int = _chunk_cols * _chunk_rows
	var cx0: int = _chunk_x0
	var cy0: int = _chunk_y0
	var ccols: int = _chunk_cols
	var store_material: PackedInt32Array = _store_material
	var material_glass: Array[bool] = _material_glass   ## typed: read by `not` on the claim walk's worker tasks (an untyped operand is Godot 4.6.1's self-patching `OPCODE_OPERATOR`; `VoxelLightField._lamp_term()` has the account)
	## Q5 (2026-10-09): the walk over every claim on the WorkerThreadPool, in contiguous ranges of CONTAINERS (each task keeps its own
	## counters and its claims' chunk ids; nothing is written by two tasks), merged here. Same counts, same chunk lists, same order:
	## the scatter below still runs claim by claim. Moto SEG_HEAVY: ~490 ms serial.
	var containers: int = store.container_count()
	var tasks: int = clampi(OS.get_processor_count(), 1, 16) if LOAD_PARALLEL else 1
	var per_task: int = int(ceil(float(containers) / float(tasks)))
	var parts: Array = []
	parts.resize(tasks)
	var walk := func(t: int) -> void:
		var counts := PackedInt32Array()
		counts.resize(chunk_count)
		var claim_ids := PackedInt32Array()
		var claim_chunks := PackedInt32Array()
		var kinds := PackedInt32Array([0, 0, 0, 0])
		var top := PackedInt32Array()
		top.resize(solid_n)
		top.fill(-1)
		var t_cells: int = 0
		var t_lo: int = 1 << 30
		var t_hi: int = -(1 << 30)
		for ci in range(t * per_task, mini((t + 1) * per_task, containers)):
			var span: Vector2i = store.container_claims(ci)
			var kind: int = store.container_kinds[ci]
			var visible_here: int = 0
			for claim in range(span.x, span.x + span.y):
				var k: int = claim * 3
				var x: int = xyz[k]
				var y: int = xyz[k + 1]
				## `_chunk_of()`'s own division: a hard-coded `>> 5` (32) here outlived the 16-voxel
				## chunk (R3D-3 step 3), so a blast's dirty-chunk keys named the wrong chunks.
				var c: int = (floori(float(y) / float(CHUNK_VOXELS)) - cy0) * ccols \
					+ (floori(float(x) / float(CHUNK_VOXELS)) - cx0)
				claim_ids.append(claim)
				claim_chunks.append(c)
				counts[c] += 1
				if not (state[claim] & 1):
					continue
				visible_here += 1
				var level: int = xyz[k + 2]
				if owner[((level - l0) * h + (y - y0)) * w + (x - x0)] == claim:
					t_cells += 1
					if not material_glass[store_material[s_mat[claim]]]:
						var block: int = ((y - y0) / OCC_BLOCK) * _solid_top_bw + (x - x0) / OCC_BLOCK
						if level > top[block]:
							top[block] = level
				if level < t_lo:
					t_lo = level
				if level > t_hi:
					t_hi = level
			kinds[kind] += visible_here
		parts[t] = {"counts": counts, "ids": claim_ids, "chunks": claim_chunks, "kinds": kinds, "top": top, "cells": t_cells,
			"lo": t_lo, "hi": t_hi}
	if tasks > 1:
		var group: int = WorkerThreadPool.add_group_task(walk, tasks, -1, true, "board3d claim walk")
		WorkerThreadPool.wait_for_group_task_completion(group)
	else:
		walk.call(0)
	## Per-kind visible claims, then occupied cells: plain ints, no Dictionary write per claim.
	## R3D-PROPS: a 4th slot for KIND_PROP.
	var by_kind := PackedInt32Array([0, 0, 0, 0])
	var cells: int = 0
	var lo: int = 1 << 30
	var hi: int = -(1 << 30)
	_solid_top.resize(solid_n)
	_solid_top.fill(-1)
	## The containers' spans tile the claims in order on every map seen so far; then the chunk ids are the parts end to end. Otherwise
	## (a store whose spans are not in claim order) each id is placed where it belongs.
	var in_order: bool = true
	var expect: int = 0
	for part: Dictionary in parts:
		var ids: PackedInt32Array = part["ids"]
		if ids.is_empty():
			continue
		if ids[0] != expect or ids[ids.size() - 1] != expect + ids.size() - 1:
			in_order = false
			break
		expect += ids.size()
	in_order = in_order and expect == n
	var chunk_of_claim := PackedInt32Array()
	if not in_order:
		chunk_of_claim.resize(n)
	for part: Dictionary in parts:
		var counts: PackedInt32Array = part["counts"]
		for c in range(chunk_count):
			_chunk_start[c + 1] += counts[c]
		var kinds: PackedInt32Array = part["kinds"]
		for k in range(4):
			by_kind[k] += kinds[k]
		var top: PackedInt32Array = part["top"]
		for b in range(solid_n):
			if top[b] > _solid_top[b]:
				_solid_top[b] = top[b]
		cells += int(part["cells"])
		lo = mini(lo, int(part["lo"]))
		hi = maxi(hi, int(part["hi"]))
		var chunks: PackedInt32Array = part["chunks"]
		if in_order:
			chunk_of_claim.append_array(chunks)
		else:
			var ids: PackedInt32Array = part["ids"]
			for i in range(ids.size()):
				chunk_of_claim[ids[i]] = chunks[i]
	if hi >= lo:
		_level_min = lo
		_level_max = hi
	var used: int = 0
	for c in range(_chunk_cols * _chunk_rows):
		if _chunk_start[c + 1] > 0:
			used += 1
		_chunk_start[c + 1] += _chunk_start[c]
	var fill := PackedInt32Array(_chunk_start)
	_chunk_claims.resize(n)
	for claim in range(n):
		var c: int = chunk_of_claim[claim]
		_chunk_claims[fill[c]] = claim
		fill[c] += 1
	print("[LOAD-SPLIT] board3d.collect: materials + decals %.0f ms (texture resolve %.0f, build %.0f), claim walk %.0f" % [
		float(tm - tm0) / 1000.0, float(_t_tex_resolve) / 1000.0, float(_t_tex_build) / 1000.0, float(Time.get_ticks_usec() - tm) / 1000.0])
	return {"slices": by_kind[VoxelStore.KIND_SLICE], "slabs": by_kind[VoxelStore.KIND_SLAB],
		"columns": by_kind[VoxelStore.KIND_COLUMN], "props": by_kind[VoxelStore.KIND_PROP],
		"cells": cells, "chunks": used}


## The chunks that hold any claim, as `_by_chunk`'s keys would be.
func _store_chunks() -> Array:
	var out: Array = []
	for c in range(_chunk_cols * _chunk_rows):
		if _chunk_start[c + 1] > _chunk_start[c]:
			var cy: int = floori(float(c) / float(_chunk_cols))
			out.append(Vector2i(c - cy * _chunk_cols + _chunk_x0, cy + _chunk_y0))
	return out


## A voxel's material through its container — the same answer `_collect()` gave.
func _material_for(voxel: Voxel) -> String:
	var container: Object = instance_from_id(voxel.container_id())
	if container is Slice:
		var slice: Slice = container
		return slice.material_at(voxel.level - GeometryCoords.storey_level_base(slice.start_storey))
	if container is Slab:
		return (container as Slab).material
	if container is JunctionResolver.JunctionColumn:
		var column: JunctionResolver.JunctionColumn = container
		return column.override_material if column.override_material != "" else column.material
	push_warning("[Board3DLive] voxel %s has no known container — not drawn" % voxel)
	return ""


# ── meshing ───────────────────────────────────────────────────────────────────

## Synchronous collect+merge+commit — used by the initial full build (`build()`'s own
## loop over every chunk at load, not latency-sensitive the way a mid-game blast is).
## Returns Vector2i(faces emitted, quads after merging).
func _build_chunk(chunk: Vector2i) -> Vector2i:
	var collected: Dictionary = _collect_and_merge_chunk(chunk)
	var t2: int = Time.get_ticks_usec()
	_commit_chunk_mesh(chunk, collected["surfaces"])
	var t3: int = Time.get_ticks_usec()
	_t_collect += int(collected["collect_us"])
	_t_merge += int(collected["merge_us"])
	_t_commit += t3 - t2
	return Vector2i(collected["faces"], collected["quads"])


## RENDER3D R3D-3 step 4 — the thread-safe half: face collection and greedy-rectangle
## merging, touching only `_store`/`_occ`/`_by_chunk`/`_material_glass` (read-only here)
## and producing plain data (`SurfaceData`, a GDScript class of `Packed*Array`s — not a
## `Resource`, so building it off the main thread is safe). No `ArrayMesh`, no
## `MeshInstance3D`, no scene-tree touch — those need the main thread and live in
## `_commit_chunk_mesh()`.
func _collect_and_merge_chunk(chunk: Vector2i) -> Dictionary:
	var dirs: Array = ALL_DIRS
	var t0: int = Time.get_ticks_usec()
	var planes: Dictionary = {}  ## Vector2i(dir, plane) → {Vector2i(u, v): material}
	var faces: int = 0
	var dents: Array = []  ## [dir, x, y, level, material] — faces emitted as a recess, unmerged
	var decals: Array = []  ## [dir, x, y, level, layer, on_recess] — damage marks, unmerged
	var rims: Array = []  ## G-D54: glass voxels on the rim of a hole, emitted as jagged prisms (`_emit_glass_rim`), unmerged
	if _store != null:
		faces = _collect_chunk_faces_store(chunk, planes, dents, decals, rims)
	for key: Vector3i in ({} if _store != null else (_by_chunk.get(chunk, {}) as Dictionary)):
		var material: int = _occ[key]
		var glass: bool = _material_glass[material]
		for dir: int in dirs:
			var neighbour: int = _occ.get(key + DIR_STEP[dir], -1)
			## Hidden by a neighbour, unless that neighbour is glass and this is not.
			if neighbour != -1 and not (_material_glass[neighbour] and not glass):
				continue
			var plane_key: Vector2i
			var uv: Vector2i
			if dir == Dir.TOP:
				plane_key = Vector2i(dir, key.y)
				uv = Vector2i(key.x, key.z)
			elif dir == Dir.SE or dir == Dir.NW:
				plane_key = Vector2i(dir, key.x)
				uv = Vector2i(key.z, key.y)
			else:
				plane_key = Vector2i(dir, key.z)
				uv = Vector2i(key.x, key.y)
			if not planes.has(plane_key):
				planes[plane_key] = {}
			(planes[plane_key] as Dictionary)[uv] = material
			faces += 1
	_give_never_cut_faces_to_twins(planes)
	var t1: int = Time.get_ticks_usec()

	var surfaces: Dictionary = {}  ## material → SurfaceData
	var quads: int = 0
	for plane_key: Vector2i in planes:
		quads += _merge_plane(plane_key.x, plane_key.y, planes[plane_key], surfaces)
	for d: Array in decals:
		_emit_decal(int(d[0]), int(d[1]), int(d[2]), int(d[3]), int(d[4]), bool(d[5]), surfaces)
	for d: Array in dents:
		quads += _emit_dent(int(d[0]), int(d[1]), int(d[2]), int(d[3]), int(d[4]), surfaces)
	for r: Array in rims:
		quads += _emit_glass_rim(r, surfaces)
	var t2: int = Time.get_ticks_usec()
	return {"surfaces": surfaces, "faces": faces, "quads": quads,
		"collect_us": t1 - t0, "merge_us": t2 - t1}


## PB-6: point a chunk's surfaces at the cuttable materials (the cutaway reaches the chunk, `_cut_chunks`) or at their solid twins.
## AIM-DOME-3D: then, while the grenade aim dome reaches the chunk (`_dome_chunks`), at that material's DOME twin. A surface with no
## twin of a kind keeps its material for that kind (glass, decals, a never-cut face already on its solid twin).
func _apply_chunk_materials(chunk: Vector2i) -> void:
	var node: MeshInstance3D = _chunk_nodes.get(chunk) as MeshInstance3D
	if node == null or node.mesh == null:
		return
	var cut: bool = _cut_chunks.has(chunk)
	var dome: bool = _dome_warm or _dome_chunks.has(chunk)
	var mats: PackedInt32Array = _chunk_surface_materials.get(chunk, PackedInt32Array())
	for s: int in range(mini(mats.size(), node.mesh.get_surface_count())):
		var material: int = mats[s]
		var twin: int = _solid_twin[material] if material < _solid_twin.size() else -1
		if twin >= 0 and not cut:
			material = twin
		if dome and material < _dome_twin.size() and _dome_twin[material] >= 0:
			material = _dome_twin[material]
		node.mesh.surface_set_material(s, _shader_materials[material])


## PB-6: the chunks the cutaway reaches now, from the occlusion set's columns and revealed roof GUs; the chunks that changed side
## swap their materials.
func _update_cut_chunks(columns: Dictionary, roof_gus: Dictionary) -> void:
	var wanted: Dictionary = {}
	for column: Vector2i in columns:
		wanted[Vector2i(floori(float(column.x) / float(CHUNK_VOXELS)), floori(float(column.y) / float(CHUNK_VOXELS)))] = true
	for gu: Vector2i in roof_gus:
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(7, 0), Vector2i(0, 7), Vector2i(7, 7)]:
			var c: Vector2i = gu * 8 + corner
			wanted[Vector2i(floori(float(c.x) / float(CHUNK_VOXELS)), floori(float(c.y) / float(CHUNK_VOXELS)))] = true
	var previous: Dictionary = _cut_chunks
	_cut_chunks = wanted
	for chunk: Vector2i in previous:
		if not wanted.has(chunk):
			_apply_chunk_materials(chunk)
	for chunk: Vector2i in wanted:
		if not previous.has(chunk):
			_apply_chunk_materials(chunk)


## PB-6: the level from which the cutaway can ghost a voxel: a wall's ghost starts `BASE_VISIBLE_LEVELS` above its own base, and the
## playable storey's walls stand on the ground plane. Below it, a face goes to its material's SOLID twin (no `discard`).
func _never_cut_below() -> int:
	return _ground_level + OcclusionSet.BASE_VISIBLE_LEVELS


## PB-6: hand every face below `_never_cut_below()` to its material's solid twin, before the planes merge (so a merged quad never
## spans the two). A side face's level is its uv's y, a top face's is its plane.
func _give_never_cut_faces_to_twins(planes: Dictionary) -> void:
	var limit: int = _never_cut_below()
	for plane_key: Vector2i in planes:
		var cells: Dictionary = planes[plane_key]
		var top: bool = plane_key.x == Dir.TOP
		if top and plane_key.y >= limit:
			continue
		for uv: Vector2i in cells:
			if (plane_key.y if top else uv.y) >= limit:
				continue
			var material: int = cells[uv]
			var twin: int = _solid_twin[material] if material < _solid_twin.size() else -1
			if twin >= 0:
				cells[uv] = twin


## The main-thread-only half: turn `SurfaceData` into a real `ArrayMesh`/`MeshInstance3D`
## and swap it into `_geometry_root`.
func _commit_chunk_mesh(chunk: Vector2i, surfaces: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var edge_mesh: ArrayMesh = null
	var surface_materials := PackedInt32Array()
	for material: int in surfaces:
		var surface: SurfaceData = surfaces[material]
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = surface.vertices
		arrays[Mesh.ARRAY_NORMAL] = surface.normals
		arrays[Mesh.ARRAY_TEX_UV] = surface.uvs
		if surface.colors.size() == surface.vertices.size():
			arrays[Mesh.ARRAY_COLOR] = surface.colors
		arrays[Mesh.ARRAY_INDEX] = surface.indices
		if material < _is_glass_edge.size() and _is_glass_edge[material]:
			if edge_mesh == null:
				edge_mesh = ArrayMesh.new()
			edge_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			edge_mesh.surface_set_material(edge_mesh.get_surface_count() - 1, _shader_materials[material])
			continue
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _shader_materials[material])
		surface_materials.append(material)
	var previous: Node = _chunk_nodes.get(chunk)
	if previous != null:
		previous.queue_free()
		_chunk_nodes.erase(chunk)
	var previous_edge: Node = _chunk_edge_nodes.get(chunk)
	if previous_edge != null:
		previous_edge.queue_free()
		_chunk_edge_nodes.erase(chunk)
	if edge_mesh != null:
		## The pane's EDGE faces in an instance of their own, sorted as if a hair FARTHER than the chunk: drawn before the pane's
		## broad faces, so where a far edge shows THROUGH its own pane the edge takes the stencil (once per pixel) every time,
		## instead of an unstable tie between two surfaces of one mesh deciding it per boot (the GLASS g1 lesson, 2026-10-09).
		var edge_instance := MeshInstance3D.new()
		edge_instance.name = "ChunkGlassEdge_%d_%d" % [chunk.x, chunk.y]
		edge_instance.mesh = edge_mesh
		edge_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		edge_instance.sorting_offset = -GLASS_EDGE_SORT_OFFSET - CHUNK_SORT_STEP * float(_chunk_rank(chunk))
		_geometry_root.add_child(edge_instance)
		_chunk_edge_nodes[chunk] = edge_instance
	if mesh.get_surface_count() > 0:
		var instance := MeshInstance3D.new()
		instance.name = "Chunk_%d_%d" % [chunk.x, chunk.y]
		instance.mesh = mesh
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		## A deterministic tie-break (2026-10-09): chunks on one iso diagonal sit at EXACTLY the same depth and the transparent sort
		## is not stable, so two panes in two such chunks drew in either order per boot. A step of 1e-4 world units per chunk index
		## (<= ~0.1 on a large map) orders the ties and never reorders chunks whose depths really differ (>= ~0.7 apart).
		instance.sorting_offset = -CHUNK_SORT_STEP * float(_chunk_rank(chunk))
		_geometry_root.add_child(instance)
		_chunk_nodes[chunk] = instance
		_chunk_surface_materials[chunk] = surface_materials
		_apply_chunk_materials(chunk)
	else:
		_chunk_surface_materials.erase(chunk)


## R3D-1c step 5 — `_build_chunk()`'s face pass, read from the store: a cell is drawn by
## its owner claim, a neighbour hides a face when the store's `occ` holds it (unless it is
## glass and this is not), and materials map through `_store_material`. Returns the faces
## added to `planes`, in `_build_chunk()`'s (dir, plane) → {uv: material} shape.
func _collect_chunk_faces_store(chunk: Vector2i, planes: Dictionary, dents: Array = [],
		decals: Array = [], rims: Array = []) -> int:
	var dirs: Array = ALL_DIRS
	var cidx: int = (chunk.y - _chunk_y0) * _chunk_cols + (chunk.x - _chunk_x0)
	if chunk.x < _chunk_x0 or chunk.y < _chunk_y0 or chunk.x - _chunk_x0 >= _chunk_cols \
			or chunk.y - _chunk_y0 >= _chunk_rows:
		return 0
	var store: VoxelStore = _store
	var state: PackedByteArray = store.state
	var xyz: PackedInt32Array = store.xyz
	var occ: PackedByteArray = store.occ
	var owner: PackedInt32Array = store.owner
	var mat: PackedByteArray = store.mat
	var pane_of: PackedByteArray = store.pane
	var steps: PackedInt32Array = [store.plane, 1, store.w, -1, -store.w]
	var faces: int = 0
	for i in range(_chunk_start[cidx], _chunk_start[cidx + 1]):
		var claim: int = _chunk_claims[i]
		if not (state[claim] & 1):
			continue
		var k: int = claim * 3
		var x: int = xyz[k]
		var y: int = xyz[k + 1]
		var level: int = xyz[k + 2]
		var cell: int = store.cell_index(x, y, level)
		if owner[cell] != claim:
			continue
		var material: int = _store_material[mat[claim]]
		if not _sheet_claim.is_empty() and _sheet_claim[claim] != 0:
			if _sheet_claim[claim] == 2:
				continue   ## the room's `SoftSheet3D` draws this: the voxel stays the index (light, support, damage), the board draws nothing for it
			## A soft roof is a sheet: one plane, the underside of the voxel (the top of whatever holds it), whatever its neighbours.
			var sheet_plane := Vector2i(Dir.TOP, level - 1)
			if not planes.has(sheet_plane):
				planes[sheet_plane] = {}
			(planes[sheet_plane] as Dictionary)[Vector2i(x, y)] = material
			faces += 1
			continue
		var glass: bool = _material_glass[material]
		if glass and GLASS_RIM_ON and pane_of[claim] != 0:
			var rim: Array = _glass_rim_record(store, claim, cell, x, y, level, material, int(pane_of[claim]) - 1)
			if not rim.is_empty():
				rims.append(rim)
				faces += 1
				continue
		## R3D-6 item 4 — a DENTED voxel's carved side is a real recess, not a flat face.
		var dent_dir: int = -1
		if not glass and ((state[claim] >> 1) & 3) == Voxel.DamageState.DENTED:
			dent_dir = DENT_DIR_OF_CARVED_SIDE.get((state[claim] >> 4) & 7, -1)
		var decal_dirs: Array = []
		var decal_layers: Array = []
		if _decal_array != null and not glass:
			var damage: int = (state[claim] >> 1) & 3
			if damage == Voxel.DamageState.CRACKED or damage == Voxel.DamageState.DENTED:
				_decal_faces(store.material_ids[mat[claim]], damage, ((state[claim] >> 3) & 1) == 1,
					(state[claim] >> 4) & 7, store.aux[claim] & 15, decal_dirs, decal_layers, dirs)
		var fresh: int = _fresh_twin[material] if not glass and level >= _ground_level and material < _fresh_twin.size() else -1
		for dir: int in dirs:
			var n: int = cell + steps[dir]
			var into_hole: bool = false
			if occ[n] and (_sheet_claim.is_empty() or _sheet_claim[owner[n]] == 0):
				## Hidden by a neighbour, unless that neighbour is glass and this is not (a soft roof's voxel hides nothing: it is only a plane).
				if not (_material_glass[_store_material[mat[owner[n]]]] and not glass):
					continue
			elif fresh >= 0:
				## ROOF R-D9: the cell beside this face held a voxel that is gone (a destroyed claim still owns its cell) — the face
				## looks into a hole and is freshly broken material, unless what was there was glass (a pane's hole is not this wall's).
				## Director 2026-10-14: only a SHOT's hole is fresh; a blast's (its destroyed claim carries the blast bit) keeps the wall's own look.
				var o: int = owner[n]
				into_hole = o >= 0 and (state[o] & 1) == 0 and ((state[o] >> 3) & 1) == 0 and not _material_glass[_store_material[mat[o]]]
			var di: int = decal_dirs.find(dir)
			## ROOF R-D9: no bullet mark on a face inside a hole: seen through the opening it read as a black square (Director, 2026-10-12).
			if di != -1 and not into_hole:
				decals.append([dir, x, y, level, int(decal_layers[di]), dir == dent_dir])
			## ROOF R-D9: a dent on a face that looks into a hole (the second layer behind a shot's opening) is drawn flat and fresh: its
			## recess, seen through the opening, read as a black square (Director, 2026-10-12).
			if dir == dent_dir and not into_hole:
				dents.append([dir, x, y, level, material])
				faces += 1
				continue
			var plane_key: Vector2i
			var uv: Vector2i
			if dir == Dir.TOP:
				plane_key = Vector2i(dir, level)
				uv = Vector2i(x, y)
			elif dir == Dir.SE or dir == Dir.NW:
				plane_key = Vector2i(dir, x)
				uv = Vector2i(y, level)
			else:
				plane_key = Vector2i(dir, y)
				uv = Vector2i(x, level)
			if not planes.has(plane_key):
				planes[plane_key] = {}
			var face_material: int = fresh if into_hole else material
			if glass and pane_of[claim] != 0 and material < _glass_edge_twin.size() and _glass_edge_twin[material] >= 0 \
					and _is_pane_edge(dir, pane_of[claim] - 1):
				face_material = _glass_edge_twin[material]
			(planes[plane_key] as Dictionary)[uv] = face_material
			faces += 1
	return faces


## A pane voxel's face is an EDGE (the pane's thickness or its top) unless it faces along the pane's own normal: a pane on face
## NW / SE (`VoxelStore.pane`, Face NW 0, NE 1, SE 2, SW 3) shows its broad faces to Dir.NW / Dir.SE, one on NE / SW to Dir.NE / Dir.SW.
static func _is_pane_edge(dir: int, face: int) -> bool:
	if face == VoxelStore.PANE_HORIZONTAL - 1:
		return dir != Dir.TOP   ## ROOF R-D5: a skylight shows its broad face up; every side is its thickness
	if dir == Dir.TOP:
		return true
	var x_normal: bool = face == 0 or face == 2
	return x_normal != (dir == Dir.SE or dir == Dir.NW)


## G-D54 (Director, 2026-10-09): a glass voxel on the rim of a hole is drawn as a JAGGED PRISM, not a cube. `GLASS_RIM_ON = false`
## is the A/B (the cube, as before).
static var GLASS_RIM_ON: bool = true
const GLASS_RIM_INK_PATH: String = "res://ASSETS/materials/glass/fracture_glass_blast_fine_0.png"
## How deep a point bites into the voxel (fraction of the voxel), how many points an exposed side gets, how far the back outline is
## skewed from the front one ("a ponta torta na espessura") and how far an exposed corner is pulled in.
const RIM_DEEP: Vector2 = Vector2(0.12, 0.46)
const RIM_SHALLOW: Vector2 = Vector2(0.0, 0.08)
const RIM_POINTS: Vector2i = Vector2i(1, 2)
const RIM_SKEW_S: float = 0.06
const RIM_SKEW_D: float = 0.12
const RIM_CORNER: Vector2 = Vector2(0.45, 0.85)


## The rim record of a glass PANE voxel, or [] when it is not on a rim. A side of the pane's plane is EXPOSED when the cell beside it
## held a pane voxel that is gone (a destroyed glass claim still owns its cell: `occ` 0, `owner` set): a pane's natural end, next to
## air or a frame, stays straight. Record: [x, y, level, material, x_normal, exposed (4 bits), wall (4 bits), front, back], sides in
## the order r-min, l-max, r-max, l-min (r = the pane's run axis, l = the level; ROOF R-D5: a skylight's r is x and l is y,
## `PaneFrame`). The record carries the pane's `face` (a `Face`, or `PaneFrame.HORIZONTAL`) where it used to carry `x_normal`.
func _glass_rim_record(store: VoxelStore, claim: int, cell: int, x: int, y: int, level: int, material: int, face: int) -> Array:
	var horizontal: bool = face == PaneFrameRef.HORIZONTAL
	var r_step: int = PaneFrameRef.u_step(face, store)
	var l_step: int = PaneFrameRef.v_step(face, store)
	var t_step: int = PaneFrameRef.normal_step(face, store)
	var side_steps: PackedInt32Array = [-r_step, l_step, r_step, -l_step]
	var exposed: int = 0
	var wall: int = 0
	for side: int in range(4):
		var n: int = cell + side_steps[side]
		if n < 0 or n >= store.occ.size():
			continue
		if store.occ[n] != 0:
			continue
		var o: int = store.owner[n]
		if o >= 0 and store.pane[o] != 0 and (store.state[o] & 1) == 0:
			exposed |= 1 << side
			wall |= 1 << side
		elif side != 3 or horizontal:   ## a bare side draws its wall as the cube did (the cube never drew a bottom; a skylight's four sides all show)
			wall |= 1 << side
	if exposed == 0:
		return []
	var front: bool = cell + t_step < store.occ.size() and store.occ[cell + t_step] == 0
	var back: bool = cell - t_step >= 0 and store.occ[cell - t_step] == 0
	return [x, y, level, material, face, exposed, wall, front, back]


## One rim voxel as geometry: the jagged outline (front at the pane's +normal face, back at its -normal face, the back skewed), the two
## faces triangulated, and a wall along every side the record says to draw (on the material's edge twin). Returns the triangles / 2.
func _emit_glass_rim(rec: Array, surfaces: Dictionary) -> int:
	var x: int = rec[0]
	var y: int = rec[1]
	var level: int = rec[2]
	var material: int = rec[3]
	var face: int = rec[4]
	var horizontal: bool = face == PaneFrameRef.HORIZONTAL
	var x_normal: bool = face == 0 or face == 2
	var exposed: int = rec[5]
	var wall: int = rec[6]
	var rng := RandomNumberGenerator.new()
	rng.seed = FacadeSampler._fnv1a_hash("GLASSRIM:%d,%d,%d" % [x, y, level])
	## The square, counter-clockwise in (r, l): corners c0 (0,0) c1 (1,0) c2 (1,1) c3 (0,1); the segment after each corner runs along
	## side bottom (3), right (2), top (1), left (0).
	var corners: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	var corner_sides: Array = [[0, 3], [3, 2], [2, 1], [1, 0]]   ## the two sides that meet at each corner
	var run_side: PackedInt32Array = [3, 2, 1, 0]               ## the side the segment after corner i runs along
	var inward: Array[Vector2] = [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0)]   ## per corner i's segment
	var front := PackedVector2Array()
	var back := PackedVector2Array()
	var seg_side := PackedInt32Array()
	for i: int in range(4):
		var c: Vector2 = corners[i]
		var cf: Vector2 = c
		var cb: Vector2 = c
		if (exposed >> int(corner_sides[i][0])) & 1 and (exposed >> int(corner_sides[i][1])) & 1:
			var pull: float = rng.randf_range(RIM_CORNER.x, RIM_CORNER.y)
			cf = c + (Vector2(0.5, 0.5) - c) * pull
			cb = c + (Vector2(0.5, 0.5) - c) * clampf(pull + rng.randf_range(-0.15, 0.15), 0.0, 0.9)
		front.append(cf)
		back.append(cb)
		var side: int = run_side[i]
		seg_side.append(side)
		if not ((exposed >> side) & 1):
			continue
		var a: Vector2 = c
		var b: Vector2 = corners[(i + 1) % 4]
		var k: int = rng.randi_range(RIM_POINTS.x, RIM_POINTS.y)
		for j: int in range(k):
			var s: float = clampf((float(j) + 0.5 + rng.randf_range(-0.3, 0.3)) / float(k), 0.08, 0.92)
			var limit: float = minf(s, 1.0 - s) * 0.95
			var range_d: Vector2 = RIM_DEEP if j % 2 == 0 else RIM_SHALLOW
			var d: float = minf(rng.randf_range(range_d.x, range_d.y), limit)
			var sb: float = clampf(s + rng.randf_range(-RIM_SKEW_S, RIM_SKEW_S), 0.05, 0.95)
			var db: float = clampf(d + rng.randf_range(-RIM_SKEW_D, RIM_SKEW_D), 0.0, minf(sb, 1.0 - sb) * 0.95)
			front.append(a.lerp(b, s) + inward[i] * d)
			back.append(a.lerp(b, sb) + inward[i] * db)
			seg_side.append(side)
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var origin := Vector3(float(x), float(level) - float(_ground_level), float(y))
	## The rim's three axes: r (the run), l (the outline's "up") and t (the thickness, front = +t). A vertical pane: r along the run, l up
	## (the level), t its normal; a skylight (ROOF R-D5): r = x, l = y (world +Z), t = up.
	var axis_t: Vector3 = Vector3(0, 1, 0) if horizontal else (Vector3(1, 0, 0) if x_normal else Vector3(0, 0, 1))
	var axis_r: Vector3 = Vector3(1, 0, 0) if horizontal else (Vector3(0, 0, 1) if x_normal else Vector3(1, 0, 0))
	var axis_l: Vector3 = Vector3(0, 0, 1) if horizontal else Vector3(0, 1, 0)
	var to3 := func(p: Vector2, t: float) -> Vector3: return origin + axis_r * p.x + axis_l * p.y + axis_t * t
	if not surfaces.has(material):
		surfaces[material] = SurfaceData.new()
	var body: SurfaceData = surfaces[material]
	var tris: int = 0
	for pass_i: int in range(2):
		var on_front: bool = pass_i == 0
		if not bool(rec[7] if on_front else rec[8]):   ## `bool()`: a `not` on an untyped element, on the chunk merge's worker tasks (an untyped operand is Godot 4.6.1's self-patching `OPCODE_OPERATOR`; `VoxelLightField._lamp_term()` has the account)
			continue
		var poly: PackedVector2Array = front if on_front else back
		var t: float = 1.0 if on_front else 0.0
		var normal: Vector3 = axis_t if on_front else -axis_t
		var idx: PackedInt32Array = Geometry2D.triangulate_polygon(poly)
		if idx.is_empty():   ## never expected (the outline is simple by construction); a fan keeps the voxel drawn
			for j: int in range(1, poly.size() - 1):
				idx.append_array([0, j, j + 1])
		for j: int in range(0, idx.size(), 3):
			body.add_tri([to3.call(poly[idx[j]], t), to3.call(poly[idx[j + 1]], t), to3.call(poly[idx[j + 2]], t)], unit, normal, 1.0)
			tris += 1
	var edge_material: int = _glass_edge_twin[material] if material < _glass_edge_twin.size() and _glass_edge_twin[material] >= 0 \
		else material
	if not surfaces.has(edge_material):
		surfaces[edge_material] = SurfaceData.new()
	var edge: SurfaceData = surfaces[edge_material]
	var n: int = front.size()
	for j: int in range(n):
		if not ((wall >> seg_side[j]) & 1):
			continue
		var j2: int = (j + 1) % n
		var dir2: Vector2 = front[j2] - front[j]
		var out2 := Vector2(dir2.y, -dir2.x).normalized()   ## right of a counter-clockwise outline = outward
		var normal: Vector3 = axis_r * out2.x + axis_l * out2.y
		## A wall along an EXPOSED side is the break itself: it carries the crack's ink (the shader's rim branch), so the decal
		## needs no spill over the face beside it (Director, 2026-10-10). A wall along a bare side is the pane's own edge.
		var broken: bool = ((exposed >> seg_side[j]) & 1) == 1
		edge.add_tri([to3.call(front[j], 1.0), to3.call(front[j2], 1.0), to3.call(back[j2], 0.0)], unit, normal, 1.0, broken)
		edge.add_tri([to3.call(front[j], 1.0), to3.call(back[j2], 0.0), to3.call(back[j], 0.0)], unit, normal, 1.0, broken)
		tris += 2
	return int(ceil(float(tris) / 2.0))


## Greedy rectangles over one plane's faces: grow along u, then along v, while every
## cell carries the same material.
func _merge_plane(dir: int, plane: int, cells: Dictionary, surfaces: Dictionary) -> int:
	var keys: Array = cells.keys()
	keys.sort()
	var done: Dictionary = {}
	var quads: int = 0
	for start: Vector2i in keys:
		if done.has(start):
			continue
		var value: int = cells[start]
		var w: int = 1
		while int(cells.get(start + Vector2i(w, 0), -1)) == value and not done.has(start + Vector2i(w, 0)):
			w += 1
		var h: int = 1
		var grow: bool = true
		while grow:
			for i: int in range(w):
				var probe: Vector2i = start + Vector2i(i, h)
				if int(cells.get(probe, -1)) != value or done.has(probe):
					grow = false
					break
			if grow:
				h += 1
		for j: int in range(h):
			for i: int in range(w):
				done[start + Vector2i(i, j)] = true
		_emit_quad(dir, plane, start, w, h, value, surfaces)
		quads += 1
	return quads


## R3D-6 item 2 — the 2D glass dims a pane's CAPS, not its main face (`GLASS_DIM_TOP` 0.60 on the
## top, `GLASS_DIM_SIDE` 0.78 on the thickness), so a pane reads as one surface with an edge.
## A face is a cap when it is at most `GLASS_CAP_VOXELS` across the direction a pane is thin in:
## the top's short side, or a side face's width. The 2D atom knows its pane; the mesher only
## knows the merged quad, so this is a size test, and a glass FLOOR (both sides large) stays main.
const GLASS_CAP_VOXELS: int = 2


func _glass_plane_dim(dir: int, w: int, h: int) -> float:
	if dir == Dir.TOP:
		return VoxelBoard.GLASS_DIM_TOP if mini(w, h) <= GLASS_CAP_VOXELS else 1.0
	return VoxelBoard.GLASS_DIM_SIDE if w <= GLASS_CAP_VOXELS else 1.0


## Voxel.CarvedSide (a BASE-grid face) → the face it carved: LEFT is the SW face, RIGHT the SE face, FACE_NW the -x
## face, FACE_NE the -y face, TOP the top. BOTTOM (a roof's underside) is never seen from above and keeps the flat mesh.
const DENT_DIR_OF_CARVED_SIDE: Dictionary = {
	Voxel.CarvedSide.TOP: Dir.TOP, Voxel.CarvedSide.LEFT: Dir.SW, Voxel.CarvedSide.RIGHT: Dir.SE,
	Voxel.CarvedSide.FACE_NW: Dir.NW, Voxel.CarvedSide.FACE_NE: Dir.NE,
}
## The recess: a frame this wide is left on the face, and the floor of the pit sits this deep.
const DENT_MARGIN: float = 0.12
const DENT_DEPTH: float = 0.3
## The pit is a BOWL, not a box (R3D-LOOK L1, Director: "fica bem quadradinha a borda do buraco"): an octagon whose rim sits ON the
## face plane and whose floor is reached through intermediate rings, so the wall appears to have sunk. Each entry is (scale of the
## rim octagon about the voxel's centre, how far down it sits, as a fraction of DENT_DEPTH): a smoothstep profile, flat at the rim
## and at the floor, steepest between.
const DENT_RINGS: Array = [[1.0, 0.0], [0.78, 0.16], [0.55, 0.56], [0.34, 0.92]]
## How square the octagon's rim is: 2 is a circle, large is a square (a superellipse exponent).
const DENT_SQUARENESS: float = 3.0


## One DENTED voxel's carved face as geometry: the face plane around the pit (a fan out to the voxel's border), the bowl's
## rings, and its floor. Unmerged (a merged plane cannot hold a fractional depth) and never on glass. Returns the quads emitted.
func _emit_dent(dir: int, x: int, y: int, level: int, material: int, surfaces: Dictionary) -> int:
	if not surfaces.has(material):
		surfaces[material] = SurfaceData.new()
	var surface: SurfaceData = surfaces[material]
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var ly: float = float(level) - float(_ground_level)
	## Voxel-space origin, the face's normal, and the two tangents (u, v) of the face.
	var origin: Vector3 = Vector3(float(x), ly, float(y))
	var normal: Vector3 = DIR_NORMAL[dir]
	var tu: Vector3
	var tv: Vector3
	if dir == Dir.TOP:
		tu = Vector3(1, 0, 0)
		tv = Vector3(0, 0, 1)
	elif dir == Dir.SE or dir == Dir.NW:
		tu = Vector3(0, 0, 1)
		tv = Vector3(0, 1, 0)
	else:
		tu = Vector3(1, 0, 0)
		tv = Vector3(0, 1, 0)
	var face_at: Vector3 = origin + _face_offset(normal)  ## the voxel's corner on the carved face
	var half: float = 0.5 - DENT_MARGIN
	## The rim: eight points of a superellipse, the first at angle 0, so the four at 45 degrees ride the voxel's diagonals and the
	## fan to the border has a vertex on every corner.
	var rim: Array[Vector2] = []
	for k: int in range(8):
		var t: float = float(k) * TAU / 8.0
		var cu: float = cos(t)
		var cv: float = sin(t)
		rim.append(Vector2(signf(cu) * pow(absf(cu), 2.0 / DENT_SQUARENESS), signf(cv) * pow(absf(cv), 2.0 / DENT_SQUARENESS)) * half)
	var quads: int = 0
	# The face plane around the rim: rim[k], rim[k+1] to the border points on the same rays (the corners are the 45-degree rays').
	var border: Array[Vector2] = []
	for k: int in range(8):
		border.append(rim[k] * (0.5 / maxf(absf(rim[k].x), absf(rim[k].y))))
	for k: int in range(8):
		var n: int = (k + 1) % 8
		_dent_quad(surface, unit, [_dent_point(face_at, tu, tv, normal, rim[k], 0.0), _dent_point(face_at, tu, tv, normal, rim[n], 0.0),
			_dent_point(face_at, tu, tv, normal, border[n], 0.0), _dent_point(face_at, tu, tv, normal, border[k], 0.0)], normal, normal)
		quads += 1
	# The bowl: ring to ring, each quad with the normal of its own slope (the shader tones it by that normal).
	for r: int in range(DENT_RINGS.size() - 1):
		var s0: float = DENT_RINGS[r][0]
		var s1: float = DENT_RINGS[r + 1][0]
		var d0: float = DENT_DEPTH * float(DENT_RINGS[r][1])
		var d1: float = DENT_DEPTH * float(DENT_RINGS[r + 1][1])
		for k: int in range(8):
			var n: int = (k + 1) % 8
			## typed: `c[1] - c[0]` runs on the chunk merge's worker tasks (an untyped operand is Godot 4.6.1's self-patching `OPCODE_OPERATOR`; `VoxelLightField._lamp_term()` has the account)
			var c: Array[Vector3] = [_dent_point(face_at, tu, tv, normal, rim[k] * s0, d0), _dent_point(face_at, tu, tv, normal, rim[n] * s0, d0),
				_dent_point(face_at, tu, tv, normal, rim[n] * s1, d1), _dent_point(face_at, tu, tv, normal, rim[k] * s1, d1)]
			var slope: Vector3 = (c[1] - c[0]).cross(c[3] - c[0])
			if slope.dot(normal) < 0.0:
				slope = -slope
			_dent_quad(surface, unit, c, slope.normalized(), normal)
			quads += 1
	# The floor: the innermost ring, as a fan of quads around the centre.
	var fs: float = DENT_RINGS[DENT_RINGS.size() - 1][0]
	var fd: float = DENT_DEPTH * float(DENT_RINGS[DENT_RINGS.size() - 1][1])
	var centre: Vector3 = _dent_point(face_at, tu, tv, normal, Vector2.ZERO, fd)
	for k: int in range(0, 8, 2):
		_dent_quad(surface, unit, [centre, _dent_point(face_at, tu, tv, normal, rim[k] * fs, fd),
			_dent_point(face_at, tu, tv, normal, rim[(k + 1) % 8] * fs, fd), _dent_point(face_at, tu, tv, normal, rim[(k + 2) % 8] * fs, fd)], normal, normal)
		quads += 1
	return quads


## A point of the pit: `offset` from the voxel face's centre along the face's tangents, `depth` voxels into the wall.
func _dent_point(face_at: Vector3, tu: Vector3, tv: Vector3, normal: Vector3, offset: Vector2, depth: float) -> Vector3:
	return face_at + tu * (0.5 + offset.x) + tv * (0.5 + offset.y) - normal * depth


## Where a face's plane sits from the voxel's min corner: one voxel along a positive normal, on the corner for a negative one.
static func _face_offset(normal: Vector3) -> Vector3:
	return Vector3(maxf(normal.x, 0.0), maxf(normal.y, 0.0), maxf(normal.z, 0.0))


## A quad wound so its front faces `normal` (Godot's front face is clockwise seen from the normal side, cross . normal < 0,
## as `_emit_quad()` winds; it matters since the board is `cull_back`), with the facade UVs of the axis it faces.
func _dent_quad(surface: SurfaceData, unit: float, corners: Array, normal: Vector3, uv_normal: Vector3) -> void:
	var c: Array[Vector3] = []
	c.assign(corners)
	if (c[1] - c[0]).cross(c[2] - c[0]).dot(normal) > 0.0:
		c = [c[0], c[3], c[2], c[1]]
	var uvs: Array[Vector2] = []
	var ax: Vector3 = uv_normal.abs()
	for p: Vector3 in c:
		var uv: Vector2
		if ax.y > 0.5:
			uv = Vector2(p.x, p.z)
		elif ax.x > 0.5:
			uv = Vector2(p.z, -p.y)
		else:
			uv = Vector2(p.x, -p.y)
		uvs.append(uv / FACADE_SPAN_VOXELS)
	surface.add_quad(c, unit, normal, uvs, -1.0)


## Which faces of a damaged voxel carry which decal (the table the 2D board's `_decal_material()` held, as
## faces): a blast's CRACKED mark covers all three visible faces of a crack-capable material; a
## bullet's mark is the ONE lateral face it struck; a DENTED voxel marks its carved face. LEFT is the
## SW face and RIGHT the SE face in view N. The variant is the one chosen at damage time.
func _decal_faces(material_id: String, damage: int, blast: bool, carved: int, variant: int,
		out_dirs: Array, out_layers: Array, dirs: Array) -> void:
	var v: int = posmod(variant, VoxelBoard.IMPACT_DECAL_VARIANTS)
	var base: String = material_id
	var carved_dir: int = int(DENT_DIR_OF_CARVED_SIDE.get(carved, -1))
	if not VoxelBoard.IMPACT_DECAL_MATERIALS.has(base):
		if damage == Voxel.DamageState.DENTED and blast and carved_dir == Dir.TOP:
			base = VoxelBoard.IMPACT_FLOOR_MATERIAL
		else:
			return
	if damage == Voxel.DamageState.CRACKED:
		if blast:
			var layer: int = int(_decal_layer.get("crack|%s|%d" % [base, v], -1))
			if layer != -1:
				for dir: int in dirs:
					out_dirs.append(dir)
					out_layers.append(layer)
		elif carved_dir == Dir.SW or carved_dir == Dir.SE or carved_dir == Dir.NW or carved_dir == Dir.NE:
			var bullet: int = int(_decal_layer.get("bullet|%s|%d" % [base, v], -1))
			if bullet != -1:
				out_dirs.append(carved_dir)
				out_layers.append(bullet)
	elif carved_dir != -1:
		var family: String = "dent" if blast else "bullet"
		if not blast and carved_dir == Dir.TOP:
			return
		var layer: int = int(_decal_layer.get("%s|%s|%d" % [family, base, v], -1))
		if layer != -1:
			out_dirs.append(carved_dir)
			out_layers.append(layer)


## One decal quad: over the whole face, or over the pit floor when the face is a DENTED recess.
func _emit_decal(dir: int, x: int, y: int, level: int, layer: int, on_recess: bool,
		surfaces: Dictionary) -> void:
	if _decal_material_index < 0:
		return
	if not surfaces.has(_decal_material_index):
		surfaces[_decal_material_index] = SurfaceData.new()
	var surface: SurfaceData = surfaces[_decal_material_index]
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var origin: Vector3 = Vector3(float(x), float(level) - float(_ground_level), float(y))
	var normal: Vector3 = DIR_NORMAL[dir]
	var tu: Vector3 = Vector3(0, 0, 1) if (dir == Dir.SE or dir == Dir.NW) else Vector3(1, 0, 0)
	var tv: Vector3 = Vector3(0, 0, 1) if dir == Dir.TOP else Vector3(0, 1, 0)
	var lo: float = DENT_MARGIN if on_recess else 0.0
	var hi: float = 1.0 - lo
	var depth: float = (DENT_DEPTH * float(DENT_RINGS[1][1]) - DECAL_LIFT_VOXELS) if on_recess else -DECAL_LIFT_VOXELS
	var at: Vector3 = origin + _face_offset(normal) - normal * depth
	var corners: Array[Vector3] = [at + tu * lo + tv * lo, at + tu * hi + tv * lo,
		at + tu * hi + tv * hi, at + tu * lo + tv * hi]
	var uvs: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	if dir == Dir.TOP:
		uvs = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	if (corners[1] - corners[0]).cross(corners[2] - corners[0]).dot(normal) > 0.0:
		corners = [corners[0], corners[3], corners[2], corners[1]]
		uvs = [uvs[0], uvs[3], uvs[2], uvs[1]]
	surface.add_quad(corners, unit, normal, uvs, float(layer) / 255.0, dir == Dir.TOP)


func _emit_quad(dir: int, plane: int, start: Vector2i, w: int, h: int, material: int,
		surfaces: Dictionary) -> void:
	if not surfaces.has(material):
		surfaces[material] = SurfaceData.new()
	var surface: SurfaceData = surfaces[material]
	var unit: float = 1.0 / float(GeometryCoords.VOXELS_PER_UNIT_AXIS)
	var ground: float = float(_ground_level)
	## Corners in voxel units (x, level above ground, grid y), wound like DIAG-20's
	## spike, whose captures showed all three face kinds.
	var corners: Array[Vector3] = []
	if dir == Dir.TOP:
		var y: float = float(plane) + 1.0 - ground
		var x0: float = float(start.x)
		var x1: float = float(start.x + w)
		var z0: float = float(start.y)
		var z1: float = float(start.y + h)
		corners = [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]
	elif dir == Dir.SE or dir == Dir.NW:
		var x: float = float(plane) + (1.0 if dir == Dir.SE else 0.0)
		var z0: float = float(start.x)
		var z1: float = float(start.x + w)
		var y0: float = float(start.y) - ground
		var y1: float = float(start.y + h) - ground
		corners = [Vector3(x, y0, z0), Vector3(x, y0, z1), Vector3(x, y1, z1), Vector3(x, y1, z0)]
	else:
		var z: float = float(plane) + (1.0 if dir == Dir.SW else 0.0)
		var x0: float = float(start.x)
		var x1: float = float(start.x + w)
		var y0: float = float(start.y) - ground
		var y1: float = float(start.y + h) - ground
		corners = [Vector3(x0, y0, z), Vector3(x0, y1, z), Vector3(x1, y1, z), Vector3(x1, y0, z)]
	## The corners above are wound for a +x / +z normal; a face on the OTHER side of its voxel (-x, -z) is the same quad
	## reversed, or a `cull_back` material (glass) draws its back and loses it.
	if dir == Dir.NW or dir == Dir.NE:
		corners.reverse()
	var face_uvs: Array[Vector2] = []
	for corner: Vector3 in corners:
		var uv: Vector2
		if dir == Dir.TOP:
			uv = Vector2(corner.x, corner.z)
		elif dir == Dir.SE or dir == Dir.NW:
			uv = Vector2(corner.z, -corner.y)
		else:
			uv = Vector2(corner.x, -corner.y)
		face_uvs.append(uv / FACADE_SPAN_VOXELS)
	surface.add_quad(corners, unit, DIR_NORMAL[dir], face_uvs,
		_glass_plane_dim(dir, w, h) if _material_glass[material] else -1.0)


# ── look ──────────────────────────────────────────────────────────────────────

func _make_material(material_id: String) -> ShaderMaterial:
	if material_id == DECAL_MATERIAL_ID:
		var decal_material := ShaderMaterial.new()
		decal_material.shader = BoardLook.shared_shader(DECAL_SHADER)
		decal_material.set_shader_parameter("decals", _decal_array)
		decal_material.set_shader_parameter("bullet_layers", float(_bullet_layer_count))
		decal_material.set_shader_parameter("bullet_alpha_gain", BULLET_DECAL_ALPHA_GAIN)
		decal_material.set_shader_parameter("bullet_darken", BULLET_DECAL_DARKEN)
		return decal_material
	var shader_material := ShaderMaterial.new()
	var definition = Registries.get_material_registry().get_material(material_id)
	var colour: Color = definition.base_color if definition != null else Color(0.6, 0.6, 0.6)
	## R3D-SURFACES — this map's own colour for the material (`material_tints`, a target albedo): the surface reads as that colour.
	var tints: Dictionary = _room.call("material_tints") if _room != null and _room.has_method("material_tints") else {}
	if definition != null and tints.has(material_id):
		colour = definition.base_color_for_albedo(tints[material_id])
	if GlassMaterials.is_glass(material_id):
		return _make_glass_material(material_id)
	shader_material.shader = BoardLook.shared_shader(OPAQUE_SHADER)
	shader_material.set_shader_parameter("base_color", Vector3(colour.r, colour.g, colour.b))
	var facade_tex: Texture2D = material_facade_texture(material_id)
	if facade_tex != null:
		shader_material.set_shader_parameter("facade", facade_tex)
		shader_material.set_shader_parameter("has_facade", 1.0)
	## R3D-SURFACES S1 — a material declares its surface per ROLE of an upward face (`MaterialDef.surface_floor` /
	## `surface_roof`: "photo" or "facade"); a wall is a facade always. "photo" reads the `slab_<id>` plane, and a plane that
	## does not resolve leaves the role on the flat / facade look with one warning (`material_tree_selftest` fails it earlier).
	var floor_photo: bool = definition != null and definition.surface_floor == "photo"
	var roof_photo: bool = definition != null and definition.surface_roof == "photo"
	if floor_photo or roof_photo:
		var surface_tex: Texture2D = material_surface_texture(material_id)
		if surface_tex != null:
			shader_material.set_shader_parameter("surface_tex", surface_tex)
			shader_material.set_shader_parameter("has_surface_floor", 1.0 if floor_photo else 0.0)
			shader_material.set_shader_parameter("has_surface_roof", 1.0 if roof_photo else 0.0)
			var macro: ImageTexture = _get_surface_macro_tex()
			if macro != null:
				shader_material.set_shader_parameter("surface_macro", macro)
		else:
			push_warning("[Board3DLive] material %s declares a photographic surface but slab_%s does not resolve: flat look" % [material_id, material_id])
	return shader_material


## A material's grayscale facade as a texture (mipmapped), built ONCE per board and shared by everything that draws that material:
## its walls, floors and roofs, the props made of it and their voxel fragments. Null when the material has none (a flat one).
## Q5 (2026-10-09): built ONCE PER RUN and shared by every board after it (static), like the decal catalogue: a facade is the same
## art for every map, and resolving + converting + mipmapping them was ~230 ms of every segment load on the Moto. A facade costs
## ~0.67 MiB (L8 + mipmaps), so a run holds the facades of every material it has met.
static var _facade_textures: Dictionary = {}
var _t_tex_resolve: int = 0  ## Q5 load split: facade / surface resolve, then convert + mipmaps + upload
var _t_tex_build: int = 0


func material_facade_texture(material_id: String) -> Texture2D:
	## A colour variant (`MaterialDef.facade_from`) wears its pattern material's facade, loaded once for all of them.
	var definition = Registries.get_material_registry().get_material(material_id)
	if definition != null and definition.facade_from != "":
		material_id = definition.facade_from
	if _facade_textures.has(material_id):
		return _facade_textures[material_id]
	var tex: Texture2D = null
	var tf0: int = Time.get_ticks_usec()
	var resolved = TextureResolver.new().resolve("facade_%s" % material_id, material_id)
	var tf1: int = Time.get_ticks_usec()
	_t_tex_resolve += tf1 - tf0
	if resolved != null and resolved.image != null:
		var image: Image = (resolved.image as Image).duplicate()
		## PERFORMANCE_BUDGET PB-6 (2026-10-08): a facade is grayscale (B2) and every shader that samples it reads `.r` only
		## (the board's opaque shader, `prop_mesh3d`), so it is stored as L8: one byte a texel instead of four, the same value
		## sampled. 2.67 -> 0.67 MiB per facade with mipmaps. A facade file's alpha is dropped: no sampler reads it (a shader
		## that starts to read `.a` or `.g` of `facade` must change this line first).
		image.convert(Image.FORMAT_L8)
		image.generate_mipmaps()
		tex = ImageTexture.create_from_image(image)
	_t_tex_build += Time.get_ticks_usec() - tf1
	_facade_textures[material_id] = tex
	return tex


## A material's photographic surface plane (`slab_<id>`, mipmapped), built ONCE per board and shared by the material's own faces and by
## the ground transitions that borrow it (R3D-SURFACES): one VRAM copy per photo. Null when it does not resolve.
static var _surface_textures: Dictionary = {}  ## per run (Q5), as `_facade_textures`


func material_surface_texture(material_id: String) -> Texture2D:
	if _surface_textures.has(material_id):
		return _surface_textures[material_id]
	var tex: Texture2D = null
	var tf0: int = Time.get_ticks_usec()
	var resolved = TextureResolver.new().resolve("slab_%s" % material_id, material_id)
	var tf1: int = Time.get_ticks_usec()
	_t_tex_resolve += tf1 - tf0
	if resolved != null and resolved.image != null:
		var image: Image = (resolved.image as Image).duplicate()
		image.generate_mipmaps()
		tex = ImageTexture.create_from_image(image)
	_t_tex_build += Time.get_ticks_usec() - tf1
	_surface_textures[material_id] = tex
	return tex


## The shared macro modulation map (see `_get_surface_macro_tex`), for the ground transitions' own material.
func surface_macro_texture() -> Texture2D:
	return _get_surface_macro_tex()


## R3D-SURFACES — resolves `ASSETS/materials/_generic/macro_ground.png` once (`_generic` is where the decal
## art already shares assets across materials) and caches the failure too, so a missing file is one warning
## per board build, not one per organic-ground material.
func _get_surface_macro_tex() -> ImageTexture:
	if _surface_macro_tex != null or _surface_macro_tried:
		return _surface_macro_tex
	_surface_macro_tried = true
	var resolved = TextureResolver.new().resolve("macro_ground", "_generic")
	if resolved != null and resolved.image != null:
		var image: Image = (resolved.image as Image).duplicate()
		image.generate_mipmaps()
		_surface_macro_tex = ImageTexture.create_from_image(image)
	return _surface_macro_tex


const GLASS_SHEEN_PATH: String = "res://ASSETS/materials/glass/glass_sheen.png"


## R3D-6 item 2 — the glass look (one pass since 2026-10-09; see `glass_pane3d.gdshader`).
func _make_glass_material(material_id: String) -> ShaderMaterial:
	var tint: Color = GlassMaterials.pane_tint(material_id)
	var shader_material := ShaderMaterial.new()
	## PB-2 (Director, 2026-10-09): the pane is drawn WITHOUT a screen read, a multiply pass and an add pass
	## (`glass_pane3d_mul` + its next_pass `glass_pane3d_add`). The screen-reading original cost ~250-295 MiB of driver memory on
	## the Galaxy A16 just by existing; the Director judged it the better look and adopted this one for the memory.
	## 2026-10-09 (Director): ONE premultiplied-alpha pass (`glass_pane3d`), the frosted white with a light cover over what is
	## behind and the reflection from `glass_sheen.png`. PB-2's two passes (multiply + add as its next_pass) had no order between
	## them and drew a pane blue or white per chunk and per boot.
	shader_material.shader = load("res://godot/shaders/glass_pane3d.gdshader") as Shader
	shader_material.set_shader_parameter("glass_tint", Vector3(tint.r, tint.g, tint.b))
	var sheen: Texture2D = load(GLASS_SHEEN_PATH) as Texture2D if ResourceLoader.exists(GLASS_SHEEN_PATH) else null
	if sheen == null:
		push_error("[Board3DLive] %s did not load (run tools/persistent/gen_glass_sheen.py and import it): panes draw with no reflection" % GLASS_SHEEN_PATH)
	else:
		shader_material.set_shader_parameter("glass_sheen_tex", sheen)
	return shader_material


## PERFORMANCE_BUDGET PB-6 (2026-10-09): ONE invisible depth-reading quad on the camera, so the Mobile renderer draws the
## transparent pass in a render pass of its own instead of merged into the opaque one as a subpass. Measured on the Moto g04s
## (Mali-G57 MP1, uncapped, idle): SEG_BASE 36.0 -> 27.8 ms of GPU per frame, PLAYGROUND 26.3 -> 18.3, no pixel moves. Any drawn
## material that reads the screen or the depth buffer turns the merge off; the screen-reading glass pane did it by accident until
## PB-2 replaced it (that is the +6.3 ms "regression" of 2026-10-09). The DEPTH read is the cheap trigger: a screen read costs
## ~260 MiB of driver memory on the Galaxy A16 and read 29.8 ms here against the depth read's 27.8; the depth read measured free on
## the Galaxy in PB-2 (GUARD_REVEAL). `PASS_SPLIT=0` removes it (the A/B). The quad sits inside the near plane's frustum, draws
## nothing (alpha 0, no depth test or write) and is never culled.
func _add_pass_split() -> void:
	var room: Node = get_parent()
	if room != null and room.has_method("_dev_flag") and str(room.call("_dev_flag", "PASS_SPLIT", "1")) == "0":
		print("[BOARD3D] PASS_SPLIT=0 — transparent pass merged into the opaque one (the A/B control)")
		return
	var quad := QuadMesh.new()
	quad.size = Vector2(0.01, 0.01)
	var shader := Shader.new()
	shader.code = "shader_type spatial;\nrender_mode unshaded, depth_draw_never, depth_test_disabled, cull_disabled;\n" \
		+ "uniform sampler2D depth_tex : hint_depth_texture;\n" \
		+ "void fragment() { ALBEDO = vec3(texture(depth_tex, SCREEN_UV).r); ALPHA = 0.0; }\n"
	var material := ShaderMaterial.new()
	material.shader = shader
	var split := MeshInstance3D.new()
	split.name = "PassSplit"
	split.mesh = quad
	split.material_override = material
	split.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	split.extra_cull_margin = 16384.0
	split.position = Vector3(0.0, 0.0, -1.0)
	_camera.add_child(split)


func _make_camera() -> void:
	_camera = Camera3D.new()
	_camera.name = "Board3DCamera"
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	## D26's 30° down / 45° around — the angle every character bake is taken at — plus the view's quarter turns.
	_camera.rotation_degrees = Vector3(-30.0, 45.0 + float(VIEW_YAW_DEG[_view]), 0.0)
	_camera.near = 0.05
	_camera.far = 500.0
	add_child(_camera)
	_camera.make_current()
	_add_pass_split()
	_measure_ground_map()


## The 2D ground plane as an affine map of GU centres, measured from Room itself. It is the N lattice and stays so under
## every view: the world is ONE grid in base coordinates, a view is only the camera's yaw (R3D-ROT), so whatever is still
## placed through this map (billboards, lifted ground overlays) lands on the same world point from every side.
func _measure_ground_map() -> void:
	_origin_2d = _cell_to_world.call(Vector2i.ZERO)
	var ex: Vector2 = Vector2(_cell_to_world.call(Vector2i(1, 0))) - _origin_2d
	var ez: Vector2 = Vector2(_cell_to_world.call(Vector2i(0, 1))) - _origin_2d
	_to_gu = Transform2D(ex, ez, Vector2.ZERO).affine_inverse()
	## One GU step along grid x crosses cos(45°) camera units horizontally.
	_px_per_unit = absf(ex.x) / cos(deg_to_rad(45.0))


## R3D-ROT — turn the board to `direction` ("N"/"E"/"S"/"W"): the camera yaws a quarter turn per view and the shaders learn
## which face is which screen side. Nothing is re-meshed: every face was meshed at build (`ALL_DIRS`), the GPU culls the ones
## turned away. The world, the store, the mesh and the 2D -> ground map never change.
func set_view(direction: String) -> void:
	if not VIEW_YAW_DEG.has(direction) or direction == _view:
		return
	_view = direction
	if _camera != null:
		_camera.rotation_degrees = Vector3(-30.0, 45.0 + float(VIEW_YAW_DEG[_view]), 0.0)
		if not is_nan(capture_yaw):
			_camera.rotation_degrees.y = 45.0 + capture_yaw   ## a rail's orbit switched the logical view mid-turn: keep its yaw
	var slots: Vector2i = VIEW_FACE_SLOTS[direction]
	var swap: bool = slots.x == 2
	for i: int in range(_shader_materials.size()):
		var m: ShaderMaterial = _shader_materials[i]
		if _material_glass[i]:
			## The glass shader keeps its own tones: the x-facing face is `face_se` and the z-facing `face_sw`, so a view
			## that turns them over swaps the two, and the sheen / frost flow along the turned ground axes.
			## Screen pixels per world unit along +x and +z, from the camera itself (flat ground, so its right/down axes).
			var yaw: float = deg_to_rad(float(VIEW_YAW_DEG[_view]))
			var gx := Vector2(cos(yaw), sin(yaw))
			var gz := Vector2(-sin(yaw), cos(yaw))
			## The add pass (next_pass) takes the same view terms.
			var pane: ShaderMaterial = m
			while pane != null:
				pane.set_shader_parameter("face_se", 0.966 if swap else 0.982)
				pane.set_shader_parameter("face_sw", 0.982 if swap else 0.966)
				pane.set_shader_parameter("px_per_gu_x", Vector2(112.0 * (gx.x - gx.y), 64.0 * (gx.x + gx.y)))
				pane.set_shader_parameter("px_per_gu_z", Vector2(112.0 * (gz.x - gz.y), 64.0 * (gz.x + gz.y)))
				pane = pane.next_pass as ShaderMaterial
		else:
			m.set_shader_parameter("face_x_slot", slots.x)
			m.set_shader_parameter("face_z_slot", slots.y)
	if _room != null:
		on_occlusion(_room._occlusion_set)
	view_changed.emit(direction)
