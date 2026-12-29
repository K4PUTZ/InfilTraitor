# ACTOR — the log of its closed blocks and versions, 2026-07-26 to 2026-11-05

Moved out of the header of [`ACTOR_MASTER_PLAN`](../PLANNING/ACTOR_MASTER_PLAN.md) on 2026-12-29, word for word, in the order it had (only the relative links were re-aimed). A § here is that plan's.

**What is in it:** the coat study (2026-11-05, its numbers); when each row from D66 to D104 was added; the hero line's removal; the actors as billboards, then as live meshes; the living-beings track opened on 2026-08-13; the plan's versions v1.0 to
v2.0. The decisions themselves are the plan's §2, which wins over anything here.

---

> 🔬 **2026-11-05 — the coat study; the Director set the structural candidates aside ("precisamos entregar e não ficar testando coisas novas"): nothing below is in the base, the leaks were closed by hand keys (D103) and the flap skin (D104).** The female's `walk` has its `WalkFix` (D103, three edits, `fit/WALK_FIX*_FEMALE.blend`), but three structural causes were measured with no hand edit (`tripo_coat_study.py`, `tripo_coat_counterfactual.py`, `tripo_coat_render_score.py`; pixels summed over four views, mean / worst, female today -> candidate): (1) **skin:** the coat's torso does not follow what lies under it. D101's limits (x inside the shoulder joints, above Spine - 2 cm) left out 73 % of the female's waist sides (her hips are wider than those joints), still on the thigh bones; `write()` there also has a stale-iterator loop that removes 1 group of 6, so the file mixes old and new weights, up to 7 influences, while the export keeps 4; fixing the loop alone changes nothing. Copying the nearest under-vertex's skin with no smoothing takes the belt from 305 to 169 worst in `walk`, 337 to 210 in `run`, and halves the torso's bend (`walk` median 24.5 to 7.7 degrees; male 20.1 to 9.4): the "liquid" surface is mostly this. It moves the coat in `idle` (0.78 cm p95, 3.99 max) but not at rest. (2) **clearance:** that skin leaves the chest's shirt as it was (1466 to 1454 mean); the shirt stepping back 20 mm under the coat as one key for every clip gives 1044 (hand keys 1157). 20 mm on the trousers facets the thigh in `run`; 8 mm does not, by eye on one frame. (3) **the lining:** the inner wall comes through the skirt; stepping it in 8 mm takes those patches from 455 to 141 in `walk`, 1290 to 257 in `run`, the outside unmoved. The male's `run` agrees (1140 to 418), his `walk` and `idle` barely move (852 to 1047, 935 to 847): his lining is not solved. **Not solved by any of this:** the thigh through the skirt in `run`, on both figures; D94's numpy push did not end it and opens the lining widely, and it is unjudged in the engine. The candidates would obsolete or change the three corrective keys, which were made on today's skin. Unmeasured: a shirt / trousers key's cost on the Moto. **To try later (Director):** a stiff lapel, "papelão" inside, from the belly round the back of the neck and back, to hold the coat's shape. **Trap:** `AGENT_MALE_A.blend` is saved with the buckle in Edit Mode, and a glTF import then writes its 42-vertex bone sphere into that mesh (88 -> 130 vertices); `tripo_pose_fix_back.py` saves, so it now clears the active object first.
>
> ⏭️ **2026-11-05 (end) — the six corrective keys are done (female `IdleFix`/`RunFix`/`WalkFix`, male `IdleFix`/`WalkFix`/`RunFix`, `ACTOR` D103) and the male's front flaps skin uniformly (D104). Next, by the Director's order: the transitions between idle / walk / run (MOVEMENT), then texturing (ACTOR), then the models in the game and on the Moto. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-05_CORRECTIVES_FLAP.md`.**

> ⏭️ **2026-11-04 (later) — D99 added: the four hand-finished poses are FROZEN in `ASSETS/MODELS/actors/agent/<fig>/base/`, read-only, with a SHA-256 manifest; this bends D97's "the A stays the original". The A/T transition must map their different topologies first.**

> ⏭️ **2026-11-04 — the hero line leaves the tree (D85's consequence; Director, on the code review's list: "Pode aplicar").** `tools/asset_generation/hero/` but the faction palette and textures, the bench's `quat` and `hero_*` modes with their costume suffixes, and eight retired `p*` scripts are gone (git history, last at `9316d8c4`); the models are in `ARCHIVE/hero_sources/`, so citations of them in older rows are history. D70-D72's prototype shaders (`actor_cloth3d`, `actor_mask_eye3d`, `actor_mask_halo3d`, `actor_cloak3d`) stay in `godot/shaders/`, unwired, until those features reach the Tripo Agents. The game's own rig keeps its chain until `MOVEMENT` MV-4 (`docs/history/character_bake_pipeline.md`).

> ⏭️ **2026-11-03 — D97 and D98 added: the T pose is a WORKING state and the way back is exact (`tripo_fit_from_tpose.py`, 2·10^-7 m); a T edit that is not an A edit lives in a `TFix` shape key (the A rest stays the original, bit for bit); the Director finished both T poses with their coats BY HAND (`COAT_FIT_<FIG>_T_HAND.blend`) and the next step is to match their topology to the A (D97). The study of what is never seen found 30 % of the male shirt and 8 % of the female's hidden once only the KEPT pieces count (shirt, trousers; hair, hat, coat, belt, shoes, tie are replaced), and deleting it with a one-ring margin changes 5 / 0 pixels (D98); it is NOT in the build.** Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-03_TPOSE_FIT_HIDDEN_FACES.md`.

> ⏭️ **2026-11-02 — D95 and D96 added, PLAN ONLY (nothing of D95 is built but the zone script): the coat's emblem decal is DATA, not geometry — a garment MESH carries a decal ZONE (authored once per mesh, by script), the logo is an `emblem_<id>.png` resolved at runtime through the facade's tier ladder (`user://textures/emblems/` → `res://ASSETS/emblems/` → none), and a store item carries no decal of its own (D95); the sold coat is `COAT_BASE` (4 999 faces), the game coat derives from it and the dress step degrades it, so the dressing is redone with the Director's own hands after the decal pipeline test (D96).** The zone, formal: a rectangle 0.220 u wide by 0.339 u tall (u = the coat's height at rest) centred on the spine at 0.74 u, projected from behind; on the game figure ≈ 30 px at 190 px. The test (D95, end to end, acceptance in the row) runs on the CURRENT dressed coat: a pipeline test, not a look test. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-11-02_COAT_TEXTURE_DECAL.md`.

> ⏭️ **2026-11-01 (later) — D94 added: the legs PUSH the coat. Each vertex of the coat's skirt is moved in the vertex shader, along a direction baked into the model, to the far side of the leg capsules its ray crosses: the back raises a bulge over the trailing leg, the front flaps slide sideways off the knee, and the coat is a function of the current pose alone (no state).** Skirt vertices deeper into a leg than at rest, per frame, on the male's walk 58.7 -> 0.0, run 62.3 -> 0.0; Moto g04s, 9 light Agents walking: +1.0 to +1.2 ms. D88's springs add little on top of it (the Director decides whether they stay). Next: T4, the Godot adapter, which must attach `CoatPush3D`.

> ⏭️ **2026-11-01 — D91 BUILT, D92 and D93 added: the two Agents are finished in Blender in a FULL and a LIGHT version (the light one 4.6 k tris), measured on the Moto, with the floor-leak, hole, shard and armpit rules in the build.** The light Agents cost half of the shipped agent per figure (+3.0 vs +5.8 ms for 9); the full ones are for the showcase. Next: T4, the Godot adapter for the 65-joint rig. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-31_PRIMARY_ITEMS_COAT_EMBLEM.md`.

> ⏭️ **2026-10-26 (later) — D85 added: every character comes from TRIPO (paid plan, outputs ours) as a whole generated model rigged by Tripo on the MIXAMO skeleton; our code adapts to that rig instead of converting each model to ours. It supersedes D84's build route (our body + `COAT_SRC`); D84's look stands. The coat's auto-weights are cleaned by `tools/asset_generation/tripo/tripo_coat_weights.py`.**

> ⏭️ **2026-10-26 — D84 added: the Director's sheets are the Agent's final look; hero v6 (`LOOK=infil`, `COAT_SRC`, `HAIR_CUT=messy`, `FACETED`) builds it, the coat generated on the PC from his coat sheet and re-cut to our body (a look-only prototype by its licence).**

> ⏭️ **2026-10-26 — D83 added: the VISION moves from the hat-mask to GOGGLES, a piece of their own (from another faction, possibly the Militia; vision types unlocked over time; a cosmetic family); the eye glow and its penalty are the goggles'; the club's assassin wears the mask without them; D71 and D77 point to it.**

> ⏭️ **2026-10-26 — D81 extended: the target face drawing, the collage question (the source fails, the technique works), and the hooded eye (`hooded_eyes`, an opt-in FEATURE; the lashes live in `Eyebrows`). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-26_COLLAGE_TARGET_FACE_HOODED_EYE.md`.**

> ⏭️ **2026-10-25 — D81 (the Agent's face: the Director's base and the signature features to compose) and D82 (one reversible yellow / black coat for two looks, the disguising tie; the first build parked) added.**

> ⏭️ **2026-10-25 — D80 added (the fedora is Michael Jackson's "Smooth Criminal" one, in black), D79 extended (the coat's collar turned down with peak lapels; the trench coat and Dick Tracy research).**

> ⏭️ **2026-10-24 — D79 added (the coat as a kit, an older Agent):** the overcoat is fitted on a tailor's dummy (no muscles in it), hangs from the hips and is split into four modules (body, sleeves, collar, skirt) with shared seams; the face ages by a knob (`AGE`, weathered but fit: the Geralt brief) plus optional scars. Built in `hero_tailor.py` v5.2; breakdown, variants and the age level await the Director.

> ⏭️ **2026-10-23 — D78 added (faction dress):** a faction is packaging on the same dress (colours, symbols, pins, accessories; the banner in the ranking portrait); every faction's field officers wear an overcoat, the Agent's is the FID investigators' mustard, and the LED coat (D72, now the Corporation's secret project) imitates any faction's officer from afar. D70 and D72 carry the 2026-10-23 notes. Design side: `DESIGN_MASTER_PLAN` §2.1, §10.0, §10.5, §11.6; palette and pieces: `COSMETICS_MASTER_PLAN` §9.

> 🧭 **2026-09-27 — reorganization pointer.** This plan's live thread (D64/D65, actors and props as meshes) is executed by `RENDER3D_MASTER_PLAN`'s `R3D-ACTORS` / `R3D-PROPS` tracks. This file stays the decision register (cite D-rows); read `RENDER3D_MASTER_PLAN` for current status.

> ⏭️ **2026-09-30 — D66-D69 added (props):** a prop model conforms to a SLOT and its colour comes from the material registry (D66); Tier 4 is replaced by 1/8 GU voxel fragments on a blast and ends as a persistent cosmetic pile (D67); one colour grade in the board's shaders, contact shadows after the destruction (D68); content is local, forgiving, fallback to the generic (D69). The builds are [`PROPS_TIER4_PLAN`](../PLANNING/PROPS_TIER4_PLAN.md) and [`PROP_PIPELINE_PLAN`](../PLANNING/PROP_PIPELINE_PLAN.md).

> ## ⏭️ 2026-09-23 — actors become LIVE MESHES, static props become meshes (D64, D65)
>
> Measured on the Moto in `RENDER3D_MASTER_PLAN`'s R3D-SPIKE-3D and approved by the Director: the agent and
> the guards render as the rigged mesh itself (D35's source, one joined skinned mesh, animations as actions),
> lit by the board's own cell planes — never by Godot lights. 9 walking rigs cost +1.0 ms, 20 static props
> +1.5 ms (real lamps: +2.4 and +9.7). **This reopens D17, D34, D42, D44 and D62** (each row says how); D26,
> D35, D46, D47, D61 and D63 hold. The build is `RENDER3D` R3D-ACTORS and R3D-PROPS, after R3D-END.

> ## ⏭️ 2026-09-18 — actors and props are now billboards in the 3D board (`RENDER3D` R3D-4)
>
> No decision here changed. The baked frames, D17's normal-map relight, D44's four facings and D47's
> GU-boundary snap are exactly as decided; what changed is WHERE the pixels land. `AgentSprite` still
> decides what is shown and `ActorBillboard3D` mirrors it into depth-tested world-vertical quads (R3D-4a:
> billboard +0.4 ms vs +9.9 ms for a depth-composited sprite on the Moto; the Director ratified the
> billboard). `PropBillboard3D` does the same for the grenade and the floating collectible. Real 3D meshes
> in the scene are parked for after R3D-ROT (see `RENDER3D_MASTER_PLAN`).

> ## ⏭️ 2026-09-15 — the board moves to 3D; no decision here changes
>
> [`RENDER3D_MASTER_PLAN`](../DONE/RENDER3D_MASTER_PLAN.md) draws the board in Godot 3D.
> - **D26's camera, 30° down and 45° around, is that board's camera.** It is the angle
>   every bake is taken at, so a baked sprite and the 3D board share one projection.
> - **How sprites get depth against walls is R3D-4:** billboards against depth-composited
>   2D, measured, with the look call to the Director.
> - **D17's normal-map relight, D44's four facings and D47's snap** are constraints on
>   that choice, not open questions.

> ## 🟢 THE LIVING-BEINGS TRACK IS OPEN (Director, 2026-08-13)
>
> *"Agora chegou a hora de produzir realmente o personagem. Vamos discutir
> melhor como trabalhar na construção do modelo em seguida."*
>
> **D18's deferral is lifted.** Parts 1 (twin + pose scaffolding), 3 (damage
> integration) and 4 (clothing/weapon layering) are no longer waiting on a
> sequencing call. The objects track did its job: the bake rig, the relight
> shader, the runtime sprite consumer and a real cost floor all exist and are
> proven on two objects.
>
> **Nothing is designed yet, on purpose.** The Director asked to *discuss* the
> model's construction before it is planned, so this revision does exactly one
> thing: it records that the gate opened, and dates it. The decisions from that
> conversation land as new D-rows and a revised Part 1 — **not written here in
> advance.** §7's open questions 1, 3, 4 and 5 are the ones that conversation
> has to answer, and they are still open.
>
> ### 🔵 UPDATE 2026-08-14 — the conversation happened; D32–D38 are its record
>
> The persona/model conversation the banner above was waiting for ran on
> **2026-08-14** and produced seven ratified decisions, **D32–D38** in §2. What
> closed: **the source is a rigged low-poly mesh** (D35 — this was the question
> gating the other four), **identity lives outside the body and the body is a
> two-archetype legibility contract** (D32, closing the 2026-08-13 session's
> question 5), the tier/silhouette model (D33), the cost contract that keeps the
> combo space additive (D34), the cosmetic/state boundary (D36), the hood as a
> back-mounted layer that opens a real stealth mode (D37), and the verdict on
> reusing the Baking System (D38).
>
> **Parts 1/3/4 are still not written.** The Director asked to *register*, not to
> plan, and this update honours that literally: §2 grew, the banner and §7 were
> reconciled so the document does not contradict itself, and nothing else moved.
> Still open and now the top of the list: the turn (snap vs. turn-through), the
> facing count, and the minimum viable pose set — §7 #21–#26.
>
> **Two other workstreams are gated on this track**, both recorded 2026-08-13:
> firearm **aim mode** (`WEAPON_MASTER_PLAN` §5c / D31–D36) and **W-PRECOOK**
> (deferred to `docs/production/milestones.md` → M7.0, D30). Both need an agent
> that exists as a model and holds a weapon — which is **Part 4**, the last of
> the three Parts this note reopens. That makes Part 4 load-bearing for the
> firearm work, not just for cosmetics.

**Status:** 🟡 **Part 0 DONE (2026-07-26). Part 5a (Showcase) first cut DONE
2026-07-27 — a real shotgun renders live, auto-spinning, in a main-menu
screen with a verified adaptive layout. Part 6's first exercise (floating/
rotating collectible with real normal-map lighting) also DONE 2026-07-27 —
see D22. 2026-07-28: open question #16 closed (D23, perspective-aware
light-direction), the grenade moved onto the same real-3D-bake pipeline as
the shotgun (D24), TEST-ZONE props fixed to sort by real depth instead of
"always on top" (D25), the bake/rotation sweet spot standardized into
`CollectibleBakeConfig` for reuse by future collectibles (D26), and a
silhouette-accurate ground shadow with a sharp/soft depth crossfade shipped
for the floating collectible (D27).** Objects track continues (Part 6's
formal design is still open);
living-beings track (character twin, pose library, damage/clothing
integration) deliberately deferred to a second phase, per the Director
(2026-07-26). Started as a pure decision register from Director
brainstorms; now has three real, working pieces behind it. Written down now
so the decisions are not re-litigated when someone does pick each track up.
**Baseline:** tag `verified/v0.9.0`. No `verified/` tag cut since — `main` is
ahead at VERSION 0.9.81+ (includes the CC0 voxel-import feasibility spike,
the TEST-ZONE right-click "Detonar" context menu, and the full Voxel Light
Foundation, all precedent for this plan — see §1 and D13).
**Companions:** `DESTRUCTION_MASTER_PLAN.md` (owns the `Voxel`/dirty-flag/TIC
machinery this plan reuses for damage — see §3; also the origin of
`PropDef.layers`, which this plan is what finally needs it consumed — see D7),
`VOXEL_LIGHT_MASTER_PLAN.md` (the per-face brightness-bucket mechanism D13
reuses for actor/object bakes — see D13), `docs/history/BAKE_SYSTEM_REFERENCE.md`
(bake canon this plan's sprite-bake step should follow, not reinvent),
`docs/systems/AI_MASTER_PLAN.md` (guard behavior/FSM — orthogonal to this
plan, same actors), `ASSETS/ART_SPECIFICATIONS.md` §5 (the planned `.vox`
import pipeline D12/D15 generalize).
**Authored by:** solo-mode agent, transcribing Director brainstorms
(2026-07-21, D1–D9; 2026-07-26, D10–D21) into a decision register — every D
below is something the Director said "sim"/"ok" to in the corresponding
conversation, not a proposal awaiting ratification.

**v1.1 (2026-07-26):** added D10–D15 and Parts 2b/5-revised from a Director
session on the asset pipeline specifically — live 3D inspection windows,
voxel-twin-vs-imported-mesh source flexibility, lighting reuse from
`VoxelLightField`, rotation frame-count budget, and mass-import automation.
D1–D9 and Parts 0–4 are unchanged; Part 5 is revised (not renumbered) because
the live-render insight supersedes its original "bake at ×32" framing — see
Part 5's own note.

**v1.2 (2026-07-26, same-day continuation):** Part 0's real numbers (§4 —
~500ms/pose, ~360MB at ×8) directly motivated a bigger revision, decided in
the same session: **the digital twin no longer needs multiple pose bakes at
all.** It becomes a showcase-only, mostly-static asset; a *separate*,
deliberately simpler "simplification" system (D16) carries every runtime
angle/pose/situation, referenced against Moonwalker (Arcade) and Sonic's
in-game sprite as the target art direction. This **supersedes D2's gameplay
tier and D3's pose-library-from-the-twin framing, and revises D1/D4** — see
each D's own inline flag; **original text is kept, not deleted**, per this
project's standing no-silent-rewrite policy. Also added: normal-map lighting
for flat simplification sprites without voxel geometry (D17), an explicit
objects-before-living-beings sequencing call (D18), "authoring time doesn't
matter, only runtime cost does" as a named principle (D19), the Showcase
main-menu screen as Part 5's first concrete application (D20, Part 5a), and
the shotgun collectible's render path (D21). New Part 6 (simplification
system) is deliberately left unspecified — the next real open question, not
solved today.

**v1.3 (2026-07-27):** Part 5a built and verified for real — a CC0 shotgun
(Quaternius "Ultimate Guns Pack," license recorded) renders live via D12's
imported-mesh path (first exercise of that decision), auto-spinning, in a
new Showcase screen off the main menu. D20's adaptive layout (bottom strip
portrait / side panel landscape) confirmed with real captures at both the
project's actual mobile viewport (390×844) and its desktop default
(1280×720) — not code-reading. D17 (normal-map lighting) intentionally not
touched yet, per the Director: prove the rest of the mechanism first, test
lighting after. No decisions changed; D10/D12/D20 are now demonstrated, not
just ratified.

**v1.4 (2026-07-27, same-day continuation):** D17's normal-map lighting
tested for real — Part 6's first concrete exercise, a floating/rotating
shotgun collectible (D21) instantiated in the PLAYGROUND test zone. New
`actor_frame_bake_spike.gd` (24 frames × flat-color + view-space-normal-map
pair, same fixed isometric camera as gameplay) and
`flat_normal_relight.gdshader` (continuous per-pixel N·L + specular,
deliberately not bucket-quantized like `VoxelLightField`) feed a new
`FloatingCollectible` node wired to the real `LightRegistry`/`LightSource`
data (D13's same source). Frame count/rate decided: 24 frames at 24fps (a
round one-rotation-per-second, and the rate future character pose animation
is expected to share — not 60, per D14's "budget it, don't assume it").
Confirmed by real captures, isolating shader correctness from the
grid→world light-direction mapping's current limits — see D22 for the full
finding. **New:** D22 (test result), open question #16 (perspective-aware
light-direction mapping). No prior decision changed.

**v1.5 (2026-07-27, same-day continuation):** Director feedback after
watching the live collectible in-game: the spin read far too fast, and the
sprite a little small. **Corrects a category error in v1.4's "24 frames at
24fps" framing** — that number was the *bake* frame count/budget (D14,
still correct and unchanged as a bake decision), not a visual rotation
speed; tying the on-screen spin rate directly to the bake's frame-advance
rate produced a full 360°/sec turn, since each of the 24 baked steps is
15° and all 24 were being cycled every second. Decoupled the two: the
object's visual angular speed is now its own constant
(`ROTATION_DEG_PER_SEC := 14.0`, `floating_collectible.gd`), set to match
`showcase_panel.gd`'s `SPIN_DEG_PER_SEC` exactly, so the twin and the
in-world collectible read at the same, deliberate pace. Also bumped
`SPRITE_SCALE := 1.15` (a first-guess visual nudge, same category as
`MESH_SCALE`, §7 #17). Part 6's "Frame count/rate" bullet below is revised
inline, not deleted — see its own flag. No decision register entry changed;
this is an implementation correction, not a new ratified choice.

**v1.8 (2026-08-14):** the persona/model conversation D18's reopening banner was
waiting for. Seven new decisions, **D32–D38**, transcribed from a single Director
session — same register discipline as D1–D9 and D10–D21 before them (every row is
something the Director decided in conversation, not a proposal awaiting
ratification). The load-bearing one is **D35: the source is a rigged low-poly
mesh**, which was the question gating the other four left open on 2026-08-13, and
which D34's arithmetic had already made nearly self-answering. No prior decision
is reversed; **D12's per-object source choice is narrowed for characters
specifically** (D35), and **D16's twin/simplification split gains a second
justification** it was not designed for — monetisation, not bake cost (D33/D38).
Parts 1/3/4 remain unwritten on purpose.

**v1.9 (2026-08-14, same-day continuation):** **D39–D42**, from the Director's
reply to v1.8. The substantive change is that **poses were never the deliverable
— animation between them is** (D39), which is what turns D35's rig from a
convenience into the load-bearing choice, and which puts the facing count under
an *open gameplay* decision (diagonal movement, `DESIGN_MASTER_PLAN` §18) rather
than an art one. D40 answers the Director's own worry about animating clothing —
it does not arise, because D33 already made armour a silhouette class rather than
an item — and **refines D34's weapon term**: the weapon layer indexes on grip
(≈3), not on pose (≥8). D41 makes guards nearly free and, in doing so, answers
§7 #6 and settles #21 *for guards* (turn through, authored head lead). D42
sharpens D19: the binding constraint is **RAM, not CPU**, and the dominant
mitigation is that D34's multiplicative axes are mutually exclusive at runtime —
the catalog is a disk cost, RAM holds one loadout. Two new open items (#27 cape
deformation, #28 the measured resident set); two long-standing ownerless tracks
homed into new milestones (GAMEPLAY-01, MONET-01). Parts 1/3/4 still unwritten.

**v2.0 (2026-08-14, same-day continuation):** **D43–D45**, and the version bump
is earned rather than cosmetic — **D44 removes the last way this plan's budget
could grow.** The facing count had been hostage to `DESIGN_MASTER_PLAN` §18's
open diagonal-movement decision (D39); ruling that a diagonal step is two
orthogonal GU steps settles the *rendering* consequence without settling the
gameplay question, and pins the yaw axis at four forever. §18 was updated to
record the same ruling from its own side, so the two documents cannot drift.
D43 closes the cape (synced layer, variants as tint over one shared motion —
the more expensive branch, taken deliberately, since a cape baked into the
silhouette is scenery rather than merchandise). D45 answers the Director's
Diablo question — **mirroring is rejected**, because at four facings it saves one
frame set in four while inverting every asymmetry, and because a mirrored frame
would also need its normal map's R channel negated. Open questions 22 and 27
close; 21 becomes a spike rather than a question; 28 is rewritten as the two
Director-approved spikes, deliberately split because only one of them needs an
asset the project does not have. **Parts 1/3/4 still unwritten** — this remains a
register, not a plan.
