# Session record — 2026-12-02 (night) to 2026-12-03: the submachine guns on both figures, the clubs' lab and alert loop

Owner plan: `PROMPTS/PLANNING/MOVEMENT_MASTER_PLAN.md` (MV-6, §11.6). Commits: `6fa0887c`, `79e0fbe8`, `0fe74088`.

## Done

- **The clubs (M2) in the family lab** (`6fa0887c`). This was the Director's request: *"só prepara a cena com a família de porretes pra gente ratificar os tamanhos"*.
  - `family_lab.py` gains seven two-hand clubs (25-31: four bats, a barbed bat, a saw bat and a golf club) and the group `M2_CLUBS`, built on the hip.
  - Each club is anchored at its handle point, 10 % of its length from the knob.
  - The scene is `ASSETS/MODELS/actors/agent/male/work/FAMILY_M2_CLUBS_hip_MALE.blend`.
  - Both hands were reset to relaxed in a copy, `temp/m2_clubs/FAMILY_M2_CLUBS_hip_MALE_relaxed.blend`, because the fingers came from the idle. The Director posed the 25's alert hold in that copy.
- **The male submachine guns in the game** (`79e0fbe8`).
  - His three timelines were read back.
  - Each gun has its own row: `submachine_gun`, `submachine_gun_nsp3juku73`, `scifi_smg_nhyahntnim`.
  - The take is `smg_shots`.
- **The female submachine guns in the game** (`0fe74088`).
  - They were built in step with his (`in_step`, then `raise ... 15`, then `zero_moves`), posed by the Director, and read back with `--figure female`.
  - The take `smg_shots` was filmed on her; `verify.py` smoke is green.
  - **Fixed in passing:** `79e0fbe8` had left out `agent_male.res`, which holds his SMG clips. It is in `0fe74088`.
  - An own row needs no female grip in its JSON: her timeline is played as it is, as for the sci-fi rifles of `bc682291`.

## The clubs' alert loop

This is not yet in the repo or the game; its work is in `temp/m2_clubs/`.

- **The ask:** *"uma animaçãozinha dele respirando com o bastão, girando levemente no lugar, aproveitando as pernas do idle"*, a loop with no reverse.
- **The method** (`temp/m2_clubs/scripts/club_alert.py`, run with `8 1.2 269 6 90`):
  - The legs and the Hips are the idle's deltas from frame 90, laid over his pose.
  - The loop is the idle's own near-repeat, 90 → 359 (269 frames). Its small drift (≤ 6.8° on a joint, 1.15 cm at the Hips) is spread over the loop, so the seam is at most 0.6° on any joint.
  - The spine sways ±8°, one sine per loop, and the neck gives half of it back. The breath is 1.2°, six times a loop.
  - The arms are untouched, so the club rides the hand.
  - Videos: `temp/videos/club_alert_v2.mp4`.
- **Carried to every club:** `alert_<nn>_h.blend` for 25-31.
  - Each club sits where his 25 sits relative to the hand, at its own scale (`club_swap.py`).
  - The golf club is turned 180° so its handle is in the hands (`golf_flip.py`).
  - Fingers that went through a handle were opened toward the rest by the share that leaves the fewest skin vertices inside, checked at four frames of the loop (`open_fingers.py`).
- **Still inside the handle** (skin vertices):

  | Club | What goes through |
  |---|---|
  | 26 | left thumb 24 |
  | 28 (the fat orange bat) | both thumbs 64, both indexes 20, left pinky 12 |
  | 29 | left thumb 40, right thumb 20, right index 8 |
  | 30 | thumbs 40 / 36, right index 3 |
  | 25 | his own pose: thumbs 40 / 32, not changed |
  | 27, 31 | clean |

  Opening a thumb toward the rest makes it worse, because the rest points into the handle. The thumbs need turning outward by hand.
- **Sheets:** `temp/m2_clubs/clubs_alert_sheet2.png` and `clubs_hands_sheet.png`. The hand close-ups of 25 and 31 are off-frame.

## Next

1. **Clubs**, in order:
   - The Director's hand touch on 28 and the thumbs (26, 29, 30, 25), or a wider grip built for the fat handles.
   - Move the loops into `male/work/`.
   - Put them in the game.
   - Then the female clubs.
2. **The SMGs' burst** (the count and rate are GAMEPLAY-01's, `WEAPON` D9).
3. **§11.6 step 12:** the pump, the bolt and the reloads.

The session's scratch scripts are copied to `temp/m2_clubs/scripts/`, which is disposable.
