# WEAPON_MASTER_PLAN
## The Arsenal — What Weapons Exist, and What Each Does to the Scenario — v1.2

> ✅ **2026-12-27 — A SHOT AGAINST COVER: THE MECHANISM IS RULED, planned for GAMEPLAY-01 (§5d).** Asked by the Director as a middle ground between X-COM and Phoenix Point: one die a round against the % shown, with three ends (it reaches
> him, the cover holds it, it goes wide); what the cover holds breaks the cover's own voxels, for good; and when the enemies shoot back. Read in five other games, tried with the game's own damage ladder. The Director, the same day: *"vamos com esse mecanismo, mas de fato não precisa implementar agora"*. Nothing of it is built.

> ⏭️ **2026-10-17 — a SHOT ON CLOTH AND CARDBOARD, and why panels must `block` (`ROOF_MASTER_PLAN` v0.43).** A half-thickness `panel` never blocked a round (nor movement, nor sight): only glass has its own path, so a shotgun round at a guard behind a stall's cloth wall passed through it untouched. A panel may now carry `"blocks": true` (`MapCompiler` adds the edge to `blocked_edges`; off by default, so curtains authored before are still walked through) and the stall's panels do: three shots at a guard behind the fabric quitanda broke 9, 1 and 1 voxels (passage CROUCH), each redrew the cloth with the hole (`Board3DLive.shot_touched` -> `Room._on_shot_touched`) and a little soot on its edge. A cloth or cardboard wall is a SHEET (`SoftSheet3D`): its holes are redrawn by swapping the skin, never by a flat face. Per-material shot and blast videos: `tools/persistent/material_videos.py`.

> ⏭️ **2026-10-12 — HOLE-ONLY MATERIALS TEAR (Director).** A hit on plywood, cardboard or fabric destroys an irregular patch (`ShotPunchTable.TEAR_SIZE` 4 / 5 / 6 cells besides the struck one, a hashed random walk, the SAME cells on both slices), so a shotgun's pellets sum to a CROUCH passage (`[SHOT-PASSAGE]`: measured 52-72% removed against the 50% bar, plywood, one boot per aim); plain wood keeps clean holes. The middle of the break is cut out and thrown with the shot (`RubblePresets.ZONE_RADIUS`). Record: `ROOF_MASTER_PLAN` v0.17-v0.19.

> ⏭️ **2026-10-07 — THE FRAG GRENADE IS THE STRESS CASE, AND IT SHIPS (Director).** `bombs/frag_grenade.json` + `CRATER_MAX_FACTOR` 0.40 are deliberately far stronger than a real fragmentation grenade (it digs the floor and makes craters): all the engine work so far (shots, VFX, bombs, fire, smoke, soot) is the stress layer, so everyday play has headroom. **This grenade stays in the game as one of the player's last acquisitions**; a reduced everyday bomb (crater, reach, damage) comes at finalisation. **Budgets are judged ON this grenade; never weaken it to meet one.** Measured 2026-10-07 (real PLAYGROUND plan, `blast_purity_selftest` at GU 29,6 / 41,6, damaged voxels 617 / 1 664): x0.8 on `destroy_ring_weights` alone -2 % / -2 % (the floor crater, radius-driven, does most of the destroying), x0.8 on all three tier weights -12 % / -4 %, plus the crater radius x0.8 -27 % / -9 %: **cost is not proportional to damage**, so the fixed parts (glass per pane, flash, light, cook walk) stay in the final game. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-07_PERF_REVIEW.md`.

> 🧭 **2026-09-27 — reorganization pointer, updated same day.** W-PRECOOK built. D12-D20 (§5b) stay ratified but unbuilt — listed in `RENDER3D_MASTER_PLAN`'s OPEN THREADS. **"Which face was struck" (flagged 2026-07-31) is CLOSED (Director, 2026-09-27): moot by the 3D mechanism** — true 3D geometry answers it directly (a real raycast/normal against the voxel face), no separate simulation of "3 directions" needed. The weapon bench itself stays untouched until new weapons arrive (Director, 2026-09-26).

> ⏭️ **2026-09-22 — SOOT-STAMP:** a firearm's scorch is an L1 ball of `WeaponDef.soot_radius` voxels (weapons JSON, default 3) around the voxels the shot touched, stamped once ~2 frames after the impact (~4 ms desktop, 15–19 ms Moto). The darkest tone lands only on voxels touching a hole. D24's derived soot is superseded. See `SOOT_MASTER_PLAN`'s top note; `PROMPTS/DONE/RESUMO_SESSAO_2026-09-22_SOOT_STAMP.md`.


> ⏭️ **2026-09-23 — the end of RENDER3D rewritten (Director):** the 2D board retires when nothing depends on it, not when the look matches. R3D-8 is renamed **R3D-END**, with six stages before it (R3D-8 to R3D-13); the look register moves after the end (R3D-LOOK), and rotation becomes R3D-ROT. See `RENDER3D_MASTER_PLAN` v1.19.

**v1.2 (2026-08-20) — W-PRECOOK is BUILT; §0 carries what it found.** The
deferral below did its job and is now history, not status: §6c supplied the
shooter and the aim window D30 was waiting for, and the pre-production shipped in
`ed465ac7` + `83e78d11`. The headline is not the speed, it is that **the
measurement in §0 named the wrong cost** — the destruction resolves in 1.3 ms and
the real bill is `create_alternative_tile()`, charged **once per FRAME THAT MINTS,
not per mint**. Read §0's status block before touching anything in this
subsystem. Nothing in v1.1 is retracted.

**v1.1 (2026-08-13) — the shooter arrives, the optimization moves.**
**W-PRECOOK (§0) is DEFERRED** — out of "next session", into the **last item of
GAME-01, the combat milestone** (D30; briefly assigned to M7.0 the same day and
pulled forward). Its measurement and both routes are unchanged; only the
schedule moved. **Aim mode is SPECIFIED** in its place: weapon selection on
1/2/3, `S` to aim, a cyclable target list with a visible hit percentage,
immediate pre-resolution of the current target, and a second input to fire
(D31–D38, flow in §5c). **D36 and D37 both change things elsewhere:** a shotgun
computes its whole all-miss plan and lets the rolls decide which parts become
real; and the agent is **not** restricted to one weapon, which supersedes
`DESIGN_MASTER_PLAN` §10.2's one-per-mission loadout rule. §7c holds six
questions raised against aim mode — **Q1 and Q2 closed same-day** (D37/D38); the
four that remain are balance and scope, not shape. Nothing below is retracted.

**Status:** 🟢 **Catalog drafted, first shot fired, shot-physics model
brainstormed 2026-07-29 — and the CONE model itself rebuilt 2026-07-30 (D26-D28):
per-projectile point impacts, no flood-fill, no hard range cap.** `BlastCalculator.select_cone_pellet_impacts()` +
`apply_point_impact()` are real and selftested (35/35); the shipped `flood_gu_cone()`
+ `apply_container_damage()` area-scatter this section originally described for
CONE is **superseded**, not merely planned to be. D12–D20 (§5b) otherwise remain
**ratified but entirely unbuilt**, and D13 **supersedes D1/D2's cone-as-volume
for every firearm** — which is the correction to what actually shipped. Of the nine
questions raised against it (§7a), **S1, S2, S3, S4, S5, S6 and S7 are now
closed** (2026-07-29/30) — most recently **S7 by D25** (2026-07-30): a shot
always targets an actor picked through the contextual menu, never a free-aim
direction, so **Part 3b (`LINE`) is unblocked**. **S2 closed via
`DESTRUCTION_MASTER_PLAN` D22**: a real `DENTED` damage tier, every material
can reach every tier, logic AND texture layers shipped 2026-07-30 (D22's own
placeholder marks, then D23 same day giving blast damage its own irregular
mark family distinct from a bullet's round one, amended 2026-07-31 for mark
size/legibility). **S3 closed and shipped as `DESTRUCTION_MASTER_PLAN` D24**:
soot for both explosions and firearms is now derived fresh every repaint from
which voxels are absent, never stored. *(⛔ The "never stored" half is superseded
by the Director's 2026-08-27 ruling — the soot map becomes the source of truth;
see [`SOOT_STORAGE_REFORM.md`](../DONE/SOOT_STORAGE_REFORM.md). **Not started**, so the
sentence still describes today's code. What does NOT change is the part S3 was
about: explosions and firearms keep sharing one mechanism, and both write through
the same single producer.)* S8 and S9 are explicitly deferred to
the Actor/Combat wave, and two of the four pre-existing §7b questions (1 and
4) are closed alongside them. **Open going into the next session** (found
2026-07-31, real capture): damage marks don't yet know which face of a voxel
actually faced the blast — `DESTRUCTION_MASTER_PLAN.md` §7 item 6, pending a
diagram from the Director before it's designed.
Parts 0–3 are done: the bench exists, `WeaponDef`/`WeaponRegistry` are real,
`CONE` is implemented and selftested, and right-clicking a bench shotgun opens
"Atirar" and chews a real wedge out of a real wall. `LINE` (pistols/rifles) and
Part 4 (the non-destructive tier) remain open, and D1/D2/D7 are now **shipped
rather than proposed** — they were ratified by being built and captured. What
follows below was written before any of it existed; the original wording is
kept, per this project's no-silent-rewrite policy. This document
exists because `docs/production/roadmap.md` and `docs/production/milestones.md`
have both carried the same entry since 2026-07-26 — *"Ranged weapon (shotgun) +
shot-based wall destruction | New mechanism, no plan yet | Not started, not
scoped"* — and the Director asked for the catalog before the mechanism: *"pra
isso precisamos definir que tipos de armas vamos usar pra fechar o modelo de
destruição. Vamos fazer um plano para catalogar essas armas que podem afetar de
alguma maneira o cenário."* Part 0 (the test-zone bench) is **DONE**; every
other Part is open. Nothing here fires a shot yet.
**Baseline:** VERSION 0.9.84, commit `e98ad25`.
**Companions:** `DESTRUCTION_MASTER_PLAN.md` (owns how any shape becomes broken
voxels — `BlastCalculator` is the sole writer of `Voxel.set_damage()`, see §3),
`ACTOR_MASTER_PLAN.md` (owns how a weapon is *displayed* — bake pipeline, D12's
imported-mesh path, D26's `CollectibleBakeConfig`), `docs/systems/AI_MASTER_PLAN.md`
+ `docs/systems/noise.md` + `docs/systems/perception.md` + `docs/systems/occlusion.md`
(own every non-destructive effect, see §3), `docs/DIRECTION_GLOSSARY.md`
(the compass vocabulary any aimed weapon must use).
**Authored by:** solo-mode agent, transcribing a Director brainstorm
(2026-07-29). Rows marked ✅ are things the Director said in that conversation;
rows marked 🟠 are the agent's proposals and are **not ratified** — they are
written down so they can be argued with, not so they can be assumed.

**Explicitly out of scope for v1, Director's own sequencing:** *"posteriormente
iremos trabalhar mais detalhadamente em raridades, e stats como dano, firerate,
accuracy, etc."* Rarity tiers, per-weapon stat tables, ammo, AP cost and
progression/unlocks are all deferred. v1 answers one question only: **which
weapons exist, and what shape of effect does each one put into the world.**

---

## 0. Firearm pre-production (W-PRECOOK) — ✅ BUILT 2026-08-19/20

> **Status, ahead of everything below.** The deferral held until the agent existed
> and held a weapon, exactly as D30 required; §6c then supplied the shooter and
> the aim window, and W-PRECOOK shipped in `ed465ac7` with W-PRECOOK-02
> (`83e78d11`) closing the last of it. **Everything in this section stays as
> written** — the measurement, the contrast with the blast, both candidate
> routes — because the deferral reasoning is still the record of why it waited.
> What follows is only what the build found.
>
> **The measurement below named the wrong cost, and finding that out was the
> work.** `repaint ~310 ms` is real, but pre-computing the *destruction* saves
> none of it: damage resolution is 1.3 ms, 0.2% of a shot. The cost is
> `create_alternative_tile()`, and:
>
> ⚠️ **THE TILESET REBUILD IS CHARGED ONCE PER FRAME THAT MINTS, NOT PER MINT.**
>
> 412 mints in one frame cost ~264 ms; 442 spread over 11 frames cost ~205 ms
> *each*. So the warm mints in ONE frame, during the aim, against the world as it
> will be — and any change that spreads minting is a regression however
> reasonable it sounds.
>
> **What W-PRECOOK-02 added:** `BlastCalculator.plan_point_impact()`, D30's ladder
> as a PURE plan that `apply_point_impact()` then applies, so the warm can resolve
> which damage-VARIANT atom each voxel will move to
> (`VoxelBoard.resolve_damage_swap_for()`) instead of guessing it. Mints after
> the warm: **36 → 0**.
>
> **Per-frame result on PLAYGROUND, `INFILTRAITOR_CAPTURE_ACTION=shot_filmstrip`,
> `--fixed-fps 60`:** the right-click that opens the menu **12-43 ms** (it was
> 160, all of it the `aimed` grip's first texture load — W-LOAD-02 moved that to
> the map load and the menu now opens on `open_menu_for()`'s first line), the
> trigger frame 10 ms with no lag at the button, the projectile at frame rate,
> then the aim warm ~500 ms, the impact **87 ms**, the soot ~228 ms. Zero TileSet
> alternatives are minted after the warm, for all three firearms.
>
> **The impact frame's residue was a ONE-OFF, and W-LOAD-01 moved it to the load.**
> Found by firing twice in one boot (`INFILTRAITOR_SHOT_FILM_SECOND_AT=<frame>`):
> the FIRST impact frame cost 303 ms against 79 ms of CPU, the SECOND 82 ms
> against 69 ms. Bisected with temporary probes — without the light repaint the
> first frame was still 229 ms and the second 14 ms; without the impact VFX it was
> 296 ms — so it was the tile swap, and specifically
> `DamageCompositeCache`'s 2048x2048 page: `bake_all()` blits 318 atoms into it at
> load and marks it dirty, `store()` only marks, and **nothing flushed at load**,
> so the 16 MB `ImageTexture.update()` fell on the frame the first shot broke a
> wall. `room_builder._initialize_damage_variant_registry()` now flushes right
> after the bake — 2 ms there, ~215 ms off the impact frame, and no measurable
> growth in total load time.
>
> **The soot pass is the opposite and is genuinely per-shot:** ~230 ms then
> ~225 ms, CPU-bound on the map-wide snapshot (142 ms, and it must stay map-wide —
> D24). It is the largest remaining per-shot cost; the aim warm (~500 ms, inside
> the aiming window by the Director's own rule) is the largest number overall.

> **Scheduled and deferred on the same day, 2026-08-13.** This section was
> written that morning under the heading *"NEXT SESSION — firearm
> pre-production"*, from *"Vamos fazer a pré-produção da arma de fogo também, na
> próxima sessão."* The next session opened by postponing it:
>
> *"Vamos postergar a decisão da última sessão, fazendo a pré produção das armas
> de fogo depois, quando o personagem já existir e conseguir empunhar as armas.
> Pra não ficar testando com mecanismos visuais teóricos. Deixa essa etapa
> marcado na milestone de otimização."*
>
> **The reason is a verification reason, not a priority reason.** W-PRECOOK's
> whole job is to hide ~310 ms inside a window the player spends aiming. There is
> no aiming window today, and no agent that holds a weapon — the bench fires from
> a static prop with no shooter (S8). Optimising a window whose real duration,
> real trigger and real interruption points do not exist yet means tuning against
> a mock, and the project's own evidence rules already ban standing a synthetic
> fixture in for the real path.
>
> **New home — revised the same day.** First assigned to M7.0 (the optimization
> milestone, as instructed), then pulled forward by the Director: *"pode colocar
> o W-PRECOOK mais cedo, vamos fazer ele no final da milestone de combate."*
> It is now the **last item of `docs/production/milestones.md` → GAME-01 —
> Combat System Foundation**, after aim mode is built in that same milestone.
> **Trigger to pick it up:** aim mode (§5c) exists and is roughly settled, and
> the agent holds a weapon (ACTOR Part 4). Doing it before aim mode exists is
> the mock-tuning the deferral was about; doing it after the combat milestone
> closes would ship a stall into a finished feature.
> **Nothing below is retracted.** The measurement, the contrast with the blast,
> and both candidate routes stand exactly as written; only the schedule moved.
> **The problem got smaller while it waited** — see D32/D33 and §5c: a shot can
> only ever be aimed at 2–3 actors, never at any GU, so the pre-production set is
> bounded by the candidate list instead of by the map. That is the Director's own
> point: *"No caso das armas de fogo a pré-produção vai ser bem mais fácil,
> porque não vai dar pra atirar em qualquer GU."* Route 1 (reuse the prediction
> layer) is the one that argument favours; route 2 is not thereby eliminated.
> **Sharpened by D38:** the candidate list is not capped either, so the real
> bound is not "2–3 targets" — it is that D33 pre-resolves only the **current**
> target. Peak pre-production cost is **one plan**, whether there are two
> candidates or six. The candidate count sets how often the player can discard
> and recompute by cycling, which is a cancellation/responsiveness problem
> (`PredictionCache` already solves that shape for the grenade), not a budget
> one.

**The measurement that scheduled it.** A real 24-pellet shotgun on the PLAYGROUND
bench, instrumented by `[SHOT-PROF]` (`WeaponBenchController.fire_active()`):

    resolve 1.00 ms cpu · render 4.9 ms wall over 0 frame(s) · repaint 309.89 ms cpu ·  9 voxel(s)
    resolve 1.09 ms cpu · render 7.9 ms wall over 0 frame(s) · repaint 322.64 ms cpu · 18 voxel(s)

Damage resolution is **1 ms**. The async render pass PERF-01 built the
`_destruction_render_busy` latch to spread needs **zero extra frames** — a real
shot is 9-18 voxels. **The entire cost of firing is
`_repaint_voxel_light_buckets()`: ~310 ms of real, synchronous CPU on the frame
the player clicks**, for nine voxels.

The contrast is the whole argument. On the same machine a grenade destroying
**453** voxels commits in 0.5 ms and paints in five ~1 ms frames, because its
light field is resolved inside `build_plan()` during the THROW (P-COOK/P-WARM,
`PREDICTION_MASTER_PLAN`). The firearm has no pre-production at all.

**That repaint is load-bearing, not waste** — D24 derives the bullet's soot from
it — so this is not a delete-it fix.

**Two routes, and the choice is the session's first question:**

1. **Reuse the prediction layer.** A shot's target is picked through a contextual
   menu (D25), so there IS a window between "player opens the menu" and "player
   confirms" — the same shape P-COOK exploits for the throw. The firearm would
   need its own `build_plan()` equivalent; `apply_point_impact()` shares neither
   blast mutator (PREDICTION_MASTER_PLAN §2.3), so this is new work, not a
   re-point.
   *(2026-08-13, later the same day: D32 replaces "contextual menu" with a
   dedicated aim mode, which makes this window longer and explicitly
   interruptible — the player cycles targets inside it. §5c is the flow this
   route would hang off.)*
2. **Make the repaint incremental.** Scope it to the shot's own voxels plus their
   soot reach instead of the map. Smaller change, but `VoxelLightField.build()`
   is shared with the blast and the repaint path, so "incremental" has to be
   proven not to diverge from the full rebuild — the exact drift SOOT_MASTER_PLAN
   §1.2 found between two soot producers.

**The bake-cache check that was queued here is OFF the agent's list — Director,
2026-08-13:** *"Por enquanto eu mesmo vou testar o cache do Baking System,
substituindo os arquivos de texturas nas pastas. Pode tirar isso da sua lista."*
The Director runs it himself as an informal swap-the-files smoke test.

A **separate, formal** verification — that a changed texture set invalidates the
bake cache, that `BAKE_CODE_VERSION` / `DAMAGE_BAKE_LOCAL_VERSION` do what they
promise, and that decals recomposite over new art — is scheduled as the **last
optimization stage**, `docs/production/milestones.md` → M7.0, per *"coloca um
lembrete para a gente tratar o cache do baking system + decals na última etapa da
otimização."* That pass has to hold against the *shipping* art, which is why it
cannot be the same thing as the smoke test.

---

## 1. Why — the pains this serves

The engine has exactly one weapon and one destruction shape, and they are welded
together. `BlastCalculator.flood_gu_rings()` is a wall-aware BFS outward from an
epicentre; `BombDef.ring_multipliers` is its falloff; `GrenadeController`
hardcodes `BOMB_ID = "frag_grenade"`. That was correct for a grenade and it is
the *only* thing the codebase knows how to do.

Named pains:

- **A shotgun cannot be expressed at all.** There is no origin-plus-direction
  concept anywhere in the destruction path — the only input is a source GU.
  Adding one weapon this way means adding one bespoke code path per weapon, and
  the Director's own list already names three firearm families, five explosives
  and a stealth tier.
- **Nothing tells the destruction system how hard a given weapon hits.**
  `MaterialResistanceTable` knows concrete resists more than wood; nothing knows
  that a rifle round punches deeper than a pistol round through the same
  concrete. Calibre has no home.
- **The non-destructive half has been designed for months and implemented
  nowhere.** Smoke, EMP and flashbang are already referenced as real mechanics
  in `docs/systems/noise.md` (EMP sits in the noise-intensity table at 0.90),
  `perception.md`, `movement.md`'s AP-cost table, `stealth.md` and
  `occlusion.md` ("perfect for 'smoke grenade' stealth mechanics"). Four systems
  are holding a slot for weapons that no catalog defines.
- **The only prior weapon list is in a deprecated document.**
  `docs/history/design-concepts/infiltraitor_master_design.md` (⚠️ DEPRECATED,
  June 2026) contains the richest weapon/gadget brainstorm in the repo —
  §10.3's tier table (pistola silenciada, arma de choque, rifle silenciado,
  lançador de dardos, laser, plasma, sônica, each with Dano/Barulho/Alcance) and
  §10.5's gadgets (fumaça, flashbang, gás, EMP, incendiária, explosiva, drone).
  It is unreferenced by anything current. This plan supersedes it as the live
  catalog; that document stays where it is, as history.

---

## 2. Decision Register

| D | Decision | Status |
|---|---|---|
| **D1** | **Every weapon that touches the scenario declares a DELIVERY SHAPE plus a STEP FALLOFF TABLE — one model, four shapes, not one code path per weapon.** `BombDef.ring_multipliers` already *is* a per-step falloff table; the only thing that varies between a grenade, a shotgun and a rifle is what "one step outward" means. Generalising the field to `step_multipliers` makes one schema serve all three destructive families and lets `bombs/frag_grenade.json` migrate nearly unchanged. The four families: **`RADIAL`** (steps = wall-aware BFS rings from an epicentre GU — grenade, C4, incendiary; the only one that exists today, `BlastCalculator.flood_gu_rings()`); **`CONE`** (steps = distance bands from a muzzle GU along a facing, widening as they go — shotguns); **`LINE`** (steps = penetration depth along a ray from a muzzle GU — pistols, rifles); **`NONE`** (no voxel damage at all — every stealth and utility item). | 🟠 Proposed |
| **D2** | **The Director's named stats map onto D1's model — they are not new axes.** *"cones de destruição baseado nos calibres dos projéteis, distância, etc."* → **calibre / punch** = penetration depth in voxels, plus a per-weapon multiplier over `MaterialResistanceTable.destroy_factor` (so a heavier round beats concrete where a lighter one only cracks it); **accuracy** = the cone's half-angle, tighter meaning more accurate — which is exactly the Director's *"shotgun com mais dano ou mais precisão, que vai criar um cone mais ou menos largo"*; **damage** = how many voxels a step converts; **distance** = the step falloff itself, so range is not a separate cutoff but the point where the multiplier reaches zero. Nothing here needs a concept the destruction system does not already have. | 🟠 Proposed |
| **D3** | **A static weapon prop needs a 4-frame bake, not the collectible's 120.** A prop that never spins only ever shows four yaws — one per room perspective — which is exactly the shape `grenade_frame_bake_spike.gd` already produces. Measured on disk: the shotgun's 120-frame collectible bake is **4.7 MB / 480 PNGs**, the grenade's 4-direction static bake is **84 KB / 8 PNGs** — a **56× difference per weapon**. Since *"vamos precisar adicionar mais modelos de arma"*, this is the decision that keeps the arsenal cheap to grow. Not exercised yet: the shotgun already had 120 frames, so the bench freeze-frames those for free (D4). | ✅ Ratified (measured 2026-07-29) |
| **D4** | **A pointed weapon is the existing flipbook frozen on one frame — no new class, no new bake.** `actor_frame_bake_spike.gd` renders a full 360° turn, so every facing is already on disk; `FloatingCollectible`'s static mode picks the frame whose muzzle runs along the requested compass edge and stops the spin and the bob. This is also the project's **first per-prop facing of any kind** — `PropDef` has no orientation field, `room_builder.gd` passes none, and nothing in the prop pipeline has ever needed one. Facings use the edge vocabulary of `docs/DIRECTION_GLOSSARY.md` §3 (NE/SE/SW/NW), never an invented one. | ✅ Shipped (`e98ad25`) |
| **D5** | **Facing constants are MEASURED from the baked frames, never reasoned out.** A GLB's own forward axis is arbitrary art data — there is no formula. Method used, and to be reused for every future weapon model: PCA of each frame's alpha silhouette gives its on-screen principal axis; the thinner end (barrel vs. stock) makes that axis *directed*; match against the screen angle each grid edge projects to. **This caught a real bug the same day:** `PERSPECTIVE_YAW_DEG` was first copied verbatim from `GrenadeProp.YAW_BY_DIRECTION` and is wrong for E/W — the muzzle came out 170.6° off in view E and 178.2° off in view W, aiming away from the wall, while N and S were already right. Flipping E/W took the worst error across 4 views × 4 bench columns from **178.2° to 9.4°**. `GrenadeProp` is deliberately left alone: a grenade does not point anywhere, so a 180° error is invisible on it and its table was never under a test that could catch it. **A weapon aiming at a specific block is the first object in this project whose facing is falsifiable.** | ✅ Ratified (measured 2026-07-29) |
| **D6** | **The test bench is a MATRIX: weapon type on one axis, wall material on the other.** *"4 armas repetidas (uma cópia de cada arma por parede, como as granadas), posicionadas em fila indiana, na distância mais adequada para utilização"* — so a row is one weapon at the range it is actually meant to be used at, and a column is one material. Every weapon can therefore be tried against every material at its proper range. Director's explicit sequencing: **proper ranges first**, then *"posteriormente podemos testar a destruição usando distâncias invertidas e menos apropriadas"* — the inverted-distance pass is a second experiment, not a variation to fold in now. | ✅ Ratified |
| **D7** | **Weapons are authored as data files, exactly like bombs are.** `BombRegistry.load_from_disk()` scans `res://bombs` then `user://bombs` and registers every `*.json` it finds, user tier winning on id collision — so new definitions already need **zero code changes** to appear. A `WeaponRegistry` should be a line-for-line copy of it against a `weapons/` folder (which is itself how `BombRegistry` was written against `PropRegistry`), rather than a third pattern. Open: whether explosives migrate into `WeaponDef` or `BombDef` stays as the RADIAL specialisation — see §7. | 🟠 Proposed |
| **D8** | **Non-destructive weapons dispatch into the systems that already own their effects — this plan never grows a second implementation of them.** Flashbang blinds → perception; EMP disables electronics → AI/alarms, and it is *already* in `noise.md`'s intensity table at 0.90; smoke blocks line of sight → occlusion, which already names it as a planned scenario; darts and distractions → noise and the guard FSM. The catalog owns the **entry and its parameters**; the effect belongs to whoever already owns that domain. This is the same boundary `DESTRUCTION_MASTER_PLAN` §3 draws around `Voxel.visible`, applied one level up. | 🟠 Proposed |
| **D10** | **Baked frames are SHARED per bake folder, and a prop loads only the frames it can display.** *(FRAME-MEM-01, 2026-07-29 — found while sizing this arsenal, not from a bug report.)* One 120-frame set costs **48.2 MB of real VRAM**, measured on GPU. Loading it per instance meant the four bench shotguns held four identical copies — 241 MB for five props, and a projected **1447 MB** for the 6-weapons × 4-columns + pickups layout. `CollectibleFrameCache` (in the `Registries` autoload, not a `static var` — see FIX-SHUTDOWN-CRASH-01b) holds one set per `frames_dir`, and `FloatingCollectible` asks only for the indices it can ever show: all 120 for a spinning pickup, exactly **4** for a static prop (one per N/E/S/W). Measured result on the same layout: **241 → 49.8 MB**. **The arsenal's real cost ceiling is therefore the PICKUPS, not the bench** — a bench weapon is ~1.6 MB, a spinning one is ~48–58 MB, and that ratio is what should drive how many pickups a real room ever shows at once. | ✅ Shipped (measured, 2026-07-29) |
| **D11** | **A weapon's declared `delivery` is the truth, even when the engine cannot honour it yet.** The five rifled weapons are `LINE` in their JSON because that is what they are — a ray with penetration depth, a different mechanic from a narrow `CONE`. `WeaponBenchController` dispatches on delivery and **loud-fails** on `LINE` rather than firing a cone out of a sniper rifle because a cone is what exists. Silent substitution of an implemented mechanic for a specified one is exactly what this project's evidence rules ban, and a catalog that lies about its own entries is worse than one with a visible gap. | 🟠 Proposed |
| **D12** | **A shot resolves by DICE, in two rolls: does it hit, then how much damage.** *(Director brainstorm, 2026-07-29.)* Not a ballistics simulation and not a to-hit derived from geometry. **Being clearly visible on screen does not make a target easier to hit** — that depends on agent skills, cover, shadow, weapon level, powerups and so on. The sprite's legibility is a rendering concern; hittability is a stats concern, and the two are deliberately decoupled. Damage is a second roll against armour, resistance, distance. | ✅ Ratified |
| **D13** | **A projectile resolves to a POINT of impact. The cone is AIM-ERROR SPREAD, never a volume of destruction.** *(Director brainstorm, 2026-07-29.)* **This reframes D1's `CONE` and D2's "accuracy = half-angle" for every firearm**, and it is the correction to what shipped: `flood_gu_cone()` destroys *everything* in the wedge, which is why the shotgun read as both too wide and floor-to-ceiling. Under this model the cone only bounds where an impact point may land; each projectile then damages the geometry at its own point. A shotgun is 8 scattered points, not one wedge. `RADIAL` (explosives) is unaffected — a blast really is a volume. | ✅ Ratified — supersedes D1/D2 for firearms |
| **D14** | **Projectile count per shot is the weapon's signature.** Sniper 1, shotgun ~8, pistol 1. Each projectile rolls **independently** — its own hit roll, its own damage roll, its own impact point, its own chance to break a voxel. This is what makes a shotgun a shotgun without a second code path: same pipeline, run N times. | ✅ Ratified |
| **D15** | **A miss keeps flying.** The projectile continues along the shot's own trajectory to the next wall; if nothing is in that direction, it is void and nothing happens. Trajectory is derived from **origin point and target point** in 360°, then projected into the isometric view — not snapped to the 4/8 compass directions the rest of the project uses for movement and facing. | ✅ Ratified |
| **D16** | **Wall impact is a destruction ladder, not a fixed footprint** (concrete; other materials D19). A sniper hit **always breaks at least 1 voxel**, with a chance of up to **5 more** around the contact point, that chance scaling with weapon level, distance and powerups. If more than 3 surrounding voxels go, **one further roll** can break a voxel INWARD — taking the outer slice and the inner one, which may punch through and let light pass. Shotgun and pistol resolve per projectile: each pellet gets its own chance to break a voxel. | ✅ Ratified |
| **D17** | **Firearm soot is FACE-LOCAL and has no rings.** Same visual language as the grenade's, but it appears only on the newly revealed faces of the voxels neighbouring the destroyed one — the inside of the hole darkens, and nothing spreads outward. A bullet marks its impact; it does not blacken the wall. | ✅ Ratified |
| **D18** | **Shots are chest-height with an error margin, and a wall hit is ALWAYS a miss.** You cannot aim at the floor: a shot is always between the agent and an enemy (or an interactive object). The error margin runs up/down and side to side, covering one slice or more depending on the distance between target and wall. A catastrophic roll (1,1,1…) can miss badly enough to break a floor voxel near the target — the exception that proves the rule, not an aiming option. | ✅ Ratified |
| **D19** | **Material response differs in KIND, not just in amount.** **Wood**: the round punches through more easily, destroying little around it. **Metal**: almost nothing is destroyed, but the hit voxels are strongly marked — and should visibly **dent**, sliding back about half a voxel width so the surface reads as deformed rather than broken. (See §7 — as literally described, denting collides with inviolable Rule 8.) | ✅ Ratified (mechanism open) |
| **D20** | **Damage stacks.** A shot into already-damaged geometry applies the same effects on top, destroying more as the case warrants. There is no "already hit" state that absorbs a second round. | ✅ Ratified |
| **D21** | **Two layers with opposite needs: the HIT ROLL is gameplay and must be forceable; everything downstream of a miss is DECORATION and only has to obey the rules.** *(Director, 2026-07-29, closing S1: "a questão determinística não é tão importante nesse caso, porque estamos falando basicamente de decoração [...] a questão que nós temos que determinar obrigatoriamente é a chance de acertar ou errar o alvo".)* Whether a shot hits is the one thing gameplay testing must pin — a dev override forces 0% or 100% so a scenario replays. Where a miss landed, and whether it broke 3 voxels or 4, are appearance: any outcome inside D16's ladder is correct. **Also ratified: the projectile does not exist in the scene** — no travel, no per-frame simulation, only its consequences are drawn (animations are later). X-COM is the named reference: statistics plus a little luck. | ✅ Ratified |
| **D22** | **Rolls use the project's existing FNV-1a hash, not an RNG — decided by the Director's delegation ("fica ao seu critério"), on cost grounds.** `FacadeSampler._fnv1a_hash()` is already pinned by invariant **B4** and already does exactly this job for destruction: `_select_deterministic()` separates its DESTROY and CRACK picks by nothing more than a **salt** in the key. Reusing it means no RNG state, no seed plumbing through any signature, and — the load-bearing reason — **every destruction selftest can keep asserting exact voxel sets**, the way all of them do today. Pure RNG would force those tests down to asserting ranges, trading the project's whole verification discipline for decoration. It also works where a seed could not: the bench has **no turn and no shooter**, so a `(turn, shooter, projectile)` seed cannot even be formed there, while a hash accepts whatever stable identity the context has. Keys: gameplay `(turn, shooter id, shot index, projectile index)`; bench `(weapon cell, shot counter, projectile index)`; one salt per purpose (hit / how many voxels / which voxels). | ✅ Ratified (delegated decision) |
| **D23** | ~~**Hash-based hit rolls are save-scum resistant, and that is a design choice to make on purpose.**~~ **RETIRED 2026-07-29, same day, by the Director: there is no save to scum.** *"o game não vai ter save, apenas o progresso geral do personagem vai sendo salvo automaticamente"* — the game is played in short infiltration waves with a beginning, middle and end inside a set of segments; **checkpoints** exist so a failure does not always return you to the start of a segment. What survives is only overall character progression, saved automatically. **The property does not disappear, it changes owner:** replaying from a checkpoint and taking *exactly* the same actions reproduces the same rolls, because turn and shot index are in the key — while acting differently changes the keys and changes the dice. That is the behaviour worth having (no retry-until-lucky, but no dead end either), and it is now a consequence of D22 rather than a decision of its own. The old caveat survives in reduced form: the key must be derivable from **checkpoint-restored** state, not from a session-local counter. | ↩️ Retired (premise false) |
| **D24** | **World state is segment-scoped and commits at exactly two points; only character progression persists.** *(Director, 2026-07-29 — recorded because it decides what has to be serialisable and nothing else in the docs said it. Full model now in [`docs/ARCHITECTURE.md`](../../docs/ARCHITECTURE.md) §1 "Run state model"; the destruction half is answered in [`DESTRUCTION_MASTER_PLAN.md`](../DONE/DESTRUCTION_MASTER_PLAN.md) §7 q0.)* **A segment IS a map**, one loaded at a time, linked by matching exits — and some puzzles require acting in one segment to collect a result in another, so changes must outlive unloading. Three tiers: **live** (lost on death — *"o agente vai voltar no tempo"*), **session** (written ONLY on stepping a checkpoint or leaving the segment; lost on quit, which reloads the whole segment set), **persistent** (character skills/stats/clothing, automatic). Destruction rewinds with the segment, holes included. | ✅ Ratified |
| **D9** | **Rarity, stats and progression are deliberately absent from v1.** Director: *"posteriormente iremos trabalhar mais detalhadamente em raridades, e stats como dano, firerate, accuracy, etc."* Writing a stat table now would mean inventing balance numbers before a single shot has been fired against a real wall — the same trap `MaterialResistanceTable`'s own header already flags about its placeholder values (*"first-pass placeholders — a balancing lever, not researched constants"*). | ✅ Ratified |
| **D25** | **A shot always targets a specific actor via the contextual menu — there is no free aim, and the environment does the aiming, not the player.** *(Director, 2026-07-30, closing S7.)* Origin is whichever actor is shooting — agent, enemy, turret, etc.; target is whichever actor was selected through the tap/right-click menu that already frames every other action (the XCOM reference in `docs/vision/game_vision.md`). **On hit**, the projectile stops at the target and the damage roll applies. **On miss**, it keeps travelling the same origin→target line (D15) until it meets a wall — D16's destruction ladder applies there — or leaves the level with nothing in the way, and vanishes. Because the player only ever picks a target, never a direction, a miss can land anywhere in D18's error margin (wide, high, low) without the player having "aimed wrong": *"o player É OBRIGADO a atirar na direção certa [...] mas, se ele errar, pode errar POR MUITO [...] o environment é que faz a mira, e não o jogador."* Cover and skills move the hit-chance dice, not a reticle. This is what makes D21's split hold together end to end: the hit roll stays the one forceable, deterministic-for-testing lever; everything downstream (where a miss lands, how many voxels break) stays hash-driven decoration — *"mesmo que a destruição seja realmente aleatória, o gameplay continua sendo totalmente determinístico."* | ✅ Ratified — closes S7 |
| **D26** | **There is no hard range cap — destruction comes FROM misses, and the cone's own widening is what makes a far shotgun shot self-limiting.** *(Director, 2026-07-30, retracting the 5-step ceiling `weapons/shotgun.json`'s `step_multipliers.size()` imposed on the bench.)* *"não pode ter esse limite de 5 GUs, principalmente porque a destruição é oriunda dos erros [...] quando a shotgun estiver longe ela vai ampliar mais o cone, e a chance de dispersão aumenta bastante, o que naturalmente vai invalidar o uso da arma."* A range limit would make sense if the roll were about hitting — it is not (D12); the wall is what a MISS travels on to reach (D15/D25), and a miss can originate from a shot aimed at something close to the shooter that simply goes wide. What discourages a long shotgun shot is not a hard cutoff but the cone widening with distance (already-existing geometry, `cone_half_angle_deg`), which spreads pellets thinner and less useful the farther they travel — an emergent limit, not an authored one. Supersedes the "y=6 is the CONE's hard ceiling" finding from earlier the same day (WEAPON_MASTER_PLAN §5.1/bench comment) — that finding was correct about the CODE AS SHIPPED, not about the intended design. **Shipped same day**: `WeaponBenchController.PELLET_FLOOD_MAX_STEPS` (40) replaces `step_multipliers.size()-1` everywhere a max range was read from the falloff table. | ✅ Ratified & shipped — supersedes the bench-row range ceiling |
| **D27** | **A shotgun shot is N independent pellet rolls (D14's projectile_count), each landing on exactly ONE voxel — never a flood-filled area.** *(Director, 2026-07-30.)* Per pellet: roll hit/miss against the target. **On hit**: damage roll applies to the target; with enough force it can continue through to a wall behind and leave a blood mark instead of a bullet mark (*"a desenvolver"* — not this pass, no target dummy exists yet, S8). **On miss**: the pellet keeps travelling in roughly its original direction, inside a horizontal spread that widens with distance travelled (*"um holofote horizontal, que aumenta com a distância. Quanto mais distante, mais longe o tiro pode acabar indo"*), until it reaches the nearest wall in that direction — that wall voxel is the pellet's own, individual impact point. This replaces D13's cone-as-footprint (which this session's shipped `flood_gu_cone()` still treats as an area to flood-damage-and-graduate-by-ring) with a literal reading of D13: **the cone bounds where impact points CAN land; it was never itself the thing that takes damage.** **Shipped same day** as `BlastCalculator.select_cone_pellet_impacts()` — see the implementation note below the table; only the MISS half is built (no target dummy exists, S8), matching this wave's own scope. | ✅ Ratified & shipped (miss path only) — supersedes the shipped `flood_gu_cone()` + `apply_container_damage()` area-scatter for CONE |
| **D28** | **A bullet mark exists ONLY at a projectile's own impact voxel — never on neighbours, never scattered across a ring.** *(Director, 2026-07-30.)* *"Os buracos de bala não podem aparecer em qualquer lugar, somente no ponto de impacto de cada projetil."* Neighbouring voxels may still take **soot** (D17, already face-local and derived) but never their own DENTED/CRACKED texture — soot and bullet-mark are different data, D17 already got this right, D22's `apply_container_damage()` did not (it distributes DENTED/CRACKED across a whole ring group). **If the impact voxel is fully DESTROYED, the voxel immediately behind it (the wall's paired slice, `Edge.slice_a_id`/`slice_b_id` — confirmed 2026-07-30 that both slices index `voxels[]` in matching order, same level, same array index, so the "behind" voxel is a direct lookup) becomes a new roll target** — destroyed / dented / cracked / untouched, same three-tier table (D22), same cascade rule recursively. **If a shot fully penetrates (every layer destroyed), there is no mark anywhere on that path** — nothing stopped there to leave one, per *"se o tiro atravessar a parede não tem marca de bala porque ela continuou o caminho."* **Shipped same day** as `BlastCalculator.apply_point_impact()`. | ✅ Ratified & shipped — supersedes D22's ring-group DENTED/CRACKED distribution for CONE/LINE (RADIAL/grenade keeps the ring model; a blast genuinely is an area effect) |
| **D29** | **Sniper and pistol fire one straight-line projectile each (not a pellet spread), but still miss into a dispersion zone "similar" to the shotgun's, with modifiers — unspecified.** *(Director, 2026-07-30: "vão ter uma trajetória reta, porque os tiros são individuais, mas eles podem errar em uma zona similar à da shotgun, com modificadores. Vamos trabalhar isso melhor depois.")* Explicitly deferred — not this pass. Recorded so `LINE`'s eventual build doesn't silently default to zero spread on a miss. | ⏸ Deferred (explicit) |
| **D30** | **W-PRECOOK is deferred until the agent exists as a model and holds a weapon — the optimization milestone owns it from here.** *(Director, 2026-08-13: "Vamos postergar a decisão da última sessão, fazendo a pré produção das armas de fogo depois, quando o personagem já existir e conseguir empunhar as armas. Pra não ficar testando com mecanismos visuais teóricos. Deixa essa etapa marcado na milestone de otimização.")* The window W-PRECOOK exists to fill is the aiming window; there is no aim mode, no shooter and no agent-held weapon yet, so its duration, its trigger and its interruption points would all have to be mocked. Full reasoning and the unchanged measurement: §0. **Amended the same day:** first assigned to M7.0, then pulled forward by the Director to the **last item of GAME-01, the combat milestone** — *"pode colocar o W-PRECOOK mais cedo, vamos fazer ele no final da milestone de combate."* The optimization milestone was the wrong home for the reason it was chosen: "optimization" named the *kind* of work, but the work's real dependency is aim mode, which lands in GAME-01. Doing it at the end of GAME-01 satisfies both — aim mode exists to hide the cost inside, and no finished combat feature ships with the stall in it. | ✅ Ratified — supersedes §0's "NEXT SESSION" scheduling; destination amended 2026-08-13 |
| **D31** | **The agent carries three firearms in fixed slots, selected by number, and enters a dedicated AIM MODE with `S`.** *(Director, 2026-08-13: "Vamos atribuir ao agente a possibilidade de atirar, selecionando rifle (1), pistola (2) ou shotgun (3), e usando 'S' para entrar no modo mira.")* Slot 1 rifle, slot 2 pistol, slot 3 shotgun. Verified free on 2026-08-13: the project's `[input]` map binds `Z X V L H P` + arrows + `G` (`ui_grenade_mode`) + `Esc`, and nothing on `1`, `2`, `3` or `S` — so these are new actions (`ui_weapon_slot_1..3`, `ui_shoot_mode`), added through the InputMap the way `ui_grenade_mode` was, never as raw keycodes (INTERFACE_MASTER_PLAN Part 1). **The game is mobile-first portrait: the keys are the desktop mirror of on-screen controls, not the primary interface.** Whether the three slots are a loadout constraint or a test-bench convenience is a COMBAT-wave question — `DESIGN_MASTER_PLAN` §10.2 gives the agent exactly ONE weapon per mission. | ✅ Ratified (input surface) · ⚠️ collides with the one-weapon loadout, see §7c Q1 |
| **D32** | **Aim mode presents a SMALL, CYCLABLE SET of candidate targets with a hit percentage each — the Fallout 3 / XCOM model — and this supersedes D25's contextual menu as the target-picking UI.** *(Director, 2026-08-13: "O jogador vai ter 2 ou 3 alvos simultâneos, podendo circular entre eles, verificar a porcentagem de acerto e decidir em qual vai atirar (modelo Fallout 3, xcom, etc).")* **D25's substance is untouched** — a shot still always targets an actor, never a free direction, and the environment still does the aiming. What changes is the surface: a modal aim mode with target cycling and a visible hit chance, instead of a right-click menu entry. The visible percentage is the first time D12's hit roll becomes player-facing information rather than an internal number. | ✅ Ratified — supersedes D25's *mechanism*, not its principle |
| **D33** | **Entering aim mode pre-resolves the CURRENT target immediately; changing target discards that work and pre-resolves the new one.** *(Director, 2026-08-13: "No momento em que o jogador selecionar a função tiro pela interface ou shortcut, a gente já vai imediatamente marcar o inimigo mais próximo dele como alvo, resolver qual é a parede que está no fundo (se houver) e calcular o dano em caso de erro. Se o jogador mudar de alvo, limpamos o calculo e calculamos o dano novo.")* The initial target is the **nearest enemy**. Pre-resolution answers two questions: which wall the origin→target line reaches beyond the target (D15/D25 — "se houver", so VOID is a legitimate answer), and what the miss would do to it. **This is what makes firearm pre-production tractable where the grenade's was hard**: a grenade can be aimed at any GU, a shot at 2–3 actors, so the plan set is bounded by the candidate list. | ✅ Ratified |
| **D34** | **Firing is a SECOND input on an already-selected target — Enter, or a second tap/click — and the dice roll only then.** *(Director, 2026-08-13: "Quando ele der enter ou segundo tap/clique no alvo, rolamos os dados pra ver se erra ou acerta o alvo, e por fim aplicamos o dano em caso de erro.")* Order is fixed: confirm → hit roll (D12) → **on hit**, damage roll against the actor; **on miss**, commit the backdrop damage D33 already computed. Selecting a target and firing at it are two distinct inputs, which is exactly what gives D33 its window. | ✅ Ratified |
| **D35** | **The shotgun's pre-resolution is PER PELLET — N independent outcomes, not one.** *(Director, 2026-08-13: "a shotgun vai ter projéteis independentes que vão ser calculados individualmente, cada um aplicando seu próprio dano".)* This is D14 + D27 restated against the new pre-production step, and it is not new physics; what is new is that the pre-computed plan for a shotgun target must hold **N independent sub-results**, because after the rolls an arbitrary subset of pellets has hit and the complement has missed. | ✅ Ratified (restates D14/D27 for pre-production) |
| **D36** | **Engineering consequence of D35: pre-resolve the ALL-MISS case as N separable sub-deltas, then commit only the subset that actually missed.** The all-miss plan is the upper bound of the work, so computing it costs no more than the worst case and never less than what is needed; committing a subset requires the plan to be decomposable per pellet rather than one fused `WorldDelta`. `PREDICTION_MASTER_PLAN`'s `build_plan()`/`delta.commit()` split already has the right shape, but firearms use `apply_point_impact()` and share **neither** blast mutator (§2.3 there), so this is new construction on a proven pattern. **Ratified 2026-08-13** by the Director on being shown the mechanism: *"Sim, shotgun calcula tudo e depois resolve, tudo certo."* — compute the whole all-miss plan, then let the rolls decide which parts of it become real. | ✅ Ratified (proposed by the agent, ratified same day) |
| **D37** | **The agent is NOT restricted to one weapon — the arsenal he carries is open, and any restriction is a future gameplay decision, not a current constraint.** *(Director, 2026-08-13, closing §7c Q1: "não, vamos ter mais armas disponíveis, desde granadas até dardos tranquilizantes. Podemos ter mais decisões relacionadas ao modelo de gameplay restringindo o acesso a tudo de uma vez, mas por enquanto deixa liberado.")* **This supersedes `DESIGN_MASTER_PLAN` §10.2's "pick one weapon before a mission"** as a live constraint — that table's *tiers* stand as the weapon catalog, its one-per-mission loadout rule does not. The carried set spans the whole arsenal: firearms, explosives, and the non-destructive tier (`NONE` — tranquilizer darts, smoke, EMP; D8 already routes their effects). Restricting access to everything at once stays on the table as a design lever — **it is just not decided, and nothing should be built assuming it.** Consequence for D31: the three number keys are a *selection surface over an open set*, not three fixed slots, and the input design has to survive the set growing past three. | ✅ Ratified — closes Q1; supersedes `DESIGN_MASTER_PLAN` §10.2's one-weapon loadout rule |
| **D38** | **The target list is NOT capped — every valid target must be cyclable, however many there are. "2 or 3" describes the common case, not a limit.** *(Director, 2026-08-13, closing §7c Q2: "não é teto, é um cenário mais comum. Se houverem 6 inimigos, o sistema tem que circular cada um. Mas é uma situação rara, até porque não vai ter uma quantidade muito grande de inimigos por segmento, a não ser em mapas especiais.")* **This does not enlarge the pre-production problem**, because D33 pre-resolves only the *current* target: peak cost is one plan whether there are two candidates or six. What the candidate count actually governs is how often a cycling player discards and restarts a pre-resolution — a cancellation and responsiveness question, which is exactly the shape `PredictionCache` already handles for the grenade. **What it does forbid** is any UI that assumes a fixed small number of targets (three fixed slots, a fixed-width selector); cycling has to be a real list traversal. | ✅ Ratified — closes Q2 |
| **D39** | **BREACHING a material is a separate property from MARKING it — `ShotPunchTable.DESTROY_MIN` per material, alongside `RESISTANCE`.** *(Director, 2026-08-20: "O importante é diferenciar as armas em cada material, de maneira que não fiquem sempre iguais.")* `punch` already divides by RESISTANCE, so one global `PUNCH_DESTROY_MIN` was supposed to serve every material. **Measured, it cannot:** LUCK spans 1.41x (0.85..1.20) while RESISTANCE spans 2.75x (0.8..2.2), so each material's punch band is narrow and the four barely overlap — any single threshold sits entirely above a band or entirely below it, giving 0% or 100% and never "a few". Real bands for one shotgun pellet: metal [0.28,0.39] · stone [0.38,0.54] · concrete [0.47,0.67] · wood [0.77,1.08]; the threshold that gives concrete its three holes (0.63) puts EVERY wood pellet through. So RESISTANCE keeps meaning *what a mark costs* and DESTROY_MIN means *what a hole costs* — two questions the same wall is entitled to answer differently, which is also what `DESIGN_MASTER_PLAN`'s three-layer resistance model already implies. Shipped values: metal 0.55 · stone 0.80 · concrete 0.63 · wood 1.03 · glass 0.30 · earth 0.75, fallback 0.80. | ✅ Ratified & shipped 2026-08-20 |
| **D40** | *(this plan's D40 — not the CHARACTER plan's grip D40, which the sections above cite.)* **How WIDE a hole is, is a WEAPON axis, not a function of punch — `WeaponDef.blowout` scales the neighbour ramp.** Forced by two overlapping bands: a pistol in wood (punch 0.89-1.26) must take ONE voxel and a rifle in concrete (0.98-1.39) must take FIVE, so no function of punch alone separates them. 1.0 fragments the wall around the hole (a rifle), 0.0 punches a clean single-voxel one (a pistol — and each individual shotgun pellet, whose character is 24 separate marks rather than one crater). Default 1.0, so every definition written before the field keeps its behaviour. This does not touch D30.1/D30.2, which still own *when* neighbours and the cascade apply; it owns *how much of that a given weapon claims*. | ✅ Ratified & shipped 2026-08-20 |
| **D41** | **Weapon selection is keys 1/2/3, with 4 aliased onto the grenade's existing action.** *(Director, 2026-08-20: "1 - Fuzil, 2 - Pistola, 3 - Shotgun, 4 - Granada (o mesmo que G).")* 4 is a second event on `ui_grenade_mode` rather than a branch of its own, which is the only shape where *"o mesmo que G"* survives a rebind. `AgentShotController.set_weapon()` re-keys an open aim, because the W-PRECOOK warm is keyed on the weapon and switching with a target selected would otherwise leave a warm predicting the wrong shot. **This is a dev/testing surface, not D31**: D31's slots and D37's open arsenal still own the shipped design, and three fixed keys must not be mistaken for the three fixed slots D37 explicitly forbade. | ✅ Ratified & shipped 2026-08-20 |
| **D42** | **The HELD weapon follows the selection through a bake-directory suffix (`AgentSprite.weapon`), and only the shotgun is baked.** *(Director, 2026-08-20: "Vamos trocar a arma empunhada, conforme o número for selecionado.")* The suffix rule is the one `p3_posture_export.py` already applies to grips — the default earns no suffix, everything else earns one — so the runtime path is `agent_frames<family><weapon><grip>/`. Every posed GLB in the repo is `agent_posed_shotgun_*`: the rifle and pistol frames do not exist, `set_weapon_bake()` warns once per weapon and keeps the shotgun pose, and the ballistics switch regardless. **The order to fill it in is [`PROMPTS/DONE/BAKE_ORDER_WEAPON_GRIPS.md`](../DONE/BAKE_ORDER_WEAPON_GRIPS.md)** — the pistol is a run (its grip solve exists in `p2_grip_spike.ORDER`), the rifle is authoring (it has no row). | 🟡 Code shipped 2026-08-20, art pending a bake |
| **D43** | **THE SHOT IN STAGES, each one a pause for the player.** *(Director, 2026-11-23: "Durante o jogo vamos pausar em cada etapa. 1 - Sacar + hip: pode escolher atirar imediatamente, perdendo accuracy, ou então subir a arma pra mira gastando mais um AP. 2 - Escolhe em quem atirar: tanto no hip quanto na mira, o personagem gira horizontalmente nessa etapa, enquanto avalia as chances de acerto. 3 - O tiro acontece, em cima ou embaixo. 4 - Não guarda a arma enquanto não andar ou selecionar outro item.")* **1.** Choosing the weapon draws it; a long gun standing stops at the HIP and offers the hip shot (less accurate) or the raise to the aim (+1 AP); a pistol and a long gun kneeling go straight to the aim (a sniper rifle did too until the Director's amendment of 2026-11-25, *"Vamos usar o hip também pros snipers, mas vão errar mais ainda"*: it stops at the hip as well, its hip shot missing even more; built 2026-12-01, the miss is GAMEPLAY-01's number). **The lightning gun (the sci-fi set's, model 18) fires from the HIP only** (Director, 2026-12-01: *"como é uma arma de raios, a gente vai fazer só o tiro do HIP por padrão, e as chances de acertar não dependem da mira"*; its energy barrel sits in front of the face at the aim): no aimed stage, no hip / aim choice, and its hit chance does not depend on the stance (GAMEPLAY-01's formula). **2.** D32-D34's aim mode: the nearest enemy first (D33), any other one chosen; the figure turns in place to the target, at any angle (the throw's turn, not `ACTOR` D44's four facings; **on its feet since 2026-12-24**: a step of each foot to the nearest of the four, the trunk the rest, `DESIGN` §8.10); the trigger is a second input on the same target (D34). **3.** The shot, from the hip or from the shoulder. **4.** The weapon stays where it fired until the agent walks or another item is chosen (the grenade included); a cancel leaves it out. **His answers the same day:** after an aimed shot the gun stays at the shoulder; the pistol follows stages 2-4 (it has no hip); no hit percentage is shown until GAMEPLAY-01 gives the formula (the marked target only); stage 1's choice is a menu over the agent until the HUD has its buttons (`INTERFACE_MASTER_PLAN` Part 5). The +1 AP and the hip's lost accuracy are GAMEPLAY-01's numbers (no shot spends AP yet). *Claude's reading, not ruled:* a click on an enemy with the weapon away runs stage 1 with that enemy kept for stage 2; with the weapon out it goes straight to stage 2 at the stance it is held in; the same weapon chosen again while out reopens stage 1 (held at the hip) or 2. **Amended 2026-12-24 (Director):** a weapon may be chosen while he picks the target too, and comes out then; the enemy marked by then stays marked. The gameplay statement is `DESIGN_MASTER_PLAN` §8.7; the figure's part `MOVEMENT_MASTER_PLAN` §11.6 step 3. | ✅ Ratified & built 2026-11-23 (`AgentShotController.Flow`; take `shot_stages`) |
| **D44** | **THE BURST: an automatic's trigger fires several rounds, each a round of its own.** *(Director, 2026-12-03: "3 tiros, 0,08 s"; "Um buraco por tiro"; the submachine guns AND the assault rifles; then "deixa preparado pra gente aumentar ou diminuir a quantidade de tiros, a cadência, o grau de força do coice", today's kick being the MAXIMUM, softened later by better weapons or the agent's strength / dexterity.)* A row's `burst` (`count`, `interval_s`, `climb_deg`, `kick`) fires `count` rounds `interval_s` apart, from the hip or aimed. Each round leaves on its own frame (flash at the muzzle where the kick carried the gun, kick, case, tracer), rolls its own die and lands TRACER_FLIGHT_FRAMES later with its own hole on the line's wall, every round after the first `climb_deg` higher (rows by distance); its hole and chips go on the board as it lands. The kicks ADD (`ActorRecoil3D`), each at `kick` of the hold's profile. **Provisional:** 3 rounds, 0.08 s, 1.5°, kick 0.75 on the four SMG rows and the seven assault rifle rows; the numbers, AP and ammo are GAMEPLAY-01's (D9). A cone row's `burst` is refused at load. | ✅ Ratified & built 2026-12-03 (`WeaponDef.burst_*`, `AgentShotController._fire_round` / `_land_round`; take `burst_shots`) |
| **D45** | **A MELEE WEAPON CAN BE THROWN: the desperation blow.** *(Director, 2026-12-03: "vamos querer incluir mais uma opção, que seria atirar o bastão. como um throwing axe (aliás precisamos de throwing axes). É um recurso de desespero, onde um golpe de longe mais fraco poderia finalizar um inimigo difícil"; "Errando ou acertando, o bastão sai da mão dele, e volta pro idle comum (sem bastão)"; "Posteriormente ele pode pegar o bastão de volta, indo até a GU onde caiu, e agachando, caso sobreviva ao confronto, ou consiga se deslocar até lá".)* A club (M1 / M2) or a throwing axe is thrown at an enemy beyond the adjacent GU. Weaker than its strike, it resolves as `DESIGN_MASTER_PLAN` §8.6's attack (hit die, then damage against the layers), so it can finish a hard enemy whose layers are already down. Hit or miss, the weapon LEAVES the hand: it flies the grenade's wall-aware throw line and lies on a GU as the item itself, in the save like D21's darts but not decoration, out of his hands until he takes it back (walks to its GU and crouches). The gameplay statement is `DESIGN` §10.2, the figure's part `MOVEMENT_MASTER_PLAN` §11.3 (M1 / M2, I6). Open (`DESIGN` §18): its damage and range, where a miss lands. | ✅ Ratified 2026-12-03, unbuilt |

**D28 amended 2026-08-02 — WHERE the mark lands, ratified in
`DESTRUCTION_MASTER_PLAN.md` D32 and not duplicated here.** D28 pinned *which
voxel* takes a mark and left the face open; the mark was in fact painted on the
voxel's **top diamond**, so every firearm hit on a wall put its bullet hole on
the roof. D32 fixes it: a bullet marks exactly the **one lateral face it
struck**, resolved by `BlastCalculator.carved_side_for()` in screen space — the
same function the blast side already used — and a firearm hits **walls only**
this pass (Director: *"vamos simplificar por enquanto e fazer só tiros que
acertam paredes"*), so no bullet ever reaches a floor or a ceiling. Read D32
for the decal model, the half-voxel substrates and the placement table; this
plan owns *what a weapon emits*, never *how the voxel is drawn*.

### D26-D28 implementation note (2026-07-30) — two real bugs, caught and fixed same day

**`BlastCalculator.select_cone_pellet_impacts()`** replaces the flood-fill for
CONE: each pellet gets its own angle (uniform within `±half_angle_deg`, hashed
from `(salt, pellet index)` — a design choice, not specified, tunable later)
and walks it via `_walk_pellet_ray()`, a Bresenham-style lateral drift against
the facing axis, stopping at the first thing that blocks it. `resolve_pellet_voxel()`
turns a `{gu, face}` stop into a real `Slice` + voxel index (chest-height
placeholder: the target slice's own base-storey midpoint, pending a real
chest-height derivation once an actor has a modelled height — not guessed
further than that). `apply_point_impact()` is D28's roll-and-cascade, one
voxel then at most one sibling-slice voxel behind it.

**Bug 1 — the first version was still an area operation wearing a point-shaped
API.** It flooded the WHOLE cone (`flood_gu_cone()`, uncapped per D26) and
picked `projectile_count` cells from every wall-adjacent cell in that entire
reachable set. A pellet's "impact" could therefore be a wall reached by
flowing sideways around a narrow obstacle via some other open path — not the
wall actually in front of that pellet. Fixed by giving each pellet its own
single walked path (above), which by construction cannot detour: an obstacle
directly ahead stops it there, full stop.

**Bug 2 — found immediately after fixing Bug 1, on the real bench: every
pellet still landed on the room's own outer wall, uniformly "concrete",
regardless of which material column was fired at.** Root cause, confirmed by
reading `MapCompiler.compile()`: a solid GU block (`spec.blocks` — this bench's
own per-material walls) marks whole CELLS occupied (`blocked_map`, surfaced to
`room._blocked_cells`, the same dict `guard.set_los_data()` already keys LOS
off) and **never touches `blocked_edges` at all** — only the older `dividers`
authoring path does that (and only for its N/S neighbours, not E/W — a second,
narrower gap, not touched here). `WallEdgeData.is_edge_blocked()` alone is
blind to a `spec.blocks` obstacle, so the pellet walker sailed straight
through the bench's own block and kept going. Fixed by adding a `blocked_cells`
parameter, checked alongside `blocked_edges` at every step.

**✅ CLOSED 2026-08-01 — the flagged consequence**: `flood_gu_rings()`/`flood_gu_cone()`
only checked `blocked_edges`, so a grenade's blast (and the CONE wireframe
preview, `_cone_cells()`) could propagate straight through a `spec.blocks`
obstacle the same way the pellet walker did before Bug 2's fix. Both floods
now take the same trailing `blocked_cells: Dictionary = {}` parameter, checked
alongside `blocked_edges` at every BFS step — an occupied cell is never
entered, and the block's facing slices still take damage because
`find_affected_containers()` walks `edges_touching_gu()` of the flooded side.
All three real callers wired with `room._blocked_cells` (test zone preview +
detonation, bench `_cone_cells()`). Red-before-green in
`blast_calculator_selftest.gd`: `test_flood_rings_stops_at_solid_block` /
`test_flood_cone_stops_at_solid_block` failed with the literal leak
(`block_in=true behind_in=true`, `RESULT: 41 PASS, 2 FAIL`) before the check
landed, `43 PASS, 0 FAIL` after.

**Evidence**: `blast_calculator_selftest.gd` 35/35 PASS, including 2 new
regression tests reproducing both bugs directly (`test_pellet_does_not_detour_around_narrow_obstacle`
covers both the `blocked_edges` and `blocked_cells` forms). Real capture,
weapon bench index 1 (metal), post-fix: 6 of 8 pellets landed on the intended
metal block with small, isolated marks (not a scatter — matches D28), the
other 2 (wide-angle pellets) correctly cleared the block's lateral extent and
landed on the wall behind it — the realistic spread behaviour D26/D27
describe, not a bug.

**Same day, later in the session — `weapons/shotgun.json` `projectile_count`
raised 8 → 24.** *(Director: "me parece que a shotgun está tirando muito
pouco dano da parede, deveria ter mais buracos. Vamos tentar com 24
projéteis. Depois acertamos a questão do dano durante o gameplay.")* A data
value only (D14/D27's existing pipeline runs it N times unchanged, no code
touched) — **per-pellet damage/falloff balance is explicitly deferred to
gameplay tuning**, not decided here. Real capture confirms `pellets=24/24
landed` and a visibly denser cluster of impact marks against both the
concrete and wood test-zone walls (`Screenshots/history/auto_2026-07-30_23-34-19.png`,
`auto_2026-07-30_23-36-21.png`).

---

## 3. Boundaries — what this plan does NOT own

Stated up front because three of the four families in D1 end in systems that
already have owners, and the failure mode is a second, silently diverging
implementation.

- **Breaking voxels belongs to `DESTRUCTION_MASTER_PLAN`.** `BlastCalculator` is
  the sole writer of `Voxel.set_damage()` (that plan's §3). A weapon says
  *"CONE, from this GU, along NE, with these step multipliers"*; it never
  touches a `Voxel`, a `Slice`, a `Slab` or a `TileMapLayer`.
- **Displaying a weapon belongs to `ACTOR_MASTER_PLAN`.** Bake rig, frame
  counts, relighting, `CollectibleBakeConfig` — all of it stays there. D3/D4/D5
  above are catalog-facing *consequences* of that pipeline, recorded here
  because the arsenal's cost depends on them, and cross-referenced there.
- **Blinding, deafening, disabling and obscuring belong to perception, noise,
  AI and occlusion**, per D8.
- **Inventory, equipping and loadouts belong to nothing yet** and are not
  claimed here.
- **Bullet-mark *painting* (not breaking) is being narrowed by
  `EXPLOSION_REBUILD_MASTER_PLAN.md`'s D12 (2026-08-06, that plan's own local
  decision numbering — unrelated to this plan's own D12/D13 in §5b).** Once
  that plan's Task 1 lands, D33's live per-cell mark compositing is planned to
  become a pre-baked-atom swap, same mechanism as blast damage. Only the
  *paint* step changes — hit detection and damage-state transition stay
  exactly where D26–D33 put them, in this plan. Not yet done as of this note;
  see that plan's §9 and §11 for the sequencing.

---

## 4. Numbers — what we actually know

Measured, not estimated.

| Quantity | Value | Source |
|---|---|---|
| Destruction shapes implemented | **3 of 4** — `RADIAL`, `CONE`, `LINE` (2026-08-02, D30). `NONE` is by definition no-op | `flood_gu_rings()` / `flood_gu_cone()` / `select_line_impact()` |
| Weapon definitions on disk | **6** in `weapons/` + 1 in `bombs/` | shotgun (CONE) · pistol, revolver, smg, assault_rifle, sniper_rifle (all LINE) |
| **Baked-frame VRAM, per object** | **48.2 MB** for a 120-frame set (measured, real GPU) | FRAME-MEM-01 — the number that reshaped the bench, see below |
| Test-zone frame VRAM, per-instance loading | **241 MB** for 5 props; **1447 MB** projected at 30 | measured / projected before the shared cache |
| Test-zone frame VRAM, shared + sparse | **49.8 MB** for the same 5 props (**4.8×**) | measured after `CollectibleFrameCache` |
| Frames a STATIC prop actually needs | **4 of 120** (one per N/E/S/W) | why the bench is nearly free and the pickups are not |
| Material resistance (destroy_factor) | metal 0.05 · stone 0.30 · concrete 0.50 · wood 0.90 | `MaterialResistanceTable` — placeholders, a balancing lever |
| Material resistance (dent_factor) | metal 0.50 · stone 0.30 · concrete 0.20 · wood 0.05 | idem — D22 (2026-07-30): every material can now dent, not just metal |
| Material resistance (crack_factor) | metal 0.30 · stone 0.20 · concrete 0.15 · wood 0.03 | idem — flat surface mark, milder than dent, applied after it |
| Collectible bake, per object | 120 frames × 4 passes = **480 PNGs, 4.7 MB** (shotgun) / **1.9 MB** (grenade) | on disk, 2026-07-29 |
| Static prop bake, per object | 4 frames × 2 passes = **8 PNGs, 84 KB** | `grenade_frames/`, on disk |
| ⇒ cost of one more *static* weapon vs. a collectible | **~56× cheaper** | D3 — the reason the arsenal can grow |
| Grenade collectible bake wall time | 120 frames, one windowed M1 run, **~2 min** | this session's real run |
| Facing accuracy, worst case across 4 views × 4 columns | **9.4°** (was 178.2° before D5's fix) | measured, `e98ad25` |
| Weapon models already on disk (CC0) | **28 glTF**: 4 pistols, 3 revolvers, 4 shotguns, 4 sniper rifles, 3 assault rifles, 1 bullpup, 2 SMGs, 4 accessories (bayonet/bipod/scope/tripod), + 1 grenade | Quaternius packs, `ATTRIBUTION.txt` records CC0 1.0 |
| Weapon models MISSING entirely | flashbang, EMP, smoke, C4, darts | — |

**The one number that should worry us** is not memory and not bake time — it is
**shape count × material count × distance**, the balancing surface D9 defers.
Four delivery shapes against four materials at N ranges is the real test matrix,
and D6's bench is the instrument built to measure it.

---

## 5. The catalog

Grouped as the Director grouped them. **Scenario effect** is the only column
that matters for v1 — this is the axis D1 exists to serve. Everything about
rarity and stats is deliberately blank (D9).

### 5.1 Firearms — `CONE` and `LINE`

Bench row = the distance that weapon is meant to be used at (D6). All six were
baked and placed 2026-07-29; **pared to three on the bench 2026-07-30** for real
destruction calibration (Director: *"a bancada está muito cheia [...] vai ser
impossível atirar diretamente na parede durante o jogo, então vamos remover a
maioria das armas"*) — revolver/SMG/assault rifle stay baked and cataloged
(still real weapons, still available to re-place) but are off the physical
bench, since all three are `LINE` and added rows without adding mechanical
coverage beyond what pistol/sniper already exercise. Each of the three still on
the bench also appears as a spinning pickup in the collectibles strip, from the
SAME bake (D10 — one bake, two roles).

| Weapon | Shape | Bench row | Scenario effect | Status |
|---|---|---|---|---|
| **Shotgun** | `CONE` | **y=6** | *"cone mais ou menos largo"* by accuracy; heavy close, falling off fast. The reference case for `CONE`. Moved back from y=4 2026-07-30 — y=6 is `flood_gu_cone()`'s hard ceiling given the wall at y=2 and 5-entry `step_multipliers`; farther and the shot stops reaching the wall at all. | ✅ baked, placed, **fires** |
| **Pistol** | `LINE` | y=9 | *"pistola com mais ou menos punch, que gera um voxel de destruição por vez"* — the minimum unit of destruction. Punch varies depth, not width. | ✅ baked, placed · ❌ LINE unbuilt |
| **Revolver** | `LINE` | off bench | Pistol family, higher punch — the intra-class variation D1 absorbs without new code. | ✅ baked · ⏸ not placed (2026-07-30) |
| **SMG** | `LINE` | off bench | Pistol-calibre, high rate — matters for firerate (D9), not for shape. | ✅ baked · ⏸ not placed (2026-07-30) |
| **Assault rifle** | `LINE` | off bench | *"rifle abre um buraco maior"* — wider and deeper than a pistol's single voxel. | ✅ baked · ⏸ not placed (2026-07-30) |
| **Sniper rifle** | `LINE` | y=13 (farthest) | Deepest penetration, longest range — the far end of the ladder. | ✅ baked, placed · ❌ LINE unbuilt |
| Bullpup, and 18 further pack variants | — | — | Unbaked; adding one is a row in `weapon_frames_bake.gd` plus a `weapons/*.json`. | ⏸ available |

**The bench is two-thirds inert on purpose.** Only the shotgun fires, because
only `CONE` exists; the rifled weapons declare `LINE` truthfully and loud-fail
when fired (D11). `LINE` is the obvious next mechanic and is not in this
document's Part list by accident — it is DESTRUCTION_MASTER_PLAN Part 5's
remaining half.

**One shared framing for every gun** (`weapon_frames_bake.gd`): the pack's
models share a coordinate scale (pistol 1.8 native units, shotgun 4.5, sniper up
to 7.3), so one MESH_SCALE/ORTHO renders them at **true relative size** — a
sniper reads long, a pistol stubby — instead of each being auto-framed to fill
its canvas and arriving the same apparent length. The numbers are chosen so
px-per-world-unit matches the already-shipped shotgun bake exactly
(160/4.0 = 40 = 220/5.5), which is what lets them drop in beside it with no
re-tuning of `SPRITE_SCALE` or the texel-width outline.

### 5.2 Explosives — `RADIAL` and `NONE`

| Weapon | Shape | Scenario effect | Model on disk |
|---|---|---|---|
| **Frag grenade** | `RADIAL` | Shipped and working — the only implemented weapon in the game. | ✅ |
| **C4** | `RADIAL` | Placed rather than thrown; larger radius. Placement/timer is new behaviour, the *shape* is not. | ❌ |
| **Incendiary** | `RADIAL` | Fire is `DESTRUCTION_MASTER_PLAN` Part 4 territory (cover/noise/fire), not this plan's. | ❌ |
| **Flashbang** | `NONE` | Blinds vision for a turn → perception (D8). No voxel damage. | ❌ |
| **EMP** | `NONE` | Disables electronics/cameras/alarms → AI. Already in `noise.md` at intensity 0.90 and `movement.md`'s AP table at 2 AP. | ❌ |
| **Smoke** | `NONE` | Blocks line of sight → occlusion, which already names this as its planned scenario. | ❌ |

### 5.3 Stealth — `NONE`

Director: *"a princípio nada destrutivo."*

| Weapon | Shape | Scenario effect | Model on disk |
|---|---|---|---|
| **Tranquiliser dart** | `NONE` | Silent takedown → guard FSM. The deprecated design doc's §10.3 already specced a *lançador de dardos*, 6 tiles, no noise. | ❌ |
| **Distraction / thrown object** | `NONE` | Creates a noise event at a chosen cell → `docs/systems/noise.md`. | ❌ |

**Asset gap, stated plainly:** every firearm in §5.1 already has a CC0 model;
**nothing in §5.2 or §5.3 does except the frag grenade.** The explosives and
stealth tiers need sourcing before they can be placed, and per D3 each one is
an 8-PNG bake, not a 480-PNG one.

---

## 5b. Shot physics — how one shot resolves *(Director brainstorm, 2026-07-29)*

D12–D20 as an ordered pipeline, because a sequence reads badly as table rows.
**Nothing here is built.** The sniper is the reference case — it is the simplest
(one projectile) and every straight-line weapon is a variation on it.

```
for each projectile in weapon.projectile_count:        # sniper 1, shotgun ~8, pistol 1

  1. HIT ROLL          against agent skills, cover, shadow, weapon level,
                       powerups.  NOT against how visible the sprite is (D12).

  2a. ON HIT  -> DAMAGE ROLL against armour, resistance, distance.
                 (the projectile's story ends here — unless it penetrates, §7)

  2b. ON MISS -> the projectile KEEPS FLYING (D15)
       |
       +-- trajectory = origin point -> target point, in 360 degrees,
       |   projected into the isometric view. Not compass-snapped.
       |
       +-- nothing in that direction?            -> VOID, nothing happens
       |
       +-- wall within a reasonable distance?    -> IMPACT (below)

  3. IMPACT, concrete (D16):
       always            1 voxel destroyed
       chance            up to +5 more around the contact point
                         (scales with weapon level, distance, powerups)
       if >3 went        one more roll: break INWARD, taking the outer slice
                         AND the inner one -> may punch through, may let light in

     wood  (D19): punches through more easily, destroys little around it
     metal (D19): destroys almost nothing; hit voxels are strongly marked and
                  DENT — slid back ~half a voxel width (mechanism open, §7)

  4. SOOT (D17): face-local, NO rings. Only the newly revealed faces of the
     voxels neighbouring the destroyed one. The hole darkens inside; nothing
     spreads outward.
```

**Vertical placement (D18).** Shots sit at chest height with an error margin up,
down and sideways, covering one slice or more depending on how far the target is
from the wall behind it. **A shot that hits a wall is by definition a miss** —
the wall is never the thing being aimed at. Floor damage is only reachable
through a catastrophic roll near the target.

**Stacking (D20).** Firing into already-damaged geometry re-applies everything
above; there is no saturation state.

**What this corrects.** The shipped `flood_gu_cone()` treats the cone as a volume
and destroys every slice inside it, which is exactly why the Director saw "área
muito larga" and a floor-to-ceiling breach (§6b). Under D13 the cone only bounds
where impact *points* may land. That single change is expected to resolve both
complaints, and it means §6b's calibration numbers describe a model that is
being replaced — they stay recorded as evidence of the old behaviour, not as a
target to tune toward.

---

## 5c. Aim mode — how the player picks a target and fires *(Director, 2026-08-13)*

D31–D36 as an ordered flow. **Nothing here is built**, and it is deliberately
written *before* the character exists so that when the character does exist there
is a spec to build against rather than a conversation to re-run. §5b (above) owns
what happens to the *scenario* once a projectile is loose; this section owns
everything before that — selection, pre-resolution, confirmation, and the roll.

The final numbers — hit-chance formula, AP cost, how many targets are reachable,
ammunition — are **not** here. The Director scoped them out explicitly:
*"Vamos definir isso melhor depois em COMBATE."* This is the interaction
skeleton, not the balance.

```
ENTER AIM MODE            key S / on-screen control          (D31)
  |
  +-- weapon already selected:  1 rifle · 2 pistol · 3 shotgun (D31)
  |   the carried set is OPEN and will grow past three         (D37)
  |
  +-- auto-target the NEAREST enemy, immediately               (D33)
  |
  v
PRE-RESOLVE the current target                                 (D33, D35, D36)
  |
  +-- 1. the origin -> target line, extended past the target   (D15/D25)
  +-- 2. WHICH WALL is behind it — "se houver": VOID is a
  |      legitimate answer, and means the miss does nothing    (D15)
  +-- 3. what a MISS would do to that wall
  |        LINE  (rifle/pistol) -> one impact plan
  |        CONE  (shotgun)      -> N independent pellet plans  (D35)
  |
  +-- show the hit percentage for this target                  (D32)
  |
  v
PLAYER CYCLES TARGETS  <-------+     over the WHOLE valid list,
  |                            |     however long — no cap  (D32, D38)
  +-- discard the pre-resolved plan, pre-resolve the new target (D33)
  |                            |
  +----------------------------+
  |
  v
CONFIRM  =  Enter, or a SECOND tap/click on the same target     (D34)
  |
  v
ROLL — per projectile, independently                            (D12/D14/D27)
  |
  +-- ON HIT   -> damage roll against the actor  (armour/resistance/distance)
  |               DESIGN_MASTER_PLAN §9 owns the resistance layers
  |
  +-- ON MISS  -> commit the pre-computed backdrop damage       (D34, D36)
                  shotgun: commit only the sub-deltas of the pellets
                  that actually missed                          (D36)
```

**Cancellation.** Not stated by the Director; `Esc` is the project's existing
cancel for grenade aim mode (`TARGETING_MASTER_PLAN` §1) and aim mode should
mirror it rather than invent a second convention. Flagged as an assumption, not
a decision.

**Why this makes W-PRECOOK smaller (§0, D30) — restated after D38.** The
grenade's prediction layer had to be a resumable, cancellable, budgeted state
machine because a throw can be aimed at any GU on the map and the plan is one
large fused delta. A shot can only be aimed at an actor, **and only ever one at
a time** — D33 pre-resolves the current target, not the list — so peak cost is
one plan no matter how many candidates exist (D38). D36's plan is decomposable
on top of that. The same `build_plan()` → `commit()` discipline applies.

**What does NOT get smaller: cancellation.** Cycling discards a plan mid-flight,
and a player holding the cycle key does that repeatedly. That is precisely the
resumable/cancellable half of the grenade's machinery, and it is needed here
too. **The honest reading of "vai ser bem mais fácil" is: the plan is smaller
and bounded, the state machine around it is not obviously simpler.** A
hypothesis to test when the work happens, not a conclusion.

**Where this connects to what already exists.** `TARGETING_MASTER_PLAN` (BUILT)
is the grenade's equivalent of this section — modal aim state, cursor lock,
cancel, confirm, and pre-production during the throw. Aim mode should be read
against it before anything is written: the two are the same shape with a
different selection domain (GU cells vs. actors), and one of them already works.

---

## 5d. A shot against cover — ✅ RULED 2026-12-27 (proposed by Claude), nothing built: GAMEPLAY-01's

**Asked (Director, 2026-12-27):** a middle ground between X-COM (percentages) and Phoenix Point (the round really flies): *"garantindo que a mecânica do gameplay fique fluída, mas efetivamente destruindo a
parede no processo e cause efeitos permanentes (alguns pellets poderiam destruir o primeiro voxel da quina e também acertar o agente com dano reduzido por exemplo)"*; and a way for the enemies to shoot back:
overwatch answering the Agent's shot, and in their own turn *"flankear se possível e atirar na GU do agente na esquina"*. It is the design GAMEPLAY-01 would build; until then every round of either side is forced to MISS.

### What the other games do (read 2026-12-27)

| Game | How a shot is decided | What cover does | Shooting out of turn |
|---|---|---|---|
| **XCOM** (2012, and 2) | a shown %, rolled first; the round only acts it out | −20 half, −40 full, on the chance alone; flanked = none, and more criticals. **A missed round does break cover**: that much of the Director's reading is off ([cover](https://ufopaedia.org/index.php/Cover_(EU2012))) | overwatch answers MOVEMENT, at 0.7 of the aim, no critical, one shot; answering a shot is one class's skill ([overwatch](https://ufopaedia.org/Overwatch_(EU2012))) |
| **Phoenix Point** | every round flies, inside two circles the player places | an object in the way, nothing else, and it [breaks](https://www.gamewatcher.com/news/2017-01-09-julian-gollop-s-xcom-successor-phoenix-point-shows-off-its-geoscape-map-4x-style-exploration-and-realistic-ballistics). The shooter steps out of tall cover, fires, and is answered in the open ([guide](https://steamah.com/phoenix-point-year-one-edition-helpful-hints-for-xcom-players/)) | a cone the player draws; return fire is a skill some have ([wiki](https://phoenixpoint.wiki.fextralife.com/Return+Fire)) |
| **Jagged Alliance 3** | a hidden roll first, then the round flies: true on a hit, bent on a miss as far as the roll missed | it stops rounds; most hits on a man in cover become grazes ([dev diary](https://community.jaggedalliance.com/index/dev-diaries/devdiary-6-combat-part-one-r10), [review](https://www.pcgamer.com/uk/jagged-alliance-3-review/)) | overwatch cones |
| **Warhounds** (before release) | a shown %, rolled per round of the burst | a hit through tall cover can be a graze; the rounds that miss fly on into what is there ([PCGamesN](https://www.pcgamesn.com/warhounds/xcom-successor-accuracy-rng)) | — |

The lesson of the two ends: XCOM's shot is quick to read and its picture sometimes contradicts the result ([Gameranx](https://gameranx.com/features/id/10420/article/on-being-and-nothingness-how-targeting-in-xcom-subtly-shifts-the-entire-tactics-genre/));
Phoenix Point's picture never lies, and the player can no longer tell how much his aim mattered ([PCGamesN](https://www.pcgamesn.com/phoenix-point/review)). (Jagged Alliance 3's row was read from search extracts: its pages refuse automated reading.)

### The rule: the die says WHAT, the line says HOW, the wall pays

1. **One die a round, against the one % shown.** The chance in the open (skill, distance) times what `DESIGN` §8.2 and §8.3 leave of it: full 25 %, half 50 %, out to shoot 60 %. The die has THREE ends, not two:
   **it reaches him** (the % shown) · **the cover holds it** (what the cover took off the chance) · **it goes wide** (what the shooter's own aim lacked).

   | 80 % in the open | reaches him | the cover holds it | wide |
   |---|---|---|---|
   | behind full cover | 20 | 60 | 20 |
   | behind half cover | 40 | 40 | 20 |
   | out at the corner to shoot | 48 | 32 | 20 |

2. **What the cover holds, the cover pays for.** That round flies the true line from the muzzle to a place of his body the cover hides, and the first voxel standing on it takes the hit by the material's own ladder
   (`plan_point_impact`). Breaking it spends the round. If the place is open already, by an earlier hole, the round goes through and reaches him.
3. **What reaches a man who shows nothing comes through the edge:** it breaks the voxel or two that hid the place nearest the cover's edge, the corner's first, whatever the weapon.
4. **The cover sets the most a hit can do** (`DESIGN` §9.3's die): 1 behind full cover, a graze; 2 behind half; 3 in the open. It is §8.2's "damage taken" column in whole points.
5. **A shotgun's pellets roll one by one, and how many reach him IS its damage die:** under a quarter of the 24, 1; under a half, 2; more, 3; point 4's ceiling still holds. At 80 %: in the open 3, always; out at the corner, 2 or 3
   evenly; behind full cover, 1 (none reach him one time in two hundred). So §7c's Q3 answers itself: a shotgun shows the damage to expect, not a chance.
6. **Wide** is today's miss: it breaks what is behind him.
7. **The cover left is read again after every shot, off the voxels that stand** (`CoverQuery`): whole, half, none; the shield says it and the % follows. The hole stays for the rest of the mission.

**What it would do, run with the game's own ladder** (80 % in the open, full cover, a wall shot from straight ahead, 60 draws a row; the 4 x 4 voxels before his chest). How much of them is open right through after 1, 3 and 5 attacks:

| | pistol | submachine gun | shotgun | rifle, burst of 3 | sniper |
|---|---|---|---|---|---|
| brick | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 (the outer skin 16, 43, 58) | 19, 45, 61 | 19, 50, 64 |
| concrete | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 (14, 37, 55) | 16, 37, 52 | 24, 47, 62 |
| wood | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 (15, 35, 50) | 31, 60, 75 | 23, 49, 68 |
| metal | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 (nor the outer skin) | 4, 12, 19 | 6, 17, 29 |
| stone | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 (nor the outer skin) | 1, 6, 11 | 13, 38, 50 |
| plywood | 17, 44, 56 | 42, 73, 82 | 91, 99, 100 | 49, 77, 85 | 31, 57, 68 |

Against brick the rounds that come through a hole are 0.1 a burst at the first burst, 0.7 at the third, 0.8 at the fifth. So a wall is shelter for good from a pistol or a shotgun, for two or three bursts from a rifle, and a plywood one is
shelter from nobody: the shotgun's FIRST shot sends 9 of its 24 pellets through the hole the others make. ⚠️ **Why breaking a voxel must spend the round:** by today's ladder a rifle's round breaks BOTH skins of a brick, concrete or wood
wall every time. If it went on and grazed him, no wall would be cover from a rifle.

The corner itself, by the same rule, with the Agent behind it: [`Screenshots/history/weapon_5d_corner_wear.png`](../../Screenshots/history/weapon_5d_corner_wear.png).

**What our poses really show a shooter** (62 points of the body, a line to each through the voxels; `COVER_LAB`; the wall's rows measured again on 2026-12-28, both Agents at both ends), against the numbers `DESIGN` already has:

| Pose | In the open: the guard on the diagonal past the end, and at a flatter angle | `DESIGN` |
|---|---|---|
| Pressed at a wall's end | 0 to 2 %, 26 to 34 % | 25 %, and §8.4's partial flank |
| Round the end to look, standing (his head past it, since 2026-12-28; the wall's right end) | 40 to 47 % with his hands empty, 65 to 71 % with a pistol; 84 to 100 % | 60 % |
| Round the end to look, from the knee (the same) | 32 to 48 %, 77 to 89 % | 60 % |
| Out at the end, standing, shooting | 100 %, 100 % | 60 % |
| On his knee at the wall, waiting | 0 %, 10 to 24 % | 25 % |
| Out from the knee, shooting | 92 to 100 %, 100 % | 60 % |
| On his knee behind a table | 37 to 48 % | 50 % |
| Up over the table, shooting | 84 % | no number |

**These are not chances to hit** (Director, 2026-12-28): the detection and the hit are the dice's and the skills', most of the time. What really shows of him says where the rounds that hit land and what they break (`DESIGN` §8.1).

They part in two places. The man who shows nothing is hit one time in four: point 3's case, and the reason it breaks the corner. And out at the end to shoot he shows nearly all of himself, where §8.3 says 60 %: more than on the 27th (71 to 90 %),
since he comes out at the corner where the wall really ends. It is for the calibration of the poses (`MOVEMENT` §11.10, step 6). The third place, the knee at the wall's end that showed half of him and then 90 %, is closed: he waits further in.

### When the enemies shoot back

8. **A guard HOLDS a corner (his overwatch).** One who knows where the Agent is and has his weapon up may spend his turn watching that end instead of firing. He answers the Agent's coming out in his sight, to look or to shoot, and his leaving,
   once, at 0.7 of his chance and never better than a direct hit. He wastes his turn if the Agent stays in: `DESIGN` §8.3's duel of patience.
9. **The Agent's shot goes first, the answer comes before he is back behind the wall.** Bringing the watcher down cancels it. One answer for each time he comes out, the nearest watcher's: with 3 points of life (§9.1) more would close every corner.
10. **The player knows before he confirms:** a held corner has its mark on the shield, and the order's text says who is watching. An ambush he could not have seen breaks §11.4's rule of fairness.
11. **The enemy's own turn, in this order:** (a) FLANK: a GU in his reach from which no cover stands between them, or a lesser one (`Room.cover_at`, `CoverQuery.toward`, the same reading as the shields), and D43's play from there; (b) a weapon that breaks
    that material: SHOOT AT THE CORNER, which costs the Agent his cover even when nothing reaches him; (c) otherwise HOLD it. A pistol on brick holds, a rifle fires. The guard's profile leans the choice (§12.7): a rookie fires, a veteran flanks.
12. **Two together**, one holding the end while the other goes round, is a trained enemy's play: §11.3's fifth counter. It is also where `ENEMIES` §12.23's pair at one corner belongs.
13. **What the Agent has against it:** stay in and make him waste the turn; the other end of the wall; the throw over the cover from his knee, for which he need not come out; smoke; a noise.

### What it needs (GAMEPLAY-01), and what is there already

- **There:** one shot path for both sides (`ShotResolver`), a round that travels and stops, the ladder by material, cover read off the standing voxels, the shields, damage that lasts and is saved, the round leaving from the corner (`AgentCoverController.shot_cell`).
- **To build:** the die's third end (`ShotHitRoll` has HIT and MISS, and HIT has no path); the true line, voxel by voxel, from the muzzle to a place of the body: today `_walk_pellet_ray` stops at the GU's edge and `resolve_pellet_voxel` puts the hole
  about the middle of its face, never at the corner; the cover counted over the columns before HIS body (today a side is whole while any 4 of its 8 columns stand: after the five rifle bursts of the picture, with 48 % of him in the open, `cover_at` still says full); the watcher and his answer; the guard's choice.
- **Open numbers, GAMEPLAY's:** the chance in the open; what the second and third hits of one burst add; 0.7; the reach of a flank; what wears down a cover that is a mesh, a table, and has no voxels to lose.

**Ruled (Director, 2026-12-27):** *"Ta ótimo, vamos com esse mecanismo, mas de fato não precisa implementar agora, só queremos a movimentação e as animações. Pode [d]eixar planejado"*. So points 1 to 7 are the rule of a shot against cover
and 8 to 13 how the enemies answer it, and GAMEPLAY-01 builds them. The numbers above stay open, his to set there; MOVEMENT makes only the bodies the rule needs (the positions, the way out and back, the run between covers).

## 6. Parts

### Part 0 — The test bench — ✅ DONE 2026-07-29 (`e98ad25`)
D6's matrix, built for real in the PLAYGROUND test zone: 4 static shotguns at
gu y=6 aiming NE at their own wall material, the 4 ground grenades kept, and
collectibles moved out of the firing lanes to a dedicated strip at y=13.
`TEST_ZONE_WEAPON_ROWS` in `room.gd` is the row axis — adding the next weapon
is one table entry. D4's static facing mode and D5's measured constants shipped
with it. Verified by real capture in all four perspectives, plus the VL-PERSIST
crater/soot regression re-run.

### Parts 1–3 — ✅ DONE 2026-07-29, same day as this document

**Part 1 (`WeaponDef` + `WeaponRegistry`)** shipped as written below —
`weapons/*.json`, two-tier scan, `Registries.get_weapon_registry()`. Unknown
`delivery` values loud-fail rather than defaulting to something destructive.
`weapons/shotgun.json` is the first entry (CONE, 5 steps, 25° half-angle, 0.6
calibre). **§7 #1 is still open:** `BombDef` did NOT migrate — explosives stay on
`BombDef`/`bombs/` for now, so a `frag_grenade` is still not a "weapon" in the
data model.

**Part 2 (`CONE`)** shipped as `BlastCalculator.flood_gu_cone()` — the same
wall-aware BFS as `flood_gu_rings()`, gated to a wedge. **6 new selftests, 27/27
total**, covering the things that could plausibly be wrong: forward-not-backward
(compared against the radial flood from the same source, so it proves the cone is
doing work rather than just returning fewer cells), widening with distance,
half-angle as accuracy, a 1° cone still firing down its axis, blocked-edge
stopping, and the `{Vector2i -> int}` output shape being a drop-in for the
existing damage path. `destroy_multiplier` verified to scale AND to be inert at
its default, so every grenade call site is untouched.

**Part 3 (the fire trigger)** shipped as `WeaponBenchController` +
a parameterised `DetonateContextMenu`. Two deliberate departures from the
grenade: a weapon is **not consumed** by firing (the bench's whole purpose is
firing the same weapon at four materials and comparing), and a shot **does not
crater the floor** — it hits what it is aimed at.

**Real evidence, not description:** one shotgun, three materials, three
captures — metal takes a few pockmarks (destroy_factor 0.05), concrete opens a
ragged breach (0.50), wood loses a corner (0.90). The cone preview and the shot
both follow N/E/S/W rotation, verified analytically across all four views and by
capture in three of them. Grenade path re-verified after the menu rewiring
(crater + soot + wood embers intact).

**Balance note, flagged not fixed:** a shotgun opening a person-sized hole in
concrete reads STRONG. `destroy_multiplier` 0.6 and the 5-step falloff are
first-pass placeholders in exactly the sense `MaterialResistanceTable`'s own
header already claims for its numbers — a lever, not a researched constant.

### Part 1 — `WeaponDef` + `WeaponRegistry` *(D1, D2, D7 — as originally scoped)*
The data layer, mirroring `BombDef`/`BombRegistry` line for line (which
themselves mirror `PropDef`/`PropRegistry` — this would be the fourth use of one
proven pattern, not a new one). Carries `id`, `delivery` (D1's four-way enum),
`step_multipliers`, D2's calibre/accuracy/damage knobs, `gameplay`, `tags`.
Two-tier `res://weapons` + `user://weapons` folder scan. **Decide first** whether
explosives migrate in or `BombDef` stays as the RADIAL specialisation (§7 #1).

### Part 2 — `CONE` and `LINE` in `BlastCalculator` *(D1 — OPEN, the real work)*
The directional flood, sibling to `flood_gu_rings()` and **as wall-aware as it
is**: a shot that meets a wall stops at it. Both new shapes take an origin GU
*and a facing*, which is the input the destruction path has never had. Output
must be the same `{gu -> step}` dictionary shape `find_affected_containers()`
already consumes, so nothing downstream changes. This is where the Director's
*"cones de destruição baseado nos calibres dos projéteis, distância"* actually
becomes geometry. **Belongs in `DESTRUCTION_MASTER_PLAN` as its Part 5**, since
that plan owns everything that writes damage; tracked here only because the
catalog is what defines the shapes.

### Part 3 — The fire trigger *(OPEN)*
*"Vamos usar o mesmo mecanismo de disparar das granadas (botão do mouse
direito)."* The pieces and their real state, audited 2026-07-29:
- `BlastWireframeOverlay` — **reusable unchanged.** `show_footprint()` takes an
  arbitrary `Array[Vector2i]` and draws the outer boundary of whatever cell set
  it is given; nothing in it is ring-shaped. A cone footprint feeds straight in.
- `DetonateContextMenu` — **not reusable as-is.** Two hardcoded buttons and two
  named signals (`detonate_requested`/`cancelled`), no item list. Either a
  sibling class or a generalisation into labelled actions.
- `room.gd::_unhandled_input()` — one more `if hit_test(...) != -1` branch in
  the existing right-click block. **Trap:** the guard at the top of that method
  treats any mouse press while `_context_menu.visible` as an outside-click
  cancel; a second menu instance needs that guard to know about both.
- `GrenadeController` — its own header calls it *"scaffolding [...] not a
  permanent prop-interaction architecture"*, so a sibling controller is the
  path of least resistance, not a generalised multi-prop system.

### Part 3b — `LINE`, the other rifled half *(✅ LANDED 2026-08-02 — see DESTRUCTION_MASTER_PLAN D30)*

**Shipped.** `BlastCalculator.select_line_impact()` fires one straight ray from
the muzzle GU along the facing, stopping at the first blocked edge or occupied
cell — deliberately reusing `_walk_pellet_ray()` at angle 0 rather than
reimplementing a ray, so the stop conditions (edge blocking, occupied cells,
D15's void fallthrough) can never drift between `CONE` and `LINE`.
`WeaponBenchController` dispatches it instead of loud-failing, **retiring D11's
loud-fail for `LINE`** (the gate stays for `RADIAL`/`NONE` on the bench).

**The damage model is `DESTRUCTION_MASTER_PLAN` D30's `punch` coefficient**, not
a `LINE`-specific one — a sniper and a shotgun pellet differ only by their
coefficient, never by code path.

**One canon correction landed here, caught by a real bench shot rather than by
review:** D1 defines `step_multipliers` as **distance bands for `CONE`** but
**penetration depth for `LINE`**. The first implementation read it as distance
for both, which made a sniper *weaker at range than a pistol* (measured: punch
0.54 at 11 GU, below even the DENTED rung). `ShotPunchTable` now splits the two
meanings into `cone_distance_multiplier()` and `penetration_multiplier()`, and
the selftest asserts they are not interchangeable. `LINE` has no distance
falloff at all today — a rifle's step table is spoken for by penetration and no
range curve exists in the schema, which is D29's explicitly deferred work.

*Original scoping text, kept:*


**Re-scoped 2026-07-29 by the shot-physics brainstorm, unblocked 2026-07-30.**
What follows below was written when `LINE` looked like "`CONE` but narrow". §5b
replaces that: a straight-line weapon is a **hit/miss roll per projectile, then
a point impact**, and the sniper is its reference case *"que vão ser a base das
armas em linha reta"* (Director). §7a's two structural blockers are both closed
now — S1 (dice vs. the codebase's no-RNG determinism, D21–D23) and S7
(origin/target points, D25) — so nothing left in §7a stops implementation from
starting; S8/S9 and §7b.2/.5/.6 are open or deferred details, not gates
(S2 also closed since, via `DESTRUCTION_MASTER_PLAN` D22).

*Original scoping text, kept:*
Five of the six bench weapons declare it and none can fire (D11). Unlike `CONE`,
`LINE` is not just a gate on the existing BFS: its step axis is **penetration
depth through a wall's thickness**, measured in voxels, while every falloff
table in the engine is per-GU (§7 #2 — still undecided). A first cut could take
the cheap path (a single file of GUs along the facing, penetration expressed
through `destroy_multiplier`, reusing everything `CONE` reuses) and leave real
voxel-depth penetration for later; that trade is worth making explicitly rather
than by accident.

### Part 4 — The non-destructive tier *(D8 — OPEN, and it is four systems' work)*
Flashbang, EMP, smoke, darts, distractions. Each is a catalog entry here and an
effect *there*. Deliberately last: it depends on the AI/perception work that
`AI_MASTER_PLAN` owns, and none of it has a model on disk yet.

---

## 6c. ✅ BUILT 2026-08-19 — THE AGENT SHOOTS (planned 2026-08-17)

**Parts A–E all landed. B1–B4 answered by the Director the same day** (B1: the
action lives on the ENEMY's menu; B2: he fires what he holds, the shotgun; B3:
see below — it is UNREACHABLE, and that is measured; B4: the `aimed` grip was
baked and wired). Evidence:
`Screenshots/history/shot_stone_{1_aim,2_tracer,3_damage}.png` and
`shot_ctrl_3_damage.png` (the control).

**Measured on the real map, through the real click path** — a synthetic
right-click into `_unhandled_input()` and a parsed Enter through the focused
Button, never a direct call to the controller:

    [AGENT-SHOT] from=(10, 8) at=(13, 4) outcome=MISS(forced) axis=(0, -1)
                 offset=36.9 deg landed=24/24 impacts=[(14, 4), (13, 4)]
                 voxels=15 tiers={ 3: 15 }

15 voxels DENTED on the stone wall behind the target. **The damage was confirmed
by a CONTROL run**, not by looking at the screenshot: same boot, same camera
path, same binary, cancelling the menu instead of firing — 2 161 strongly-changed
pixels in a bbox that lands on the struck face. The control exists because the
first read of the uncontrolled capture was WRONG: the marks are real but
low-contrast on a busy stone facade, and "15 voxels changed state" and "a mark
you can see" are different claims.

**B3 — the void case is UNREACHABLE in-game, and that is a measurement rather
than a skipped criterion.** `MapCompiler` is the only place the buffer is applied
(architecture rule 7) and it blocks every tile outside the playable segment, so
every map is fully enclosed. PLAYGROUND is 44x22 inner with `buffer: 1`, and
`PELLET_FLOOD_MAX_STEPS` is 40 — a ray fired from anywhere reaches a perimeter
wall before exhausting its walk. Measured by trying: a shot across the open east
half from (30,16) travelled ~14 GU into the boundary at x=44,
`landed=24/24, tiers={3: 19, 2: 6}`. D15's void path IS covered by selftest
(`test_line_impact_is_straight_and_measures_distance` and
`test_aim_offset_steers_the_shot_off_axis` both assert `{}` for a ray into open
space), but no capture on any existing map can show it. It needs a map with an
opening, or a `max_steps` below the board's half-width.

**Four defects found BY CAPTURE that no gate caught**, all fixed here:
1. `p3_posture_export.py` keyed its bake directories on the MODEL only, so
   `P3_GRIP=aimed` would have overwritten the shipped `lowered` frames — the
   ones idle, walk and turn draw from. The grip now reaches the directory
   (`GRIP_SUFFIX`); `lowered` keeps the bare name, so nothing shipped moved.
2. `AgentSprite._set_key()` omitted the grip, so both grips shared one cache
   slot and whichever loaded first was drawn forever — `set_grip()` reported
   success and the figure never changed pose.
3. `_posture_root()` ignored the grip on the DEV branch. Dev vision is ON at
   boot, so the raise silently resolved to `agent_frames_dev/` and did nothing.
   Both branches carry it now, and the dev `_aimed` bake exists.
4. `muzzle_origin()` first derived from `HEAD_OFFSET`, tuned in 2026-08-10
   against the vector DIAMOND placeholder and never corrected when the baked
   figure landed — 64 px against a real drawn reach of ~169 px. The flash went
   off at the agent's WAIST. It now reads `anchor_px`/`head_socket_px` from the
   bake. **`throw_origin()` still uses the stale constant** — correcting the
   grenade's launch point changes a shipped, tuned arc and is a separate change
   with its own verification.

**One thing added beyond the parts, named rather than smuggled:** the agent
TURNS toward his target before raising the weapon. The first capture made the
omission read as a bug in the shot rather than as a missing nicety.

---

### The original plan, as written 2026-08-17 (nothing below retracted)


**Director, 2026-08-16, scoping it down from a full aim mode:**

> *"O que a gente quer testar agora é só a mecânica de mirar da GU A para a GU B
> e o tiro acertar a parede C atrás. Pra isso só precisamos de um inimigo em
> qualquer posição, e ao clicar nele + 'disparar', como fizemos com a granada, o
> agente atira, e por falta de outra opção, erra sempre o alvo (por enquanto)."*

**This is §5c's aim mode DEFERRED, not delivered.** D31's slots and `S` key and
D32's Tab-cycled targets with a visible hit percentage are combat-phase surface
and are explicitly NOT in this wave. What IS in it is **D25 literally** — a shot
always targets an actor, picked through the same contextual menu the grenade
already uses — which is the mechanism D32 later replaced *as a UI* while leaving
its principle untouched.

### What already exists, and what genuinely does not

Checked 2026-08-17 rather than assumed, because most of this wave is **wiring
built code to a new caller**, not new code:

| Piece | State |
|---|---|
| The miss trajectory (D15/D25: origin→target, continue to the wall) | ✅ shipped |
| `apply_point_impact()` — one projectile, one impact voxel, D30's `punch` ladder | ✅ shipped |
| `select_cone_pellet_impacts()` — the shotgun's N independent pellets | ✅ shipped |
| Bullet marks, face-local soot, half-voxels, the whole decal pipeline | ✅ shipped (D28/D32/D33) |
| A contextual menu with an action that fires (`DetonateContextMenu`) | ✅ shipped, for grenades |
| An enemy to click | ✅ as of 2026-08-16 — one guard in PLAYGROUND |
| **A SHOOTER** | ❌ the bench fires from a static prop with *"no turn and no shooter"* |
| **A projectile you can SEE** | ❌ and it amends a ratified row — see below |

**The single sentence that describes this wave:** everything downstream of a
miss is built and has been shipping since July; what is missing is that it has
never been triggered *by an actor at a position*, and nothing has ever been drawn
between the muzzle and the wall.

### ⚠️ It amends D21, and the amendment should be explicit

D21 ratified: *"the projectile does not exist in the scene — no travel, no
per-frame simulation, only its consequences are drawn (animations are later)."*
The Director now asks for *"projéteis decorativos saindo"*. **"Later" is now.**

The amendment is narrow and worth stating narrowly: the projectile becomes
**visible**, not **simulated**. It still resolves instantly and statistically
(D12, D21, D22); what is added is decoration drawn along a trajectory that was
already computed. Nothing about the hit roll, the impact point or the
determinism story changes. If a future change lets the drawn projectile decide
where it lands, that is a different decision and D21 should be re-opened for it.

### ⚠️ Second amendment (Director, 2026-11-17): the projectiles that STAY

The dart (hand crossbow), the taser's two probes and the grapple's hook are drawn as their own models flying the whole way to the
impact the shot already resolved, and they BITE there. Darts and probes stay on the map and in the destruction save (Director:
*"Vamos manter os dardos no mapa e no save de destruição. Porém esse tipo de coisa poderia ser desabilitado em aparelhos fracos"*):
the record is always kept; only DRAWING them follows the device (`CosmeticDensity`), so one save means the same world on every
handset. Still decoration in D21's sense: the resolved impact decides where they land, the drawn flight decides nothing. The flare
burns with its own glow only (no light on the board); the sci-fi pistols and the ray gun fire an energy bolt (no case, no powder
smoke).

### ⚠️ Third note (Director, 2026-11-26): the actions worked by hand after a shot

Found on renders of the 21 long guns (`MOVEMENT` §11.6, top block of 2026-11-26), with the Director's rulings: the short stock (in
the game) and the pack's `Shotgun-ZmPTnh7njL` (row `shotgun_zmptnh7njl`, in the game since 2026-11-26) are PUMP guns, so their recoil will rack the fore-end with the support hand
and throw the shell out of the ejection port (the row's `fx.case` is false today); the pack's four snipers (09-12) work a BOLT with
the right hand, animated later (*"Deixa pra depois a animação do ferrolho das snipers"*). The certified shotgun is a COMMON shotgun,
its wooden fore-end held by a ring (*"Acho que é uma shotgun comum"*): nothing per shot; the sawed-off breaks open. What it asks of
the models: the moving piece as a node of its own (the pump, the bolt handle), so the game can slide it with the hand; on the
certified shotgun's model the wood already touches the receiver, so it could not rack back as modelled.
Ordered the same night (*"coloca na milestone de movimento fazer as animações do pump, ferrolho, e posteriormente recarga de todas
as armas"*): `MOVEMENT` §11.6 step 12, after every weapon's draw / hip / aim.

### The parts, in dependency order

**Part A — the shot leaves an ACTOR.** Give the shot an origin that is the
agent's own muzzle rather than a bench prop's. `agent.gd` already exposes
`throw_origin()` and `throw_launch_height()` for the grenade arc, derived from
`HEAD_OFFSET` per posture — the muzzle is the same class of anchor and should
not become a second, independently-drifting copy. The weapon socket (`hand_R`,
§4.3) is where it actually is.

**Part B — the contextual menu gains "disparar".** The grenade's menu is the
pattern and the Director named it as the pattern. Open question B1 below.

**Part C — always-miss, wired through the REAL roll.** The scaffold must not
bypass D12; it should force the roll's outcome the way D21's dev override
already describes (*"a dev override forces 0% or 100% so a scenario replays"*).
Forcing the existing mechanism keeps the eventual hit path one flag away;
short-circuiting around it would build a second code path to delete later.

**Part D — the decorative projectile.** Muzzle → impact point, along the
already-computed trajectory. D14's per-projectile independence means a shotgun
draws N of them, and that falls out for free if the drawing is per-projectile.

**Part E — evidence.** A real capture of the agent firing at the guard, the
round missing, and the wall behind taking D30's ladder. Per this project's own
rules, a bench screenshot does not substitute.

### Open questions for this wave

1. **B1 — does "disparar" belong on the ENEMY's menu or the AGENT's?** The
   grenade's menu opens on the *thrown object*. A shot has a shooter and a
   target, and the Director's phrasing (*"ao clicar nele + disparar"*) points at
   the enemy's. Worth confirming before building, because it decides where the
   action lives when there are several enemies.
2. **B2 — which weapon fires?** D31 gives the agent three slots and
   `DESIGN_MASTER_PLAN` §10.2 gives him exactly ONE weapon per mission — a
   collision §7c Q1 already records. This wave can dodge it by firing whatever
   the figure is holding (the shotgun, D40's `lowered` grip), and should say so
   rather than quietly picking.
3. **B3 — what happens with no wall behind the target?** D15 says the round is
   void and nothing happens. That is a legitimate outcome and the capture should
   include one, or the wave proves only the lucky case.
4. **B4 — does the agent need a FIRING pose?** He currently holds `lowered`.
   D40's three grips exist precisely for this, and `aimed` is the one the grip
   spike found unmistakable. Cheap (it is one more posture bake) but it is a
   pose decision, so it is the Director's.

**2026-12-20 — one path, whoever fires (`ENEMIES_MASTER_PLAN` §12.21, part A).** This section's resolution (the plan the precook warms, the
roll, the rounds, their landing, the commit and the render pass) is `ShotResolver` now, moved out of `AgentShotController` unchanged; the
controller keeps the flow (the menus, D43's stages, the precook at target selection). The guards' rounds are to go through it too (Director,
2026-12-19: *"As armas vão funcionar como as do agente"*), so `ShotHitRoll.FORCE_OUTCOME` = MISS holds for them as well, and the hit lands
for both sides together at GAMEPLAY-01.

## 6b. Shotgun calibration — measured, PAUSED awaiting Director instructions

**Stale distance, 2026-07-30**: the bench moved the shotgun from y=4 to y=6
since these numbers were taken (§5.1) — they describe a 2-GU shot, the bench
now fires from 4 GU. Re-measure at the new distance before using these as a
tuning target; the ring/step math means a farther shot lands on a weaker
multiplier by construction, not because anything in `shotgun.json` changed.

Director, 2026-07-29: *"está destruindo demais, numa area muito larga. O cone
precisa ser mais concentrado pra frente, e não pode causar tanto estrago"* — then,
after seeing the candidates below: *"vamos ter que planejar melhor isso, vou
fornecer instruções mais detalhadas."* **Nothing was changed.**
`weapons/shotgun.json` still holds the shipped values. The measurements are
recorded here so the eventual instructions start from data instead of from
scratch.

Three candidates, same shot into the concrete wall from the bench's y=4 row
(2 GU away), real captures `auto_2026-07-29_22-05-13 / -24 / -35`:

| | half-angle | steps | calibre | GU cells hit | slices | reads as |
|---|---|---|---|---|---|---|
| **A** (shipped) | 25° | 5 | 0.60 | **6** | 12 | the whole face breached |
| **B** | 14° | 4 | 0.35 | **4** | 8 | a narrower full-height slot |
| **C** | 9° | 4 | 0.25 | **4** | 8 | a ragged chewed strip |

**B and C hit the same cells** — at 2 GU the two angles collapse onto the same
grid, so at this range the half-angle stops being a lever and only the damage
multiplier separates them. Any calibration decided at this row should be
re-checked from a farther row, where the angle starts to matter again.

**The finding that is NOT calibration:** all three cut the wall floor to
ceiling. A cone is a 2D GU footprint, so every level of a hit slice takes damage
— `apply_container_damage()`'s vertical ring only steps once per STOREY, which
softens the upper storey without ever bounding the shot to a height. A shotgun
blast opening a full-height slot is very likely most of the "estrago" the
Director saw, and no value in the JSON can fix it. Director's call, same day:
**"vamos limitar a altura, aguarde mais detalhes"** — the mechanic is wanted,
the shape of it is not yet specified. It belongs to every weapon, not just the
shotgun, and is a sibling of `LINE` (Part 3b) rather than part of it.

## 7. Open questions

### 7a. Raised against the shot-physics brainstorm (2026-07-29) — to be unpacked one at a time

**S1. ✅ CLOSED 2026-07-29 — see D21/D22/D23.** The collision dissolved once the
question was split: the hit roll is gameplay (forceable 0%/100%), everything
after a miss is decoration (any outcome inside D16's ladder is correct). Rolls
use the existing FNV-1a hash rather than an RNG, so selftests keep asserting
exact voxel sets and no seed has to be plumbed anywhere — and, decisively, a
`(turn, shooter, projectile)` seed could not be formed on the bench at all,
which has neither. One consequence still needs the Director's intent: hash rolls
are save-scum resistant (D23). *Original text kept below.*

"Determinístico" means the OPPOSITE thing in this codebase, and the
collision is not cosmetic. Here it means *no RNG*:
`BlastCalculator._select_deterministic()` picks voxels by FNV-1a hash-and-rank,
and invariant **B4 pins that** — same inputs, same result, forever. D12's dice
are the opposite. Dice do *work*, because destruction persistence **records** the
outcome per voxel in base coords (VL-PERSIST) rather than recomputing it, so a
rolled shot survives perspective rotation. But two real costs land: a shot stops
being reproducible (every destruction selftest today asserts exact voxel sets),
and a Director-reported bug ("I fired and it opened *this*") cannot be replayed.
**Middle path to evaluate:** roll against a seed derived from
`(turn, shooter id, projectile index)` — unpredictable to the player, exactly
reproducible for us and for tests. Decide before building, not after.

**S2. ✅ CLOSED 2026-07-30 — logic AND placeholder-art layers shipped, see
`DESTRUCTION_MASTER_PLAN` D22 + §7 item 4.** Metal denting as originally
described (sliding a hit voxel back half a width) is still forbidden by
inviolable Rule 8 — no sub-tile offset exists, `TileMapLayer`'s per-cell
transforms are flip/transpose only — but the real answer turned out bigger
than either candidate route below: `Voxel.DamageState` gained a real `DENTED`
tier (sunken — a true alpha-cut core baked into an otherwise ordinary flat
tile, still one `set_cell()` image, no new geometry), distinct from `CRACKED`
(flat surface mark, fully opaque), and **every material can now reach every
tier** — this retracts the "stone stays whole" framing below. Both tiers
render as a dedicated, self-contained impact-mark tile that always bypasses
the baked-facade lookup (`VoxelBoard.damage_variant_material()` +
`_is_impact_mark()`), loaded from its own folder
(`ASSETS/ISOMETRIC/source_assets/voxels/impact_marks/`) via the exact
mechanism `earth_0..7` already proved — real photographic bakes drop in later
at the same filenames, zero code changes. Placeholder "vector" marks ship now
(`generate_voxel.py`'s `generate_impact_mark()`), verified by real capture:
metal before/after (`auto_2026-07-30_16-30-54.png` /
`auto_2026-07-30_16-29-41.png`) and concrete after
(`auto_2026-07-30_16-31-26.png`). Glass added as a 5th wall material,
DESTROYED-only by design (*"não vai ter dented; é buraco feito, ou não
feito"*), registered but not yet wired into a bench row. *Original text kept
below.*

Metal denting as originally described is forbidden by inviolable Rule 8:
sliding a hit voxel back half a width has no sub-tile offset to do it with,
since voxels reach the tilemap only through `set_cell()` and `TileMapLayer`'s
per-cell transforms are flip/transpose only. Two candidate routes were on
record, neither prototyped: **(a)** bake "dented" atlas variants and select
them as a damage state, the way `CRACKED` already is — deformation becomes
art, not geometry (the agent's original proposal); **(b)** *"substituir um
voxel por 'meio' voxel, on the fly, e ficar realmente 'amassado'"* — the
Director's own idea, swapping the hit cell to a distinct half-height tile
through `set_cell()`.

**S3. ✅ CLOSED 2026-07-30.** Face-local soot is ratified, and cheaper than the
storage question below implied: *"Como a gente está trabalhando com shades,
acredito que o custo de memória é pequeno, e pode ser reconstruído rapidamente
baseado nos voxels ausentes na cena."* Soot does not need its own persistent
per-face store — it can be **derived at render/relight time from which
neighbouring voxels are already absent**, the same way `VoxelLightField`'s
per-face buckets are computed rather than stored per instance. VL-PERSIST
already knows which voxels are missing; this reads that, it does not add a
second dataset. *Original text kept below.*

**Shipped same day, later in the session, as `DESTRUCTION_MASTER_PLAN.md`
D24**: `Voxel.soot_ring` deleted; `BlastCalculator.derive_soot_rings()`
replaces `compute_soot_rings()`, writing into a caller-supplied snapshot
instead of mutating the Voxel; `room._build_soot_snapshot()` derives it fresh
for the whole map every repaint. This also folded grenade soot into the same
mechanism (`DESTRUCTION_MASTER_PLAN.md` §7 item 5), so the "no rings"
face-local-only carve-out this section's D17 originally described no longer
exists as a separate case — firearm soot now reuses the identical up-to-3-ring
BFS a blast uses, just naturally shallow because an isolated hole has nothing
further out that is also absent.

`soot_ring` today is **per voxel** — the BFS marks whole voxels. D17 wants
**per face**. The good news is `VoxelLightField` already works in faces (12
directional brightness buckets per face), so the rendering side can express it;
the storage does not exist yet. *(Closed by FACE-SOOT-01, 2026-08-01 — per-face
storage shipped, see `DESTRUCTION_MASTER_PLAN.md`'s D24 ledger entry.)*

**Extended further by D33-SOOT-01 (2026-08-03).** D17's "a bullet marks its
impact; it does not blacken the wall" held exactly, until the Director found
the edge it didn't cover: a DENTED/CRACKED voxel that never happens to sit
next to an actual hole got NO soot at all — not faint, not local, none —
because the BFS above only ever seeds from `DESTROYED` voxels. Measured:
pistol/metal, pistol/stone and shotgun/metal structurally never cross
`PUNCH_DESTROY_MIN` given `RESISTANCE`'s current values, so those
combinations never produced a hole to seed from, regardless of weapon.
`BlastCalculator.apply_self_soot()` adds one faint, non-propagating ring
directly on the struck face — still true to "does not blacken the wall" (no
spreading to neighbours, ever), just no longer leaves the mark itself looking
pristine.

**S4. ✅ CLOSED 2026-07-30 — deferred, not designed here.** Noise stays owned by
the noise system (D8) and is explicitly secondary at this point: once a firearm
fires, stealth is already blown — the agent eats the alert-meter cost and has
to find a way out alive, possibly abandoning the objective. *"queremos que 80%
do tempo o jogo seja com stealth, armas não letais, dardo tranquilizante,
distrações, etc etc. Isso não causa destruição."* The silenced-vs-not catalog
axis is real future work — *"a questão do ruído vai ser bem definida"* — just
not now. Confirmed alongside it: **`NONE`-delivery (non-lethal) weapons never
cause destruction.** *Original text kept below.*

A shot is the loudest thing an agent can do. `docs/systems/noise.md` already has
an intensity table (EMP sits at 0.90) and the retired design doc specced
silenced pistols and rifles. Silenced vs. unsilenced is plausibly the most
important tactical axis the arsenal has, and D8's boundary says the effect
belongs to the noise system — but the *catalog entry* for it belongs here.

**S5. ✅ CLOSED 2026-07-30.** No projectile object exists to "stop" — passing
through a first target into a second, or through a target into the wall behind
it, is a **dice/algorithm outcome** (excess force vs. the target's armour and
resistance), never a physical continuation. And directly: **a shot that breaks
both slices inward (D16) does not carry enough force to do anything in the room
beyond** — *"Um tiro que quebra as duas fatias não tem força pra fazer nada no
próximo cômodo."* It stops there, light-hole included. *Original text kept
below.*

Does it pass through a target it hits — a penetrating sniper round could take
two aligned enemies. And once it breaks inward through both slices (D16), is
that a light hole only, or can the next round travel into the room beyond?

**S6. ✅ CLOSED 2026-07-30 — also closes §7b's item 3 below (same question).**
Intervening geometry is not a separate hard-block-or-modifier check on the miss
path, because it never gets that far: *"geometria no caminho supostamente não
existe, porque se o player não tiver line of sight ele não tem como escolher
atirar."* Line-of-sight gates whether "shoot" is even offered as a menu action
in the first place (D25); there is nothing left to stop mid-flight, because per
D21 there is no projectile in flight to begin with. *Original text kept below.*

A wall between agent and enemy should stop the shot; a railing should not.
`flood_gu_cone()` currently reuses `blocked_edges`, which is the **movement**
gate — §7 #3 below already flagged that a bullet and a footstep need not agree.

**S7. ✅ CLOSED 2026-07-30 — see D25.** Origin and target are now defined: any
actor (agent, enemy, turret) for either end, selected via the contextual menu,
never by free aim. D15's 360° trajectory and D18's chest height now have two
real points to run against.

**S8. Deferred, not closed — 2026-07-30.** The hit/damage half of D12 stays
unfixtured on purpose: *"O acerto vai ser feito depois, quando a gente tiver
trabalhando nos atores. Por enquanto queremos fechar só a destruição do
cenário."* This wave's scope is the destruction/miss path only; a target dummy
for the hit path belongs to the Actor/Combat wave. *Original text kept below.*

The bench only exercises the MISS path. It fires at a wall with no enemy
present, so the hit/damage half of D12 has no fixture at all. That half needs
its own target dummy before it can be verified rather than reasoned about.

**S10. ✅ ANSWERED same day — see D24, and `DESTRUCTION_MASTER_PLAN` §7 q0 for
the mechanism.** Destruction rewinds with the segment, holes included; state
commits only at a checkpoint step or on leaving the segment. *Original question
kept below.*

Does a checkpoint restore undo destruction? *(New, raised by D23's
retirement.)* The game has no deliberate save; it runs in short
infiltration waves over a set of segments, with checkpoints so a failure does not
always send you back to a segment's start. Nothing has ever asked what the world
looks like after a checkpoint restore. VL-PERSIST records damage per voxel in
base coordinates — enough to survive a perspective rotation, not enough to roll a
wall back to intact, because nothing snapshots it. Two coherent answers
(destruction is checkpoint-scoped and needs snapshot/restore, or it is permanent
for the whole segment run) and they cost very different amounts if chosen late.
**Belongs to `DESTRUCTION_MASTER_PLAN`, not here** — the arsenal only surfaced
it.

**S8 update, 2026-08-13 — still open, but now scheduled rather than parked.**
The hit path's missing fixture is the character itself: D30 defers W-PRECOOK for
exactly this reason, and the ACTOR living-beings track is what supplies it. S8
closes when a real actor can be shot at, not when a dummy is bolted onto the
bench.

**S9. Deferred to the COMBAT wave — 2026-07-30.** Maximum range, AP cost and
shots per turn, ammunition, what counts as "environment interativo", and
whether hitting an actor produces voxel damage on it are explicitly
*"vamos trabalhar depois em COMBATE"* — out of scope for the current
destruction-focused wave. *Original text kept below.* **2026-08-13:** the
Director restated the same boundary against aim mode — *"Vamos definir isso
melhor depois em COMBATE"* — so §5c's flow is deliberately number-free, and §7c
below collects what COMBAT now has to answer.

Maximum range at which a projectile still damages a wall ("distância
razoável"); AP cost and shots per turn (`docs/systems/movement.md` has the
table); ammunition; what counts as "environment interativo"; and whether
hitting an actor produces voxel damage on it (`ACTOR_MASTER_PLAN` D5/D6 has a
deferred progressive-damage model waiting).

### 7c. Raised against aim mode (2026-08-13) — for the COMBAT wave

Written down at the point of ambiguity rather than guessed. None of these block
writing §5c; all of them block *building* it.

**Q1. ✅ CLOSED 2026-08-13 — see D37.** Neither of the three readings below: the
loadout is **not restricted at all** for now. The agent carries the whole
arsenal — firearms, explosives, tranquilizer darts — and §10.2's one-weapon rule
is superseded as a live constraint. Restricting access stays available as a
design lever, undecided. The concrete consequence is that D31's number keys must
be a selection surface over an **open, growing set**, not three fixed slots.
*Original text kept below.*

Three weapon slots vs. one weapon per mission. D31 gives the agent rifle,
pistol and shotgun on keys 1/2/3. `DESIGN_MASTER_PLAN` §10.2 (Class 2 — Weapon)
has the agent pick **one** weapon before a mission, as one of three loadout
decisions. These are not compatible as written. Three readings, and they cost
different things: (a) the slots are a **test/dev affordance** so all three
delivery shapes can be exercised on one agent — nothing in the design changes;
(b) the loadout **grows to three slots** — a real design change to §10.2, and it
weakens the "three decisions, deep to master" framing; (c) the slots are
**situational pickups** — you carry what you found, which fits the Freelance
escalation model. **Not decided here.** Reading (a) is what the rest of this
document assumes, because it is the only one that changes no ratified design.

**Q2. ✅ CLOSED 2026-08-13 — see D38.** Not a cap: six visible enemies means six
cyclable targets. The question was posed as bounded-vs-unbounded pre-production
and that framing was wrong — D33 pre-resolves only the *current* target, so peak
cost is one plan at any candidate count. The real consequences are (a) cycling
must be a genuine list traversal, no fixed-width target UI, and (b) rapid
cycling is a cancellation problem, not a budget one. *Original text kept below.*

Is "2 or 3 targets" a cap or an observation? The pre-production argument
in §0/D33 rests on the candidate set being small and bounded. If 2–3 is simply
what a room usually contains, a corridor with seven visible guards makes the
bound evaporate. If it is a hard cap (only the N nearest/most-relevant enemies
are targetable), the bound is real and the pre-production budget is
`N × one plan`. **This one has teeth** — it is the difference between a bounded
and an unbounded pre-production problem.

**Q3. What single number does the shotgun show?** *(Answered in §5d, point 5, ruled 2026-12-27: the damage to expect, not a chance.)* D32 shows "the hit percentage"
per target; D14/D27/D35 make a shotgun N independent rolls. So a shotgun's
displayed percentage is one of: chance at least one pellet connects, expected
pellets on target, or chance of some threshold damage. Each teaches the player
something different about the weapon, and the first is nearly always a
misleadingly high number.

**Q4. Which enemies are candidates at all?** "Nearest" (D33) presupposes a
candidate set. Visible-to-the-agent is the obvious answer and matches the
detection/occlusion systems already built, but shooting at a guard you *heard*
and cannot see is a coherent tactical option this project has the machinery for.
Also unanswered: whether non-actor targets (interactive objects, S9's
"environment interativo") ever enter the same cycle.

**Q5. Does entering aim mode cost anything, and is cycling free?** If aim mode
costs AP, opening it to read percentages and backing out is a real decision; if
it is free, it is an information window and the player will always open it.
Related: whether cancelling after cycling to a second target has any cost at all.

**Q6. Does aim mode exist for guards too?** *(The guards fire through the Agent's own path since 2026-12-20, `ENEMIES` §12.21; when they do is §5d's points 8 to 12, ruled 2026-12-27, not built.)* Every ratified piece of this
(D25's "origin is whichever actor is shooting") is symmetric between the agent
and an enemy. Guards firing at the agent presumably resolve through the same
hit/miss/backdrop pipeline with no UI at all — worth confirming, because if so
the pre-production question comes back on the enemy turn, where there is no
aiming window to hide it in.

### 7b. Pre-existing

1. **✅ CLOSED 2026-07-30.** `BombDef` stays separate, not migrated into
   `WeaponDef`: *"Bomba pode ficar numa outra categoria porque vai precisar de
   outra interface, com o sistema de jogar de uma GU pra outra."* A thrown
   explosive needs a GU-to-GU throw/targeting interface a stationary or
   menu-aimed weapon does not, so unifying the schema now would blur two
   different interaction models. *Original text kept below.*

   Does `BombDef` migrate into `WeaponDef`, or stay as the RADIAL
   specialisation? Migrating means one schema and one registry, at the cost of
   touching the one weapon that currently works. Keeping both means a
   `frag_grenade` is not a "weapon" in the data model, which will read as a wart
   the first time inventory needs one list.
2. **Leaning voxels, pending a real test — 2026-07-30, not fully closed.**
   *"Não sei, temos que testar, mas acho que vai acabar sendo voxels, pra ter
   mais precisão."* Recorded as the working hypothesis `LINE`'s first cut
   should build against, to be confirmed once penetration is actually measured
   against a wall — not ratified as a final answer. *Original text kept below.*

   Is a `LINE` weapon's penetration measured in voxels or in GUs? Voxels (8 per
   GU per axis) is the resolution destruction actually works at and is what
   makes "one voxel per pistol shot" expressible at all — but every existing
   falloff table is per-GU. The two do not obviously want the same step unit.
3. **✅ CLOSED 2026-07-30 — see S7a's S6 above, same question, closed there.**
   Line-of-sight gates whether "shoot" is offered at all; there is no separate
   hard-block-vs-modifier check because there is no projectile in flight to
   stop (D21, D25).
4. **✅ CLOSED 2026-07-30 — for the shot-resolution half.** A weapon's aim
   facing is the GU(origin)→GU(target) vector itself (D25), not a
   rendering-precision concept: *"o facing é de GU (ponto de origem) pra GU
   (alvo), não sendo necessário precisão milimétrica porque [...] o tiro não
   percorre a trajetória de maneira física, mas sim teórica."* Whether this
   becomes the SAME concept as an actor's gameplay facing (`_snap_to_8dir`) for
   other purposes (movement, idle orientation, held-weapon rendering) is still
   open — only the aim-math half is answered. *Original text kept below.*

   Where does a weapon's facing come from once an actor holds one? D4 gave
   props a facing; actors already have `_snap_to_8dir` for gameplay facing.
   Whether these become one concept or stay two is undecided, and Part 0's props
   are explicitly temporary — *"no gameplay real serão empunhadas por algum
   ator"*.
5. **Deliberately left as derived, not measured — reaffirmed 2026-07-30.** Only
   NE is exercised by the bench today; SE/SW/NW still come from the measured
   −90° step rather than their own capture. Director's call after review:
   trust the derivation, and confirm each direction by capture the first time
   it is actually used in gameplay (D5's method), rather than spending time
   verifying all three now.
6. **Left alone, unchanged — reaffirmed 2026-07-30.** `GrenadeProp.YAW_BY_DIRECTION`
   is probably wrong in E/W too (D5), and nothing visible depends on it, since a
   spinning grenade has no readable orientation. Director's call: leave it until
   the thrown-grenade work ever gives a grenade a readable orientation, don't
   spend time on it now.

6. **The origin of a shot and a throw when the actor is not on the floor plane (2026-10-18, planned).** Actors now rest on what is under their feet (`ROOF_MASTER_PLAN` v0.52: a pit's bed, a crater, a crust plate, quicksand), but `Agent.throw_origin()` / `muzzle_origin()` are a 2D head offset above the floor plane, so an agent in a pit still fires and throws from floor height. To build with the combat wave: the anchor from the figure's real height (`ActorMesh3D`'s position), and what a shot out of a pit can reach (its rim as cover). Also in `MOVEMENT_MASTER_PLAN` §7a item 4.
