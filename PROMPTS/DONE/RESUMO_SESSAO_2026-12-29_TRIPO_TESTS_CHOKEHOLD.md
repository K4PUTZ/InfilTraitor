# 2026-12-29 (later) — What Tripo's prompts can do, and a first chokehold

**Asked (Director).** To learn the tool's limits before spending credits on the takes for the game: *"É importante fazer isso agora, e não descobrir tarde demais."* Then a test of the chokehold with what came out.

**State: NOT approved.** *"Ainda não está bom, vamos aprimorar melhor na próxima sessão, mas já dá pra antecipar que vai dar certo. Só precisamos refinar a movimentação."* Nothing of it is in the game.

## The five attempts (100 credits)

Made by the Director on the male without the coat; the GLBs are in the male's `source/` (`tripo_male_*.glb`); what was asked, what came and what was measured is `MOVEMENT` §4.2.

| Attempt | File | In short |
|---|---|---|
| 1. The guard, five cards | `strangled` | a very good fall; the hands never reach the neck; he ends seated |
| 2. The same, three cards | `struggling` | the struggle is worse; the same last card gets less far |
| 3. Orders that disagree | `Crowching_Weird` | the point and the time win, the text only says how; "crouch" makes a ball |
| 4. Seven orders in one text | `Single_Stage_Search` | one done, two by half, four lost |
| 5. The Agent, then a ledge | `Chokehold` | legs, knee and rising are good, the arms are not; the ledge is a step up |

**For the next prompts:** an action a card; five cards at most, 20 credits whatever their number; no point farther than 5 from the start; a GU is 1.42 on our figure (the 0.82 written first was wrong); "Animation stay in Place" OFF;
arms and fingers are ours to make; more than 5 s to get up from the floor.

## The chokehold test

Tripo's two bodies (attempts 1 and 5), retimed, on the LIGHT Agent and the FID guard; the arms by our own two-bone IK. `VIEWS="side quarter near nearside" STEP=1 bash tools/asset_generation/tripo/takes/chokehold.sh` builds it
(`temp/work/choke/choke.blend`) and draws it.

1. **First version, 11 s.** Director: *"não ficou ruim mas ainda falta um ajuste fino"*: longer (*"é o custo de não matar o sujeito"*), by a loop there and back; the arm firmer on the neck; the two holding each other.
2. **Second version, 16.2 s.** The grip closes at 2.5 s, he gives way at 9.7. The left hand sits on the right one; the Agent's trunk follows the guard's neck, his feet pinned again; the heads kept 0.12 of a height apart.

3. **Third version, 15.6 s (the next session, same day), shown: *"Está no caminho certo"*.** The bodies between the walk in and the rising are now ours, no longer Tripo's retimed. What changed and what is still wrong, measured: `MOVEMENT` §4.2.
4. **Fourth version, 15.6 s (same session), shown: *"Melhorou muito!"*.** The forearm no longer goes through the neck: the Agent turns his chest and brings the shoulder forward. Feet, letting go and the end of the struggle mended: `MOVEMENT` §4.2.
5. **Fifth version, 14.3 s (same session), APPROVED (*"Ficou ótimo"*).** His three remarks on the fourth: they begin one GU apart and he leaps straight at the neck (locked at 0.75 s, the guard's hands on the arm by 0.9); no wrist is twisted; the Agent's arm no longer
   goes through his own leg as he rests the head on the floor. How, and what is still wrong: `MOVEMENT` §4.2. If he ends outside his GU in the game, he takes a step back or to the side.
6. **The same hold from the side, the guard with his back to a wall (same session), APPROVED (*"Tudo ok, pode seguir com o giro"*).** The leap turns him 90 degrees into the approved scene; both sides work: `MOVEMENT` §4.2. How well a guard sees to his sides waits for the gameplay milestone: `DESIGN` §10.0.
7. **With the female Agent, from behind and from both sides (same session), shown and not ruled.** Next: hat and coat, on both figures.
8. **In the game, from behind, both Agents, no hat nor coat (same session), shown and not ruled.** *"Quero ver no jogo antes"*. Scenario step `choke <guard>`. He did end off his cell, so he steps out into the free one behind him, or to a side. Open: a wall right behind the Agent. `MOVEMENT` §4.2.
   Director: *"podemos usar assim"*, kept for where there is no room at the sides.
9. **A second ending, laid to the side (same session), in the game on both Agents, shown and not ruled.** The guard goes down on his knees in his own cell and is laid over to his left; the Agent ends where he began. It plays when the cells at the left are free. `MOVEMENT` §4.2.
   Open for him: the hand on the neck at the end; then the female, and the hat and the coat, which this test does not wear.
10. **2026-12-30: the ending to the side is approved, and made to the right too** (`chokehold_mirror.py`). In the same round, from his picture: guards no longer stripe one another, a guard seen through
    the cut-away has no silhouette. `ENEMIES` §12.22. The idles' feet were
    pinned and put back the same day: the knees trembled. Then the hold from the
    SIDE went into the game, a leaning guard too (`MOVEMENT` §4.2). **Session closed 2026-12-30. Next:** his word on it, a look at the silhouette on the Moto, then hat and coat.
11. **2026-12-30, the next session: the hold from the side is APPROVED** (*"O golpe lateral está aprovado"*). He asked for what is left of the milestone before the coat: `MOVEMENT` §11.10 D, two rows added. Filmed
    as it is today: the trousers show through both coats from the kneel on, and the hold does not fit the two taller thugs nor plays on the female one (`MOVEMENT` §4.2). **Next:** hat and coat.
12. **The hat and the coat (2026-12-30).** The trousers no longer come through the coat on his knees (the rule is measured from the ankle, not from the floor), and the guard's hand goes under the brim instead of through the hat. What, why and the numbers: `MOVEMENT` §4.2. APPROVED the same day; the bit of trousers left at the ankle goes to POLISH-01.
13. **The hand on the guard's shoulder (2026-12-30).** It hung up to 7 cm off him while he was laid down; it now rests on him, in both endings, on both Agents (`MOVEMENT` §4.2).
14. **The chokehold on the two taller thugs and the female one (2026-12-30).** Clips of their own, fitted by `chokehold_fit.py`. The two men are APPROVED; on her the arm lay over the mouth, so her head now goes back and the Agent has lower arms for her: APPROVED too (`MOVEMENT` §4.2).
15. **The chokehold with a wall right behind the Agent (2026-12-30).** The two take a step forward in the struggle, so he no longer kneels into it: APPROVED the same day; the look on the Moto is put off, pending (`MOVEMENT` §4.2).
16. **The neck snap (2026-12-30).** Scenario step `snap <guard>`. The first version was too long for the Director; the second takes the head in both hands, turns it and lets the body drop, from behind and from the sides, on every body; the third turns the face away from where he looked, pulls the head back, falls softer and frees the player sooner; the fourth winds the head up the other way first and, from a side, turns the guard only once the hands are on him (the chokehold from a side got that too); APPROVED, closed with a red burst at the neck: red for deadly blows, yellow common, purple special (`MOVEMENT` §4.2). His word on its cost in AP is in `DESIGN` §10.0.

**What the second version left to refine** (answered by the third; the first line is the Director's, the others are what Claude sees):

- the movement as a whole;
- the guard's fingers do not close round the arm;
- the Agent folds up over the guard when he is nearly lying (12 to 12.8 s: his neck is 0.18 of a height short of where the grip wants it), and his right knee still moves in a jerk there;
- the struggle is one motion there and back: his feet never step, the legs do nothing;
- the hand on the neck at the end was Claude's idea, not asked for: to be ruled.

**Kept for later:** "mata-leão" / "rear naked choke" as a prompt, if the bodies must be asked for again. The hold as a part that repeats, so that the time to pass out may differ from one enemy to another: an idea, not ruled.

**Traps.** The two hands of this rig are not each other's mirror: +X closes the right one and bends the left one BACKWARDS; read the axis off the rest pose. Never turn a hand in the world: give the wrist its angles. Counting the crossings of a ray lies
about what is inside open or layered clothes; the winding number does not. Setting `pose_bone.matrix` again and again lets the bone's SCALE drift (the guard's hand reached 1.9): reset it each time. A hand behind the guard's head hides the Agent's face. A correction in steps of 4 degrees trembles:
0.5 does not. The skin that opens at the waist is Tripo's model's, not the LIGHT Agent's.

## The documentation and the memory put in order (same day, before closing)

**Asked (Director).** *"Antes de encerrar, vamos dar uma trabalhada na documentação antiga, e dar uma arquivada no que já está consolidado. Vamos dar uma conferida na memória/instruções do projeto e do Claude também, pra ver se não está
desatualizada ou gastando muito contexto."* Nothing was deleted from the documents: what left a live file is in git history or in the file named here. No behaviour of the game was touched (a few comments follow the paths that moved).

| What | Before | After | Where the rest is |
|---|---|---|---|
| `CLAUDE.md` (read at every session) | 80 KB | 24 KB | `docs/technical/RULES_RECORD.md` (why each rule exists); `git show e552ddcc:CLAUDE.md` |
| `docs/README.md`, the index | 103 KB | 11 KB | each plan's own header; `git show e552ddcc:docs/README.md` |
| The headers of `MOVEMENT`, `DEVICE_DIAGNOSTICS`, `ACTOR`, `INTERFACE` | 193 KB | 22 KB | `PROMPTS/DONE/<PLAN>_LOG_TO_<date>.md`, word for word |
| `technical_debt.md` | 51 KB | 37 KB | `docs/history/TECHNICAL_DEBT_TO_2026-08.md` |
| The root of `PROMPTS/` | 85 files | 3 | `PROMPTS/DONE/`, their citations followed |
| Claude's memory (outside the repository) | 78 notes, 224 KB | 31 notes, 76 KB | an archive beside it |

**Closed and archived:** `RENDER3D`, `GLASS`, `MATERIALS` (their open items are in `technical_debt.md`), 13 prompts, 69 session records, seven documents about the 2D board (`docs/history/`).

**Found false and corrected:** `CLAUDE.md` said that a clean clone has no figures and no facades: the art the game draws is in git since 2026-11-08. Only the face PSDs, the photo sources, the raw audio and the downloaded packs are on the Director's
disk alone; so a new rule: never check out an old commit in this checkout.

**Found and left for him:** club 28's texture is 4096×4096 (`technical_debt.md`); the six scripts of the first rig can go when he says so (same file).
