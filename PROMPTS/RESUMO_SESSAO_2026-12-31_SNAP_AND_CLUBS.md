# 2026-12-30 to 31 — The neck snap closed, the club on both Agents and on the female thug

**State: closed by the Director** (*"vamos assim por enquanto, depois na fase de polimento a gente da uma revisada nas animações. Vamos fazer o cloroformio na proxima sessão"*). The chokehold and the first versions of the snap are in
`RESUMO_SESSAO_2026-12-29_TRIPO_TESTS_CHOKEHOLD.md`, items 11 to 16.

## Next session: the chloroform

- **What it is for:** the BIGGER enemies, those a chokehold cannot drop (`DESIGN`, the CHLOROFORM row). It does not kill, so its burst is not red: yellow common, purple special. Its numbers (evaporation, breaking) are proposed there, not ruled.
- **Where to start:** the chokehold's hold from behind, with other arms (`MOVEMENT` §4.2, "Meant, not tried"); one hand with the rag over the mouth. The bottle and the rag have no model yet (`ITEMS` lists them): ask whether a stand-in is wanted.
- **After it:** the zip ties, from the kneel. Still put off by him: one look on the Moto at the reveal silhouette (stencil).

## What was done

| What | Commit | Where it is written |
|---|---|---|
| The neck snap: the guard is still, his weapon in his hands, until the hands touch (0.48 s); a special blow that kills has two bursts, purple and a bigger red | `db091ddd` | `MOVEMENT` §4.2 |
| The female Agent swings the club (club 25), landing where the male's lands | `ba37e6f0` | `ENEMIES` §12.16 |
| The head goes down with the fall in the nine club falls (it jumped 36 degrees in one frame) | `b0cca64f` | same |
| The ankles turn with the fall (they turned 36 to 45 degrees in one frame) | `4879d2fe` | same |
| The female thug can be struck: two hits and nine falls, from the men's (`club_hit_female.py`) | `d5efc4a4` | same |

`verify.py smoke` passed on each. **Seen in the game on the female thug:** falls 1 and 4 from behind, a strong and a weak blow from the front, and the blow chosen in the menu. **Not filmed:** her other falls (measured only) and the special blow on her.

## Left for later

- POLISH-01 has the row: the feet under the floor in two falls, and the female thug's shoulder and neck in the chokehold and the snap.
- The other six clubs' swings, a club thrown: `MOVEMENT` §11.10 D.

## Traps

- **From one figure to another, carry a bone's turn from its REST pose** (`G_f = G_m · Rest_m⁻¹ · Rest_f`), never its absolute turn: the two skeletons rest differently.
- **After a change to `club_hit.py`:** `club_hit_export.py` (it calls `club_hit_ease.py`), then `club_hit_female.py`, then `tripo_game_clips.gd`.
- `rest_on_floor()` corrects frame by frame from the fall's first frame: whatever it moves must be spread over the fall, or it jumps.
