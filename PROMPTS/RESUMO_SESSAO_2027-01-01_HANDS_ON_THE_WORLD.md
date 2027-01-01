# 2026-12-31 to 2027-01-01 — The zip ties, the crouched walk, and the Agent's hands on the world

**State: closed by the Director** (*"Bom trabalho. Vamos documentar tudo e fechar a sessão"*). Everything below is in the game on BOTH Agents. The gestures are tests: scenario steps play them, no menu row, no AP, and what they work does nothing yet (GAMEPLAY-01).

## Next session

- **Proposed, not ruled:** searching a body (the second of I5's three: the kneel of the zip ties, which already gets him beside a guard in any pose), then the floor hatch. He was asked and closed the session instead.
- **The rest of `MOVEMENT` §11.10 D:** placing things, the hand devices, the alarms; six clubs' swings and a thrown club; the pump, the bolt and the reloads; rope and hook; the poses' register.
- **Shelved by him:** the chloroform (*"vamos dar uma arquivada"*): the chokehold already takes the taller men.

## What was done

| What | Commits | State | Where it is written |
|---|---|---|---|
| The zip ties on a knocked-out guard, whatever way he fell, with either Agent; then hands with a purpose | `67c988d2` `1b874df0` `1fa7d08a` | approved | `MOVEMENT` §4.2 |
| The crouched walk, knee to knee; the jerk of the foot that leaves a table; the turn on the spot before it, off a cover | `a9ca6b88` `fd41c1a8` `b6e8f7b1` | approved | §11.10 C |
| A wall button's press (I1) | `90beab57` | approved | §11.6 step 8 |
| The pick-up (I6), floor and table, into his pocket or into the pack | `b0397a2a` `4ce4e5ec` | approved | same |
| The levers (I3) and the valves (I4): floor, wall, desk, pipe | `15a113b9` | approved | same |
| The terminal (I2) | `c2427e05` | approved | same |
| The lock (I5), a wrench and a pick, on his knee | `c6e576cc` | approved | same |
| The left hand's fingers closed backwards in the ties, the controls and the terminal; fixed on his word | `36e7999d` | *"Me parece tudo ok"* | same |
| The floor lever and the pipe's valve stand in the middle of the next GU, not on the edge | `db568f3d` | shown last; he closed with *"Bom trabalho"* and did not speak of the longer steps | same |

Last checks: 48 selftests clean and `smoke-boot` passed on `db568f3d`.

## Left for later

- **Not done:** nothing of this was looked at on the Moto. The press and the pick-up were not filmed again after the left hand's fix (their selftests pass).
- **With the props (PP7):** each control as a prop of a map with its anchor; a floor one's GU blocked, worked from any free side. The button and the can are stand-ins; the door of the lock leads nowhere and is 1.54 m tall, because a one-storey wall is 1.6.
- **The light milestone:** a figure over a table goes black (`VOXEL_LIGHT_MASTER_PLAN` §LE.5b, `technical_debt.md`). Not patched before it, on purpose.

## Traps

- **The two hands' finger bones are mirrored:** the left one closes about -X. A selftest on the wrists does not see it; `lock_scene_selftest` measures the fingertips against the palm.
- **Our figures' arms are short (0.57 m to the wrist):** a grip under about 1.0 m makes him stoop. Make the model for him.
- **A skeleton outside the tree keeps its old global poses:** a selftest that reads `get_bone_global_pose` adds the figure to the root first and runs deferred. Before that, `lock_scene_selftest` read one frozen pose: a jump of exactly 0.000 was the sign.
- `controls.py -- <name>` exports only the model named; without a name it writes all eight again, with other bytes for the same shape.
- The gestures are worked out at run time (`*_scene.gd`, on `TieScene`'s bodies). A change in `TieScene` reaches all of them: run `tie`, `press`, `pick`, `control` and `lock`'s selftests.
