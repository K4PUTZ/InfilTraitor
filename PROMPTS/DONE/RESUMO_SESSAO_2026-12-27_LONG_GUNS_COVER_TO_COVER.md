# 2026-12-27 — The long guns behind every cover; from cover to cover in one go; a shot against cover, ruled

**Asked (Director).** *"Ta ótimo, vamos com esse mecanismo, mas de fato não precisa implementar agora, só queremos a movimentação e as animações. Pode seixar planejado e depois continuar pra etapa 5."* The fifth of
`MOVEMENT` §11.10's order, both Agents.

**Ruled.** A shot against cover, `WEAPON_MASTER_PLAN` §5d, whole. Planned, nothing of it built: GAMEPLAY-01's. Pointers in `DESIGN` §8.6 and §18, `ENEMIES` §12.21 and §12.23.

**Built.**
- **A long gun at the four covers** (`ActorMesh3D._update_cover`, `ActorCoverStance3D`):

  | | He waits | He shoots |
  |---|---|---|
  | Pressed to a tall wall | the gun upright before him, both hands on it | out at either end, at the hip or at the eye |
  | On his knee behind a low cover | the same | he rises and fires over it |
  | On his knee at a wall's end | the same, already the shot of the eye | leaning out from the knee |

  He draws it and puts it away there too, his back coming 0.05 off the wall for it. Neither an arm, nor an end of the gun, nor what hangs under it goes into the wall, the table or the floor (`_gun_out`, `_arms_past`). A club
  is the one thing he does not hold at a cover: he stands off it.
- **The throw from his knee with a long gun**: it stays in the other hand, over a table, a high sill and at both ends. It starts from where the gun waits, not from where it is aimed (`GrenadeDraw.LEAVES`), and either hand
  keeps clear of a low cover's edge (`_off_the_edge`; with a pistol and with nothing too). A launcher goes away first.
- **From cover to cover** (`Agent.turn_to(step, setting_off)`, `Agent.arriving`, `ActorCoverStance3D.lets_go`, `here`, `moving`): he sets off with the first cover not wholly behind him yet, 0.45 of the way off it, and takes
  the next while he still comes to a halt there; onto his knee or off it in one passage, with no standing up between. No clip was made for it.
- `COVER_LAB`: the POI `run`; takes `cover_run`, `cover_run_long`, `cover_long`, `cover_long_left`, `cover_long_low`, `throw_low_long`.

**Checked.** `cover_long_selftest` (new, 168 checks: a shotgun, the longest rifle, a launcher, the lightning gun), `cover_run_selftest` (new, 66), `cover_stance_selftest` (197), `cover_hands_selftest` (164),
`cover_query_selftest` (25); all 40 active suites, lint, every other step of the smoke tier. Three fixes proved red first: without them the shotgun's muzzle goes 0.213 (of the 1 m figure) into the wall, the gun is not at his
eye as he leans out, his feet slide 0.11. Twelve films, the six takes with each Agent.

**Traps.**
- The idle under him waits at frame 90 (`IDLE_REFERENCE_FRAME`) from the moment he starts off a cover: every gait begins there, and his feet slide if it is anywhere else.
- A film beside another heavy Godot does not start within its 60 s, and a script that copies the result all the same shows the last film as a new one: copy only on exit 0.
- `glass_shatter_selftest` and `blast_calculator_selftest`, both parked, fail as they have since 2026-12-23 or before: weapon rows past their limits, nothing of this.

**Found, for the calibration (§11.10's sixth step), none of it decided.**
- To a cover one AP away he walks, upright, in a fight too: `cover_run`'s second leg.
- With anything raised he waits without the least movement, in the open as at a cover; at a cover with his hands empty too (his head: 0.04 in the open, 0 there).
- On the run, 6 or 7 GU: 3.4 to 3.75 s from the order to still.

**Left as they are, small.** The skin and the gun in 480 draws (24 long guns, both Agents, both dresses, the five holds), in the 1 m figure's metres into the cover, each for an instant: the lightning gun as it comes from under
the pack 0.052 (him) and 0.037 (her), `scifi_assault_rifle_rgtbojnn3n` 0.032 (her), his arm with `grenade_launcher_zkvwhvu4tv` 0.029, his hand on the short stock 0.024, the bullpup 0.022; the rest under 0.02. Only one of them
stays: with a long gun up his pack is 0.016 into the wall behind him. Running along a wall with a long gun its muzzle is up to 0.038 in it for an instant. In the coat, throwing, the stock goes a little into its side.

**Not done.** No cost measured on the Moto. The look with a long gun, and leaving a tall wall from the knee on the run, not watched.

**Next.** The calibration of the flow with the Director: what follows what (to the wall, the look, the shot, the way back), the speeds, the three findings above.

## 2026-12-28: the barrel in the corner

Director, on the long guns' video: *"Os tiros em pé com armas longas estão entrando na parede da esquina. Precisamos dar uma folguinha alí. O resto está tudo ok."*

**Cause.** The clearance was there, but from the wrong corner: a wall ends in a column of its own in the next GU, 0.125 GU past his, and the pose had the edge of his GU (0.5 from its middle) for its end. The selftests and the
skin bench had the same 0.5, so they passed.

**Fix.** `CoverQuery.past()` reads off the voxels how far past his GU the wall goes on at each end (a wall 0.125, a crate 0; a low thing beyond it does not count); `around` gives it as "past", `AgentCoverController` hands it to
`Agent.take_cover`, and `ActorCoverStance3D.edge` / `past` follow it (eased when he changes ends). Out at the end he stands that much further along, feet included, so it is the same pose about the real corner; on his knee he waits and leans by it too.
How he waits standing, pressed to the wall, is as it was.

**Checked.** The wall 0.125 past his GU: the skin and the gun of every long gun, both Agents, hip and aimed, standing and from the knee, both ends, the target 15 degrees to the wall's side to 45 to the open one: nothing in the wall; the
pistol the same. `cover_long_selftest` does every wall case at both kinds of end, `cover_query_selftest` has the end column; all 40 active suites, the smoke tier. Filmed again on `COVER_LAB`: `cover_long`, `cover_long_left`, each Agent.

**Trap.** A pose bench with a wall of its own proves nothing about where the map's wall is: take the numbers from `Room.cover_at` or look at the film's corner close up.
