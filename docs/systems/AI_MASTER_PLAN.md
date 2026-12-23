# INFILTRAITOR — AI & Guard Behavior Master Plan

> 🧭 **2026-10-04 — the AI track resumes after R3D-FINISH.** The 2026-06-18 deferral gate (view occlusion and floor shadows) is met; AI-02 / AI-03, more noise emitters and M2.14 are the first gameplay round. See [`docs/production/roadmap.md`](../production/roadmap.md)'s top block.

> ⚠️ **2026-11-11 (HERITAGE T5) — the thresholds below are NOT what the game runs.** The live path is
> `TurnController._apply_tic_result()` (Room's copy only delegates to it): **0.25 / 0.50 / 0.75**. The 0.30 / 0.60 / 1.00 that the
> 2026-10-02 line below "re-verified against the code" are Room's fallback constants, which never run. The Director rules which is
> canon; `stealth_core_selftest` pins what runs today. The alert meter is the TurnController's alone since the same day (Room's
> copy, which the resets zeroed while the HUD read the other, is gone; `PROMPTS/PLANNING/HERITAGE_AND_LOOSE_ENDS_PLAN.md` §6, T5).

> **Canonical specification for guard FSM, detection, and communication.**

> ✅ **Numbers re-verified against the code 2026-10-02:** state multipliers (0.55 / 1.60 / 0.80 / 2.00 / 2.80), `DETECTION_GAIN_PER_TIC` 0.4, thresholds 0.30 / 0.60 / 1.00, the four timers, `FOV_DISTANCE_CURVE`, `FOV_LATERAL_FALLOFF`, `WHISTLE_RADIUS` 3. Per-state detection decay (`turn_controller._get_detection_decay`): patrol -0.15, suspicious -0.06, alert -0.04, chase -0.01, search -0.10. `ai.md`, `perception.md` and `stealth.md` were brought in line with these the same day.

> **Status (2026-09-15): a SPECIFICATION, partly built.**
> - **In code:**
>   - the five-state FSM in `agents/guard_enemy.gd` (`STATE_PATROL` / `STATE_SUSPICIOUS` /
>     `STATE_ALERT` / `STATE_CHASE` / `STATE_SEARCH`);
>   - transitions only through `_enter_state()` (canon rule 4);
>   - the alert meter accumulated only in `_apply_tic_result()` (rule 5).
>
>   Both rules are hook-checked.
> - **Not re-verified in this pass:** the tuning tables below (multipliers, durations,
>   probabilities) are the spec's intent. `docs/ARCHITECTURE.md` §3–§4 and
>   `docs/production/technical_debt.md` carry real values where they were audited.
> - **The AI track** has been deferred since 2026-06-18 (`docs/production/milestones.md`),
>   and its resume timing (AI-02) is an open Director call.
> - **The 3D render path** (`RENDER3D_MASTER_PLAN`) does not change guard logic.

This is the definitive reference for guard artificial intelligence, perception, and inter-guard communication. See `CLAUDE.md` (repo root) for architectural invariants and development workflow.

---

## Guard State Machine (FSM)

### Five Core States

```
PATROL ←→ SUSPICIOUS ←→ ALERT → CHASE
  ↓
SEARCH
  ↓
(back to PATROL or SUSPICIOUS)
```

| State | Priority | Behavior | Detection Mult | Duration |
|-------|----------|----------|-----------------|----------|
| **PATROL** | 0 (Low) | Walk assigned route, casual scanning | 0.55× | Indefinite |
| **SUSPICIOUS** | 1 (Medium) | Active search, investigate sounds/movement | 1.60× | 3–5 turns |
| **SEARCH** | 2 (Medium-High) | Systematic search of area, less focused | 0.80× | 2–4 turns |
| **ALERT** | 3 (High) | Heightened awareness, ready to escalate | 2.00× | 1–3 turns |
| **CHASE** | 4 (Highest) | Pursue target, call for backup, aggressive | 2.80× | Until target lost/dead |

**State Priority Rule:** Never downgrade from a higher state (e.g., once in CHASE, cannot return to ALERT or SUSPICIOUS without exiting CHASE).

### State Transition Rules

#### Patrol → Suspicious
**Triggers:**
- Spot unconfirmed target (raw probability 0.15–0.30 at 2 tiles)
- Hear moderate noise (intensity 0.25–0.60)
- Find evidence (overturned object, door unlock)

**Duration:** 3–5 turns (timer: `TIMER_SUSPICIOUS_TO_PATROL := 4`)

#### Suspicious → Alert
**Triggers:**
- Confirm target sighting (detection meter ≥ 0.60)
- Hear loud noise (intensity ≥ 0.70)
- Radio call from nearby guard (whistles)

**Duration:** 1–3 turns

#### Alert → Chase
**Triggers:**
- Full detection (meter ≥ 1.00)
- Direct threat (target moves adjacent)
- Global radio broadcast from other guard

**Duration:** Until target lost or neutralized
**Timer:** `TIMER_ALERT_TO_CHASE := 3`

#### Chase → Search
**Triggers:**
- Lost line of sight for 2+ turns
- Last-known position unreachable
- Radio call from different location

**Duration:** 2–4 turns
**Timer:** `TIMER_CHASE_TO_SEARCH := 3`

#### Search → Patrol (or Suspicious)
**Triggers:**
- Find nothing after 4 turns
- No new information
- Manual reset by game event

**Duration:** Return to normal patrol
**Timer:** `TIMER_SEARCH_TO_SUSPICIOUS := 2`

#### Any → Suspicious (via noise)
**Triggers:**
- Auditory detection above thresholds

**Timers:**
- `TIMER_NOISE_SUSPICIOUS := 3` (loud noise)
- `TIMER_NOISE_SUSPICIOUS_MED := 2` (medium noise)

---

## Visual Detection (TicSystem)

### Detection Tuning

**FOV Distance Curve** — probability falloff by distance:
```
FOV_DISTANCE_CURVE: [1.00, 1.00, 0.95, 0.88, 0.70, 0.48, 0.20, 0.06, 0.01]
```
Index = tile distance from guard (0–8).

**FOV Lateral Falloff** — probability by column offset from central axis:
```
FOV_LATERAL_FALLOFF: [1.0, 0.50, 0.10]
```
- Index 0: center column (±0 tiles)
- Index 1: adjacent columns (±1 tiles from center)
- Index 2: far columns (±2 tiles from center)

**State-Based Detection Multipliers:**
```
patrol:     0.55× (range 2.8, fov 70°,  alpha 0.40)
suspicious: 1.60× (range 7, fov 90°,  alpha 0.80)
search:     0.80× (range 7, fov 120°, alpha 0.70)
alert:      2.00× (range 7, fov 100°, alpha 0.95)
chase:      2.80× (range 7, fov 110°, alpha 1.00)
```

**Detection Gain:**
```
DETECTION_GAIN_PER_TIC: 0.4
```
When the agent is visible, detection accumulates: `detection += raw_chance * DETECTION_GAIN_PER_TIC`

**Detection Decay:**
```
When agent is outside detection cone, decay is applied via _get_detection_decay()
```

### Detection Thresholds

State transitions are triggered when `guard.detection` meter crosses these values:

```gdscript
DETECTION_THRESHOLD_SUSPICIOUS := 0.30
DETECTION_THRESHOLD_ALERT      := 0.60
DETECTION_THRESHOLD_CHASE      := 1.00
```

### Detection Multipliers

Environmental and tactical modifiers:

```
Direct shadow (SHADOW_MULT):    0.30×   (tile blocked by full shadow)
Penumbra (PENUMBRA_MULT):       0.55×   (shadow edge)
Agent posture (Agent.POSTURE_DETECTION_MULT):
    STANDING:    1.0×
    CROUCHING:   <1.0× (user-configurable)
Cover FULL:                     Agent.COVER_FULL_MULT
Cover PARTIAL:                  Agent.COVER_PARTIAL_MULT
Cover flanking:                 Guard in exposed arc ignores cover (dot product of direction)
```

### Guard Vision Cone

Vector-based, per-tile, color-coded by detection probability (red = high risk → green = low):

| State | Range | FOV | Alpha | Color Mode |
|-------|-------|-----|-------|-----------|
| Patrol | 2.8 tiles (40 %) | 70° | 0.40 | Blue (low) → Green (medium) |
| Patrol, leaning on a wall | 1.75 tiles (25 %), on the floor | 50° | 0.40 | Blue (low) → Green (medium) |
| Suspicious | 7 tiles | 90° | 0.80 | Yellow (medium) |
| Search | 7 tiles | 120° | 0.70 | Yellow-Orange (medium-high) |
| Alert | 7 tiles | 100° | 0.95 | Orange (high) |
| Chase | 7 tiles | 110° | 1.00 | Red (highest) |

**The reach (Director, 2026-12-19): whole on the alert, 40 % of it on a calm patrol** (`CONE_RANGE`, `RELAXED_REACH`). What he detects shrinks
with it: 3 tiles on patrol instead of 8 (`detection_range()`). **He looks about** while suspicious, alert or searching (`_look_about`): he
swings 30-60 degrees to each side, the trunk, the gun and the head with him; the drawn beam is his eyes (below). ⚠️ The DETECTED sector does not
swing: it stays on the way he faces (90 degrees), so a turn's result never depends on the moment. The Director finds the
alert's cone too big (2026-12-19): its size is worked out again at the GAMEPLAY milestone.

**Should what he detects follow his eyes too? Left by the Director for the ENEMIES milestone, 2026-12-23**, with the alert levels, the rounds and the conversations (his words: *"dar um peg no cone (e na detecção em si) pra ele ficar
vinculado diretamente aos olhos"*; the cone is done). Tied to the eyes of the MOMENT it is one switch, off: `INFILTRAITOR_SIGHT_FROM_EYES=1`. Nothing
on the player's side counts time, so waiting is free, and that opens a hole. Measured in the game: the same step, five tiles in front of a suspicious
guard, taken after 1, 2, ... 8 seconds of waiting, is seen 8 times of 8 today and 4 of 8 with the switch. On the alert whoever stands straight ahead of
him is out of his eyes 30 % of the time and a gap of a whole step opens after 1 to 2 s; a calm guard's eyes stay on him 95 to 100 % of it, so the worried
guard would be the easier one to pass. Proposed instead: **per turn, as the lean**: he picks where to look as the player's turn starts and holds it, so
head, beam and detection are one, and another look costs a turn. Its price: heads stop sweeping while the player thinks, and the calm acts that turn the
head must last the turn or leave the player's.

**Leaning on a wall he sees little (Director, 2026-12-23):** *"Quem encosta olha pra onde estiver a cabeça virada. [...] estarão relaxados, então a visão
vai ficar pequena, e mais focada no chão, dando oportunidade de passar despercebido."* A calm guard with a wall at his side leans on it now and then: one
card in four of his own deck, asked **as the player's turn starts** (`GuardEnemy.settle`, from `TurnController._settle_guards`) and held until the next, so
what he sees never depends on the moment and the opening lasts as long as the player thinks. At a post he stays for 2 or 3 of the player's turns, on a
round until he walks on. While he is there (`lean_step` ≠ ZERO) he looks where the wall has him facing (away from it, or along it at the neighbour), 2
tiles (`LEAN_REACH`), 60° (`LEAN_FOV_DEG`), half as sure (`LEAN_NOTICE`), and his head is bowed, so the drawn beam falls on the floor before his
feet. ⚠️ **Whoever needs what he sees asks `sight_angle_deg()`, `sight_fov_deg()` and `detection_range()`, never `facing_angle_deg` or
`fov_degrees`:** those are how he stands when he is off the wall. An alarm or a blow takes him off it facing the room (`leave_wall(true)`); a step, or the
end of his time, facing where he looked before. What holds him: `EdgeRegistry.holds_who_leans`. Measured in the game, the Agent crossing in front of him
two tiles away: a guard on his feet is suspicious before the crossing is over (0.10, 0.31, 0.59), one who leans never (0.10, then nothing); three tiles
away he does not notice at all. The numbers are GAMEPLAY's to tune.

**A guard with a pistol (2026-12-19).** In alert or chase with the agent in sight he raises it to the aim and follows him (`GuardEnemy.aim_cell`); in
the enemies' turn he then fires one round instead of walking (`EnemyPhaseController.shoot`). The shot is only drawn so far: no damage, no noise
(`ENEMIES_MASTER_PLAN` §12.20).

**A guard with a firearm, ruled (Director, 2026-12-19; `ENEMIES_MASTER_PLAN` §12.21, being built).** His rounds are the Agent's
(`ShotResolver`): they miss (forced, for both sides, until GAMEPLAY-01) and break what is behind. His turn has the Agent's plays, chosen by the
situation: with the agent in sight at its start he stands, raises and fires; seen only after his move, a long gun fires from the hip when
close and is raised to fire on the next turn when far, and a pistol fires in the turn it goes up. A long gun rises only in his own turn. In
CHASE he runs (the normal run, the weapon in both hands, at the hip when he stops).

**What the dev vision draws, and when.** Two things that may disagree, on purpose. The TILES are the rule: the sector he detects in, coloured by how
sure he is of each (`_draw_vision_tiles_body`, on `sight_angle_deg()`). The BEAM is his eyes. The tiles are redrawn only when what they draw changed
(`GuardEnemy._cone_inputs_changed()`: the sector's angle, `cell`, `state`, `lean_step`, the LOS data). ⚠️ **Anything new the tiles read must be added to
that key, or they freeze on screen while the simulation moves on.** The contract is DIAG-12's (2026-09-12): redrawing it all every frame cost ~27 ms on
the Moto g04s with nine idle guards. `INFILTRAITOR_CONE_REDRAW_ALWAYS=1` restores that for comparison. The beam is worked out every frame, and only while
the dev vision is on: outside it no line of sight is followed to draw anything.

**The beam leaves his eyes (Director, 2026-12-14) and is pegged to them (2026-12-23:** *"o giro do cone de visão está um pouco atrasado em relação à
cabeça"***).** `VisionCone3D` starts where the eyes are and goes where they look, the nod included, in the same frame, with nothing eased in between. They
are read off the head as it is DRAWN, the clip and every layer on it (`ActorMesh3D.follow_eyes()`, `eyes_moved`, `eyes_at`, `eyes_yaw`, `eyes_down`).
⚠️ That exists only inside `Skeleton3D.skeleton_updated`: Godot puts the unmodified pose back right after, so a head read from `_process` lacks what the
layers turned it by. `vision_angle` is no longer where he looks: it is where he turns his head TO.

- **The shape:** a flat top at eye height, a lower face down to the floor at the end of the reach, the sides and the far end. No contour lines; each plane
  has its own shade (yellow top, amber lower face, two oranges at the sides, reddish end); a panel of 3 x 3 px LED symbols that change every cycle of its
  curtain (`vision_beam3d.gdshader`).
- **Down and up:** from 8 to 18 degrees down the top comes down to the floor and the size closes to a leaning guard's (`GuardEnemy.beam_size`); steeper, it
  ends where he looks, at his feet if need be; above the level it goes up with him. On the alert it stays level: he runs and aims with his head down.
- **The walls:** it ends where the line meets the wall or the solid cell (`GuardEnemy.clear_to`), no longer at the nearest half tile. The rule still asks
  cell by cell (`can_see_cell`).
- What is eased is the reach and the width when the state changes. Appearance only: detection does not read it.

Takes: `capture.py --map PLAYGROUND --take vision_beam`, `--map WALL_LAB --take wall_turns`. Tests: `stealth_core_selftest` [7].

---

## Auditory Detection (NoiseSystem + TicSystem.evaluate_audio)

### Noise Generation

**From player movement:**
```
NOISE_CHANCE_WALK:    0.20   (20% chance per walk tile)
NOISE_INTENSITY_WALK: 0.5    (intensity 0–1)
NOISE_DECAY_PER_TURN: 0.25   (tile cleared after ~4 turns: 4 × 0.25 = 1.0)
```

**Guard movement noise (by state):**
```
GUARD_NOISE_CHANCE_BY_STATE:
    patrol:     [chance, intensity]
    suspicious: [higher chance, higher intensity]
    ...
```

### Noise Propagation

```
NOISE_RADIUS:  2 tiles (grid propagation via NoiseSystem)
HEARING_RADIUS: 2 tiles (guard perception radius in TicSystem.evaluate_audio)
Wall attenuation: 0.6× per wall crossed
```

### Noise Detection Thresholds

In `guard.hear_noise(noise_tile, perceived_intensity)`:

```gdscript
if perceived_intensity >= 0.60:
    → enter STATE_SUSPICIOUS + update last_known_cell
if perceived_intensity >= 0.25:
    → enter STATE_SUSPICIOUS (no last_known)
if perceived_intensity < 0.25:
    → ignored
```

---

## Guard-to-Guard Communication

Routed exclusively via signals in `room.gd` — never direct guard-to-guard.

### Signal Flow

```gdscript
guard.whistled → _on_guard_whistled
    ↓
guards ≤ 3 tiles away receive whistle
    ↓
enter STATE_SEARCH (escalate from SUSPICIOUS or lower)

guard.radioed → _on_guard_radioed
    ↓
all guards in room receive radio
    ↓
enter STATE_ALERT

_on_guard_alarmed
    ↓
all guards in room
    ↓
enter STATE_CHASE
```

**When signals are emitted:**
- `whistled` — emitted in `_enter_state()` when entering ALERT
- `radioed` — emitted in `_enter_state()` when entering CHASE
- `alarmed` — game event, fires globally when agent is detected with high certainty

---

## Guard Object Public API

### Setup Methods

```gdscript
func setup(tile_layer: TileMapLayer, offset: Vector2, id: String,
           route: Array[Vector2i], start_index: int = 0) -> void
    ## Initialize guard with starting route

func set_los_data(blocked_cells: Array[Vector2i], blocked_edges: Dictionary,
                  room_size: Vector2i, shadow_tiles: Dictionary) -> void
    ## Set the LoS, wall, and shadow data for pathfinding

func set_dev_vision(enabled: bool) -> void
    ## Enable/disable DEV_VISION mode (debug overlay)
```

### Detection Methods

```gdscript
func evaluate_detection(player_cell: Vector2i, vision_range: int,
                       blocked_cells: Array[Vector2i], blocked_edges: Dictionary,
                       close_warning_range: int, agent_ref: Node) -> Dictionary
    ## Returns: {detected: bool, visible: bool, raw_chance: float, angle_ratio: float, distance: int}

func observe_player(visible: bool, severity: int, player_cell: Vector2i) -> void
    ## severity 1 → SUSPICIOUS · 2 → ALERT · 3 → CHASE
    ## Never downgrades state

func hear_noise(noise_tile: Vector2i, perceived_intensity: float) -> void
    ## Process auditory detection
```

### Movement Methods

```gdscript
func choose_next_cell(occupied_cells: PackedVector2iArray,
                     blocked_cells: Array[Vector2i], blocked_edges: Dictionary,
                     player_cell: Vector2i, room_size: Vector2i) -> Vector2i
    ## Returns next cell for A* pathfinding

func move_to_cell_animated(new_cell: Vector2i, blocked_cells: Array[Vector2i],
                          blocked_edges: Dictionary, room_size: Vector2i) -> void
    ## ⚠️ FIRE-AND-FORGET: await returns immediately
```

### State Methods

```gdscript
func receive_alert(known_cell: Vector2i, target_state: String) -> void
    ## Force state to target_state with known cell

func tick_state() -> void
    ## Process state timers, de-escalation, etc.

func reset_to_route_start() -> void
    ## Reset to initial patrol route
```

---

## Turn Flow

```
AGENT TURN
  agent.step()
    ├─ emit step_finished signal
    ├─ TicSystem.evaluate() for each guard (before movement)
    │   → _apply_tic_result()
    ├─ NoiseSystem.emit() — 20% chance per walk
    └─ _process_audio_detection() — immediate auditory tic

ENEMY PHASE
  _process_audio_detection()
    ├─ persistent noises affect all guards
    └─ update guard.detection meters

  for each guard:
    TicSystem.evaluate() (tic before movement)
      → _apply_tic_result()
    
    guard.choose_next_cell(...) → pathfind
    guard.move_to_cell_animated(...) (await finishes)
    
    guard emits noise (GUARD_NOISE_CHANCE_BY_STATE)
    
    TicSystem.evaluate() (tic after movement)
      → _apply_tic_result()
    
    guard.tick_state()

  NoiseSystem.decay_all()
  turn_manager.finish_enemy_phase()
```

---

## Architectural Rules (Inviolable)

1. **Rule 4: Guard state transitions via `_enter_state()` only**
   - Never assign `state =` directly outside `_enter_state()`
   - State transitions are guarded, logged, and signal-emitting

2. **Communication via signals, never direct guard-to-guard**
   - All communication routed through `room.gd`
   - Enables centralized logging, testing, and future networked scenarios

3. **`_alert_meter` accumulates only in `_apply_tic_result()`**
   - Do not accumulate the global alert anywhere else in code
   - Single point of control for alert progression

---

## Planned from the liquids (M6, 2026-10-17/18) — `DESIGNED`, nothing built

Recorded here by the Director's rule of 2026-10-18 ("o que for de outras milestones pode deixar planejado"); the engine side is built
(`MATERIALS_MASTER_PLAN` §6, F3-F5), no guard reads it.

1. **Prints.** A guard near a liquid's footprint may notice it: the chance from the liquid (colour / contrast against the floor, smell),
   the distance, the guard's perception, the light on the cell, the print's age. A noticed print puts the guard in SUSPICION (through
   `_enter_state()`, Rule 4) and he FOLLOWS the trail (`DESIGN_MASTER_PLAN` §4.7). The prints are `FootprintMarks3D` records with a
   colour and a remaining life.
2. **What the agent carries.** The biohazard STAIN (`LiquidAgentStatus.marked`, 5 turns) and the nuclear GLOW (`light.agent`: a tactical
   light that follows the agent and already raises its exposure) are clues a guard who sees the agent reacts to; the reaction is to design.
3. **Guards in liquids.** Today only the agent has a dose, a wading cost, a sink in quicksand and a fire on the body (`LiquidAgentStatus`).
   A guard walks a liquid like dry floor (his feet already rest on the pit's bed or the quicksand's surface: `ROOF_MASTER_PLAN` v0.52).
   To decide: whether guards path around harmful liquids, wade, sink, catch fire from oil or lava, and whether a liquid is a trap the
   player can lure a guard into.
4. **Noise and smell.** A splash already goes through `NoiseSystem`; the liquids' `smell` value has no reader.

## Planned from the faction dress and the distractions (2026-10-23) — `DESIGNED`, nothing built

Owner of the guard side of `DESIGN_MASTER_PLAN` §2.2 (CAUGHT / ALERT), §5.4 (distractions) and §15 (the tech tree's enemy counters).

- **Wire the noise pipeline first.** As of 2026-08-30, `NoiseSystem.emit()` had no caller, and the noise → detection bonus counted only when
  the guard already saw the Agent (`result.visible`), which is backwards for stealth. Every distraction (stone, clock, remote, scenery) is a
  noise event at a point, so this is their common dependency.
- **INVESTIGATE:** go to the source, look, return. A repeated trick in the same zone in the same mission raises SUSPICION and a step of alert.
  Thrown objects and blinded cameras are evidence (§4.7).
- **Uniform and access:** recognition up close, at checkpoints and in the GU next to an officer; standing per faction (no access / access /
  wanted); a wanted Agent means a shootout; the alert climbs across scenarios.
- **Counters:** the factions field the tech tree's counters in the next stage, the Agent's most-used technique first, always telegraphed.
- **Perches and the rope** (`DESIGN` §10.0): an Agent on a perch is seen only by a guard who looks up (from a set alert, with a flashlight) or by
  a drone; a traversal over a wall forces the guards to path around; the rope's throw is a noise.

## Related Documentation

- **`CLAUDE.md`** (repo root) — architectural invariants and workflow (it replaced the retired OPERATOR_CONTEXT on 2026-07-27)
- **ARCHITECTURE.md** — High-level system relationships
- **docs/systems/perception.md** — Visual detection details (FOV, LOS, geometry)
- **docs/systems/noise.md** — Audio propagation mechanics
- **docs/systems/movement.md** — Grid navigation and A\* pathfinding
