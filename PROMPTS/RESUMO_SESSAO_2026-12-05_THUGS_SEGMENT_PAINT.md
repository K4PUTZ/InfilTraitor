# Session record, 2026-12-04/05: the THUGS painted by Tripo's segments

Plan: `ENEMIES_MASTER_PLAN` §12.16 (the full record and the rulings). Commits `06940f84`, `b165459f`, `b5eeebe9`, `6a5ddd02`
and this one.

## Done
- **`enemy_segment_labels.py`** labels THUGS1-Segmented's 63 parts per figure by rule (head, torso, sleeves, hands, trousers,
  shoes, detail) and moves them into each fitted figure (0.00 mm). The corp's face was inside his torso part: split under the
  hair line.
- **The collars are the Director's.** He painted grey orthographic templates of biker_female's upper third in Photopea (red skin,
  green garment, blue hair; front, side, back, side_r). `enemy_collar_paint.py` relabels the head / torso faces from them.
  The back view removed the nape's step.
- **`enemy_sheet_paint.py` `ENEMY_PAINT_SEGMENTS`**: slots from the OUTERMOST segment (they are layers), an edge gate per slot, the
  arm guard on the trousers, a tone gate for one-tone pieces, slot edges per texel, a fill that never crosses slots, and the UV
  re-unwrapped and packed at 8 px. The hip's olive patch since 12-02 was a smart-projection island folded onto itself (3 125
  shared texels), not the paint.
- **biker_female installed** (GLB + map), captured in the game against the old one (`capture.py --map PLAYGROUND --still guard_4
  --mode detail --view all`): collar, nape, thighs and hip clean. `verify.py` smoke green.
- **Tried and dropped:** the female Agent's face baked on the thug (features off, other skin tone). At the detail zoom a guard's
  head is ~40 px; the map holds ~88 px of face, what the drawing has.
- **Rulings:** batch thugs accepted with a POLISH-01 asterisk; leaders, sub-leaders and cutscene characters individual; the tiers
  below may batch (specialists / keepers: Claude reads them as individual, open).

## Traps learned
- The game reads an enemy map through `load()`: a swapped PNG shows only after a reimport (`Godot --headless --path . --import`).
  A first capture without it showed the old map (0 px of difference).
- `REFERENCES/` is git-ignored: the painted templates live on the Director's disk only.

## Next
- The Director paints the slots on the model's surface in Blender (he learns the tools first). Owed: a work `.blend` per thug
  with a colour attribute in the key (red skin, green shirt, blue hair, yellow trousers, magenta shoes, cyan other) and a reader
  that carries it to the light mesh, replacing the template step (§12.16). Then biker_male, soldier_male, corp_male.
- Then the club test on a thug (§12.16's last paragraph).
- Not touched: biker_male, soldier_male and corp_male still carry the 12-02 paint.
