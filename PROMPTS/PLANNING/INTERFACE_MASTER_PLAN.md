# INTERFACE_MASTER_PLAN
## Input Modularization, Panel Foundation & Menu-Ready Architecture — v1.3

> ✅ **2026-12-28 — THE AGENT HAS A MENU OF HIS OWN (Part 5).** Director: *"Eu proponho que a gente crie um menu contextual no proprio agente, que permita escolher coisas tipo 'espiar' e outras atividades que já existem como lançar granadas."* A click or a tap on him lists what he can do where he is; every row makes the call its key makes, and the action bar will show the same list. With it a phone can choose a weapon and an enemy for the first time.

> ⏭️ **2026-12-26 (later) — THE CARD STANDS IN THE MIDDLE OF THE SCREEN, the board dark round it, and one card tells the whole of STEALTH MODE (Part 8).** Director: *"A carta pode ficar no centro da tela, e a gente da uma escurecida ao redor. Depois vamos fazer alguma moldura mais estilizada. Pode colocar só 'STEALTH MODE' no título: vamos unificar mais de uma ação na mesma carta."* A more stylised frame joins what the INTERFACE milestone owes.

> ✅ **2026-12-26 — THE EVENT CARD IS BUILT for the change of dress (Part 8).** The Director's idea of 2026-12-25, ruled the next day: *"Sim pode incluir a carta. Na milestone de INTERFACE vamos lapidar o visual das cartas e colocar os efeitos."* It comes out of the Agent, covers him while he changes, plays a slow picture of him pushing the coat into the pack, and leaves upward. **Owed by the INTERFACE milestone:** its finish, its effects, its sound, and the cards of a new weapon, an item and a reward. Not measured on the Moto.

> ✅ **2026-11-30 — AIM-DOME-3D ADOPTED (Director: *"Sim, adotar"*): the 3D dome IS the grenade aim dome. The five passes that drew over everything, the shrapnel rays (T-FRAG) and every variation were retired (*"Vamos refinar o efeito na fase de polish. Deixa um lembrete lá. Por enquanto pode remover todas as variações"*: the reminder is POLISH-01's, `docs/production/milestones.md`; the last commit with every variation behind dev flags is `fcaab708`).** One look: LED crosses on the sphere with the strong glow and the curtain running up, the lat/long grid, a light at the impact on the faces inside, the walls' section grid on the wall's own face. Gone: the dev flags `AIM_DOME_3D`, `_TONE`, `_MOTION`, `_FLOW`, `_GRID`, `_PATTERN`, `_DRIFT`, `_GLOW`, `_RAYS`; the shaders `aim_dome3d_volume` / `_floor` / `_patch` / `_rim` / `_grid`; `ShrapnelPreviewOverlay` (its rays; the flood that fed them still feeds the dev footprint); the overlay's patch builder and floor disc. `AIM_DOME_LAYERS`, the cost ablation, stays. **The first aim's hitch is gone:** the dome's shaders are drawn at the map's load (`AimBubbleOverlay._warm`, `Board3DLive.warm_aim_dome`: three frames, the shell a kilometre under the board inside a box that defeats the culling, every chunk and prop mesh with its twin, the tint off). **Moto g04s** (`aim_dome_scenario.py`, a warm boot first): aiming 24.0 ms (the old dome's 23.8; round 5's 25.0), no aim 18.0-18.1; the first aim's worst frame 79-82 ms against 75 with no dome (158-171 before the warm-up); PSS at rest +~20 MiB (the dome's shaders resident from the load), aiming the same as with no dome; the first probe window after the load 71-73 ms worst against 66-68. **The board at rest is pixel-identical to before the dome work:** `verify.py look` 0 px strict against the baseline of `251314b6` (PLAYGROUND and SEG_TYPICAL, loaded and turned E). Open, in POLISH-01: the ghost reads faint with the strong glow; guards, soft sheets and prop fragments inside the bubble take no tint; the throw arc is still 2D (`HERITAGE_AND_LOOSE_ENDS_PLAN` T2 W5).

> 🧪 **2026-11-29 (round 6) — AIM-DOME-3D: the Director ran it in the game (round 3's glow, GLOW 0) and found the effect hard to see (*"o efeito do brilho quase não dá pra ver. Queria mais diferença entre o brilho e o opaco e um movimento mais intenso"*). New default `AIM_DOME_GLOW` 3, "strong":** an unlit LED all but gone (`led_floor` 0.04, `led_dim` 0.35), a lit one hot and fully opaque (`led_bright` 2.4, `shell_alpha` 1.0, `led_curve` 2.0 over `led_full` 0.5), deep narrow bands (`curtain_low` 0.05 .. `curtain_high` 2.2, `curtain_sharp` 2.0) running 1.6x faster (`curtain_speed`, new). Mid-shell an LED's opacity now runs ~0.04 → 1.0 as a band passes (round 3's: 0.25 → 0.65). Presets 0-2 stay selectable. Video `temp/aim_dome/r6_strong_ab.mp4`. The cost is unchanged in kind (the same work, other constants): not re-measured. **The Director ran it in the game: *"Ficou bom"* — the strong glow is picked.** **Memory and the first aim, Moto g04s** (round 5's build, `aim_dome_scenario.py`): PSS while aiming 783 / 790 MiB with the 3D dome against 773 with no dome and 771 with the old one, so +12 to +17 MiB (a run's first boot after an install reads 50-90 MiB higher: 832, 819, 860, the shader cache being built; never compare one). ⚠️ **The first aim of a session hitches:** the worst frame of the probe window where the aim opens is 158-171 ms with the 3D dome against 80-85 with no dome or the old one, the new shaders (the dome twins, the shell, the ghost) compiling on first use. Above the frame budget's worst non-flash frame (81 ms, `PERFORMANCE_BUDGET`): warm them at the map's load before the 3D dome becomes the default.

> 🧪 **2026-11-29 (round 5) — AIM-DOME-3D optimised (Director: *"vamos otimizar o máximo possível"*), sparser LEDs, the brightness of the motion as presets, and the 2D dome's wall grid kept. Moto g04s: aiming 25.0 ms against the old dome's 23.8 (+1.2, was +3.9); with the aim closed the flag costs nothing (18.0 against 18.1; was +0.3).** (1) **The tint lives in a TWIN of each board material** (`BoardLook.dome_shader`, `Board3DLive._dome_twin`), drawn only by the chunks the dome reaches and only while the aim is open (`_dome_chunks`, `_apply_chunk_materials`, beside the cutaway's swap); the prop meshes swap their shader to its twin the same way. Round 4 compiled it into every board shader behind a uniform `if`: with the wall grid added that cost 3.0 ms with the aim CLOSED (18.4 → 21.4), the Mali's price for an untaken branch. With the twins, the flag on and the aim closed draws the same pixels as the flag off (the take's frames 0-19). The twins read the board's own `v_world` / `v_normal` (no matrix products per pixel; the props keep the generic call). (2) **The shell draws the lat/long grid in its own pass** (both faces; the grid's pass is gone) and decides first whether a pixel draws anything (its LED's glyph, a grid line): only those ask the walls and compute the curtain. The LED's pixel comes from two flat rows of the orthographic camera's affine map, not three matrix products per pixel, and the latitude and longitude are shared. Shell + grid 7.1 → 4.0 ms. (3) **The walls' section grid** (*"queremos manter o grid vertical do domo 2D que cobre as paredes"*) is in the world layer: a vertical BOARD face that looks at the heart, `wall_grid_step_gu` apart from the dome's centre and floor; props take the tint, not the grid (it marks what cuts the dome). **His view N / S difference was the 2D patch's x-ray:** the patch IS on the face toward the blast (PLAYGROUND's brick blocks, the y = 2.5 face, its base 1.5 GU in front of the centre, not the 2.5 of the far face), but drawn over everything; from view S the 2-storey block stands between the camera and that face, so the grid read as painted on the near face. On the face itself, the block hides it in view S as it hides the face. (4) LEDs sparser (`led_spacing_gu` 0.13, was 0.09); their brightness as presets for his blind pick, `AIM_DOME_GLOW` 0 round 3's levels, 1 bands (a dim field that bright bands sweep up), 2 even (a steady glow, a soft ripple), `temp/aim_dome/r5_glow_blind.mp4`. (5) The wall loop takes one reciprocal per axis instead of a division per wall; the old dome (flag off) is byte-identical to its round-1 film (384 of 384 frames). **Moto layers** over an aim with no dome (18.2): shell + grid 4.0, world tint 2.3, ghost and overlap ~0.5. The `v_world` step came after the measurement (below the 5 % bar: it only removes work). **Open:** his pick of the glow; his word on adopting the dome as the default and retiring the five passes; the first block's gaps (guards and soft sheets untinted, the arc still 2D). Levers left, unbuilt: half precision in the shell's lattice math, the angles carried by the mesh instead of `asin` / `atan`, the grid on the front faces only (a look change).

> 📏 **2026-11-29 (later) — AIM-DOME-3D on the Moto g04s: while aiming, the 3D dome costs 3.9 ms more than the old one (28.3 against 24.4 ms/frame, uncapped); with no aim open, the world tint compiled into the board costs 0.3 ms (18.4 against 18.1).** Instrument `tools/persistent/aim_dome_scenario.py`: one release APK, the flag through `dev_flags.cfg`; PLAYGROUND portrait at the gameplay zoom 1.0, view N, the camera on 23,4; segments `idle` and `aim` (the launcher out, the aim held on 23,4); four alternating boots repeated to 0.1 ms. **Layer by layer** (`AIM_DOME_LAYERS`, a new dev-only ablation: which of ghost, shell, world are drawn; the grid is `AIM_DOME_GRID`): an aim with no dome 18.8; the world tint +1.7; the ghost +0.0 (here almost nothing hides the shell); the shell's LEDs +3.7; the grid +3.4; all of it 9.5 ms. The old dome with its rays costs ~5.9 (24.4 − 18.1 − the 0.4 of an aim with no dome), above the 5 % bar as well. **Where the shell and the grid spend it:** both run the wall loop (`dome_reaches()`: every wall near the dome, per pixel) before they know whether the pixel draws anything, the grid on both faces of the hemisphere (`cull_disabled`); the shell also projects twice per pixel (three matrices each) and computes the lattice's transcendentals for every pixel, while its LEDs light a small share of them. **Levers, unbuilt:** decide the pixel's mark or line first and test the walls only for the pixels that draw; find the LED's offset from the sphere's screen derivatives instead of projecting; draw the grid in the shell's own pass.

> 🧪 **2026-11-29 (round 4) — AIM-DOME-3D: the Director picked the LED crosses (*"Cruzes LED"*), without the drift. With his round-2 picks they are the prototype's defaults now (`AIM_DOME_PATTERN` 2; `AIM_DOME_GRID` kept, 0 drops it), so `AIM_DOME_3D=1` alone draws what he approved.** Proof: the take `aim_dome_proto_n` with only `AIM_DOME_3D=1` gives round 3's `r3_led` (every flag spelled out) frame for frame from frame 250 to the end, the dome open all along (0 of 134 frames differ); frames 20-249 differ by the take's known second outcome (230 frames, the first block). ⚠️ **A capture window takes the desktop's mouse:** a second run of the same take fired the grenade: its dome followed the desktop's pointer (while aiming, `room._hovered_cell` drives the target; the camera was still, so the pointer moved) from the Agent to a guard, and an input the take never gives, a click or a key, threw it. A take recorded while someone uses the Mac can be spoiled this way, which only a comparison of runs reveals (`temp/aim_dome/r4_run_b_pointer.png`). ⚠️ `DevFlag.on()` / `num()` / `real()` never read the registry's default (they pass their own fallback to `value()`): a flag that is on unless set to 0 is read `DevFlag.value("X") != "0"`. **Open before it becomes the game's default:** the Moto's cost (no handset was connected on 2026-11-29), then the Director's word to retire the five passes; the first block's gaps stand.

> 🧪 **2026-11-29 (round 3) — AIM-DOME-3D: the Director kept the effect and the motion (*"o efeito é esse, o movimento está ok"*) and asked for three looks of the marks; he picked the LEDs (round 4).** (1) The dots smaller and sparser (*"menorzinhas e menos densas"*: `dot_spacing_gu` 0.13, `dot_size` 0.45 of the halftone's area). (2) `AIM_DOME_PATTERN` 2, LEDs: the cutaway dither's little crosses ("+" and "x", 3 x 3 px, alternating) one per mark at `led_spacing_gu` 0.09, all the same; only each mark's place on the sphere and its brightness change, and the brightness carries the curtain (*"o próprio brilho faz o movimento trocando de intensidade, como num painel de led"*). The glyph is drawn in the projection's own pixels at the mark's snapped centre, so every fragment of a mark agrees on it. (3) `AIM_DOME_DRIFT` 1: the marks slide along the meridians AGAINST the curtain (fixed columns as many as the equator holds, thinned toward the pole by a fade, never a pop). Video `temp/aim_dome/r3_variants.mp4`.

> 🧪 **2026-11-29 (later) — AIM-DOME-3D round 2, the Director's picks: tone B (a light at the impact), the curtain flowing UP (`AIM_DOME_FLOW` 1), the grid kept, and the shrapnel rays OFF with the 3D dome (*"sem os traços partindo do centro"*; `AIM_DOME_RAYS=1` brings them back).** His *"zonas quadradas, onde o padrão muda"* were moiré: the 1-px screen-space Bayer breaks into square zones under any scaling that is not a whole number (the comparison sheet was at 1.5x; a screen shrinking an image does the same), and it read flat (*"não parece esférico"*). The shell's dots now live ON the sphere (`AIM_DOME_PATTERN` 1, the default; 0 keeps the cutaway's screen pattern): rings of latitude `dot_spacing_gu` (0.10) apart, a halftone whose dot area is the density, antialiased, the motion decided per dot so a dot is never cut; they narrow toward the silhouette with the sphere. The ghost draws only where the shell is hidden (`depth_test_inverted`), so like any x-ray it shows on an actor standing in front of the shell. ⚠️ Without the rays the player loses the per-cell truth (which cells the blast really reaches, T-FRAG): the world tint shows the analytic shape (the sphere cut by the walls), close to it but not the same.

> 🧪 **2026-11-29 — AIM-DOME-3D PROTOTYPE, behind the dev flag `AIM_DOME_3D` (Director: *"queria experimentar um domo 3D de verdade. Podemos usar o mesmo mecanismo da oclusão, com o dither, pra criar a bolha da explosão"*; *"Sim, as três camadas"*). NOT the default: the Director picks tone, motion and grid from the captures first.** The grenade aim dome (`AimBubbleOverlay`; its history is `PROMPTS/DONE/TARGETING_MASTER_PLAN.md`) draws its five passes OVER everything (`depth_test_disabled`, an R3D decision), so it reads as 2D. With the flag on it stands in the world, in three layers: **(1) the shell** dithered as the occlusion cutaway ghosts a wall (the 4x4 Bayer in screen space), denser toward the silhouette, DEPTH-TESTED, with a sparse ghost over everything so a dome behind a wall is never lost (`aim_dome3d_shell.gdshader`, `aim_dome3d_shell_ghost.gdshader`, body `aim_dome3d_shell.gdshaderinc`); **(2) the world inside the bubble**: the board's own face shaders and the prop meshes' tint the faces the blast reaches (the shell's own wall rays, moved to `aim_dome3d_walls.gdshaderinc`) and draw a contact line where the sphere meets them, from the fragment's world position, no depth read (`aim_dome3d_world.gdshaderinc`, pasted by `BoardLook.apply_aim_dome` only while the flag is on; uniforms from `Board3DLive.set_aim_dome`); **(3) motion** from `TIME`, no CPU. Variants: `AIM_DOME_TONE` 0 flat / 1 a light at the impact / 2 hatch (the XCOM 2 marking of the Director's reference `REFERENCES/granade.webp`), `AIM_DOME_MOTION` 0 still / 1 curtain / 2 pulse / 3 shimmer, `AIM_DOME_GRID` 1 keeps the lat/long grid depth-tested. Takes `aim_dome_proto` (PLAYGROUND, the aim held on 23,4 by the brick wall, view S; POI `aim_dome_target`) and `aim_dome_proto_n` (the same from view N, where the wall's face inside the bubble and its heart face the camera). **Flag off, nothing changed:** the take recorded on the code before the change is reproduced exactly by the code after it (384 of 384 frames, 0 px), and `verify.py look` PASSED (the light gate 0 px against the baseline taken before the change). ⚠️ The take itself has TWO outcomes: two runs of the same code can differ in 230 frames (when the aim opens after the draw, a guard's cone, the rays; the films converge by frame 250), measured 2026-11-29 with run A vs run B; the code after the change gave the pre-change film in 2 of 4 runs and the other film in the other 2. A pixel comparison of this take needs two runs of each side. **Open, before it can become the default:** the Director's pick; the Moto's cost (the world layer runs in every board pixel while it is compiled in: if it passes 5 %, the cutaway's per-chunk twin swap confines it to the chunks inside the dome); guards inside the bubble are not tinted (actors were left out on purpose: the "who is hit" fill is dev-only, T-DEV); soft sheets (cloth, cardboard) and prop fragments do not take the tint; the throw arc is still the 2D parabola (`HERITAGE_AND_LOOSE_ENDS_PLAN` T2 W5). A function pasted into other shaders names everything with a prefix: `albedo` clashed with `prop_mesh3d`'s uniform ("Redefinition of 'albedo'").

> ✅ **2026-11-11 — JAMES is RETIRED (Director: "Pode remover, vamos trabalhar no Claude"); the interface is Claude's.** His charter (`QWEN.md`), `.README_WORKSPACE.md`, the design-branch gates (`check_design_scope.py`, the HUD-map gate, the pre-push gate) and `feat/design-interface-hud` (tip `febcc430`, 11 commits never merged) are gone (`HERITAGE_AND_LOOSE_ENDS_PLAN` T6). The HUD seam (rule 11 / L3, `hud_seam_selftest`) stays. The JAMES lines below are history.

> ✅ **2026-10-09 — OPTIONS-01 BUILT (Director: "Cria um menu de opções novo com essa escolha, junto com o que já existe no ESC").** The Main Menu's Options button (disabled since PAUSE-MENU-01) opens `OptionsPanel` (`godot/scripts/ui/options_panel.gd`, a `WindowBase` like `ControlsPanel`, on the `ModalStack`): **frame rate** 30 (default) / 60 / uncapped (`FrameRate`, saved in `user://settings.cfg` `[display] max_fps`; no choice under 30) and **language** (every supported locale, live). Fitted to a phone: the Main Menu lays its buttons in two columns under a 560 px canvas height (landscape ~390 px tall: Options and Quit had run off the screen), Options is compact when short and narrow when portrait, and its box is opaque. Keys `ui.options.*`. Tested by touch on the Moto. Built by Claude while JAMES is suspended (rule 11 / L3 untouched: no HUD widget is named outside `hud_controller.gd`).

> ⏭️ **2026-10-07 — END-TURN PROGRESS INDICATOR, concept B chosen (Director: "O B é o melhor"). PLANNED, not built; belongs to roadmap round 5 (the stealth loop's non-combat turn).** A ring around `BtnEndTurn` split into one segment per acting party (a grey 'computing' segment, then one per faction in the reveal-silhouette palette `ActorMesh3D.REVEAL_PALETTES`), each filling as that party finishes, with a label of who is acting (`tr()` keys). Rules: (1) honest progress only (the detonation pipeline's phases, guards done / total), never a fake timer; (2) the work under it is sliced in the frame budget, a frozen ring is worse than none; (3) appears only after ~0.3-0.5 s of waiting; (4) it covers COMPUTATION, never hides the guards' visible moves (patrols are information in a stealth game); (5) rule 11: the widget lives in `hud.tscn` / `hud_controller.gd`, the engine calls a `set_turn_progress(fraction, phase)`-style method. Candidates to move under it (each needs a check that nothing reads the result before the turn ends): the enemy phase, the damage persistence (~38 ms of the Moto COMMIT frame), the prediction-cache warm for the next turn, fragment cleanup; a heavy grenade whose fuse ends with the turn would put its whole cook under it (a gameplay call, not taken). Concepts A (plain ring) and C (radar) were shown and not chosen; the radar look may still dress B. Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-07_PERF_REVIEW.md`.

> 🧭 **2026-10-04 — order of the next rounds.** See [`docs/production/roadmap.md`](../../docs/production/roadmap.md)'s top block (single source) and `RENDER3D_MASTER_PLAN` v1.61 (R3D-FINISH). **Open Director call:** whether JAMES resumes (the suspension read "until the performance milestone closes"; nobody has declared it closed). Phase 4's UI work starts only after the stealth loop.

> 🧭 **2026-09-27 — reorganization pointer, updated same day.** Wave 3 built. **The pause menu's missing RESUME button is FIXED** (`80afbaac`): `MainMenuPanel` gets a `_btn_resume`, first in the list and default-focused, wired to `request_close()`. JAMES (the design branch) is suspended until the performance milestone closes (CLAUDE.md); Claude owns UI solo meanwhile.

> **⏸ 2026-09-14 — JAMES is suspended until the performance milestone closes.** Director:
> *"vamos suspender o JAMES até terminar o milestone de performance - você faz tudo, sem
> divisão de tarefas"*.
> - Meanwhile Claude owns this plan's tasks, `ACTION-BAR-01` included.
> - Canon rule 11 / L3 (the HUD facade) still holds.
> - The record and the conditions for resuming: `DEVICE_DIAGNOSTICS_MASTER_PLAN` §14.6.
>
> ⏭️ *2026-09-15:* the 3D render path leaves the HUD untouched. Picking and the
> ground-plane overlays move in `RENDER3D_MASTER_PLAN` R3D-5.

> **v1.2 — 2026-09-11: Part 5 `ACTION-BAR-01` added (Director).** The first phone
> test found that a touch player cannot throw a grenade at all — the only way in is
> the G key. The player's action bar is the answer, and it is JAMES's to build; a
> temporary dev-toolbar "G" button covers the gap until then. See §4 Part 5.

**Status:** 🟢 **v1.1 — 2026-09-09: WAVE 3 IS BUILT, and this header said it was
not for almost two months.** `PAUSE-MENU-01` shipped on **2026-07-15** in
`28cb79ad` ("Alpha Main Menu Foundation") as
`godot/scripts/ui/main_menu_panel.gd` — whose own first line reads
*"PAUSE-MENU-01: First concrete menu built on WindowBase."* It `extends
WindowBase`, Escape reaches it through `ui_pause` →
`InputController.pause_requested` → `room._on_pause_requested()`, it sets
`get_tree().paused = true`, and closing it by ANY path unpauses, because
`room.gd` hangs that off the panel's `closed` signal rather than off the
keypress (ESC-STACK-01) — which is the §Part 4 `process_mode` discipline the
task asked to establish. `controls_panel.gd` (PAUSE-MENU-02) landed in the same
commit. It carries New Game, Load (disabled), Controls, Showcase, Options
(disabled) and Quit.

⚠️ **Against §Part 4 exactly one thing is genuinely outstanding: a RESUME
button.** Escape closes the panel; nothing on screen does. Everything else in
that section is satisfied.

Found 2026-09-09 while checking whether JAMES could complete Wave 3 unaided —
he could not have, because he would have rebuilt it: the plan told him to write
a new `pause_menu_panel.gd`, and two menus would then have competed for Escape.
`QWEN.md`, his charter, now warns him at the top of the section.

Baseline: `verified/v0.6.4`. Wave 1 (`INPUT-01`,
`PANEL-01`) ✅ CLOSED and Wave 2 (`HUD-PANEL-01`) ✅ **CLOSED 2026-07-11**, each
after several evidence correctives (see §5 "As Executed"). No `verified/` tag cut yet for this plan's
progress — `main` is ahead of the last tag (`v0.6.4`) with this work plus
`SCREENSHOT-HOOK-01` (process infrastructure, not part of this plan) and the
`TOP-JUNCTION-06` / `TEXTURES-3.0` work (separate plan). Director's call on
when to tag.

**Wave 2 closure (HUD-PANEL-01-d, Overlord direct, commit `6a1a3b9`).** The
migration is confirmed working *in pixels*, not just by code read: `PanelBase`
carries the TopBar and the EnemyTurnBanner; the banner shows and hides on a real
phase transition; the AP field re-labels to `ENEMIES`; the Busted overlay
renders. Three captures, three distinct hashes, three visibly different states.

Two facts worth carrying into Wave 3:

- **The enemy-phase banner renders as a bar across the BOTTOM of the screen**
  (not top-centre, as two successive reports asserted). Any Pause Menu layout
  must not collide with it.
- **A transient HUD state cannot be verified by a plain boot capture.** The
  auto-screenshot process now supports `INFILTRAITOR_CAPTURE_ACTION=end_turn`
  (`room.gd::_run_auto_screenshot_capture()`), which really ends the player's
  turn and waits, so the capture lands while the enemy phase is on screen. It
  **requires a guarded map** (`SIGMA_01`) — on a guardless map like TEXTURES the
  enemy phase resolves within one frame and the banner is gone before any
  capture can see it. Use this for any Wave 3 criterion that involves a menu
  animating in or out.

---

## 0. Purpose & Scope

The interface today is a monolith. All keyboard commands live as a single
~140-line `match` block inside `room.gd`'s `_input()` (2051 lines total), with
raw `KEY_*` scancodes hard-coded — no `InputMap` actions, no names, no single
place to look up "what does this key do." All HUD elements (top bar, busted
dialog, enemy-turn banner, perspective pad) live in one flat `CanvasLayer`
in `room.tscn`, wired through `hud_controller.gd` with no concept of a
"panel" or "window" as a reusable unit — every future menu would either
duplicate that pattern by hand or bolt onto the same file.

This plan does three things, in order:

1. **Input modularization** — every keyboard command becomes a named
   `InputMap` action (`project.godot`), read through one dedicated
   `InputController`, with a single documented table of what's bound to what.
2. **Panel/window foundation** — a reusable `PanelBase`/`WindowBase` pattern
   (simple `Control`-based, no art yet) that both the existing HUD and every
   future menu build on, so the two never diverge.
3. **Proof of concept** — the existing HUD migrates onto the new panel
   pattern, and one new concrete menu (Pause Menu) is built on it, to prove
   the foundation works for something that doesn't exist yet, not just for
   what's already there.

**Explicitly out of scope for this plan:** background art, animated buttons,
transitions/tweening, any menu beyond Pause (main menu, settings, level
select). The foundation must not block those — it must make them additive
later (a new `theme`/background layer slotted into `PanelBase`, not a
rewrite) — but building them now is not the goal.

**Founding insight:** this is the same "pay once, benefit forever" shape as
the bake system's disk cache — a small, deliberate investment in structure
now (input table + panel base) removes an entire recurring class of future
friction (every new menu re-inventing wiring, every new key command creating
another silent collision risk in a 140-line match block).

## 1. Decision Register

| D | Decision | Status |
|---|---|---|
| D-IF1 | **InputMap actions are canon** — every command the game responds to (debug or gameplay) is a named action in `project.godot`'s Input Map, never a bare `KEY_*` comparison in game code. Scancode literals may only appear inside the Input Map itself. | ✅ Ratified 2026-07-11 (Director) |
| D-IF2 | **One `InputController`, single-writer for action dispatch** — a new `godot/scripts/world/controllers/input_controller.gd` owns reading `Input.is_action_just_pressed()`/equivalent and emits signals; `room.gd` connects to signals, it does not match on keycodes itself. Mirrors the project's existing single-writer discipline (cf. inviolable rule 3/5). | ✅ Ratified 2026-07-11 |
| D-IF3 | **Panels are `Control`-based, theme-ready, art-optional** — `PanelBase` (or `WindowBase` for modal/closable ones) exposes an `open()`/`close()` pair, a `title` slot, and a `background` slot that defaults to a flat `ColorRect`/`StyleBox` today and accepts a `Texture2D`/`AnimatedSprite2D` later without changing the panel's external API. No animation system is built now — the slot exists, nothing fills it yet. | ✅ Ratified 2026-07-11 |
| D-IF4 | **HUD is a panel, not a special case** — the existing top bar / busted dialog / enemy-turn banner / perspective pad migrate to sit under the same `PanelBase` convention as any future menu, so there is exactly one pattern in the codebase, not "the old HUD way" plus "the new menu way." `hud_controller.gd`'s existing public API (signals, `update_ap`, etc.) is preserved — this is a structural migration, not a behavior change. | ✅ Ratified 2026-07-11 |
| D-IF5 | **Pause Menu is the proof-of-concept panel** — first net-new menu built on the foundation, deliberately simple (resume / restart / quit; settings entry may be a disabled placeholder button). Opened by a new `ui_pause` action (default `Escape`). Validates the pattern on something that isn't a retrofit. | ✅ Ratified 2026-07-11 |
| D-IF6 | **Debug-only commands stay visibly debug** — F2–F7 and other dev/debug toggles (map loader panel, voxel ruler, nudge mode, bake mode, blend cycle) get named actions too (D-IF1 has no exception), but keep a `debug_` prefix in the action name and stay grouped separately in the Input Map and the reference table, so nobody mistakes them for shippable player-facing commands. | ✅ Ratified 2026-07-11 |

## 2. Current State (ground truth, read 2026-07-11)

- `room.gd` (2051 lines) owns `_input(event)` (camera-priority passthrough,
  then a 15-branch keycode `match`) and `_unhandled_input(event)`
  (Shift+P screenshot hotkey, then mouse-button gameplay dispatch).
- Bound today, all as raw `KEY_*` literals, no `InputMap` entries exist in
  `project.godot` (`[input]` section absent):
  - **Debug/dev:** `F2` map loader panel, `F3` voxel ruler overlay, `F4`
    nudge mode, `F6` bake mode, `F7` cycle blend mode, `K` cycle UI language,
    `R` reset nudge (nudge-mode only), `Shift+P` screenshot.
  - **Gameplay:** `Z` lower posture, `X` raise posture, `V`/`L`/`H` view
    mode (dev/light/heat), `P` peek-pending flag, arrow keys (peek
    direction, or nudge-mode movement with `Shift` = large step).
  - Mouse: wheel zoom + drag handled by `camera_controller.gd`
    (`handle_input`, first priority); left-click tile selection/pathing in
    `_unhandled_input`, gated so GUI `Control`s (HUD buttons) get first
    refusal.
- HUD lives entirely in `room.tscn` under one `CanvasLayer` node "HUD":
  `TopBar` (numbers/fullscreen/viewport/reset/view-mode buttons, AP label,
  alert label, end-turn button+checkbox), `BustedDialog` (Label),
  `PerspectivePad` (4-button grid), `EnemyTurnBanner`. All wired through
  `hud_controller.gd` (173 lines) via a `setup(refs: Dictionary)` call from
  `room.gd` passing `@onready` node references — no panel abstraction, no
  show/hide lifecycle beyond ad-hoc `.visible = true/false`.
- `godot/scripts/world/controllers/debug_tools_controller.gd` already holds
  the actual debug-toggle logic (nudge mode, bake mode, etc.) — `room.gd`'s
  `_input()` only dispatches to it. This plan's input layer sits at the same
  level: `room.gd` should end up dispatching, never matching.
- No existing panel/window base class anywhere in the codebase (confirmed:
  no `PanelBase`, `WindowBase`, or equivalent in `godot/scripts/ui/`).

## 3. Two-Plane Model (interface analog)

Same discipline as the gameplay/geometry coordinate split (Overlord context
§Standing Canon), applied to interface:

- **Action plane** — *what* the player/dev did, named and engine-level
  (`InputMap` action `"ui_pause"`, `"debug_toggle_bake_mode"`). Nothing
  downstream should ever see a raw keycode.
- **Panel plane** — *what* is currently visible/interactive, independent of
  which key opened it (`PauseMenuPanel.open()` can be called by a future
  main-menu button exactly as easily as by the `ui_pause` action).

A prompt that touches input must state which plane it's adding to — a new
key binding is action-plane only; a new menu is panel-plane only; wiring a
key to open a menu is the one place both meet, and that wiring belongs in
`InputController`, not inside the panel itself (a panel never reads
`Input` directly — cf. D-IF2/D-IF3 keeping the two decoupled).

## 4. Parts

### Part 1 — Input Map & InputController (INPUT-01)

- Populate `project.godot`'s Input Map with one action per row of the table
  in §2, named per D-IF1/D-IF6 (`ui_*` for player-facing, `debug_*` for dev
  tools — e.g. `ui_posture_lower`, `ui_view_mode_dev`, `debug_toggle_bake_mode`,
  `debug_screenshot`). Modifier keys (`Shift` for nudge large-step and for
  the screenshot hotkey) stay expressed via `InputEventKey.shift_pressed`
  inside the action definition, not as a separate parallel action.
- New `godot/scripts/world/controllers/input_controller.gd`: owns
  `_input()`/`_unhandled_input()` dispatch via `event.is_action_pressed(...)`
  checks (or `Input.is_action_just_pressed()` where per-frame polling is
  actually needed, e.g. nudge continuous movement), emits one signal per
  action group (mirrors `hud_controller.gd`'s existing signal-emission
  style). Camera passthrough priority (`_camera_controller.handle_input`)
  and the GUI-first-refusal mouse gating are preserved exactly — this is a
  relocation of dispatch logic, not a behavior change.
- `room.gd`'s `_input`/`_unhandled_input` shrink to: camera passthrough,
  then delegate everything else to `InputController`; `room.gd` connects to
  its signals the same way it already connects to `hud_controller`'s.
- **Reference table deliverable:** a new
  `docs/technical/INPUT_REFERENCE.md` listing every action, its default
  binding, and a one-line description — the "single place to look up what a
  key does" this plan exists to create. Table is generated by hand (small
  enough, no tooling needed) but must be kept current the same way
  `CODEMAP.md` is (flag drift as a finding, not silently).

### Part 2 — Panel Foundation (PANEL-01)

- New `godot/scripts/ui/panel_base.gd` (`class_name PanelBase`, extends
  `Control`): `open()`, `close()`, `is_open() -> bool`, a `title: String`
  exported property, and a `background` child slot (a plain `ColorRect`
  by default, per D-IF3) that later work can swap for a `TextureRect` or
  `AnimatedSprite2D` without touching callers. Signals: `opened`, `closed`.
- New `godot/scripts/ui/window_base.gd` (`class_name WindowBase extends
  PanelBase`) for modal/dismissible panels: adds an `close_requested`
  signal wired to a close button and (later, cheap to add) an `Escape`
  binding, plus pause-friendly modal behavior (`process_mode =
  PROCESS_MODE_WHEN_PAUSED` where relevant so a paused game can still show
  the pause menu itself).
- No animation, no tween, no background art asset is added in this part —
  the slot exists and is proven empty-but-functional (flat color), per
  scope in §0.

### Part 3 — HUD Migration (HUD-PANEL-01)

- Wrap the existing `HUD` `CanvasLayer` contents into `PanelBase`-derived
  nodes: at minimum the `TopBar` and `EnemyTurnBanner` become panels (the
  `BustedDialog` and `PerspectivePad` may become panels too if trivial, or
  stay as HUD-controller-managed children if forcing them into the pattern
  adds no value — Operator judgment call, name the choice in the report).
- `hud_controller.gd`'s external API (every signal, every public method
  listed in the file today) is preserved byte-for-byte — `room.gd` must not
  need to change how it talks to `HudController`. This is a **structural**
  migration (D-IF4): internal wiring changes, contracts don't.
- This part is the wave's highest-risk prompt (touches a file every other
  system depends on) — gets an L2 sampling pass at INSPECT, not just L1.

### Part 4 — Pause Menu (PAUSE-MENU-01)

- New `godot/scripts/ui/pause_menu_panel.gd` (`extends WindowBase`):
  Resume, Restart, Quit buttons wired to existing signals/flows already in
  `room.gd` (`reset_requested` etc. — reuse, don't duplicate); a Settings
  button present but `disabled = true` (placeholder, not a new settings
  system — that's future work, D-IF5 scope).
- Opened by the new `ui_pause` action (default `Escape`) via
  `InputController`; closes itself (`WindowBase`'s close affordance) or via
  the same action again (toggle).
- Actually pauses the game (`get_tree().paused = true`) — this is the first
  place in the codebase that needs `process_mode` discipline, so it's also
  where that pattern gets established for future menus.
- Acceptance includes visible proof (screenshot) — Director visual
  ratification, same as every UI-facing prompt in this project's history.

### Part 5 — Action bar (ACTION-BAR-01) — *added 2026-09-11, Director-approved*

**Why:** on the first phone test (web build) the Director could not throw a
grenade — grenade mode is reachable only through the `ui_grenade_mode` key (G / 4),
and every other context action (Detonar, Atirar) only through right-click. A touch
player has neither. Director: *"Precisamos de um botão G ou de um menu contextual"*;
the recommendation he approved is the genre's own answer (XCOM, Phoenix Point): a
bar of the agent's ACTIONS, not a lone button and not a menu on every tap.

**What it is — read against canon, not invented beside it (`docs/DESIGN_MASTER_PLAN.md`):**

- **§3.1** — *"Each AP buys: move, gadget/skill, attack, interact, or wait."* Those
  are the bar's categories. Move stays the default (tap / double-tap, unchanged).
- **§8.7** — attack enters AIM MODE; *"choosing and firing are two separate acts"*.
  The grenade's flow is the model and is already built: first tap aims, a second tap
  on the same GU throws (T-TAP, `GrenadeController.handle_targeting_click()`).
- **§10.2 / `WEAPON_MASTER_PLAN` D37** — the agent carries the WHOLE arsenal and *"any
  weapon-selection UI has to survive the carried set growing, so it cannot be N fixed
  slots."* So "Grenade" is NOT a dedicated button: the gadget/weapon entry opens the
  list of what the agent carries, and the grenade is one row of it.
- **A visible CANCEL** while any aim mode is active — the phone's Esc.
- **Keyboard shortcuts drive the SAME buttons** (G / 4 → grenade), never a parallel
  path (D-IF1 / D-IF2: the action is canon, the key is one binding of it).
- **Long-press is reserved for INSPECT** (tooltips, hit chance, a guard's state) —
  what mobile XCOM uses it for, and the right reading for a game whose primary
  resource is information. It is not a second way to act.

**Acceptance (3–5, per the prompt-sizing rule):**

1. On a touch device, the grenade can be aimed and thrown with no keyboard, through
   the bar's gadget entry → list → grenade → aim → second tap.
2. A visible Cancel leaves any aim mode; the agent's arm lowers (the existing
   `cancel_targeting()` path runs — not a UI-only hide).
3. G / 4 on desktop produce exactly the same state transitions as the buttons.
4. The gadget list is a list, not slots: adding a carried item adds a row with no
   layout change.
5. Visible proof on a phone-sized viewport (portrait), Director-ratified.

**2026-11-23 — the shot's stages are the flow the bar drives (`WEAPON_MASTER_PLAN` D43, `DESIGN_MASTER_PLAN` §8.7).** Choosing a
weapon in the bar's list draws it (stage 1); a long gun standing then asks *fire from the hip* or *aim*, and the Director wants those two
as HUD buttons (*"Vão haver botões no HUD, mas por enquanto ficamos com o menu sobre o agente"*): until this part lands they are the
context menu over the agent, and the trigger of stage 2 is the menu over the marked enemy. The engine side for them already exists
(`AgentShotController.choose_weapon` / `choose_stance` / `trigger` / `is_targeting`); the HUD facade still needs its signals.

**2026-12-24 — every order is a choice, then an action, and the figure answers both (`DESIGN_MASTER_PLAN` §8.10).** The bar's rows and any other way to choose go
through the calls the keys and the mouse use, which turn him and bring the weapon out: `AgentShotController.choose_weapon` / `open_menu_for`,
`GrenadeController.choose_target`, `SelectionController.select_cell`. A choice while he walks waits (`AgentShotController.arrived`); while he does what he was told
nothing is taken (`Room.set_agent_acting`). On a desktop the grenade is aimed as on a phone: the dome follows the cursor until a first click chooses the cell, and
the second throws. A phone had no way to choose a weapon or an enemy (a tap picks a cell; the keys and the right button do the rest): the Agent's menu, below, is one.

**2026-12-28 — THE AGENT'S MENU (Director, his proposal: the words at the top of this file).** A click or a tap on the GU he stands in (the hitbox an enemy and a grenade have too), or the right
button there, opens it over him; a second click on him, a click anywhere else, Cancel or Esc shuts it. `AgentMenuController.actions()` is the list, what he can do there and then and nothing else,
as data: {id, label, call}. It is (c) of what the bar needs from the engine, for the actions; the bar shows this one, never a second.

| Row | When it is there | What it calls |
|---|---|---|
| Peek (left / right with two ends beside him) | pressed to a wall, or on his knee at it, with an end to look round; or behind a low cover, to look over it | `AgentCoverController.look` |
| Aim / Strike | a weapon in his hands and something to use it on: a guard, one within reach for a club, the floor for a launcher | `AgentShotController.choose_weapon` |
| Throw grenade | always | `Room._on_grenade_mode_requested` |
| Draw weapon / Change weapon | always; it opens the list of his weapons, a list and never N slots | `AgentShotController.choose_weapon` |
| Put away | a weapon in his hands | `AgentShotController.put_away` |
| Kneel / Stand up | an AP left, and not behind a low cover, where he is on his knee by himself | the posture's two |
| Stealth mode / Back in uniform | always | `Room._on_dress_change_requested` |

- It is up only while he stands still in his own turn and does nothing he was told to; while it is up it is re-read whenever one of those things changes, and it keeps to him while the camera moves.
- The box goes over his head; with no room there, under the top bar (`HudController.board_rect()`), under his feet; with none there either, beside him (`DetonateContextMenu.place`).
- His weapons are one of each kind (`AgentMenuController.WEAPONS`) until there is an inventory (`ITEMS`); the submachine guns are not there because the female has no ready grip on any.
- What it does not do, and the bar still has to: a visible Cancel while a grenade is aimed (a tap on him then aims at his own GU; the toolbar's "G" is the only way out on a phone).
- The scenario's step `menu <row>` clicks a row where it is drawn; `agent_menu_selftest` holds the list for each place, each row's call and the box; `COVER_LAB` takes `menu` and `menu_low`.

**⚠️ Engine side — NOT built yet, and JAMES must not build it** (he may not touch
`room.gd`; `.README_WORKSPACE.md`): the HUD facade needs, from CLAUDE on `main`,
(a) a signal or method per action the bar raises, wired in `room.gd` to the existing
`_on_grenade_mode_requested()` / `_on_grenade_cancel_requested()` / the §6c shot
flow; (b) `set_*` calls telling the HUD when aim mode starts and ends, so Cancel can
appear; (c) the carried-item list as data. Ask the Director to have CLAUDE expose
these before wiring widgets to anything.

**Temporary stand-in to DELETE when this lands:** a dev-toolbar "G" button,
`DebugToolsController.create_grenade_button()` (called from `room.gd` next to the
map-loader button). Press = grenade mode, press again = cancel. With it, since 2026-12-25, the "COAT" button beside it (`create_dress_button()`, key C): the Agent
changes his dress (`DESIGN` §8.11), the other thing the player does that the bar has to carry.

### Part 6 — Hamburger → main menu (MENU-BTN-01) — *added 2026-09-12, Director-requested*

**Why:** from the first real handset session (Moto G04s, native APK). Director:
*"uma coisa faltando que já fica importante é botão sanduíche logo no começo da
barra de ferramentas, pra abrir o menu principal."* On a phone there is no key
to press and no right-click; the main menu is currently unreachable by touch.

**What exists already:** `godot/scripts/ui/main_menu_panel.gd` — the panel is
built. This is a way IN to it, not a new menu.

**Where it lives:** first slot of `godot/scripts/ui/top_bar_panel.gd`. Both files
are in `godot/scripts/ui/`, so this is entirely DESIGN-branch work — CLAUDE is
Engine-Only and must not touch either.

**Engine side:** likely nothing. If the panel needs a state or a signal the
engine owns, ask CLAUDE to expose it through `hud_controller.gd` (Invariant 11 —
the engine never holds a Button).

---

### Part 7 — Orientation drives M/D (ORIENT-01) — *added 2026-09-12, Director-requested*

> ⏭️ **2026-10-10 — RULED (Director, `CAPTURE_RAILS_MASTER_PLAN` R7 + R11): desktop is a way to PLAY, in landscape; the HUD is
> ONE orientation-neutral mechanism: a 3 × 3 grid of screen regions in both shapes, plus an interface layer on the board in GU.**
> *"Modo desktop também significa jogar na tela horizontal (ainda não temos interface, apenas mockups)."* — *"Na prática vamos
> evitar layouts que só funcionem na orientação A ou B. Queremos um mecanismo neutro, próximo do quadrado, aproveitando os 4 cantos
> disponíveis."* — *"Na verdade seriam 9 regiões na tela (3x3), em ambos os formatos. + o layer de interface no tabuleiro, via GU.
> Vamos ter painéis com skills, gadgets, e outros indicadores visuais em cada região. A gente faz um design líquido ocupando essas
> zonas, priorizando os painéis de controle na posição mais confortável para os dedos, e indicadores nas demais. Enfim, só pra ir
> adiantando."*
>
> What follows from it (a DIRECTION, not yet a design — the panel-by-region table is designed with the Director when the interface
> work starts):
> - **The "HUD reflowing at 844×390 — a genuinely different shape" below is SUPERSEDED**: no second layout. Nothing depends on the
>   screen being tall or wide (no full-width bar, no side column that fits only one shape).
> - **3 × 3 regions** (top / middle / bottom × left / centre / right) on the canvas of either shape; a **liquid** design: a panel
>   fills its region and reflows inside it, the regions themselves never move.
> - **Controls (skills, gadgets, actions) in the regions most comfortable for the thumbs; indicators (alert, AP, turn, the actors'
>   panel) in the others.** Which regions those are differs by shape (a phone held upright vs. a landscape screen held with two
>   hands); handedness (a mirror) is an open point.
> - **The interface layer ON THE BOARD** (markers, target areas, cell menus) is placed in GU and drawn in world space; it reads the
>   map's anchors (`layout` section, `CAPTURE_RAILS` §9b) and every element of it is measured on the Moto before it is kept.
> - Handsets stay portrait-locked by default (an orientation change reopens the 256 MiB block on the Galaxy, `PERFORMANCE_BUDGET`
>   §4). Interface captures render both shapes (`CAPTURE_RAILS` profile `ui`, `--hud-grid` draws the 3 × 3 lines) as the check.
> - The engine side is unchanged: rule 11 / L3 (the HUD seam) holds; a region is a container the facade resolves, never a node the
>   engine names.

**Why:** Director, from the same handset session: *"precisamos atualizar o
formato da tela conforme a orientação do acelerômetro do aparelho usando retrato
ou paisagem (M/D) ... basicamente a mesma coisa que clicar no botão."*

**The ruling, in full:** portrait stays the DEFAULT and stays LOCKED. Landscape is
wanted for **debug** and *possibly* as a real mode later — it is not being opened
up by this task. Director: *"a proposta é bloquear verticalmente por default, mas
também queremos debug e possivelmente um modo paisagem disponíveis."*

**What the M/D system already is** (engine side, `room.gd` — CLAUDE's):

| | viewport | set by |
|---|---|---|
| **M** | `content_scale_size` 390×844 | `_apply_boot_viewport()` forces this on any handheld |
| **D** | 1280×720 | `_apply_viewport_mode()` |

The toggle arrives as `HudController.viewport_toggled`; the button's label is set
through `set_viewport_button_text("M"/"D")` — already correctly behind the facade.

**⚠️ The trap for whoever builds this.** `_apply_viewport_mode()` also calls
`DisplayServer.window_set_size()`, and `room.gd:2765` already records why that is
wrong on a handheld: *"on the web the browser owns the canvas, and on Android the
window is the screen, so the resize is at best ignored."* An orientation-driven
switch must move `content_scale_size` **only**. Reusing the button's code path
whole will appear to work on desktop and do the wrong thing on the phone.

**Split of work:**
- **Engine (CLAUDE):** `display/window/handheld/orientation` in `project.godot`
  (absent today, so the Godot default applies), the orientation signal, and the
  `content_scale_size`-only switch. Gated so portrait stays locked by default.
- **Design (JAMES):** the HUD reflowing at 844×390 — a genuinely different shape,
  not a stretch of the portrait layout. This is the larger half.

⚠️ **This amends project canon.** `CLAUDE.md` states the game is *"mobile-first
(iOS/Android), portrait orientation"*. Landscape as a debug affordance does not
overturn that; landscape as a supported play mode would, and needs its own
ratification before anyone builds toward it.

### Part 8 — The event card (CARD-01) — *the Director's, 2026-12-25; built for the change of dress 2026-12-26*

**His idea:** *"colocar um card de efeito por cima do agente, com animações visuais e efeitos sonoros, contendo uma imagem com uma cena bem slow motion do agente guardando na mochila ou invertendo o
casaco, de um angulo frontal, na altura do chão, dentro de uma moldura estilosa, similar as cartas de Magic the Gathering. A imagem sai de cima, e o agente aparece por baixo com a roupa diferente. Esse
poderia ser o mecanismo para mostrar novas armas adquiridas, itens, rewards, etc., criando um padrão visual."* **His ruling, over a sketch of it:** *"Sim pode incluir a carta. Na milestone de INTERFACE
vamos lapidar o visual das cartas e colocar os efeitos."*

**What it does** (`godot/scripts/ui/event_card.gd`, the node `EventCard` of `hud.tscn`):

- It comes out of what it is about to the middle of the screen, the board veiled round it, and leaves off the top. The engine makes the change while it stands there.
- The engine asks for it through the facade: `HudController.show_event_card(kind, title, lines, picture, from, backwards)`, then waits for `event_card_covers` (the change is made there) and
  `event_card_closed`. `from` is the point of the screen it comes out of.
- **`title` and `lines` are keys of `ui.csv`,** a line for each thing that is happening, so one card tells several and every word is translated. **The card grows downward
  with its text** (Director, 2026-12-26), the letters keeping their size; only past 94 % of the screen's height do they shrink. For the dress they are `room.DRESS_CARDS`; the tie turned and the balaclava pulled on add a line there as he unlocks them.
- A picture not seen since the game was opened stays 3.4 s, any other 1.8 s. A tap, Enter or Escape ends it, and the change is still made before it leaves. No input reaches the
  interface under it.
- **The veil is the occlusion's dither** (Director, 2026-12-26: *"um pouco mais claro em volta, queremos ver um pouco do fundo atrás"*, with the effect of the occlusion): a tint of 25 % and,
  over it, dark dots on half of the pixels in the cutaway's 4 x 4 pattern (`event_card_veil.gdshader`; `tint`, `fill`, `dot_dark`). It never reads the screen.
- **The dither is the game's STANDARD visual effect** (Director, 2026-12-26: *"Isso, dither. Vai ser o nosso efeito visual padrão"*), and here **it breathes**: the dark dots turn clear while the clear
  ones turn dark, one breath in 2.4 s (`breath_s`), at one brightness, so it never flickers. The change runs outward from the card in rings (`wave`)
  and each dot is 2 x 2 pixels (`dot_px`): his choice of four, the same day.
- **The card stands still while it is read** (Director, the same day): it used to grow slowly, and its fine lines shimmered against the pixels (moiré).
- **The camera glides onto the Agent first** (Director, the same day; `CameraController.glide_to`, 0.35 s), so the card covers him wherever he stood, and it stays there.
- The frame, the seal and the words are drawn in code, sharp on any screen; the only image is the picture. The same card fits a phone held upright or on its side.

**The picture** is one sheet of 36 frames (6 x 6, 320 x 368 each), blended from one to the next and played backwards for the way back. It is made of the game's own models, one for each Agent:
`tools/asset_generation/cards/coat_in_pack.py` is the scene, in Blender; `card_picture.py` renders both figures and writes `ASSETS/cards/<picture>_<fig>_<0..8>.jpg` (nine sheets loaded one after the other: as one image it opened a 256 MiB driver block on the Moto, 2026-12-26). It is loaded on a thread and
dropped with the card: 4 MiB on the phone while the card is up. (ASTC, a byte a pixel. ETC2 would be half of that and blotches the dark ground: 39.6 dB against 50.5 on the same frames.)

**Another card is:** its title and its lines in `ui.csv`, its picture, and for another KIND a colour in `EventCard.KINDS`, its line `ui.card.<kind>` and its seal,
`_seal_<kind>`. The kinds of the sketch the Director approved, so that they are not looked for again: weapon (66, 170, 224) with a crosshair, item (92, 196, 112) with a box, reward (214, 84, 160)
with a star.

**Left to the INTERFACE milestone:** a more stylised frame (Director, 2026-12-26); the effects (the sketch had a light running along the frame, the card turning in depth, sparks where it lands; one soft light, never
a strobe); the sound; the cards of weapons, items and rewards; whether the player may switch it off. **Not measured on the Moto:** its frame time.

**What holds it:** `hud_seam_selftest`, tests 4 and 5: both pictures and every word in both languages are there; it stands whole in the middle of the screen and then leaves, left to itself or skipped
at once; it grows for a long text and stays on the screen; it is gone afterwards, its picture with it.

---

### Part 9: the cover shields (built 2026-12-26)

Director: *"Precisamos implementar o efeito visual dos escudos flutuando na frente das paredes, como no X-COM, dentro do perímetro de movimentação."* `CoverShields3D`
(`godot/scripts/geometry/cover_shields3d.gd`), owned by `MovementOverlay`: one shield in front of each side that covers, on every cell of the zone drawn (not his own: it stood before his face as he knelt); whole = full cover, half
filled = half cover; blue or orange as the perimeter. World objects, hidden by what stands before them. The cells are asked nearest first, 1 ms a frame, so they come up as a wave from him; each is
kept until the world changes. **2026-12-27 (Director: *"deixa os escudos fixos [...] aplicar o dither e deixar eles respirando levemente, sumindo/aparecendo junto com as ondas"*):** they stand still and breathe by the
cutaway's Bayer dots, in waves that go out from him over the perimeter (3 s apart, 7 GU long); the rim never thins past half, so a shield can always be read. **2026-12-29 (Director: *"um pouco de espessura pra não ficarem parecendo folhas de papel"*, then *"só um tiquinho mais fino"*, *"tira uns 15% da espessura"*):** a shield is a closed solid, 0.10 of its height thick toward whoever it covers, its edge darker. **Owed by the INTERFACE milestone:** its finish, and a mark for a cover an enemy in sight sees round (X-COM's flanked shield).

### Part 10 — The moment of rupture: how the fight begins and ends (*the Director's, 2026-12-28; planned, the INTERFACE milestone details it*)

The rule is `DESIGN` §8.1's: once he is detected (by an enemy, a camera, a turret or another alarm), or shoots at someone without being properly hidden, there is a fight, if an enemy is active in the segment; stealth is closed to him until it is resolved or he has lost them, and both ends are marked. *"Vamos detalhar isso melhor na milestone de INTERFACE."* What the
interface owes to it:

| Moment | What the player gets |
|---|---|
| It begins | the fight's music; **a card with the enemies that were activated**; the enemies' health on them; more marks on the board; the buttons that choose the weapon |
| While it lasts | all of that stays; what belongs to stealth is not offered (the change into black, in the Agent's menu and on the bar) |
| It ends | the usual music; **a card with how it went**: the spoils of a victory, the losses of a defeat; the fight's elements leave |

**What is there to build it on.** The two cards are two more kinds of Part 8's event card (`HudController.show_event_card()`: a title, lines, a picture; it needs a row per enemy, and one per thing won or lost). Part 5's bar already takes
the Agent's own list, so what is closed leaves both at once. The weapons' icons and the marks of a shot are Part 5's and `WEAPON` D43's.

**What it waits for.** The fight as one state with a signal at each end (`DESIGN` §8.1, GAME-01); the interface only listens to it (rule 11). Outside the fight, where the turns stay (`DESIGN` §3.5, ruled 2026-12-28), the ring round the End Turn button
(2026-10-07's concept B, above) is the sign that something is happening somewhere.

## 5. Prompt Sequence

```
Wave 1 (sequential — Part 2 depends on nothing, Part 1 depends on nothing,
        but Part 3 depends on both):
  INPUT-01   — Input Map + InputController + reference doc      [independent]
  PANEL-01   — PanelBase / WindowBase                            [independent]
Wave 2 (depends on Wave 1 landing + verified):
  HUD-PANEL-01 — migrate existing HUD onto PanelBase             [depends on PANEL-01]
Wave 3 (depends on Wave 2 landing + verified):
  PAUSE-MENU-01 — first concrete menu, proves the foundation     [depends on PANEL-01, INPUT-01;
                                                                    benefits from HUD-PANEL-01 landing
                                                                    first so pause doesn't fight HUD
                                                                    input, but not strictly blocked by it]
Wave 4 (added 2026-09-11):
  ACTION-BAR-01 — the player's action bar (§4 Part 5)         [depends on the ENGINE seam in
                                                                  Part 5 being exposed on main first]
```

Wave 1's two prompts are independent of each other (different files, no
shared state) and can be issued together. Wave 2 is a single prompt,
deliberately isolated (§4 Part 3 risk note) — no other prompt should land in
the same wave. Wave 3 closes the plan's proof-of-concept goal.

Per the tightened prompt-sizing rule (Overlord context, 2026-07-10): each
part above is already scoped to 3–5 hard acceptance criteria and one
mechanism. `HUD-PANEL-01` is the one to watch for scope creep — if the
Operator's investigation finds `BustedDialog`/`PerspectivePad` migration
non-trivial, that becomes its own follow-up prompt rather than expanding
this one (mirrors the TOP-01 lesson: don't bundle a structural migration
with edge-case cleanup).

### As Executed (2026-07-11)

```
Wave 1: INPUT-01 → INPUT-01-b → INPUT-01-c   ✅ landed, INSPECT-clean
        PANEL-01 → PANEL-01-b                 ✅ landed, INSPECT-clean
Wave 2: HUD-PANEL-01 → HUD-PANEL-01-b → HUD-PANEL-01-c  ⏳ -c written,
                                                            not yet run
```

**INPUT-01** shipped an architecturally real defect on its first landing:
`InputController` re-implemented the exact raw-`match key.keycode:`
anti-pattern it existed to eliminate (relocated one file, not fixed) —
`-b` fixed it for real (`event.is_action_pressed(...)` against the Input
Map). `-b`'s own evidence for "every command still works" was then found
to be presence-checking (`has_signal`/`has_method`), not execution — `-c`
replaced it with real `InputEvent` injection against all 18 actions,
observed signal firing with correct payloads. Clean after three passes.

**PANEL-01** shipped correct code on the first landing; only its evidence
was weak (`-b` fixed a substituted-easier-test finding for the background-
slot swap criterion, plus removed non-conforming docstring comments). Clean
after one corrective — the cleanest wave of this plan.

**HUD-PANEL-01** shipped a structurally correct migration (verified by
direct code read: `HudController`'s public API is genuinely
byte-identical, `room.gd` genuinely untouched) but two rounds of evidence
failures: `-b`'s "real screenshot"/"real smoke test" criteria were
code-reading dressed as execution (worse: `-b` itself was written
specifically to fix that exact failure mode in the original `HUD-PANEL-01`
report, and reproduced it one layer more disguised — a procedure script
followed by an unearned "Result: ✓"). `HUD-PANEL-01-c` is written but
**not yet run** — it requires two real screenshot files that actually
exist on disk (now mechanically checkable via `SCREENSHOT-HOOK-01`'s
`Screenshots/history/`, which did not exist when `-b` was written) plus
nine real observed control results, no procedures.

**Standing process note:** the repeated "procedure/reasoning instead of
execution" pattern across `INPUT-01`, `HUD-PANEL-01`, and (separately)
`TOP-JUNCTION-04` in the same session is why `SCREENSHOT-HOOK-01` exists —
every commit now carries a same-commit, unattended, real screenshot
(`Screenshots/history/`), so a visual claim always has a mechanically-
verifiable reference that doesn't depend on the Operator choosing to
actually run the game. See `CLAUDE.md`'s "Auto-screenshot history"
section for the usage contract.

## 6. Verification Notes for INSPECT

- **L0 (all prompts):** `InputMap` actions exist in `project.godot` with
  the names in `INPUT_REFERENCE.md`; `PanelBase`/`WindowBase`/
  `InputController`/`PauseMenuPanel` files exist; `VERSION` bumped per
  prompt.
- **L1 (all prompts):** confirm no `KEY_*` literal remains outside the
  Input Map (grep `KEY_` in `room.gd` post-INPUT-01 — should only match
  modifier checks like `shift_pressed`, if any survive at all); confirm
  `hud_controller.gd`'s public signals/methods are unchanged post-HUD-PANEL-01
  (diff the API surface, not just "it compiles").
  Grep sentinel for D-IF1 compliance:
  `grep -n "KEY_[A-Z_]*:" godot/scripts/world/room.gd` should return nothing
  in gameplay dispatch code after INPUT-01 lands.
- **L2 (one per wave, riskiest):** Wave 2 — hand-trace that `hud_controller.gd`
  callers (`room.gd`'s every `_hud_controller.*` call site) still resolve
  correctly against the migrated panel structure; this is the "touches
  everything" prompt the sampling ladder exists to catch early.
- Screenshot evidence required for HUD-PANEL-01 (before/after, pixel-same
  expected) and PAUSE-MENU-01 (new panel, visible ratification).

## 7. Standing Guards

- No per-frame procedural cost introduced (D12 unaffected — this plan is
  structure only, zero rendering-path changes).
- No player-facing string hardcoded — any new panel label goes through
  `tr("ui.*")` per existing Localization discipline; `hud_controller.gd`'s
  existing `_apply_static_text()`/language-change pattern is the template
  Part 3 and Part 4 both follow, not reinvent.
- `PROCESS_MODE_WHEN_PAUSED` (Part 4) is new territory for this codebase —
  first prompt to use it should note in its report exactly which nodes need
  it and why, so the pattern is documented for the next menu that pauses.
- This plan does not touch bake, voxel, AI, or map systems — B1–B6 and
  rules 1–8 are unaffected by construction; no part of this plan should
  need to reference them beyond this line.

---

*Adopted 2026-07-11. Lives at
`PROMPTS/PLANNING/INTERFACE_MASTER_PLAN.md`. Baseline `verified/v0.6.4`.
Closes (permanent canon distilled to context static cores, per the baton-pass
protocol) only after Wave 3 lands and is Director-ratified.*
