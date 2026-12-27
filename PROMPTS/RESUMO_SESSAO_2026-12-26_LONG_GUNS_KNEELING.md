# 2026-12-26 — The long guns, kneeling

The Director approved Claude's order (`MOVEMENT` §11.10): the kneel's holes first, while he gathers the references for cover.

**Built.** `godot/scripts/geometry/kneel_draw.gd` makes the kneeling draw of every long gun from its own standing one; `ActorMesh3D._build_aim_set` asks for it, `_set_key_for` finds it. What it does and
what is left are `MOVEMENT` §11.6 step 4.

**Measured** (24 guns, 2 figures, coat and black, every quarter of a frame): the barrel level to 2°; before the way round the legs the butt went 5 cm into the raised thigh in most coat draws, and in black
the long barrels up to 23 cm under the floor; after it, 1 to 4 cm at a few moments. 1 to 5 ms to make each draw, once a figure (desktop, before the key a frame was added: 2 to 3).

**Traps.**
- A way round found frame by frame flips from one side of the leg to the other and the gun jumps: it is read from the end back, each frame starting from the way of the next.
- Both hands take the same shift, or one leaves the gun when the other arm is at full stretch.
- The family's timeline names one gun but holds eight: the way round is made for the longest of them.
- Two keys of a timeline need not hold the same joints (a finger's last).

**The grenade from the knee (same day), PROVISIONAL.** `KneelDraw.throw_of`; `ActorMesh3D` keeps a throw a posture (`_throw_sets`); `ActorPose.play_throw` refuses only prone. The Director finds the
real gesture slightly different and is looking for a reference: `MOVEMENT` §11.6 step 7. A bench that reads a viewport calls `RenderingServer.force_draw()` first: a covered window draws nothing and
hands back the old picture.

**Next.** The throw's gesture, on his reference; the question "which cover is on each side" (`MOVEMENT` §11.10 B); then the poses, on his references.
