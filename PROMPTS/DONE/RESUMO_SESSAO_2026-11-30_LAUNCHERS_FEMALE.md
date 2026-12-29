# Session record 2026-11-30 / 12-01 — the female's grenade launcher draws in the game; every timeline and lab scene locked in location

Picks up `RESUMO_SESSAO_2026-11-30_AIM_DOME_3D.md` §Next (the female's three launcher draws). The full record is `MOVEMENT_MASTER_PLAN`'s
top blocks of 2026-11-30 (the build, evening, night, late night) and 2026-12-01. Closed on 2026-12-01 (§Close, at the end).

The Director: *"vamos montar as sequências da female com o grenade launcher, tentando aproveitar os ossos e as chaves do casaco do male"*
(this replaces the 11-29 plan of generating hers from her own body).

## What was built

- `tools/asset_generation/weapons/launcher_draw.py other_figure <his finished SEQ> <her timeline holding her idle> <out>`: his finished
  launcher draw put on the other figure (docstring has the method and the numbers).
- `ASSETS/MODELS/actors/agent/female/work/SEQ_draw_{grenade_launcher_zkvwhvu4tv, grenade_launcher_phmpzcngoa,
  scifi_grenade_launcher_r10gkf9yds}_FEMALE.blend`, built on her `SEQ_draw_shotgun_FEMALE.blend` (read only).
- Read back: `sequences/female/draw_*.json` + 18 pose files; `LauncherDrawFix_f09` added to `AGENT_FEMALE_LIGHT.glb`; the game set rebuilt.
- Filmed: take `launcher_draws` with `INFILTRAITOR_TRIPO_FIGURE=female` — the three draws frame for frame as the male's.
- `verify.py` (smoke) green.

## What was measured (and decided the method)

- The two Tripo rigs rest with DIFFERENT bone axes (right shoulder 54°, neck / head 24°, fingers up to 28°); the hip heights are the same
  (0.4865 / 0.4852). His local turns copied as they are leave her right palm 2-8 cm from his; carried into her axes (q' = C⁻¹ q C), 0.4-2.9 cm.
- So: her body = his change from his idle on her idle; her hands / fingers = his pose; each hand then solved onto his palm (hip-height units),
  the gun at his place in the world. The arms move 2-23°; every wrist lands (worst 0.28 cm short, the 19 / 21's left at the lift: 101 % of her
  arm, his 98 %).
- The coats share no vertex order (1014 faces both; 1361 / 1362 vertices) but are one garment (her rest vertices a median 0.57 cm, at most
  3.45 cm, from his surface): f09 carried by nearest point (his 206 vertices → her 252, up to 9.87 cm), his value curves.
- Cuts (`gun_cuts.py`, game read): the 19 and 21 at his level or cleaner; the 20's hold at 23 puts the butt into her coat's right flank
  (7 coat + 5 left-sleeve triangles; his 4): a 0.5 cm shift of the whole hold to the right clears the coat.

## Open for the Director (as of the morning; see the evening pass below)

1. ~~The 0.5 cm shift of the 20's hold (her only extra cut).~~ Superseded: he re-posed the hold himself (below).
2. His 21: the arm passes through lift and join (AUTO) but the gun's keys there stop (AUTO_CLAMPED) — copied as is; intended?
3. His 20 keeps dead curves of the removed `LongDrawFix_*` keys with -0.014 at frame 11 (play nothing; not carried).
4. Her poses and the video; he finishes in Blender, and a re-read is `tripo_pose_lab.py sequence` + `tripo_game_clips.gd`.

## The Director's pass, read back (evening)

The Director: *"Ajustei e salvei, pode ler de volta"*. Each saved file was diffed against the one built in the morning (keys, the
evaluated pose at every frame, the gun, every shape key; nothing unkeyed was left in the saved pose):

- **19 and 21:** the left arm and hand at `skirt` / `open` / `appear` (forearm 8.5°, hand 7° at 5; the thumb re-shaped by 40° and the
  arm by 11° at 9 and 11). The 19: the right shoulder at 11 (9°; the gun moves 1.6 cm with it). The 21: the right hand at 9 (30°), the right
  index from 9 on (23°), the right forearm at `join` (15°), the left fingers at `hip` (25°). Handle types as built (15 and 19 still pass).
- **20:** a NEW GRIP: the right hand turned 56-67° from 9 on (20° at 15), its fingers re-shaped (thumb and pinky 75°), the gun re-placed
  in it (one placement at 11 / 15 / 19 / 23: 5 cm and 53° in the hand; at the keys 1-5 cm and 3-33° in the world); a new hold at 23 (right
  forearm 48°, left hand 38°); new keys at 17 (arms and hands, 46 bones), 20 (left arm, forearm, hand), 21 and 22 (left forearm). Read
  back as stops; unmarked, so they pass.
- **No coat change:** the six `LauncherDrawFix` sculpts and their value curves are as built, so the GLB's f09 morph stands.
- Read back: the 19 / 21 six stops as before; the 20 ten (5, 9, 11, 15, 19, 23 rest; 17, 20, 21, 22 pass). Game set rebuilt
  (`agent_female.res` 603 843 → 613 909 bytes). Filmed (take `launcher_draws` with `INFILTRAITOR_TRIPO_FIGURE=female`, 1894 frames); strips beside the morning's:
  `temp/h3_family/launchers/fem/v/pass_game_strips.png`.
- **Cuts** (`gun_cuts.py scan` 11-23, 4 samples a frame; the game read with the AUTO-handle stops passing, as the read-back plays them):
  the 20's hold at 23 from 14 triangles to 3, so the 0.5 cm shift is not needed; but the new grip puts the gun into the coat's LEFT FLAP as
  it appears (11-12.5: 17 triangles at worst, Blender and game; the morning's file had 5 at 11.5, in Blender only); the 19's appear cut is
  now the belt and buckle only, behind the gun (54 triangles; the morning's 38 included the coat's); the 21's raise through the lapel, 46 →
  32 at its worst sample. Stills: `temp/h3_family/launchers/fem/cuts/`.
- **Questioned, not changed** (a and b settled at night, below): (a) the 20's appear cut: the Director re-poses it himself (*"Eu ajusto"*); his file was opened for
  him at frame 12, the worst sample (9 coat triangles at `LeftUpLeg`, 8 at `Hips`), and his save is read back like this pass; (b) finger LOCATIONS left in the pass: the 20's right pinky / middle / ring from
  9 to 23 (0.51 cm on the bone, 0.61 cm at the tips) and the 21's left fingers at 23 (0.07 cm). The game reads rotations only (the
  11-28 convention: location 0 after the idle), so the game does not show them either way; (c) `gun_cuts.py`'s game read still rests a
  marked stop whose keys are all AUTO (the read-back passes it since 11-29): these numbers come from a corrected copy.

## Night: the appear fix and the fingers

The Director: *"Eu ajusto"* (the 20's appear cut), then *"Salvei, lê de volta"*; on the fingers: *"Zera os dedos, não fui eu que desloquei.
Ou melhor pode ser que tenha sido eu, estou desconfiando que quando eu seleciono mais de um osso, o giro conjunto faz com que alguns deles
saiam do lugar"*.

- **His fix, diffed:** the right shoulder at 9 (6°) and 11 (11°), the right forearm at 11 (4.5°), the right arm at 15 (6.7°), a new key at
  12 on the right hand alone (5.5°; unmarked, so a passing stop: the 20 has eleven, 5 / 9 / 11 / 15 / 19 / 23 rest, 12 / 17 / 20 / 21 / 22
  pass). The gun's keys unchanged (it rides the hand: up to 5.3 cm at 11-16). No coat change, no unkeyed edit.
- **Read back**, the game set rebuilt (`agent_female.res` 613 909 → 615 795 bytes), filmed (take `launcher_draws`,
  `INFILTRAITOR_TRIPO_FIGURE=female`; the evening's film kept as `temp/videos/launcher_draws_female_1130_evening.mp4`; the appear at 30 fps
  beside it: `temp/h3_family/launchers/fem/v/fix_appear_game_strips.png`).
- **Cuts** (`gun_cuts.py scan` 11-23, 4 samples a frame): the coat's left flap at the appear is clear (17 triangles at 12 → 0, Blender and
  game); left at the appear, 2 trouser triangles at 11-11.25 (under the coat); cutting samples 14 → 9 (Blender), 15 → 10 (game); the sleeve
  at 15 / 21.5 and the hold's 3 at 23 unchanged. Stills: `temp/h3_family/launchers/fem/cuts/g20_appear_fix_before_after.png`.
- **The fingers zeroed** (`launcher_draw.py zero_moves`, the 11-28 convention): the 20 (right middle / ring / pinky, phalanges 1 and 2, 9 to
  23, up to 0.61 cm at the tips) and the 21 (left fingers at 23, 0.07 cm); the 19 had none. His saves are in
  `temp/h3_family/launchers/fem/backup_his_2245/`. Diffed: only finger locations changed (the 20's fingers also get zero keys at its passing
  stops 12 / 20 / 21 / 22). Re-read: the same sequences and the same bone rotations at every stop, so the game set is unchanged by it; the 5 / 9
  pose files differ only in the hidden gun's placement (below), and the ones read from his saves stand. The 20's idle (frame 1) keeps its own
  small finger moves from the build (right pinky / middle 0.26-0.28 cm, gone by 5), as the convention keeps the idle's; the 19 / 21 idles have
  none.
- **His suspicion, reproduced** in Blender's UI on a copy (nothing saved): the right hand's three 2nd phalanges (middle, ring, pinky) turned
  30° together. Pivot `Median Point` (as in all three files; none of the 40 finger bones is connected): each swings about the common centre
  and Blender keys the swing as a location (middle 0.62 cm, ring 0.11, pinky 0.58: his file's pattern, middle and pinky ~0.5, ring ~0.06).
  `Individual Origins`: 0 cm, the same 30°. `Median Point` with the location locked: 0 cm, the same 30°.
- **Found, not changed:** `tripo_pose_lab.sequence` writes each stop's pose file `props` (the gun) BEFORE it replaces a hidden gun's stale
  samples with the first shown placement, so a stop where the gun is hidden (the launchers' 5 / 9) carries whatever matrix Blender last
  evaluated, which depends on the frame the file was saved at; `ActorMesh3D` places a timeline's gun from the sequence's samples
  (`_sequence.at`), so the game never reads it.
- **Open:** `gun_cuts.py`'s AUTO rule (above, (c)). The location lock was asked and done (below).

## Late night: every timeline's bones locked in location

The Director: *"Trava todas"* (asked: "Travo a location dos ossos (menos o Hips) em todas as timelines?").

- **The 60 timelines** (`ASSETS/MODELS/actors/agent/{female,male}/work/SEQ_*.blend`, female 31, male 29; all tracked and clean before):
  `lock_location` on the 64 bones but the Hips, by `tripo_pose_lab.lock_locations` (new). Turning several bones together about the Median
  Point pivot now turns each in place (as Individual Origins does, as the game plays it); the keyed curves and Python assignments are
  untouched, the lock is the viewport's.
- **Proof, per file:** a scratch fingerprint before and after a save and reopen (the scene and markers, objects with parents, matrices,
  modifiers, constraints and custom properties, armature bones, pose channels, every action's keys and handles, meshes with their shape keys,
  texts): 60 of 60 unchanged but the 64 locks, one armature each, no bone locked before. The fingerprint was earned first: a negative control
  (one key moved 0.001, one lock flag, one shape-key vertex) was caught three times. Read-backs after the lock: the female 20 identical to
  before it (the sequence and its 11 pose files), the male pistol draw identical to HEAD's (the sequence and its 4 pose files).
- **The builders lock what they write**, before saving: `tripo_pose_lab` (`sequence_new`, `throw_new`, `draw_long_new`, `run_start_new`,
  `run_stop_new`, `walk_stop_new`, `draw_crouch_new`, `crouch_new`, `rebase_idle`), `family_lab` (`seq`, `in_step`, `raise_from_gun`),
  `long_gun_pose._save` (so every `launcher_draw` command). Run: `launcher_draw.py zero_moves` on an UNLOCKED timeline (HEAD's 19) saved it
  with 64 locked and the Hips free. The other builders' calls compile but were not run (each needs inputs of its own). A timeline made from a
  locked one keeps the lock anyway.
- **Not locked:** the `FAMILY_*` lab scenes (his hip / aim grips; locked the next day, below) and the `POSE_*` files: not timelines.
- **Git cost:** the 60 old versions pack together to 11 MiB (they share the figure); the locked ones add ~0 beside them.

## 2026-12-01: the FAMILY lab scenes locked too

The Director: *"Trava também"* (asked: "Travo também as cenas FAMILY_* de pegada (hip/aim)?").

- **The 12 lab scenes** (`ASSETS/MODELS/actors/agent/{female,male}/work/FAMILY_*.blend`: female H1 aim, H3 snipers aim / hip; male H1 aim,
  H3 aim, launchers hip, rifles aim / hip, sci-fi aim, shotguns aim, snipers aim / hip). All untracked, so each was copied first to
  `temp/h3_family/lock_family/backup/<fig>/` (md5 checked, 12 of 12). Inside: 106 armatures, every one the 65-bone Mixamo rig, no actions,
  no bone constraints, none locked before. Each got the lock on its 64 bones but the Hips; no Blender was open.
- **Proof, per file:** the timelines' fingerprint, plus a wider comparison (the scene's custom properties, every object's material slots,
  every material by name, the images, the labels' text, the collections, the world) and every pose bone's four lock fields. Unchanged but
  `lock_location` (False to True on 64 bones per Agent, the Hips untouched, rotation and scale locks untouched), with one exception that is
  any save's: **Blender writes no data that has no user**, and these scenes carried zero-user materials, now gone. They are 3 to 9 per
  file: import duplicates (`Body.001`, `Drum.001`, `Hook.001` in both H1 scenes; `Black.00x`, `Grey.00x`, `Main.002`, `White.002` in the
  snipers' four; `Black.001`, `DarkMetal.001`, `DarkWood.001`, `Metal.001`, `Wood.001` in `H3_aim` and `H3_SCIFI_aim`) and, in those two,
  four `_tex` body materials (`Body_Hair_tex`, `Outfit_Belt_tex`, `Outfit_Shirt_tex`, `Outfit_Trousers_tex`), so the four body images they
  named fall from 2 users to 1 and stay packed. Nothing pointed at any of them (the user map is empty); a plain save of `H3_SCIFI_aim` with no
  lock drops exactly the same. How they got into the files is inferred, not traced: written at a save where a mesh that was itself not
  written (a replaced gun's) still used them.
- **The external paths:** every image is packed, no libraries, so saving the copy in `temp/` and putting it back breaks no path (checked
  for the timelines of the night too: the one external path, in her 20, is an absolute reference to the male's file, the same before).
- **Read-back:** `family_lab readback` on the original and on the locked copy reads the same, the file's own name aside (`H3_LAUNCHERS_hip`
  4 models, `H3_SCIFI_aim` 5). H1's read-back fails on both alike: its sources are named by the layout before 2026-11-19 (`ASSETS/MODELS/
  sources/...`), as the plan's §11.6 already records.
- **The builders:** `family_lab.lock_all_locations()` (every armature of the file) before the save of `build`, `build_long` and `swap`. Run:
  a new H1 line (17 Agents) and a new launchers' hip line (4) built into `temp/h3_family/lock_family/test/`, and `swap` (a launcher swapped
  for itself) on a copy of the unlocked original, each saved with 64 locked per Agent and the Hips free.
- **Still unlocked:** the `POSE_*` files (9, the pistol's pose labs, last saved 2026-11-08/09).
- **Seen, not changed: the moves the lab scenes already hold.** Every scene keeps the bone locations of the timeline it was frozen from, as
  that timeline was then: equal to 0.0000 cm on every moved bone, read at the same marker (her H1 = her `SEQ_draw_pistol_FEMALE_arm6` at
  `aim`, 30 bones; the male H3 scenes = his `SEQ_draw_shotgun_MALE` at `aim` / `hip`, 22 finger bones up to 0.96 cm; her snipers = her
  shotgun's 3, up to 0.28 cm; his H1 none). The shotgun timelines show 3 to 5 more moved bones today, but below 0.00005 cm: float noise.
  The oldest scene (`H3_aim`, 2026-11-23) has one finger (right middle 1) 0.1 cm off the shotgun timeline as it is now. Her pistol timeline
  moves BOTH arms by the same amounts (forearms 0.95 cm, upper arms 0.32, hands 0.13), most likely a two-arm turn about the Median Point.
  The rifles' last Agent (the bullpup, re-posed by him for its own grip on 2026-11-24) has finger moves of its own (aim: 9 bones differ from
  the first Agent's, up to 1.04 cm; hip: 4, up to 0.92 cm). None of this reaches the game (rotations and the Hips' position only); the
  Director's ruling below keeps it.

## Close (2026-12-01)

The Director: *"tudo ok o importante é chegar certo nas próximas poses. vamos documentar tudo e encerrar a sessão"*.

- **Ruling:** the location moves already in finished timelines and lab scenes stay as they are; what matters is that the NEXT poses arrive
  right, which the lock and the builders that save locked now see to (the 11-28 convention, location 0 after the idle, still applies to the
  new weapons' timelines).
- **Commits:** `9d736909` (her three draws carried from his, in the game), `4efb2a16` (his evening pass), `c992aae1` (docs: he re-poses the
  20's appear), `122baf7d` (his appear fix; her 20 / 21 finger moves zeroed), `9c75e956` (the 60 timelines locked; the timeline builders
  lock), `2b5e2de4` (the 12 lab scenes locked; `family_lab` locks), and this record's close.
- **Open for the Director** (asked before, not re-asked): his 21's gun keys stop (AUTO_CLAMPED) at lift and join while the arm passes
  through them (AUTO): intended? His 20 keeps dead curves of the removed `LongDrawFix_*` keys (they play nothing).
- **Open in the tools** (found, not changed): `gun_cuts.py`'s game read still rests a marked stop whose keys are all AUTO (the read-back
  passes it since 11-29); `tripo_pose_lab.sequence` writes a hidden gun's stale placement into the pose files' `props` (the game places a
  timeline's gun from the sequence, so it never reads them); H1's lab file names its sources by the layout before 2026-11-19 (§11.6).
- **Next:** the launchers' list: the launcher 20 renders almost black (its one dark palette texture: check it is the model), the holster
  as the draw reversed, the MV-6 v2 conventions in the plan. Then the long guns' list (`MOVEMENT` §11.6): the snipers' hip shot in the
  engine, the H3 rows without a timeline of their own; and once draw / hip / aim stand for every weapon, step 12 (the pump on the short stock
  and 02, the bolt on 09-12, then the reloads).
