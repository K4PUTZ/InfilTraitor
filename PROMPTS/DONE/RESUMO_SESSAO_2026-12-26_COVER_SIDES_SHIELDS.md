# 2026-12-26 — Which cover is on each side, the shields, the throw behind cover

**Rulings (Director).** The gesture made from his photographs is for behind cover; in the open, standing and kneeling, the throw is the old one. In a corner the side he uses depends on where the
target is; with the target straight ahead and both ends free, his right. Then a bench map with corners, high and low cover, and shields floating before the walls as in X-COM, inside the move perimeter.

**Built.**
- `godot/scripts/world/cover_query.gd` (pure; `cover_query_selftest`), asked through `Room.cover_at(cell)` or, for many cells, `Room.cover_reader()`. What it answers: `MOVEMENT` §11.10 B.
- `KneelDraw.throw_of(..., from_cover)`, chosen by `ActorPose.throws_from_cover`, which `GrenadeController._aim_body` asks each time he aims: cover BETWEEN him and the target, not merely beside him
  (with the wall at his back the long arm would go into it). Aimed from one to the other with the arm up, it comes down first and goes up again.
- `godot/scripts/geometry/cover_shields3d.gd` + `cover_shield3d.gdshader`, owned by `MovementOverlay`: the cells and the colour are the perimeter's. A whole shield is full cover, a half-filled one half.
- `maps/COVER_LAB.map.json`, and the scenario step `cover_dump <file>` (every GU's cover as JSON).

**Checked in the game.** PLAYGROUND: a grenade at the plywood wall takes away the cover of the GU behind the hole and gives an end to the two beside it. The wood wall's cover stays: 55 voxels of its
face went, the rest stands.

**Traps.**
- A wall has a skin in each of the two GUs it parts: the last voxels of the GU beyond are the near skin of the NEXT wall, not this one's.
- A scenario's cells carry the map's buffer (+5); a map file's do not.

**Not done.** A standing gesture from behind cover comes with the cover poses. The shields are not measured on the Moto. `Agent.cover_state` (what the guards use) still counts blocked cells: GAMEPLAY-01's.

**Next.** The cover poses, on the Director's references.
