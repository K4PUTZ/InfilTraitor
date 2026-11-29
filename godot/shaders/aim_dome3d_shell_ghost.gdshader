shader_type spatial;
// AIM-DOME-3D PROTOTYPE (dev flag AIM_DOME_3D) — the shell's GHOST: the same pattern at `ghost_density` of the main pass's density,
// drawn ONLY where something stands in front of the shell (`depth_test_inverted`, Godot 4.5+): a dome behind a wall is never lost,
// and where the shell is in view the main pass draws it alone. Like any x-ray, it also shows on an actor standing in front of the
// shell. The body is `aim_dome3d_shell.gdshaderinc`.
render_mode unshaded, cull_back, depth_draw_never, depth_test_inverted, blend_mix;
#define AIM_DOME_GHOST
#include "res://godot/shaders/aim_dome3d_shell.gdshaderinc"
