# INFILTRAITOR — Documentation Index

> Turn-based stealth tactics. Isometric voxels, Godot 4.7, GDScript, mobile-first. The board is drawn in Godot 3D over a packed voxel store; the 2D board was deleted on 2026-09-25.
>
> **One line a document (rewritten 2026-12-29):** what a plan holds and where its work stands is in its own header, never repeated here. The long index that was here: `git show e552ddcc:docs/README.md`.
>
> **Renamed:** `VoxelRenderer` is **`VoxelBoard`** and its `render*()` methods are `register_*()`; older records keep the old names (`DIRECTION_GLOSSARY` §10 maps every retired name).

**Every file listed here exists.** A dead link is a bug: fix it or delete the line.

---

## Start here

| Document | What it is |
|---|---|
| [`CLAUDE.md`](../CLAUDE.md) | The standing instructions: the rules in force and the map of what to read before changing a system |
| [Rules record](technical/RULES_RECORD.md) | Why each of those rules exists, and what it cost |
| [Game vision](vision/game_vision.md) · [Design philosophy](vision/design_philosophy.md) · [Pillars](vision/pillars.md) | What the game is and why |
| [Design master plan](DESIGN_MASTER_PLAN.md) | **Every ratified mechanic**, built or not. Read before designing anything gameplay-facing |
| [Architecture](ARCHITECTURE.md) | How the engine is put together (§0 is the live picture; §2–§14 are July 2026) |
| [Current state](production/current_state.md) | Where the project stands |

## The canon — read before touching the render

| Document | Owns |
|---|---|
| [DIRECTION_GLOSSARY](DIRECTION_GLOSSARY.md) | The compass, the two coordinate planes, **§10 banned and renamed terms** |
| [VOXEL_MASTER_PLAN](technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md) | The voxel geometry: slices, edges, junctions, coordinate maths |
| [ART_SPECIFICATIONS](../ASSETS/ART_SPECIFICATIONS.md) | What art must conform to: density, facades, roofs, props, §7 damage decals |
| [MAPFILE_REFERENCE](technical/MAPFILE_REFERENCE.md) | The `.map.json` schema |
| [QUICK_REFERENCE](../tools/persistent/QUICK_REFERENCE.md) | Grid, screen coordinates, voxel constants |

---

## Live plans

Read the plan's own header before proposing anything in its territory.

| Plan | Territory |
|---|---|
| [ACTOR](../PROMPTS/PLANNING/ACTOR_MASTER_PLAN.md) | The decisions about characters (the register D1–D108) |
| [CHARACTER](../PROMPTS/PLANNING/CHARACTER_MASTER_PLAN.md) | The two Agents: model, rig, dress, texture |
| [MOVEMENT](../PROMPTS/PLANNING/MOVEMENT_MASTER_PLAN.md) | How they move: the animation bank, the poses, weapons in hand, cover, throws |
| [ENEMIES](../PROMPTS/PLANNING/ENEMIES_MASTER_PLAN.md) | Every model of the four factions and what the guards do with it; open task: [12.21](../PROMPTS/ENEMIES-12.21_GUARDS_FIRE_LIKE_THE_AGENT.md) |
| [ITEMS](../PROMPTS/PLANNING/ITEMS_MASTER_PLAN.md) | Everything carried, wielded, thrown or placed |
| [WEAPON](../PROMPTS/PLANNING/WEAPON_MASTER_PLAN.md) | The arsenal, and what each weapon emits |
| [INTERFACE](../PROMPTS/PLANNING/INTERFACE_MASTER_PLAN.md) | Input, panels, the HUD's facade, menus |
| [ROOF](../PROMPTS/PLANNING/ROOF_MASTER_PLAN.md) | Destroyed roofs, cloth and cardboard sheets, what falls without support |
| [SURFACES](../PROMPTS/PLANNING/SURFACES_MASTER_PLAN.md) | Floors and floor marks; the inventory is the [catalogue](systems/SURFACES_CATALOG.md) |
| [PROPS_TIER4](../PROMPTS/PLANNING/PROPS_TIER4_PLAN.md) | Prop materials, the breaking into voxels, the pile |
| [PROP_PIPELINE](../PROMPTS/PLANNING/PROP_PIPELINE_PLAN.md) | Drop-in models: slots, the validator, `.vox`, `.iprop` |
| [VOXEL_LIGHT](../PROMPTS/PLANNING/VOXEL_LIGHT_MASTER_PLAN.md) | Light on the voxels' faces; the light engine waits for its milestone |
| [PERFORMANCE_BUDGET](../PROMPTS/PLANNING/PERFORMANCE_BUDGET_MASTER_PLAN.md) | The memory and time a segment has to fit |
| [DEVICE_DIAGNOSTICS](../PROMPTS/PLANNING/DEVICE_DIAGNOSTICS_MASTER_PLAN.md) | Measuring on the handset, and every number measured |
| [CAPTURE_RAILS](../PROMPTS/PLANNING/CAPTURE_RAILS_MASTER_PLAN.md) | Captures, and the anchors of a map |
| [HERITAGE_AND_LOOSE_ENDS](../PROMPTS/PLANNING/HERITAGE_AND_LOOSE_ENDS_PLAN.md) | What the 2D-to-3D transition left (W4, W5, T4 open) |
| [COSMETICS](../PROMPTS/PLANNING/COSMETICS_MASTER_PLAN.md) | Owned items, the factions' weekly war, the world map. Planning only |
| [LAUNCH](../PROMPTS/PLANNING/LAUNCH_MASTER_PLAN.md) | What ships around the game. Notes only |
| [Guard AI](systems/AI_MASTER_PLAN.md) · [Lighting](systems/LIGHT_MASTER_PLAN.md) · [Maps](systems/MAP_MASTER_PLAN.md) | The three systems whose plans live in `docs/systems/` |
| [MODEL_INVENTORY](systems/MODEL_INVENTORY.md) | Every model the campaign needs |

## Closed plans (archive, `PROMPTS/DONE/`)

Their headers say what stays canon and where each open item went. **The closed blocks of four LIVE plans** are there too, word for word (2026-12-29): [`MOVEMENT_LOG`](../PROMPTS/DONE/MOVEMENT_LOG_TO_2026-12-25.md),
[`INTERFACE_LOG`](../PROMPTS/DONE/INTERFACE_LOG_TO_2026-11-30.md), [`ACTOR_LOG`](../PROMPTS/DONE/ACTOR_LOG_TO_2026-11-05.md), [`DEVICE_DIAGNOSTICS_LOG`](../PROMPTS/DONE/DEVICE_DIAGNOSTICS_LOG_TO_2026-10-08.md).

| Plan | What it settled |
|---|---|
| [RENDER3D](../PROMPTS/DONE/RENDER3D_MASTER_PLAN.md) | The board in 3D, the packed store, live actors, a turn of the camera only |
| [MATERIALS](../PROMPTS/DONE/MATERIALS_MASTER_PLAN.md) · [GLASS](../PROMPTS/DONE/GLASS_MASTER_PLAN.md) · [BURN_THROUGH](../PROMPTS/DONE/BURN_THROUGH_MASTER_PLAN.md) | How a material burns, breaches, cracks, is seen through and flows |
| [DESTRUCTION](../PROMPTS/DONE/DESTRUCTION_MASTER_PLAN.md) · [PREDICTION](../PROMPTS/DONE/PREDICTION_MASTER_PLAN.md) | What breaks, who writes it, and simulating it without committing |
| [EXPLOSION_REBUILD](../PROMPTS/DONE/EXPLOSION_REBUILD_MASTER_PLAN.md) · [TARGETING](../PROMPTS/DONE/TARGETING_MASTER_PLAN.md) · [DETONATION_PRESENTATION](../PROMPTS/DONE/DETONATION_PRESENTATION_MASTER_PLAN.md) · [FIRE_REBUILD](../PROMPTS/DONE/FIRE_REBUILD_MASTER_PLAN.md) | The grenade: aim, blast, choreography, fire |
| [SOOT](../PROMPTS/DONE/SOOT_MASTER_PLAN.md) · [SOOT_STORAGE](../PROMPTS/DONE/SOOT_STORAGE_REFORM.md) | One soot for blasts and shots |
| [OCCLUSION](../PROMPTS/DONE/OCCLUSION_MASTER_PLAN.md) · [RENDER_ORDER](../PROMPTS/DONE/RENDER_ORDER_MASTER_PLAN.md) | Seeing the Agent behind a wall; depth on the old 2D board |
| [PERFORMANCE](../PROMPTS/DONE/PERFORMANCE_MASTER_PLAN.md) · [DETONATION_PERFORMANCE](../PROMPTS/DONE/DETONATION_PERFORMANCE_MASTER_PLAN.md) · [ENGINE_PERFORMANCE_REVIEW](../PROMPTS/DONE/ENGINE_PERFORMANCE_REVIEW.md) | The cost of the first engine, and the lessons that stay |
| [TOP_TEXTURE](../PROMPTS/DONE/TOP_TEXTURE_MASTER_PLAN.md) · [ASSET_TREE_REFORM](../PROMPTS/DONE/ASSET_TREE_REFORM.md) | Textured floors, roofs and interiors; one folder per material |

The rest of `PROMPTS/DONE/` is the delivered art orders, the closed prompts and studies, and the session records (`RESUMO_SESSAO_<date>_*.md`); the newest records are at the root of `PROMPTS/`.

---

## Systems (reference)

[Perception](systems/perception.md) · [Lighting](systems/lighting.md) and its [runtime pipeline](systems/lighting_runtime_pipeline.md) · [Noise](systems/noise.md) · [Movement and turns](systems/movement.md) · [Stealth](systems/stealth.md) · [Enemy AI](systems/ai.md) ·
[Occlusion semantics](systems/occlusion.md) (what blocks light, sight and sound, not the view of the Agent)

⚠️ Written in June and July 2026 and checked against the code on 2026-10-02: each file's banner says what is built and what is specification.

## Production

- [Current state](production/current_state.md) · [Milestones](production/milestones.md) · [Roadmap](production/roadmap.md) · [Technical debt](production/technical_debt.md) · [the folder's own index](production/README.md)
- [METHODOLOGY](production/METHODOLOGY.md): phases, milestones and their names, where each kind of document lives
- Retrospectives: [the first eight weeks](production/RETROSPECTIVE_2026-07.md) · [weeks 9 to 21](production/RETROSPECTIVE_2026-10.md)
- [measurements/](measurements/): raw device and desktop logs, and the reports of 2026-10-07 and 2026-10-09

## Technical and how-to

- [Repository structure](technical/repo_structure.md) · [Developer setup](technical/developer_setup.md) · [Input](technical/INPUT_REFERENCE.md) · [Localization](technical/LOCALIZATION_REFERENCE.md)
- [Recording the game on the handset](pipelines/device_video_recording.md) · [Phone testing](../tools/persistent/MobileTesting.md) · [Android export, first-time setup](../EXPORT_ANDROID.md)
- [A thug from Tripo to the game](pipelines/enemy_thug_pipeline.md) · [An enemy's face](pipelines/enemy_face_workflow.md) · [The coat's keys on a timeline](pipelines/timeline_coat_keys.md)
- [Lighting authoring](pipelines/lighting_authoring_pipeline.md) · [Asset pipeline](../tools/persistent/ASSET_PIPELINE_QUICK_REFERENCE.md) · [Tools](../tools/README.md) · [CODEMAP](../tools/persistent/CODEMAP.md) (generated)
- [Models: folders and paths](../ASSETS/MODELS/README.md) · [The animation catalogue](../ASSETS/ANIMATIONS/bank/CATALOG.md) (generated) · Attribution: [photographs](PHOTO_SOURCES.md), [prop models](../props/MODEL_SOURCES.md)

## Audits

- [Code and heritage, 2026-11-10](../PROMPTS/AUDITS/CODE_AND_HERITAGE_2026-11-10.md) · [Loose ends of the whole code, 2026-11-04](../PROMPTS/AUDITS/LOOSE_ENDS_2026-11-04.md) · [The story, 2026-11-10](../PROMPTS/AUDITS/STORY_AUDIT_2026-11-10.md) (ratified as `DESIGN` §2.8)
- Closed cases: [glass's olive cast](../PROMPTS/AUDITS/GLASS_OLIVE_CAST_2026-09-06.md) · [the roof bake's leak](../PROMPTS/AUDITS/ROOF_BAKE_LEAK_2026-08-17.md) · [the shotgun's stutter](../PROMPTS/AUDITS/SHOT_SOOT_PERF_2026-09-22.md)

## History (`docs/history/`) — kept as written, never edited

| Document | What it records |
|---|---|
| [design-concepts/](history/design-concepts/) | The concept documents of June 2026; their design was recovered into the Design master plan |
| [CURRENT_STATE_TO_2026-11-11](history/CURRENT_STATE_TO_2026-11-11.md) · [README_STATUS_2026-06](history/README_STATUS_2026-06.md) · [TECHNICAL_DEBT_TO_2026-08](history/TECHNICAL_DEBT_TO_2026-08.md) | Older status pages |
| [ARCHITECTURE_PRE_R3D](history/ARCHITECTURE_PRE_R3D_2026-09-25.md) · [BAKE_SYSTEM_REFERENCE](history/BAKE_SYSTEM_REFERENCE.md) · [TEXTURE_CATALOG](history/TEXTURE_CATALOG.md) · [TILE_ANATOMY](history/TILE_ANATOMY.md) · [rendering](history/rendering.md) | The 2D board and its bake |
| [ASSET_MAP](history/ASSET_MAP.md) · [repo_structure_2026-07-12](history/repo_structure_2026-07-12.md) | The assets and the folders of the summer |
| [character_bake_pipeline](history/character_bake_pipeline.md) · [ENEMY_WHITE_READY](history/ENEMY_WHITE_READY.md) · [MOVEMENT_BRIEF_v0.1](history/MOVEMENT_BRIEF_v0.1_2026-08-16.md) | The characters before Tripo |
| [SOLO_MODE_CONTEXT](history/SOLO_MODE_CONTEXT.md) · [OPERATOR_CONTEXT](history/OPERATOR_CONTEXT.md) · [OVERLORD_CONTEXT](history/OVERLORD_CONTEXT.md) | The instructions before `CLAUDE.md` (retired 2026-07-27): philosophy and delegation. Where they disagree with `CLAUDE.md`, it is the later ruling |

Older still, and deleted on purpose on 2026-07-12: `git show <sha>:docs/history/<file>` recovers any of it.
