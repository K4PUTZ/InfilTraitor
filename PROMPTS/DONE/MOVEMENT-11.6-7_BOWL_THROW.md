# MOVEMENT-11.6-7 — The bowl: the grenade tossed low, that rolls the rest of the way

> 🗄️ **ARCHIVED 2026-12-29.** Status: BUILT 2026-12-29 and seen by the Director the same day (*"Tudo certo"*). Both questions were answered that day: he bowls where the lob would meet something overhead and to a very near GU; and past a wall's end too. What was built:
> `MOVEMENT_MASTER_PLAN` §11.6 step 7; record `PROMPTS/DONE/RESUMO_SESSAO_2026-12-29_BOWL_THROW.md`. Below is the plan as it was. Owner plan: `MOVEMENT_MASTER_PLAN` §11.6 step 7 and §11.10 D. Study: `PROMPTS/DONE/THROW_STUDY_2026-11-12.md` §4-§6.

## First, a correction

On 2026-12-28 Claude proposed to begin with "the grenade's way into his hand", saying that it just appears there. **That was wrong: it was built on 2026-12-26** (`GrenadeDraw`: the pistol's draw of his posture and dress, the grenade
in the hand from where it comes out of the coat or from under the pack). §11.10 D's table still listed it. Seen again in `throw_low`, in black, from the knee: his hand goes back under the pack and comes out with it. The Director
was told the same day: the draw from under the pack is ok (*"O saque da granada na mochila está ok"*), and the one out of the coat was filmed for them on both figures, standing (`PLAYGROUND` `grenade_throw`) and on the knee
(`COVER_LAB` `grenade_throw_cover`): the left hand opens the lapel, the right one goes to the chest and comes away with the grenade. Nothing is owed there; the session starts at the questions below.

## What is ruled

- The bowl is a LOW toss that lands short and rolls the rest of the way, not a grenade on the floor from the hand (*"Lance baixo e rola"*, 2026-11-12).
- STANDING ONLY (*"jogar granada boliche (somente em pé)"*, 2026-11-16). The right hand, always. His whole body turns to the target. The style is AUTOMATIC: no button; the preview shows which one will be thrown (2026-11-12).
- His fingers are never keyed. A gun that is out stays in his other hand (2026-12-26). Both figures.

## To ask the Director before building

1. **When does he bowl?** The study says "a clear floor line: through a doorway, under a vehicle, into a room". Claude's proposal: standing, the floor line to the target clear of anything that stops a rolling grenade, AND the overhand's
   arc blocked or the target within some 3 GU. Otherwise the overhand, as today.
2. **Past a tall wall's end** he throws overhand today (`throw_plan()`). Does he bowl there too? Proposal: not in this round.

## Steps

1. Read: `grenade_draw.gd`, `kneel_draw.gd` (`throw_of`: a throw made from keys in code, no `.blend`), `GrenadeController._start_grenade_throw_animation()`, `_flight_clears()`, `_landing()`, `ActorMesh3D._throw_key()` / `_throw_set()`.
   Look for a clip in the bank first (`CATALOG.md` names none for a bowl).
2. **The body, both figures.** `KneelDraw.throw_of`'s way: the arm and the trunk in keys, on legs made for it: a long step of the left foot, the knees bent, the trunk forward, the arm swinging from behind the hip to a release low and
   ahead of him; then back up to the idle. One foot planted, steps and not slides. The draw before it is `GrenadeDraw`'s.
3. **Show it** to the Director, both figures, before the flight.
4. **The choice of the style**, in one place that the aim, the flight and the figure ask, by the answer to question 1. The throw's key (`_throw_key`) gets the style.
5. **The flight.** The arc from the low hand, landing short, then the existing hop and roll lengthened to the target; the drawn aim follows it. The flight as world state (HERITAGE T2 W5) is parked for GAMEPLAY-01: do not start it here; if
   the roll cannot be done honestly without it, stop and say so.
6. **Tests, red before green:** the release height and place, the feet, the hand clear of his leg and of the coat, no jump into or out of it, armed and empty (`tripo_figure_selftest`, `cover_stance_selftest` are the models); the style chosen,
   on COVER_LAB's real geometry. Takes on COVER_LAB: in the open, in the coat and in black; through an opening.
7. `verify.py smoke`, the docs, commit.

**Done when** both figures bowl in the game where the rule says so, the grenade is seen to leave the hand low and roll to the target it was aimed at, and the Director has seen it.

## After it (§11.10 D, the order proposed on 2026-12-28, not ruled)

The interactions (step 8), the reloads (step 12), the silent takedowns (step 9, credits), the rope and hook and a pit's way in and out.

## Loose, from 2026-12-28

- One selftest of `verify.py smoke` failed once and its name was not kept; the three whole runs after it passed. If it comes back, keep the log: `python3 tools/persistent/run_selftests.py > <file>`.
- After a change of posture while he aims, the grenade's arc and range stay the old posture's until the aim moves (step 7's own note).
