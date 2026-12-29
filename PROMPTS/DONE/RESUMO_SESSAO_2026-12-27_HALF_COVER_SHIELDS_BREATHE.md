# 2026-12-27 — Half cover with the pistol; the shields stand still and breathe

**Rulings (Director).** The corner with the pistol is right (*"Ta ficando muito bom"*). The shields stay still; they breathe lightly by the dither, going and coming with the waves, and appear only where the
Agent can get to.

**Built.**
- The shields (`cover_shield3d.gdshader`): no bob and no growing; the cutaway's Bayer dots thin out and come back in waves from the Agent over the perimeter. Their clock is the game's.
- Half cover, the second of `MOVEMENT` §11.10's order: beside a cover of half a storey (a table, a sill) he goes down on one knee facing it, by himself, in black or in a fight; with an enemy marked he rises
  straight up, shoots over it and goes down again. The passage is the crouch's own clip, both ways, under whatever he holds (`ActorCoverStance3D` LOW / UP; `ActorPose.cover_low`). A tall wall beside him is
  taken before a table, unless the table is what stands between him and a guard he sees.
- Risen, his feet are the crouch's, not the aim's wider stance, or the rear one would drag as he comes up.
- `COVER_LAB` takes `shields` and `cover_low`; `cover_stance_selftest` has the low cover.

**Later the same day: up against the cover itself.** Director: *"Os atores ficam no centro da GU, criando uma distância do cover. A posição final precisa ficar próxima da extremidade, justamente colada
na parede (edge) da GU, conforme a situação."* Each side of `Room.cover_at` now says how far its near face is (`CoverQuery.face`, GU from the middle of his cell: 0.375 a wall, whose skin is in his own GU; 0.5 a
crate or a desk; more for a narrow table, a mesh's by its own size), and a place of `ActorCoverStance3D` carries it (`wall`): his back on it when pressed; out at the end 0.21 m (of the 1 m figure) from it
instead of in the middle of the GU; behind a low one so that the knee or the toe the crouch takes furthest ahead is at its face. The contact shadow goes with him. His CELL is the same: nothing of the rules moved.
Take `cover_crate`. The blue spot left in the middle of the GU is the dev vision's cover ring.

**And his legs no longer cross as he turns** (Director: *"Durante os giros, as pernas estão se trançando as vezes"*). The foot with the most way to go stepped first, in a straight line, through the other
leg: of the bench's 72 passages (both Agents) 48 touched or crossed. Now the foot on the side he turns to opens first, the two alternate, and each goes round him on its own side
(`ActorCoverStance3D._way` / `_stepped`). None crosses; `cover_stance_selftest` holds 23 of them on each figure (red on the old code). The turns on the spot away from a cover (quarters, halves, empty hands or
pistol up) were measured too: none crosses. The turns take 0.1 to 0.15 s longer.

**And his arms no longer go into the corner as he shoots** (Director: *"No momento do tiro os punhos estão entrando ligeiramente na parede. Precisamos dar uma folguinha ali, não precisa ficar tão
colado na quina"*). His place out at the end went by the right wrist alone, and before his trunk turned to the target: the fists and the forearms were 0.02 to 0.04 (of the 1 m figure) inside with the target
straight ahead, up to 0.09 with it on the wall's own side. Now both arms count, turned to what he aims at (`ActorCoverStance3D._arms_past`, `aims`): his hips go further out, the rest is a lean from the waist,
his feet stay behind the end, and he stands 0.245 off the wall there instead of 0.21. Measured on the skin of both Agents at both ends, target from -15 to 45 degrees, held and through the kick: nothing inside,
0.014 clear at the least. `cover_stance_selftest` holds it (red on the old code). A LONG gun is not held at a corner yet (step 5 of the order): he stands off the wall, his arms are clear of it, but with the
shotgun aimed along or toward the wall the barrel goes up to 0.09 into it: for that step.

**Traps.**
- A round stops at any GU a prop stands in, however low: from behind a table it hit his own table. The round leaves from the GU over it (`AgentCoverController.shot_cell`), as at a corner it leaves from past
  the end. Only his OWN cover is passed over: another table further on, or the next one of a row at a slant, still stops it (the shot's heights are GAMEPLAY-01's, with `DESIGN` §8.2).
- A clock read off the computer runs about ten times too fast in a film (Movie Maker draws at a tenth of real time): the shields bobbed wildly there and gently in the game. Use the frame's delta.
- `RIM` is a built-in name in a spatial shader.

**Not done.** His knee at a cover is how he stands, not his posture: the guards' detection still reads him as standing (GAMEPLAY-01's). A grenade from there: he gets up and throws the standing throw; the
photographs' throw still wants him kneeling by the player's own order. The corner kneeling, stealth and unarmed, long guns, cover to cover. No cost measured on the Moto.

**Next.** The corner kneeling.
