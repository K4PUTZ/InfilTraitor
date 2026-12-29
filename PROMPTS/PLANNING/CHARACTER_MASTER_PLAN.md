# CHARACTER_MASTER_PLAN
## The Agent — Model, Rig, Poses, Animation, Layering — v2.1

> ⏭️ **2026-11-08 (later) — PROVISIONAL (Director): both sides of the coat wear the outer colour on both LIGHT Agents (`tripo_coat_one_colour.py`): the lining that comes out through the outer wall on the LIGHT no longer shows; §7a has the ruling, `docs/production/technical_debt.md` the evidence and the work owed to the optimization phase (M7.0).**

> ⏭️ **2026-11-08 — the faces are DONE: both painted by the Director by hand (a layered PSD with the UV lines as a guide) and installed in the LIGHT Agents; the shirt's "lining" seen in Blender is the `_Coated` pieces poking through the whole ones (the whole shirt alone is clean), and the dark patches on the faces are Blender's shading, not the maps; the shirt's / trousers' defects were not reproduced and are parked (the Director). NEXT (§7a): the lower face for the game camera, the male's neck, the dress variants in the chain, the in-game switch and tie, the factions' symbols. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-08_FACES_BY_HAND.md`.**
> ⏭️ **2026-11-07 — texturing (§7a, `ACTOR` D108 proposed, built in practice): the POLICE dress is installed in both LIGHT Agents (blue shirt, white tie, denim jeans, the mustard coat with its black lining, a first police emblem); the coat is CLOSED (the lining stays inside: D94's lining gap and the coat's two sides, `tripo_coat_sides.py`); the female's face retouched. NEXT (§7a's list): the Director paints the faces by hand (`ASSETS/MODELS/actors/agent/<fig>/work/FACE_PAINT_<FIG>.blend`), then the shirt's and trousers' defects, the lower face for the game camera, the dress variants in the chain. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-07_TEXTURING_POLICE_COAT_SIDES.md`.**

> 🧭 **2026-11-06 — the TEXTURING plan (TX-0 to TX-6, §7a; proposed decisions in `ACTOR` D108, awaiting the Director).** Measured: the male's FULL face has 4x the female's triangles (2 044 vs 518 in the face region, median edge 3.5 vs 5.9 mm) and 2.7x her drawn detail at the SAME texel count in Tripo's 4096 atlas; both LIGHT heads are 750 tris. In the game the face is ~10x9 px. Next: TX-1 (the pieces the game draws white get their maps), no face regenerated before TX-5.

> ⏭️ **2026-11-05 — next, by the Director's order: the female's `walk` corrective, the male's three clips and the transitions between idle / walk / run (MOVEMENT), then texturing (ACTOR), then the models in the game and on the Moto. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-04_BASE_TRANSITION_CORRECTIVES.md`; decisions `ACTOR` D99-D103.**

> 🧭 **2026-11-04 — before the T_HAND topology match (`ACTOR` D97, D98).** The A takes the T_HAND's topology by script, never by hand: the transition needs the same vertex in both poses, and the check is whether any welded vertex was far from its partner in the A. The weld halves Blender's count but the GLB falls only 8 % (male) and 6 % (female), triangles 4 % and 2 %: the exporter splits a vertex again at every UV seam and hard normal. By its face counts the male's T_HAND carries the hidden-face deletion, so the A loses those faces too. LIGHT does not come from these files, so nothing of this reaches the game unless LIGHT is rebuilt from them, and then the Moto decides. `ASSETS/MODELS/` was cleaned the same day (`sources/`, `history/`, `fit/` carry a `.gdignore`; layout in its README). The backpack under the coat goes to a later milestone (Director). The hero tools and the bench's Quaternius modes left the tree the same day (`ACTOR`'s top note); what this plan says about them is history. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-04_CLEANUP_TEMP_BANK.md`.

> 🧭 **2026-11-03 — the T pose as a working state, the exact way back, the hidden faces (`ACTOR` D97, D98).** The T pose is where the armpits and shoulders are fitted, never a game state: `tripo_fit_from_tpose.py` returns a T edit to the A exactly (2·10^-7 m) and what only matters at the T is kept in a `TFix` shape key (the A rest stays the original; the game drives it, MV-4, later). The Director finished both T poses WITH their coats by hand (`COAT_FIT_<FIG>_T_HAND.blend`, 17 k vertices merged by distance): matching their topology to the A is the next step. Scope of the models, stated by the Director: REPLACED = hair, hat, coat, belt (+ buckle), shoes, tie; KEPT = trousers, shirt (a new texture only), no sock mesh. Faces of the kept pieces never seen in any pose x view: male shirt 30 %, trousers 11 %; female 8 %, 1 % (the pixel gate passes with a one-ring margin: 5 / 0 pixels); in no build yet. The hair crosses the male's collar, left on purpose. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-03_TPOSE_FIT_HIDDEN_FACES.md`.

> 🧭 **2026-11-02 — the coat: the sold mesh, the emblem zone and the redo of the dressing (`ACTOR` D95, D96).** Build steps, committed (the GLBs they make are not): `tripo_coat_regions.py` + `tripo_surface.py` (the textures, before `tripo_coat_push`), the tests `COAT_WELD` / `COAT_MERGE`, `tripo_coat_decal.py` (the emblem ZONE: `DecalUV` + `DecalMask`, written once per mesh; D95 wires it into `build_agents.sh` before the push bake and moves the push direction out of UV2). NEXT, in order: the decal pipeline test on the current dressing, then the dressing redone from `COAT_BASE` with the Director's hands, then the LIGHT version. The coat on the Agent is NOT yet what we sell (D96).

> 🧭 **2026-11-01 — the Agents are built, FULL and LIGHT (`ACTOR` D91-D93).** `build_agents.sh` makes `official/AGENT_<FEMALE|MALE>.glb` (19.8 k / 25 k tris) and `AGENT_<..>_LIGHT.glb` (the dressed set 4.6 k tris, the ~5 k target of this plan; each piece reduced offline, welded first, with its own head map). Finished by measurement: the coat's masks spare a front strip and the lapel shards, every open armhole is closed, the armpit V has a panel. **Moto: the light Agents cost half of the shipped agent per figure (+3.0 ms for 9 against +5.8); the full ones are for the showcase.** Open: the Godot adapter (T4: `ActorMesh3D` on the 65-joint rig, palette and painted-map shader), their cost with textures and real clips, the clips themselves (`MOVEMENT` MV-1's review sheets).

> 🧭 **2026-10-31 — the Agent's PRIMARY slots and the coat's emblem (`ACTOR` D89, D90).** Seven primary slots (shirt, trousers, shoes, belt,
> tie, overcoat, hat), one 3-D style each; a variant changes colour, print and material only. The clean base is the basic dress (shirt,
> trousers, shoes); its two files await the Director (D89's proposal). A faction's emblem is a decal projected in a UV channel of its own, the
> logo alone: sharp at every size, it shows in motion what the plain coat hid, the coat's back weights pulled by the arms (owed, D90). Before
> a primary carries a print it needs clean UVs and clean weights. Lab: `tools/research/coat_decal_lab/`. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-31_PRIMARY_ITEMS_COAT_EMBLEM.md`.

> 🧭 **2026-10-26 — the build moves to TRIPO (`ACTOR` D85).** Every character is a whole model generated and auto-rigged by Tripo (paid plan, Mixamo
> skeleton, 65 joints, 4 influences, Tripo's own clips); our code adapts to that rig. The hero track below (`tools/asset_generation/hero/`, the
> Quaternius body and the 65-bone UE skeleton) is no longer extended. The Tripo tools live in `tools/asset_generation/tripo/` (first:
> `tripo_coat_weights.py`, a long coat's auto-weights cleaned). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-26_TRIPO_PIVOT.md`.

> 🧭 **2026-09-27 — reorganization pointer.** The build now targets D64's live-mesh rig, executed by `RENDER3D_MASTER_PLAN`'s `R3D-ACTORS` track. Read `RENDER3D_MASTER_PLAN` for current status.

> 🧭 **2026-10-21 — the HERO costume track (new body, new costume, a face, a mask).** The Director asked for a richer, agile character built from free
> CC0 parts: the free Quaternius Universal Base (Superhero body, 65-bone UE skeleton) + Universal Animation Library (43 actions, same bone names), remodelled to
> an agile silhouette ("B"), and dressed with OUR OWN costume (no CC0 suit exists to download). **Decisions are `ACTOR_MASTER_PLAN` D70-D77** (D77, 2026-10-21: the hat IS the mask; v5 = draped cloth, a real fedora, hair + optional beard, contrast collar and a real tie; record `PROMPTS/DONE/RESUMO_SESSAO_2026-10-21_HERO_V5.md`) (the three costume
> layers and the absorbed coat; the mask; the stationary cloak; one master + one ~5k game LOD; delivery of cosmetics; the face blend shapes; the first mask
> model). **Build:** `tools/asset_generation/hero/` (`hero_lean_export.py`, `hero_remodel.py`, `hero_tailor.py`, the older `hero_dress.py`), bench
> `godot/scripts/debug/actor_viability_bench.gd` (scenario op `actor_bench`). **Record, numbers and open items:**
> `PROMPTS/DONE/RESUMO_SESSAO_2026-10-21_CHARACTER_HERO.md`. This plan's own bone set (§4.2, 20 bones) is NOT what the hero uses: the hero keeps the pack's 65-bone
> skeleton, and `ActorMesh3D` still needs an adapter before it can wear it.

> ⏭️ **2026-09-23 — the agent becomes a LIVE mesh (`ACTOR` D64, Director).** Measured in `RENDER3D_MASTER_PLAN` R3D-SPIKE-3D: the rig joined into one
> skinned mesh with the walk keyed as an action (`tools/asset_generation/r3d_live_rig_export.py`, the same `p3_walk_export`
> phases), lit by the board's cell planes, costs +1.0 ms for 9 walking figures on the Moto. The model, rig and poses this plan
> built stay the source; what retires for gameplay is the FRAME BAKE (atlases, normal maps, D17's relight). No `.blend` holds an
> action, so every motion is keyed from the p3 scripts. The build is `RENDER3D` R3D-ACTORS.


**Status:** 🟢 **Part 0 CLOSED · Part 1 BUILT · re-reordered 2026-08-15 by D55,
which reverses D48.** Execution plan for the living-beings track
`ACTOR_MASTER_PLAN` (reopened 2026-08-13, decided 2026-08-14 as D32–D45,
extended 2026-08-15 as D46–D58). It replaces that plan's deferred Parts 1, 3
and 4, which were stubs, not designs.

| | State |
|---|---|
| **Part 0** — the two spikes | ✅ **CLOSED.** S1: ASTC yes, ETC2 no. S2: turn settled (D46), corner settled (D47) |
| **Part 1** — base model + rig | ✅ **BUILT 2026-08-15.** 20 bones, 36 parts, verified exact T-pose, 7 sockets (**8 with `head`, added by D53**). Its ART is superseded; its RIG is the base |
| **Part 2** — minimum viable agent | ✅ **CLOSED 2026-08-16** (§"THE SWAP"). The vector placeholder is gone (`agent.gd`'s own header records it): the baked figure draws at three postures and four facings under room light. Firearm aim mode (`WEAPON` §6c) and W-PRECOOK shipped on it on 2026-08-19/20. *This row read "IN PROGRESS" until 2026-09-15, a month after the body of this plan closed the Part.* |
| **Part 8** — showcase model | ⏸ **DEFERRED by D55**, and may ship as 2D. Its preparation stands: start scene BUILT, D49/D50/D51 unchanged |

⏭️ **2026-09-15:** the board moves to Godot 3D
([`RENDER3D_MASTER_PLAN`](../DONE/RENDER3D_MASTER_PLAN.md)). The figure's pipeline is unchanged,
and D26's bake camera is that board's camera. How the figure gets depth against walls is
decided in R3D-4.

**Phase rule (D54):** Alpha closes the character's **mechanics**; detail and
finish are Beta. A deliverable is complete when the mechanic reads on screen —
an unfinished surface is not an Alpha defect, and a beautiful model that cannot
hold a weapon is not Alpha progress.

**Baseline:** VERSION 0.9.102 (`verified/v0.9.102`, "Alpha Character
Brainstorm"), `main` at `ce40e79f`.

---

> ## ✅ THE PIPELINE IS PROVEN — Director, 2026-08-16
>
> *"Está ficando muito bom. […] para a nossa intenção aqui de avaliar proporção e
> viabilidade da nossa pipeline de criação, já serve esse mecanismo. Então
> podemos concluir que nosso workflow vai funcionar."*
>
> Rig → posed GLB → Godot bake → relit sprite → the playable agent, at three
> postures, four facings and a 32-phase walk, gated end to end. **Proportion and
> viability are closed questions.** What remains is the QUALITY of the motion —
> *"ainda parece mecânico, falta molejo"* — and that is now
> [`MOVEMENT_MASTER_PLAN.md`](MOVEMENT_MASTER_PLAN.md)'s subject, not this
> document's. This plan keeps the figure; that one keeps what the figure does.

## 0. Ownership boundary — read before editing either document

| Document | Owns | Wins on |
|---|---|---|
| [`ACTOR_MASTER_PLAN.md`](ACTOR_MASTER_PLAN.md) | the **decision register** (D1–D58) and the objects track | *what was decided, and by whom* |
| **this plan** | the **execution** — what gets built, in what order, which test gates which stage, what "done" means | *how it is being done* |

D32–D58 are cited here by number and **never restated in different words** —
that is how two documents drift. If this plan seems to contradict a D-row, the
D-row is right and this plan is a bug.

**Companions:** [`WEAPON_MASTER_PLAN.md`](WEAPON_MASTER_PLAN.md) (aim mode,
W-PRECOOK — both gated on Part 2 below), `docs/DESIGN_MASTER_PLAN.md` (§8 cover
states, §9 damage, §10 armour tiers — the gameplay this plan renders),
`docs/history/BAKE_SYSTEM_REFERENCE.md` (bake canon; D38 records exactly how
much of it applies here, which is less than it looks),
`docs/production/milestones.md` → GAMEPLAY-01 and MONET-01.

---

## 1. Why this plan exists

**Written 2026-08-14, and its premise is now history — kept because it is what
the plan was answering.** *The agent today is a 44×61 px vector box outline drawn
by `_draw()` (`godot/scripts/agents/agent.gd`), with three posture shapes, no
facing, and no connection to any art pipeline. There is nothing to inherit and
nothing to extend — the character is the last major system in the game with no
representation at all.*

**As of 2026-08-16 that `_draw()` is gone**, and the pipeline the plan asked for
is Director-ratified as working (see the banner above). What the plan is
answering now is quality and coverage, not existence.

Three things are waiting on it, and none of them is cosmetic:

1. **Firearm aim mode** (`WEAPON_MASTER_PLAN` §5c / D31–D36) needs an agent that
   holds a weapon.
2. **W-PRECOOK** (`milestones.md` → GAME-01, last item) needs the same.
3. **Every gameplay verb in GAMEPLAY-01** — cover, peek, prone, stealth mode,
   the distraction verbs — currently has no way to read on screen.

---

## 2. The decisions this plan executes

Pointers only. Full text in `ACTOR_MASTER_PLAN` §2.

| D | One line | Where it lands here |
|---|---|---|
| **D32** | Identity lives outside the body; two fixed archetypes sharing skeleton, pose library and animation timing | §3, §4.2, Part 6 |
| **D33** | Gameplay silhouette shows tier; big model shows identity; appearance changes by silhouette *class* (Diablo 1), not per item | §4.5, Part 5, Part 8 |
| **D34** | Only archetype × silhouette class may multiply; layers are additive; colour is free | §8 |
| **D35** | Source is a **rigged low-poly mesh**, action-figure read, gangster/Michael Jackson | §4 |
| **D36** | Cosmetics express state, never grant it; a purchasable indicator needs a free fallback | §9 #4 |
| **D37** | Hood and cape are back-mounted; deploying the hood opens a reduced-visibility mode | §4.3, Part 4 |
| **D38** | The bake **compositor** does not transfer; the resolver ladder and B1/B3/B6 discipline do | §5 |
| **D39** | Poses are keyframes; **animation between them is the deliverable** | Part 3 |
| **D40** | Clothing is baked into the silhouette class; the weapon layer indexes on **grip** (~3), not pose | §8, Part 4 |
| **D41** | Guards are nearly free — one body, uniform + tint, authored head turn | Part 7 |
| **D42** | The binding constraint is **RAM, not CPU**; variants are mutually exclusive at runtime | §8 |
| **D43** | Cape is a synced animated layer; variants are tint over **one** shared motion | Part 4 |
| **D44** | **Four facings, permanently** — a diagonal step is two orthogonal GU steps | §4.6 |
| **D45** | Mirroring rejected; turn smoothness is game-feel, settled by a real test | Part 0 S2, Part 3 |

---

## 3. The character, concretely enough to model against

**Who he is** (D32): a cunning operator — socially fluent, reads between the
lines, persuades and deceives. A double agent. After the campaign, renegade to
both the corrupt police and the drug lords, and **motivated by something
renewable, never resolvable** — a trauma/revenge spiral is both the cliché the
Director rejected and a structural failure under `DESIGN_MASTER_PLAN` §19 Rule 1.

**How that reads on screen:** not in a face — the identity lives in lore,
abilities, movement style, technology and contacts. What the body carries is
**cadence**. The tonal anchor the Director gave is a trickster with humour
(*"olha o passarinho"* as a way to neutralise a guard), which rules out the
brooding-operative posture language entirely.

**Art direction** (D35): action figure — visible joints, swappable parts,
low-poly, **not** realistic and **not** the robotic reference the Director
supplied. Crossed with gangster / Michael Jackson: elegant but stealthy, able to
move between two worlds. Note this is the *same* reference D16 named on
2026-07-26 (Moonwalker arcade pose/silhouette language); the direction has been
stable since July.

**Why action figure is load-bearing and not just taste:** a figure with visible
joints and detachable parts makes D34's layering (hood on the back, weapon in
the hand, pauldron on the shoulder) read as *native construction* rather than as
compositing artifacts. The art style and the architecture agree.

**⚠️ Read that paragraph with D52, which splits it.** D52 keeps the
*detachable parts* half — that is the half doing the work above — and declines
the *visible joints* half as surface finish. The figure is stylised, not a toy:
the reference set is Sonic's volumetric cartoon against Moonwalker's human
silhouette, with Dick Tracy, Bond and TF2's Spy as the tailoring language. **The
practical consequence for anyone modelling against this section:** do not assume
a joint seam is available to hide a form transition behind. D52 records the
session where exactly that assumption was used to argue a procedural hand was
easy, and had to be withdrawn.

**The costume itself is D53** — a reversible white/black overcoat, blue shirt
and armband, white tie, all-black suit and hat, flipping to a hooded balaclava
silhouette for an AP cost. It is cited here and not restated; §4.3 records the
one socket it added, and §4.5 records why it is not a silhouette class.

---

## 4. The asset to build

### 4.1 Format and loading
glTF (`.glb` or `.gltf`), loaded at runtime through
`GLTFDocument.append_from_file()` + `generate_scene()` — no Godot editor import
step. This path is **already proven** by the Showcase shotgun (ACTOR Part 5a)
and the grenade (D24).

### 4.2 One skeleton, two archetypes
D32 requires the masculine and feminine archetypes to **share skeleton, pose
library and animation timing**; they differ in mesh, proportion and head. That
is what keeps them one character in two bodies, and it is what keeps the pose
and yaw terms of §8's budget **shared instead of doubled**.

Consequence for authoring order: **the skeleton is authored once, first**, and
the second archetype is a mesh retarget onto it — never a second rig.

Minimum bone set, driven by the poses §4.4 requires — **proposed, not ratified**
(§9 #1): root · hips · spine · chest · neck · head · (shoulder, upper arm,
forearm, hand) ×2 · (thigh, shin, foot) ×2. ≈ 20 bones. Prone and full-cover
crouch are the two poses most likely to demand more.

### 4.3 Sockets — the anchors the layer system composites against
Named attachment points, exported with the model, resolved **per (pose, yaw)**
so the compositor never guesses:

| Socket | Carries | Rigid? |
|---|---|---|
| `hand_R` | weapon (grip-indexed, D40) | rigid |
| `hand_L` | off-hand / two-handed grip | rigid |
| `back_upper` | hood, cape/overcoat (D37) | **hood rigid; cape deforms — D43** |
| `chest` | medals | rigid |
| `shoulder_L` / `shoulder_R` | pauldrons | rigid |
| `arm_L` | armband | rigid |
| `head` | hat (**added 2026-08-15 by D53**) | rigid |

The cape is the one deforming attachment and is why D43 gives it a synced
animation instead of a rigid composite.

**Why `head` was added, and it is the only structural change D53 required.**
Part 1 modelled the fedora as part of the body mesh, which is fine for a hat
that never comes off. D53's disguise flip requires exactly that — the hat is
removed and stowed — so it has to be a layer. **Nothing else in D53's costume
needed new structure:** the hood and the overcoat were already `back_upper`
(D37/D43), the armband was already `arm_L`, the white⇄black inversion is one
geometry under a colour uniform (D34, free), and the stowed hat is this layer
switched off rather than stowed geometry to author.

### 4.4 The pose set
Not invented here — every entry below is demanded by an already-ratified
mechanic:

| Pose | Demanded by |
|---|---|
| idle (standing) | `agent.gd` posture STANDING |
| crouch | `agent.gd` posture CROUCHING; §8.2 half cover |
| prone | `agent.gd` posture PRONE; §8.2 minimal cover |
| against-cover (full) | §8.2 full cover |
| peek | §8.3 |
| weapon lowered / ready / aimed | §8.7 aim mode; D40's three grips |
| death | §9.2 — *"a distinct death animation"* is explicitly required |
| hood up / down | D37 |

**"~8 per activity" (D3) remains a working figure, never an enumeration.**

### 4.5 Silhouette classes, not outfits
D33/D40: armour is a **class of dressed body**, not a garment layered over a
naked one. `DESIGN_MASTER_PLAN` §10.1's seven armour tiers map onto **3–4
silhouette classes** (the Diablo 1 precedent: ~3 visual classes across dozens of
items), with colour and rigid adornments carrying the rest of the
differentiation. The exact count is §9 #2 — the single number that most moves
§8's budget.

**D53's two disguise states are NOT two of those classes.** This is the
distinction that keeps the costume free, so it is worth being exact about where
each piece lands: the **dressed body is one and the same** in both states — the
all-black suit — while the coat and hood are `back_upper` layers, the hat is the
new `head` layer, and white⇄black is a colour uniform. Nothing in the flip
touches `archetype × silhouette × pose × yaw`, which §8 names as the only
multiplicative term. Had the flip been modelled as two dressed bodies instead,
it would have **doubled** that term for a change the player reads as one garment
turning inside out.

### 4.6 Facings
**Four, permanently (D44).** N/E/S/W. On-screen yaw is `facing − perspective`,
cyclic, so four facings across four room perspectives is four distinct yaws, not
sixteen. **No mirroring (D45)** — at four facings it saves one set in four while
inverting every asymmetry, and a mirrored frame would additionally need its
normal map's R channel negated.

### 4.7 Scale — ✅ SETTLED 2026-08-14 (closes §9 #3)

**The Director's spec, which is what finally made this derivable:** standing,
slightly **taller** than a slice, so hunching drops him into full cover behind
the 8 voxels; crouched, ~2/3 of a slice, *"5 or 6 voxels"*; prone, 2–3 voxels of
cover.

If the 1.80 m figure stands at ~9 voxels, one voxel is **0.20 m** and everything
else follows with no second guess:

| | voxels | metres | px (`VOXEL_STEP_PX` = 20) |
|---|---:|---:|---:|
| 1 voxel | 1 | 0.20 | 20 |
| **SLICE** (`LEVELS_PER_STOREY`) | 8 | 1.60 | 160 *(`WALL_FLOOR_STEP_PX` = 158)* |
| standing *(incl. fedora)* | 9.8 | 1.96 | 196 |
| crouched | 5.5 | 1.10 | 110 |
| prone | 2.2 | 0.44 | 44 |

**Verified, not asserted** — `tools/asset_generation/s2_posture_scale.py` poses
the rig and *measures* the evaluated mesh, failing loudly when a posture lands
outside the Director's band. Evidence:
`Screenshots/history/s2_posture_vs_slice.png`, with the wall banded per voxel so
the 8 units are countable in the picture rather than claimed in a caption.

**One consequence, and one CORRECTION to what was first written here.**

1. **The character is TALLER than a slice**, which reverses this section's
   earlier sketch (it assumed ~112 px, i.e. 70% of a storey). That sketch is
   superseded.
2. ~~"A 1.60 m storey is short for architecture — a deliberate
   readability-over-realism trade."~~ **WITHDRAWN 2026-08-14, same day, by the
   Director.** That sentence read a slice as a *storey in the architectural
   sense*, which it never was. **A slice is half a room.**

### 4.7b What a storey actually is — and why the character is deliberately big

*(Director, 2026-08-14: "Os andares não são jogáveis, eles servem para criar a
altura da cena... Por isso o uso da arquitetura de storeys. Não simbolizam
andares reais. Possivelmente um andar teria 2 SLICES (a altura de uma sala onde
cabe uma pessoa de 1,80).")*

**The storey stack is a scene-height device, not a floor plan.** Upper storeys
were never playable space — they compose the scene's vertical extent. So a slice
does not have to be room-sized, and reading it as one produced the false "trade"
above.

| | voxels | metres |
|---|---:|---:|
| slice | 8 | 1.60 |
| **ROOM = 2 slices** | **16** | **3.20** |
| standing figure | 9.8 | 1.96 |
| headroom above him | 6.2 | 1.24 |

A 3.2 m room is ordinary for the MVP's own three settings — corporate HQ,
industrial site, laboratory (`DESIGN_MASTER_PLAN` §14.3). **There is no
realism trade here at all.** Evidence:
`Screenshots/history/s2_room_two_slices.png` (slice boundaries drawn heavier
than voxel bands, so the 2-slice structure is visible rather than asserted).

**Why the character is deliberately large — the Director's argument, recorded
because it inverts the usual instinct:** *"ao fazer os personagens maiores,
estamos granularizando os voxels de graça... fazer um personagem que não usa a
altura seria desperdício."* The vertical space already exists and is already
paid for. A character that spans ~10 voxels instead of ~5 gets twice the
effective vertical resolution **at no cost to the world grid** — the grid does
not change, the character simply uses more of what is there.

**Vertical parallax, up AND down — already designed, and this plan does not own
it.** *(An earlier version of this paragraph called it "new and ownerless". That
was wrong; the Director corrected it the same day and the sources are below.)*

| Direction | Where it lives |
|---|---|
| **Up** | [`docs/ARCHITECTURE.md`](../../docs/ARCHITECTURE.md) §"Vertical Rendering and Parallax" — visual storeys move independently via small per-layer factors; upper levels slower, underground faster; plus future sky/skyline/city as render-only layers |
| **Down** | `DESTRUCTION_MASTER_PLAN` **D18** — cosmetic storeys at −2 and below (lava, water, smoke), never a `Slab`, glimpsed only through a crater "with a small parallax offset selling depth" |
| Foreground | `OCCLUSION_MASTER_PLAN` **O9** — foreground parallax decoration, deferred |
| Lighting | `docs/systems/lighting.md` — "Parallax structure (future) — visual depth without gameplay impact" |

The governing rule is already stated in ARCHITECTURE.md and it is the same one
[[upper-storeys-not-playable]] enforces: parallax separates **visual depth** from
**gameplay depth**, adding no navigation, AI or physics layer. That is exactly
why the character can be made large enough to spend the vertical space without
any of it becoming reachable.

**Cover is physical here and probabilistic in the rules** — the Director's own
XCOM reference: being behind the slice is not immunity. `DESIGN_MASTER_PLAN`
§8.2 gives each cover state a hit/damage multiplier, never a shield. The
silhouette decides what the *player reads*; the dice decide what happens.

`agent.gd`'s `SILHOUETTE_HEIGHT = 61.0` is now measurably wrong by more than 3×,
and ACTOR §7 #17 (`MESH_SCALE` never validated) finally has a referent.

### 4.8 Material and the colour trap
The bake emits a flat **unlit albedo** pass plus a **view-space normal** pass,
exactly as `actor_frame_bake_spike.gd` already does — lighting is applied at
runtime by `flat_normal_relight.gdshader`, never baked in (D17/D21).

**Flagged in advance because it has already happened once:** D31 measured the
pistol's baked albedo at RGB **(47, 46, 45)** — dark *and* fully desaturated, so
no amount of runtime light could produce colour that was never captured. The fix
was grading the source at bake time. **A character will hit the same trap.**
Measure the baked albedo's mean RGB before concluding the lighting is wrong.

---

## 5. Pipeline

```
rigged glTF  ->  pose/animation (rig-driven)  ->  bake rig  ->  frame pairs  ->  runtime
                                                  |              (albedo +      composite
                                                  |               normal)       + relight
                                            SubViewport +
                                          orthographic Camera3D
                                        ELEVATION 30 / AZIMUTH 45
```

**Reuse, do not reinvent.** `actor_frame_bake_spike.gd` is already a copyable
template referencing `CollectibleBakeConfig` (D26), and `GrenadeProp` /
`FloatingCollectible` are working runtime consumers of its output.

**The one constant that must not drift:** `CollectibleBakeConfig`'s
`ELEVATION_DEG` / `AZIMUTH_DEG`. D26 records that if a bake's camera angle
differs from that convention, D17/D23's runtime light-direction maths **breaks
silently** — no error, just wrong lighting.

**What D38 says transfers from the Baking System:** the discipline (B1 exactly
one path; B3 alpha from canon; B6 loud-fail) and `TextureResolver`'s
`user:// → default:// → material-only` ladder, which is the natural carrier for
per-player cosmetic delivery. **The compositor itself does not transfer** — it
emits `TileSetAtlasSource` pages for `set_cell()` and knows nothing of meshes.

**Known pitfalls already paid for elsewhere, listed so they are not re-paid:**
- Any tool computing geometry right after `add_child()` must
  `await get_tree().process_frame` first — `global_transform`/`AABB` on a
  freshly-parented `Node3D` is invalid for one frame. Bit `actor_part0_spike`,
  `showcase_panel` and `actor_frame_bake_spike` in turn.
- CLI-baked PNGs never pass the editor import scan, so `load()` fails on them;
  use the raw `Image.load()` + `ImageTexture.create_from_image()` helper.
- `actor_frame_bake_spike.gd` reloads the source model once per pass per frame
  (ACTOR §7 #20). Never measured as a bottleneck at 120 frames; **a character
  with a full animation set is where it would start to matter.**

### 5.1 Where the geometry comes from — the CC0 shortlist (D57)

D57 makes CC0 a **filter**, not a preference. The shortlist below was researched
2026-08-15; anything not on it needs its licence checked before import, and
every import is logged in `sculpt/ATTRIBUTION.txt` at import time per D51.

| Source | Why it is on the list |
|---|---|
| **Quaternius — Modular Character Outfits** | 62 separate modular parts. The repo already carries two Quaternius packs with `ATTRIBUTION.txt`, so the convention exists |
| **Blender Studio — Human Base Meshes** | 17 meshes, with hands, heads and feet as *separate* assets — the parts D56 needs at the fidelity D52 sets |
| **Sketchfab — Clothing And Character Kit 1.0** | face, hands, shoes, shirt, vest, trousers |
| **Sketchfab — Military Character Kit 1.1** | gloves, boots, modern gear |

**Two that fail the filter, listed because both are easy to adopt by mistake:**
**Meshy's free tier** publishes under **CC BY 4.0** — commercial use allowed,
but a permanent attribution obligation rides along with the shipped game — and
**SMPL-X / MANO**, which dominate any search for parametric hands, are licensed
for **non-commercial research only**.

**The legal point that inverts the intuition:** CC0 imposes no obligation to
alter anything. *"Change it a little so it doesn't look generic"* is therefore
an **art** requirement bounded by taste alone, not a licence requirement.

### 5.2 The two fronts (D58)

D58 splits the work so neither side waits on the other. **The constraint that
makes it real:** the technical front is built so the same assembly path works
whether joints read as visible or fused — that is a boolean/remesh step switched
on or off at the end, never an assumption baked into the machine.

| | Front A — conceptual | Front B — technical |
|---|---|---|
| Runs on | the Director's PC (RTX 3060 Ti 8 GB) | Mac mini M1 16 GB, Blender 5.2 LTS |
| Closes | stylisation degree, joint legibility, silhouette across D44's four facings, §4.8 palette, the §9 #2 class count, hat height | import + scale + assembly, so execution is mechanical once A lands |
| Inherits | **S1's rule: every concept is also checked at 196 px** — six variants were obvious at 8× and indistinguishable at ship size | §4.7's measured scale; the ruler is already in `agent_sculpt_start.blend` |

**Generative 3D stays on the PC as an experiment, never a pipeline dependency.** *(2026-10-26, `ACTOR` D84: the PC runs it now, in `D:\gen3d` (uv, Python 3.11, torch 2.7.1+cu126, Hunyuan3D-2mini, shape only) driven over JAMES's SSH (`ARCHIVE/wip/gen3d/pc.sh`); `hero_tailor.py`'s `COAT_SRC` takes the coat it makes as a SHAPE, re-cut to our body; the pipeline never depends on the generator, and a look-only licence never ships.)*
The Mac has no CUDA: Hunyuan3D's texturing path alone wants ~38 GB there and its
rasteriser fails **silently**, which is the worst failure mode this project has
a standing rule against (B6, loud-fail).

---

## 6. Part 0 — the two tests, before anything is authored

Director-approved 2026-08-14. **Deliberately split: only one needs an asset the
project does not have.**

### S1 — Normal maps under mobile texture compression *(runnable today)*
**The question:** D17's entire relight technique reads a normal map per pixel.
Lossy compression corrupts normals in a way that surfaces as **wrong lighting**,
not as visible blur — so it can pass a "looks fine" check and still be broken.

**No new asset needed.** `ASSETS/ISOMETRIC/source_assets/actor_bakes/shotgun_frames/`
holds **120 colour + 120 normal PNGs** (verified 2026-08-14), baked by the real
rig at the real camera angle.

**Method:** compress the normal pass to each candidate mobile format, relight
both the compressed and uncompressed versions through the real
`flat_normal_relight.gdshader` at an identical `light_dir`, and diff the lit
output — *not* the normal maps themselves, since the question is what the player
sees.

**⚠️ The pixel-diff gate must be EARNED first.** `CLAUDE.md` is explicit, and
this project has been burned: diff **two runs of the same code** before trusting
any number. On 2026-08-09 an identical-code capture differed by 36 733 pixels
until the wait was raised. A "0 pixel" claim from an unproven harness is noise
wearing a number.

### ✅ S1 — RUN 2026-08-14. Result: **ASTC yes, ETC2 no.**

Script: `godot/scripts/tools/s1_normal_compression_spike.gd` (windowed, real
Metal GPU, Apple M1). 4 frames × 3 light directions × 5 compression strategies =
60 measurements. Evidence:
`Screenshots/history/s1_normal_compression_comparison.png` (non-`auto_` name, so
the rotation cannot eat it).

**Both gates passed before any number was read.** Same-config re-render diff:
**0**, every frame, every light direction — the pixel-diff gate is earned. Every
light direction produced a reference luma spread of 200–227, far above the
validity floor, so no row is a D22-style "flat image" false pass.

| Strategy | worst maxΔ | avg meanΔ (÷255) |
|---|---:|---:|
| **ASTC, compressed as colour** | **96** | **4.08 (1.6%)** |
| ETC2, compressed as colour | 164 | 14.07 (5.5%) |
| ETC2 + `SOURCE_NORMAL` + Z-reconstruction | 96 | 20.59 |
| ASTC + `SOURCE_NORMAL` + Z-reconstruction | 92 | 21.24 |
| S3TC + `SOURCE_NORMAL` + Z-reconstruction *(desktop control)* | 127 | 22.38 |

**Verdict: D17 is safe to scale, on ASTC.** No uncompressed budget is needed, and
§8's RAM arithmetic **improves** rather than degrades — ASTC 4×4 is 8 bits/texel
against RGBA8's 32, a 4× saving on exactly the resource D42 names as binding.

**ETC2 is not viable for this technique.** meanΔ 14/255 with ~80% of silhouette
pixels shifted by more than 2, and a worst pixel off by 164. It is visibly
blotchy in the strip, not subtly so. **Product consequence, stated rather than
buried:** ASTC covers iOS A8+ (2014) and every Vulkan-class Android, while ETC2
is the older GLES3 baseline — so this result quietly argues for an ASTC-class
device floor. That is a Director call, not a technical one.

**The finding worth keeping — `SOURCE_NORMAL` is a CONTRACT, not a quality
setting.** The first run used it and measured it as *catastrophically worse*
(meanΔ 91). Cause: it packs the normal into two channels and expects the
consumer shader to rebuild Z, and `flat_normal_relight.gdshader` reads `.rgb`
directly, so it never held up its end. Testing it that way measured a mistake,
not the technique — the run was discarded and redone with a Z-reconstructing
shader variant. Even done correctly it loses: reconstruction caps the outliers
(164 → 96) but **raises pervasive error** (14 → 21), because `sqrt(1−x²−y²)`
forces Z ≥ 0 and our view-space normals include near-silhouette texels that
genuinely curve away. The production shader was **not modified** — the variant
lives inside the spike.

**Outcome:** D17 holds. The remaining unmeasured half of ACTOR §7 #28 — the
resident frame count once animation multiplies the pose count — is untouched by
this and still open.

### S2 — Mockup + animation fluidity *(blocked on an asset)*
**The question (D45):** how many intermediate frames does a turn need before it
reads as fluid — and at what point does a turn-based game start feeling
*sluggish* rather than smooth? This is judged by eye, by the Director. It is a
game-feel question, and no metric substitutes.

**Blocked, and the reason is verified:** the project has **no rigged humanoid**.
`actor_part0_spike.gd`'s synthetic humanoid is unrigged voxel blocks and cannot
turn; every mesh in `imported_models/` is a weapon or a grenade.

**Two ways to unblock — Director's call (§9 #5):**
1. **Generate it.** Blender is fully scriptable headless
   (`blender --background --python`, the `bpy` API): mesh, armature, weights,
   keyframed animation, glTF export. A mockup built to §4's actual spec —
   correct proportion, real sockets, four facings — tests what will ship.
   **Requires installing Blender; verified 2026-08-14 that it is not on this
   machine.**
2. **Source a CC0 rigged humanoid**, same provenance convention as the
   Quaternius weapons (per-pack `ATTRIBUTION.txt`, CC0 only). Faster, but a
   generic body has generic proportions, and fluidity judged on the wrong
   silhouette is a biased test.

**Deliverable either way:** one turn and one walk cycle at three candidate
intermediate-frame counts, played at real game speed, captured for the record.

### 🟡 S2 — UNBLOCKED AND RENDERED 2026-08-14. Awaiting the Director's eye.

Blender 5.2.0 LTS was installed the same day, so option 1 was taken: the mockup
is **generated to §4's spec**, not sourced generic.
`tools/asset_generation/s2_mockup_character.py` — **20 bones, 19 segments, 1.96 m
tall** (1.80 m figure plus fedora), standing on z=0, with all seven §4.3 sockets
exported as bone-parented empties. Output:
`ASSETS/.../imported_models/s2_mockup/` (`.glb` 52 KB, `.blend` 97 KB).

**Why a character was scriptable at all — the art direction made it so.** An
action figure (D35) is rigid segments on visible joints, so every segment binds
100% to exactly one bone: no weight painting, no falloff, no skinning artifacts
to hand-fix. The thing that normally makes a character un-scriptable is absent
*by art direction*. The joint gaps are the style, not a tolerance. This is the
same convergence D35 already records between the action-figure look and the
layering architecture — it turns out to extend to the tooling.

**The turn** (`tools/asset_generation/s2_turn_render.py`): a 90° facing change at
**0, 1, 3 and 7 in-betweens**, eased (a real turn accelerates and settles; a
linear sweep would flatter high frame counts by hiding the arrival beat), with
**head and chest running ahead of the hips** — because `guard_enemy.gd` turns
`vision_angle` at 1.35× `body_angle` and D41 ratifies preserving that read. A
rigid spin would have tested something the game does not do. Rendered at the
game's exact camera convention (elevation 30°, azimuth 45°), as GIFs at two
speeds (200 ms and 350 ms per 90°) so "too few frames" can be told apart from
"too slow", which look alike in a single clip.

**The cost, which is what makes this a real decision and not a polish call.**
Every in-between is a yaw that must exist as a baked frame, and yaw multiplies
the largest term in §8. At 2 archetypes × 3 silhouette classes × 8 poses:

| In-betweens per 90° | Distinct yaws | Body sets |
|---:|---:|---:|
| 0 (snap) | 4 | 192 |
| 1 | 8 | 384 |
| 3 | 16 | 768 |
| 7 | 32 | 1536 |

**⚠️ Declared substitution, not a silent one.** These frames are rendered in
Blender at the game camera — **not** baked through Godot and relit by
`flat_normal_relight.gdshader`. The question here is *motion cadence*, which the
camera angle and frame timing decide, and S1 separately established that the
relight path survives compression. **Nothing here is evidence about the runtime
pipeline** and must not be cited as such.

### Three corrections and one ceiling, 2026-08-14 (second S2 pass)

**1. The frame rate is 60, not 30, and nothing caps it lower.** No `max_fps`,
vsync or physics-tick override exists in `project.godot` or anywhere in
`godot/scripts/`. **60 FPS is the stated target** — `milestones.md` M7.0
("60 FPS on 5-year-old devices"), `docs/systems/movement.md`, and
`lighting_runtime_pipeline.md`'s 16.67 ms budget. The "24 fps" in ACTOR is a
*bake frame count*, and D26 already corrected that exact category error once.

**2. THE DISPLAY CEILING — this is what bounds "more smoothness".** A sprite
frame cannot be shown for less than one rendered frame, so a turn of *D* seconds
at *F* fps can display at most *D×F* distinct frames. Everything past that is
RAM spent on images the player never sees:

| Turn duration | Max displayable frames @60 fps | Max useful in-betweens |
|---|---:|---:|
| 200 ms | 12 | 10 |
| 350 ms | 21 | 19 |
| 500 ms | 30 | 28 |

Conversely: 7 in-betweens need ≥150 ms to show at all, 15 need ≥283 ms, 23 need
≥417 ms. **Since the Director ruled the turn duration need not be fixed, only
coherent and cheap, the two knobs are linked and neither is free alone.**

**3. "We have RAM to spare" was NOT established by S1** — and the correction
matters, because a decision was about to rest on it. S1 measured *compression
fidelity*, not headroom: it showed the relight survives ASTC, which yields a 4×
saving against RGBA8. It never measured a resident set, and ACTOR §7 #28 still
listed that as open. **Now measured** (`s2_resident_memory_probe.gd`, real Godot
compression, not a spec sheet), for the one loadout D42 says must be resident —
guards add ~0, being the same frames under a different tint (D41):

| yaws | in-betweens | frames | 96×128 | 128×160 | 160×192 | 192×256 |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 0 | 96 | 2.2 MB | 3.8 MB | 5.6 MB | 9.0 MB |
| 8 | 1 | 192 | 4.5 MB | 7.5 MB | 11.2 MB | 18.0 MB |
| 16 | 3 | 384 | 9.0 MB | 15.0 MB | 22.5 MB | 36.0 MB |
| 32 | 7 | 768 | 18.0 MB | 30.0 MB | 45.0 MB | 72.0 MB |
| 48 | 11 | 1152 | 27.0 MB | 45.0 MB | 67.5 MB | 108.0 MB |
| 64 | 15 | 1536 | 36.0 MB | 60.0 MB | 90.0 MB | 144.0 MB |

Frames = 8 poses × 3 (poses plus the transitions between them, D39 — the ×3 is a
flagged placeholder, not a measured multiplier). **The Director's conclusion
turns out to be right and the premise wrong**: at a plausible canvas the whole
resident character set is tens of MB, so the smoothness decision is not
RAM-bound. What is still unmeasured is **device headroom** — what a real phone
has spare beside the voxel tilemap and atlas pages. That needs an on-device run
and must not be inferred from this table.

### Real size — the shotgun in the mockup's hand

*(Director: "queria ver em tamanho real na mão do personagem em cena pra
decidir.")* `tools/asset_generation/s2_weapon_in_hand.py`. Evidence:
`Screenshots/history/s2_real_size_decision_sheet.png`.

**At 1:1 the compression difference is invisible.** The 8× strip that made ETC2
look blotchy was the right view to *find* the artifact and the wrong one to
decide it mattered — at the shotgun's real 66×33 px silhouette all six variants
read the same. **Two limits on that, stated rather than glossed:** a character
sprite is ~126 px tall, roughly 4× the shotgun's height, so this does not
transfer automatically; and a still cannot show shimmer under a moving light.

**Finding for Part 4 — a socket needs a per-weapon GRIP OFFSET, not just a
position.** Placed at the midpoint of the two hand sockets, the shotgun's
geometric centre still lands 0.345 m away, because a GLB's origin is arbitrary
art data — the same class of fact D30 paid for when a copied `PERSPECTIVE_YAW_DEG`
came out 178° wrong. The scale had to be *derived* too (the model is 4.471 units
long; a hand-picked 0.55 made it a 2.5 m shotgun, which the first render showed
plainly).

**Process note worth keeping:** the first fix to that render produced a
**byte-identical image** while the log happily reported the intended scale — a
GLB brings its own root, so filtering for "meshes with no parent" reparented
nothing. Caught by comparing the pictures, not by reading the log.

### The turn's RATE — rendered 2026-08-15, the second half of the question

The first S2 pass answered *how many in-betweens* (Director: *"faz muita
diferença cada um"*, 7+ clearly best). It did not answer **how long the turn
lasts**, and correction 2 above is why that is not a separate question: pick a
frame count and you have picked a minimum duration; pick a duration and you have
capped the useful frame count. `tools/asset_generation/s2_turn_rate_compare.py`
renders both axes side by side.

| Evidence | What it shows | Tracked? |
|---|---|---|
| `Screenshots/history/s2_turn_rate_60hz_vs_30hz.mp4` | the **same 17-frame asset** at 60 Hz (283 ms) and 30 Hz (567 ms), running together | **no** |
| `Screenshots/history/s2_turn_ceiling_60hz.mp4` | 7 / 11 / 15 / 23 in-betweens, all at the ceiling → 150 / 217 / 283 / 417 ms | **no** |
| `Screenshots/history/s2_turn_rate_contact_sheet.png` | the 17 frames as a strip, with both rulers — the durable record | yes |

**Neither MP4 is committed, and that is the repo's rule, not an oversight.**
`.gitignore:27` bans `*.mp4` globally (beside `*.mov`); force-adding would have
been a silent workaround of a deliberate policy. They exist locally and were
delivered to the Director for the judgement. **The chain is fully reproducible
from tracked sources**, which is what makes not committing them safe:

    s2_mockup_character.glb  (tracked)
      -> s2_turn_render.py       -> Screenshots/s2_turn/turn_N_inbetween/
      -> s2_turn_rate_compare.py -> the two MP4s + the contact sheet

If the videos should be versioned, that is a `.gitignore` change and therefore a
Director call. The PNG carries the numbers either way.

**"30 Hz" here is an AUTHORING choice, not a slow device**, and mislabelling it
would make the Director judge the wrong thing. Correction 1 above establishes the
animation is time-driven (`floating_collectible.gd:331`), so a phone delivering
30 fps keeps the duration and *drops* frames. The 30 Hz panel instead holds each
sprite frame for two rendered frames: same asset, same RAM, twice the wall clock.

**Both clips are MP4 at a true 60 fps, and the format is a fidelity decision
rather than a preference.** GIF stores its delay in centiseconds, so 16.67 ms
rounds to 2 cs = 20 ms — a "60 Hz" GIF actually plays at 50 Hz, a 17% error on
the exact quantity under judgement, and many viewers additionally clamp sub-2 cs
delays to 10 cs. Holding each source frame an *integer* number of output frames
at a fixed 60 fps is exact by construction. The earlier GIFs remain valid for the
frame-count question they were made for; they were never valid for this one.

**Nothing was re-rendered** — the frame sequences from the first pass were reused
in place, and the head-lead authoring stays in `s2_turn_render.py` rather than
being copied, because two copies of *"how the turn is authored"* drift the first
time one is tuned.

**One correction, made before the numbers were reported.** The first run labelled
the 15-in-between turn "283 ms" in the panel title while the live readout beside
it computed **267 ms** — two numbers for one quantity in one image. Cause: the
title used §6's frame-count convention (17 images × 16.67 ms) and the readout
measured the *gaps* between them (16 × 16.67). §6's convention is the correct
one: every image must occupy at least one rendered frame to be seen, so the turn
costs 17 frame slots, not 16. Fixed by **deriving every label from the same
numbers instead of passing them in** — the numbers now match §6's table exactly
(150 / 217 / 283 / 417).

### 🔴 The result that invalidated the method — Director, 2026-08-15

*"Em todos os exemplos até agora a última opção sempre foi a melhor. O tempo de
30 Hz ficou melhor e o exemplo com 23 in-betweens também fica mais natural."*

**The Director's own observation is the finding, and it does not confirm the
conclusion — it withdraws it.** Taken at face value the answer is 23 in-betweens
at 30 Hz: a **833 ms** turn, **96 yaws**, **4608 body sets** — the most expensive
corner of §8's whole budget. It should not be committed to, for three reasons,
none of which is a matter of taste.

**1. The range was never bracketed.** If the last option always wins, the
preference is monotonic across everything tested, which means the test never
contained its own answer. D45's premise is that a turn-based game has a ceiling
where smooth turns *sluggish*; a set of options that never renders a sluggish one
cannot locate that ceiling. Every S2 sheet so far topped out at the option the
Director then chose.

**2. Position and label bias were uncontrolled.** Every sheet ordered panels by
increasing frame count, left to right, with the count printed on each. So *"the
last one"* and *"the most frames"* were the **same panel every time** — the two
explanations are not separable in anything collected so far.

**3. The turn has no foot replant, and that may be the whole result.**
`s2_turn_render.py:131` rotates the armature **object** plus the `head` and
`chest` bones; the `thigh`/`shin`/`foot` bones the rig does have are never posed.
The turn is a rigid pivot with the feet glued, sliding on the floor — visible in
`s2_turn_frames_7inbetween.png`. **A slide contains no discrete beat**, so more
in-betweens can only ever smooth it further, which is exactly the monotonic
result observed. The frame count at which smoothness turns floaty is a property
of a turn that has an *event* in it. Duration bracketing and footwork are two
separate experiments; only the first is run below.

### The blind bracket — `tools/asset_generation/s2_turn_bracket_blind.py`

Answers 1 and 2 together. Every panel at **30 Hz** (the chosen rate), so only the
in-between count varies, deliberately extended past where it should break:

| Blind label | in-betweens | frames | turn |
|---|---:|---:|---:|
| D | 15 | 17 | 567 ms |
| B | 23 | 25 | 833 ms |
| A | 31 | 33 | 1100 ms |
| C | 47 | 49 | **1633 ms** |

Labels are **blind** (no counts, no milliseconds, no progress bar — a bar filling
at different rates side by side is a duration readout in disguise) and the order
is **randomised under a fixed seed**, constrained so the slowest is *not* last.
That constraint is what makes the outcome diagnostic rather than merely another
data point:

- picks **D** (last panel, *fastest*) → the pattern was **position bias**
- picks **C** (slowest, third) → genuine, and the range is *still* not bracketed
- picks **A** or **B** → the ceiling is real and has been located

Evidence: `Screenshots/history/s2_turn_bracket_blind.mp4` (not tracked, per
`.gitignore:27`), key in `s2_turn_bracket_blind_KEY.json` (tracked).

### ✅ THE TURN — SETTLED 2026-08-15 by blind judgement. Closes §9 #7 and D45.

**23 in-betweens, 30 Hz, an 833 ms turn.** Director's blind verdict, verbatim:
*"B é a ideal, D está muito rápido. C está devagar, A está quase bom."*

| Blind | in-betweens | turn | Verdict |
|---|---:|---:|---|
| D | 15 | 567 ms | too fast |
| **B** | **23** | **833 ms** | ✅ **ideal** |
| A | 31 | 1100 ms | almost good |
| C | 47 | 1633 ms | too slow |

**Both method objections are answered by the shape of that result, not by
argument.** The chosen panel was **second from the left**, the *last* panel was
rejected as too fast, and the panel with the **most frames** was rejected as too
slow — so neither position bias nor "more is always better" survives. The
preference is **single-peaked**, which is what a real optimum looks like and what
neither failure mode produces. The blind test **confirms** the sighted answer
rather than overturning it; the difference is that it is now a measurement.

**Objection 3 is substantially WEAKENED, and this is a withdrawal, not a
hedge.** The foot-slide argument predicted a *monotonic* preference — smoothing
an artifact has no interior optimum. The result is single-peaked, so the slide is
not what was being judged. It stays worth testing only in its weaker form: a turn
with a real replant has an event in it and could **move** the peak. It is no
longer a reason to doubt this number.

Evidence: `Screenshots/history/s2_turn_bracket_blind.mp4` (untracked per
`.gitignore:27`; regenerable — see the chain above) and the tracked answer key
`s2_turn_bracket_blind_KEY.json`.

### Where the 833 ms turn applies — Director, 2026-08-15

*"Vamos ter o giro para os casos em que o agente muda de alvo. Quando ele
estiver selecionando em qual inimigo acertar, o personagem gira. Em outras
situações corriqueiras ele vai simplesmente se mover da GU A para a GU B, entrar
e sair do cover."*

**The 833 ms turn is a DELIBERATE turn — target selection in aim mode**, where
the turn *is* the feedback for the player's input, which is why it can afford to
be weighty. Ordinary movement is a different animation with a different job, and
the Director's follow-up question is which mechanism it uses: *"fica a dúvida se
precisa ter uma transição e depois começar o movimento, ou se o giro já acontece
com inércia pra frente, em movimentos únicos."*

### 🔴 A finding that came out of asking it: the step is a sprint

`VOXELS_PER_UNIT_AXIS` is 8 and one voxel is 0.20 m (§4.7), so **one GU is
1.60 m** — the standard tactical square, and reasonable. But `agent.gd:71` has
`STEP_DURATION := 0.13`, which over 1.60 m is **12.3 m/s — faster than the 100 m
world record.**

That constant is not a bug; it is a *"snappy tactical feel"* tuned for the
44×61 px vector diamond that has no legs to contradict it. It cannot carry a walk
cycle. And it is **upstream of the corner question**: whether a rotation "fits
inside the step" is entirely a question of how long the step is, and at 130 ms
nothing fits inside anything.

Second measurement, same area: `agent.gd::_step_next()` builds a fresh
`EASE_IN_OUT` tween **per tile**, so a five-GU path today is five separate
accelerate-decelerate cycles. With a diamond that reads fine; with legs it reads
as hopping, and it is the direct obstacle to the Director's *"movimentos únicos"*.

Evidence: `Screenshots/history/s2_step_duration.mp4` — one GU at 130 / 500 /
900 ms (12.3 / 3.2 / 1.8 m/s), labelled rather than blind because it is a
measurement, not a matter of taste.

### The corner — four mechanisms, blind

`tools/asset_generation/s2_corner_render.py` + `s2_corner_compare.py`. One
L-shaped path (GU A → B → C, a single 90° corner), one 500 ms step, and the only
difference is **when** the facing changes. Two options are the Director's, two
are added because offering only the two named would have pre-narrowed the choice:

| Mechanism | What it does | Added cost per direction change |
|---|---|---:|
| TURN_THEN_MOVE | stop at the corner, turn in place, then step | **+833 ms** |
| INERTIAL | rotation spread across the outgoing step — one motion | +0 ms |
| ANTICIPATED | rotation runs in the *tail of the incoming* step; arrives already facing | +0 ms |
| SNAP | no turn frames at all; facing flips at the GU boundary | +0 ms |

Blind and randomised, seeded so the option with the *most* animation is not last
— per the lesson the turn test paid for. Evidence:
`Screenshots/history/s2_corner_blind.mp4`, key in `s2_corner_blind_KEY.json`
(tracked).

**SNAP is the one that decides §9 #10.** If the facing can simply flip at a GU
boundary while the eye is tracking translation, movement needs **no transition
yaws at all** and only aim mode pays for the other 92 — which is the 744-body-set
row, not 4608.

### 🟡 Corner result — PROVISIONAL, 2026-08-15

Director: *"A ficou péssima, sem chance. A D me parece que é a melhor, mas ele dá
mais passos do que tem chão embaixo."* Key: A = TURN_THEN_MOVE, D = **SNAP**.

- **TURN_THEN_MOVE is rejected outright.** The deliberate 833 ms turn does not
  belong in ordinary movement — consistent with the Director's own split between
  target selection and getting from GU to GU.
- **SNAP leads**, which if it holds collapses §9 #10 to its **744-body-set** row:
  movement needs no transition yaws and only aim mode pays for the other 92.

**Held PROVISIONAL, on the Director's own condition** — the stride was wrong, and
they counted it. `s2_corner_render.py`'s `STRIDE_M` is distance per *full cycle*
(two footfalls), so 0.80 m gave **four footfalls per 1.60 m GU**; a 1.96 m figure
takes about two. Exactly 2× too many, which is why the feet outran the floor. The
mechanism ranking is unlikely to move — footfall count is not what distinguishes
the four — but a provisional result on a stated defect is not a settled one.

### ⚠️ What 23 in-betweens costs, and the one question that decides it

Naively this is the most expensive corner of §8: **96 distinct yaws → 4608 body
sets** at `archetype(2) × silhouette(3) × pose(8) × yaw`. RAM is not the problem
(D42: axes are mutually exclusive at runtime, and §6's probe measured one
resident loadout at tens of MB); **bake time and disk are.**

But that arithmetic assumes **every pose turns**, and it is an assumption nobody
has ratified. Intermediate yaws exist *only during a turn* — they are a
**transition** asset. The four cardinal facings are needed by all eight poses;
the 92 extra yaws are needed only by poses the agent can actually pivot in.

| Poses that can turn | yaw-terms per archetype×silhouette | body sets |
|---|---:|---:|
| all 8 *(today's assumption)* | 8 × 96 = 768 | **4608** |
| 3 (idle, crouch, weapon-ready) | 8×4 + 3×92 = 308 | **1848** |
| 1 (stand up to turn) | 8×4 + 92 = 124 | **744** |

**A 6× spread on the largest term in the budget, decided by one design question:
which postures can change facing in place?** That is a gameplay ruling
(`DESIGN_MASTER_PLAN` §8 cover states are the natural place for it), not a
technical one, and it belongs to the Director. Recorded here as **§9 #10**, open.
Part 2 does not need it — Part 2 bakes idle only, at the four cardinal facings —
so this does not block the next Part.

---

## 7. Parts

**Re-reordered 2026-08-15 by D55, which reverses D48.** Part 2 leads and Part 8
is deferred. D48 had promoted the showcase model because *the gameplay figure
takes its design from it*; D52 and D53 supply that design directly, so the
dependency is **discharged rather than skipped** and the double-authoring risk
D48 guarded against does not return.

```
Part 0  Tests                     ✅ CLOSED — S1 + S2 both answered
Part 1  Base model + rig          ✅ BUILT — skeleton/sockets/scale survive;
                                     8 sockets after D53 added `head`.
                                     Its ART is superseded, its RIG is the base
Part 2  MINIMUM VIABLE AGENT      ✅ CLOSED 2026-08-16. The placeholder is GONE.
                                     Grip spike RUN, MOCKUP CLOSED, and the
                                     SWAP landed (all three below).
                                     Hand bar is D56: pose-capable, not correct
                                     ⚠️ unblocks aim mode + W-PRECOOK
Part 3  Movement + transitions    🟡 IN PROGRESS 2026-08-16. The 3 postures are
                                     built and on screen; the walk cycle is
                                     blocked on §9 #12, the step duration.
                                     walk GU->GU, the D46 turn, posture changes,
                                     hood in/out — D39's real deliverable
Part 4  Layer system              weapon by grip · cape synced · rigid adornments
                                     -> first real consumer of PropDef.layers (D7)
                                     Also where D53's coat/hat/hood flip lands
Part 5  Silhouette classes        3-4 dressed bodies from §10.1's 7 tiers
                                     (D53's two disguise states are NOT two of
                                     them — see §4.5)
Part 6  Second archetype          mesh retarget onto Part 1's skeleton, never a new rig
Part 7  Guards                    🟡 HALF DONE 2026-08-16 — the palette variant
                                     ships and is on the guard; the authored head
                                     turn (D41) and any real APPEARANCE change
                                     are not. See below
Part 8  SHOWCASE MODEL            ⏸ DEFERRED (D55), and may ship as 2D.
                                     Preparation stands: start scene BUILT
                                     (`p8_sculpt_start_scene.py` ->
                                     `agent_sculpt_start.blend`), D49/D50/D51
                                     unchanged
Part 9  Damage integration        ACTOR Part 3 / D5/D6 — the single-writer boundary
```

**Part 2 is the milestone that matters to everything outside this plan** — one
pose, three grips, four yaws, baked and composited; firearm aim mode and
W-PRECOOK both start moving the day it lands. Under D55 it no longer waits on
anything, which was the whole point of the reversal.

**What D55 leaves open, recorded so it is not rediscovered as a contradiction:**
D33 splits the two representations as *gameplay silhouette shows TIER, the big
model shows IDENTITY*. A 2D showcase changes what the identity half **is**, and
that has not been decided. It does not block Part 2.

### 🟡 Part 2 — the three-grip spike, RUN 2026-08-16. Awaiting the Director's eye.

`tools/asset_generation/p2_grip_spike.py` (Blender) →
`tools/asset_generation/p2_grip_sheet.py` (PIL). Evidence:
`Screenshots/history/p2_grip_matrix.png` at true ship size, which is the frame
the decision is made in, and `p2_grip_matrix_3x.png` for inspecting why.
D40's three grips × two weapons × D44's four facings = 24 frames.

**Honest scope, unchanged from S2:** a Blender render at the bake camera
convention, **not** the Godot bake + relight path. Evidence about silhouette
read; evidence about nothing else.

**The question — does the figure read as *holding* at 19 px of hand (D56)? —
splits by weapon, and the split is measured rather than judged.** Each pose is
rendered twice, with the weapon and without, so "it reads" becomes two numbers:
the weapon pixels that survive the body's occlusion, and their mean luminance
distance from whatever sits behind them.

| | visible weapon px | ΔL vs what is behind | verdict |
|---|---|---|---|
| shotgun, all 3 grips × 4 facings | **367 – 842** | 22.9 – 35.2 | reads everywhere |
| pistol, aimed | 224 – 236 | 13.9 – 26.6 | reads, carried by the ARM |
| pistol, lowered / ready | 109 – 242 | 12.7 – 39.5 | reads — **after the NE fix below** |

**The finding that drove it was a hard zero rather than a soft impression:** in
the **NE facing the pistol was not dim, it was absent** — 0 px in both `lowered`
and `ready`. The camera sits on the +X side, the figure's gun hand is on its
right, and at that yaw the torso is exactly between them. A player facing NE with
a holstered-height pistol read as **unarmed**.

#### ✅ FIXED 2026-08-16 — a per-facing arm pose, which multiplies nothing

Director's call, same session. `GRIPS` entries now take an optional `by_facing`
override that is merged **key by key** over the base pose, so an override states
only what it changes and cannot drift from its base. Two cells use one:

| cell | before | after |
|---|---|---|
| `pistol/lowered` NE | **0 px** | **109 px**, ΔL 18.6 — hand swung out to the figure's right and back toward the camera, clear of the torso's screen span, muzzle near-vertical (also the direction that projects longest on a 2:1 diamond) |
| `pistol/ready` NE | **0 px** | **112 px**, ΔL 25.0 — the pistol raised outboard of the shoulder |

**The other 22 cells re-measured byte-identical**, so the change is surgical
rather than a re-tune of everything.

**Why it costs nothing, which is the part worth being exact about.** It is
tempting to read the zero as an argument for mirroring (D45) or for indexing the
weapon on pose (against D40). It is neither, and **both rows keep their shape**.
**Yaw was already an axis of both terms** — §8 has the body at
`archetype × silhouette × pose × yaw` and the weapon at `weapon × grip × yaw` —
so letting the NE arm pose differ from the SW one lives inside a frame the budget
already pays for. What the spike really found is that *one arm pose cannot serve
four camera-relative situations*, and the solver now poses **per facing** instead
of once per grip.

**The fix is gated, not just applied.** `p2_grip_sheet.py` fails any cell under
`MIN_WEAPON_PX = 100`. The floor is earned rather than picked: it sits between
the measured 0 and the weakest cell that already read (131), so it was **red on
exactly those two cells before the fix and green after** — the only way a
threshold means anything.

**A second finding, softer and about D40 rather than about the art:** at ship
size the shotgun's `lowered` and `ready` are hard to tell apart (rows 1 and 2 of
the sheet). `aimed` is unmistakable. D40's three grips may be two-and-a-half for
a long gun — not a contradiction of the row, which says *≈3*, but the first real
data on where the third one earns its place.

**Corroboration of a warning already in this plan.** §4.8's albedo trap —
D31 measured the pistol's baked albedo at RGB (47,46,45), *dark AND hueless* —
is exactly the failure mode the ΔL column reproduces on the character: the
weakest non-zero readings (12.7, 13.1, 13.9) are all pistol-on-suit. The two
darkest objects in the costume are the weapon and the suit.

**Three things the spike derived rather than inherited, each recorded because
the inherited version would have been wrong:**
1. **The arm pose is solved from the weapon, not tuned against it.** Each grip
   declares only where the right hand grips and where the muzzle points; a
   two-bone IK places the elbow, and for the shotgun the left hand is targeted at
   the **forend**, whose distance from the grip is measured off the real mesh
   (0.425 m). `s2_weapon_in_hand.py` did the reverse — pose first, drop the gun
   between the hands — which can only ever be approximately right.
2. **`s2_weapon_in_hand.py`'s rotations are unusable and were not adapted.** Its
   own comment states *"every arm bone points straight DOWN in rest"*; that was
   the S2 mockup, and Part 1's arms run along ±X. Carried-over Euler angles would
   have thrown the arms sideways.
3. **Both weapons' axes were measured and then confirmed by eye** with an
   axis-marked render before any placement code existed: muzzle +X, up +Z.

**Two errors the script's own gates caught, both worth the gates:**
- The first run declared a lowered two-handed carry that is **geometrically
  impossible** — the left hand landed 0.356 m outside the arm's reach. Not a
  solver bug: with a 0.57 m arm and a 0.42 m shoulder span, a rigid torso cannot
  hold a shotgun. Real shooters bring the support shoulder forward, and the rig
  already has `shoulder_L`/`shoulder_R` — **leaving those bones at rest was the
  actual error.** The solver now rotates the shoulder by the least amount that
  brings the target into reach, and by nothing when the arm can already get
  there (used: 0.64 for `lowered`, 0.15 for `ready`, 0.00 for `aimed`).
- The facing measurement first reported **N/E/S/W with a perfect 1.000 fit**
  while the rendered frames were, correctly, NE/NW/SW/SE. The camera transform
  had been written but not flushed, so `world_to_camera_view` was answering for a
  camera still at the origin. Same class as the Godot pitfall §5 lists — geometry
  read straight after a transform is written is a frame stale. **A perfect fit is
  a reason to suspect the instrument, not to trust it.**

**⚠️ A correction that lands outside this spike, stated because it changes what
"ship size" means in two existing scripts.** `ortho_scale = 2.15` in
`p1_agent_preview.py` and `p8_sculpt_start_scene.py` is a **framing** value, not
a scale one. The game's projection is pinned by `VOXEL_STEP_PX` = 20 px per
0.20 m of height, and at an elevation-30 orthographic camera that fixes the frame
at **115.47 px per screen-metre** — nothing else reproduces the game's size. At
ortho 2.15 in a 196 px frame the figure draws ≈150 px where the game draws ≈190.
Both scripts have therefore been showing the figure **21% smaller than it
ships**, which is the safe direction to be wrong in and is still wrong. This
spike derives the value from the constants and gates on it: the reference
silhouette is predicted by projecting the real vertices through the real camera
and lands within **1.3 px**. **Neither script was changed** — that is outside
this task, and it is the Director's call whether S1's and the start scene's
conclusions want re-checking at the true size.

**Canvas note:** the sheet renders 232×256, not §6's 133×196. The scale is
untouched; the window is wider because at true ship scale a 0.85 m shotgun held
across the body overruns a 133 px frame, and a cropped weapon is the one thing
this spike cannot judge around. The first 208×216 attempt cropped every frame at
the feet — an isometric silhouette is **taller** than the figure's pixel height,
because the body's own depth projects into screen-Y too.

**Still open after the spike**, and it does not block the build: whether
`lowered` and `ready` stay two grips for long guns.

### 🟢 The MOCKUP — CLOSED 2026-08-16. He is in the room.

Evidence: `Screenshots/history/p2_mockup_final.png` (four facings at 3×) and
`p2_mockup_final_scene.png`. The chain, all of it on rails that already existed:

```
p2_grip_spike.py P2_EXPORT_GLB   posed figure + weapon -> a static GLB
agent_frame_bake_spike.gd        4 perspectives, albedo + normal, windowed
AgentProbeProp                   lean sibling of GrenadeProp, relit, anchored
room.gd TEST_ZONE_AGENT_PROBE_*  four agents, one per facing
```

**What this deliberately is NOT: Part 2's definition of done.** `agent.gd`'s
vector placeholder is untouched and still the playable agent. §10 says Part 2
closes when that placeholder is GONE. This is the art and pipeline foundation
that had to be true first.

**The load-bearing results, each measured rather than judged:**

| | |
|---|---|
| **Scale is derived, not tuned** | Every sibling bake carries "first-guess world scale, visually tuned" — disqualifying here, since a scale nudged until it looked right would answer the proportion question with itself. `MESH_SCALE` 1.0, `ORTHO_SIZE` from `VOXEL_STEP_PX`, gated on the game's own invariant: a 0.20 m rise measured **20.000 px** |
| **Ten voxels** | 2.000 m exactly, Director's call. Verified end to end — export 2.000 m, bake 20.000 px/voxel, on-screen hat band implying sprite scale **1.012** vs 1.000 |
| **The palette never left Blender** | `p1_agent_model.py` authored colour via `diffuse_color` — the VIEWPORT value. Workbench reads it; the glTF exporter does not. Every character render this project had judged was showing colours that could not ship. First bake: mean RGB (234,233,233), **53.3% pure white** |
| **The washed-out fix was specular, not brightness** | Lit faces at (182,183,199) with 7.8% clipped against a (138,138,150) albedo, and hue collapsing from b−r +12 to +5. The white specular term blew highlights *and* desaturated. After: (137,137,152), **0.4% clipped**, hue intact |
| **Near-black is legible, and it is a design advantage** | Multiplicative light compresses a 0.02 albedo's whole range; volume must come from geometry and albedo edges, not gradient. Director: infiltration *wants* him hard to see, and posture still reads |
| **The creases' problem was facing, not dose** | 59 changed px in frame N vs **879 in S** — a 14× gap, because every crease was a front feature and N/E show the back. Fixed by authoring the back, not by amplifying the front |

**Decisions the Director settled here**, all pending registration as D-rows in
`ACTOR_MASTER_PLAN`: the suit family is near-black and applies to shoe and hat;
specular is **out** for this character (*"tecido não tem reflexo duro"*); volume
comes from folds and seams; the joints carry the suit's colour but keep their own
material; **DEV VISION tints those joints yellow**; and the pack D53's costume
already referred to now exists as geometry on `back_upper`.

**⚠️ One ratified number was moved and the cost is stated, not absorbed.** §4.7
records the BODY at 1.80 m = 9.00 voxels and `s2_posture_scale.py` VERIFIED the
posture bands against it. Scaling the whole figure to 10.0 voxels carries the body
to 1.897 m (9.48). That verification no longer describes this asset. The
alternative that preserves it — raising only the hat, the question
`agent_sculpt_start.blend` already draws as two labelled lines — is one constant
away.

**The honest limit, since the Director named the ideal.** This is a prism figure
with seam lines in its albedo, not a garment whose panel edges create the lit and
unlit faces on their own. That *"modelo mais fiel"* is not what this is. Within
*"não precisamos de nada super detalhado"* it reads as a suit from all four
sides, which is what a mockup owes; D54 puts the rest in Beta.

---

### ✅ THE SWAP — Part 2 CLOSED 2026-08-16. The placeholder is gone.

Evidence: `Screenshots/history/p3_agent_standing.png`, `p3_agent_crouch.png`,
`p3_agent_prone.png` (in-game, real room light, dev overlays off) and
`p3_postures.png` / `p3_postures_3x.png` (the Blender sheet, with a voxel ruler
drawn from the projection constants so the heights can be counted rather than
taken on trust).

```
p3_posture_export.py       3 postures -> 3 static GLBs (+3 devjoints)
agent_frame_bake_spike.gd  4 perspectives x albedo+normal, per posture
AgentSprite                child of Agent; posture, facing, relight
agent.gd::_draw()          three diamonds and a head circle DELETED
```

**§10's bar was the deletion, and the deletion is what happened.** `_draw()` now
holds a ground-contact ellipse and two dev-only overlays; the three posture
diamonds, the head circle and their four colour constants are gone.

| | |
|---|---|
| **The swap cost three postures, not one** | The placeholder drew STANDING, CROUCHING and PRONE. One standing sprite would have stood the agent up while he was lying down — a regression wearing a milestone's clothes |
| **The crouch height is SOLVED, not tuned** | §4.7 specifies a height band, so the height is the input: the fold factor is binary-searched until the figure lands in it. Ships at **5.60 voxels**, prone at **2.87**, standing at **10.00**, each measured off the exported GLB |
| **A rendered sheet withdrew my own argument** | The first crouch reached the band by folding the spine, and read as a crawl. I concluded the band was unreachable as a real crouch. **Probed instead of argued:** legs alone, torso upright, reach 6.17 voxels at thigh −130 and 5.62 at −150 — the whole band, no torso fold. The objection was my reference pose, not the spec |
| **Facing snaps, per D47** | Set once per step from the step's own direction, and stored in BASE space so a perspective flip preserves it. Nothing interpolates — that is the row that keeps the budget at 744 body sets |
| **Each posture has its OWN anchor** | The bake recentres every model on its own AABB, so the feet land on a different pixel per posture: 227.99 / 184.00 / 156.74. Read from each posture's `anchor.json`, never transcribed |

**Two bugs found by gates rather than by looking, both worth the gates:**

1. **`export_posed` had only ever run ONCE per Blender session.** Calling it three
   times leaves `arm.scale` at 1.0537 from the previous posture, so armature space
   stops being world space — the crouch's measured −0.4063 m ground correction
   moved the figure −0.4281 m and left it 0.0218 m under the floor, *exactly*
   0.4063 × 0.0537. It also never removed the GLB it re-imports to verify itself,
   so posture N's file would have contained postures 1..N−1 as loose geometry.
   Fixed by reopening the .blend per posture, which cannot rot the way a cleanup
   list can.
2. **A height typed twice went stale within the hour.** The crouch's bake command
   carried 1.220 m from an earlier run while the file measured 1.120; the Godot
   bake's height gate rejected it. The heights now travel in the manifest,
   measured off the shipped GLB, and the contact sheet's caption reads them from
   there instead of carrying its own copy.

**⚠️ One change here is BEHAVIOURAL and is not about the character.**
`occlusion_set.gd`'s agent silhouette was 22/61 — half-width and height of the
vector diamond — with a comment instructing a hand re-sync if the agent's
on-screen size ever changed. It changed: the baked figure measures **104 × 222
px**, so the old pair understated him by 3.6× in height and a wall tower
overlapping his head triggered no ghost at all. Re-synced in the same commit,
and `occlusion_set_test.gd` (outside the selftest glob) passes 5/5 against it.

**Known and stated:** the baked frames are gitignored under D50's rule — the
recipe is versioned, the exports are not. A fresh clone boots with the agent
invisible and a `push_warning` naming the two scripts that rebuild him. The
guards were still red vector diamonds when this was written — **Part 7 closed
that half the next day**, and the diamond survives only as the fallback for a
missing bake.

### 🟡 THE WALK CYCLE — BUILT 2026-08-16. Awaiting the Director's blind verdict.

`p3_walk_export.py` → `agent_frame_bake_spike.gd` (manifest mode) →
`AgentSprite.set_walk_phase()`. **8 phases × 4 facings**, and the agent walks
them in the real game. Evidence: `Screenshots/history/p3_step_bracket_sheet.png`.

**ONE CYCLE PER GU, DERIVED FROM THE GRID RATHER THAN TUNED ONTO IT.** A full
walk cycle is two footfalls; a ~1.9 m figure's footfall is ~0.80 m, so a cycle
covers ~1.60 m — and a GU is 1.60 m exactly. The foot therefore plants on the
tile boundary, every tile, and the cycle phase is just the step's own progress
with no accumulator to drift over a long path. It is also the correction to
`s2_corner_render.py`'s `STRIDE_M = 0.80`, which took four footfalls per GU
against a real figure's two — the defect that left the corner result PROVISIONAL.

**Two fixes to `agent.gd`'s movement, both of them §9 #12's second half:**
- `_step_next()` built a fresh **`EASE_IN_OUT`** tween per tile, so a five-GU
  path was five accelerate-decelerate cycles. Harmless under a diamond; with a
  distance-driven walk it makes the feet stall inside every tile while the body
  glides. Now **LINEAR**, chained — one constant-speed walk across the path,
  which is the Director's *"movimentos únicos"*.
- `STEP_DURATION` is now `step_duration`, a **`var`** — architecture rule 1, and
  the bracket has to sweep it through the field the game actually reads.

**The knee bug, and why it is worth recording.** The first cycle drove the knee
from the thigh's POSITION (`max(0, -sin)`), which leaves BOTH knees straight
whenever the legs pass through vertical — so phase 0 and phase 4 of 8 came out
**byte-identical** and the cycle silently collapsed into two identical
half-cycles. That is `s2_corner_render.py`'s four-footfalls defect reached from
the other direction. `cos` is the derivative of `sin`, so `max(0, cos)` is *"this
is the leg swinging forward"* — the leg whose knee bends to clear the ground.
Fixed, and verified by hashing: **8 distinct frames of 8**.

**The bake now takes a MANIFEST.** `AGENT_BAKE_MANIFEST=<manifest.json>` bakes a
whole sequence in one windowed boot instead of one boot per phase, and each entry
carries its own **measured** height — which is the only way the height gate
survives a sequence, because a walk bobs: the phases measure 9.72 to 10.02
voxels, 6 px of bob at ship scale. Each phase also keeps its **own anchor**
(228.17 / 226.81 / 225.18 …); reusing one across the cycle would cancel the bob
exactly.

**The walk is STANDING-only, stated rather than silent.** A crouched or prone
agent showing a walking silhouette would be worse than a sliding one, so those
keep their idle frame. Crouch-walk and crawl are their own poses and are not
built. The walk also has no DEV VISION bake, so the yellow joints drop out for
the duration of a step.

### 🟡 REFINED 2026-08-16 — *"mecânico e engasgado"* had two separate causes

Director, on the corrected walk: *"Está bem melhor agora, mas ainda parece
mecânico e engasgado. Precisamos de mais frames intermediários e mais refinamento
na animação."* Two complaints, two different fixes.

**"Engasgado" is a number, not an impression.** 8 phases across the ratified
560 ms GU is one frame every 70 ms — **14.3 Hz**, less than half D46's ratified
**30 Hz** authoring rate for this character's motion. Raised to **32 phases =
57 Hz**, and `AgentSprite` now COUNTS the baked phase directories instead of
carrying a hardcoded 8, which would have shown three quarters of the new frames
to nobody.

**32 is chosen so the count can be bracketed without re-baking**: it subsamples
exactly to 16 (29 Hz) and 8 (14 Hz), so the panels differ only in how many of the
*same* poses are shown. The turn's in-between bracket had to re-render each
option and so could never guarantee that.

**"Mecânico" is the motion's shape, and more frames would not have fixed it.**
Four things a leg does that a scissor does not:

| | |
|---|---|
| **The foot ROLLS** | Heel strike → flat → toe off, with the ankle HIGHER at both ends because the foot is pivoting on heel and then toe. The first version held one ankle height and one foot angle for the whole stance — a stilt. It pays for itself twice: the raised ankle at the extremes is exactly where the leg was most over-stretched, so the solved hip drop fell from a capped **0.160 m to 0.140 m** |
| **The swing is EASED** | smoothstep, zero velocity at both ends, so the hand-off into stance is invisible. The stance stays exactly LINEAR — the foot is on the floor and the body passes over it, so easing there would be the foot sliding |
| **The head holds still** | It counter-rotates the bob. The single strongest cue that a figure is alive rather than driven |
| **The shoulders counter-rotate** | Small (3.5°), because both hands are on a shotgun and the weapon swings with them |

**The moonwalk gate had to be rewritten, and it caught itself.** It identified
the planted foot as *the lower one*, which is right for a flat foot and wrong the
moment the foot rolls: at heel strike the TOE is the highest part of the planted
foot, so the gate started calling the swinging leg planted and failed on its
rise (+0.0233 m). It now takes the stance foot from the authored PATH and
measures the real contact point — whichever of heel or toe is on the floor.
Passes at **0.00000 m**.

**The phase count is still not ratified** — it is the walk's counterpart of D46's
in-between count. Blind bracket delivered: `p3_walk_frames_blind.mp4`, 8 / 16 /
32 subsampled from one bake, labels blind, order seeded with the largest not
last, key in `p3_walk_frames_blind_KEY.json`. **The cost is real and worth
stating: 32 phases × 4 facings is 4.2 MB of bakes plus 3.2 MB for the DEV VISION
variant**, so picking 16 if it is indistinguishable from 32 halves both.

### ✅ DEV VISION now survives the walk — 2026-08-16

Director: *"vamos fazer os testes com dev vision ligado para ver as junções
amarelas."* That request found a gap this plan had **declared rather than
fixed**: the walk had no yellow-joint bake, so the joints vanished for the
duration of every step and returned when the agent stopped. Written down as a
known limitation, which was the wrong call — a debug mode that switches itself
off during the motion being debugged is worse than no debug mode, because it
reads as a bug in the overlay.

The 32 phases are now baked twice, and `AgentSprite` keys the walk's readiness on
the dev flag so the two cycles load **independently** — a session that never
opens DEV VISION never pays for the second set (D42: RAM is the constraint).
Toggling mid-stride swaps the live set rather than waiting for the next step.

Evidence: `p3_walk_cycle_dev.png` (a full cycle in motion) and
`p3_postures_dev.png` (the three postures). The joints make the articulation
legible for the first time — knee, hip, elbow and ankle are all separable frame
by frame, which is exactly what a walk needs to be judged on.

**One naming trap closed on the way:** `p3_walk_export.py` was writing
`agent_walk_devjoints` (echoing the model's own suffix) while the postures wrote
`agent_frames_dev`. Two spellings of one idea is how a lookup quietly misses, so
the walk now writes `_dev` too.

### 🚧 MOVEMENT MILESTONE — dev-only bakes, 2026-08-16

Director: *"Pode fazer todos os bakes só com a variante DEV por enquanto. Vamos
fazer uma milestone só de movimentação, e só depois no final voltamos com o
personagem normal."*

Every bake is the yellow-joint variant until the milestone closes. Two switches,
and **they have to flip together**:

| Where | Switch | Effect |
|---|---|---|
| `AgentSprite` | `DEV_ONLY_MILESTONE := true` | every frame set resolves to a `_dev` root, whatever the DEV VISION toggle says |
| `p3_posture_export.py` | `P3_DEV_ONLY` (defaults `1`) | `P2_MODEL` defaults to `agent_base_devjoints`, so no run can forget |

**It FORCES the route rather than falling back, and that is the whole design.** A
silent *"use dev if normal is missing"* would let the normal bakes go **stale
while still rendering**: iterate the walk, re-bake only dev, and the normal set
keeps playing motion nobody wrote until someone flips the toggle weeks later.
Routing everything through one root means the normal frames are never shown, so
they can never be quietly wrong. `AgentSprite.setup()` `push_warning`s once per
load so a build cannot ship debug-tinted by accident.

**Verified rather than assumed:** captured with the DEV VISION toggle explicitly
**OFF**, the figure still measures **669 yellow-joint pixels** (mean RGB
95, 86, 11). The routing overrides the toggle, which is exactly the claim.

**⚠️ TO CLOSE THE MILESTONE:** flip `DEV_ONLY_MILESTONE` to `false`, then re-run
`p3_posture_export.py` and `p3_walk_export.py` with `P3_DEV_ONLY=0`, each
followed by `agent_frame_bake_spike.gd` on the manifest it writes. **The normal
bakes on disk are older than the dev ones by construction — do not trust them.**

One consequence to keep in view: the phase-count bracket and everything else
judged during this milestone is judged on the *tinted* figure. That is an
improvement for motion (the joints make articulation separable) and it is not a
substitute for judging the shipping look, which returns at the end.

One import-order hazard is recorded because it fails silently and with plausible
filenames: `p2_grip_spike` reads `P2_MODEL` at **import** time, so
`p3_posture_export` must be imported *before* it. `p3_walk_export.py` now states
that in the import block rather than relying on luck.

### ✅ §9 #12 — THE STEP DURATION IS SETTLED: **0.56 s per GU, 2.86 m/s**

Director, 2026-08-16, on the blind bracket: *"o ritmo é o B mesmo."* B was the
**560 ms** panel. Applied to `agent.gd::step_duration`, replacing the 0.13 s that
measured 12.3 m/s.

**The pick was INTERIOR to the range** — 320 ms was faster and 950 ms slower, and
both were rejected — which is what a real optimum looks like and what neither
position bias nor "more is always better" can produce. Unlike the turn test's
first pass, this range did not need re-running wider.

The same message reported three defects, and all three were real. See the
correction section below.

### 🔴 THREE DEFECTS THE SAME JUDGEMENT EXPOSED — fixed 2026-08-16

*"Ele está andando de costas e dobrando a perna errado. O crouch e o rastejo
também estão esquisitos, provavelmente você precisa mudar a orientação."*

The Director's diagnosis was right about the cause and right to group them; the
grouping was only partly right about which posture had which fault.

**1. The facing was 180° out on the E/W axis.** The hand-written step→frame table
read the bake's frame names as compass directions. They are not: the bake names
its frames after the room PERSPECTIVE it renders, and `measure_facings()` had
already MEASURED yaw 0/90/180/270 as drawing NE/NW/SW/SE. So frame `"E"` draws
the figure facing screen NW while step (1,0) moves him screen SE. `AgentSprite`
now **derives** the table from the real `TileMapLayer` through `map_to_local` and
scores it against the glossary's screen compass — all four fit at **1.000**, and
(1,0) resolves to frame `W`. It loud-fails if two steps ever collapse onto one
facing.

**2. `face_step` composed the perspective with the wrong sign.** §4.6 makes the
screen yaw `facing − perspective`, so recovering the base facing is
`view + perspective`; it subtracted in both directions. Invisible at the default
N perspective — which is every frame the bracket captured — and wrong by twice
the rotation the moment the room turns.

**3. The walk moonwalked, and no angle tuning could have fixed it.** Measured:
the planted foot moved backward from phase 0 to 0.25 and then **forward** from
0.25 to 0.5 with its z on the floor. *"The planted foot moves backward"* is a
property of the foot's **path**, which joint angles only satisfy by coincidence.
The walk is now solved from an authored foot trajectory — stance is a straight
backward line, swing a lifted arc — through the **same two-bone IK the grips
use**, generalised with a `chain` parameter rather than copied. **The hip drop is
solved as the least that brings both ankles into reach, and that is now where the
bob comes from** instead of a spine wiggle unrelated to the stride. New gate: the
planted foot must never advance. It measures a flat **−0.200 m per phase**, four
phases, then swaps feet — 8 × 0.200 = **1.60 m = STRIDE_M exactly**.

**4. Prone was face-planting, and the height band was structurally blind to it** —
a figure lying flat and a figure with its feet in the air are the same HEIGHT.
Measured, the old pose put the head crown at **z=+0.102** with the hips at +0.333
and the **feet at +0.404**: feet highest, head lowest. An exact −90° pitch makes
the legs lie flat with no rotation at all (feet and hips both +0.178) and a
*positive* neck/head lifts the face to **+0.392**. Three new gates now run on the
solved pose of every posture: the crown is above the hips, no foot floats above
the hips, and a lying figure is flat rather than piked.

**One nuance worth keeping, because it corrects the Director's grouping:** the
static crouch and prone captures were taken at the DEFAULT facing and never
called `face_step`, so defect 1 did not affect them. Prone was independently
broken (defect 4). The crouch's remaining oddity is its DEPTH, not its
orientation — see below.

### 🟡 The crouch's depth is the open one

It ships at **5.60 voxels**, the centre of §4.7's 5.0–6.2 band. Probed
2026-08-16: with the legs alone and the torso upright this rig reaches **6.17
voxels at thigh −130 and 5.62 at −150**, so the whole band is available and the
choice is purely how deep the crouch reads. At 5.60 the thighs are horizontal and
the shins fold underneath, which reads closer to kneeling than to a tactical
crouch. 6.10 is one constant away and still in spec.

### (superseded) The bracket as delivered

`p3_step_bracket.py` + room.gd's `walk_filmstrip` capture action. Four durations,
each a real walk through the game's own movement code at `--fixed-fps 60`:

| Blind | ms per GU | speed |
|---|---:|---:|
| A | 950 | 1.7 m/s |
| B | 560 | 2.9 m/s |
| C | **130** *(ships today)* | **12.3 m/s** |
| D | 320 | 5.0 m/s |

Evidence: `Screenshots/history/p3_step_bracket_blind.mp4` (untracked per
`.gitignore:27`, regenerable from tracked sources), the still
`p3_step_bracket_sheet.png`, and the tracked key `p3_step_bracket_blind_KEY.json`.

**Every method rule here was paid for by the turn test.** The range is bracketed
on BOTH sides — 130 ms is in the set precisely because it is indefensible, and
950 ms because it is probably sluggish for a tactical game; labels are blind and
the order randomised under a fixed seed; **the slowest is not last**; and,
crucially, **the figure has legs**. That last one is the turn test's objection 3
applied before the fact instead of after: a slide contains no discrete beat, so a
sliding walk could only ever produce another monotonic preference. The walk cycle
is distance-driven, so one asset is correct at every duration tested and nothing
in the instrument presupposes the answer.

**How to read the result:** a pick in the MIDDLE (B or D) is a real optimum. A
pick at either END means the range still is not bracketed and this has to run
again, wider — the same conclusion the turn test's first pass reached.

### 🟡 Part 7 — the enemy palette, DONE 2026-08-16. The appearance half is not.

Evidence: `Screenshots/history/p3_agent_and_enemy.png` (both figures in one
in-game frame) and `p3_enemy_palette.png` (the two bakes isolated).

**D34's claim was that a faction is a colour change and colour is nearly free.
This cashes it**: one rig, one mesh, one renderer, a different `frame_family`.
`p1_agent_model.py` gains `P1_PALETTE`, with the crease family DERIVED from the
palette's own suit value rather than retyped — MATS already records why that
relationship has to be a ratio at this albedo.

**What separates two figures at ship size is not the suit's hue**, and this is
the finding worth keeping. The agent is near-black by ratified design, so an
enemy that is merely a different near-black is the same silhouette in practice.
What reads is his three high-contrast SIGNATURES against that darkness — the
white shirt (0.86), the white sock (0.90) and the red hatband, §4.8's *"one warm
accent"*. The enemy palette removes all three and moves its single accent to dull
brass.

| Measured on the baked frames | |
|---|---|
| Silhouette | **8961 opaque px both** — identical, confirming one mesh |
| Mean RGB | agent (56,55,58) vs enemy (86,90,77) — **49.5 levels apart** |
| Near-white signature px | **693 → 243**, the remainder being the WEAPON, which no palette recolours |

⚠️ **One measurement is recorded as worthless rather than dropped.** A "warm
accent" count came back 385 vs 342 — nearly equal, which looks like the red
hatband surviving the swap. It did not; the metric was picking up the shotgun's
wooden stock. The conclusion rests on the other two rows.

**Two structural defects found on the way, both of the silent kind:**
1. **The bake family was a BINARY test** — *is this `agent_base` or the dev one* —
   which stopped being true the moment a third variant existed. A binary test does
   not fail on a third case; it picks one, so the enemy's frames would have
   overwritten the agent's dev bake under plausible filenames. It is a mapping now.
2. **No map had a single guard.** All five read zero, so the swap was built and
   **unexercised** — and a claim without the real path is not a claim. One
   two-waypoint patrol added to PLAYGROUND; two is the MINIMUM `MapCompiler`
   accepts and a shorter route is dropped *silently*.

**`AgentSprite.face_direction()` exists for the guards and not for the agent:**
`guard_enemy.gd` snaps its facing to EIGHT directions while D44 fixes the art at
four permanently, so a diagonal guard facing has no frame and never will. Taking
the dominant axis is the honest reduction, and it lives in one place rather than
in every caller that happens to hold an 8-way direction.

**What Part 7 still owes**, stated so "guards are done" is not read into this:
- **D41's authored head turn** — untouched.
- **A real APPEARANCE difference.** The Director asked for *"outra aparência e
  cores"*; this delivers the colours. A different hat or silhouette is geometry,
  which is the axis D34 says multiplies, and it must be priced rather than
  assumed cheap.
- The guard's red diamond survives as the **fallback** for a missing bake, so a
  guard is never invisible on the map.

### What Part 1 delivered, and what of it survives D48

`tools/asset_generation/p1_agent_model.py` — 20 bones, 36 rigid parts, 2432
faces, 1.898 m, 1.760 m span. Evidence:
`Screenshots/history/p1_agent_tpose_sheet.png` (four orthographic views, the game
camera, and the figure at its true 196 px ship size beside a 3× blow-up).

| Survives as the base | Superseded by Part 8 |
|---|---|
| the 20-bone skeleton and its **exact names** (D32: one skeleton, retarget the mesh) | every mesh part |
| the seven §4.3 sockets | the suit/hat/shoe forms |
| the **verified exact T-pose rest** — measured off the armature, loud-fail | the palette |
| §4.7's measured scale, deliberately untouched so `s2_posture_scale.py`'s verification still holds | |

**Two bugs found by measuring rather than by looking**, recorded because both are
recurring classes:
1. `prism()` oriented cross sections with `axis.to_track_quat("Z", "Y")`, whose
   **roll is undefined for a near-vertical segment**. Pure-Z parts landed one way
   and the slightly tilted shirt panel landed another, turning its 85 mm *width*
   into 85 mm of *depth* — a blade through the chest. Same class as D30's copied
   `PERSPECTIVE_YAW_DEG` that came out 178° wrong: **derive the frame, never
   inherit one from a convenience function whose convention you have not
   checked.** Diagnosed wrong twice by eye before the bounding boxes were
   measured.
2. The first fedora had a 52 cm brim — a sombrero. Caught only because the model
   was rendered rather than described.

---

## 7a. Texturing the Agents (TX) — IN PROGRESS (2026-11-06/07), decisions proposed in `ACTOR` D108

Director, 2026-11-06: texture the characters; the clothes are simple, the faces need work; the male looks far higher-resolution than
the female (perhaps regenerate her face); some high instances for posters and cutscenes, but the priority is the game camera.

**Director's answers (2026-11-06):** cutscenes not decided (stills or any technique): the models must be ready for any case; both hairs stay
brown; the hats carry a TEMPORARY work colour (female purple `#4B2266`, male navy `#1C2A4A`) to tell them apart; Claude paints, the Director
fixes defects. "Pode seguir na ordem que preferir com todas as etapas."

**Status 2026-11-07 (session record `PROMPTS/DONE/RESUMO_SESSAO_2026-11-07_TEXTURING_POLICE_COAT_SIDES.md`).** Installed in both LIGHT Agents: the
POLICE dress (blue shirt, white tie, denim jeans, the mustard coat with its black lining, `emblem_police`), the faces on FaceUV, the leather's
sheen. **The coat is CLOSED** (Director, 2026-11-07): the lining no longer shows through the skirt (D94's lining gap + the coat's two sides).
**2026-11-08 (later), PROVISIONAL (Director): both sides of the coat in the outer colour.** The black wedges on the outside of the coat are the lining coming out through the outer wall on the LIGHT (measured: the FULL with the police master is clean from the side and the back; `docs/production/technical_debt.md`). Until the optimization phase corrects it or regenerates the coat, every texel of the lining's colour wears the outer cloth (`tools/asset_generation/tripo/tripo_coat_one_colour.py`, the map `painted/<fig>_coat_police_one_colour_light.png`) and `coat_sides` has lining = outer. The two-colour map is kept (`painted/<fig>_coat_police_light.png`).
**NEXT, in this order:**
1. **DONE 2026-11-08: the faces were painted by hand by the Director (Photopea, a layered PSD with the UV lines as a guide layer made from the mesh's real UVs) and installed: both masters at 512 into `painted/<fig>_head_light.png` and `glb_swap_image.py` on both LIGHT GLBs; checked unlit against the FULL (same colours, no stains: the dark patches seen in Blender previews are its shading, not the map).** (2026-12-10: the two masters' PSDs left git with the enemies' face PSDs, `ENEMIES_MASTER_PLAN` §12.16: they live only on the Director's disk; the `<fig>_face_master.png` stay versioned.) **2026-12-12: the painted faces are IN THE GAME, both figures (Director: "Sim, coloque").** Until then the board drew the older ones: Godot draws the PNG beside the GLB (`game/AGENT_<FIG>_LIGHT_<fig>_head_light.png`), extracted before the paint, and `glb_swap_image.py` changed only the image inside the GLB (a reimport leaves the PNG as it is). The tool writes that PNG too now, so the three steps below reach the game. Checked on the board: in the four close views of each figure only the head moved; in the light gate's pictures only an 11 x 7 px box at the Agent's head. **The hands match the face (Director, the same day: "Sim, iguale"):** `textures/<fig>_Body_Hands.png` multiplied per channel so its median is the painted face's skin ((218, 152, 114) female, (217, 152, 114) male; it was (145, 111, 101) / (158, 124, 104)), the detail kept, installed with `glb_swap_image.py` on both LIGHT Agents. A face repainted in another tone wants the same step again. The FULL GLBs keep the older head and hands (the game does not draw them). Original step: **The faces by hand (the Director, from 2026-11-08):** `ASSETS/MODELS/actors/agent/<fig>/work/FACE_PAINT_<FIG>.blend` (`tripo_face_paint_file.py`: the LIGHT at
   rest, the head wearing the 2048 master by path; Image > Save writes `painted/<fig>_face_master.png`). Then Claude: the master at 512 into
   `painted/<fig>_head_light.png`, `glb_swap_image.py` on `AGENT_<FIG>_LIGHT.glb`, a capture in the game. Both masters are marked
   `"hand": true` in `face_paint.json`: `tripo_face_paint.py` refuses to write over them (`FP_FORCE=1` overrides and loses the paint).
2. **The shirt's and the trousers' defects (Director, 2026-11-07, seen in Blender with the coat hidden). 2026-11-08: PARKED by the Director; NOT reproduced with the whole pieces** (the four maps are a uniform weave; unlit and lit renders from front, side and back show no dark lines on the trousers; the whole shirt shows a wide step at the female's cuffs and a fold on the male's left sleeve, which is geometry). What the Director saw as a lining on the shirt is the `_Coated` pieces over the whole ones (both are in the GLB; the game draws one set). Still owed if he brings a screenshot: the `_Coated` pieces alone, which are what the game draws under the coat. Original note: **dark lines on the trousers and breaks on the shirt, NOT investigated:** dark lines on the
   trousers and breaks on the shirt. To do: close renders of both pieces with their maps; the same with the coat on, as the game shows them
   (the LIGHT's `_Coated` pieces lose the faces the coat always hides, so part of what shows with the coat hidden never reaches the game);
   for each defect that does show, its cause: a UV island's border (the bleed, or the denim's weave broken across a seam) or geometry.
   Not the coat's process: a shirt and trousers are one wall, the lining's fault was the coat's two.
3. **The lower face for the game camera:** the brim hides the eyes and brows of both figures, so what reads is the nose, the mouth and the
   chin; their value structure (the mouth line, the jaw's shadow) is the lever. A proposal to make, after the Director's hand paint.
4. ~~**The male's neck:** a dark line under the jaw (seen 2026-11-07).~~ Gone on 2026-12-12: it was in the older face map; the painted one has clean skin there (the four close views).
5. **The dress variants in the chain:** (while the provisional ruling above stands, `tripo_coat_one_colour.py --install` is the last step of the installed POLICE coat.) `build_light_base.sh` builds the CIVIL coat (`CT_MASTER` = the black master) and no dress parameter
   exists; the installed POLICE coat was made by hand (`CR_PALETTE=police` on the FULL, `tripo_coat_transfer.py`, `tripo_coat_sides.py`,
   `glb_swap_image.py` + `glb_coat_extras.py`), and so were the jeans (`AGENT_SURFACE.json`). A re-run of the chain as it stands gives the
   black coat and the jeans. The chain has not been re-run end to end since TX began.
6. ~~**The in-game switch between the two dresses** (the reversed coat, `ACTOR` D82; the rule in `DESIGN_MASTER_PLAN` §10.6)~~ Built 2026-12-25, and since 2026-12-26
   the black dress is him WITHOUT the coat: `TripoFigure.DRESSES` says whether he has it on and what the dress lays over the model's own maps
   (`game/AGENT_<FIG>_LIGHT_<fig>_{shirt,tie,belt,hands,trousers}_black.png`, `agent_black_maps.py`), and `wear()` puts it on; without the coat he shows the undressed set's pieces (the
   shirt, trousers and belt whole, the open hair) and the pack (`BACKPACK_<FIG>.glb`, `agent_backpack.py`). The shirt, the trousers, the belt, the hands and the pack are then drawn two-sided
   (`TWO_SIDED_PIECES`): the floor showed through the gloves' open wrists, and **the belt is inside out in both models** (its signed volume is negative; so is the cut of it that goes
   under the coat, which the uniform still shows as it was). How he walks in each is `Agent.DRESSES`'s (`DESIGN` §8.11). A new dress is a row in each and its maps. **The reversed coat (the CIVIL look) is not in the game:** its one-colour black map was, for a day, and went with the coat (git `cd6c6cc6`).
   **The turning tie** (white face / black back) is not built: in black the tie is simply black.
7. **The factions' symbols** (the police shield + star is Claude's first proposal; `ASSETS/emblems/*.png` is local only: `*.png` is
   git-ignored there).
8. **The female's face geometry** (518 vs 2 044 face tris): only for a poster or a cutscene, when those are decided. **The official FULL GLB**
   still carries the old head map.

**BUILT 2026-11-06 (applied to the installed LIGHT GLBs; `build_light_base.sh` carries the same steps but was not re-run end to end):**
- TX-1: `tripo_surface.py` dresses Body_Head (its painted map), Body_Hands, Body_Hair + Body_Hair_Hat, the belts and the buckle.
- TX-6 (first pass): the coat in `tripo_coat_regions.py`'s REFERENCE palette (`CR_PALETTE=ref`, now the LIGHT chain's default; `SF_COAT_MAP`
  re-dresses a finished coat). In the game no shirt shows through the back or the sleeves; the open front shows the ecru shirt and the buckle.
- TX-6 (master, later the same day; Director: the leather references, mostly matte with a sheen, no latex, tones of black, the trims and
  edges varied): the coat's MASTER is painted on the FULL coat (`tripo_coat_regions.py` on `AGENT_<FIG>_BASE_A.glb`, `CR_RES=2048`,
  `painted/<fig>_coat_master.png`) with step (4), EDGES: a dark groove and a catch light where a trim (collar, lapels, cuffs, tabs, buttons)
  meets the cloth; the cloth's own region rows and UV cuts get no line (both are jagged on this mesh). The LIGHT's map is DERIVED:
  `tripo_coat_transfer.py` reads each LIGHT texel from the nearest FULL point (2 mm along the normal, so the lining finds the lining),
  the LIGHT chain's coat step now. Blender look: roughness 0.55 (D96). In the game: `plane_sheen()` (`mesh_planes.gdshaderinc`), a Blinn
  highlight of the board's fixed key seen from the camera, scaled by the cell's light, on the pieces `TripoFigure.SHEEN` names (coat 0.15,
  hat 0.09, shoes 0.22; power 6; Director: "Suave está bom"). Moto, 9 walking (`docs/measurements/sheen_2026-11-06/`): female +5.2 ms
  (25.7 vs 20.5), male +4.8 (25.5 vs 20.7), against +4.8 / +5.0 without the sheen: within the run-to-run noise.
- Shirt blue `#2E8FD8`, tie white (Director, 2026-11-06: a homage to Moonwalker's colours, read as a police blue; IP advice given: the colours
  alone are free, avoid stacking his marks: no white suit / hat, no hat band, no moonwalk / Smooth Criminal pose, never his names in the store).
  **Planned, not built (Director):** the tie TURNS at the knot, white face / BLACK back, a player-controlled mechanic for hiding or disguise
  (one more layer of play and detection). It revives ACTOR D82's parked "disguising tie"; the rule belongs in `DESIGN_MASTER_PLAN` (owed).
- **Two dresses (Director, 2026-11-06):** POLICE = jeans `#255C91` (detail `denim`, new in `tripo_detail_maps.py`), the coat YELLOW
  (`CR_PALETTE=police`, trims a shade deeper, no edge lines: the region borders run along jagged face rows), the inside black, the emblem
  the police symbol in the shirt's blue (`emblem_police.png`, a FIRST shield + star by Claude: the factions' symbols are owed);
  CIVIL = dark trousers and the coat worn inside out (the black face: `painted/<fig>_coat_master.png`, the D96 look). Installed: POLICE.
  The switch between them in the game is not built (the reversed coat revives ACTOR D82). `tripo_coat_regions.py` fixed on the way: the
  skirt's outward is horizontal from the hips (whole outer panels were "lining"), and lone faces take their neighbours' side;
  `tripo_coat_transfer.py` reads along the face's normal. The police coat's lining stays BLACK (Director, 2026-11-06): it is the civil face, so the black seen at the vent and the open front is the lining, by design. ⚠️ But the lining ALSO showed through the OUTSIDE of the skirt (2026-11-07, the lining painted magenta in a walk take): (1) D94's push carried both walls, ~4 mm apart, to the same exit point of a leg capsule; fixed in `coat_push.gdshaderinc` (a face turned to the body stops `push_lining_gap` = 20 mm short; the male's skirt is clean, the female's residue is the same with the push off). (2) The rest was not paint either: in Blender's idle with no push the same wedges show (the outer wall is cut into panels bound to different legs, the lining runs on across the cuts, so a pose opens a cut and the lining comes out); re-weighting the lining to its outer wall did not help, and repainting what a pose reveals turned yellow the back lining seen through the open front (the same faces). Fixed by the SIDE the eye meets: `tripo_coat_sides.py` writes the wall into the coat map's alpha and the colours into the coat's `coat_sides` extras (`glb_coat_extras.py`), and `actor_coat3d.gdshader` draws a back-facing fragment in the other wall's colour (`TripoFigure.apply_sides`); the last step of `build_light_base.sh`. Both figures walk clean; the open front keeps its black lining. Not measured on the Moto (one texture fetch already made, the map now RGBA).
- Faces, 2026-11-07 (the coat CLOSED by the Director first): the female's master retouched through `face_paint.json` (brows wider and darker, then raised 60 px to the top of the eye socket at the Director's mark, the forehead filled above the brows, a black wedge at her left temple filled, `eye_skin`: the skin-like texels inside the eye boxes take the fill, the under-eye box), installed with `glb_swap_image.py`. At the game camera the hat's brim hides the eyes and brows of both figures: only the nose, mouth and chin read, so the face's game readability is the lower face. The grey band on her forehead in Blender is the fringe's EEVEE shadow, not the map. Her low-poly face (518 vs 2 044 tris) does not show at the game scale; a poster or a cutscene would need it.
- Trousers in the coat's leather (`AGENT_SURFACE.json`, sheen as the coat), shoes glossier (`SHEEN` [0.45, power 18]; Director, 2026-11-06). *(The leather trousers were replaced the same day by the police jeans, denim and no sheen: above.)*
  A texture change on a finished Agent goes through `glb_swap_image.py` (the JSON and every other buffer byte-identical): the Blender round
  trip turned the coat's COLOR_0 into VEC3 float and a byte copy over it overwrote the coat's JOINTS (seen in Godot, reverted). ⚠️ Running `tripo_surface.py` on a finished Agent wiped the coat's COLOR_0 alpha (D94's push): restored (`165d892f`).
- TX-2: `tripo_face_uv.py` + `face_uv_map.py`: FaceUV is a cylindrical projection, a function of the position (params per figure in
  `painted/<fig>_faceuv.json`), so the FULL and the LIGHT share ONE master and nothing is baked twice (this replaces TX-4's bake).
- TX-3: `tripo_face_paint.py` + `face_paint.json` -> `painted/<fig>_face_master.png` (2048): Tripo's colour, the female's painted black
  hair on the forehead and her temple patch refilled from her skin, the scalp in the hair's colour, her brows, upper lash line and lips
  painted, the male's blue collar refilled. Retouch the master's PNG by hand: the chain reads it.
- TX-4: `tripo_face_apply.py`: the head takes FaceUV and the master at 512 (`painted/<fig>_head_light.png`); it is the LIGHT chain's head
  step now (`tripo_head_map.py` stays for the FULL `build_agents.sh` until that is rebuilt).
- Seen in Godot (take `agent_walk`): from the game camera the hat's brim hides the eyes; what reads is skin, hair and the jaw.
- **Moto g04s, textured (2026-11-06, 9 figures walking, uncapped, `docs/measurements/tx_2026-11-06/`):** female +4.8 ms (25.5 vs 20.7 idle,
  GPU +5.0), male +5.0 (25.5 vs 20.5, GPU +5.0), render CPU 1.1-1.2 ms; D105 (untextured) read +5.0 for both: the textures cost no frame time.
  PSS median +0 / +28 MB over idle (D105: +10 to +20). Not covered: the official FULL GLB still carries the old head map (the poster renders use the base A + master).

**Measured (Blender, read-only, 2026-11-06; face region = chin to just above the brow, |x| < 3.6 cm, front-facing, 1 m figure).**

| | female FULL | male FULL | female LIGHT | male LIGHT |
|---|---|---|---|---|
| head tris | 1 536 | 4 748 | 750 | 749 |
| face tris | 518 | 2 044 | 240 | 231 |
| median face edge | 5.9 mm | 3.5 mm | 9.3 mm | 11.2 mm |
| face texels (map) | 139 k (4096 atlas) | 153 k (4096 atlas) | 89 k (1024) | 71 k (1024) |
| hair tris | 1 878 | 9 064 | 600 | 599 |

- The difference the Director saw is GEOMETRY (Tripo gave her head 750 tris at generation, his six parts 4 748) and PAINT: at the same
  texel count her face carries 2.7x less detail (Laplacian mean 5.6e-3 vs 15.1e-3; her eyes are as sharp as his, her mouth and cheeks
  are soft; part of his figure is the beard). Not texture resolution.
- Her forehead carries Tripo's painted BLACK hair under our hair: a black band, readable even at 16 px (hatless).
- The painted head maps (`painted/<fig>_head[_light].png`) are Tripo's atlas re-packed by a smart projection on a mesh split at Tripo's
  seams: hundreds of islands, unpaintable.
- In the game the face is ~10x9 px (take `agent_walk`, detail framing, 1280x720; the zoom allows ~2x more). At that size only the
  value structure survives (skin tone, hair mass, a dark brow / eye band, the beard); mesh density and fine paint do not show.
- The game draws Body_Head, Body_Hands, Body_Hair, the belt and the buckle WHITE: `tripo_surface.py`'s default pieces skip them and no
  step puts the head map into the GLB. The shader already takes `albedo x albedo_tex`.

**The steps** (each closes with a render on both figures; the in-game ones with a Godot capture):
- **TX-1 — the game draws every piece** (build only): head (its current map), hands and hair (palette x detail), belt and buckle get a
  material in the LIGHT GLB; capture in Godot. Lets the Director judge the open D107 defects on a textured figure.
- **TX-2 — a clean head UV on the FULL** (`tripo_head_map.py` rewritten): weld first, one face island (seam behind the hairline, down
  the back to the nape), ears apart, the face given ~40 % of the map; the female's fused skull included. The canvas every later step
  paints on.
- **TX-3 — the head MASTER**: Tripo's colour baked into it at 2048 as the guide, then ours: the black band painted out, her lips,
  brows and lash line from the concept art (`REFERENCES/ACTORS/AGENT/concept_2026-10-31/`); a high-res front + profile face sheet per
  figure (Director's generator) is projected if the 70-px faces of the sheets are not enough. Hand retouch in its PNG (the pipeline
  reads the file). Layer kept apart: an optional "game read" overlay on the same UV, composited only into the LIGHT's bake.
- **TX-4 — the LIGHT is DERIVED**: the build bakes the master onto the LIGHT's head UV (selected-to-active from the FULL, not through
  interpolated UVs) at 512; garments as palette colour in the material x a grayscale detail (the colour leaves the PNG, D87 (1)), so a
  faction swap is a uniform. Moto: PSS and frame with the textures (D93 never measured them).
- **TX-5 — posters / cutscenes**: the FULL + the 2048-4096 master, judged in Blender at poster distance. Only here is the female's face
  regeneration decided: if her 518-tri face fails the close-up, a Tripo BUST (the face's whole budget) fused below the hairline the way
  D106 fused her skull, the master re-projected onto it. Tripo Studio's Magic Brush / Texture Upscale may also repair her paint; untested
  on an uploaded model.
- **TX-6 — the coat's final texture** (regions, trims, the store's leather, D96) on the same master -> bake route.

**PROPOSED, not built (Director, 2026-11-15): one wall for the game's coat, the double wall for the shop.** The lining IS seen in the game (the
open front, the hem, the flaps that part in the run and its stops, the skirt lifted in the crouch), so it cannot simply go. Proposal: the game's
coat keeps ONE wall and draws its back face as the lining, the way `actor_coat3d.gdshader` already draws a back-facing fragment in the other
wall's colour (`TripoFigure.apply_sides`); the double wall stays for the shop and the close-ups. Gains: about half the coat's vertices (under the
5 % rule of 2026-11-10, so not measured for that), and an end to the layers that part (the outer wall's panels against the running lining, the
coat torn apart by the cone test of 2026-11-15). Cost: every corrective key already shaped (IdleFix, WalkFix, RunFix, DrawFix, ThrowFix, the
passages' Start/Stop keys, CrouchFix) re-made or transferred on both figures, and `push_lining_gap` / `tripo_coat_sides.py` reviewed. Deferred to
the coat's final polish (post-Beta, with the coat slivers), where it is decided.

**Open (Director):** cutscenes in the engine (the FULL in Godot, its cost) or pre-rendered (Blender only)? her hair black as the concept
art, or the brown both share (D87)? who paints TX-3 (Director by hand, or Claude projecting and the Director retouching)?

## 8. The budget contract

D34 as a working table. **Only the first block multiplies.**

| Term | Shape | Notes |
|---|---|---|
| body | `archetype(2) × silhouette(S) × pose(P) × yaw(4)` | the only multiplicative term |
| weapon | `weapon(W) × grip(≈3) × yaw(4)` | **grip, not pose** (D40) — idle/walk/turn share one |
| cape | `1 motion × animation frames × yaw(4)` | largest additive term; **variants are tint, not new motions** (D43) |
| rigid adornments | `item × pose × yaw(4)` | composited over a socket |
| colour / palette | **free** | shader uniform; the pattern already exists (`saturation`/`contrast` D31, `outline_width` D28) |

Order of magnitude at P=8, yaw=4: `S=7 → 448` body sets; `S=3 → 192`.
**Neither is measured. Neither is a budget until it is** (Part 0 discipline).

**What actually constrains (D42):** RAM, not CPU. Actors resolve serially per
TIC, so no frame ever animates twenty characters. And the multiplicative axes are
**mutually exclusive at runtime** — the player wears one archetype in one
silhouette class, so RAM holds *one loadout plus the guards on screen*, while the
catalog is a disk cost. Segment population (§14.1) helps too, but it is the
secondary factor.

**Still unknown:** the resident frame count once animation multiplies the pose
count. That is the number Part 0 exists to start pinning down.

---

## 9. Open questions

1. **Bone set** — §4.2's ~20-bone list is proposed, not ratified, and is now
   BUILT as 20 in Part 1. Prone and full-cover crouch are the poses most likely
   to demand more.
2. **How many silhouette classes** — D33 recommends 3–4 against seven armour
   tiers. The single number that most moves §8.
3. ~~**Character height**~~ **RESOLVED 2026-08-14 — see §4.7.** One voxel is
   0.20 m; standing 9.8 / crouched 5.5 / prone 2.2 voxels, measured and gated,
   not asserted.
4. **The free fallback for a purchasable state indicator** (D36) — either every
   cosmetic expresses hood/stealth mode, or a non-cosmetic cue is redundant with
   it. Must be settled **before the first cosmetic is authored**.
5. **How S2 gets its mockup** — generate via headless Blender (needs an install)
   or source a CC0 rigged humanoid (faster, biased silhouette). §6 S2.
6. **Where hood/stealth mode lives mechanically** (D37) — a fourth axis beside
   `agent.gd`'s three postures, or a modifier on `exposure_system.gd`'s five
   shipped exposure classes. Both are built systems; this is a gameplay
   question, and it belongs to GAMEPLAY-01 more than to this plan.
   **Narrowed 2026-08-15 by D53, not closed:** the transition is now known to be
   a player *action* with an AP price, which rules out a passive modifier that
   changes with no turn cost. **The price itself is unset** — the Director said
   *"gasta AP"* without a number, and the 2-AP economy makes 1 AP the only
   plausible value, but that is an inference and not a ruling.
7. ~~**Turn frame count**~~ **RESOLVED 2026-08-15 — see §6.** 23 in-betweens at
   30 Hz, an 833 ms turn, settled by blind randomised judgement with the range
   bracketed on both sides. Not asserted, and not read off a biased instrument.
8. **Whether the character's albedo needs bake-time grading** like the weapons
   did (§4.8). Unknowable until the first real bake is measured.
9. ~~**Vertical parallax (up and down)** — owned by no document.~~ **WRONG,
   withdrawn 2026-08-14.** It is documented in four places; see §4.7b's table.
   Not this plan's to own, and not an open question.
10. ~~**Which postures can change facing in place**~~ **RESOLVED 2026-08-15 by
    D46 + D47.** Movement snaps at the GU boundary and needs no transition yaws;
    only aim mode's deliberate turn pays for the other 92. **744 body sets, not
    4608** — the 6× saving landed on the cheap side.
11. ~~**How the professional showcase model gets AUTHORED**~~ **RESOLVED
    2026-08-15 by D49** — a dedicated, collaborative stage: open-source material
    imported, then the agent *and the clothing* sculpted. Part 8 is unblocked.
    Two things it opens, both listed below as #13 and #14.
13. ~~**Where a SCULPTED source file lives.**~~ **RESOLVED 2026-08-15 by D50** —
    the project is versioned, the exports are not; the official sprite library
    is committed only once the models are final. Original text kept for the
    reasoning: Every character artifact
    so far has been a headless Python generator, so the versioned artifact was
    the recipe and `ASSETS/*` could stay gitignored with nothing lost. A sculpt
    is not reproducible from a script: the `.blend` **is** the source. Either
    `.gitignore` gains a deliberate exception, or the model lives outside the
    repo under a stated backup convention. Losing it means re-sculpting it.
14. ~~**Licence provenance for imported open-source material.**~~ **RESOLVED
    2026-08-15 by D51** — material is *inspired by* CC0 rather than assembled
    from it, and the log is our own audit trail rather than a legal obligation.
    Still captured at import time; still cannot be reconstructed later. The convention
    exists and applies unchanged — per-pack `ATTRIBUTION.txt`, CC0 only, as used
    for the Quaternius weapon packs. Recorded here because provenance is captured
    **at import time** and cannot be reconstructed afterwards from a mesh.
    **⚠️ Re-weighted 2026-08-15 by D57.** D51 said *inspired by* CC0 rather than
    *assembled from* it; the Director has since asked for the opposite emphasis
    — *"pegar os diversos elementos menores com boa qualidade, mudar um
    pouquinho... e gerar um modelo grande, que vira a soma das partes."* More
    foreign geometry now survives into the result than D51 assumed, so **the log
    matters more, not less**. D51's rule is unchanged; the risk it prices went
    up. §5.1 carries the vetted shortlist and the two sources that fail.

15. **What the showcase model IS, if it ships as 2D** (D55). D33 splits the two
    representations as *gameplay silhouette shows TIER, the big model shows
    IDENTITY*. Deferring Part 8 is settled; whether the identity half survives
    as a 2D artifact, and what that does to D33's monetisation reasoning, is
    not. Does not block Part 2 — recorded so it is not met later as a surprise.

### The start scene — BUILT 2026-08-15

`tools/asset_generation/p8_sculpt_start_scene.py` →
`ASSETS/.../imported_models/agent/agent_sculpt_start.blend`. Evidence:
`Screenshots/history/p8_sculpt_start_scene.png`.

Its purpose is that **every ratified constraint is present as geometry rather
than as something to remember from this document**:

| Collection | Carries |
|---|---|
| `RIG` | the verified 20-bone T-pose armature + the seven §4.3 sockets, **generated by `p1_agent_model.py`, not copied** — D48 says the skeleton survives, so the sculpt must fit it |
| `BLOCKING` | Part 1's body, `hide_select` — a shape to work against and overwrite, never to sculpt by accident |
| `SCALE` | a 0.20 m voxel ruler to 3.20 m, the SLICE and ROOM lines, the 1.60 m GU floor footprint, and the standing / crouched / prone marks |
| `CAMERAS` | `CAM_GAME` at elevation 30 / azimuth 45 (D26 — a different angle breaks the runtime light maths silently) plus front / side / back orthos |

**The render preset is 133×196 from `CAM_GAME` on purpose** — F12 is a one-key
reality check at the size the player actually sees. S1 paid for that lesson on
2026-08-14: six compression variants were obvious at 8× and indistinguishable at
real size.

**⚠️ One discrepancy the scene draws rather than hides.** §4.7 records standing
incl. fedora at **9.8 voxels / 1.96 m**, but that was measured off the *S2
mockup*, whose hat perched above the skull. Part 1's fedora sits **on** the head
and the figure measures **1.898 m**. The load-bearing numbers are untouched and
exact — 1 voxel = 0.20 m, and the **body is 1.80 m = 9.0 voxels**. The 9.8 was a
hat, not a constraint. Both lines are drawn and labelled in their own colours so
the sculpt settles the hat's height deliberately instead of inheriting it.

**Known limitation, stated:** the ruler's labels are flat text facing +Y, so they
read correctly from `CAM_FRONT` and mirrored from `CAM_GAME`. Fine in an
interactive session where the viewport orbits freely; noted so it is not
mistaken for a bug.
12. ✅ **RESOLVED 2026-08-16 — 0.56 s per GU (2.86 m/s)**, settled by blind
    judgement with the pick INTERIOR to the range. Both halves of the finding are
    closed: the duration is applied to `agent.gd::step_duration`, and the
    per-tile `EASE_IN_OUT` tween is a chained LINEAR one. Original text kept,
    because the measurement is what made it a question:
    **`agent.gd`'s `STEP_DURATION` is 12.3 m/s** — measured 2026-08-15. One GU is
    1.60 m (`VOXELS_PER_UNIT_AXIS` 8 × 0.20 m) and the constant is 0.13 s, which
    is faster than the 100 m world record. Not a bug: it is a *"snappy tactical
    feel"* tuned for a 44×61 px vector diamond with no legs to contradict it. It
    becomes a real problem the moment Part 2 puts a walk cycle on screen.
    Related, same file: `_step_next()` builds a fresh `EASE_IN_OUT` tween **per
    tile**, so a five-GU path is five accelerate-decelerate cycles rather than
    one walk. Both belong to Part 3; neither blocks Part 8. Evidence:
    `Screenshots/history/s2_step_duration.mp4`.

---

## 10. Verification

Every Part closes under `CLAUDE.md`'s standing protocol — `project_lint.py`,
zero new warnings, `run_selftests.py` as the arbiter, `check_invariants.py`,
`gen_codemap.py --check`. Beyond that, three rules this plan inherits because it
is a **visual** system:

1. **A visual claim needs a real capture.** Never a written description standing
   in for one. A cited capture that must survive should get a non-`auto_` name —
   the rotation keeps only the 50 most recent `auto_` files, and 16 of 23 cited
   captures were already gone when this was measured on 2026-08-03.
2. **A green selftest does not mean the feature fires on the real map.**
   Synthetic fixtures are built with the data that works. Run the real path and
   read the real numbers.
3. **A pixel-diff gate must be earned before it means anything** — §6 S1 carries
   the full statement.

**Definition of done for Part 2**, the only Part with external dependents: the
vector placeholder in `agent.gd::_draw()` is gone, the agent renders as a baked
sprite holding a real weapon at all four facings under real room lighting, and a
capture shows it. Not "the pipeline works" — the placeholder is gone.
