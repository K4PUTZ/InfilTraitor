# 2026-12-27 — The corner kneeling with the pistol; the photographs' throw from a cover

**Asked (Director).** *"Do step 3, then stop: Quina ajoelhado, com o arremesso das fotos ligado a ela."* The third of `MOVEMENT` §11.10's order, both Agents.

**Built.**
- **Kneeling at a tall wall.** In black or in a fight, the player's own order to kneel beside a tall wall puts him on one knee AT the wall, facing it by its end, not in the middle of the GU (Claude's reading of
  *"As poses da esquina seriam só pra mostrar em pé ou agachado"*). To shoot he leans out past the end from the knee: feet and knee stay behind it, the hips go over a little, the rest is a lean from the
  waist, as far as both his arms need to be clear of the wall (`ActorCoverStance3D` ROUND, `ActorPose.cover_knee`). Ordered up, he is pressed to it again. A wall with no end: he kneels up against it.
- **The throw from a cover.** With a grenade aimed over the cover he kneels at, the table he went down behind by himself or the wall, he throws it from there with the gesture of the photographs; the
  pistol he has out goes to his other hand and back. Aimed anywhere not over that cover (more than 45 degrees off), he leaves it and throws as he always has. Pressed STANDING to a wall he also leaves it, by the ruling of
  2026-12-26 (*"Tanto na versão em pé quanto agachada mantemos o arremesso antigo"*).
- Under the throw his body is the kneel's own clip and the cover only says where (`ActorMesh3D._throw_at_cover`). With a weapon out the throw's path starts and ends in the pose he waits in (`_pose_at_cover`).
- At a tall wall the hand that throws went 0.06 into it as it let go, and the pistol's muzzle in the other one up to 0.02: each is drawn back by what it needs, the elbow bending (`_off_the_wall`). Behind a
  table neither is touched, they go over it.

**Checked.** The skin of both Agents at both ends, target from -15 to 45 degrees, through the kick: nothing inside the wall, 0.027 (of the 1 m figure) clear at the least. `cover_stance_selftest`: the passages, the
arms, the feet, his head and gun behind the end while he waits, the throw's whole path with and without the pistol, and when he stays or leaves. `COVER_LAB` takes `cover_knee`, `throw_knee`, `throw_low`,
`throw_low_pistol`.

**Traps.**
- The throw made with a weapon out is kept by its key; which end he waits by is in the key, or the one made behind a table is played at a wall's end, 0.03 off.
- To tell a jump from a quick arm, sample finer: the quick arm's step shrinks with it, a jump's does not.

**Not done.** Stealth and unarmed, long guns, cover to cover. The guards' detection reads the kneel he takes by himself as standing (GAMEPLAY-01's). No cost measured on the Moto.

**Next.** Step 4, stealth and unarmed. The Director asked to stop after step 3.
