# 2026-12-29 — The grenade bowled low

**Asked (Director).** The low throw, straight in the open and past corners: for a grenade the ceiling or something high would stop, and for GUs so near that a high arc makes no sense. With bounces on the way that change it a little,
*"como um 'morrinho artilheiro' do futebol, que pode afastar, repelir, ou mesmo aproximar mais a granada do alvo, com intensidades variantes"*. That answers the two questions of `PROMPTS/DONE/MOVEMENT-11.6-7_BOWL_THROW.md`.

**Built.** `MOVEMENT` §11.6, step 7, has it. `BowlThrow` (his body, both figures, in the coat and in black, a pistol or a shotgun kept in his other hand), `GrenadeRoll` (the way, pure and seeded), `GrenadeController._throw_for()` (lob or
bowl, and where it lands: one answer for the aim, the body and the flight).

**How far the bumps send it** (400 throws each, `grenade_roll_selftest`): 1 GU away it ends .02 GU off in the middle case and .08 at the most; 2 GU .07 / .30; 4 GU .25 / .81; 7 GU .66 / 1.74. It ends in another GU than the target's 0, 0, 6
and 59 % of the times. Claude's numbers, not ruled: the constants at the top of `grenade_roll.gd`.

**Found on the way.**
- The overhand's cocked pose has him side on. Bowling from it, his arm came down through the coat and his leg: his hips and shoulders come round to the target as the arm comes down (`SQUARE`).
- Past a wall's end the lean that takes a raised hand out takes a low one in. For the bowl he stands out further and does not lean.
- The grenade leaves his right hand, beside the line he aims along, and clipped corners that line is clear of. Its way is the line's; the hand's place is brought over as it falls.

- When the aim was worked out again after he had chosen, the line changed between lob and bowl and his body did not: `throws_low` is set where the answer is made.
- A take that aims while he is still walking to the wall gets the answer of the GU he is crossing: let him arrive first.

**Tested.** `grenade_roll`, `tripo_figure`, `cover_stance`, `cover_hands`, `cover_long`, `cover_query`, `cover_run` selftests. `cover_stance_selftest` failed twice, each time on another line that is not the bowl's, while takes were being
filmed at the same time, and passed three times out of three with the machine free: it waits by the clock. That may be the failure left without a name on 2026-12-28.

**Known.** The female's trousers showed through the back of the coat (corrected the same day, below). From the knee it is still the overhand throw. A table or a crate stops the roll, legs or not. Where the
line passes by the very end of a WALL the bowl may be shortened before it: the wall's skin is there. The choice between lob and bowl on a real map is seen in the takes, no selftest holds it. No cost measured, not seen on the Moto.

**Where to resume.** The Director's eye on the takes. Then what comes after the bowl (§11.10 D: the interactions, the reloads, the takedowns), whose order is proposed and not ruled.

## Later the same day: the trousers at her back

Director: *"Tiro a calça que aparece nas costas; os desvios ficam como estão"* (the bumps' strengths and the 2.5 GU "near" stand).

- The female's thigh came through the coat's back as she went down and as she rose. The shirt, trousers and belt worn under the coat are now drawn 0.05 (of the 1 m figure) further from the camera (`TripoFigure.UNDER_COAT`, `actor_mesh3d.gdshader`): the coat hides what comes through it by less. The board's camera is orthographic, so nothing moves on the screen. It fades out at the feet and at the neck, and applies in every pose, not only the bowl.
- It hides the crossing, it does not remove it: a leg through the coat by more than that would still show.
- Seen on sampled frames: `bowl_near` on both figures, `cover_long_left` (her, coat, tall wall), `cover_keeps` (him, coat, low cover): no trousers through the back, no leg lost in the wall. Not seen on the Moto.
- **Intermittent selftests, cause not found:** in two `verify.py smoke` runs in a row one cover suite failed, a different one each time (`cover_long` `_test_throw`, then `cover_hands` `_pass`). Each run alone three times passed, with this change and without it.
