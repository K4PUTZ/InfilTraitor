# Session record, 2026-12-21/22: ENEMIES-IDLE (idle variety for the guards)

Director's ask: the guards' idle was the Agents' and made a group look like a dance. Give the enemies their own idles, chosen
in a logical but random order, with feet planted and no jump cuts. Cigarette postponed to the enemies milestone.

## Built (all on `main`)

| Piece | Where | Commit |
|---|---|---|
| Random idle phase per guard (seeded from the node name; the Agent keeps the plain idle) | `ActorMesh3D._show_tripo` | `43189363` |
| Four bank idles in the game set (`TripoFigure.IDLE_VARIANTS`: standing_relax, fold_arms, scratch, look_around), chosen by name, run under the carry layer | `tripo_figure.gd`, `agent_{female,male}.res` | `4863231d`, `ec380b57` |
| IDLE_LAB bench (8 guards in a row, rail `idle_rail`) | `maps/IDLE_LAB.map.json` | `ec380b57` |
| `scratch` (the bend) is not dealt to long-gun carriers: the gun went into the belly | `IDLE_BENDS` | `5681f884` |
| `IdleActs`: a shuffled deck, every act once before any twice, never the same card across a reshuffle edge; selftest `idle_acts_selftest` | `idle_acts.gd` | `3b8ca85d` |
| Wall poses by IK (`wall_pose.gd`): body tipped about the feet, arms crossed / hands in pockets / a foot flat on the wall / legs crossed / a side lean; the wall's plane READ off the skin and stored in the pose (`wall.distance`); armed variants (`*_armed`) leave the arms to the carry layer; no Agent pose (the Agent will be "working") | `godot/scripts/tools/wall_pose.gd`, `ASSETS/ANIMATIONS/poses/<fig>/wall_*.json` | `6e2d1d3c`, `53524c23`, `212d427d`, `e227f710` |
| Wall acts in the game: `TripoFigure.wall_clip` (a held clip over the idle's frame 90), a `wall` card in the deck, `Room.wall_steps(cell)` / `Room.cell_occupied_by_other`, the guard turns to the wall and slides so the plane lies on the wall's FACE (0.375 GU from the cell's middle: the wall is two voxels thick), WALL_LAB bench | `actor_mesh3d.gd`, `room.gd`, `maps/WALL_LAB.map.json` | `c3a5466f`, `c006b45c` |
| Bench flag `IDLE_WALL_POSE` (back, back_foot, back_pockets, side): every act is that pose | `dev_flag.gd` | this branch |
| Eased cut between idle acts (`ACT_BLEND_S` 0.45 s: the skeleton as the old act left it is taken over by the new one) | `_capture_blend`, `_apply_blend` | `4ff47a0a` |
| A pistol rests in its holster during a wall act | `_update_carry` | `341adf5e` |

## Rules ruled by the Director (2026-12-21)

- Any GU with at least one wall edge may host a wall act; none = the card is unavailable (it resolves to the next card).
- Back to the wall: alone or with someone in front. Side lean: only when another character stands in the adjacent GU along the wall, facing them (a conversation).
- Crossed arms and a hand in the pocket: unarmed or with a holstered pistol. Long guns keep the same stance with the gun relaxed in the hands.
- The Agent uses no wall pose.

## Measured

- At act switches the worst bone moved 29-111 degrees (fold_arms is the worst); that cut is now spread over ~27 frames (logged in game, not a video diff: the frame difference is dominated by scene noise).
- No Moto measurement: below the 5 % floor (a held clip per pose, a few bones for half a second).

## Open

- The body's TURN to the wall is an instant snap (only the skeleton is blended). The walk's passages keep their own transitions.
- The side pose was seen only in passing (one guard); a bench with two guards side by side along a wall is owed.
- Crossed arms seen up close in the game: owed. The Director inspects 2026-12-22.
- Footing polish (slides) is POLISH's. The cigarette is the enemies milestone's (a separate "act props" system, not a fake weapon row).
- Chaining acts with patrol (patrol, idle 1, return, idle 2...) waits for the patrol/AI; `IdleActs` takes new cards.
- Mirroring the idles was not done (skeleton and coat).

## How to look

`INFILTRAITOR_IDLE_WALL_POSE=<id> python3 tools/persistent/capture.py --map WALL_LAB --take wall_rail --sheet 100` (WALL_LAB: a wall of cells at y=2, six guards at y=3); without the flag the guards deal their own cards. `python3 tools/persistent/capture.py --map IDLE_LAB --take idle_rail` for the open-floor row.
