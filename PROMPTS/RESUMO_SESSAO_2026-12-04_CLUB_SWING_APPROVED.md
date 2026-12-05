# Session record 2026-12-04 (evening): the right club swing APPROVED; the thugs' segment painting planned

## Done
- **The right swing (M2, male, club 25)** `ASSETS/MODELS/actors/agent/male/work/SEQ_swing_right_club_25_MALE.blend`, frames 1-36,
  markers idle 1, windup 11, impact 15, finish 21, grip 36. **Approved by the Director.**
  - The LEFT hand carries the club (parented to `LeftHand`, no IK left). The right hand lets go over idle -> windup
    (`club_swing.py release`), and is GLUED to the handle from the windup through the finish and the return.
  - The impact BUMP: the downswing accelerates into 15, the club and arms are knocked back at 16 (33 mm at the tip), back at 17,
    then an ease-out follow-through to the finish at 21 (moved +2) - `club_swing_refine.py`.
  - The return glued as a RING (`club_swing_glue_return.py`): the hand keeps its place along the round handle, its turn about the
    handle is free and chosen per frame nearest the arm's own path; it unwinds the ~179 deg wound idle -> finish. An even forced
    unwind crumpled the wrist (discarded). The right clavicle comes forward up to 14 deg at 23 (invisible at the game camera).
  - Both scripts are the session's scratch work kept as tools, run on his saves in this order: refine, then glue_return. Their
    logic is not yet folded into `club_swing.py`'s commands.
- **Planned:** painting the thugs by Tripo's segments (`THUGS1-Segmented.glb`), then a thug taking the swing with a bank hit clip
  — `ENEMIES_MASTER_PLAN` §12.16 (`4c5b0ab8`).

## Open
- **The swing's aim (Director):** it seems to travel toward the TORSO; try to hit the HEAD of an enemy seen from behind. Check
  after the thugs are closed, with the thug in the scene.
- The female's swing from his finished male; the read-back into the game; the other clubs.

## Next session
ENEMIES §12.16: ask the painting mode (the drawing per piece / a flat colour per piece), label the segments, carry them onto the
skinned thugs, paint, render the four facings. Then the thug in front of the swing.
