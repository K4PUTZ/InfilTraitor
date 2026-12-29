# Session record 2026-12-01 / 12-02 — MV-6 v2 written, the snipers' hip, the own rows' muzzle and recoil, every H3 model in the game

Picks up `RESUMO_SESSAO_2026-11-30_LAUNCHERS_FEMALE.md` §Close. The full record is `MOVEMENT_MASTER_PLAN`'s top blocks of 2026-12-01.

## What was done (commits on `main`)

| Commit | What |
|---|---|
| `4be884af`, `e766e673` | MV-6 v2: the conventions every new weapon timeline follows (`MOVEMENT` §11.9); the launchers' holster is the draw played backwards (already the engine's, ruled 11-27; not filmed by his word); the 20's near-black look is its model's (no skin yet) |
| `7c621bdf` | The snipers' HIP shot (his 11-25 amendment, `WEAPON` D43, `DESIGN` §8.7). Two faults since 2026-11-26 fixed: a row on its own timeline flashed and fired from a point off its barrel (`_held_muzzle` took the family grip; now `_held_rel`, the model's one place) and kicked as a PISTOL (the set keyed by the timeline's name; now each set carries its `family`, the kick reads the held stance, the launchers kick `shotgun:hip`). Take `sniper_hip_shots` |
| `0c29084f` | The assault rifles 05-07 and the pack's snipers 09-12 as FAMILY rows (`family_rows.py --h3-family`, the shotgun's timeline by `held_like`); her rifles lab scene built from his sizes; `actor_decisions_selftest` re-pointed (the rifle was its no-grip example). Take `h3_family_shots` |
| `d233d053` | The sci-fi scene sized by him; the lightning gun fires from the hip only, its odds independent of the aim (`WEAPON` D43) |
| `4f0c6def`, `025e7dbd`, `bc682291` | The sci-fi rifles 13-15 and the lightning gun 18 on timelines of their own, both figures: his mesh edits of 14 / 15 swapped into the lab, 13 joined into one mesh, his male poses and her poses (`in_step`) read back; `gameplay.stances` ["hip"] (`WeaponDef.hip_only`) skips the hip / aim choice; 18 back to x1.0 on his word. Take `scifi_shots` |

## Open

- Her grips on the family rows (rifles 05-07, snipers 09-12) are built from his sizes, not adjusted by him.
- The pack snipers' head on the scope is their `own_grip` (POLISH-01).
- The 15's gun is small: its hip flash hides most of it (his size, x0.744 in his timeline).
- 18's rescale was about the model's origin (mid-model): the grip may have slid a few mm.
- A 360° forearm twist he saw on her 15 was not in the data (no key sign flip, the same turn on him); left until it shows again.
- `025e7dbd`'s message says verify was green; that run had failed on a stale codemap; verify was run again after it and passed.
- The tools' gaps of `MOVEMENT` §11.9; `in_step` refuses a model timeline whose coat differs from the family's (the cut 18 went through a copy with the coat restored).

## Next

H2 (the submachine guns), then `MOVEMENT` §11.6 step 12 (pump, bolt, reloads). The clubs (10 CC0 models on his disk) wait for M1 / M2 a place in the order.

## Planned for the next session (the Director, 2026-12-02)

Four new characters generated in ONE Tripo model from a reference sheet (a woman in green henley and jeans; a bald bearded man, the same
dress; a grey-haired man in grey tactical shirt and cargo trousers; a man in a purple shirt and black trousers). They were designed to wear
the Agent's body and rig (as the FID guard: `enemy_skin_from_agent.py`), not Tripo's. He exports the stack at H = 4000 mm (THUGS1, GLB);
then: split the four at their gaps, measure each and scale it to the Agent's height (not 4000 / 4: the gaps and the boots change it), face
each forward and fit it to the matching Agent body (the woman to the female), skin with our rig. Owed by him: the file's path, and each
one's faction and name (folders `ASSETS/MODELS/actors/enemies/<FACTION>/<character>/`). Tripo's own unit rule stays: one figure = 1 m.
