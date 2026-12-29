# 2026-12-28 — A grenade past a wall's end

**Asked (Director), the first point of the calibration.** *"Começa pela granada. Ela sai pela quina, como o tiro, e a mira nunca aceita o próprio pé."*

**Built.** The rule, the body and the measures: `MOVEMENT` §11.10, step 6; the rule for the player: `DESIGN` §8.10. One question answers it everywhere, `AgentCoverController.throw_plan()`.

**Claude's readings, for the Director to change.**
- On his feet he leaves the wall as he takes the grenade out, as before (2026-12-26), and steps to the end only once a GU is chosen: until then he is not shown past it.
- The step takes him about half a GU along the wall to an end on his right, more to one on his left, since he throws with his right hand; he is that much out of cover while the aim waits for the second click.
- The reach is counted from the GU it leaves from, so past an end it is one GU further along the wall.
- To the side of the wall, or on his own side of it, he throws from where he is, as ever.

**Found on the way.** The arm of the standing throw came down up to 0.2 (of the 1 m figure's metres) into a wall before him; the test did not look. He now steps back a little too and his elbow bends.

**Trap.** On his feet his Hips are off their rest in a throw's pose: what a lean has to reach is counted from there.

A scenario's `aim` while he still walks counts from the GU he is leaving, and may end at the one he is going to; the player's key and menu wait for him to stop (`AgentShotController.arrived()`), so give the walk time.

**Not done.** No cost measured (one more place of a pose that is there already). A wall thicker than one GU: the arc may still be drawn across its far corner for a GU behind it.
