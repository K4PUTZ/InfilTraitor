shader_type spatial;
// The grenade aim dome's shell (AIM-DOME-3D), DEPTH-TESTED: it stands in the world, so a wall in front of it hides it (the ghost
// pass, `aim_dome3d_shell_ghost`, keeps a sparse copy in view). Both faces: the LEDs live on the outside, the lat/long grid on both.
// The body is `aim_dome3d_shell.gdshaderinc`.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
#include "res://godot/shaders/aim_dome3d_shell.gdshaderinc"
