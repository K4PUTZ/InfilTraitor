// AIM-DOME-3D (2026-10-09) — what every pass of the grenade aim dome shares (`AimBubbleOverlay`).
//
// SPACE: `v_p` is the fragment's position relative to the dome's floor centre in GU, x = grid x, z = grid y, y = up in
// storeys (1 storey == 1 GU, `GeometryCoords.LEVELS_PER_STOREY == VOXELS_PER_UNIT_AXIS`). The walls arrive in the same
// space as `seg_a` / `seg_z`, the packed records `AimBubbleOverlay._nearby_wall_segments()` builds.
//
// LINES are measured in SCREEN pixels, as the 2D polylines were: a line is the zero set of a field `f`, and
// |f| / |∇f| (screen-space derivatives) is the fragment's distance to it in pixels. The 2D widths were canvas pixels at
// 2D zoom 1, i.e. `width / px_per_unit` world units; `px_per_world()` turns that into render-target pixels.
//
// The walls (`radius`, `seg_*`, `wall_hit()`, `dome_reaches()`) live in `aim_dome3d_walls.gdshaderinc` since 2026-11-29, where the
// 3D dome prototype's world tint reads them too.
#include "res://godot/shaders/aim_dome3d_walls.gdshaderinc"
uniform vec3 dome_color = vec3(1.0, 0.66, 0.30);  // display value, decoded to linear once
uniform float px_per_unit_2d = 112.0;
// Model space to GU: the shell and the floor disc are unit meshes scaled by the radius here; the wall patches are built in GU.
uniform float vertex_scale = 1.0;

// Every pass's vertex() sets it: `v_p = VERTEX * vertex_scale;`.
varying vec3 v_p;

vec3 dome_linear() {
	return mix(pow((dome_color + 0.055) / 1.055, vec3(2.4)), dome_color / 12.92, lessThan(dome_color, vec3(0.04045)));
}

// Render-target pixels per world unit, orthographic camera (`KEEP_HEIGHT`: |PROJECTION_MATRIX[1][1]| = 2 / size; the sign
// is the API's y flip).
float px_per_world(mat4 proj, vec2 viewport) {
	return viewport.y * abs(proj[1][1]) * 0.5;
}

// Coverage of a line `width_2d` canvas pixels wide centred on the zero set of `f`.
float line_cov(float f, float width_px) {
	float g = length(vec2(dFdx(f), dFdy(f)));
	float d = abs(f) / max(g, 1e-6);
	return 1.0 - smoothstep(width_px * 0.5 - 0.6, width_px * 0.5 + 0.6, d);
}

// Coverage of a band `width_px` wide INSIDE a boundary where `f` falls to 0 (an outline drawn on the shape's own side).
float edge_cov(float f, float width_px) {
	float g = length(vec2(dFdx(f), dFdy(f)));
	float d = f / max(g, 1e-6);
	return 1.0 - smoothstep(width_px - 0.6, width_px + 0.6, d);
}

// Paints `over` (alpha) over `under`: everything here is one hue, so only the alpha composites.
float over_alpha(float under, float over) {
	return under + over * (1.0 - under);
}
