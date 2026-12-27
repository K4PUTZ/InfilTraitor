# 2026-12-26 — Behind a tall cover with the pistol: pressed to it, round its end, back

**Rulings (Director, on his four sheets).** Pressed to the wall while he waits, at the sheets' distance and turned to the edge only to look or to shoot, a short step between the two. He takes the pose by
himself as he stops beside a cover, in black or in a fight only. Order of work: `MOVEMENT` §11.10.

**Built (the first of the order: the corner standing with the pistol, its shot, and the full cover).**
- `godot/scripts/geometry/actor_cover_stance3d.gd` (`ActorCoverStance3D`): a layer over whatever he holds, no clip and no pose file, both figures from the same numbers. Three places, stand / pressed / out,
  and the passages between them with the feet planted but for the one that steps. Pressed, the gun waits by his face with the muzzle up; it goes up to his eye only once past the wall.
- `godot/scripts/world/controllers/agent_cover_controller.gd` (`Room.agent_cover`): which wall, which end, and when he comes out (`shot_plan`). A target from 15 degrees on the wall's own side to 45 on the
  open one is shot from its end; any other makes him leave the wall. The guards he does not see change nothing in how he stands.
- The round leaves from the GU past the end he leans out at (`shot_cell`), or it would hit the wall he hides behind.
- `Agent.take_cover` / `leave_cover`: he comes off the wall facing the way his next order goes, and sets off once he is off it.
- `cover_stance_selftest`: no joint jumps in any passage, a change of mind undoes the same steps, feet behind the wall's end and gun past it, both figures, both ends; and the controller's rules.
- `COVER_LAB` takes `cover_corner_right`, `cover_corner_left`.

**Traps.**
- A POI off the 1/8 grid keeps a map from loading, and `capture.py` waits 180 s for it: run `map_lint.py` after editing a map (`CAPTURE_START_TIMEOUT_S` shortens the wait).
- A scenario's `wait` does not wait for a move to end: a `draw` sent while he still runs is refused, and the `trigger` after it finds no target.

- An order given as he stops makes him turn on the spot first; the figure draws the new facing a frame later, and going to the wall before that snapped him a quarter round for a frame
  (`Agent._turned_at`, in the selftest).
- `place_guard` moves a guard's position only: the cell the map gave him stays blocked for a path.

**Not done.** Half cover, the corner kneeling, the stealth and unarmed versions (his arms hang as the idle has them), long guns (raised, he stands off the wall), cover to cover. The cost on the Moto is
not measured. Being out at an end changes nothing yet in what the guards see: GAMEPLAY-01's.

**Next.** Half cover, rising straight up to shoot.
