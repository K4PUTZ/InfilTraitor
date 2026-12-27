# 2026-12-27 — Stealth and empty hands behind the covers; the look; a shot against cover, proposed

**Asked (Director).** *"Está ótimo, só um pequeno detalhe a mira da granada (domo), está ativando antes dele pegar a granada. Pode seguir com as poses furtivo e desarmado. No final a gente calibra a velocidade e as
diferentes possibilidades de cada posição durante o fluxo de eventos."* And to look at how X-COM and other turn-based games resolve a shot against cover, toward a middle ground in which the wall really breaks, with the
enemies able to answer. The fourth of `MOVEMENT` §11.10's order, both Agents.

**Built.**
- **The grenade's aim** (dome, arc, virtual grenade, the fuse's sparks) is drawn from the moment the grenade is in his hand (`GrenadeController.aim_tick`, `Agent.grenade_in_hand()`). What the player chooses before that is
  kept. A launcher's shows at once: it is in his hands already.
- **His arms at the four covers** (`CoverHands`, from the Director's sheets):

  | | Hands empty | A short weapon, low in both |
  |---|---|---|
  | Pressed to a tall wall | one forearm across the belly, the other palm on the wall behind him | low before the hip, the muzzle down |
  | Out at its end, looking | one palm on the wall by the edge, the other a loose fist at the chest | up by his face |
  | On his knee behind a low cover | the left hand on its top, the other hanging | up by his face |
  | On his knee at a wall's end | the left wrist on the forward knee, the right hand by his thigh | low by the forward knee, the muzzle down |

  Facing the wall the weapon goes from low to his face by his left side: straight up, the barrel would cross the wall.
- **The look** (`AgentCoverController.look`): the peek's key, P, or P and the arrow toward an end, takes him out at the wall's end for 1.2 s and back, standing or from the knee. He leans as far as his eyes need to be past
  it. No AP, and it reveals nothing yet: GAMEPLAY-01's. Away from a wall's end the key does what it did.
- `CoverQuery`'s rows say how high each cover is (`top`): where his hand rests.
- `COVER_LAB` takes `look_unarmed`, `look_stealth`, `low_stealth`.

**Proposed, nothing ruled:** `WEAPON_MASTER_PLAN` §5d. Five games read; a rule in thirteen points; tried with the game's own damage ladder and drawn on the bench's corner
(`Screenshots/history/weapon_5d_corner_wear.png`). Pointers in `DESIGN` §8.6 and §18, `ENEMIES` §12.21 and §12.23. The flow's calibration, with today's times, is `MOVEMENT` §11.10's sixth step.

**Checked.** `cover_hands_selftest` (new, 164 checks), `cover_stance_selftest` (171), `cover_query_selftest` (25). The skin of both Agents at both ends, empty, low and aimed: nothing over 0.004 (of the 1 m figure) inside the
wall. The dome comes up one frame after the grenade is in his hand, in the running game. Every step of the smoke tier. Films of the three takes, both Agents, and of `throw_low`.

**Traps.**
- A pose made by a `SkeletonModifier3D` is read inside `skeleton_updated`; read later, the bones are the clip's.
- A take that walks with the shot's target still marked does not go to the wall: `key ui_cancel` first.
- `Room.cover_at` says full while 4 of the side's 8 columns stand: with the corner eaten by five rifle bursts and 48 % of him in the open, it still does. GAMEPLAY-01's, if §5d is ruled.
- By today's ladder a rifle's round breaks both skins of a brick, concrete or wood wall, every time.

**Found, for the calibration.** On his knee at a wall's end he shows 48 % of himself while he only waits, to a guard on the diagonal past it; standing pressed, 0 %. He waits there 0.2 GU nearer the end.

**Not done.** The long guns behind the covers (their barrel goes up to 0.09 into the wall); cover to cover; the flow's calibration; no cost measured on the Moto.

**Next.** Step 5, the long guns, then the run from cover to cover, then the calibration. The Director's ruling on §5d.
