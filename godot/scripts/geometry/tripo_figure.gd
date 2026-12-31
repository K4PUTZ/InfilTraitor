## TripoFigure — what the game needs to wear a Tripo Agent (MOVEMENT MV-4, `ACTOR` D85 / D91 / D94 / D95; first slice 2026-11-05).
##
## ONE AUTHORITY for the two readers of a Tripo Agent: `ActorMesh3D` (an actor on the board) and `ActorViabilityBench` (the
## handset measurement). Both dress the figure the same way and play the same clips, so a measurement is of what the game draws.
##
## THE FIGURE is `AGENT_<FIG>[_LIGHT].glb` (`ModelPaths.agent_rig()`) (`build_agents.sh`): 65 Mixamo joints, a 1 m figure facing +Z,
## each garment its own piece. The DRESSED set hides the pieces `tripo_dress` leaves beside their coat-cut variants; the coat is
## drawn two-sided, carries its emblem (D95) and is pushed by the legs (D94).
##
## THE CLIPS come from the bank (`ASSETS/ANIMATIONS/bank/<figure>/<id>.glb`, `tripo_anim_bank.py`), which stores ROTATIONS plus the
## Hips' translation divided by the hip height (MOVEMENT §1.3). `bank_clip()` is the one place that decodes that: the Hips back in
## the figure's own metres, IN PLACE (the clip's straight travel taken out, the sway and the bob kept), the travel of one pass of
## the clip kept as its `travel_m` metadata, which is what the game walks a clip by (one pass per `travel_m` of ground: no slide).
## The bank is held out of the APK (`export_presets.cfg`), so the clips the game plays are written once per figure into one
## `AnimationLibrary` (`GAME_LIBRARY`) by `godot/scripts/tools/tripo_game_clips.gd`, loaded once and shared by every actor of that
## figure (MOVEMENT §6: one library, one skeleton).
class_name TripoFigure
extends RefCounted

const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
const AimSequenceRef = preload("res://godot/scripts/geometry/aim_sequence.gd")
const TripoWallLeanRef = preload("res://godot/scripts/geometry/tripo_wall_lean.gd")

const FIGURES: PackedStringArray = ["female", "male"]
## the pieces tripo_dress leaves BESIDE their masked variants (the undressed ones): the dressed set hides them
const UNDRESSED_PIECES: Array[String] = ["Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt", "Body_Hair", "Icosphere"]
## the other state: no coat, no hat, the plain shirt / trousers / belt and the open hair (the clean base, D89)
const DRESSED_ONLY_PIECES: Array[String] = ["Outfit_Coat", "Outfit_Hat", "Body_Hair_Hat", "Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated"]
## The agent stands 9.8 voxels of 0.20 m (CHARACTER_MASTER_PLAN §4.7); Tripo exports a 1 m figure standing on y = 0 (hat included).
const STAND_HEIGHT_M: float = 1.96
## World units (GU) per figure unit: the figure stands STAND_HEIGHT_M tall and a GU is 1.6 m (D61). What a held model is
## scaled by in the hand, and so the one size a weapon has everywhere (HERITAGE T2 W2).
const WORLD_SCALE: float = STAND_HEIGHT_M / 1.6
## Tripo's figure faces +Z (glTF's front); `ActorMesh3D.yaw_for_direction()` turns a front of -Z.
const FRONT_YAW: float = PI
const COAT_SHADER_PATH := "res://godot/shaders/actor_coat3d.gdshader"   ## ACTOR D94: the coat, two-sided
## ACTOR D95: the art is `res://ASSETS/emblems/<id>.png`; a file of that name in `user://textures/emblems/` replaces it. The police face
## (Director, 2026-11-06): a first shield + star in the shirt's blue, the factions' symbols still owed (the skull was `emblem_ref_skull`).
const EMBLEM_ID := "emblem_police"
## The leather pieces' matte sheen (CHARACTER §7a, 2026-11-06): the strength the board-lit shader adds on the key light's highlight.
## [strength, power]: the coat's matte leather (Director: "Suave está bom") on the trousers too; the shoes glossier, a tighter highlight.
## What the coat hides when it comes through it by less than UNDER_COAT, in the 1 m figure's metres (`actor_mesh3d.gdshader`; Director, 2026-12-29, of a bowl in the coat: the trousers showed at
## her back); from nothing to all of it up the shin from the ankle, and back to nothing by height.
const UNDER_COAT_PIECES: Array[String] = ["Outfit_Shirt_Coated", "Outfit_Trousers_Coated", "Outfit_Belt_Coated"]
const UNDER_COAT: float = 0.05
const UNDER_COAT_FROM := Vector4(0.0, 0.025, 0.6, 0.72)
const SHEEN: Dictionary = {"Outfit_Coat": [0.15, 6.0], "Outfit_Hat": [0.09, 6.0], "Outfit_Shoes": [0.45, 18.0]}
## THE AGENT'S DRESSES (`DESIGN` §10.6; how he walks in each is `Agent.DRESSES`'s): the maps laid over the model's own, piece -> part (`ModelPaths.agent_map`), and whether he has the
## coat on. `OWN_DRESS` is the model as it comes: the FID's mustard coat over the shirt, the hat, the jeans. "black" (Director, 2026-12-25) is that coat folded away in the pack on his
## back (`PACK_PIECE`), shirt, tie, belt, trousers and gloves black.
const OWN_DRESS := "uniform"
const DRESSES: Dictionary = {
	OWN_DRESS: {"maps": {}, "coat": true},
	"black": {"maps": {"Outfit_Shirt": "shirt_black", "Outfit_Tie": "tie_black", "Outfit_Belt": "belt_black", "Outfit_Trousers": "trousers_black", "Body_Hands": "hands_black"}, "coat": false},
}
## How far off a wall his Hips are when he is pressed to it in each dress: his back, and the coat or the pack on it (`ActorCoverStance3D`; the 1 m figure's metres).
const COVER_BACK: Dictionary = {"female": {OWN_DRESS: 0.10, "black": 0.16}, "male": {OWN_DRESS: 0.10, "black": 0.16}}
## The black pack, a piece on his own skeleton (`agent_backpack.py`): on his back whenever the coat is not.
const PACK_FILE := "BACKPACK_%s.glb"
const PACK_PIECE := "Outfit_Backpack"
## The coat's own shape over that pack (Director, 2026-12-26: "um pequeno calombo no casaco"): full on whoever has the pack, nothing on a coat worn without one (`glb_pack_bump.py`).
const PACK_BUMP_SHAPE := &"PackBump"
const OWN_MAP_META := &"own_map"
const OWN_SHADER_META := &"own_shader"
## Drawn two-sided, as the coat is, while the coat is off: these are open shells it used to cover (the floor showed through the gloves' wrists and the waist), the belt is inside out in
## both models, so only its inner wall was drawn and the trousers stood through it, and the pack's straps have no inner face.
const TWO_SIDED_PIECES: Array[String] = ["Outfit_Shirt", "Outfit_Trousers", "Outfit_Belt", "Outfit_Buckle", "Body_Hands", PACK_PIECE]
const MIXAMO_PREFIXES: PackedStringArray = ["mixamorig:", "mixamorig_", ""]

const BANK_CLIP := "res://ASSETS/ANIMATIONS/bank/%s/%s.glb"
const GAME_LIBRARY := "res://ASSETS/ANIMATIONS/game/agent_%s.res"
## The clips the game set carries (the three the corrective keys were made on, `ACTOR` D103).
const GAME_CLIPS: PackedStringArray = ["idle", "walk", "run"]
## The idles a GUARD may stand in besides the Agent's `idle` (2026-12-20, Director: the Agent keeps `idle`, the guards must not dance in step).
## Plain bank clips in the game set, played only where nothing is in the hands (`ActorMesh3D._idle_variant`).
const IDLE_VARIANTS: PackedStringArray = ["standing_relax", "fold_arms", "scratch", "look_around"]
## POSES (MOVEMENT, 2026-11-08): a POSE is a handful of bone rotations, ONE KEY: the target a layer blends toward (`ActorAimPose3D`), so raising a weapon,
## lowering it and putting it away need no clip of their own and cost no credit. Each comes from a frame of a bank clip (`clip`, `time`, for the `bones` listed:
## Mixamo names without prefix) and/or is solved in code (`TripoPoseKit`). They live in the game set as `pose_<id>`: rotation tracks with one key at 0, never played.
const POSE_PREFIX := "pose_"
const FINGER_BONES: PackedStringArray = [
	"LeftHandIndex1", "LeftHandIndex2", "LeftHandMiddle1", "LeftHandMiddle2", "LeftHandPinky1", "LeftHandPinky2",
	"LeftHandRing1", "LeftHandRing2", "LeftHandThumb1", "LeftHandThumb2",
	"RightHandIndex1", "RightHandIndex2", "RightHandMiddle1", "RightHandMiddle2", "RightHandPinky1", "RightHandPinky2",
	"RightHandRing1", "RightHandRing2", "RightHandThumb1", "RightHandThumb2",
]
## `two_hand_aim`: the ARMS are not copied from the clip but SOLVED (`TripoPoseKit`): both wrists `reach` ahead of the middle of the shoulders (the figure's own
## units, 1 = its height), `height` above that line, `gap` apart, the elbows bent down and `pole` out. The clip then only lends the fingers' grip. (The `fire`
## frame itself is a long-gun hold, its hands 30 cm apart and its torso twisted: kept for the day a rifle needs it; a pistol wants the hands together.)
## `hand_pitch`: degrees the fingers point UP from forward (a hand folded at the wrist). `draw_pistol` is the beat between the idle arms and the aim: both fists at
## the sternum, elbows out, where the gun comes out of the coat.
const POSES: Dictionary = {
	"draw_pistol": {"clip": "fire", "time": 0.5, "bones": FINGER_BONES, "props": ["pistol"], "two_hand_aim": {"reach": 0.07, "height": -0.075, "gap": 0.05, "pole": 0.9, "hand_pitch": 50.0}},
	"aim_pistol": {"clip": "fire", "time": 0.5, "bones": FINGER_BONES, "props": ["pistol"], "two_hand_aim": {"reach": 0.255, "height": 0.02, "gap": 0.044, "pole": 0.4}},
	## The Director's in-between (2026-11-09), two fifths of the way from the draw to the aim: his file when he has posed it, else this plain blend.
	"mid_pistol": {"between": ["draw_pistol", "aim_pistol"], "at": 0.4},
	## Derived, never posed or stored (`_between_pose`): that in-between with the front foot off the floor (`lift`: the rig's own units, Blender's metres on the 1 m figure); `travel` = the stops the foot goes between.
	"step_pistol": {"between": ["mid_pistol", "aim_pistol"], "at": 0.0, "travel": ["draw_pistol", "aim_pistol"], "foot": "LeftFoot", "lift": 0.02},
}
## The holds of a weapon carried casually (MOVEMENT §11.6 step 11, the Director's drawing of 2026-12-18): pose files `carry_<weapon>_<hold>.json`, which
## `carry_pose.gd` writes; a weapon or a figure without a file has not that hold. `two_` = both hands (walking, and between two one-handed ones); `hip`, and a
## pistol's `low`, = on the alert.
const CARRY_HOLDS: PackedStringArray = ["two_low", "two_high", "one_up", "one_down", "shoulder", "hip", "low"]
## Where a pistol goes when no hand holds it (the Director, 2026-12-19): a holster on the belt or under the arm, or pushed into the trousers, front or back.
## Each place has two holds of its own, `reach_<place>` (the hand on the gun there; its file keeps the gun's `stow`, the place itself) and `lift_<place>` (just drawn).
## `pack` is the Agent's, under the one on his back, for every weapon (`PackDraw`).
const STOW_PLACES: PackedStringArray = ["belt", "armpit", "front", "back", "pack"]
## Both hands on a short weapon, its muzzle down, while the Agent moves (the Director, 2026-12-25): pose files `hold_pistol_<hold>.json` (`sneak_gait.gd`), one hold for the bent back of
## the stealth walk and of the run, one for the straight back of the idle and the walk.
const GUN_HOLDS: PackedStringArray = ["sneak", "low"]
## A foot that travels less than this between the two stops of a derived pose stays on the floor (the figure's units).
const STEP_MIN_TRAVEL: float = 0.02
## THE DIRECTOR'S POSE FILE (2026-11-08): a pose posed BY HAND in Blender (`tools/persistent/pose_lab.py`) is `ASSETS/ANIMATIONS/poses/<figure>/<id>.json` and REPLACES the
## solved one: {"bones": {Mixamo name without prefix: [x, y, z, w]}, "props": {prop id: {"bone", "pos", "quat", "scale"}}}. Rotations are the bone's LOCAL rotation as Godot reads
## it (what `Skeleton3D.get_bone_pose_rotation` answers); a prop's transform is relative to the bone's own frame, applied to the model's scene root.
## The wall acts (a guard leaning on a wall, 2026-12-21): `ASSETS/ANIMATIONS/poses/<figure>/wall_<id>.json` (`godot/scripts/tools/wall_pose.gd`), each a clip of `WALL_SECONDS` that holds
## the idle's frame 90 with the pose's bones over it. `_armed` ones leave the arms to the carry layer; the pose's meta `wall` says where the wall's plane is.
const WALL_PREFIX := "wall_"
const LEAN_PREFIX := "lean_"   ## the way there from the idle, built from the two (`TripoWallLean`); backwards, the way back
const WALL_IDS: PackedStringArray = ["back", "back_foot", "back_pockets", "side", "back_armed", "back_foot_armed", "side_armed"]
const WALL_SECONDS: float = 4.0
## The wall stands at one distance of the GU, and how many of the 1 m figure's metres that is depends on the body's size (`ActorMesh3D.TRIPO_BY_FAMILY`, `scale`): a wall act is solved
## once for each size its figure comes in. The suffix of the act's name -> the size.
const WALL_SIZES: Dictionary = {"female": {"": 1.0}, "male": {"": 1.0, "_tall": 1.1}}
const WALL_REFERENCE_SECONDS: float = 90.0 / 24.0
const POSE_FILE := "res://ASSETS/ANIMATIONS/poses/%s/%s.json"
## The props a pose may carry (the model in hand). The default placement is what the pose has until somebody places it by hand. A weapon's model IS its held size, fixed once by the
## Director with a figure holding it (2026-11-09; the same proportion goes to `props/<weapon>_prop.json`'s `mesh_size`): the pistol glb has no node transform and measures 0.147 long, 0.070
## tall, 0.019 thick in the figure's own units (barrel +X, sights +Y, flank +Z), so a placement's `scale` is 1.0.
## HERITAGE T2 W1 (2026-11-11): a prop the figure holds is a WEAPON, and its model and default hand placement are that
## weapon's row (`weapons/<id>.json` "model"); there is no table of them here any more.
## The library's name on an actor's AnimationPlayer: its clips play as `bank/<id>`.
const LIBRARY_NAME := &"bank"
const HIPS := "Hips"
## The idle's arms open 6 degrees away from the body (Director 2026-11-12: the hands went through the coat's skirt) are IN THE BANK'S idle clip since
## 2026-11-14 (`tools/asset_generation/tripo/glb_open_arms.py`; Director: "tirar isso do código, é uma bela armadilha"): no build-time layer.
const TRAVEL_META := &"travel_m"
## Loops the bank holds without their last frame, and how long it is (2026-12-23): the run's stride is 0.636 s and its two came in 1.25 s, so every pass jumped
## ahead by a frame of the clip.
const LOOP_CLOSE_S: Dictionary = {"run": 1.0 / 30.0}
## FOOTED CLIPS (MOVEMENT, 2026-11-14): passages authored on a timeline whose feet stay planted (the run's start: `pose_lab.py run_start_new`), read back
## frame by frame as Blender evaluates them (`tripo_pose_lab.clip_out`: the IK legs included) into `CLIP_FILE`. The clip plays in place; the ground the
## body covers is its meta `start_travel` (figure metres per frame, along the front), which the actor follows instead of a constant speed; it ends on the
## frame `start_handoff` (seconds) of the clip it hands over to (`FOOTED_CLIPS`' value), which carries on from there. `start_morphs`: the coat keys per frame.
const CLIP_FILE := "res://ASSETS/ANIMATIONS/sequences/%s/%s.json"
## THE STOPS (2026-11-14): run -> idle, one per foot (`pose_lab.py`'s `run_stop_new`). A footed clip names the clip it LEAVES too ("prev", at its frame
## "prev_frame" of 24 fps) when it starts from one: its Hips are matched to that clip at the first frame as to the next at the last, the difference spread
## across. "next_frame" overrides the JSON's `run_frame` (a stop hands over to the idle's frame 90, the frame every idle passage is authored on).
## Turns on the spot, a small step of each foot (`step_turn.gd`), the angle in the meta `turn_deg`: a quarter (corners, square rounds) and half a turn at once, the feet wider and with more
## intent (to go back the way he came; Director, 2026-12-23).
const TURN_CLIPS: PackedStringArray = ["turn_right", "turn_left", "half_turn_right", "half_turn_left"]
const ONE_SHOT_CLIPS: PackedStringArray = ["swing_right_club_25", "club_hit_back", "club_ko_back", "club_ko_back_2", "club_ko_back_3", "club_ko_back_4", "club_ko_back_5", "club_ko_back_6", "swing_right_club_25_low", "club_hit_front", "club_ko_front", "club_ko_front_2", "club_ko_front_3",
	"choke_agent", "choke_guard", "choke_guard_f", "choke_leave_back", "choke_leave_left", "choke_leave_right",
	"choke_agent_side", "choke_guard_side", "choke_guard_side_f", "choke_agent_side_r", "choke_guard_side_r", "choke_guard_side_r_f",
	"choke_agent_from_right", "choke_agent_from_left", "choke_guard_from_right", "choke_guard_from_left", "choke_guard_from_right_f", "choke_guard_from_left_f",
	"choke_guard_t", "choke_guard_f_t", "choke_guard_side_t", "choke_guard_side_f_t", "choke_guard_side_r_t", "choke_guard_side_r_f_t",
	"choke_guard_from_right_t", "choke_guard_from_right_f_t", "choke_guard_from_left_t", "choke_guard_from_left_f_t",
	"choke_agent_w", "choke_agent_side_w", "choke_agent_side_r_w", "choke_agent_from_right_w", "choke_agent_from_left_w",
	"choke_agent_on", "choke_agent_w_on", "choke_leave_left_on", "choke_leave_right_on",
	"choke_guard_on", "choke_guard_f_on", "choke_guard_t_on", "choke_guard_f_t_on",
	"snap_agent", "snap_agent_l", "snap_agent_from_left", "snap_agent_from_right", "snap_guard", "snap_guard_f",
	"snap_guard_l", "snap_guard_l_f", "snap_guard_from_left", "snap_guard_from_left_f", "snap_guard_from_right", "snap_guard_from_right_f",
	"snap_guard_t", "snap_guard_f_t", "snap_guard_l_t", "snap_guard_l_f_t", "snap_guard_from_left_t", "snap_guard_from_left_f_t",
	"snap_guard_from_right_t", "snap_guard_from_right_f_t", "snap_fall_1", "snap_fall_2", "snap_fall_3", "snap_fall_4",
	"snap_fall_5", "snap_fall_6", "snap_fall_1_l", "snap_fall_2_l", "snap_fall_3_l", "snap_fall_4_l",
	"snap_fall_5_l", "snap_fall_6_l", "snap_fall_1_t", "snap_fall_2_t", "snap_fall_3_t", "snap_fall_4_t",
	"snap_fall_5_t", "snap_fall_6_t", "snap_fall_1_l_t", "snap_fall_2_l_t", "snap_fall_3_l_t", "snap_fall_4_l_t",
	"snap_fall_5_l_t", "snap_fall_6_l_t"]
const FOOTED_CLIPS: Dictionary = {
	"run_start": {"next": "run"},
	"run_stop_l": {"prev": "run", "prev_frame": 21, "next": "idle", "next_frame": 90},
	"run_stop_r": {"prev": "run", "prev_frame": 14, "next": "idle", "next_frame": 90},
	## the walk's passages (2026-11-14): one start and one stop per figure (a walk cycle is exactly one GU, so every walk ends in the same phase)
	"walk_start": {"next": "walk"},
	"walk_stop": {"prev": "walk", "prev_frame": 22, "next": "idle", "next_frame": 90},
	## the crouch (2026-11-15): idle frame 90 -> kneeling on the right knee; its last frame is HELD (the crouch pose, CrouchFix on)
	## ("meet": its joints start where the idle's are and reach the authored ones by the end: the female's idle was remade after her kneel was)
	"crouch": {"prev": "idle", "prev_frame": 90, "hold": true, "meet": true},
	## rising from the crouch into the run (2026-11-15): the crouch's last frame (index 15 of 24 fps) -> the run's contact; must come AFTER "crouch" (its prev)
	"crouch_run": {"prev": "crouch", "prev_frame": 15, "next": "run"},
	"crouch_walk": {"prev": "crouch", "prev_frame": 15, "next": "walk"},
	## the stealth walk's, made from the walk's (`sneak_gait.gd`)
	"sneak_start": {"next": "sneak"},
	"sneak_stop": {"prev": "sneak", "prev_frame": 22, "next": "idle", "next_frame": 90},
	"crouch_sneak": {"prev": "crouch", "prev_frame": 15, "next": "sneak"},
	## the crouched walk, off his knee and back onto it (`creep_gait.gd`)
	"crouch_creep": {"prev": "crouch", "prev_frame": 15, "next": "creep"},
	"creep_stop": {"prev": "creep", "prev_frame": 14, "next": "crouch", "next_frame": 15},
}
## Gaits made in code, a loop whose file says the ground a pass of it covers: the stealth walk (`sneak_gait.gd`, 2026-12-25) and the crouched one (`creep_gait.gd`, 2026-12-31), one stride.
const GAIT_LOOPS: PackedStringArray = ["sneak", "creep"]

static var _libraries: Dictionary = {}


## The rig of `figure` ("female" | "male"), the game's LIGHT one or the FULL one.
static func rig_path(figure: String, light: bool) -> String:
	return ModelPaths.agent_rig(figure, light)


## The importer may keep the colon of `mixamorig:Hips` or turn it into an underscore: try both, then the bare name.
static func find_bone(skeleton: Skeleton3D, bone_name: String) -> int:
	for prefix: String in MIXAMO_PREFIXES:
		var idx: int = skeleton.find_bone(prefix + bone_name)
		if idx >= 0:
			return idx
	return -1


## Hide the pieces the dressed set (or, `nocoat`, the clean base) does not wear.
static func hide_pieces(body: Node, nocoat: bool) -> void:
	for piece_name: String in (DRESSED_ONLY_PIECES if nocoat else UNDRESSED_PIECES):
		for node in body.find_children(piece_name, "MeshInstance3D", true, false):
			(node as Node3D).visible = false


## The figure's coat (its `Outfit_Coat*` piece), or null.
static func coat_of(body: Node) -> MeshInstance3D:
	var coats: Array[Node] = body.find_children("Outfit_Coat*", "MeshInstance3D", true, false)
	return coats[0] as MeshInstance3D if not coats.is_empty() else null


## Dress the coat of a figure whose surfaces are already board-lit ShaderMaterials (`ActorMesh3D._apply_board_light()`): drawn
## two-sided, the emblem laid on it (`emblem`), the legs pushing it (`push`). Returns {"emblem": bool, "push": bool}: what took.
static func dress_coat(body: Node, skeleton: Skeleton3D, emblem: bool, push: bool) -> Dictionary:
	var took: Dictionary = {"emblem": false, "push": false}
	var coat: MeshInstance3D = coat_of(body)
	if coat == null:
		return took
	var coat_mat := (coat.material_override if coat.material_override != null else coat.get_active_material(0)) as ShaderMaterial
	if coat_mat != null:   ## a pushed face turned away would show the trousers behind it
		coat_mat.shader = BoardLook.graded_shader(COAT_SHADER_PATH)
		took["emblem"] = CoatEmblem.apply(coat_mat, EMBLEM_ID if emblem else "")
		apply_sides(coat, coat_mat)
	var worn_under: Array[ShaderMaterial] = []
	for piece_name: String in UNDER_COAT_PIECES:
		for node in body.find_children(piece_name, "MeshInstance3D", true, false):
			var under := (node as MeshInstance3D).get_active_material(0) as ShaderMaterial
			if under != null:
				under.set_shader_parameter("under_coat", UNDER_COAT)
				under.set_shader_parameter("under_from", UNDER_COAT_FROM)
				worn_under.append(under)
	if push and skeleton != null:
		took["push"] = CoatPush3D.attach(skeleton, coat, worn_under)
	apply_sheen(body)
	return took


## The coat's two walls (`coat_sides`, baked by tripo_coat_sides.py as the piece's `extras`): a face seen from its back takes the other wall's colour.
## A coat without the data keeps one colour per face, and says so once.
static func apply_sides(coat: MeshInstance3D, mat: ShaderMaterial) -> void:
	var extras: Variant = coat.get_meta("extras") if coat.has_meta("extras") else null
	var parsed: Variant = null
	if extras is Dictionary and (extras as Dictionary).has("coat_sides"):
		parsed = JSON.parse_string(str((extras as Dictionary)["coat_sides"]))
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("outer") or not (parsed as Dictionary).has("lining"):
		push_warning("[TripoFigure] %s carries no `coat_sides` data (run tripo_coat_sides.py): a lining a pose pushes out shows its own colour" % coat.name)
		mat.set_shader_parameter("sides_on", 0.0)
		return
	var sides := parsed as Dictionary
	mat.set_shader_parameter("side_outer", Color.html(str(sides["outer"])))
	mat.set_shader_parameter("side_lining", Color.html(str(sides["lining"])))
	mat.set_shader_parameter("sides_on", 1.0)


## The maps of every dress of `figure`, loaded: whoever keeps them changes dress with nothing to read. A missing one is said loudly.
static func dress_maps(figure: String) -> Array[Texture2D]:
	var maps: Array[Texture2D] = []
	for dress: String in DRESSES:
		for part: String in (DRESSES[dress]["maps"] as Dictionary).values():
			maps.append(_dress_map(figure, part))
	return maps


static func _dress_map(figure: String, part: String) -> Texture2D:
	var path: String = ModelPaths.agent_map(figure, part)
	var map: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	if map == null:
		push_error("[TripoFigure] no dress map %s" % path)
	return map


## Put `dress` (DRESSES) on a board-lit figure: the pieces that go with the coat or with the pack, its maps on those it names, the model's own back on the others.
static func wear(body: Node, figure: String, dress: String) -> void:
	var row: Dictionary = DRESSES[dress]
	var coat: bool = row["coat"]
	_bump_coat(body, figure)
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var piece := node as MeshInstance3D
		var id: String = piece.name
		if DRESSED_ONLY_PIECES.has(id):
			piece.visible = coat
		elif id == PACK_PIECE or (UNDRESSED_PIECES.has(id) and id != "Icosphere"):   ## that one is Blender's bone shape, left in the light GLB: never shown
			piece.visible = not coat
		var mat := piece.get_active_material(0) as ShaderMaterial if piece.mesh != null else null
		if mat == null:
			continue
		if TWO_SIDED_PIECES.has(id):
			for s in range(piece.mesh.get_surface_count()):
				_two_sided(piece.get_active_material(s) as ShaderMaterial, not coat)
		var part: String = String((row["maps"] as Dictionary).get(id.trim_suffix("_Coated"), ""))
		var map: Texture2D = _dress_map(figure, part) if part != "" else null
		if map != null and not mat.has_meta(OWN_MAP_META):
			mat.set_meta(OWN_MAP_META, mat.get_shader_parameter("albedo_tex"))
		if map != null or mat.has_meta(OWN_MAP_META):
			mat.set_shader_parameter("albedo_tex", map if map != null else mat.get_meta(OWN_MAP_META))


static func _bump_coat(body: Node, figure: String) -> void:
	var coat: MeshInstance3D = coat_of(body)
	if coat == null:
		return
	var shape: int = coat.find_blend_shape_by_name(PACK_BUMP_SHAPE)
	if shape < 0:
		push_warning("[TripoFigure] the %s coat has no '%s' morph (run glb_pack_bump.py): the pack does not show under it" % [figure, PACK_BUMP_SHAPE])
		return
	coat.set_blend_shape_value(shape, 1.0 if body.find_child(PACK_PIECE, true, false) != null else 0.0)


static func _two_sided(mat: ShaderMaterial, on: bool) -> void:
	if not mat.has_meta(OWN_SHADER_META):
		mat.set_meta(OWN_SHADER_META, mat.shader)
	mat.shader = BoardLook.graded_shader(COAT_SHADER_PATH) if on else mat.get_meta(OWN_SHADER_META)


## The leather's sheen on every piece SHEEN names (its board-lit ShaderMaterial, a coat-cut variant included).
static func apply_sheen(body: Node) -> void:
	for node in body.find_children("Outfit_*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var key: String = String(mi.name).get_slice(".", 0)
		if not SHEEN.has(key) or mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(s) as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("sheen", float(SHEEN[key][0]))
				mat.set_shader_parameter("sheen_power", float(SHEEN[key][1]))


## The game set of `figure`, loaded once and shared; null (loud) when it was never written.
static func library(figure: String) -> AnimationLibrary:
	if _libraries.has(figure):
		return _libraries[figure] as AnimationLibrary
	var path: String = GAME_LIBRARY % figure
	var lib: AnimationLibrary = load(path) as AnimationLibrary if ResourceLoader.exists(path) else null
	if lib == null:
		push_error("[TripoFigure] no game clips at %s (run godot/scripts/tools/tripo_game_clips.gd)" % path)
		return null
	_libraries[figure] = lib
	return lib


## The ground one pass of `anim` covers, in the figure's own metres (its 1 m export); 0 for a clip that stays in place.
static func travel_m(anim: Animation) -> float:
	return float(anim.get_meta(TRAVEL_META, 0.0)) if anim != null else 0.0


## The bank clip `id` of `figure`, decoded for a figure whose Hips rest at `hips_rest` (its own skeleton's): the Hips in that
## figure's metres and in place, looping, its travel kept as `travel_m`. A clip the figure lacks falls back to the other figure's,
## LOUDLY (MOVEMENT §3: a retarget by rotations is only a marked fallback). Null (loud) when there is none.
static func bank_clip(figure: String, id: String, hips_rest: Vector3) -> Animation:
	var path: String = BANK_CLIP % [figure, id]
	if not ResourceLoader.exists(path):
		var other: String = "male" if figure == "female" else "female"
		push_warning("[TripoFigure] %s has no %s clip %s: FALLBACK to the %s one" % [figure, id, path, other])
		path = BANK_CLIP % [other, id]
	var scene := load(path) as PackedScene if ResourceLoader.exists(path) else null
	if scene == null:
		push_error("[TripoFigure] no bank clip %s" % path)
		return null
	var holder := scene.instantiate()
	var players: Array[Node] = holder.find_children("*", "AnimationPlayer", true, false)
	var skeletons: Array[Node] = holder.find_children("*", "Skeleton3D", true, false)
	if players.is_empty() or skeletons.is_empty():
		holder.free()
		push_error("[TripoFigure] %s holds no animation or no skeleton" % path)
		return null
	var src_player := players[0] as AnimationPlayer
	var anim: Animation = src_player.get_animation(src_player.get_animation_list()[0]).duplicate(true) as Animation
	var src_skeleton := skeletons[0] as Skeleton3D
	var hips_idx: int = find_bone(src_skeleton, HIPS)
	var src_rest: Vector3 = src_skeleton.get_bone_rest(hips_idx).origin if hips_idx >= 0 else Vector3.ZERO
	holder.free()
	anim.loop_mode = Animation.LOOP_LINEAR
	var hips_track: int = -1
	for t in range(anim.get_track_count()):
		if anim.track_get_type(t) == Animation.TYPE_POSITION_3D and String(anim.track_get_path(t)).ends_with(HIPS):
			hips_track = t
	if hips_track < 0 or anim.track_get_key_count(hips_track) == 0:
		push_error("[TripoFigure] %s has no Hips translation track" % path)
		return null
	## The bank stores the Hips as rest + (offset from rest) / hip height: put the offset back in this figure's metres.
	var keys: int = anim.track_get_key_count(hips_track)
	var offsets: Array[Vector3] = []
	for k in range(keys):
		var stored: Vector3 = anim.track_get_key_value(hips_track, k)
		offsets.append((stored - src_rest) * hips_rest.y)
	## In place: the straight line from the first key's ground position to the last one's is the clip's travel (the grid moves
	## the actor); what swings about that line (the sway, the surge of a stride) and the height (the bob) are the clip's own.
	var first: Vector3 = offsets[0]
	var drift: Vector3 = offsets[keys - 1] - first
	drift.y = 0.0
	var span: float = anim.track_get_key_time(hips_track, keys - 1) - anim.track_get_key_time(hips_track, 0)
	for k in range(keys):
		var along: float = (anim.track_get_key_time(hips_track, k) - anim.track_get_key_time(hips_track, 0)) / span if span > 0.0 else 0.0
		var off: Vector3 = offsets[k] - drift * along
		anim.track_set_key_value(hips_track, k, Vector3(hips_rest.x + off.x - first.x, hips_rest.y + off.y, hips_rest.z + off.z - first.z))
	anim.set_meta(TRAVEL_META, drift.length())
	if LOOP_CLOSE_S.has(id):   ## its first pose again, that much later
		var whole: float = anim.length + float(LOOP_CLOSE_S[id])
		for t in range(anim.get_track_count()):
			anim.track_insert_key(t, whole, anim.track_get_key_value(t, 0))
		anim.set_meta(TRAVEL_META, drift.length() * whole / anim.length)
		anim.length = whole
	return anim


## The raw bank clip `id` of `figure` (no Hips decoding): a clip the figure lacks falls back to the other figure's, loudly (both share the 65 Mixamo
## joints and the bank stores rotations, MOVEMENT §1.3). Null (loud) when there is none.
static func _load_bank_animation(figure: String, id: String) -> Animation:
	var path: String = BANK_CLIP % [figure, id]
	if not ResourceLoader.exists(path):
		var other: String = "male" if figure == "female" else "female"
		push_warning("[TripoFigure] %s has no %s clip %s: FALLBACK to the %s one" % [figure, id, path, other])
		path = BANK_CLIP % [other, id]
	var scene := load(path) as PackedScene if ResourceLoader.exists(path) else null
	if scene == null:
		push_error("[TripoFigure] no bank clip %s" % path)
		return null
	var holder := scene.instantiate()
	var players: Array[Node] = holder.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		holder.free()
		push_error("[TripoFigure] %s holds no animation" % path)
		return null
	var src_player := players[0] as AnimationPlayer
	var anim: Animation = src_player.get_animation(src_player.get_animation_list()[0]).duplicate(true) as Animation
	holder.free()
	return anim


## The pose `id` of `figure`: the Director's file when there is one (`POSE_FILE`), else the solved one. A one-key Animation whose meta `source` says which and whose meta
## `props` carries the model-in-hand placements. Null (loud) when it cannot be built.
static func bank_pose(figure: String, id: String) -> Animation:
	var path: String = POSE_FILE % [figure, id]
	if FileAccess.file_exists(path):
		return _pose_from_file(figure, id, path)
	if (POSES.get(id, {}) as Dictionary).has("between"):
		return _between_pose(figure, id, POSES[id])
	return solved_pose(figure, id)


## The foot of a derived pose's row off the floor, when it travels between the row's stops (`travel`, default its `between`). False (loud) when the rig lacks the foot.
static func _lift_stepping_foot(figure: String, id: String, spec: Dictionary, skeleton: Skeleton3D, rots: Dictionary, a: Dictionary, b: Dictionary, hips_a: Variant, hips_b: Variant) -> bool:
	var foot: int = TripoPoseKitRef.find_bone(skeleton, String(spec["foot"]))
	if foot < 0:
		push_error("[TripoFigure] the pose '%s' of %s lifts '%s', which the rig lacks" % [id, figure, spec["foot"]])
		return false
	var first: Dictionary = a
	var last: Dictionary = b
	var hips_first: Variant = hips_a
	var hips_last: Variant = hips_b
	if spec.has("travel"):
		var from: Animation = bank_pose(figure, String((spec["travel"] as Array)[0]))
		var to: Animation = bank_pose(figure, String((spec["travel"] as Array)[1]))
		first = TripoPoseKitRef.bone_rotations(skeleton, from, 0.0)
		last = TripoPoseKitRef.bone_rotations(skeleton, to, 0.0)
		hips_first = _hips_place(from)
		hips_last = _hips_place(to)
	var at_a: Vector3 = TripoPoseKitRef.bone_global(skeleton, foot, first, {}).origin + (hips_first as Vector3 if hips_first != null else Vector3.ZERO)
	var at_b: Vector3 = TripoPoseKitRef.bone_global(skeleton, foot, last, {}).origin + (hips_last as Vector3 if hips_last != null else Vector3.ZERO)
	if Vector2(at_b.x - at_a.x, at_b.z - at_a.z).length() >= STEP_MIN_TRAVEL and not TripoPoseKitRef.lift_foot(skeleton, foot, rots, float(spec["lift"])):
		push_warning("[TripoFigure] the pose '%s' of %s: the leg of %s cannot lift, the foot stays down" % [id, figure, spec["foot"]])
	return true


## A DERIVED pose (a `POSES` row with `between`, Director 2026-11-09): every bone at `at` (default half way) along the slerp between two stops, so the layer goes through it without changing the arms' path
## (`ActorAimPose3D`, a passing stop), and the leg of `foot` bent so its ankle rides `lift` higher there: a step instead of a slide. Built from the two stops, so a re-posed aim carries it along.
## A foot that does not travel between them (`STEP_MIN_TRAVEL`) stays down. Null (loud) when a stop or the rig is missing.
static func _between_pose(figure: String, id: String, spec: Dictionary) -> Animation:
	var ends: Array = spec["between"]
	var at: float = float(spec.get("at", 0.5))
	var from: Animation = bank_pose(figure, String(ends[0]))
	var to: Animation = bank_pose(figure, String(ends[1]))
	var rig := _rig(figure)
	if from == null or to == null or rig.is_empty():
		if not rig.is_empty():
			(rig["holder"] as Node).free()
		push_error("[TripoFigure] the pose '%s' of %s has no stops or rig to sit between" % [id, figure])
		return null
	var holder := rig["holder"] as Node
	var skeleton := rig["skeleton"] as Skeleton3D
	var a: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, from, 0.0)
	var b: Dictionary = TripoPoseKitRef.bone_rotations(skeleton, to, 0.0)
	var mid: Dictionary = {}
	for bone: int in a:
		mid[bone] = (a[bone] as Quaternion).slerp(b[bone] as Quaternion, at) if b.has(bone) else a[bone]
	for bone: int in b:
		if not a.has(bone):
			mid[bone] = b[bone]
	var hips_a: Variant = _hips_place(from)
	var hips_b: Variant = _hips_place(to)
	if spec.has("foot") and not _lift_stepping_foot(figure, id, spec, skeleton, mid, a, b, hips_a, hips_b):
		holder.free()
		return null
	var pose := Animation.new()
	pose.length = 0.1
	pose.set_meta("source", "between")
	pose.set_meta("props", {})
	var skeleton_path: NodePath = holder.get_path_to(skeleton)
	for bone: int in mid:
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("%s:%s" % [skeleton_path, skeleton.get_bone_name(bone)]))
		pose.rotation_track_insert_key(track, 0.0, mid[bone] as Quaternion)
	if hips_a != null and hips_b != null:
		var track: int = pose.add_track(Animation.TYPE_POSITION_3D)
		pose.track_set_path(track, NodePath("%s:%s" % [skeleton_path, skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, HIPS))]))
		pose.position_track_insert_key(track, 0.0, (hips_a as Vector3).lerp(hips_b as Vector3, at))
	holder.free()
	return pose


## Where a one-key pose places the Hips, null when it does not.
static func _hips_place(pose: Animation) -> Variant:
	for t in range(pose.get_track_count()):
		if pose.track_get_type(t) == Animation.TYPE_POSITION_3D and pose.track_get_key_count(t) > 0:
			return pose.track_get_key_value(t, 0)
	return null


## The default placement of the prop `prop` in its bone's frame: {bone, pos, quat, scale}. The model's barrel (+X) lies along the fingers (the hand's +Y), its sights (+Y) toward the
## thumb (the hand's +X) and its flank (+Z) onto the back of the hand (-Z).
static func prop_default(prop: String) -> Dictionary:
	var w: WeaponDef = WeaponRegistry.shared().get_weapon(prop)
	if w == null or w.model_path == "":
		push_error("[TripoFigure] '%s' is not a weapon with a model (weapons/%s.json \"model\")" % [prop, prop])
		return {}
	var basis := Basis(Vector3(0.0, 1.0, 0.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0))
	return {"bone": w.hand_bone, "pos": w.hand_pos, "quat": basis.get_rotation_quaternion(), "scale": w.hand_scale}


## Props held in a pose that are not weapons, by the bomb row that draws them (MOVEMENT 2026-11-12: the grenade of the throw
## timeline; its model and its one size are the row's since 2026-11-16, §11.6 step 0).
const HELD_PROPS: Dictionary = {"grenade": "frag_grenade"}


## The model of the prop `prop` (a weapon, or one of `HELD_PROPS`), "" when it has none.
static func prop_model(prop: String) -> String:
	if HELD_PROPS.has(prop):
		var b: BombDef = BombRegistry.shared().get_bomb(String(HELD_PROPS[prop]))
		return b.model_path if b != null else ""
	var w: WeaponDef = WeaponRegistry.shared().get_weapon(prop)
	return w.model_path if w != null else ""


## The scale, in the hand bone's frame, that draws the held prop `prop` at its row's certified size (the size it keeps in flight
## and on the floor), or 0.0 when it has none (a weapon: its proportion is baked into its model, `WeaponDef.hand_scale`).
static func held_prop_scale(prop: String) -> float:
	if not HELD_PROPS.has(prop):
		return 0.0
	var b: BombDef = BombRegistry.shared().get_bomb(String(HELD_PROPS[prop]))
	if b == null or b.model_path == "" or b.height_gu <= 0.0:
		return 0.0
	var native: Vector3 = PropModelFit.native_size(b.model_path, Vector3.ZERO)
	return b.height_gu / (native.y * WORLD_SCALE) if native.y > 0.0 else 0.0


## A pose read from the Director's JSON (see `POSE_FILE`). Every bone is checked against the rig and a bad row is said loudly with its path; null when nothing usable is in it.
static func _pose_from_file(figure: String, _id: String, path: String) -> Animation:
	var errors: Array = []
	var row: Dictionary = JsonFile.read_object(path, "TripoFigure", errors)
	var rig := _rig(figure)
	if row.is_empty() or rig.is_empty():
		if not rig.is_empty():
			(rig["holder"] as Node).free()
		return null
	var holder := rig["holder"] as Node
	var skeleton := rig["skeleton"] as Skeleton3D
	var pose := Animation.new()
	pose.length = 0.1
	pose.set_meta("source", "file")
	var bones: Dictionary = row.get("bones", {})
	for name: String in bones:
		var idx: int = TripoPoseKitRef.find_bone(skeleton, name)
		var q: Array = bones[name] as Array if bones[name] is Array else []
		if idx < 0 or q.size() != 4:
			push_error("[TripoFigure] %s: bone '%s' is %s: skipped" % [path, name, "not in the rig" if idx < 0 else "not [x, y, z, w]"])
			continue
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, NodePath("%s:%s" % [holder.get_path_to(skeleton), skeleton.get_bone_name(idx)]))
		pose.rotation_track_insert_key(track, 0.0, Quaternion(float(q[0]), float(q[1]), float(q[2]), float(q[3])).normalized())
	if row.has("hips_pos"):   ## a whole-body stance places the Hips too
		var hips: int = TripoPoseKitRef.find_bone(skeleton, "Hips")
		var at: Vector3 = JsonFile.vector3(row.get("hips_pos"), Vector3.ZERO, "%s hips_pos" % path, errors)
		var track: int = pose.add_track(Animation.TYPE_POSITION_3D)
		pose.track_set_path(track, NodePath("%s:%s" % [holder.get_path_to(skeleton), skeleton.get_bone_name(hips)]))
		pose.position_track_insert_key(track, 0.0, at)
	var props: Dictionary = {}
	var rows: Dictionary = row.get("props", {})
	for prop: String in rows:
		if prop_model(prop) == "":
			push_error("[TripoFigure] %s: prop '%s' is unknown: skipped" % [path, prop])
			continue
		var placed: Dictionary = _placement_in(rows[prop], skeleton, "%s prop %s" % [path, prop], errors)
		if not placed.is_empty():
			props[prop] = placed
	pose.set_meta("props", props)
	if row.has("stow"):
		pose.set_meta("stow", _placement_in(row["stow"], skeleton, "%s stow" % path, errors))
	holder.free()
	if pose.get_track_count() == 0:
		push_error("[TripoFigure] %s holds no usable bone" % path)
		return null
	return pose


## A model's place in a bone's frame, as a pose file writes it: {bone, pos, quat, scale}. {} (loud) when the row is no such thing.
static func _placement_in(row: Variant, skeleton: Skeleton3D, what: String, errors: Array) -> Dictionary:
	var p: Dictionary = row as Dictionary if row is Dictionary else {}
	var q: Array = p.get("quat", []) as Array if p.get("quat") is Array else []
	if TripoPoseKitRef.find_bone(skeleton, String(p.get("bone", ""))) < 0 or q.size() != 4:
		push_error("[TripoFigure] %s: on a bone the rig lacks, or no quat [x, y, z, w]: skipped" % what)
		return {}
	return {"bone": String(p["bone"]), "pos": JsonFile.vector3(p.get("pos"), Vector3.ZERO, what + " pos", errors),
		"quat": Quaternion(float(q[0]), float(q[1]), float(q[2]), float(q[3])).normalized(), "scale": float(p.get("scale", 1.0))}


static func _placement_out(p: Dictionary) -> Dictionary:
	var pos: Vector3 = p["pos"]
	var q: Quaternion = p["quat"]
	return {"bone": p["bone"], "pos": [pos.x, pos.y, pos.z], "quat": [q.x, q.y, q.z, q.w], "scale": p["scale"]}


## A placement as the transform of the model in that bone's frame.
static func placement(p: Dictionary) -> Transform3D:
	return Transform3D(Basis(p["quat"] as Quaternion).scaled(Vector3.ONE * float(p["scale"])), p["pos"])


## `pose` as the JSON the Director's file uses (see `POSE_FILE`), bones by Mixamo name without prefix. For the dump that starts a Blender session and for the selftest.
static func pose_to_json(figure: String, id: String, pose: Animation) -> Dictionary:
	var bones: Dictionary = {}
	var hips_pos: Array = []
	for t in range(pose.get_track_count()):
		if pose.track_get_type(t) == Animation.TYPE_POSITION_3D:
			var at: Vector3 = pose.track_get_key_value(t, 0)
			hips_pos = [at.x, at.y, at.z]
		if pose.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var name: String = String(pose.track_get_path(t)).get_slice(":", 1)
		for prefix: String in MIXAMO_PREFIXES:
			if not prefix.is_empty() and name.begins_with(prefix):
				name = name.trim_prefix(prefix)
				break
		var q: Quaternion = pose.track_get_key_value(t, 0)
		bones[name] = [q.x, q.y, q.z, q.w]
	var props: Dictionary = {}
	var have: Dictionary = pose.get_meta("props", {})
	for prop: String in have:
		props[prop] = _placement_out(have[prop])
	var out: Dictionary = {"format": "infiltraitor-pose", "v": 1, "figure": figure, "id": id, "bones": bones, "props": props}
	if not hips_pos.is_empty():
		out["hips_pos"] = hips_pos
	if pose.has_meta("stow"):
		out["stow"] = _placement_out(pose.get_meta("stow"))
	return out


## The pose `id` of `figure` (`POSES`) as a one-key Animation: the listed bones' rotations at one time of a bank clip, then its arms solved when the spec says so.
## Null (loud) when the clip is missing or the solve fails.
static func solved_pose(figure: String, id: String) -> Animation:
	if not POSES.has(id):
		push_error("[TripoFigure] no pose '%s' (have %s)" % [id, POSES.keys()])
		return null
	var spec: Dictionary = POSES[id]
	var src: Animation = _load_bank_animation(figure, String(spec["clip"]))
	if src == null:
		return null
	var pose := Animation.new()
	pose.length = 0.1
	var wanted: PackedStringArray = spec["bones"]
	for t in range(src.get_track_count()):
		if src.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var bone: String = String(src.track_get_path(t)).get_slice(":", 1)
		for prefix: String in MIXAMO_PREFIXES:
			if not prefix.is_empty() and bone.begins_with(prefix):
				bone = bone.trim_prefix(prefix)
				break
		if not wanted.has(bone):
			continue
		var track: int = pose.add_track(Animation.TYPE_ROTATION_3D)
		pose.track_set_path(track, src.track_get_path(t))
		pose.rotation_track_insert_key(track, 0.0, src.rotation_track_interpolate(t, float(spec["time"])))
	if pose.get_track_count() != wanted.size():
		push_warning("[TripoFigure] the pose '%s' of %s has %d of its %d bones (the clip lacks the rest: they keep whatever is playing)" % [id, figure, pose.get_track_count(), wanted.size()])
	if spec.has("two_hand_aim"):
		var rig := _rig(figure)
		var idle: Animation = _load_bank_animation(figure, "idle")
		var solved: bool = not rig.is_empty() and idle != null \
			and TripoPoseKitRef.solve_two_hand_aim(rig["skeleton"] as Skeleton3D, idle, pose, spec["two_hand_aim"])
		if not rig.is_empty():
			(rig["holder"] as Node).free()
		if not solved:
			push_error("[TripoFigure] the pose '%s' of %s could not be solved" % [id, figure])
			return null
	pose.set_meta("source", "solved")
	var props: Dictionary = {}
	for prop: String in spec.get("props", []):
		props[prop] = prop_default(prop)
	pose.set_meta("props", props)
	return pose


## The LIGHT rig of `figure` instantiated for reading its rest data: {holder, skeleton}; the caller frees the holder. {} (loud) when it cannot be read.
static func _rig(figure: String) -> Dictionary:
	var scene := load(rig_path(figure, true)) as PackedScene
	if scene == null:
		push_error("[TripoFigure] cannot load %s" % rig_path(figure, true))
		return {}
	var holder := scene.instantiate()
	var skeletons: Array[Node] = holder.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		holder.free()
		push_error("[TripoFigure] %s has no skeleton" % rig_path(figure, true))
		return {}
	return {"holder": holder, "skeleton": skeletons[0]}


## [right wrist, left wrist, aim direction] of `pose` laid over the idle pose (skeleton space, +Z the front): what the layer will show at weight 1. For the selftest.
static func pose_wrists(figure: String, pose: Animation) -> Array[Vector3]:
	var rig := _rig(figure)
	var idle: Animation = _load_bank_animation(figure, "idle")
	var out: Array[Vector3] = []
	if not rig.is_empty() and idle != null:
		out = TripoPoseKitRef.wrists_under(rig["skeleton"] as Skeleton3D, idle, pose)
	if not rig.is_empty():
		(rig["holder"] as Node).free()
	return out


## The footed clip `id` of `figure` from its file (see `CLIP_FILE`), handing over to `next_clip` (the game set's own, already decoded). Its last frame's Hips are
## brought onto `next_clip`'s at the handoff, the difference spread over the passage and taken back out of the travel, so the body lands where the next clip
## stands with the feet where the timeline put them. Null (loud) when it cannot be built.
static func _hips_at(clip: Animation, t: float) -> Variant:
	for k in range(clip.get_track_count()):
		if clip.track_get_type(k) == Animation.TYPE_POSITION_3D and String(clip.track_get_path(k)).ends_with(HIPS):
			return clip.position_track_interpolate(k, t)
	return null


static func footed_clip(figure: String, id: String, next_clip: Animation, prev_clip: Animation = null, looped: bool = false) -> Animation:
	var path: String = CLIP_FILE % [figure, id]
	var errors: Array = []
	var row: Dictionary = JsonFile.read_object(path, "TripoFigure", errors)
	var frames: Array = row.get("frames", []) as Array if row.get("frames") is Array else []
	var fps: float = float(row.get("fps", 24.0))
	var spec: Dictionary = FOOTED_CLIPS.get(id, {})
	var held: bool = looped or bool(spec.get("hold", false))   ## a passage INTO a held pose (the crouch): no clip after it, its last frame is the pose
	if frames.size() < 2 or (next_clip == null and not held):
		push_error("[TripoFigure] %s: %s" % [path, "no next clip to hand over to" if next_clip == null else "fewer than two frames"])
		return null
	var rig := _rig(figure)
	if rig.is_empty():
		return null
	var holder := rig["holder"] as Node
	var skeleton := rig["skeleton"] as Skeleton3D
	var skel_path: String = String(holder.get_path_to(skeleton))
	var hips_name: String = skeleton.get_bone_name(TripoPoseKitRef.find_bone(skeleton, HIPS))
	holder.free()
	var handoff_frame: Variant = spec.get("next_frame", row.get("run_frame", 0))
	var handoff: float = (float(handoff_frame) if handoff_frame != null else 0.0) / fps   ## a loop has no frame to hand over at (null)
	var n: int = frames.size()
	var last: Dictionary = frames[n - 1]
	var delta := Vector3.ZERO   ## a held pose ends exactly where the timeline put it
	if next_clip != null:
		var next_hips: Variant = _hips_at(next_clip, handoff)
		if next_hips == null:
			push_error("[TripoFigure] %s: the next clip has no Hips track" % path)
			return null
		delta = (next_hips as Vector3) - JsonFile.vector3(last.get("hips_pos"), Vector3.ZERO, "%s hips_pos" % path, errors)
	var delta0 := Vector3.ZERO   ## at the first frame, to the clip it leaves (a stop): spread the other way
	if prev_clip != null:
		var prev_hips: Variant = _hips_at(prev_clip, float(spec.get("prev_frame", 0)) / fps)
		if prev_hips == null:
			push_error("[TripoFigure] %s: the clip it leaves has no Hips track" % path)
			return null
		delta0 = (prev_hips as Vector3) - JsonFile.vector3((frames[0] as Dictionary).get("hips_pos"), Vector3.ZERO, "%s hips_pos" % path, errors)
	var meets: Dictionary = {}   ## bone -> the turn from the timeline's first frame to the clip it leaves
	if bool(spec.get("meet", false)):
		for t in range(prev_clip.get_track_count()):
			var joint: String = String(prev_clip.track_get_path(t)).get_slice(":", 1).trim_prefix(hips_name.trim_suffix(HIPS))
			var first: Array = ((frames[0] as Dictionary).get("bones", {}) as Dictionary).get(joint, [])
			if prev_clip.track_get_type(t) == Animation.TYPE_ROTATION_3D and first.size() == 4:
				meets[joint] = prev_clip.rotation_track_interpolate(t, float(spec.get("prev_frame", 0)) / fps) * Quaternion(float(first[0]), float(first[1]), float(first[2]), float(first[3])).normalized().inverse()
	var anim := Animation.new()
	anim.length = float(n - 1) / fps
	anim.loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
	var tracks: Dictionary = {}
	var hips_track: int = anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(hips_track, NodePath("%s:%s" % [skel_path, hips_name]))
	var travel := PackedFloat32Array()
	var morphs: Dictionary = {}
	for k in range(n):
		var fr: Dictionary = frames[k]
		var t: float = float(k) / fps
		var u: float = float(k) / float(n - 1)
		var bones: Dictionary = fr.get("bones", {})
		for bone: String in bones:
			if not tracks.has(bone):
				var idx: int = anim.add_track(Animation.TYPE_ROTATION_3D)
				anim.track_set_path(idx, NodePath("%s:%s%s" % [skel_path, hips_name.trim_suffix(HIPS), bone]))
				tracks[bone] = idx
			var q: Array = bones[bone]
			var turn := Quaternion(float(q[0]), float(q[1]), float(q[2]), float(q[3])).normalized()
			if meets.has(bone):
				turn = Quaternion.IDENTITY.slerp(meets[bone], 1.0 - smoothstep(0.0, 1.0, u)) * turn
			anim.rotation_track_insert_key(int(tracks[bone]), t, turn)
		var hips: Vector3 = JsonFile.vector3(fr.get("hips_pos"), Vector3.ZERO, "%s hips_pos" % path, errors) + delta * u + delta0 * (1.0 - u)
		anim.position_track_insert_key(hips_track, t, hips)
		var moved: Vector3 = JsonFile.vector3(fr.get("travel"), Vector3.ZERO, "%s travel" % path, errors)
		travel.append(moved.z - delta.z * u - delta0.z * (1.0 - u) + delta0.z)   ## along the front (+Z); what went into the Hips comes out of the ground covered
		var m: Dictionary = fr.get("morphs", {})
		for name: String in m:
			var values: PackedFloat32Array = morphs.get(name, PackedFloat32Array())   ## a packed array is a value: append to the copy, store it back
			values.append(float(m[name]))
			morphs[name] = values
	if not errors.is_empty():
		return null
	anim.set_meta(&"start_travel", travel)
	anim.set_meta(&"start_fps", fps)
	anim.set_meta(&"start_handoff", handoff)
	anim.set_meta(&"start_morphs", morphs)
	if row.has("travel_m"):
		anim.set_meta(TRAVEL_META, float(row["travel_m"]))
	return anim


## A LOOP read back like a footed clip (`tripo_pose_lab.py clip_out`), played in place and looping: a melee row's idle at its grip (`WeaponDef.idle`,
## MOVEMENT 2026-12-04). Its first frame is the draw's last stop. Null (loud) when it cannot be built.
static func loop_clip(figure: String, id: String) -> Animation:
	return footed_clip(figure, id, null, null, true)


## A turn on the spot, played once: it starts and ends on the idle's frame 90, the end turned by the meta `turn_deg` about the actor's middle. Null (loud) when it cannot be built.
static func turn_clip(figure: String, id: String) -> Animation:
	var clip: Animation = loop_clip(figure, id)
	if clip == null:
		return null
	clip.loop_mode = Animation.LOOP_NONE
	var errors: Array = []
	clip.set_meta("turn_deg", float(JsonFile.read_object(CLIP_FILE % [figure, id], "TripoFigure", errors).get("turn_deg", 0.0)))
	return clip


## The wall act `id` of `figure` as a held clip over `idle`'s frame 90, null when the figure has no such file. Meta `wall`: {axis, distance, side} from the file.
static func wall_clip(figure: String, id: String, idle: Animation) -> Animation:
	var path: String = POSE_FILE % [figure, WALL_PREFIX + id]
	if not FileAccess.file_exists(path):
		return null
	var pose: Animation = _pose_from_file(figure, WALL_PREFIX + id, path)
	if pose == null:
		return null
	var errors: Array = []
	var row: Dictionary = JsonFile.read_object(path, "TripoFigure", errors)
	var over_rot: Dictionary = {}
	var over_pos: Dictionary = {}
	for t in range(pose.get_track_count()):
		var bone: String = String(pose.track_get_path(t)).get_slice(":", 1)
		if pose.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			over_rot[bone] = pose.track_get_key_value(t, 0)
		elif pose.track_get_type(t) == Animation.TYPE_POSITION_3D:
			over_pos[bone] = pose.track_get_key_value(t, 0)
	var clip := Animation.new()
	clip.length = WALL_SECONDS
	clip.loop_mode = Animation.LOOP_LINEAR
	for t in range(idle.get_track_count()):
		var kind: int = idle.track_get_type(t)
		if kind != Animation.TYPE_ROTATION_3D and kind != Animation.TYPE_POSITION_3D:
			continue
		var bone: String = String(idle.track_get_path(t)).get_slice(":", 1)
		var track: int = clip.add_track(kind)
		clip.track_set_path(track, idle.track_get_path(t))
		if kind == Animation.TYPE_ROTATION_3D:
			var q: Quaternion = over_rot[bone] if over_rot.has(bone) else idle.rotation_track_interpolate(t, WALL_REFERENCE_SECONDS)
			clip.rotation_track_insert_key(track, 0.0, q)
			clip.rotation_track_insert_key(track, WALL_SECONDS, q)
		else:
			var p: Vector3 = over_pos[bone] if over_pos.has(bone) else idle.position_track_interpolate(t, WALL_REFERENCE_SECONDS)
			clip.position_track_insert_key(track, 0.0, p)
			clip.position_track_insert_key(track, WALL_SECONDS, p)
	clip.set_meta("wall", row.get("wall", {}))
	return clip


## The way from the standing idle to the wall act `held` (`wall_clip`'s), its last frame that pose (`TripoWallLean`); played backwards it is the way back. Null (loud) when it cannot be built.
## `held` gets its breath with it.
static func lean_clip(figure: String, id: String, idle: Animation, held: Animation) -> Animation:
	var rig := _rig(figure)
	if rig.is_empty():
		return null
	var clip: Animation = TripoWallLeanRef.passage(rig["skeleton"] as Skeleton3D, idle, held, held.get_meta("wall", {}), "%s %s" % [figure, id])
	if clip != null:
		TripoWallLeanRef.breathe(rig["skeleton"] as Skeleton3D, held)
	(rig["holder"] as Node).free()
	return clip


## The game set of `figure` built from the bank, for a skeleton whose Hips rest at `hips_rest` (what the tool writes): the clips, then the poses.
static func build_library(figure: String, hips_rest: Vector3) -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	for id: String in GAME_CLIPS:
		var anim: Animation = bank_clip(figure, id, hips_rest)
		if anim == null:
			return null
		lib.add_animation(id, anim)
	for id: String in IDLE_VARIANTS:
		var variant: Animation = bank_clip(figure, id, hips_rest)
		if variant == null:
			return null
		lib.add_animation(id, variant)
	for suffix: String in WALL_SIZES[figure]:
		for id: String in WALL_IDS:
			var wall: Animation = wall_clip(figure, id + suffix, lib.get_animation("idle"))
			if wall == null:
				continue
			var lean: Animation = lean_clip(figure, id + suffix, lib.get_animation("idle"), wall)
			if lean == null:
				return null
			lib.add_animation(WALL_PREFIX + id + suffix, wall)
			lib.add_animation(LEAN_PREFIX + id + suffix, lean)
	for id: String in TURN_CLIPS:
		if FileAccess.file_exists(CLIP_FILE % [figure, id]):
			var turn: Animation = turn_clip(figure, id)
			if turn == null:
				return null
			lib.add_animation(id, turn)
	for id: String in GAIT_LOOPS:   ## before the passages that lead into them
		var gait: Animation = loop_clip(figure, id)
		if gait == null:
			return null
		lib.add_animation(id, gait)
	for id: String in FOOTED_CLIPS:
		if FileAccess.file_exists(CLIP_FILE % [figure, id]):
			var spec: Dictionary = FOOTED_CLIPS[id]
			var prev: Animation = lib.get_animation(String(spec["prev"])) if spec.has("prev") else null
			var next: Animation = lib.get_animation(String(spec["next"])) if spec.has("next") else null
			var footed: Animation = footed_clip(figure, id, next, prev)
			if footed == null:
				return null
			lib.add_animation(id, footed)
	for id: String in POSES:
		var pose: Animation = bank_pose(figure, id)
		if pose == null:
			return null
		lib.add_animation(POSE_PREFIX + id, pose)
	var timeline_ids: PackedStringArray = AimSequenceRef.pose_ids(figure, AimSequenceRef.PISTOL_DRAW)   ## the Director's timelines: one pose per keyed frame, each from its own file
	timeline_ids.append_array(AimSequenceRef.pose_ids(figure, AimSequenceRef.THROW_OVERHAND))
	timeline_ids.append_array(AimSequenceRef.pose_ids(figure, "draw_crouch_pistol"))   ## the crouched draw (2026-11-15; `ActorMesh3D.DRAW_CROUCH`)
	timeline_ids.append_array(AimSequenceRef.pose_ids(figure, AimSequenceRef.LONG_DRAW))   ## the long guns' draw (2026-11-22; `ActorMesh3D.FAMILY_DRAWS`)
	var own_draws: PackedStringArray = []   ## a long gun's own draw (`WeaponDef.draw`, 2026-11-26): a figure without its file simply has none
	for wid: String in WeaponRegistry.shared().registry:
		var d: String = String(WeaponRegistry.shared().registry[wid].draw)
		if d != "" and not own_draws.has(d) and FileAccess.file_exists(AimSequenceRef.SEQUENCE_FILE % [figure, d]):
			own_draws.append(d)
			timeline_ids.append_array(AimSequenceRef.pose_ids(figure, d))
	for wid: String in WeaponRegistry.shared().registry:   ## a melee row's idle loop (2026-12-04): a figure without its file simply has none
		var idle: String = String(WeaponRegistry.shared().registry[wid].idle)
		if idle != "" and not lib.has_animation(idle) and FileAccess.file_exists(CLIP_FILE % [figure, idle]):
			var loop: Animation = loop_clip(figure, idle)
			if loop == null:
				return null
			lib.add_animation(idle, loop)
	for id: String in ONE_SHOT_CLIPS:   ## the club blow (2026-12-13): the swing and what it does to the struck man; a figure without a file has none
		if FileAccess.file_exists(CLIP_FILE % [figure, id]):
			var shot: Animation = loop_clip(figure, id)
			if shot == null:
				return null
			shot.loop_mode = Animation.LOOP_NONE
			lib.add_animation(id, shot)
	var holds: PackedStringArray = CARRY_HOLDS.duplicate()
	for place: String in STOW_PLACES:
		holds.append_array(["reach_" + place, "lift_" + place])
	for wid: String in WeaponRegistry.shared().registry:
		for hold: String in holds:
			var carry: String = "carry_%s_%s" % [wid, hold]
			if FileAccess.file_exists(POSE_FILE % [figure, carry]):
				timeline_ids.append(carry)
	for hold: String in GUN_HOLDS:
		timeline_ids.append("hold_pistol_" + hold)
	for id: String in timeline_ids:
		var pose: Animation = bank_pose(figure, id)
		if pose == null:
			return null
		lib.add_animation(POSE_PREFIX + id, pose)
	return lib
