shader_type spatial;
// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D) — the shell's GHOST: the same dither at `ghost_density` of the main pass's density,
// over everything (no depth test) and under the main pass. Where the shell is in view the main pass covers it (the same Bayer cells
// at a higher density); where a wall hides the shell, only the ghost's sparse cells remain. The body is
// `aim_dome3d_shell.gdshaderinc`.
render_mode unshaded, cull_back, depth_draw_never, depth_test_disabled, blend_mix;
#define AIM_DOME_GHOST
#include "res://godot/shaders/aim_dome3d_shell.gdshaderinc"
