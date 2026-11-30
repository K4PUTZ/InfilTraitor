// AIM-DOME-3D — the walls that SECTION the grenade aim dome, in one place. Every pass of the dome reads it through
// `aim_dome3d.gdshaderinc`; the 3D dome PROTOTYPE (dev flag AIM_DOME_3D, 2026-11-29) also reads it from the board's own faces
// (`aim_dome3d_world.gdshaderinc`), so the shell, the floor and the walls inside the bubble are cut by the same ray test.
//
// SPACE: a point relative to the dome's floor centre in GU, x = grid x, z = grid y, y = up in storeys (1 storey == 1 GU,
// `GeometryCoords.LEVELS_PER_STOREY == VOXELS_PER_UNIT_AXIS`). The walls arrive in the same space as `seg_a` / `seg_z`, the
// packed records `AimBubbleOverlay._nearby_wall_segments()` builds.
#ifndef AIM_DOME3D_WALLS
#define AIM_DOME3D_WALLS
const int MAX_SEGMENTS = 32;
uniform float radius = 2.0;
uniform int seg_count = 0;
uniform vec4 seg_a[MAX_SEGMENTS];  // (1 = the wall separates cells along x, plane offset, span min, span max)
uniform vec2 seg_z[MAX_SEGMENTS];  // (bottom, top) of the wall, storeys above the floor

// Distance along the unit direction `dir` to the nearest wall that ray really hits (its span AND its height range:
// a parapet cuts only the low part); a huge number when none. `AimBubbleOverlay._wall_hit_distance()`, per fragment.
float wall_hit(vec3 dir) {
	float best = 1e9;
	// One reciprocal per axis, not a division per wall: this loop runs per pixel and is the dome's dearest line (Moto, 2026-11-29).
	float inv_x = abs(dir.x) < 0.0001 ? 0.0 : 1.0 / dir.x;
	float inv_z = abs(dir.z) < 0.0001 ? 0.0 : 1.0 / dir.z;
	for (int i = 0; i < MAX_SEGMENTS; i++) {
		if (i >= seg_count) {
			break;
		}
		vec4 a = seg_a[i];
		bool axis_x = a.x > 0.5;
		float inv = axis_x ? inv_x : inv_z;
		if (inv == 0.0) {
			continue;
		}
		float t = a.y * inv;
		if (t <= 0.0 || t >= best) {
			continue;
		}
		float along = (axis_x ? dir.z : dir.x) * t;
		float up = dir.y * t;
		if (along >= a.z && along <= a.w && up >= seg_z[i].x && up <= seg_z[i].y) {
			best = t;
		}
	}
	return best;
}

// Is `p` on the dome's real volume, or does a nearer wall stop the ray from the centre first?
bool dome_reaches(vec3 p) {
	float d = length(p);
	if (d <= 0.0001) {
		return true;
	}
	return wall_hit(p / d) >= d - 0.001;
}
#endif
