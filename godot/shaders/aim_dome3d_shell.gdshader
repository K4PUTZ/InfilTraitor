shader_type spatial;
// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D) — the dome's shell, DEPTH-TESTED: it stands in the world, so a wall in front of it
// hides it (the ghost pass, `aim_dome3d_shell_ghost`, keeps a sparse copy in view). The body is `aim_dome3d_shell.gdshaderinc`.
render_mode unshaded, cull_back, depth_draw_never, blend_mix;
#include "res://godot/shaders/aim_dome3d_shell.gdshaderinc"
