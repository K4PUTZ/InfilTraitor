# Session 2026-12-14: the guards' vision leaves their eyes

The same day's club knockout falls have their own record (another thread).

## The Director's asks

The yellow cone never came from the floor: it comes from the eyes. Draw it like x-ray vision / a laser, translucent, reusing the
grenade aim dome's look, same reach, following the head, wider when alert. Detection unchanged.
Second round: no contour lines, a shade per face; smaller, weaker, sparser dots (4 x 4 px or less) with symbols alternating each
cycle. The cone does go down to the floor at the end of the reach. Then: "Ok, por enquanto é isso."

## Landed on `main`

- `dcd4ff92`: the beam (`vision_cone3d.gd`, `vision_beam3d.gdshader`, `ActorMesh3D.eye_position`); scenario steps `guard_face`,
  `guard_state`; PLAYGROUND take `vision_beam`.
- `60dda628`: a shade per plane, no lines, 3 x 3 px symbols that change each cycle.
- Record of the behaviour: `docs/systems/AI_MASTER_PLAN.md`, "Guard Vision Cone".

## Checks

`verify.py smoke` passed on both rounds. The light gate was not run (no baseline taken). Frame cost on the Moto not measured.

## Open

- Measure the beam on the Moto (the handset was not reachable: no `adb` in the shell).
- The Director may still tune shades and symbol strength.
