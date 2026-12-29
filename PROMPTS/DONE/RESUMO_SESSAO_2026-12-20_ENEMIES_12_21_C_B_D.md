# Session record, 2026-12-20: ENEMIES-12.21 parts C, B and D

Director rulings of the day: a guard hidden in the fog does not see (and so does not fire at) the Agent for now, judged at the GAMEPLAY milestone;
distances (`HIP_SHOT_MAX_GU` 3.0) and calibration are GAMEPLAY's; dev vision is OFF by default and the vision cone is drawn only in dev vision;
tests and measurements wait; part E (pose glossary) is postponed to the END of the MOVEMENT milestone.

## Built (all on `main`, `verify.py` smoke green each time)
- **C** (`c137e12a`): long guns rise from the hip to the aim (`ActorMesh3D._build_long_raise`, `ActorRaisePose3D` keeps the left hand on the gun,
  `shot_ready()`); measured: the hand does not move on the gun (0.000), barrel at least 0.098 from the head.
- **B** (`31f29d32`): the guard's firing turn through `ShotResolver` (`TurnController._guard_fires`, `EnemyPhaseController._shoot_after_move`,
  `GuardEnemy` as shooter). Plays: in sight, raise and fire; moved and a pistol, fire; moved and a long gun, hip at 3.0 GU or less, otherwise
  raise now and fire next turn. Rounds are forced to miss (`ShotHitRoll.FORCE_OUTCOME`).
- **D** (`ad602b16`, `f6150de0`): a CHASE move runs (`ActorPose.set_dash(true)`) at `Agent.dash_step_duration`, now a `static var` (one source).
  The vision cone follows `dev_vision` (`vision_cone3d.gd`); `VisionController.dev_vision` defaults to false (the rotation pad needs H now).

## Open
- D: the 0.32 s step read from a log; pistol, the stop at the hip and the female not filmed (only a shotgun guard was).
- B: bursts (assault rifle, SMG) not exercised in game; `shot_3d_gate.py` brick control moved 438 px (a guard's cone in frame, not the shot);
  a floating pistol-shaped object seen in a corner of the takes was not investigated.
- E postponed; F (Moto against the 2026-12-18 block: PSS 739 MiB, CPU 11.8 ms, GPU 21.7 ms) and the tests are owed; G done by this record.
- The Director still owes a look at the guards' pistols and the shot video.
- Untouched on purpose: eight modified `.blend` files, `.DS_Store`s, `shared/work/textures/`, the vision beam `.uid`.
