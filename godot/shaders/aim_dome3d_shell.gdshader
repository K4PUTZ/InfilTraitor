shader_type spatial;
// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D) — the dome's shell, DEPTH-TESTED: it stands in the world, so a wall in front of it
// hides it (the ghost pass, `aim_dome3d_shell_ghost`, keeps a sparse copy in view). Both faces: the marks live on the outside, the
// lat/long grid (`shell_grid`) on both, drawn in this pass since 2026-11-29 instead of a pass of its own. The body is
// `aim_dome3d_shell.gdshaderinc`.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
#include "res://godot/shaders/aim_dome3d_shell.gdshaderinc"
