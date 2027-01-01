## ScenarioRunner — a measured session a finger does not have to perform.
##
## TEL-06a (DEVICE_DIAGNOSTICS_MASTER_PLAN §14). The benchmark detonates by
## calling `detonate_active()` directly, so it never ran the framing, zoom or pan
## a player does, and DIAG-16 (§10.16) showed those decide the board's cost more
## than the blast does. A scenario is a list of the steps a human would take,
## written as DATA and run through the same Room entry points the HUD and the
## camera gestures reach.
##
## FORMAT — one `DevFlags` value, `SCENARIO`, steps separated by `;` (or newlines):
##
##     SCENARIO=framing portrait; centre agent; zoom 0.5; wait 20; mark z050; quit
##
##   framing portrait|landscape|desktop   M portrait, M landscape (§13 Q5 (a)), or D
##   zoom <z>                             through the camera's own clamp
##   centre agent | centre <x>,<y>        camera onto the agent or a GU
##   wait <seconds>                       real time
##   frames <n>                           rendered frames
##   mark <label>                         a `scenario.mark` boundary for the analyzer
##   window <W>x<H>                       desktop only: emulate a phone's aspect
##   detonate <index>                     dev grenade #index, camera on it, menu path;
##                                        waits for the blast to end (TEL-06b)
##   throw <index> <x,y>                  RETIRE-2: dev grenade #index THROWN to the GU x,y through the real
##                                        throw (the agent's release, the arc, the landing hop, the roll, the
##                                        fuse, the blast); returns at once, so follow it with `frames`/`capture_at`
##   aim <x,y>                            RETIRE-2D: the grenade targeting preview on a GU (the perimeter, the dome, the arc, the shrapnel
##                                        rays, the footprint and the virtual grenade), as a player aiming; stays open
##   canvas_check <name>                  RETIRE-2D: prints `[CANVAS-CHECK] <name> examined=N canvas=M <names>`: how many overlays that
##                                        have a 3D target there are, and which of them are painting the 2D canvas instead
##   capture <name>                       the root viewport to captures/<name>.png
##                                        (the external files dir on Android)
##   capture_at <beat> <offset> <name>    RENDER3D R3D-0: ARM a capture for INSIDE the
##                                        next blast — taken <offset> after the Room
##                                        names <beat> (`Room.blast_beat`). The beat
##                                        is written with `_` for a space
##                                        (`SOOT_FADE`); the offset is frames (`2f`)
##                                        or seconds of process delta (`1.5s`) — the
##                                        clock the consequence channel and the
##                                        embers age on, so a 2D and a 3D run at
##                                        very different frame times photograph the
##                                        same moment of the effect. Arm it BEFORE
##                                        `detonate`, which returns only once the
##                                        blast is over.
##   probe <name>                         RENDER3D R3D-0: a `BoardProbe` dump of the
##                                        voxel state to probes/<name>.txt (same dir
##                                        as capture); compare with board_probe.py
##   alloc objects|packed|bytes <count>   RENDER3D R3D-0 instrument: hold <count>
##                                        `Voxel` objects / packed int32 cells / bytes
##                                        until quit, for --mem-poll to read
##   container_stats <name>               R3D-CLAIMS C2: prints how many released containers were converted back to full
##                                        `Voxel` objects and how many single handles were made (`VoxelContainer.Stats`)
##   probe_store <name>                   RENDER3D R3D-1b: the same dump, read from the
##                                        shadow `VoxelStore` (`VOXEL_STORE=1`)
##   shoot <guard index>                  R3D-1b gate: a shot through the menu entry points
##                                        needs that guard to exist (GLASS has none: the step aborts the scenario)
##   reload                               R3D-1b gate: F2's `load_map()` on the current map
##   save_restore                         R3D-1b gate: SaveState capture → reload → restore
##   perspective N|E|S|W                  R3D-1b gate: a rotation through `_set_perspective()`
##   view_mode dev|light|heat|numbers|ruler   flips one analysis aid, through the same toggles the HUD and the
##                                        F-keys reach (the dev overlays under a camera yaw need a scenario to
##                                        switch them on; call it again to flip it back)
##   pick_check <name>                    touch picking in the CURRENT view: the centre of every on-screen cell
##                                        goes through the real pick (`_screen_to_tile`) and must come back as that
##                                        cell (or the standing prop that covers it); prints `[PICK-CHECK]`
##                                        (tools/persistent/pick_gate.py reads it)
##   world_check <name>                   the maths the air overlays (tracer, throw arc, aim dome, lamps) stand on, in the
##                                        CURRENT view: where `WorldCanvas3D.lift()` puts fixed points (world state, must
##                                        not move with the view) and whether `screen_axes()` is what the camera really
##                                        does to a grid step; prints `[WORLD-CHECK]` (tools/persistent/world_gate.py)
##   relight                              R3D-13: the map-wide light repaint on the CURRENT world,
##                                        in place — what a rotation or a restore runs, without
##                                        either (a probe before and after names what the
##                                        incremental light left different from a full relight)
##   flood <mode>                         MATERIALS F12 feasibility bench: the WHOLE playable floor under water, as one body.
##                                        plane05 / plane025 = a `FluidPlane` of 0.5 / 0.25 GU cells (no walls: every cell is active, the
##                                        upper bound) driven by a source, ticked every 0.3 s, drawn by a driven `LiquidSheet3D`;
##                                        ch1 / ch4 / ch8 = that many copies of PIPE_LAB's real channel (1.5 x 10 GU, 0.5 GU cells since F8, source + drain,
##                                        ch8q = 8 of them at the old 0.25 GU cells,
##                                        closed curb), each with its own driven sheet: the M6 F8 cost of N bodies;
##                                        level = one flat sheet and no sim (the "level model"); off = remove it. Prints `[FLOOD]` lines
##                                        (`Room.scenario_flood`)
##   struct_audit                         ROOF_MASTER_PLAN RF-G G3: asks `StructuralSupport` about EVERY standing voxel of the map and prints how many have no support
##                                        (an intact map must say 0) and what the walk cost (`Room.scenario_struct_audit`)
##   struct_cut                           RF-G G3 bench: dev flag `STRUCT_CUT=<material>,<levels>` destroys the foot of every voxel of that material, then the support service runs
##   roof_gravity                         ROOF_MASTER_PLAN v0.28: every soft roof (fabric) lets go under gravity alone and
##                                        becomes a cloth hanging from what held it (`Room.scenario_roof_gravity`)
##   passages <label>                     RENDER3D R3D-1c: every edge's passage class, as a
##                                        count and a digest
##   occ_bench <x,y> <x,y> <reps>         R3D-7 instrument: put the agent on the two cells in turn <reps>
##                                        times through the real occlusion path (`_recompute_occlusion`),
##                                        one frame apart, and print the set / 3D cutaway / total cost
##   place_guard <i> <x,y>                R3D-7: guard <i> onto a cell (position only), vision refreshed
##   choke <i>                            MOVEMENT §4.2: the agent, beside guard <i> and behind him, takes him in the chokehold (`Chokehold`); returns when it is over
##   snap <i>                             MOVEMENT §4.2: the agent, beside guard <i> and not before him, breaks his neck (`Chokehold.snap`); returns when it is over
##   lay <i> <clip>                       guard <i> lies knocked out as <clip> (`club_ko_back_3`) leaves him, on the free cell nearest before the agent, his back to him: a bench for `tie`
##   thing <n|e|s|w> <floor|table>        MOVEMENT §11.3 I6: a small thing (a stand-in) on the floor of the agent's cell, or on what stands that side of it
##   pick_up                              the agent takes the thing of his cell and puts it in his pocket (`PickUp`); returns when it is over
##   put <n|e|s|w> <floor|table>          the agent takes a small thing out of his pocket or his pack and puts it there (`PickUp.put`); returns when it is over
##   use_device <kind> <n|e|s|w>          MOVEMENT §11.3 H6, H7: the agent takes a device (`DeviceScene.KINDS`) out, uses it that way and puts it away (`DeviceUse`); returns when it is over
##   wall_button <n|e|s|w>                MOVEMENT §11.3 I1: a button (a stand-in) on that wall of the agent's cell
##   control <kind> <n|e|s|w>             MOVEMENT §11.3 I2, I3, I4: a lever, a valve or a terminal (`ControlScene.KINDS`) on that side of the agent's cell; the one before it goes
##   use_control                          the agent works it, and back the next time (`ControlUse`); returns when it is over
##   lock <n|e|s|w>                       MOVEMENT §11.3 I5: a locked door on that wall of the agent's cell
##   pick_lock                            the agent opens it with a wrench and a pick (`LockUse`); returns when it is over
##   press                                the agent pushes the button in his cell (`WallPress`); returns when it is over
##   tie <i>                              MOVEMENT §4.2: the agent, beside guard <i> who lies knocked out, ties his wrists and ankles (`ZipTies`); returns when it is over
##   search <i>                           MOVEMENT §11.3 I5: the agent, beside guard <i> who lies knocked out or dead, searches him (`BodySearch`); returns when it is over
##   cover_dump <file>                    writes what covers who stands in each GU of the map (`Room.cover_at`), as JSON (`ScenarioSteps.scenario_cover_dump`)
##   walk <x,y>                           MOVEMENT MV-4: the agent walks to a cell the way a tap orders it (`Room.scenario_walk_agent`:
##                                        the real path, the AP spent); fails when the cell is unreachable or the AP is short
##   turn <x,y>                           the FIRST tap on a destination: the idle agent turns toward the cell (no move)
##   click <left|right> <x,y>             the mouse button pressed and let go over a cell, through the game's own input, as a player's
##   key <action>                         the key bound to an input action (`ui_grenade_mode`, `ui_weapon_pistol`, `ui_accept`), pressed the same way
##   menu <row>                           a row of the context menu that is up, clicked where it is drawn (`look`, `grenade`, `weapon`, `pistol`... of `AgentMenuController`; `action`, `second` of
##                                        the shot's and the strike's; `cancel`); fails when no such row is up
##   dress <uniform|black>                the Agent in that dress at once, with no card over him (`key ui_dress` changes it as a player does)
##   actor_bench <agent|agent_*> <n>     dev viability test: n live rigs of the shipped agent or a Tripo Agent on
##                                        the board, lit its way (`ActorViabilityBench`), draw calls printed after 30 frames
##   quit                                end the process (the harness waits on it)
##
## EVERY STEP IS ON THE TIMELINE as `scenario.step`, which is what lets one analyzer
## cut windows out of a scripted run and a hand run the same way.
##
## ⚠️ LOUD ON A BAD SCENARIO. `parse()` rejects the WHOLE scenario on the first bad
## step rather than skipping it. A skipped `zoom` would leave every later window
## measuring the previous zoom under a mark that names a different one — a table
## that is wrong and looks right.
##
## TEL-06b adds the action steps (aim, confirm, end turn) once the analyzer exists.
extends Node

## op -> how many arguments it takes. `mark` takes the rest of the line.
const ARITY: Dictionary = {
	"framing": 1, "zoom": 1, "centre": 1, "wait": 1, "frames": 1,
	"mark": -1, "window": 1, "capture": 1, "detonate": 1, "quit": 0,
	"probe": 1, "alloc": 2, "capture_at": 3, "throw": 2, "aim": 1, "aim_cancel": 0, "canvas_check": 1,
	"probe_store": 1, "guard_back": 1, "guard_front": 1, "guard_face": 2, "guard_state": 2, "guard_lean": 2, "swing": 1, "strike": 1, "strike_super": 1, "choke": 1, "snap": 1, "tie": 1, "search": 1, "wall_button": 1, "press": 0, "thing": 2, "put": 2, "use_device": 2, "control": 2, "use_control": 0, "lock": 1, "pick_lock": 0, "pick_up": 0, "lay": 2, "shoot": 1, "shoot_aimed": 1, "weapon": 1, "attach": 1, "shot_aim": 1, "shot_cancel": 0, "draw": 1, "stance": 1, "trigger": 0, "reload": 0, "save_restore": 0, "perspective": 1, "relight": 0, "view_mode": 1,
	"container_stats": 1, "gfx_census": 1, "gpu_alloc": 1, "passages": 1, "mirror_check": 1, "ground_check": 1, "pick_check": 1, "world_check": 1, "occ_bench": 3, "place_guard": 2, "walk": 1, "turn": 1, "click": 2, "key": 1, "menu": 1, "posture": 1, "dress": 1, "cover_dump": 1, "actor_bench": 2, "decal_wall": 2,
	"skylight_hit": 0, "roof_gravity": 0, "flood": 1, "struct_audit": 0, "struct_cut": 0, "alert_reset": 0, "new_turn": 0, "end_turn": 0, "profile": -1, "hud": 1, "frame": -1, "frame_check": 1, "still": -1, "shake": 1, "rail": 1, "take": 1,
}
## CAPTURE_RAILS §7.5 — the cell arguments an `@id` may name, by op and token index (0 = the op). `substitute_anchors()` turns each
## into the anchor's raw ground cell BEFORE parsing, so the event and the camera read the same anchor.
const CELL_TOKENS: Dictionary = {"throw": [2], "aim": [1], "centre": [1], "place_guard": [2], "walk": [1], "turn": [1], "click": [2], "decal_wall": [2], "occ_bench": [1, 2]}
## CAPTURE_RAILS (§8.1): framing modes and views of `frame` / `still`.
const FRAME_MODES: PackedStringArray = ["wide", "detail", "close", "fit"]
const VIEWS: PackedStringArray = ["N", "E", "S", "W"]
const DeviceSceneRef = preload("res://godot/scripts/geometry/device_scene.gd")
const ControlSceneRef = preload("res://godot/scripts/geometry/control_scene.gd")
const ActorViabilityBenchRef = preload("res://godot/scripts/debug/actor_viability_bench.gd")
const ScenarioDrawRef = preload("res://godot/scripts/systems/scenario_draw.gd")  ## waits for a drawn frame, never forever (an occluded harness window draws nothing)
const VIEW_MODES: PackedStringArray = ["dev", "light", "heat", "numbers", "ruler", "layout"]
const FRAMINGS: PackedStringArray = ["portrait", "landscape", "desktop"]
const ALLOC_KINDS: PackedStringArray = ["objects", "packed", "bytes"]
const BEAT_TOKEN_PATTERN: String = "^[A-Za-z0-9_]+$"


## `{"steps": Array, "error": String}` — `error` is empty exactly when the whole
## scenario is valid, and `steps` is empty whenever it is not.
static func parse(text: String) -> Dictionary:
	var steps: Array = []
	for chunk in text.replace("\n", ";").split(";", false):
		var raw: String = chunk.strip_edges()
		if raw.is_empty():
			continue
		var tokens: PackedStringArray = raw.split(" ", false)
		var op: String = tokens[0].to_lower()
		var arg: String = tokens[1] if tokens.size() > 1 else ""
		var step: Dictionary = {"op": op, "text": raw}
		var err: String = ""
		if not ARITY.has(op):
			err = "unknown step '%s'" % op
		elif int(ARITY[op]) >= 0 and tokens.size() - 1 != int(ARITY[op]):
			err = "'%s' takes %d argument(s), got %d" % [op, int(ARITY[op]), tokens.size() - 1]
		else:
			err = _parse_args(op, arg, tokens, step)
		if not err.is_empty():
			return {"steps": [], "error": "step %d '%s': %s" % [steps.size() + 1, raw, err]}
		steps.append(step)
	if steps.is_empty():
		return {"steps": [], "error": "no steps"}
	return {"steps": steps, "error": ""}


## Run parsed steps against a Room. Returns when the last step has run, or at the
## first step that cannot (reported loudly, marked `scenario.abort`, and on a desktop the process exits with code 1).
func run(room: Node, steps: Array) -> void:
	Telemetry.event("scenario.start", {"steps": steps.size()})
	print("[SCENARIO] %d step(s)" % steps.size())
	for i in range(steps.size()):
		var step: Dictionary = steps[i]
		Telemetry.event("scenario.step", {"i": i + 1, "step": str(step["text"])})
		print("[SCENARIO] %d/%d %s" % [i + 1, steps.size(), step["text"]])
		var ok: bool = await _execute(room, step)
		if not ok:
			Telemetry.event("scenario.abort", {"i": i + 1})
			## A desktop harness waits for the process to end, and an aborted scenario never reaches its `quit`: it sat there
			## until the harness's own timeout (measured: `shoot 0` on GLASS, which has no guard, hung a capture for 120 s).
			## So it ends with a non-zero code. A handset keeps running: the device harness reads the log and force-stops.
			if not OS.has_feature("mobile"):
				print("[SCENARIO] ABORT at step %d/%d — exiting with code 1" % [i + 1, steps.size()])
				room.get_tree().quit(1)
			return
	Telemetry.event("scenario.end")


## `{text, error}`: every `@id` in a cell argument (CELL_TOKENS) becomes "x,y", the anchor's raw ground cell (`MapLayout.ground_cell`).
## Other `@` tokens (the targets of `frame` / `still`) are left for the op itself.
static func substitute_anchors(text: String, layout: RefCounted, room: Object = null) -> Dictionary:
	var out: PackedStringArray = []
	for chunk in text.replace("\n", ";").split(";", false):
		var tokens: PackedStringArray = chunk.strip_edges().split(" ", false)
		if tokens.is_empty():
			continue
		var op: String = tokens[0].to_lower()
		for idx in CELL_TOKENS.get(op, []):
			if int(idx) < tokens.size() and tokens[int(idx)].begins_with("@"):
				if layout == null:
					return {"text": "", "error": "'%s' names %s but the map has no layout" % [chunk.strip_edges(), tokens[int(idx)]]}
				var gc: Dictionary = layout.call("ground_cell", tokens[int(idx)], room)
				if not gc["ok"]:
					return {"text": "", "error": "'%s': %s" % [chunk.strip_edges(), gc["error"]]}
				tokens[int(idx)] = "%d,%d" % [gc["cell"].x, gc["cell"].y]
		out.append(" ".join(tokens))
	return {"text": "; ".join(out), "error": ""}


static func _parse_args(op: String, arg: String, tokens: PackedStringArray,
		step: Dictionary) -> String:
	match op:
		"framing":
			if not FRAMINGS.has(arg):
				return "framing takes portrait, landscape or desktop"
			step["framing"] = arg
		"zoom":
			if not arg.is_valid_float() or float(arg) <= 0.0:
				return "zoom takes a positive number"
			step["zoom"] = float(arg)
		"centre":
			if arg == "agent":
				step["cell"] = "agent"
			else:
				var parts: PackedStringArray = arg.split(",")
				if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
					return "centre takes 'agent' or a GU as x,y"
				step["cell"] = Vector2i(int(parts[0]), int(parts[1]))
		"wait":
			if not arg.is_valid_float() or float(arg) < 0.0:
				return "wait takes a number of seconds >= 0"
			step["seconds"] = float(arg)
		"gpu_alloc":
			if not arg.is_valid_int() or int(arg) <= 0:
				return "gpu_alloc takes a whole number of MiB > 0"
			step["mib"] = int(arg)
		"frames":
			if not arg.is_valid_int() or int(arg) < 0:
				return "frames takes a whole number >= 0"
			step["frames"] = int(arg)
		"mark":
			if tokens.size() < 2:
				return "mark takes a label"
			step["label"] = "_".join(tokens.slice(1))
		"window":
			var size: PackedStringArray = arg.to_lower().split("x")
			if size.size() != 2 or not size[0].is_valid_int() or not size[1].is_valid_int() \
					or int(size[0]) <= 0 or int(size[1]) <= 0:
				return "window takes WxH in pixels"
			step["size"] = Vector2i(int(size[0]), int(size[1]))
		"profile":
			if tokens.size() < 2 or tokens.size() > 3:
				return "profile takes a profile name and an optional shape (portrait / landscape)"
			step["profile"] = arg
			step["shape"] = tokens[2] if tokens.size() == 3 else ""
		"rail", "take":
			if arg.is_empty():
				return "%s takes an id (authored, or overview / region:<id> / poi:<id>)" % op
			step["id"] = arg
		"hud", "shake":
			if not (arg == "on" or arg == "off"):
				return "%s takes on or off" % op
			step["on"] = arg == "on"
		"frame", "still":
			var rest: PackedStringArray = tokens.slice(1)
			if op == "still":
				if rest.size() < 1 or not rest[0].is_valid_filename() or rest[0].contains("."):
					return "still takes a file name, a mode, target(s) and an optional view (N/E/S/W/all)"
				step["name"] = rest[0]
				rest = rest.slice(1)
			if rest.size() < 2 or not FRAME_MODES.has(rest[0]):
				return "%s takes a mode (wide, detail, close, fit) and at least one target (@id, a region, @map)" % op
			step["mode"] = rest[0]
			rest = rest.slice(1)
			step["view"] = ""
			var last: String = rest[rest.size() - 1].to_upper()
			if rest.size() > 1 and (VIEWS.has(last) or (op == "still" and last == "ALL")):
				step["view"] = last
				rest = rest.slice(0, rest.size() - 1)
			step["targets"] = Array(rest)
			if step["mode"] != "fit" and rest.size() != 1:
				return "%s %s takes one target (fit takes several)" % [op, step["mode"]]
		"capture", "probe", "probe_store", "container_stats", "gfx_census", "passages", "mirror_check", "ground_check", "pick_check", "world_check", "canvas_check", "frame_check":
			if not arg.is_valid_filename() or arg.contains("."):
				return "%s takes a file name (letters, digits, _ or -)" % op
			step["name"] = arg
		"aim":
			var axy: PackedStringArray = arg.split(",")
			if axy.size() != 2 or not axy[0].is_valid_int() or not axy[1].is_valid_int():
				return "aim takes a GU as x,y"
			step["cell"] = Vector2i(int(axy[0]), int(axy[1]))
		"guard_face":
			if not arg.is_valid_int() or int(arg) < 0 or not tokens[2].is_valid_float():
				return "guard_face takes a guard index >= 0 and a grid angle in degrees"
			step["index"] = int(arg)
			step["degrees"] = float(tokens[2])
		"guard_state":
			if not arg.is_valid_int() or int(arg) < 0 or not ["patrol", "suspicious", "alert", "chase", "search"].has(tokens[2]):
				return "guard_state takes a guard index >= 0 and patrol, suspicious, alert, chase or search"
			step["index"] = int(arg)
			step["state"] = tokens[2]
		"thing", "put":
			if not ["n", "e", "s", "w"].has(arg) or not ["floor", "table"].has(tokens[2]):
				return "%s takes n, e, s or w, and floor or table" % op
			step["mode"] = arg
			step["on"] = tokens[2]
		"use_device":
			if not DeviceSceneRef.KINDS.has(arg) or not ["n", "e", "s", "w"].has(tokens[2]):
				return "use_device takes %s, and n, e, s or w" % "|".join(PackedStringArray(DeviceSceneRef.KINDS.keys()))
			step["kind"] = arg
			step["mode"] = tokens[2]
		"control":
			if not ControlSceneRef.KINDS.has(arg) or not ["n", "e", "s", "w"].has(tokens[2]):
				return "control takes %s, and n, e, s or w" % "|".join(PackedStringArray(ControlSceneRef.KINDS.keys()))
			step["kind"] = arg
			step["mode"] = tokens[2]
		"lay":
			if not arg.is_valid_int() or int(arg) < 0:
				return "lay takes a guard index >= 0 and a clip"
			step["index"] = int(arg)
			step["clip"] = tokens[2]
		"guard_lean":
			if not arg.is_valid_int() or int(arg) < 0 or not tokens[2].is_valid_int() or int(tokens[2]) < 0:
				return "guard_lean takes a guard index >= 0 and a number of turns (0: off the wall)"
			step["index"] = int(arg)
			step["turns"] = int(tokens[2])
		"place_guard":
			if not arg.is_valid_int() or int(arg) < 0:
				return "place_guard takes a guard index >= 0 and a cell x,y"
			var gxy: PackedStringArray = tokens[2].split(",")
			if gxy.size() != 2 or not gxy[0].is_valid_int() or not gxy[1].is_valid_int():
				return "place_guard takes a guard index >= 0 and a cell x,y"
			step["index"] = int(arg)
			step["cell"] = Vector2i(int(gxy[0]), int(gxy[1]))
		"walk", "turn":
			var wxy: PackedStringArray = arg.split(",")
			if wxy.size() != 2 or not wxy[0].is_valid_int() or not wxy[1].is_valid_int():
				return "%s takes a cell as x,y" % op
			step["cell"] = Vector2i(int(wxy[0]), int(wxy[1]))
		"click":
			var cxy: PackedStringArray = tokens[2].split(",")
			if not ["left", "right"].has(arg) or cxy.size() != 2 or not cxy[0].is_valid_int() or not cxy[1].is_valid_int():
				return "click takes left|right and a cell as x,y"
			step["button"] = arg
			step["cell"] = Vector2i(int(cxy[0]), int(cxy[1]))
		"key":
			if not InputMap.has_action(arg):
				return "no input action '%s'" % arg
			step["action"] = arg
		"menu":
			step["row"] = arg
		"cover_dump":
			step["file"] = arg
		"posture":
			if not ["standing", "crouch", "prone"].has(arg):
				return "posture takes standing|crouch|prone"
			step["posture"] = arg
		"dress":
			if not Agent.DRESSES.has(arg):
				return "dress takes %s" % "|".join(PackedStringArray(Agent.DRESSES.keys()))
			step["dress"] = arg
		"actor_bench":
			if not (arg == "agent" or arg.begins_with("agent_")) or not tokens[2].is_valid_int() or int(tokens[2]) < 1 or int(tokens[2]) > 64:
				return "actor_bench takes agent|agent_<light|full|base>_<female|male>[_nocoat|_unmasked][_tint][_f0.._f3][_nokeys][_clip_<id>] and a count 1..64"
			step["model"] = arg
			step["count"] = int(tokens[2])
		"occ_bench":
			for k: int in [1, 2]:
				var xy: PackedStringArray = tokens[k].split(",")
				if xy.size() != 2 or not xy[0].is_valid_int() or not xy[1].is_valid_int():
					return "occ_bench takes two cells as x,y"
				step["cell%d" % k] = Vector2i(int(xy[0]), int(xy[1]))
			if not tokens[3].is_valid_int() or int(tokens[3]) < 1:
				return "occ_bench takes a repetition count >= 1"
			step["reps"] = int(tokens[3])
		"capture_at":
			if RegEx.create_from_string(BEAT_TOKEN_PATTERN).search(arg) == null:
				return "capture_at takes a beat name (letters, digits, _ for a space)"
			var offset: String = tokens[2].to_lower()
			var amount: String = offset.left(-1)
			if offset.ends_with("f") and amount.is_valid_int() and int(amount) >= 0:
				step["frames"] = int(amount)
			elif offset.ends_with("s") and amount.is_valid_float() and float(amount) >= 0.0:
				step["seconds"] = float(amount)
			else:
				return "capture_at takes an offset in frames (2f) or seconds (1.5s), >= 0"
			if not tokens[3].is_valid_filename() or tokens[3].contains("."):
				return "capture_at takes a file name (letters, digits, _ or -)"
			step["beat"] = arg.to_upper().replace("_", " ")
			step["name"] = tokens[3]
		"detonate":
			if not arg.is_valid_int() or int(arg) < 0:
				return "detonate takes a dev grenade index >= 0"
			step["index"] = int(arg)
		"decal_wall":
			var wall_gu: PackedStringArray = tokens[2].split(",")
			if not arg.is_valid_identifier() or wall_gu.size() != 2 or not wall_gu[0].is_valid_int() or not wall_gu[1].is_valid_int():
				return "decal_wall takes a material id and a GU as x,y"
			step["material"] = arg
			step["cell"] = Vector2i(int(wall_gu[0]), int(wall_gu[1]))
		"throw":
			var target: PackedStringArray = tokens[2].split(",")
			if not arg.is_valid_int() or int(arg) < 0 or target.size() != 2 or not target[0].is_valid_int() \
					or not target[1].is_valid_int():
				return "throw takes a dev grenade index >= 0 and a GU as x,y"
			step["index"] = int(arg)
			step["cell"] = Vector2i(int(target[0]), int(target[1]))
		"shoot", "shoot_aimed", "shot_aim", "strike", "strike_super", "choke", "snap", "tie", "search":
			if not arg.is_valid_int() or int(arg) < 0:
				return "%s takes a guard index >= 0" % op
			step["index"] = int(arg)
		"guard_back", "guard_front":
			if not arg.is_valid_int() or int(arg) < 0:
				return "guard_back takes a guard index >= 0"
			step["mode"] = arg
		"wall_button", "lock":
			if not ["n", "e", "s", "w"].has(arg):
				return "%s takes n, e, s or w" % op
			step["mode"] = arg
		"swing":
			var fall: String = arg.trim_prefix("strong:")
			if not ["weak", "strong", "disarm"].has(arg) and not (arg.begins_with("strong:") and fall.is_valid_int()):
				return "swing takes weak, disarm, strong or strong:<fall 1-6>"
			step["mode"] = arg
		"weapon", "draw":
			if not arg.is_valid_identifier():
				return "%s takes a weapon id (shotgun, assault_rifle, pistol)" % op
			step["weapon"] = arg
		"stance":
			if not ["hip", "aimed"].has(arg):
				return "stance takes hip or aimed"
			step["mode"] = arg
		"attach":
			if not arg.is_valid_identifier():
				return "attach takes an attachment id or none"
			step["attachment"] = arg
		"flood":
			if not ["off", "level", "plane05", "plane025", "ch1", "ch4", "ch8", "ch8q"].has(arg.to_lower()):
				return "flood takes off, level, plane05, plane025, ch1, ch4, ch8 or ch8q"
			step["mode"] = arg.to_lower()
		"view_mode":
			if not VIEW_MODES.has(arg.to_lower()):
				return "view_mode takes dev, light, heat, numbers, ruler or layout"
			step["mode"] = arg.to_lower()
		"perspective":
			if not ["N", "E", "S", "W"].has(arg.to_upper()):
				return "perspective takes N, E, S or W"
			step["direction"] = arg.to_upper()
		"alloc":
			if not ALLOC_KINDS.has(arg):
				return "alloc takes objects, packed or bytes"
			if not tokens[2].is_valid_int() or int(tokens[2]) <= 0:
				return "alloc takes a count > 0"
			step["kind"] = arg
			step["count"] = int(tokens[2])
	return ""


func _execute(room: Node, step: Dictionary) -> bool:
	## HERITAGE T3: the ops that act on the room live in `ScenarioSteps` (room.gd -> controllers/scenario_steps.gd).
	var steps: Node = room.call("scenario_steps") if room.has_method("scenario_steps") else room
	match str(step["op"]):
		"framing":
			if not room.has_method("set_framing"):
				return _fail(step, "Room has no set_framing()")
			room.call("set_framing", step["framing"], "scenario")
		"zoom":
			if not room.has_method("set_camera_zoom"):
				return _fail(step, "Room has no set_camera_zoom()")
			room.call("set_camera_zoom", step["zoom"], "scenario")
		"centre":
			if not room.has_method("centre_camera_on"):
				return _fail(step, "Room has no centre_camera_on()")
			room.call("centre_camera_on", step["cell"])
		"wait":
			await room.get_tree().create_timer(float(step["seconds"])).timeout
		"frames":
			for _f in range(int(step["frames"])):
				await room.get_tree().process_frame
		"mark":
			Telemetry.event("scenario.mark", {"label": step["label"]})
		"gpu_alloc":
			## PB-2: a known GPU allocation, to read the driver's total against it.
			GfxCensus.gpu_alloc(int(step["mib"]))
		"gfx_census":
			## PERFORMANCE_BUDGET PB-2: who owns the graphics memory (textures, meshes, render targets by category).
			GfxCensus.report(room.get_tree().root, str(step["name"]))
		"container_stats":
			## R3D-CLAIMS C2: how many released containers had to be converted back to full objects, how many single handles were
			## made, and which containers (the first 64) — what reads the board whole shows here as a number, not as ~270 MB.
			var cstats = VoxelContainer.Stats
			print("[CONTAINER-STATS] %s — converted %d container(s) (%d voxels), %d single handle(s), first converted: %s" % [
				step["name"], cstats.converted, cstats.converted_voxels, cstats.handles, ", ".join(PackedStringArray(cstats.converted_ids.keys())).left(400)])
			var ranked: Array = cstats.callers.keys()
			ranked.sort_custom(func(a, b): return int(cstats.callers[a][1]) > int(cstats.callers[b][1]))
			for who in ranked.slice(0, 12):
				print("[CONTAINER-STATS]   %-62s %5d container(s) %8d voxel(s)" % [who, cstats.callers[who][0], cstats.callers[who][1]])
		"window":
			if OS.has_feature("mobile") or DisplayServer.is_touchscreen_available():
				## The OS window IS the screen on a handheld; there is nothing to resize.
				push_warning("[ScenarioRunner] '%s' ignored on a handheld" % step["text"])
			else:
				DisplayServer.window_set_size(step["size"])
				await room.get_tree().process_frame
		"profile":
			var perr: String = room.call("capture").call("apply_profile", step["profile"], step["shape"])
			if not perr.is_empty():
				return _fail(step, perr)
			for _f in range(3):
				await room.get_tree().process_frame
		"hud":
			room.call("capture").call("set_hud", step["on"])
		"rail":
			var ml_r: RefCounted = room.get("map_layout")
			var rerr: String = await room.call("capture").call("play_rail", ml_r.call("rail", step["id"]) if ml_r != null else {})
			if not rerr.is_empty():
				return _fail(step, rerr)
		"take":
			return await _run_take(room, step)
		"shake":
			room.call("capture").call("set_shake", step["on"])
		"frame":
			var ferr: String = room.call("capture").call("frame", step["targets"], step["mode"], step["view"])
			if not ferr.is_empty():
				return _fail(step, ferr)
			await ScenarioDrawRef.next_drawn_frame(get_tree())
		"frame_check":
			await ScenarioDrawRef.next_drawn_frame(get_tree())
			var fc: Dictionary = room.call("capture").call("frame_check", step["name"])
			if not fc["ok"]:
				return _fail(step, str(fc["error"]))
		"still":
			var views: Array = VIEWS if step["view"] == "ALL" else [step["view"]]
			for v: String in views:
				var serr: String = room.call("capture").call("frame", step["targets"], step["mode"], v)
				if not serr.is_empty():
					return _fail(step, serr)
				for _f in range(2):
					await ScenarioDrawRef.next_drawn_frame(get_tree())
				room.call("capture").call("frame_check", "%s%s" % [step["name"], "_" + v if step["view"] == "ALL" else ""])
				var cap_err: String = _save_capture(room, "%s%s" % [step["name"], "_" + v if step["view"] == "ALL" else ""])
				if not cap_err.is_empty():
					return _fail(step, cap_err)
		"capture":
			await ScenarioDrawRef.next_drawn_frame(get_tree())
			var problem: String = _save_capture(room, str(step["name"]))
			if not problem.is_empty():
				return _fail(step, problem)
		"capture_at":
			if not room.has_signal("blast_beat"):
				return _fail(step, "Room has no blast_beat signal")
			## Once per runner: the listener is bound, so `is_connected()` against the
			## unbound method would never match and a second arm would connect twice.
			if not _listening:
				room.connect("blast_beat", _on_blast_beat.bind(room))
				_listening = true
			_armed.append({"step": step, "state": "armed"})
		"probe":
			if not steps.has_method("scenario_board_probe"):
				return _fail(step, "ScenarioSteps has no scenario_board_probe()")
			var probe_path: String = _output_path("probes", "%s.txt" % step["name"])
			var summary: Dictionary = steps.call("scenario_board_probe", probe_path, step["name"])
			if summary.is_empty():
				return _fail(step, "no dump was written (see the error above)")
		"alloc":
			_alloc(step)
		"probe_store":
			if not steps.has_method("scenario_board_probe_store"):
				return _fail(step, "ScenarioSteps has no scenario_board_probe_store()")
			var store_path: String = _output_path("probes", "%s.txt" % step["name"])
			if (steps.call("scenario_board_probe_store", store_path, step["name"]) as Dictionary).is_empty():
				return _fail(step, "no store dump was written (see the error above)")
		"ground_check":
			if not steps.has_method("scenario_ground_check"):
				return _fail(step, "ScenarioSteps has no scenario_ground_check()")
			if not bool(steps.call("scenario_ground_check", str(step["name"]))):
				return _fail(step, "no ground check was made (see the error above)")
		"cover_dump":
			if not bool(steps.call("scenario_cover_dump", step["file"])):
				return _fail(step, "no cover written")
		"aim":
			if not steps.has_method("scenario_aim"):
				return _fail(step, "ScenarioSteps has no scenario_aim()")
			if not bool(steps.call("scenario_aim", step["cell"])):
				return _fail(step, "the aim did not start (see the error above)")
		"aim_cancel":
			if not steps.has_method("scenario_aim_cancel"):
				return _fail(step, "ScenarioSteps has no scenario_aim_cancel()")
			if not bool(steps.call("scenario_aim_cancel")):
				return _fail(step, "there was no grenade aim to cancel (see the error above)")
		"canvas_check":
			if not steps.has_method("scenario_canvas_check"):
				return _fail(step, "ScenarioSteps has no scenario_canvas_check()")
			steps.call("scenario_canvas_check", str(step["name"]))
		"world_check":
			if not steps.has_method("scenario_world_check"):
				return _fail(step, "ScenarioSteps has no scenario_world_check()")
			if not bool(steps.call("scenario_world_check", str(step["name"]))):
				return _fail(step, "the world check could not run (see the error above)")
		"pick_check":
			if not steps.has_method("scenario_pick_check"):
				return _fail(step, "ScenarioSteps has no scenario_pick_check()")
			if not bool(steps.call("scenario_pick_check", str(step["name"]))):
				return _fail(step, "the pick check could not run (see the error above)")
		"mirror_check":
			if not steps.has_method("scenario_mirror_check"):
				return _fail(step, "ScenarioSteps has no scenario_mirror_check()")
			if not bool(steps.call("scenario_mirror_check", str(step["name"]))):
				return _fail(step, "no mirror check was made (see the error above)")
		"passages":
			if not steps.has_method("scenario_passages"):
				return _fail(step, "ScenarioSteps has no scenario_passages()")
			if not bool(steps.call("scenario_passages", str(step["name"]))):
				return _fail(step, "no passages were computed (see the error above)")
		"shoot", "shoot_aimed", "shot_aim", "strike", "strike_super", "choke", "snap", "tie", "search", "wall_button", "press", "pick_up", "use_control", "lock", "pick_lock", "shot_cancel", "weapon", "draw", "stance", "trigger", "attach", "reload", "save_restore", "perspective", "relight", "view_mode", "skylight_hit", "roof_gravity", "flood", "struct_audit", "struct_cut", "alert_reset", "new_turn", "end_turn", "guard_back", "guard_front", "swing":
			var method: String = "scenario_" + str(step["op"])
			if not steps.has_method(method):
				return _fail(step, "ScenarioSteps has no %s()" % method)
			var ok: bool = false
			match str(step["op"]):
				"shoot", "shoot_aimed", "shot_aim", "strike", "strike_super", "choke", "snap", "tie", "search":
					ok = await steps.call(method, int(step["index"]))
				"weapon", "draw":
					ok = await steps.call(method, str(step["weapon"]))
				"stance", "guard_back", "guard_front", "swing", "wall_button", "lock":
					ok = await steps.call(method, str(step["mode"]))
				"attach":
					ok = await steps.call(method, str(step["attachment"]))
				"perspective":
					ok = await steps.call(method, str(step["direction"]))
				"view_mode", "flood":
					ok = await steps.call(method, str(step["mode"]))
				_:
					ok = await steps.call(method)
			if not ok:
				return _fail(step, "%s() did not complete (see the error above)" % method)
		"decal_wall":
			if not steps.has_method("scenario_decal_wall"):
				return _fail(step, "ScenarioSteps has no scenario_decal_wall()")
			if not bool(await steps.call("scenario_decal_wall", str(step["material"]), step["cell"])):
				return _fail(step, "no decal display was built (see the error above)")
		"throw":
			if not steps.has_method("scenario_throw"):
				return _fail(step, "ScenarioSteps has no scenario_throw()")
			if not bool(steps.call("scenario_throw", int(step["index"]), step["cell"])):
				return _fail(step, "the throw did not start (see the error above)")
		"detonate":
			if not steps.has_signal("scenario_detonation_done") or not steps.has_method("scenario_detonate"):
				return _fail(step, "ScenarioSteps has no scenario_detonate()")
			var done: Signal = Signal(steps, "scenario_detonation_done")
			steps.call_deferred("scenario_detonate", int(step["index"]))
			var detonated: bool = await done
			if not detonated:
				return _fail(step, "the detonation did not complete (see the error above)")
		"guard_face":
			if not bool(steps.call("scenario_guard_face", int(step["index"]), float(step["degrees"]))):
				return _fail(step, "guard_face failed")
		"guard_state":
			if not bool(steps.call("scenario_guard_state", int(step["index"]), str(step["state"]))):
				return _fail(step, "guard_state failed")
		"thing":
			if not bool(steps.call("scenario_thing", str(step["mode"]), str(step["on"]))):
				return _fail(step, "thing failed")
		"put":
			if not bool(await steps.call("scenario_put", str(step["mode"]), str(step["on"]))):
				return _fail(step, "put failed")
		"use_device":
			if not bool(await steps.call("scenario_use_device", str(step["kind"]), str(step["mode"]))):
				return _fail(step, "use_device failed")
		"control":
			if not bool(steps.call("scenario_control", str(step["kind"]), str(step["mode"]))):
				return _fail(step, "control failed")
		"lay":
			if not bool(steps.call("scenario_lay", int(step["index"]), str(step["clip"]))):
				return _fail(step, "lay failed")
		"guard_lean":
			if not bool(steps.call("scenario_guard_lean", int(step["index"]), int(step["turns"]))):
				return _fail(step, "guard_lean failed")
		"place_guard":
			if not steps.has_method("scenario_place_guard"):
				return _fail(step, "ScenarioSteps has no scenario_place_guard()")
			if not bool(steps.call("scenario_place_guard", int(step["index"]), step["cell"])):
				return _fail(step, "the guard was not placed (see the error above)")
		"walk":
			if not steps.has_method("scenario_walk_agent"):
				return _fail(step, "ScenarioSteps has no scenario_walk_agent()")
			if not bool(await steps.call("scenario_walk_agent", step["cell"])):
				return _fail(step, "the agent did not start walking (see the error above)")
		"turn":
			if not steps.has_method("scenario_turn_agent"):
				return _fail(step, "ScenarioSteps has no scenario_turn_agent()")
			steps.call("scenario_turn_agent", step["cell"])
		"click":
			steps.call("scenario_click", String(step["button"]), step["cell"])
		"key":
			if not bool(steps.call("scenario_key", String(step["action"]))):
				return _fail(step, "no key is bound to that action")
		"menu":
			if not bool(await steps.call("scenario_menu", String(step["row"]))):
				return _fail(step, "no such row is up")
		"posture":
			if not bool(steps.call("scenario_agent_posture", String(step["posture"]))):
				return _fail(step, "the agent's posture did not change (see the error above)")
		"dress":
			room.agent.set_dress(String(step["dress"]))
		"actor_bench":
			var bench_line: String = ActorViabilityBenchRef.spawn(room, str(step["model"]), int(step["count"]))
			if bench_line.is_empty():
				return _fail(step, "the bench rigs were not built (see the error above)")
			for _bf in range(30):
				await room.get_tree().process_frame
			ActorViabilityBenchRef.report_render("%s x%d" % [step["model"], step["count"]])
		"occ_bench":
			if not steps.has_method("scenario_occ_bench"):
				return _fail(step, "ScenarioSteps has no scenario_occ_bench()")
			await steps.call("scenario_occ_bench", step["cell1"], step["cell2"], int(step["reps"]))
		"quit":
			## Loud, not skipped: a capture that never fired is a missing picture a
			## pair would otherwise be compared against in silence.
			for arm: Dictionary in _armed:
				if str(arm["state"]) != "taken":
					push_error("[ScenarioRunner] '%s' was %s at quit — beat '%s' %s" % [
						arm["step"]["text"], arm["state"], arm["step"]["beat"],
						"never named" if str(arm["state"]) == "armed" else "named, capture not taken"])
			## `quit()` is deferred, so `run()` still reaches its own `scenario.end`
			## after this step — emitting one here as well wrote it twice.
			room.get_tree().quit(0)
	return true


## The root viewport as it was last drawn, to captures/<name>.png. Returns why it was
## not saved, or "" when it was. Call after `RenderingServer.frame_post_draw`.
func _save_capture(room: Node, file_stem: String) -> String:
	var image: Image = room.get_viewport().get_texture().get_image()
	var path: String = _output_path("captures", "%s.png" % file_stem)
	var err: int = image.save_png(path)
	if err != OK:
		return "could not save %s (error %d)" % [path, err]
	Telemetry.event("scenario.capture", {"path": path})
	print("[SCENARIO] captured %s" % path)
	return ""


## `capture_at` steps, in the order armed: `{"step": Dictionary, "state": "armed" |
## "counting" | "taken" | "failed"}`. Each fires once, on the first matching beat
## after it was armed.
var _armed: Array = []
var _listening: bool = false


func _on_blast_beat(beat: String, room: Node) -> void:
	for arm: Dictionary in _armed:
		if str(arm["state"]) == "armed" and beat.to_upper() == str(arm["step"]["beat"]):
			arm["state"] = "counting"
			_take_armed(room, arm)


## Not awaited by the beat: it counts frames or process delta alongside the blast and
## whatever step the runner is on, then captures the frame it lands on.
func _take_armed(room: Node, arm: Dictionary) -> void:
	var step: Dictionary = arm["step"]
	var tree: SceneTree = room.get_tree()
	var frames: int = 0
	var elapsed: float = 0.0
	if step.has("frames"):
		while frames < int(step["frames"]):
			await tree.process_frame
			frames += 1
			elapsed += tree.root.get_process_delta_time()
	else:
		while elapsed < float(step["seconds"]):
			await tree.process_frame
			frames += 1
			elapsed += tree.root.get_process_delta_time()
	await ScenarioDrawRef.next_drawn_frame(get_tree())
	if not is_instance_valid(room):
		arm["state"] = "failed"
		push_error("[ScenarioRunner] '%s': the Room went away before the capture" % step["text"])
		return
	var problem: String = _save_capture(room, str(step["name"]))
	if not problem.is_empty():
		arm["state"] = "failed"
		push_error("[ScenarioRunner] '%s': %s" % [step["text"], problem])
		return
	arm["state"] = "taken"
	print("[SCENARIO] %s — %d frame(s), %.3f s after '%s'" % [
		step["name"], frames, elapsed, step["beat"]])


func _fail(step: Dictionary, detail: String) -> bool:
	push_error("[ScenarioRunner] step '%s': %s" % [step["text"], detail])
	return false


## Where a step's file goes, its directory created: the app's external files dir on
## Android (the one place `adb pull` and a release APK both reach), `user://` elsewhere.
func _output_path(subdir: String, file_name: String) -> String:
	var dir: String = DevFlags.external_files_dir()
	if dir.is_empty():
		dir = ProjectSettings.globalize_path("user://")
	var path: String = "%s/%s/%s" % [dir.trim_suffix("/"), subdir, file_name]
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	return path


## What `alloc` allocated, held for the life of the runner, so the memory stays in the
## process through every later `wait` and `mark` until `quit`.
var _held: Array = []


## RENDER3D R3D-0 — the per-object cost of a `Voxel`, measured on the device.
##
## - `objects` holds N real `Voxel`s in typed arrays of 64, the way `Slice` and `Slab`
##   hold them.
## - `packed` holds the same count as one `PackedInt32Array`, written — what a packed
##   store pays for a 4-byte cell.
## - `bytes` holds N bytes, written: the POSITIVE control. PSS moves in pages and a poll
##   is noisy, and `packed`'s ~0.8 MB for PLAYGROUND sits inside that noise, so it can
##   only show the instrument does not invent memory. A known size shows it sees memory
##   at all.
##
## ⚠️ `OS.get_static_memory_usage()` reads 0 on an Android release build — a null
## instrument, not a zero — so it is printed only when it reads something. On the
## device the number is `device_run.py --mem-poll` across the step's marks.
func _alloc(step: Dictionary) -> void:
	var count: int = int(step["count"])
	var static_before: int = OS.get_static_memory_usage()
	var t0: int = Time.get_ticks_usec()
	match str(step["kind"]):
		"objects":
			var chunk: Array[Voxel] = []
			for i in range(count):
				chunk.append(Voxel.new(Vector2i(i, 0), 0, null))
				if chunk.size() == 64:
					_held.append(chunk)
					chunk = []
			if not chunk.is_empty():
				_held.append(chunk)
		"packed":
			var cells := PackedInt32Array()
			cells.resize(count)
			cells.fill(1)
			_held.append(cells)
		"bytes":
			var raw := PackedByteArray()
			raw.resize(count)
			raw.fill(1)
			_held.append(raw)
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	var static_after: int = OS.get_static_memory_usage()
	var delta: int = -1
	var delta_text: String = "static memory unavailable (reads 0)"
	if static_before > 0 or static_after > 0:
		delta = static_after - static_before
		delta_text = "static memory %+.1f MB, %.0f B per item" \
			% [float(delta) / 1048576.0, float(delta) / float(count)]
	print("[SCENARIO] alloc %s %d — %.0f ms, %s" % [step["kind"], count, ms, delta_text])
	Telemetry.event("scenario.alloc",
		{"kind": step["kind"], "count": count, "ms": ms, "static_delta": delta})


## CAPTURE_RAILS §7.5 — a whole take: its profile, its seed, its rail, and its steps fired when key `at_key` starts holding (+
## `after_hold` frames); returns once `length` frames have passed since the take began. The steps' `@id`s are the anchors' cells.
func _run_take(room: Node, step: Dictionary) -> bool:
	var ml: RefCounted = room.get("map_layout")
	var take: Dictionary = ml.call("take", step["id"]) if ml != null else {}
	if take.is_empty():
		return _fail(step, "no take '%s' on this map (authored, or overview / region:<id> / poi:<id>)" % step["id"])
	var cap: Node = room.call("capture")
	var shape: String = DevFlags.value("CAPTURE_SHAPE", "")
	## `CAPTURE_PROFILE` overrides the take's own (device_record.py --take plays a desktop take under `perf` on a handset).
	var perr: String = cap.call("apply_profile", DevFlags.value("CAPTURE_PROFILE", str(take.get("profile", "engine"))), shape)
	if not perr.is_empty():
		return _fail(step, perr)
	seed(int(take.get("seed", 1)))
	var sub: Dictionary = substitute_anchors("; ".join(PackedStringArray(take.get("steps", []))), ml, room)
	if not str(sub["error"]).is_empty():
		return _fail(step, sub["error"])
	var parsed: Dictionary = {"steps": [], "error": ""}
	if not str(sub["text"]).strip_edges().is_empty():
		parsed = parse(sub["text"])
		if not str(parsed["error"]).is_empty():
			return _fail(step, "take '%s': %s" % [step["id"], parsed["error"]])
	var tree: SceneTree = room.get_tree()
	for _f in range(3):
		await tree.process_frame
	var start: int = Engine.get_process_frames()
	## CR-6: with `CAPTURE_TIMING=1` every take frame's real duration is recorded (a real-speed run; the take is counted in frames,
	## so frame N here is frame N of the Movie Maker run of the same take) and written as CSV when the take ends.
	var timing: PackedFloat64Array = []
	if DevFlags.on("CAPTURE_TIMING"):
		_time_take(tree, start, int(take.get("length", 0)), timing, str(step["id"]))
	print("[TAKE] %s: start at drawn frame %d" % [step["id"], Engine.get_frames_drawn()])
	print("[TAKE] %s: profile %s, rail %s, %d step(s) at key %d + %d frames, length %d frames, seed %d" % [step["id"], take.get("profile", "engine"),
		take.get("rail", ""), (parsed["steps"] as Array).size(), int(take.get("at_key", 0)), int(take.get("after_hold", 0)),
		int(take.get("length", 0)), int(take.get("seed", 1))])
	cap.call("play_rail", ml.call("rail", str(take.get("rail", ""))))
	if not (parsed["steps"] as Array).is_empty():
		while not (cap.get("holds_started") as Array).has(int(take.get("at_key", 0))):
			if bool(cap.get("rail_done")):
				return _fail(step, "take '%s': the rail ended before key %d" % [step["id"], int(take.get("at_key", 0))])
			await tree.process_frame
		for _f in range(int(take.get("after_hold", 0))):
			await tree.process_frame
		print("[TAKE] %s: steps fire at take frame %d" % [step["id"], Engine.get_process_frames() - start])
		for st: Dictionary in parsed["steps"]:
			print("[TAKE]   %s" % st["text"])
			if not await _execute(room, st):
				return false
	while Engine.get_process_frames() - start < int(take.get("length", 0)):
		await tree.process_frame
	print("[TAKE] %s: done at take frame %d" % [step["id"], Engine.get_process_frames() - start])
	return true


## CR-6 — one sample per take frame (ms since the previous frame), written to `captures/<take>_timing.csv` at the end.
func _time_take(tree: SceneTree, start: int, length: int, timing: PackedFloat64Array, take_id: String) -> void:
	var last: int = Time.get_ticks_usec()
	while Engine.get_process_frames() - start < length:
		await tree.process_frame
		var now: int = Time.get_ticks_usec()
		timing.append(float(now - last) / 1000.0)
		last = now
	var path: String = _output_path("captures", "%s_timing.csv" % take_id)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_line("take_frame,ms")
	for i: int in range(timing.size()):
		f.store_line("%d,%.2f" % [i + 1, timing[i]])
	f.close()
	var worst: float = 0.0
	for t: float in timing:
		worst = maxf(worst, t)
	print("[TAKE] %s: timing %d frames, worst %.1f ms -> %s" % [take_id, timing.size(), worst, path])
