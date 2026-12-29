# 2026-12-28 — He looks over a low cover

**Asked (Director).** *"Faz a espiada. Ele ergue só a cabeça sobre a mesa e volta, nos dois Agentes"*.

**Built.** `MOVEMENT` §11.10, step 6: the place `PEEK` of `ActorCoverStance3D`, asked for by `AgentCoverController.look()` when he is behind a low cover (`looks_over()`), by the peek's key or his menu.

**Tested.** `cover_hands_selftest` (both figures, hands free and pistol, covers 0.38 to 0.75 GU high: the eyes over the top, the feet still, the hand and the muzzle not in it, back to where he was), `cover_stance_selftest`,
`agent_menu_selftest`. Filmed: takes `look_over`, `look_over_pistol`. A long gun there was not filmed.

**Found.** The crouch's clip moves a foot 6 to 12 cm (on the 1 m figure) as he rises: his feet are held by their legs for the look.
Drawing a weapon behind the table takes him off it when the nearest guard is not over it (`shot_plan`, more than 45 degrees aside): as it was, not touched.

**Open.** On his knee his head is already over a table; whether he waits lower is the Director's. No cost measured. The light gate not run.
