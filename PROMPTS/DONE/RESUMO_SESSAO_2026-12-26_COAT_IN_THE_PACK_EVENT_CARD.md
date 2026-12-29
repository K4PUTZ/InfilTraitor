# Session record, 2026-12-26: in black he has no coat, his weapons come from under the pack, and an event card covers the change

Follows `RESUMO_SESSAO_2026-12-25_STEALTH_WALK.md`, whose last part is the sketch of the card. The Director's answer to it:

> *"Sim pode incluir a carta. Na milestone de INTERFACE vamos lapidar o visual das cartas e colocar os efeitos. A mochila ficou torta, está aparecendo no ombro esquerdo. Precisa
> rotacionar ela 90º pra encaixar nas costas. As armas vamos fazer um gesto simples pra trás e pra baixo da mochila com a mão direita. A arma surge, como se ele estivesse pegando por
> baixo da mochila, já na pegada certa da mão direita, e segue pro HIP ou pro AIM."*

Built on both Agents. The rules are `DESIGN` §8.11, the card is `INTERFACE` Part 8, the draws are `MOVEMENT` §11.6 step 10.

## Where it is

- **The dress:** `TripoFigure.DRESSES` and `wear()`. `uniform` is the model as it comes. `black` takes the coat and the hat off, shows the whole shirt, trousers and belt and the open hair,
  lays the black maps over the shirt, the tie, the belt, the trousers and the hands (gloves), and shows the pack. The black coat's own map is gone, and `tripo_coat_one_colour.py --black` with it.
- **The pack:** `tools/asset_generation/tripo/agent_backpack.py`, one GLB a figure, built on the back of his own shirt and skinned to his joints. It is on his BACK: the sketch had hung it
  from one bone, turned. Its straps go over the shoulders and under the arms.
- **The black maps:** `tools/asset_generation/tripo/agent_black_maps.py`, from his own maps' light and dark.
- **The pack under the coat** (the Director, later the same day: *"a mochila precisa deixar um pequeno calombo no casaco ... bem mais compacto ... com as bordas suavizadas"*, and the emblem not
  distorted): the morph `PackBump` on the coat of both light Agents, made by `tools/asset_generation/tripo/glb_pack_bump.py` and set by `TripoFigure.wear` on a figure that has the pack. It stands
  2.6 cm off the back of the 1 m figure (the pack: about 6), flat on top, soft at the edges; the emblem's whole art lies on the flat part and is carried back unbent (the tool refuses otherwise).
  The coat's back has more triangles for it (1014 to 1400 female, 1512 male), and at rest and in every key its shape is what it was. A rebuild of the Agent loses it: run the tool again.
- **The emblem no longer breaks up** (the Director: *"O logotipo da mulher parece estar ligeiramente distorcido"*). The coat's back under it followed the arms and even a thigh, each point by its own
  share, and her `WalkFix` pulled it sideways by up to 18 mm: walking and running the shield came apart, and his was pulled out of shape. The same tool now gives the flat part of the bump to the
  spine alone, smooths the coat's keys there and lays the bump's top on one smooth surface, on both figures.
- **The draws from the pack:** `godot/scripts/geometry/pack_draw.gd`. It is each weapon's own draw with other arms up to its hold, so a new weapon has it with nothing made. The two arm
  poses are `carry_pistol_{reach,lift}_pack.json`, from `carry_pose.gd`.
- **The card:** `godot/scripts/ui/event_card.gd`, behind `HudController.show_event_card()`. Its picture is made by `tools/asset_generation/cards/`.
- **The order to change:** `room._on_dress_change_requested`: what he holds is put away (`AgentShotController.free_hands`), the card covers him, he changes, it leaves. Escape, a tap or
  Enter ends it early.
- **For a take:** the step `dress black` changes him at once, with no card; `key ui_dress` is the player's way and takes the card's time.

## Checked

- `weapon_low_selftest`: what is off him and on him in black, every piece that is to be black is, and the next change puts back exactly what he had; in black all of the weapons come from
  the pack, in his uniform none; the pistol and the shotgun drawn, carried, raised and put away from there on the game's own path.
- `hud_seam_selftest`: the card's pictures and its words in both languages; it covers all of what it is about and then leaves, left to itself or skipped at once.
- The draws, every weapon on both figures and the pistols crouched too (122): 111 touch neither him nor the pack. Eleven brush him or a strap by less than 2 cm, but for the lightning
  gun: 4 cm on the male. The stocks of some sci-fi guns are 1 to 3 cm inside the pack as they appear.
- Films, both figures: `pack_draw` (front and back), `agent_dress`; the crouched pistol, a bat, a launcher and a grenade in black; the stealth walk with the pistol and the walk in a
  fight with the shotgun, from behind; the card upright and on its side, in both languages, and with a pistol out.

## Found on the way

- **The belt is inside out in both models** (0 % of its outer wall faces out on the male, 16 % on the female): with one side of each face drawn, the trousers stood through it, and nobody
  had seen it under the coat. The floor showed through the gloves' open wrists for the same reason (39 to 83 pixels a view on the male). While the coat is off the shirt, the trousers, the belt,
  its buckle, the hands and the pack are drawn two-sided, as the coat is (`TripoFigure.TWO_SIDED_PIECES`): nothing shows through in 320 views (20 clips, both figures).
- **A strap close to the shirt sinks into it** when the arm goes back: 4 mm off the cloth hid 20 % of it in the stealth walk; 8 mm, with a joint every 16 mm, does not.
- **The board's camera never comes nearer than zoom 1.2,** where he is under a third of an upright phone's height: the card covers him at its usual size. A capture framed `close` is at 2.6.
- **ETC2 blotches a dark picture** (39.6 dB against ASTC's 50.5 on the same frames).
- A dress changed with a weapon out moves the gun to the other draw's place at once, so whoever changes it frees his hands first.

## Open

- The costs of entering stealth mode are ruled and not wired (`DESIGN` §8.11, below). A guard may be looking, and he pays for it (ruled the same day). Open: the way back's cost (§18).
- The balaclava (`ACTOR` D70) has no model: in black he is bare-headed.
- The card's finish, effects, sound, and the cards for weapons, items and rewards: the INTERFACE milestone.
- Not run on a handset: the draws from under the pack.
- A grenade still simply appears in his hand as the throw begins, in either dress.

## Later the same day: the Director's answer

*"Ficou ótimo. A carta pode ficar no centro da tela, e a gente da uma escurecida ao redor. Depois vamos fazer alguma moldura mais estilizada. Pode colocar só 'STEALTH MODE' no título"*, with
one card for several actions, its text telling what is happening, every word translatable. Built: the card in the middle, the title and one line for each
action as keys (`room.DRESS_CARDS`), a smaller picture and more room for the words. The coat back on keeps a card of its own, BACK IN UNIFORM.

**Then:** the card grows downward with its text, and the board behind is lighter, veiled with the occlusion's dither (`event_card_veil.gdshader`), which he named
the game's standard visual effect and which breathes; the camera glides onto the Agent before the card opens.
His choice of four breaths: rings running outward, dots of 2 x 2 pixels; and the card stands still, for its slow growth shimmered. The quick cloak (a smoke bomb at his feet in place of the
card, for premium players) is recorded for MONET-01 (`DESIGN` §8.11, §16).

**Costs ruled, not wired** (AP costs wait for GAMEPLAY-01; asked again, the Director: *"Pode deixar os AP pro gameplay, só deixa registrado"*): entering stealth mode by hand 2 AP, which ends the turn; with the automated pack 1 AP; with the LED coat nothing.

## On the Moto (the same day): the card's memory, and a hitch left open

Moto g04s, release APK, `MAP=PLAYGROUND`, portrait, uncapped, budget 33.3 ms and 1 024 MiB TOTAL PSS. Averages by window:

| | Frame |
|---|---|
| in uniform, standing | 23 ms |
| the card open | 26-28 ms (worst frame 46) |
| in black, standing and walking | 22-24 ms |

**The card opened another 256 MiB driver block** (PSS ~750 -> 1 005-1 030, never given back). The cause is the picture's LOAD: the engine keeps the buffer a compressed image
goes to the GPU through. Left behind by one image, on the Mac: 30 MiB at 1920 x 2208, 6 at 960 x 1104, 2 at 1024 x 1024, nothing at 640 x 736. The picture is now nine
sheets of 640 x 736, loaded one after the other in the order they are shown (`EventCard.GRID`, `SHEETS`, `sheets_of`; `card_picture.py`). PSS after: 740-771 MiB, two
runs of four cards on the male and one run of two on the female.
Tried, and not the cause: the veil's shader, the polygons the picture is drawn with, the picture's total size alone (four sheets of 960 x 1104 loaded together still opened it).

**The first walk hitched, found and fixed the same day.** Two or three frames of 120 to 580 ms as he crossed into a cell. Halving the 51 commits since 2026-12-18 on the Moto (each built in
a clone of the project, `temp/work/`) gave `363c81d2` (12-20), which only turned the dev vision off: with it off the FOG OF WAR is drawn. Each cell he revealed made
`FogOfWarOverlay` find every cell's distance to the revealed ones by searching twelve rings around each. It is not the first walk but any walk into unexplored ground;
the second one measured went back over his steps. Now two sweeps over the grid (`_alphas()`): 88 628 corners compared with the old code, no difference; 221 -> 4 ms on the Mac;
on the Moto the worst frame of two walks into new ground is 63-72 ms, as before 12-20 (46-70), two runs. Test: `stealth_core_selftest`.
Why timing 22 functions had missed it: the work was in the overlay's `_draw()`, which runs after every `_process()`.
