## ActorMesh3D — an actor as a live skinned mesh on the 3D board (RENDER3D R3D-ACTORS, `ACTOR` D64).
##
## THE MESH SHOWS, `ActorPose` DECIDES (step 3, the bridge). The contract the retired `ActorBillboard3D` kept: the sprite still
## owns every decision — facing (D44's four, D47's snap at the GU boundary), posture, grip, weapon, the walk's progress,
## the throw and the head's grid angle — and this node reads them each frame through `ActorPose.mesh_state()` and turns
## them into a yaw, an action and a time. Nothing in the actor's logic knows which of the two draws it.
##
## A clip is never PLAYED: it is SEEKED, so the walk stays locked to the ground covered and the throw to the pose's own clock, which is
## what fires `throw_released`.
##
## LIT the board's way (`actor_mesh3d.gdshader`: no Godot light, one cell-plane fetch; Moto: 9 walking rigs +1.0 ms),
## its materials kept in sync by `Board3DLive.register_prop_light_material()` exactly as a prop's are.
##
## PLACED in BASE world coordinates: the feet are the sprite's 2D position through `Board3DLive.ground_point()` (the N
## lattice in every view), the yaw is the base grid step's, so a camera yaw turns the figure with the board for free.
##
## THE FIGURE (MOVEMENT MV-4, 2026-11-05) is a Tripo one on the Mixamo skeleton: the agent's is the male unless `TRIPO_FIGURE=female`, a guard's is its family's
## (`TRIPO_BY_FAMILY`). The first rig (`agent_live.glb`, 20 joints) left on 2026-12-19 with its officer. The agent wears the LIGHT Agent
## (`TripoFigure`: 65 Mixamo joints, the dressed set, the coat two-sided, its emblem, the legs pushing it) and
## plays the game set's clips: `idle` on its own clock while the actor stands, the move clip (`TRIPO_MOVE`, `walk` by default)
## while it walks, phased by the GROUND it covers (one pass of the clip per its `travel_m`), so the feet do not slide at any step
## length. Facing (D44, D47's snap), position and gravity are this node's, unchanged. THE PISTOL (2026-11-08): with `weapon` `_pistol` and `grip` `_aimed` the aim layer
## (`ActorAimPose3D`, `AIM_STOPS`) takes the arms from the clip through the draw (fists at the sternum, the gun comes out of the coat) to a two-handed aim, and back on cancel.
## THE LONG GUNS (2026-11-22, `FAMILY_DRAWS`): a weapon held as the shotgun draws on its own timeline, out of the coat's right flap with the left hand, to the hip
## or on to the shoulder (`ActorPose.shot_stance`). Kneeling, the same draw over the kneel's legs, all the way to the shoulder (`KneelDraw`).
## A SHORT one goes with the Agent low in both hands (2026-12-25, `_low_of`), on a stealth walk of his own (`GAIT_PASSAGES` "sneak"), a long one at his hip in a fight.
## Not yet on that figure (2026-11-08): prone, the clip
## transitions (a snap, D47's default) and the corrective coat keys (`ACTOR` D103, only on the base).
class_name ActorMesh3D
extends Node3D

const SHADER_PATH := "res://godot/shaders/actor_mesh3d.gdshader"
const SILHOUETTE_SHADER_PATH := "res://godot/shaders/actor_mesh_silhouette3d.gdshader"
## After the world's opaque geometry and the cutaway fill (10), before the cutaway lines (127): the billboard's slot.
const SILHOUETTE_PRIORITY := 20
const SHADOW_SHADER := "res://godot/shaders/ground_overlay3d.gdshader"
## Above the floor, under every ground overlay's lift (0.01+).
const SHADOW_LIFT: float = 0.005
## The contact shadow (Director, 2026-11-09): black, this opaque at the centre, this wide on the ground (world units), fading through the rings (share of the radius, share of the opacity) to
## nothing at the last one.
const CONTACT_SHADOW_OPACITY: float = 1.0
const CONTACT_SHADOW_RADIUS: float = 0.27
const CONTACT_SHADOW_RINGS: Array = [[0.35, 0.6], [1.0, 0.0]]
const CONTACT_SHADOW_SEGMENTS: int = 32
## The eyes from the head bone, in world units (1 unit = 1 GU).
const EYE_ABOVE_HEAD_BONE: float = 0.07
const EYE_AHEAD_OF_HEAD_BONE: float = 0.06
const HeadTurnRef = preload("res://godot/scripts/geometry/actor_head_turn3d.gd")
## A guard family that wears a Tripo body on the Agent's skeleton (ENEMIES_MASTER_PLAN §12.12-§12.13): the model, and the figure
## whose game clips it plays. `maps`: the model's material name -> its painted map in the character's textures/ folder, read by
## the game itself so the Director's edit of that PNG reaches the board on save (Godot reimports it); it replaces the copy inside
## the GLB. A head and a uniform are separate maps (2026-11-20), so one head goes with any uniform. The rank-and-file guard (2026-11-19) is the FID's male Standard, retiring the white rig.
## The first THUGS (ENEMIES_MASTER_PLAN §12.15, 2026-12-02) are cut from one Tripo stack and painted from their reference sheet;
## a map gives a guard one of them by name (`actors.bodies`, `GuardEnemy.body`): the family is "_" + that name. A ponytail
## painted strand by strand has a map of its own (`Enemy_hair`, biker_female 2026-12-10).
const TRIPO_BY_FAMILY := {
	"_enemy_white": {"figure": "male", "enemy": ["FID", "guard_male", "ENEMY_FID_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_fid_male_head.png", "Enemy_body": "enemy_fid_male_body.png"}, "weapon": "shotgun"},
	"_biker_female": {"figure": "female", "enemy": ["BUNSEN", "biker_female", "ENEMY_BIKER_FEMALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_biker_female_head.png", "Enemy_body": "enemy_biker_female_body.png", "Enemy_hair": "enemy_biker_female_hair.png"}},
	"_biker_male": {"figure": "male", "enemy": ["BUNSEN", "biker_male", "ENEMY_BIKER_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_biker_male_head.png", "Enemy_body": "enemy_biker_male_body.png"}},
	"_soldier_male": {"figure": "male", "enemy": ["CALM_WATERS", "soldier_male", "ENEMY_SOLDIER_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_soldier_male_head.png", "Enemy_body": "enemy_soldier_male_body.png"}},
	"_corp_male": {"figure": "male", "enemy": ["CORP", "corp_male", "ENEMY_CORP_MALE_LIGHT.glb"], "maps": {"Enemy_head": "enemy_corp_male_head.png", "Enemy_body": "enemy_corp_male_body.png"}},
	## The HEAD POOL (ENEMIES_MASTER_PLAN §12.16, 2026-12-17): the bench's heads on the Agent's shared coatless body (enemy_pool_export.py),
	## so every grip and clip is the Agent's. `scale` (optional) makes the whole figure taller, the weapon in its hand with it.
	## `body` (§12.18, 2026-12-18): the one clothed body every thug of the figure wears (enemy_pool_pack.py); the thug's own model is then
	## only its head and hands, put on that body's skeleton (`_tripo_scene`).
	## `weapon` (2026-12-18): the main weapon in sight, carried casually in the holds the game set has for it (`pose_carry_<weapon>_<hold>`, tools/carry_pose.gd).
	## `stow` (2026-12-19): where this one keeps a pistol when his map gives him one (`TripoFigure.STOW_PLACES`, `HOLSTERS`).
	"_pool_biker_male": {"figure": "male", "enemy": ["BUNSEN", "biker_male", "ENEMY_BIKER_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_biker_male_pool_body.png", "Enemy_head": "enemy_biker_male_head.png"}, "scale": 1.1, "weapon": "shotgun_sawed_off", "stow": "front"},
	"_pool_corp_male": {"figure": "male", "enemy": ["CORP", "corp_male", "ENEMY_CORP_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_corp_male_pool_body.png", "Enemy_head": "enemy_corp_male_head.png"}, "weapon": "submachine_gun", "stow": "armpit"},
	"_pool_soldier_male": {"figure": "male", "enemy": ["CALM_WATERS", "soldier_male", "ENEMY_SOLDIER_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_soldier_male_pool_body.png", "Enemy_head": "enemy_soldier_male_head.png"}, "scale": 1.1, "weapon": "assault_rifle", "stow": "belt"},
	"_pool_guard_male": {"figure": "male", "enemy": ["FID", "guard_male", "ENEMY_GUARD_MALE_POOL.glb"], "body": "POOL_BODY_MALE.glb", "maps": {"Enemy_body": "enemy_guard_male_pool_body.png", "Enemy_head": "enemy_fid_male_head.png"}, "weapon": "shotgun", "stow": "belt"},
	"_pool_biker_female": {"figure": "female", "enemy": ["BUNSEN", "biker_female", "ENEMY_BIKER_FEMALE_POOL.glb"], "body": "POOL_BODY_FEMALE.glb", "maps": {"Enemy_body": "enemy_biker_female_pool_body.png", "Enemy_head": "enemy_biker_female_head.png", "Enemy_hair": "enemy_biker_female_hair.png"}, "weapon": "shotgun_sawed_off", "stow": "back"},
}
## D61: a GU is 1.60 m, and a GU is one world unit; the rig is authored in metres.
const METRES_TO_UNITS: float = 1.0 / 1.6
## How long the arms take to leave or take up the casual carry when a one-shot starts or ends.
const CARRY_EASE_S: float = 0.15
const GRIP_TRUNK_DEG: float = -40.0
const GRIP_ARMS_S: float = 0.2    ## the arms of a move with the club in hand, over the clip's and off again
const TRAIL_FROM_S: float = 0.30   ## a special blow's streak, in the swing's seconds: the club lands at 0.58
const TRAIL_TO_S: float = 0.80
const CARRY_BRACE_S: float = 0.25   ## a man about to be struck brings his weapon down in front of him, before the club lands (0.58 s)
## Standing at ease: how long a hold lasts, with one hand and with both (seconds, drawn between the two), and how long changing it takes; setting off, less.
const CARRY_ONE_S := Vector2(5.0, 9.0)
const CARRY_TWO_S := Vector2(3.0, 5.0)
const CARRY_CHANGE_S: float = 0.8
const CARRY_WALK_S: float = 0.4
## A PISTOL need not be in the hand all through a round (Director, 2026-12-19): how long it stays where it is kept (seconds), and how many holds it goes
## through when it is out. Taken from its place, or put back, the gun closes on its new one at this rate (a second's share of what is left).
const CARRY_STOWED_S := Vector2(9.0, 18.0)
const CARRY_OUT_HOLDS := Vector2i(2, 3)
const CARRY_CLOSE_RATE: float = 25.0
## What is worn where a pistol is kept; in the trousers, nothing is. Built by tools/asset_generation/weapons/holsters.py on the shared bodies.
const HOLSTERS: Dictionary = {"belt": "HOLSTER_BELT_%s.glb", "armpit": "HOLSTER_ARMPIT_%s.glb"}
## A pistol carried by a guard goes up to the aim from his hands (`ActorRaisePose3D`), not out of a coat: how long up, and down.
const CARRY_RAISE_S: float = 0.55
const CARRY_LOWER_S: float = 0.45
## On the alert (Director, 2026-12-19): the gun goes to the hip, or a pistol to both hands pointing at the floor ahead, in this long, and the trunk, the
## gun with it, takes this share of where the figure looks, up to this far; the head takes the rest.
const CARRY_ALERT_S: float = 0.35
const ALERT_HOLDS: PackedStringArray = ["hip", "low"]
const ALERT_TRUNK_SHARE: float = 0.55
const ALERT_TRUNK_LIMIT_DEG: float = 35.0
const TRUNK_BONES: PackedStringArray = ["Spine", "Spine1", "Spine2"]
## The figures are drawn after the board: a wall in front of one must be there already, or he would mark the stencil where nobody sees him
## (`actor_mesh_silhouette3d.gdshader`).
const FIGURE_PRIORITY := 1
## The family's `scale` (TRIPO_BY_FAMILY), 1 for every other actor.
var _family_scale: float = 1.0
const TripoFigureRef = preload("res://godot/scripts/geometry/tripo_figure.gd")
const TripoPoseKitRef = preload("res://godot/scripts/geometry/tripo_pose_kit.gd")
## Dev flags of the Tripo slice: which Agent the agent wears, and the clip it moves with.
const TRIPO_FIGURE_FLAG := "TRIPO_FIGURE"
## The Agent is the male LIGHT figure unless the flag says `female`.
const AGENT_FIGURE_DEFAULT := "male"
const TRIPO_MOVE_FLAG := "TRIPO_MOVE"
const TRIPO_MOVE_DEFAULT := "walk"
const TRIPO_RUN := "run"   ## the dash's clip: both AP spent on one move
const TRIPO_IDLE := "idle"
const IDLE_BENDS := "scratch"   ## the variant that bends the trunk forward: not for a guard holding a long gun
const CROUCH_CLIP := "crouch"
## THE AIM LAYER (MOVEMENT, 2026-11-08): while the actor holds the pistol AIMED the arms are pulled from whatever clip plays toward the pose
## `pose_aim_pistol` (`TripoFigure.POSES`, `ActorAimPose3D`); the pistol is in the right hand only then, and comes out as the fist rises
## (Director: no holster, it leaves the coat). `AIM_RAISE_S` / `AIM_LOWER_S` are the weight's travel; the gun shows from `PISTOL_SHOWN_FROM` of it.
const ImpactBurst3DRef = preload("res://godot/scripts/geometry/impact_burst3d.gd")
const ActorAimPoseRef = preload("res://godot/scripts/geometry/actor_aim_pose3d.gd")
const SwingTrail3DRef = preload("res://godot/scripts/geometry/swing_trail3d.gd")
const DroppedWeaponsRef = preload("res://godot/scripts/geometry/dropped_weapons3d.gd")
const ActorCarryPoseRef = preload("res://godot/scripts/geometry/actor_carry_pose3d.gd")
const IdleActsRef = preload("res://godot/scripts/geometry/idle_acts.gd")
const WallVisitRef = preload("res://godot/scripts/geometry/wall_visit.gd")
const ActorRaisePoseRef = preload("res://godot/scripts/geometry/actor_raise_pose3d.gd")
const ActorGestureRef = preload("res://godot/scripts/geometry/actor_gesture3d.gd")
const ActorCoverStanceRef = preload("res://godot/scripts/geometry/actor_cover_stance3d.gd")
const ActorBreathRef = preload("res://godot/scripts/geometry/actor_breath3d.gd")
const ActorTurnStanceRef = preload("res://godot/scripts/geometry/actor_turn_stance3d.gd")
const AimSequenceRef = preload("res://godot/scripts/geometry/aim_sequence.gd")
const GrenadeDrawRef = preload("res://godot/scripts/geometry/grenade_draw.gd")
const PackDrawRef = preload("res://godot/scripts/geometry/pack_draw.gd")
const KneelDrawRef = preload("res://godot/scripts/geometry/kneel_draw.gd")
const BowlThrowRef = preload("res://godot/scripts/geometry/bowl_throw.gd")
## The path of the raise: the idle arms, then the fists at the sternum (`draw_pistol`, at half way: the gun appears here, out of the coat), then the aim. `step_pistol` is passed through
## without resting (the third element): the front foot off the floor between the two.
const AIM_STOPS: Array = [["draw_pistol", 0.5], ["step_pistol", 0.7, true], ["aim_pistol", 1.0]]
const AIM_RAISE_S: float = 0.36
const AIM_LOWER_S: float = 0.24
const PISTOL_SHOWN_FROM: float = 0.5
## The coat opens for the draw (Director, 2026-11-09: the left hand pulls the lapel, the right goes into the gap): the morph `DRAW_COAT_SHAPE`, full at the draw's stop, closed again by
## `DRAW_COAT_CLOSED_AT` as the left hand lets go. The gun is hidden AT that stop and in the hand from the next frame on, already at the aim's place and size (the poses carry the same placement).
const DRAW_COAT_SHAPE: String = "DrawFix"
const DRAW_COAT_CLOSED_AT: float = 0.75
## THE SHOT (MOVEMENT, 2026-11-12): `fire_kick()` kicks the body by the shot's recoil profile (`ActorRecoil3D.profiles`, chosen from the hold family
## and the stance: the pistol's arms and the gun in the hand, up about its grip and back along the barrel; since 2026-11-22 the long gun's trunk and
## arms, at the hip or aimed, the gun fixed in the hands) and throws a spent case (`ShellCasings3D`) from `EJECT_PORT` (a point of the pistol model,
## on top of the slide) when the row throws one. The aim is HELD `SHOT_HOLD_S` after the shot even if the grip is lowered meanwhile, so the body
## comes back to it first. Since 2026-11-23 nothing lowers it after a shot anyway: the weapon stays where it fired until the agent walks or another
## item is chosen (the shot's fourth stage, `AgentShotController`).
const ActorRecoilRef = preload("res://godot/scripts/geometry/actor_recoil3d.gd")
const ActorLaunchPitchRef = preload("res://godot/scripts/geometry/actor_launch_pitch3d.gd")
const ShellCasingsRef = preload("res://godot/scripts/geometry/shell_casings3d.gd")
const ShotProjectilesRef = preload("res://godot/scripts/geometry/shot_projectiles3d.gd")
const SHOT_HOLD_S: float = 0.6
const EJECT_PORT := Vector3(0.06, 0.03, 0.0)
## The case's throw, metres/s: to the shooter's right, up, a little back.
const EJECT_RIGHT_M: float = 0.8
const EJECT_UP_M: float = 1.2
const EJECT_BACK_M: float = 0.2
## THE THROW (MOVEMENT, 2026-11-12, `PROMPTS/DONE/THROW_STUDY_2026-11-12.md` §5.1): the Director's timeline `throw_overhand` (`AimSequence`) on a second path layer. The raise
## goes idle -> cocked at the timeline's pace and HOLDS there while the player aims, turning to the cell he chooses on his feet since 2026-12-24 (`ActorPose.throw_aim_dir`,
## `ActorTurnStance3D`); a drawn pistol is put away first (the raise waits for `_aim_t` to reach 0); the release runs cocked -> release on the pose's clock (so its
## `throw_released` lands on the timeline's release frame), then the follow-through and the way back to the idle at the timeline's pace; the cancel plays the raise back.
## The grenade rides the right hand as the timeline places it, and the coat takes the timeline's `ThrowFix_*` morphs.
const THROW_TURN_RAD_S: float = TAU
## How close the body's yaw must be to the shot's target before the shot leaves (`facing_aim`): half a degree.
const AIM_FACING_EPS_RAD: float = 0.0087
## A figure that turns on its feet (`ActorPose.steps_round`): the most its trunk goes past the way it faces, an eighth of a turn (the nearest of four is never
## further) and a hair; and how fast it gets there, a share of what is left each second, up to so many radians.
const AIM_TRUNK_MOST_RAD: float = PI * 0.25 + 0.01
const AIM_TRUNK_RATE: float = 12.0
const AIM_TRUNK_RAD_S: float = PI * 1.25

var _board: Node3D = null
var _source: ActorPose = null
var _body: Node3D = null
var _materials: Array[ShaderMaterial] = []
## the name of the model's material a board-lit one replaced (an enemy's `maps` key: Enemy_head, Enemy_body)
const SOURCE_MATERIAL_META := &"source_material"
var _player: AnimationPlayer = null
var _head: SkeletonModifier3D = null
var _trunk: SkeletonModifier3D = null   ## the spine's part of where a figure on the alert looks (null: it carries no weapon)
var _alert: float = 0.0                 ## how far into the alert stance the figure is, 0..1
var _action: String = ""
var _skeleton: Skeleton3D = null
var _head_bone: int = -1
## HIS EYES, read off the head as it is DRAWN (the clip and every layer on it) at the moment the skeleton is posed, so what hangs from them is never a frame behind (the vision beam; Director,
## 2026-12-23: *"dar um peg no cone [...] pra ele ficar vinculado diretamente aos olhos"*). Read only once somebody asks (`follow_eyes`), and only while he is drawn. `eyes_at`: where they are,
## in the world, INF until then; `eyes_yaw`: the way they look, a grid angle in radians as `GuardEnemy.vision_angle`, NAN until then; `eyes_down`: how far below the level, radians.
signal eyes_moved
var eyes_at := Vector3.INF
var eyes_yaw: float = NAN
var eyes_down: float = 0.0
const EYES_BEARING_MIN: float = 0.2   ## looking straight down (or up) they have no bearing: below this much of it they keep the last
var _face_in_head := Basis.IDENTITY   ## the face in the head bone's own axes: +Z the way it looks, +Y the crown
var _stand_y: float = NAN            ## the height the feet rest at now (eased toward `Board3DLive.stand_height`)
var _yaw: float = 0.0                ## the body's yaw toward its grid facing (the head's clamp is relative to it)
var _front_yaw: float = 0.0          ## added to `_yaw` on the model (`TripoFigure.FRONT_YAW`: its front is +Z)
var _tripo_move: String = ""         ## the clip it moves with
var _tripo_units: float = 1.0        ## world units per metre of the 1 m Tripo export (its scale on the board)
var _aim: ActorAimPoseRef = null      ## the aim layer of a Tripo Agent (null: its game set carries no aim pose)
var _recoil: ActorRecoilRef = null  ## the shot's kick on the arms (null: no aim layer)
var _launch_pitch: ActorLaunchPitchRef = null   ## a grenade launcher's arms at the arc's launch angle (MV-6, 2026-11-29; null: no aim layer)
var _shot_t: float = INF             ## seconds since the last shot (the gun's own kick)
var _shot_hold: float = 0.0          ## the aim is held this long more after a shot
var _wanted: bool = false            ## this frame's aim update found the figure ready and asked for the gun
var _aim_t: float = 0.0              ## how far the aim has travelled, 0 (down) to 1 (held)
var _aim_target: float = 0.0         ## where it is heading this frame: 0, the long gun's hip stop, or 1 (`weapon_at_stance`)
var _pistol: Node3D = null           ## the pistol in the right hand (hidden until the fists reach the sternum)
var _pistol_holder: Node3D = null    ## carries the placement (the pose's, blended between the stops)
var _gun_hand: String = ""           ## the bone it hangs from now, as the timeline names it
var _figure: String = ""            ## the Tripo figure ("male" / "female"): a family model's grip may be its own per figure
var _held_id: String = ""            ## the weapon row whose model is in `_pistol_holder` (the family's reference until another is chosen)
var _held_def: WeaponDef = null      ## its row: its model's place in the reference's frame (`held_rel_for`) and its muzzle
var _held_rel: Transform3D = Transform3D.IDENTITY   ## that model's place in the holder as `_hold_model` set it: identity when a timeline of its own places it, else its row's grip on the reference
var _carry: ActorCarryPoseRef = null  ## the casual carry (`ActorPose.carry`): the arms over the idle and the walk (null: none)
var _carry_left: float = 0.0          ## seconds until a figure standing at ease changes its hold
var _carry_last: String = ""          ## the one-handed hold it was in last
var _carry_rng := RandomNumberGenerator.new()
var _carry_gun: Node3D = null         ## its weapon, a child of the place it is in now:
var _carry_hand: Node3D = null        ## the right hand's grip ...
var _carry_seat: Node3D = null        ## ... or where a pistol is kept (null: this one is never put away)
var _carry_alert: String = ""         ## the hold it takes on the alert (`ALERT_HOLDS`)
var _carry_pistol: bool = false       ## it is a pistol: holds of its own, and it may be put away
var _struck_gun: Vector3 = Vector3.INF   ## where his weapon was when the club met it (world): the burst's place, not the hand of the clip under the hold
var _disarmed: bool = false           ## the weapon has left his hand for good (`drop_weapon`): the arms are the clip's
var _carry_out: int = 0               ## how many more holds a pistol goes through before it is put away
var _attach_id: String = ""          ## the attachment on its muzzle ("" = none)
var _attach_def: AttachmentDef = null
## MOVEMENT §11.6 step 5 — the held model's pieces a shot moves (`WeaponDef.fx_*`): the piece that flies (hidden from the shot until the
## weapon is put away, or until a hook is wound back), the bow string (its drawn and fired meshes), the drum that turns while a line winds.
var _fx_part: Node3D = null
var _fx_string: MeshInstance3D = null
var _fx_string_drawn: Mesh = null
var _fx_string_fired: Mesh = null
var _fx_spin: Node3D = null
var _fx_spin_axis: Vector3 = Vector3.FORWARD
var _fx_spin_centre: Vector3 = Vector3.ZERO
var _fx_spin_base: Transform3D = Transform3D.IDENTITY
var _fx_spent: bool = false            ## the piece has left (the gun is "unloaded" until it is put away)
var _hook_handle: Dictionary = {}
var drum_turns_per_s: float = 4.0
var _attach_node: Node3D = null      ## its model, a child of the holder beside the weapon's
var _throw: ActorAimPoseRef = null   ## the throw's path layer (null: the figure has no throw timeline)
var _throw_seq: AimSequenceRef = null
var _throw_sets: Dictionary = {}     ## `_throw_key` -> [its layer, its timeline] (`_throw_set`), "standing" the bare timeline they come from; the two above are the one in use
var _throw_kind: String = "standing"
var _throw_w: float = 0.0            ## where along the throw's timeline the body is, 0..1
var _throw_phase: String = ""        ## "", "raise", "cancel", "release", "recover"
var _throw_grenade: Node3D = null    ## the grenade in the right hand (a BoneAttachment3D) and its placement holder
var _throw_grenade_holder: Node3D = null
var _throw_grenade_scale: float = 0.0   ## its certified size in the hand bone's frame (`TripoFigure.held_prop_scale`); 0 = the timeline's
var _throw_last_hand: Vector3 = Vector3.INF   ## where the grenade last was in the hand, global: the flight starts there
var _throw_morphs: Dictionary = {}   ## morph name -> blend shape index on the coat
var _throw_at_rest: bool = false     ## the grenade is hidden and the throw's coat keys are off, written when the throw ended
var _shown_yaw: float = NAN          ## the body's yaw on screen: the grid facing's, or eased toward it or toward what it aims at in place
var _turned: bool = true                 ## he is drawn facing the way he was told to
var _throw_turning_back: bool = false   ## the body is still turning back to its grid facing
var _stance_turn: ActorTurnStanceRef = null   ## the turn on the spot under what he holds up, and his aim off the way he faces (null: a guard)
var _cover: ActorCoverStanceRef = null         ## how he stands behind a cover (null until he first does)
var _gesture: ActorGestureRef = null           ## what his arms do over the pose he is in (null until the first)
var _cover_live: bool = false                  ## he is at one, or on his way to it or from it
var _clear_yaw: float = 0.0                    ## the way he faced the last time he was at none
var _aim_yaw: float = 0.0            ## how far off that is now
var _facing_aim: bool = true         ## the body faces the shot's target (or is aiming at none): `facing_aim()`
var _coat: MeshInstance3D = null     ## the figure's coat (null: it wears none); its keys are written by `_set_coat_shape` alone
var _dress: String = TripoFigureRef.OWN_DRESS   ## what the figure wears now (`TripoFigure.DRESSES`), after the pose's
var _dress_maps: Array[Texture2D] = []          ## the Agent's: every dress's maps, kept loaded
var _coat_shapes: PackedFloat64Array = PackedFloat64Array()   ## what each of its blend shapes was last set to
var _coat_draw_shape: int = -1       ## the draw's morph on it (`DRAW_COAT_SHAPE`), -1 = it has none
var _pistol_stops: Array = []        ## [[weight, placement {bone, pos, quat, scale}], ...] one per aim stop, from the poses' `props` meta
var _sequence: AimSequenceRef = null    ## the Director's timeline of the draw (`AimSequence`), when the figure has one: it replaces `AIM_STOPS`, the coat curve and the gun's blend
var _lower_s: float = AIM_LOWER_S    ## and back: the sequence's own duration too (Director 2026-11-11: a draw is quick by nature, the way back is as quick as the way there)
var _raise_s: float = AIM_RAISE_S    ## how long the weight takes to go 0 -> 1 (the sequence's own duration when there is one)
## THE CROUCHED DRAW (Director, 2026-11-15): a second aim layer from the timeline `draw_crouch_pistol` (the crouch's last frame held, the arms of the
## standing draw). One set per hold FAMILY and posture (`_aim_key`: "pistol:standing", "pistol:crouch", "shotgun:standing"), a Dictionary
## {layer, seq, raise, lower, hip, coat, morphs, family}; the active one is in `_aim` / `_sequence` / `_raise_s` / `_lower_s` / `_aim_kind` and changes only with
## the gun away (`_aim_t` 0): a posture or weapon change while aimed lowers the gun, then raises it in the new set.
const DRAW_CROUCH := "draw_crouch_pistol"
## THE LONG GUNS (MOVEMENT §11.6 step 3, Director 2026-11-17/18): a second hold family on the same gun node. Its timeline (`AimSequence.LONG_DRAW`) takes
## the gun out of the coat's right flap with the LEFT hand (the node's bone follows the timeline's: `_use_aim_set`), turns it level at the HIP and goes on
## to the shoulder at the EYE. The draw stops at the `hip` marker for the hip shot (the stance "hip", where the draw ends) and runs to the end for the
## aimed one ("aimed"). A family is a weapon row's `held_as`, drawn only when the held row has a model. Kneeling it is the same timeline over the kneel's
## legs (step 4, 2026-12-26: `KneelDraw`), all the way to the shoulder; a club has none there.
const FAMILY_DRAWS := {
	"pistol": {"standing": AimSequenceRef.PISTOL_DRAW, "crouch": DRAW_CROUCH},
	"shotgun": {"standing": AimSequenceRef.LONG_DRAW, "crouch": AimSequenceRef.LONG_DRAW},
}
const FROM_PACK := "pack/"   ## before a draw's name in an aim set's key: that weapon taken from under the pack, not out of the coat (`PackDraw`)
const RISE_CLIPS := {"run": "crouch_run", "walk": "crouch_walk", "sneak": "crouch_sneak", "creep": "crouch_creep"}   ## rising from the crouch into the gait (Director, 2026-11-15): a move ordered while fully crouched opens on it, not on the gait's start
## A WEAPON THAT GOES WITH HIM (Director, 2026-12-25), as the Agent walks and runs, and stands until he raises it or puts it away (`ActorPose.weapon_low`): a SHORT one low in both hands, its
## muzzle at the floor; in a fight a LONG gun, at his hip. The body is the clip's; the arms are a hold's laid over it, as a guard's carry: a short weapon's `sneak` on a bent back (the stealth
## walk and the run) and `low` upright, a long gun's own hip shot. That stance has him side on, so the trunk is turned until the barrel points where he goes. The gun leaves the path of its draw
## at a stop that path rests at, the hand in the coat, the hip or the aim, and comes back to it at one (`ActorRaisePose3D`: from whatever the body is doing); the draw's layer is off meanwhile.
## The run swings the trunk and the gun with it, so there the trunk is drawn toward its mean over the clip.
const LOW_HOLD := "hold_pistol_%s"
const LOW_DOWN_S: float = 0.45
const LOW_UP_S: float = 0.55
const LOW_CHANGE_S: float = 0.3   ## from one hold to the other, as the back bends
const LOW_STEADY: float = 0.6
const LOW_STEADY_S: float = 0.2
const STEADY_BONES: PackedStringArray = ["Spine", "Spine1", "Spine2", "Neck", "Head"]
var _lows: Dictionary = {}               ## an aim set's key -> how its weapon goes with him (`_low_of`)
var _low_t: float = 0.0                  ## 0 on the draw's path, 1 in the hold
var _low_steady: ActorAimPoseRef = null
var _low_turn: HeadTurnRef = null        ## the trunk behind a long gun's barrel (null: nothing goes with this figure, a guard's is a carry)
var _aim_sets: Dictionary = {}      ## `_aim_key` -> the set, built when first asked for (`_aim_set`); {} = this figure has no such draw
var _arms_built: bool = false        ## `_build_arms` has run: at load on the Agent, at its first weapon or throw on anyone else
var _lib: AnimationLibrary = null    ## the figure's game set
var _rig_key: String = ""            ## the figure and the order of its bones: what its pose paths are shared under (`ActorAimPose3D.load_shared`)
var _aim_at_rest: bool = false       ## the gun is away and the coat's draw keys are off, written when it got there
var _aim_kind: String = "pistol:standing"
var _aim_family: String = "pistol"   ## the active set's hold FAMILY ("pistol" / "shotgun"; a timeline of its own is its family's): what its shot kicks with
var _aim_hip_w: float = 1.0          ## the active set's weight for the stance "hip" (its `hip` marker; 1 = the set has one stance)
var _stance: String = "aimed"        ## the stance the figure is held at this frame (`ActorPose.shot_stance`): the hip shot's or the aimed one's
var _aim_morphs: Dictionary = {}     ## the active set's own coat keys (the long draw's `LongDrawFix_f*`): name -> blend shape index
var _armed_id: String = ""           ## the weapon row `_armed` was read for
var _armed: bool = false             ## that row has a model to draw (a row without one is not drawn: the figure keeps its arms down, as before)
var _run_pass: float = 0.0           ## the `run` clip's ground per pass (0 = the game set has none: a dash walks)
var _walked: float = 0.0             ## ground covered while walking, world units: the move clip's phase
## THE PASSAGES (MOVEMENT 2026-11-14): a move from standing opens on its gait's authored START (played on its own clock, scaled like the actor's travel:
## `ActorPose.dash_rate`; the gait's clip carries on from the start's last frame) and ends on one of its STOPS, chosen at the move's first frame: the foot
## whose contact in the gait's clip falls nearest to where the stop must start (`ActorPose.dash_len` minus the stop's reach), the stride evened by
## `_phase_k` (option A) so the contact falls exactly there. The actor's last step follows the stop (`ActorPose.stop_t`); the idle resumes on its frame 90.
## The run has two stops (its cycle is ~3.8 GU, so a dash ends on either foot); the walk one (its cycle is one GU: every walk ends in the same phase).
const GAIT_PASSAGES := {
	"run": {"clip": "run", "start": "run_start", "stops": {"l": "run_stop_l", "r": "run_stop_r"}, "contacts": [[14.0, "r"], [21.0, "l"], [29.0, "r"], [36.0, "l"]]},
	"walk": {"clip": "walk", "start": "walk_start", "stops": {"l": "walk_stop"}, "contacts": [[22.0, "l"], [50.0, "l"]]},
	"sneak": {"clip": "sneak", "start": "sneak_start", "stops": {"l": "sneak_stop"}, "contacts": [[22.0, "l"]]},   ## the stealth walk (2026-12-25), one stride a pass
	"creep": {"clip": "creep", "start": "", "stops": {"l": "creep_stop"}, "contacts": [[14.0, "l"]], "coat": "CrouchFix_f16"},   ## the crouched one (2026-12-31): off his knee and back onto it, the kneel's coat key on
}   ## contacts: the clip's footfalls, 24 fps frames (the run's 36 = its next loop's 6; the game walk is two cycles, 56 frames)
const PHASE_K_RANGE := Vector2(0.7, 1.4)   ## how far the stride may be evened; past it the move has no stop
var _gaits: Dictionary = {}          ## gait -> `_load_gait`'s row
var _gait: Dictionary = {}           ## the row of the move in progress
var _start_t: float = -1.0
var _was_walking: bool = false
var _phase_k: float = 1.0
var _stop_side: String = ""
var _was_stopping: bool = false
var _coat_keys: Dictionary = {}      ## coat morph name -> blend shape index, for the passage's keys and the run's own RUN_COAT_KEY
const IDLE_COAT_KEY := "IdleFix"     ## the idle's corrective coat key (one key for the whole idle, MOVEMENT 2026-11-13): on while the figure stands, off as the aim rises or it moves
const WALK_COAT_KEY := "WalkFix"     ## the walk's corrective coat key (`ACTOR` D103): on while the figure walks (not runs)
const RUN_COAT_KEY := "RunFix"       ## the run's corrective coat key (`ACTOR` D103), held at 1 while the figure runs so the passage hands over to the same coat
var _move_pass: float = 0.0          ## world units of ground one pass of the move clip covers
var _last_ground := Vector2(NAN, NAN)
var _idle_t: float = 0.0             ## the idle clip's own clock
var _idle_variant: String = ""       ## the idle a guard with empty hands stands in (`TripoFigure.IDLE_VARIANTS`, chosen from its name), "" = the plain idle
var _idle_variant_live: bool = true  ## false from any move or pose layer until the plain idle's loop wraps: the variant never cuts in over a pose it does not share
## The visit to the wall in progress (`WallVisit`, 2026-12-22), begun and ended by the guard (`ActorPose.lean_step`): it turns the body on the spot, leans it, and brings it back; null =
## none. `_visit_facing` is the yaw it set out from. `_visit_new`: its first frame, blended in from the act before it. `_visit_refused`: this figure cannot (said once).
var _visit: WallVisitRef = null
var _visit_facing: float = 0.0
var _visit_new: bool = false
var _visit_refused: bool = false
var _unseen: bool = true   ## not drawn last frame (the map opens, the fog lifts): whoever leans is found leaning
var _visit_hands: bool = false   ## the weapon was put where the visit wants it (a pistol in its holster, a long gun low in both hands)
var _taken: bool = false    ## what he was doing was taken from him half way (`_take_over`): the blend out of it goes on under whatever took him, a move included
## The cut between two idle acts, eased (Director, 2026-12-21: the jump is very visible): the skeleton as the old act left it, and how far the new one has taken over.
const ACT_BLEND_S: float = 0.45
const LOOK_HELD_S := Vector2(0.38, 0.60)   ## taken from a side he goes on looking where he looked until the hand is on him, and has let go of it by the second
const TAKEN_BLEND_S: float = 0.25   ## out of what a move or a visit cut short
var _blend_from: Array[Quaternion] = []
var _blend_hips: Vector3 = Vector3.ZERO
var _look_from: Dictionary = {}   ## neck and head bone -> how he held them as a takedown from his side began (`_hold_look`)
var _yaw_jump: float = 0.0   ## how far the body's yaw went round since the last frame
var _blend_t: float = 1.0
var _idle_deck: IdleActsRef = null   ## a guard's idle acts (`IdleActs`), dealt one per loop; null for the Agent
var _idle_rng := RandomNumberGenerator.new()   ## its own, seeded from the guard's name: the same guard plays the same sequence every run
var _idle_phased: bool = false       ## a guard's idle starts at a phase of its own, once (2026-12-20), so a group does not breathe in step
## THE CROUCH (2026-11-15): idle frame 90 -> kneeling (`TripoFigure.FOOTED_CLIPS` "crouch"), played once when the posture becomes "crouch", its
## last frame held while it stays so, and played backwards to stand up. {} = the figure has no crouch clip (it stands through the posture).
## `_crouch_t`: clip seconds, -1 = neither crouched nor rising.
var _crouch: Dictionary = {}
var _crouch_t: float = -1.0
var _knee_under: bool = false   ## he came crouched to a wall he kneels at: he is on his knee in the open under the cover's way in, until he is all the way there
var _burst: ImpactBurst3DRef = null
var _grip_arms: ActorAimPoseRef = null   ## the arms at the held club's grip over a walk or a run (`ActorPose.grip_moves`): its timeline's last stop, the arms alone
var _grip_kind: String = ""
var _grip_trunk: HeadTurnRef = null     ## and the trunk turned with them, as the grip's stance has it: the club over his right shoulder, not before his face
var _grip_yaw: float = 0.0
var _grip_turn: float = 0.0            ## 0-1, how much of the trunk's turn is in: it comes as the stance under it goes
var _turn_shown: String = ""           ## the turn on the spot in progress (`_show_turn`)
var _trail: SwingTrail3DRef = null       ## the streak of a special blow
var _trail_on: bool = false
var _club_ends: Array[Vector3] = []      ## the held club's head and middle, in its holder's space
var _hold_clip: String = ""         ## the held melee row's idle loop in the game set (`WeaponDef.idle`), "" = none: the body stands still at the grip
var _hold_t: float = 0.0             ## its clock
var _breath: ActorBreathRef = null    ## the Agent's, while the idle that would breathe for him is held
var _idle_cut: bool = false          ## the idle is held at `IDLE_REFERENCE_FRAME` while a pose layer is up
var _off_cover: bool = false         ## and as he comes off a cover, gone over to while he is still at it: his feet land where whatever he does next has them
## A wall is two voxels thick (D16, 1/8 GU each) and centred on its edge: its face is a quarter GU short of the edge, 0.375 GU from the cell's middle.
const WALL_FACE_GU: float = 0.375
const WALL_LONG_GUN_HOLD := "two_low"       ## how a long gun is held against a wall: a barrel on the shoulder would go through it
## The head during a visit follows the cone only when it is not behind him, and never faster than this: a quarter turned is a quarter the cone jumps against the body.
const VISIT_HEAD_FROM_BODY_DEG: float = 110.0
const VISIT_HEAD_RAD_S: float = 2.6
const HEAD_RAD_S: float = 8.0    ## the most the head turns on the body, and the trunk under it: a body that faces about at once (D47) would wring them over in one frame
const TRUNK_RAD_S: float = 4.0
var _trunk_yaw: float = 0.0
var _head_yaw: float = 0.0
var _head_eased: bool = false
const IDLE_REFERENCE_FRAME := 90.0   ## the idle frame every pose layer starts from (24 fps)
## `FREEZE_IDLE` (the light gate, 2026-11-12): the idle clip holds its first frame, so a capture does not depend on how many frames a
## view change took.
var _freeze_idle: bool = DevFlag.on("FREEZE_IDLE")
const FALL_GU_S: float = 3.0          ## how fast an actor drops onto lower ground (GU of height a second)
const CLIMB_GU_S: float = 1.5         ## and climbs back up
## Gameplay decides WHO is revealed (vision, skills and progress are gameplay, not physics); this only draws it: every
## part of the mesh an opaque wall covers becomes a striped silhouette (`actor_mesh_silhouette3d.gdshader`, chained as
## the `next_pass` of each board-lit surface). Off, nothing extra is drawn or allocated.
var reveal_behind_walls: bool = false:
	set(value):
		reveal_behind_walls = value
		_apply_reveal()
## Added to the silhouette's stripe scroll, in stripes (the billboard's knob of the same name).
var silhouette_phase: float = 0.0:
	set(value):
		silhouette_phase = value
		if _silhouette != null:
			_silhouette.set_shader_parameter("phase", value)
var _silhouette: ShaderMaterial = null
## R3D-LOOK item 7 (Director, 2026-10-05): the reveal silhouette takes its colour from the actor's FACTION, so a revealed guard and a
## revealed agent never read alike. Per faction: the two stripe colours and the outline. Unknown ids keep the shader's own lilac.
const REVEAL_PALETTES: Dictionary = {
	&"agent": {"stripe_a": Color(0.86, 0.96, 1.0), "stripe_b": Color(0.16, 0.28, 0.38), "outline_color": Color(1.0, 1.0, 1.0)},
	&"agency": {"stripe_a": Color(0.46, 0.64, 1.0), "stripe_b": Color(0.08, 0.14, 0.40), "outline_color": Color(0.30, 0.56, 1.0)},
	&"militia": {"stripe_a": Color(1.0, 0.52, 0.36), "stripe_b": Color(0.40, 0.10, 0.06), "outline_color": Color(1.0, 0.34, 0.18)},
	&"corporation": {"stripe_a": Color(1.0, 0.84, 0.30), "stripe_b": Color(0.38, 0.28, 0.04), "outline_color": Color(1.0, 0.74, 0.12)},
	&"network": {"stripe_a": Color(0.46, 0.96, 0.62), "stripe_b": Color(0.06, 0.30, 0.14), "outline_color": Color(0.28, 0.90, 0.46)},
}
var reveal_faction: StringName = &"":
	set(value):
		reveal_faction = value
		_apply_reveal_palette()


## Drive this mesh from `source`. Returns false (and logs) when the rig cannot be loaded, leaving nothing half-built.
func setup_actor(board: Node3D, source: ActorPose) -> bool:
	## The AGENT (family "") wears the Tripo Agent; a guard its family's body (TRIPO_BY_FAMILY).
	if source.frame_family != "" and not TRIPO_BY_FAMILY.has(source.frame_family):
		push_error("[ActorMesh3D] no figure for the family '%s' (have %s)" % [source.frame_family, TRIPO_BY_FAMILY.keys()])
		return false
	var tripo: String = _dev_value(TRIPO_FIGURE_FLAG, AGENT_FIGURE_DEFAULT) if source.frame_family.is_empty() else ""
	var tripo_rig: String = ""
	var tripo_body: String = ""
	if TRIPO_BY_FAMILY.has(source.frame_family):
		var row: Dictionary = TRIPO_BY_FAMILY[source.frame_family]
		tripo = String(row["figure"])
		var where: Array = row["enemy"]
		tripo_rig = ModelPaths.enemy(String(where[0]), String(where[1]), "game", String(where[2]))
		tripo_body = ModelPaths.enemy_shared(String(row["body"])) if row.has("body") else ""
		_family_scale = float(row.get("scale", 1.0))
	if not TripoFigureRef.FIGURES.has(tripo):
		push_error("[ActorMesh3D] %s=%s: expected one of %s" % [TRIPO_FIGURE_FLAG, tripo, TripoFigureRef.FIGURES])
		return false
	if not _load_tripo(board, tripo, _dev_value(TRIPO_MOVE_FLAG, TRIPO_MOVE_DEFAULT), tripo_rig, tripo_body):
		return false
	if TRIPO_BY_FAMILY.has(source.frame_family) and TRIPO_BY_FAMILY[source.frame_family].has("maps"):
		var where_t: Array = TRIPO_BY_FAMILY[source.frame_family]["enemy"]
		var maps: Dictionary = TRIPO_BY_FAMILY[source.frame_family]["maps"]
		for m: ShaderMaterial in _materials:
			var src_name: String = String(m.get_meta(SOURCE_MATERIAL_META, ""))
			if not src_name.begins_with("Enemy_"):
				continue   ## what it carries (the weapon) keeps its own texture
			if not maps.has(src_name):
				push_error("[ActorMesh3D] %s: material %s has no map in %s" % [source.frame_family, src_name, maps.keys()])
				return false
			var map_path: String = ModelPaths.enemy(String(where_t[0]), String(where_t[1]), "textures", String(maps[src_name]))
			var map := load(map_path) as Texture2D
			if map == null:
				push_error("[ActorMesh3D] %s: map %s missing" % [source.frame_family, map_path])
				return false
			m.set_shader_parameter("albedo_tex", map)
			m.set_shader_parameter("has_tex", 1.0)
	_source = source
	for gait: String in _gaits:
		var row: Dictionary = _gaits[gait]
		source.passages[gait] = {"start": row["start_dist"], "rise": (row["rise"] as Dictionary).get("start_dist", {}), "stops": row["pose_stops"]}
	if source.carry:
		_build_carry(source.weapon_id)
	_build_contact_shadow(source.get_parent())
	name = "Mesh_%s" % (source.get_parent().name if source.get_parent() != null else source.name)
	process_priority = 100  ## after the actor has moved and the sprite has decided, this frame
	_sync()
	return true


## `player` is seeked, never played: its own process would work the same pose out a second time every frame (2026-12-18).
static func _seek_only(player: AnimationPlayer) -> void:
	player.speed_scale = 0.0
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


## The model at `path`, or (`shared` named) the body at `shared` wearing the pieces of `path`: they are skinned to the same joints, so they
## move to that body's skeleton and the rest of their scene goes. Null (loud) when one of the two is missing or has no skeleton.
static func _tripo_scene(path: String, shared: String) -> Node3D:
	var found: Array[Node3D] = []
	for file: String in ([path] if shared.is_empty() else [shared, path]):
		var scene := load(file) as PackedScene
		var root: Node3D = scene.instantiate() as Node3D if scene != null else null
		if root != null:
			found.append(root)
		if root == null or root.find_children("*", "Skeleton3D", true, false).is_empty():
			push_error("[ActorMesh3D] cannot load the Tripo model %s, or it has no skeleton (build_agents.sh, enemy_pool_pack.py)" % file)
			for other: Node3D in found:
				other.free()
			return null
	if found.size() == 1:
		return found[0]
	_wear(found[0].find_children("*", "Skeleton3D", true, false)[0], found[1])
	return found[0]


## The pieces of `scene` moved to `skeleton`, whose joints they are skinned to; the rest of that scene goes.
static func _wear(skeleton: Node, scene: Node) -> void:
	for piece: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		piece.owner = null
		piece.get_parent().remove_child(piece)
		skeleton.add_child(piece)
		piece.skeleton = NodePath("..")
	scene.free()


## The Tripo Agent `figure` (LIGHT), dressed and board-lit, with the game set of its clips on its player (`TripoFigure`). False
## (loud) when the figure or its clips are missing, leaving nothing half-built. `rig` replaces the Agent's model with another body on
## his skeleton (a guard, TRIPO_BY_FAMILY), `shared` being the body it wears when that model is only a head; the clips stay the figure's.
func _load_tripo(board: Node3D, figure: String, move_clip: String, rig: String = "", shared: String = "") -> bool:
	var lib: AnimationLibrary = TripoFigureRef.library(figure)
	if lib == null:
		return false
	_figure = figure
	for clip: String in [TRIPO_IDLE, move_clip]:
		if not lib.has_animation(clip):
			push_error("[ActorMesh3D] the %s game clips have no '%s' (have %s)" % [figure, clip, lib.get_animation_list()])
			return false
	var body: Node3D = _tripo_scene(rig if not rig.is_empty() else TripoFigureRef.rig_path(figure, true), shared)
	if body == null:
		return false
	var players := body.find_children("*", "AnimationPlayer", true, false)
	var skeletons := body.find_children("*", "Skeleton3D", true, false)
	_board = board
	_body = body
	_tripo_move = move_clip
	_front_yaw = TripoFigureRef.FRONT_YAW
	_tripo_units = TripoFigureRef.WORLD_SCALE * _family_scale
	_move_pass = TripoFigureRef.travel_m(lib.get_animation(move_clip)) * _tripo_units
	if _move_pass <= 0.0:
		push_warning("[ActorMesh3D] the %s clip '%s' covers no ground: it will play frozen while the actor walks" % [figure, move_clip])
	if lib.has_animation(TRIPO_RUN):
		_run_pass = TripoFigureRef.travel_m(lib.get_animation(TRIPO_RUN)) * _tripo_units
	else:
		push_warning("[ActorMesh3D] the %s game clips have no '%s': a dash walks" % [figure, TRIPO_RUN])
	for gait: String in GAIT_PASSAGES:
		var g_clip: String = GAIT_PASSAGES[gait]["clip"]
		var g_pass: float = TripoFigureRef.travel_m(lib.get_animation(g_clip)) * _tripo_units if lib.has_animation(g_clip) else 0.0
		if g_pass > 0.0 and (gait == "run" or move_clip == "walk"):
			_gaits[gait] = _load_gait(lib, gait, g_pass)
	_body.scale = Vector3.ONE * _tripo_units
	add_child(_body)
	_apply_board_light(_body)
	TripoFigureRef.hide_pieces(_body, false)
	_skeleton = skeletons[0] as Skeleton3D
	_head_bone = TripoFigureRef.find_bone(_skeleton, "Head")
	if _head_bone >= 0:
		_face_in_head = _skeleton.get_bone_global_rest(_head_bone).basis.orthonormalized().inverse()   ## at rest the figure looks level along its front, +Z
	_lib = lib
	_rig_key = "%s/%x" % [figure, hash(_skeleton.get_concatenated_bone_names())]
	_coat = TripoFigureRef.coat_of(_body)
	if _coat != null:
		_coat_shapes.resize(_coat.get_blend_shape_count())
	if rig.is_empty():   ## before the head turn: a skeleton's modifiers run in child order
		_build_arms()
		_build_stance_turn()
	if _head_bone >= 0:
		_head = HeadTurnRef.new()
		_head.set("bones", PackedInt32Array([_head_bone]))
		_skeleton.add_child(_head)
	TripoFigureRef.dress_coat(_body, _skeleton, true, true)
	if rig.is_empty():
		_dress_maps = TripoFigureRef.dress_maps(figure)
		_put_on(ModelPaths.agent_game(figure, TripoFigureRef.PACK_FILE % figure.to_upper()), "agent_backpack.py")
		TripoFigureRef.wear(_body, figure, _dress)
	if _coat != null:
		var names: Array = [RUN_COAT_KEY, IDLE_COAT_KEY, WALK_COAT_KEY]
		if lib.has_animation(CROUCH_CLIP):
			var crouch_anim: Animation = lib.get_animation(CROUCH_CLIP)
			_crouch = {"len": crouch_anim.length, "fps": float(crouch_anim.get_meta(&"start_fps", 24.0)), "morphs": crouch_anim.get_meta(&"start_morphs", {})}
			names.append_array((_crouch["morphs"] as Dictionary).keys())
		for gait: String in _gaits:
			var row: Dictionary = _gaits[gait]
			names.append_array((row["start_morphs"] as Dictionary).keys())
			if not (row["rise"] as Dictionary).is_empty():
				names.append_array((row["rise"]["start_morphs"] as Dictionary).keys())
			for side: String in row["stops"]:
				names.append_array((row["stops"][side]["morphs"] as Dictionary).keys())
		for key: String in names:
			var idx: int = _coat.find_blend_shape_by_name(key)
			if idx >= 0:
				_coat_keys[key] = idx   ## a passage key the coat lacks (an empty one never shaped) plays without it
	if players.is_empty():   ## a model with no clip of its own (the pool's bodies) is imported without one
		players.append(AnimationPlayer.new())
		_body.add_child(players[0])
	_player = players[0] as AnimationPlayer
	_player.add_animation_library(TripoFigureRef.LIBRARY_NAME, lib)
	_seek_only(_player)
	return true


## One gait's passages read off the game set (`GAIT_PASSAGES`): its start and its stops, their ground per frame in GU and their coat keys.
func _load_gait(lib: AnimationLibrary, gait: String, g_pass: float) -> Dictionary:
	var spec: Dictionary = GAIT_PASSAGES[gait]
	var row: Dictionary = {"clip": spec["clip"], "coat": String(spec.get("coat", "")), "pass": g_pass, "contacts": spec["contacts"], "start_clip": spec["start"], "stop_clips": spec["stops"],
		"start_len": 0.0, "start_handoff": 0.0, "start_morphs": {}, "start_fps": 24.0, "start_dist": {}, "stops": {}, "pose_stops": {}, "rise": {}}
	if lib.has_animation(String(RISE_CLIPS[gait])):   ## rising from the crouch into the gait: the start's fields, from its own timeline
		var rise: Animation = lib.get_animation(String(RISE_CLIPS[gait]))
		var rdist := PackedFloat32Array()
		for d: float in rise.get_meta(&"start_travel", PackedFloat32Array()):
			rdist.append(d * _tripo_units)
		var rfps: float = float(rise.get_meta(&"start_fps", 24.0))
		row["rise"] = {"start_clip": RISE_CLIPS[gait], "start_len": rise.length, "start_handoff": float(rise.get_meta(&"start_handoff", 0.0)),
			"start_morphs": rise.get_meta(&"start_morphs", {}), "start_fps": rfps, "start_dist": {"fps": rfps, "dist": rdist}}
	if lib.has_animation(String(spec["start"])):
		var start: Animation = lib.get_animation(String(spec["start"]))
		row["start_len"] = start.length
		row["start_handoff"] = float(start.get_meta(&"start_handoff", 0.0))
		row["start_morphs"] = start.get_meta(&"start_morphs", {})
		row["start_fps"] = float(start.get_meta(&"start_fps", 24.0))
		var dist := PackedFloat32Array()
		for d: float in start.get_meta(&"start_travel", PackedFloat32Array()):
			dist.append(d * _tripo_units)
		row["start_dist"] = {"fps": row["start_fps"], "dist": dist}
	for side: String in spec["stops"]:
		var id: String = spec["stops"][side]
		if not lib.has_animation(id):
			continue
		var stop: Animation = lib.get_animation(id)
		var sdist := PackedFloat32Array()
		for d: float in stop.get_meta(&"start_travel", PackedFloat32Array()):
			sdist.append(d * _tripo_units)
		if sdist.size() < 2:
			continue
		var sfps: float = float(stop.get_meta(&"start_fps", 24.0))
		row["stops"][side] = {"len": stop.length, "fps": sfps, "morphs": stop.get_meta(&"start_morphs", {}), "reach": sdist[sdist.size() - 1]}
		row["pose_stops"][side] = {"fps": sfps, "dist": sdist}
	return row


## He breathes while he waits on a held pose: something raised, a cover, his knee. Not while his arms are on their way, nor as he fires, throws or goes. A guard has the idle acts for it (ENEMIES §12.22).
func _update_breath(state: Dictionary, walking: bool, dt: float) -> void:
	var waits: bool = not walking and not _freeze_idle and not arms_busy() and (_recoil == null or not _recoil.busy()) and String(state["turn_clip"]) == "" and not bool(state["under_way"]) \
		and (cover_settled() if _cover_live else _pose_layer_up(state) or _source.is_crouched()) and (_aim == null or not _aim.released)
	if _breath == null:
		if not waits:
			return
		_breath = ActorBreathRef.new()
		_skeleton.add_child(_breath)
		_breath.setup(_skeleton)
	_breath.step(waits, dt)


## What the arms do beyond the clips: the draw of a weapon, its shot, the throw. The Agent has it from the start, anyone else from the first time it takes
## a weapon up or throws (`_sync`), since 2026-12-18: every guard carried the thirty draws of the whole arsenal, worked through each frame for nothing.
func _build_arms() -> void:
	_arms_built = true
	_build_aim_layer()
	_build_low()
	_build_throw_layer()


## After the layers that hold a pose and before the kick and the launcher's pitch, which go by where the gun is once this has turned it.
func _build_stance_turn() -> void:
	_stance_turn = ActorTurnStanceRef.new()
	_add_arm_layer(_stance_turn)
	for after: SkeletonModifier3D in [_recoil, _launch_pitch]:
		if after != null:
			_skeleton.move_child(after, -1)


## `layer` on the skeleton, asleep until it has something to do (`active`): right after `after`, or before the head turn, for a skeleton's modifiers run in
## child order.
func _add_arm_layer(layer: SkeletonModifier3D, after: Node = null) -> void:
	layer.active = false
	_skeleton.add_child(layer)
	if after != null:
		_skeleton.move_child(layer, after.get_index() + 1)
	elif _head != null:
		_skeleton.move_child(layer, _head.get_index())


## The casual carry of the weapon `id` (ENEMIES §12.19): its holds (`pose_carry_<weapon>_<hold>` in the game set) as a layer under every other one, so the
## arms stay on the weapon while the legs idle or walk and an aim starts from them, and the weapon their `props` name in the hand. Every pistol is held
## as the family's reference is (`WeaponDef.held_rel_for`), and is kept where the figure's `stow` says. Said loudly when something is missing: the figure
## goes empty-handed.
func _build_carry(id: String) -> void:
	var w: WeaponDef = WeaponRegistry.shared().get_weapon(id)
	_carry_pistol = w != null and w.held_as == "pistol"
	var stem: String = TripoFigureRef.POSE_PREFIX + "carry_%s_" % ("pistol" if _carry_pistol else id)
	var place: String = String((TRIPO_BY_FAMILY[_source.frame_family] as Dictionary).get("stow", "")) if _carry_pistol else ""
	var poses: Dictionary = {}
	var props: Dictionary = {}
	for hold: String in TripoFigureRef.CARRY_HOLDS:
		if _lib.has_animation(stem + hold):
			poses[hold] = _lib.get_animation(stem + hold)
			props = (poses[hold] as Animation).get_meta("props", {})
			if ALERT_HOLDS.has(hold):
				_carry_alert = hold
	var kept: Dictionary = {}
	if place != "" and _lib.has_animation(stem + "reach_" + place) and _lib.has_animation(stem + "lift_" + place):
		poses[ActorCarryPoseRef.REACH] = _lib.get_animation(stem + "reach_" + place)
		poses[ActorCarryPoseRef.LIFT] = _lib.get_animation(stem + "lift_" + place)
		poses[ActorCarryPoseRef.STOWED] = Animation.new()
		kept = (poses[ActorCarryPoseRef.REACH] as Animation).get_meta("stow", {})
	var scene: PackedScene = load(w.model_path) as PackedScene if w != null and w.model_path != "" and not props.is_empty() else null
	if scene == null or _carry_alert == "" or (place != "" and kept.is_empty()):
		push_error("[ActorMesh3D] the %s game set has no whole carry of '%s' with a weapon in it (kept: '%s'; carry_pose.gd, then tripo_game_clips.gd)" % [_figure, id, place])
		return
	_carry = ActorCarryPoseRef.new()
	if not _carry.load_holds(_skeleton, poses, "%s/%s/%s" % [_rig_key, stem, place]):
		_carry.free()
		_carry = null
		return
	_add_arm_layer(_carry)
	_trunk = HeadTurnRef.new()
	for bone: String in TRUNK_BONES:
		_trunk.bones.append(TripoFigureRef.find_bone(_skeleton, bone))
	_add_arm_layer(_trunk)
	_carry_hand = _ride("CarryHand", props.values()[0])
	_carry_seat = _ride("CarrySeat", kept) if not kept.is_empty() else null
	var owner_name: String = String(_source.get_parent().name) if _source.get_parent() != null else id
	_carry_rng.seed = hash(owner_name + id)   ## its own: each guard changes hands in his own time, and the game's random numbers are not touched
	if _carry_seat != null and _carry_rng.randf() < 0.5:
		_carry.go_to(ActorCarryPoseRef.STOWED, CARRY_CHANGE_S)
	else:
		_carry_next()
	_carry_left = _carry_rng.randf_range(0.5, CARRY_ONE_S.y)
	_carry_gun = Node3D.new()
	var model := scene.instantiate() as Node3D
	model.transform = w.held_rel_for(_figure) if _carry_pistol else Transform3D.IDENTITY
	_carry_gun.add_child(model)
	(_carry_hand if _carry.in_hand else _carry_seat).add_child(_carry_gun)
	_apply_board_light(_carry_gun)
	if not _carry_pistol:
		_held_def = w   ## his long gun fires from where it is: its muzzle and its case are this row's
		_held_id = id
		_held_rel = Transform3D.IDENTITY
	if HOLSTERS.has(place):
		_put_on(ModelPaths.enemy_shared(String(HOLSTERS[place]) % _figure.to_upper()), "holsters.py")


## A place on the figure a weapon rides in: a node on the bone `placed` names, where it says (a pose file's placement).
func _ride(title: String, placed: Dictionary) -> Node3D:
	var attach := BoneAttachment3D.new()
	attach.name = title
	attach.bone_name = _skeleton.get_bone_name(TripoFigureRef.find_bone(_skeleton, String(placed["bone"])))
	_skeleton.add_child(attach)
	var at := Node3D.new()
	at.transform = TripoFigureRef.placement(placed)
	attach.add_child(at)
	return at


## The piece at `path`, skinned to his joints, put on him: a holster, the pack. `made_by`: the tool that writes it.
func _put_on(path: String, made_by: String) -> void:
	var scene: PackedScene = load(path) as PackedScene if ResourceLoader.exists(path) else null
	if scene == null:
		push_error("[ActorMesh3D] nothing at %s (tools/asset_generation, %s): he goes without it" % [path, made_by])
		return
	var root: Node = scene.instantiate()
	_apply_board_light(root)
	_wear(_skeleton, root)


## The next hold of a figure standing at ease (Director, 2026-12-18): one hand, both, the other one-handed hold, both, and so on. Walking, both hands.
func _carry_next(walking: bool = false) -> void:
	if _carry_pistol:
		_carry_next_pistol(walking)
		return
	var both: bool = walking or _carry.hold.begins_with("one_") or _carry.hold == "shoulder" or _carry.hold == _carry_alert
	var pool: Array[String] = []
	for hold: String in TripoFigureRef.CARRY_HOLDS:
		if hold != _carry_alert and _carry.has_hold(hold) and hold.begins_with("two_") == both and hold != _carry_last:
			pool.append(hold)
	if pool.is_empty():
		return
	var next: String = pool[_carry_rng.randi_range(0, pool.size() - 1)]
	if not both:
		_carry_last = next   ## never the same one-handed hold twice running
	_carry.go_to(next, CARRY_WALK_S if walking else CARRY_CHANGE_S)
	var wait: Vector2 = CARRY_TWO_S if both else CARRY_ONE_S
	_carry_left = _carry_rng.randf_range(wait.x, wait.y)


## A pistol's (Director, 2026-12-19): out of its place, pointing down or up by turns, and back there after a few. Walking with it, down.
func _carry_next_pistol(walking: bool) -> void:
	var next: String = "one_down"
	if not walking:
		if _carry_out <= 0 and _carry_seat != null and _carry.hold != ActorCarryPoseRef.STOWED and _carry.hold != "":
			_carry.go_to(ActorCarryPoseRef.STOWED, CARRY_CHANGE_S)
			_carry_left = _carry_rng.randf_range(CARRY_STOWED_S.x, CARRY_STOWED_S.y)
			return
		if _carry_out <= 0:
			_carry_out = _carry_rng.randi_range(CARRY_OUT_HOLDS.x, CARRY_OUT_HOLDS.y)
		_carry_out -= 1
		if _carry.hold == "one_down" or (_carry.hold != "one_up" and _carry_rng.randf() < 0.5):
			next = "one_up"
	_carry.go_to(next, CARRY_WALK_S if walking else CARRY_CHANGE_S)
	_carry_left = _carry_rng.randf_range(CARRY_ONE_S.x, CARRY_ONE_S.y)


## The weapon he carries is in his hand (not in its holster, nor on the floor).
func armed() -> bool:
	return _carry != null and not _disarmed and _carry.in_hand


func clip_seconds(id: String) -> float:
	return _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, id]).length


## His bones and his game set, for a scene that is worked out from how he is now (`TieScene`).
func skeleton() -> Skeleton3D:
	return _skeleton


func clips() -> AnimationLibrary:
	return _lib


## A clip made for him in play, in the set his figure shares: one of the same name goes.
func add_clip(id: String, clip: Animation) -> void:
	if _lib.has_animation(id):
		_lib.remove_animation(id)
	_lib.add_animation(id, clip)


## A zip tie round two of his limbs, where `at` has it in the world (its middle; +Y goes through it): it is drawn shut and stays on `bone` from here on. A plain ring and its end stand in for the model.
func wear_tie(bone: String, at: Transform3D) -> void:
	var on := _tie_on(bone)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.028
	ring.outer_radius = 0.037
	ring.rings = 16
	ring.ring_segments = 6
	var drawn := _tie_part(ring)
	on.add_child(drawn)
	drawn.global_transform = at * Transform3D(Basis.from_scale(Vector3(1.5, 1.0, 1.0) * _tripo_units), Vector3.ZERO)
	var shut: Vector3 = drawn.scale
	drawn.scale = shut * Vector3(1.35, 1.0, 1.5)
	drawn.create_tween().tween_property(drawn, "scale", shut, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	var tail := _tie_part(_strap(0.05))
	drawn.add_child(tail)
	tail.position = Vector3(0.0, 0.0, 0.055)


## The tie in his hand, before it is round anything: the caller frees it.
func take_tie(bone: String) -> Node3D:
	var on := _tie_on(bone)
	var strap := _tie_part(_strap(0.15))
	on.add_child(strap)
	## Across his closed hand, most of it out past the thumb.
	strap.global_basis = on.global_basis.orthonormalized() * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * _tripo_units)
	strap.global_position = on.global_transform.origin + on.global_basis.orthonormalized() * Vector3(0.035 if bone.begins_with("Left") else -0.035, 0.05, 0.02) * _tripo_units
	return on


func _tie_on(bone: String) -> BoneAttachment3D:
	var on := BoneAttachment3D.new()
	on.bone_name = _skeleton.get_bone_name(TripoFigureRef.find_bone(_skeleton, bone))
	_skeleton.add_child(on)
	return on


func _strap(long: float) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = Vector3(0.007, 0.004, long)
	return box


func _tie_part(mesh: PrimitiveMesh) -> MeshInstance3D:
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color(0.03, 0.03, 0.035)
	black.render_priority = FIGURE_PRIORITY
	mesh.material = black
	var drawn := MeshInstance3D.new()
	drawn.mesh = mesh
	return drawn


func has_clip(id: String) -> bool:
	return _player != null and _player.has_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, id])


## The weapon leaves his hand: the node that draws it, where it is, for `DroppedWeapons3D` to take. Null when there is none in it.
func drop_weapon() -> Node3D:
	if not armed():
		return null
	_disarmed = true
	if _source.impact_bone == "RightHand":
		_struck_gun = _carry_gun.global_position
	_source.one_shot_armed = false
	if _pistol != null:
		_pistol.visible = false
	for found: Node in _carry_gun.find_children("*", "MeshInstance3D", true, false):   ## no longer his: it does not show through walls as he does
		var mi := found as MeshInstance3D
		for s in range(mi.get_surface_override_material_count()):
			var m := mi.get_surface_override_material(s) as ShaderMaterial
			if m != null:
				m.next_pass = null
				_materials.erase(m)
	return _carry_gun


## A one-shot (the fall) has the whole body, the arms leaving the weapon's pose in CARRY_EASE_S, unless he keeps the weapon through it
## (`ActorPose.one_shot_armed`); the weapon stays in the hand until the aim's own is out.
func _update_carry(walking: bool) -> void:
	if _carry == null:
		return
	var delta: float = get_process_delta_time()
	_carry.weight = move_toward(_carry.weight, 1.0 if not _disarmed and (_source.one_shot == "" or _source.one_shot_armed) else 0.0, delta / CARRY_EASE_S)
	_carry.active = _carry.weight > 0.0 and not _carry.asleep()
	if _disarmed:
		_alert = move_toward(_alert, 0.0, delta / CARRY_ALERT_S)
		return
	_carry_gun.visible = _pistol == null or not _pistol.visible
	var at: Node3D = _carry_hand if _carry.in_hand else _carry_seat
	if _carry_gun.get_parent() != at:
		_carry_gun.reparent(at)   ## where it is in the world, then it closes on its new place
	if not _carry_gun.transform.is_equal_approx(Transform3D.IDENTITY):
		_carry_gun.transform = _carry_gun.transform.interpolate_with(Transform3D.IDENTITY, minf(delta * CARRY_CLOSE_RATE, 1.0))
	_alert = move_toward(_alert, 1.0 if _source.alert and _visit == null else 0.0, delta / CARRY_ALERT_S)   ## the stance is for one who faces it: first he comes off the wall
	if _source.one_shot != "":
		if _source.one_shot_brace and _carry.in_hand:
			_carry.go_to("one_down" if _carry_pistol else _carry_alert, CARRY_BRACE_S)   ## a pistol leaves the other arm free to go up
		return
	if _source.alert:
		_carry_out = 1   ## calm again, he does not put it away at once
		_carry.go_to(_carry_alert, CARRY_ALERT_S)
		return
	if _freeze_idle:
		return
	if _visit != null and _visit.has_hands() and (not _carry_pistol or _carry_seat != null):
		## a pistol rests in its holster while its owner leans on a wall (the arms of the pose are free: crossed, in a pocket); a long gun stays low in both hands
		var hold: String = ActorCarryPoseRef.STOWED if _carry_pistol else WALL_LONG_GUN_HOLD
		if _carry.hold != hold and _carry.has_hold(hold):
			_carry.go_to(hold, CARRY_CHANGE_S)
		_visit_hands = true
		return
	if _visit_hands:
		_visit_hands = false
		_carry_left = 0.0   ## he is off the wall: the usual turns again
	if walking:
		if not _carry.hold.begins_with("two_") and _carry.hold != ActorCarryPoseRef.STOWED and not (_carry_pistol and _carry.hold == "one_down"):
			_carry_next(true)
		return
	_carry_left -= delta
	if _carry_left <= 0.0:
		_carry_next()


## The stops of the timeline named `timeline` as `ActorAimPose3D` reads them, from the game set's poses. [] (said) when the set lacks one.
func _stops_of(seq: AimSequenceRef, timeline: String) -> Array:
	var stops: Array = []
	for stop: Dictionary in seq.stops:
		if stop.has("pose"):   ## made for him, not in the set (`PackDraw`)
			stops.append([float(stop["weight"]), stop["pose"], bool(stop["passing"])])
			continue
		var pose_id: String = TripoFigureRef.POSE_PREFIX + String(stop["id"])
		if not _lib.has_animation(pose_id):
			push_warning("[ActorMesh3D] the %s game set has no '%s': this figure does without '%s' (run godot/scripts/tools/tripo_game_clips.gd)" % [_figure, pose_id, timeline])
			return []
		stops.append([float(stop["weight"]), _lib.get_animation(pose_id), bool(stop["passing"])])
	return stops


## A path layer along `stops` on this skeleton (a plain one unless it is handed in), named after its `timeline`; null (said by the layer) when the poses do not
## fit the rig.
func _path_layer(stops: Array, timeline: String, after: Node = null, layer: ActorAimPoseRef = ActorAimPoseRef.new()) -> ActorAimPoseRef:
	if not layer.load_shared(_skeleton, stops, "%s/%s" % [_rig_key, timeline]):
		layer.free()
		return null
	_add_arm_layer(layer, after)
	return layer


## The blend shapes of the coat the timeline `seq` drives, name -> index; a key the coat lacks (an empty one, never shaped) plays without it.
func _coat_morphs_of(seq: AimSequenceRef) -> Dictionary:
	var morphs: Dictionary = {}
	if _coat != null:
		for morph: String in seq.at(0.5)["morphs"]:
			var idx: int = _coat.find_blend_shape_by_name(morph)
			if idx >= 0:
				morphs[morph] = idx
	return morphs


## The aim layer and the pistol in the right hand of a Tripo Agent, from the game set's `pose_aim_pistol`. Missing pose or model: said loudly, the agent
## simply does not aim (it stands through it, as before).
func _build_aim_layer() -> void:
	if _carry != null and not _carry_pistol:
		_build_long_raise()
		return
	_sequence = AimSequenceRef.shared(_figure, AimSequenceRef.PISTOL_DRAW)
	var stops: Array = _stops_of(_sequence, AimSequenceRef.PISTOL_DRAW) if _sequence != null else []
	var layer: ActorAimPoseRef = null
	if _carry != null and not stops.is_empty():   ## a guard's pistol is in his hands already: up from there to the timeline's last stop, the aim
		_sequence = null
		stops = [[1.0, stops.back()[1], false]]
		layer = _path_layer(stops, "CARRY_RAISE", null, ActorRaisePoseRef.new())
	elif stops.is_empty():   ## no timeline: the plain draw
		_sequence = null
		for stop: Array in AIM_STOPS:
			var pose_id: String = TripoFigureRef.POSE_PREFIX + String(stop[0])
			if not _lib.has_animation(pose_id):
				push_warning("[ActorMesh3D] the %s game set has no '%s': the agent will not aim (run godot/scripts/tools/tripo_game_clips.gd)" % [_figure, pose_id])
				return
			stops.append([float(stop[1]), _lib.get_animation(pose_id), stop.size() > 2])
	if layer == null:
		layer = _path_layer(stops, AimSequenceRef.PISTOL_DRAW if _sequence != null else "AIM_STOPS")
	if layer == null:
		return
	_aim = layer
	_build_recoil()
	var pitch: ActorLaunchPitchRef = ActorLaunchPitchRef.new()
	if pitch.setup(_skeleton):
		_launch_pitch = pitch
		_add_arm_layer(pitch)   ## after the recoil: the arc's angle is held under the kick of the launch
	else:
		pitch.free()
	_raise_s = _sequence.raise_seconds() if _sequence != null else (CARRY_RAISE_S if _carry != null else AIM_RAISE_S)
	_lower_s = _raise_s if _sequence != null else (CARRY_LOWER_S if _carry != null else AIM_LOWER_S)
	_aim_kind = _aim_key("pistol", "standing")
	_aim_family = "pistol"
	_aim_sets[_aim_kind] = {"layer": _aim, "seq": _sequence, "raise": _raise_s, "lower": _lower_s, "hip": 1.0, "morphs": {}, "family": "pistol"}
	_build_pistol(stops)
	if _carry == null:
		_aim_set(_aim_key("pistol", "crouch"))   ## the reference weapon kneels at once; any other draw waits for its weapon
	_coat_draw_shape = _coat.find_blend_shape_by_name(DRAW_COAT_SHAPE) if _coat != null else -1
	if _coat != null and _coat_draw_shape < 0:
		push_warning("[ActorMesh3D] the %s coat has no '%s' morph: it stays closed through the draw" % [_figure, DRAW_COAT_SHAPE])


## What lies under every hold of a weapon that goes with him: the Agent's alone, who takes it out of a coat.
func _build_low() -> void:
	if _aim == null or _carry != null or _sequence == null:
		return
	if _run_pass > 0.0:
		_low_steady = _path_layer([[1.0, _mean_pose(_lib.get_animation(TRIPO_RUN), STEADY_BONES), false]], "LOW_STEADY")
	_low_turn = HeadTurnRef.new()
	for bone: String in TRUNK_BONES:
		_low_turn.bones.append(TripoFigureRef.find_bone(_skeleton, bone))
	_add_arm_layer(_low_turn)
	for layer: SkeletonModifier3D in [_low_steady, _low_turn]:
		if layer != null:
			_skeleton.move_child(layer, _aim.get_index())
	_low_of(_aim_kind)


## How the weapon of the aim set `kind` goes with him, built the first time it is asked for: {"arms": its holds' layer, "ways": [[the stop's weight on the draw's path, the layer from the hold
## to it], ...] ascending, "gun": its place in the hand, "square": the bones' rotations its barrel's heading is read from ({}: it points at the floor)}. {} = he puts it away to move: a kneeling
## draw, or, said, a game set or a timeline without the hold.
func _low_of(kind: String) -> Dictionary:
	if not _lows.has(kind):
		_lows[kind] = _build_low_set(kind) if _low_turn != null and kind.ends_with(":standing") else {}
	return _lows[kind]


func _build_low_set(kind: String) -> Dictionary:
	var aim_set: Dictionary = _aim_set(kind)
	var seq: AimSequenceRef = aim_set.get("seq")
	if seq == null:
		return {}
	var stops: Array = _stops_of(seq, kind).filter(func(stop: Array) -> bool: return not bool(stop[2]))
	var poses: Dictionary = {}
	var gun := Transform3D.IDENTITY
	var square: Dictionary = {}
	if String(aim_set["family"]) == "pistol":
		for hold: String in TripoFigureRef.GUN_HOLDS:
			var id: String = TripoFigureRef.POSE_PREFIX + LOW_HOLD % hold
			if not _lib.has_animation(id):
				push_warning("[ActorMesh3D] the %s game set has no '%s': he puts a short weapon away to move (sneak_gait.gd, then tripo_game_clips.gd)" % [_figure, id])
				return {}
			poses[hold] = _lib.get_animation(id)
			gun = TripoFigureRef.placement(((poses[hold] as Animation).get_meta("props", {}) as Dictionary)["pistol"])   ## the same in every hold
	else:
		var hip: float = aim_set["hip"]
		stops = stops.filter(func(stop: Array) -> bool: return is_equal_approx(float(stop[0]), hip))
		if stops.is_empty():
			push_warning("[ActorMesh3D] the %s '%s' timeline does not rest at its hip: he puts the gun away to move" % [_figure, kind])
			return {}
		poses["low"] = _arms_of(stops[0][1])
		gun = seq.at(hip)["gun"]
		square = TripoPoseKitRef.bone_rotations(_skeleton, _lib.get_animation(TRIPO_IDLE), IDLE_REFERENCE_FRAME / 24.0)
		square.merge(TripoPoseKitRef.bone_rotations(_skeleton, poses["low"], 0.0), true)
	var arms: ActorCarryPoseRef = ActorCarryPoseRef.new()
	if not arms.load_holds(_skeleton, poses, "%s/LOW_%s" % [_rig_key, kind]):
		arms.free()
		return {}
	_add_arm_layer(arms)
	var layers: Array[SkeletonModifier3D] = [arms]
	var ways: Array = []
	for stop: Array in stops:
		var path: Array = [[1.0, _with_the_idles(stop[1], poses["low"]), false]]
		var by: Animation = seq.way_round(float(stop[0]))
		if by != null:
			path.push_front([0.5, _with_the_idles(by, poses["low"]), true])
		var way: ActorAimPoseRef = _path_layer(path, "LOW_%s_FROM_%.3f" % [kind, float(stop[0])], null, ActorRaisePoseRef.new() if by == null else ActorAimPoseRef.new())
		if way == null:
			return {}
		ways.append([float(stop[0]), way])
		layers.append(way)
	for layer: SkeletonModifier3D in layers:
		_skeleton.move_child(layer, (aim_set["layer"] as Node).get_index())
	return {"arms": arms, "ways": ways, "gun": gun, "square": square}


## `pose` with the bones `hold` keys and it does not (the fingers) as the idle's frame 90 has them, which is what shows under a draw there: they close on the gun, and let go of it, on the way.
func _with_the_idles(pose: Animation, hold: Animation) -> Animation:
	var whole := pose.duplicate() as Animation
	var idle: Animation = _lib.get_animation(TRIPO_IDLE)
	for track in range(hold.get_track_count()):
		var path: NodePath = hold.track_get_path(track)
		var from: int = idle.find_track(path, Animation.TYPE_ROTATION_3D)
		if from >= 0 and whole.find_track(path, Animation.TYPE_ROTATION_3D) < 0:
			var at: int = whole.add_track(Animation.TYPE_ROTATION_3D)
			whole.track_set_path(at, path)
			whole.rotation_track_insert_key(at, 0.0, idle.rotation_track_interpolate(from, IDLE_REFERENCE_FRAME / 24.0))
	return whole


## The bones `names` at their mean over `clip`, as a pose.
func _mean_pose(clip: Animation, names: PackedStringArray) -> Animation:
	var mean := Animation.new()
	var bones: Array = Array(names).map(func(id: String) -> int: return TripoFigureRef.find_bone(_skeleton, id))
	for track in range(clip.get_track_count()):
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D or not bones.has(_skeleton.find_bone(String(clip.track_get_path(track)).get_slice(":", 1))):
			continue
		var first: Quaternion = clip.rotation_track_interpolate(track, 0.0)
		var sum := Vector4.ZERO
		for f in range(roundi(clip.length * 24.0)):
			var q: Quaternion = clip.rotation_track_interpolate(track, f / 24.0)
			sum += Vector4(q.x, q.y, q.z, q.w) * (1.0 if q.dot(first) >= 0.0 else -1.0)
		sum = sum.normalized()
		var at: int = mean.add_track(Animation.TYPE_ROTATION_3D)
		mean.track_set_path(at, clip.track_get_path(track))
		mean.rotation_track_insert_key(at, 0.0, Quaternion(sum.x, sum.y, sum.z, sum.w))
	return mean


## The gun between its draw's path and the hold it goes with him in, where `low` asks for it; false when it is on the path, which waits otherwise at the stop it was left at. Down from the stop
## he is at; up straight to the aim, or a long gun's hip; away by way of the coat.
func _update_low(low: bool, state: Dictionary, dt: float) -> bool:
	if _low_t <= 0.0 and (not low or absf(_aim_t - _aim_target) > 1e-4):
		return false
	var held: Dictionary = _lows[_aim_kind]
	var arms: ActorCarryPoseRef = held["arms"]
	if _low_t <= 0.0:
		arms.hold = ""   ## his arms are the stop's still: the hold under them is simply taken
		_low_turn.yaw = -_barrel_heading(held)
	elif _low_t >= 1.0 and not low:
		_aim_t = _low_stop(held["ways"], _aim_target)
	_low_t = move_toward(_low_t, 1.0 if low else 0.0, dt / (LOW_DOWN_S if low else LOW_UP_S))
	for way: Array in held["ways"]:
		way[1].weight = 1.0 - _low_t
		way[1].active = _low_t > 0.0 and _low_t < 1.0 and is_equal_approx(float(way[0]), _aim_t)
	var bent: bool = float(state["walk"]) >= 0.0 and String(state["gait"]) != "walk" and float(state["stop_t"]) < 0.0
	arms.go_to("sneak" if bent and arms.has_hold("sneak") else "low", LOW_CHANGE_S)
	arms.active = _low_t > 0.0
	_low_turn.active = _low_t > 0.0 and _low_turn.yaw != 0.0
	if _low_steady != null:
		_low_steady.weight = move_toward(_low_steady.weight, LOW_STEADY if bent and String(state["gait"]) == "run" and _start_t < 0.0 else 0.0, dt / LOW_STEADY_S)
		_low_steady.active = _low_steady.weight > 0.0
	return true


## How far from its stop into the hold the gun is, on the ease of the body's own way there.
func _lowered() -> float:
	return smoothstep(0.0, 1.0, _low_t)


## The stop, of those `ways` leave the draw's path at, nearest `weight` on it.
static func _low_stop(ways: Array, weight: float) -> float:
	var nearest: float = ways[0][0]
	for way: Array in ways:
		if absf(float(way[0]) - weight) < absf(nearest - weight):
			nearest = way[0]
	return nearest


## How far to his left the barrel of the gun in his hands would point over a square trunk in the hold `held`; 0 for a short weapon, which points at the floor.
func _barrel_heading(held: Dictionary) -> float:
	var square: Dictionary = held["square"]
	if square.is_empty():
		return 0.0
	var gun: Transform3D = TripoPoseKitRef.bone_global(_skeleton, TripoFigureRef.find_bone(_skeleton, _pistol.bone_name), square, {}) * (held["gun"] as Transform3D)
	var muzzle: Vector3 = _held_muzzle()
	var barrel: Vector3 = gun * muzzle - gun.origin if muzzle != Vector3.INF else gun.basis.x
	return atan2(barrel.x, barrel.z)


## The kick's layer: after the aim, before the head turn.
func _build_recoil() -> void:
	var recoil: ActorRecoilRef = ActorRecoilRef.new()
	if recoil.setup(_skeleton):
		_recoil = recoil
		_add_arm_layer(recoil)
	else:
		recoil.free()


## A GUARD'S LONG GUN goes up (ENEMIES §12.21 part C): from the hip his alert already holds it at (the path's weight 0, so the hip shot moves nothing)
## to the last stop of the weapon's own draw (its family's, when it has none). The gun stays the carried one, in the same grip: no second model, and the
## raise lasts what the Agent's takes from his hip to his eye.
func _build_long_raise() -> void:
	var w: WeaponDef = _held_def
	var own: String = w.draw if w.draw != "" and AimSequenceRef.shared(_figure, w.draw) != null else ""
	var seq_name: String = own if own != "" else AimSequenceRef.LONG_DRAW
	var seq: AimSequenceRef = AimSequenceRef.shared(_figure, seq_name)
	var stops: Array = _stops_of(seq, seq_name) if seq != null else []
	if stops.is_empty():
		push_warning("[ActorMesh3D] the %s figure has no '%s' timeline: a guard's %s stays at the hip" % [_figure, seq_name, w.id])
		return
	var layer: ActorAimPoseRef = _path_layer([[1.0, stops.back()[1], false]], "CARRY_RAISE_" + seq_name, null, ActorRaisePoseRef.new())
	if layer == null:
		return
	_aim = layer
	_build_recoil()
	_raise_s = (1.0 - seq.marker_weight("hip", 0.0)) * seq.raise_seconds()
	_lower_s = _raise_s
	_aim_family = w.held_as
	_aim_hip_w = 0.0   ## the hip is where the alert holds it already (`_use_aim_set` never runs for this one set)
	_aim_kind = _aim_key(own if own != "" else w.held_as, "standing")
	var aim_set: Dictionary = {"layer": _aim, "seq": null, "raise": _raise_s, "lower": _lower_s, "hip": 0.0, "morphs": {}, "family": w.held_as}
	_aim_sets[_aim_kind] = aim_set
	_aim_sets[_aim_key(w.held_as, "standing")] = aim_set   ## what `_set_key_for` asks for: never the Agent's draw out of a coat
	for draw: String in [w.held_as, own]:
		_aim_sets[_aim_key(draw, "crouch")] = {}   ## and none from the knee


## The node the gun in the hands is drawn under, null while there is none to fire: a guard's long gun is the carried one, any other the drawn one.
func _fire_holder() -> Node3D:
	if _disarmed:
		return null
	if _carry != null and not _carry_pistol:
		return _carry_gun if _carry.in_hand and _carry_gun.is_visible_in_tree() else null
	if _pistol == null or not _pistol.visible or not _pistol_holder.is_inside_tree():
		return null
	return _pistol_holder


## A grenade launcher held at its hip while its arc is aimed (`ActorPose.launch_elevation`, MV-6): the arms turn the barrel to the arc's launch
## angle once the draw has arrived; anything else (the draw, the holster, no arc) lets them back to the draw's own angle.
func _update_launch_pitch(state: Dictionary, drawn: bool) -> void:
	if _launch_pitch == null:
		return
	var want: float = float(state.get("launch", NAN))
	var on: bool = drawn and not is_nan(want) and _pistol != null and _aim_target > 0.0 and absf(_aim_t - _aim_target) < 1e-3
	_launch_pitch.aiming = on
	if on:
		_launch_pitch.elevation = want
		_launch_pitch.hand_bone = TripoFigureRef.find_bone(_skeleton, _pistol.bone_name)
		_launch_pitch.gun_in_hand = _pistol_holder.transform
		_launch_pitch.muzzle = _held_muzzle()
	_launch_pitch.active = _launch_pitch.busy()


## The aim set a weapon row is drawn with in a posture: its own timeline's when it names one and this figure has it, else its family's; from under the pack without the coat. A club kneeling
## keeps its own, which is empty: it is not drawn there.
func _set_key_for(w: WeaponDef, family: String, posture: String) -> String:
	var from: String = "" if _carry != null or bool(TripoFigureRef.DRESSES[_dress]["coat"]) else FROM_PACK
	if w != null and w.draw != "":
		var own: String = _aim_key(from + w.draw, posture)
		if not _aim_set(own).is_empty() or (posture == "crouch" and w.is_melee()):
			return own
	return _aim_key(from + family, posture)


## The aim set of a hold family in a posture (`FAMILY_DRAWS`): "pistol:standing", "shotgun:standing", ...
static func _aim_key(family: String, posture: String) -> String:
	return "%s:%s" % [family, posture]


## The posture an aim set is chosen for: the crouch has its own draws, every other posture the standing ones.
static func _posture_kind(state: Dictionary) -> String:
	return "crouch" if String(state["posture"]) == "crouch" else "standing"


## The aim set `key` (`_aim_key`), built the first time it is asked for, so a figure carries the draws of the weapons it has held and no others. {} when this
## figure has no such draw: no timeline for that posture, no file (a row with a timeline of its own is then drawn on its family's) or a missing pose.
func _aim_set(key: String) -> Dictionary:
	if _aim == null:
		return {}
	if not _aim_sets.has(key):
		_aim_sets[key] = _build_aim_set(key.get_slice(":", 0), key.get_slice(":", 1))
	return _aim_sets[key]


## A further draw's layer (the crouched pistol, the long guns' draw), right after the active one's, so the recoil still acts after all of them. `draw` is a
## hold family, or a weapon row's own timeline (`WeaponDef.draw`): a long gun, kneeling its `KneelDraw`; after FROM_PACK, that same draw from under the pack. A long draw also drives its own coat keys
## (`LongDrawFix_f<frame>`, each at its frame); the pistol's draws drive only `DrawFix` (`_coat_draw_shape`).
func _build_aim_set(draw: String, posture: String) -> Dictionary:
	var from: String = FROM_PACK if draw.begins_with(FROM_PACK) else ""
	draw = draw.trim_prefix(FROM_PACK)
	var family: String = draw if FAMILY_DRAWS.has(draw) else "shotgun"
	var seq_name: String = String((FAMILY_DRAWS[draw] as Dictionary).get(posture, "")) if FAMILY_DRAWS.has(draw) else draw
	var seq: AimSequenceRef = AimSequenceRef.shared(_figure, seq_name) if seq_name != "" else null
	if seq != null and from != "":
		seq = PackDrawRef.of(seq, _figure, seq_name, _skeleton, _lib)
	var path: String = from + seq_name
	if seq != null and posture == "crouch" and family != "pistol":
		seq = KneelDrawRef.of(seq, _figure, path, _skeleton, _lib)
		path += "/kneeling"
	var stops: Array = _stops_of(seq, seq_name) if seq != null else []
	var layer: ActorAimPoseRef = _path_layer(stops, path, _aim) if not stops.is_empty() else null
	if layer == null:
		return {}
	return {"layer": layer, "seq": seq, "raise": seq.raise_seconds(), "lower": seq.raise_seconds(), "hip": seq.marker_weight("hip", 1.0),
		"morphs": _coat_morphs_of(seq) if family != "pistol" and from == "" else {}, "family": family}


## The set `kind` becomes the active one (only with the gun away, `_aim_t` 0): its layer, timeline, paces, hip stop and coat keys, and the gun node
## follows its timeline's bone (a long gun rides the LEFT hand). The set it leaves gives its coat keys back.
func _use_aim_set(kind: String) -> void:
	_aim.weight = 0.0
	_aim.active = false
	_aim_at_rest = false
	for morph: String in _aim_morphs:
		_set_coat_shape(int(_aim_morphs[morph]), 0.0)
	var aim_set: Dictionary = _aim_sets[kind]
	_aim_kind = kind
	_aim_family = String(aim_set["family"])
	_aim = aim_set["layer"]
	_sequence = aim_set["seq"]
	_raise_s = float(aim_set["raise"])
	_lower_s = float(aim_set["lower"])
	_aim_hip_w = float(aim_set["hip"])
	_aim_morphs = aim_set["morphs"]
	if _pistol != null and _sequence != null:
		_ride_on(_sequence.gun_bone())


## The gun's node on the hand its timeline has it in.
func _ride_on(hand: String) -> void:
	_gun_hand = hand
	var bone: int = TripoFigureRef.find_bone(_skeleton, hand)
	if bone < 0:
		push_error("[ActorMesh3D] no bone '%s' for the %s draw: the gun stays on '%s'" % [hand, _aim_kind, _pistol.bone_name])
	elif _skeleton.get_bone_name(bone) != _pistol.bone_name:
		_pistol.bone_name = _skeleton.get_bone_name(bone)


## The throw's timeline as a path layer and the grenade in its hand. No timeline or a missing pose: said once, the agent throws standing still as before.
func _build_throw_layer() -> void:
	var seq: AimSequenceRef = AimSequenceRef.shared(_figure, AimSequenceRef.THROW_OVERHAND)
	var stops: Array = _stops_of(seq, AimSequenceRef.THROW_OVERHAND) if seq != null else []
	_throw = _path_layer(stops, AimSequenceRef.THROW_OVERHAND) if not stops.is_empty() else null
	if _throw == null:
		return
	_throw_seq = seq
	_throw_sets = {"standing": [_throw, seq]}
	var hand: int = TripoFigureRef.find_bone(_skeleton, seq.gun_bone())
	var model: String = TripoFigureRef.prop_model(seq.prop)
	var scene := load(model) as PackedScene
	if hand < 0 or scene == null:
		push_error("[ActorMesh3D] no bone '%s' or no model for '%s' (%s): the agent throws empty-handed" % [seq.gun_bone(), seq.prop, model])
	else:
		var attach := BoneAttachment3D.new()
		attach.name = "GrenadeHand"
		attach.bone_name = _skeleton.get_bone_name(hand)
		_skeleton.add_child(attach)
		var holder := Node3D.new()
		attach.add_child(holder)
		holder.add_child(scene.instantiate() as Node3D)
		_apply_board_light(attach)
		attach.visible = false
		_throw_grenade = attach
		_throw_grenade_holder = holder
		_throw_grenade_scale = TripoFigureRef.held_prop_scale(seq.prop)
	_throw_morphs = _coat_morphs_of(seq)


## The throw `key` (`_throw_key`), made the first time it is asked for: his standing one or the one from the knee, after the pistol's draw in the dress he wears, and with the weapon he aims
## in his other hand (`GrenadeDraw`). [its layer, its timeline]; [] when this figure has none (said).
func _throw_set(key: String) -> Array:
	if _throw_sets.has(key):
		return _throw_sets[key]
	_throw_sets[key] = []
	var part: PackedStringArray = key.split("|")
	var own: AimSequenceRef = (_throw_sets["standing"] as Array)[1]
	if part[0] == "crouch":
		own = KneelDrawRef.throw_of(own, _figure, AimSequenceRef.THROW_OVERHAND, _skeleton, _lib, part[3] != "") if _lib.has_animation(CROUCH_CLIP) else null
	elif key.ends_with(THROW_LOW):
		own = BowlThrowRef.bowl_of(own, _figure, AimSequenceRef.THROW_OVERHAND, _skeleton, _lib)
	var draw: Dictionary = _aim_set(_aim_key(part[1] + "pistol", part[0]))
	if own == null or draw.is_empty():
		return []
	var held: Dictionary = {}
	if part[2] != "":
		var stops: Array = _stops_of(_sequence, _aim_kind).filter(func(stop: Array) -> bool: return is_equal_approx(float(stop[0]), _aim_target))
		if stops.is_empty():
			return []
		var there: Dictionary = _sequence.at(_aim_target)
		var pose: Animation = stops[0][1]
		if _cover_throws:   ## at a cover it waits by his face: it leaves from there and comes back there
			pose = _pose_at_cover(pose)
		held = {"pose": pose, "bone": there["bone"], "gun": there["gun"], "pistol": _aim_family == "pistol", "waits": _cover_throws}
	var whole: AimSequenceRef = GrenadeDrawRef.made(own, draw["seq"], held, _skeleton, _lib)
	var layer: ActorAimPoseRef = _path_layer(_stops_of(whole, key), "%s|%s" % [AimSequenceRef.THROW_OVERHAND, key], (_throw_sets["standing"] as Array)[0]) if whole != null else null
	if layer != null:
		_throw_sets[key] = [layer, whole]
	return _throw_sets[key]


## What he is on his knee at a cover with the weapon he aims in `aimed`, as a pose the throw's path can start from and end in.
func _pose_at_cover(aimed: Animation) -> Animation:
	var live: Dictionary = {}
	for bone in range(_skeleton.get_bone_count()):
		live[bone] = _skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()
	live.merge(_cover.idle, true)
	live.merge(TripoPoseKitRef.bone_rotations(_skeleton, aimed, 0.0), true)
	var drawn: float = _cover.drawn
	var armed: float = _cover.armed
	_cover.drawn = 1.0
	_cover.armed = 1.0
	var body: Dictionary = _cover.on_the_knee(_skeleton, live)
	_cover.drawn = drawn
	_cover.armed = armed
	return KneelDrawRef._written(_skeleton, body["rots"], _skeleton.get_bone_rest(TripoPoseKitRef.find_bone(_skeleton, "Hips")).origin + (body["at"] as Vector3))


const THROW_LOW := "|low"


## The throw he is asked for, standing one that goes low with THROW_LOW after it: "<posture>|<FROM_PACK or nothing>|<the weapon's aim he keeps, or nothing>|<"cover", kneeling behind one; and with a weapon there, which end of it he waits by, and how high a low one is, which he waits lower or higher for>".
func _throw_key(state: Dictionary) -> String:
	return "%s|%s|%s|%s%s" % [_posture_kind(state), "" if bool(TripoFigureRef.DRESSES[_dress]["coat"]) else FROM_PACK, "%s@%.3f" % [_aim_kind, _aim_target] if _keeps_weapon() else "",
		("cover%d@%.2f" % [int(_cover.to["end"]), _cover.top if int(_cover.to["end"]) == 0 else 0.0] if _cover_throws and _keeps_weapon() else "cover") if _source.throws_from_cover and _posture_kind(state) == "crouch" else "",
		THROW_LOW if bool(state["throw_low"]) and _posture_kind(state) == "standing" else ""]


## Where along the timeline in use he waits with the grenade ready: the arm raised, or down beside him for a low one.
func _throw_ready_w() -> float:
	return _throw_seq.marker_weight("low", _throw_seq.marker_weight("cocked", 0.32))


## How long the release is to last for a low throw to go at its timeline's pace; `usual` for any other.
func throw_release_seconds(usual: float) -> float:
	if _throw_seq == null or not _throw_seq.markers.has("low"):
		return usual
	return float(_throw_seq.markers["release"] - _throw_seq.markers["low"]) / _throw_seq.fps / ActorPose.THROW_RELEASE_FRACTION


## The throw `kind` in the place of the one in use, at the same frame of it.
func _use_throw(kind: String) -> void:
	var frame: float = _throw_w * float(_throw_seq.last - _throw_seq.first)
	_throw.weight = 0.0
	_throw.active = false
	_throw_kind = kind
	_throw = _throw_sets[kind][0]
	_throw_seq = _throw_sets[kind][1]
	_throw_w = frame / float(_throw_seq.last - _throw_seq.first)


## A weapon he has out stays out while he throws, in his other hand (Director, 2026-12-26): a gun, not a club nor a launcher, whose own grenades these are not. Whoever wants it away first
## says so (`AgentShotController.put_away`).
func _keeps_weapon() -> bool:
	if _source == null or not _asked_to_draw() or _sequence == null:
		return false
	var row: WeaponDef = _row_asked()
	return row != null and not row.is_melee() and not row.is_launcher()


## That weapon is where he aims it, so the throw may begin.
func _weapon_up() -> bool:
	return _aim_target > 0.0 and absf(_aim_t - _aim_target) <= 1e-4 and _low_t <= 0.0


## The throw this frame: where along the timeline the body is (`_throw_w`), from the pose's throw and our own pace (see `THROW_TURN_RAD_S`'s note).
func _update_throw(state: Dictionary) -> void:
	if _throw == null:
		return
	var dt: float = get_process_delta_time() if String(state["turn_clip"]) == "" else 0.0   ## his arms wait for a turn on the spot
	var kind: String = _throw_kind
	var keeps: bool = _keeps_weapon()
	if String(state["throw"]) != "" and (not keeps or _weapon_up() or _throw_w > 0.0):
		kind = _throw_key(state)
	if _throw_w > 0.0 and _cover_throws and state["cover"] == Vector2i.ZERO:
		kind = ""   ## what he aims at now is not over this cover: the arm down, and he gets up for it
	if kind != "" and kind != _throw_kind and _throw_w <= 0.0 and not _throw_set(kind).is_empty():
		_use_throw(kind)
	var over_or_low: bool = kind != _throw_kind and kind.trim_suffix(THROW_LOW) == _throw_kind.trim_suffix(THROW_LOW)   ## the two are one as far as the arm raised
	if over_or_low and _throw_w <= _throw_seq.marker_weight("cocked", 0.32) + 1e-4 and not _throw_set(kind).is_empty():
		_use_throw(kind)
		over_or_low = false
	var pace: float = _throw_seq.fps / float(_throw_seq.last - _throw_seq.first)   ## timeline weight per second
	var ready_w: float = _throw_ready_w()
	var released: float = _throw_seq.marker_weight("release", 0.56)
	var seq: String = String(state["throw"])
	if seq == ActorPose.THROW_RAISE:
		_throw_phase = "cancel" if bool(state["throw_reversed"]) else "raise"
	elif seq == ActorPose.THROW_RELEASE:
		if _throw_phase != "recover":
			_throw_phase = "release"
	elif _throw_phase == "release":
		_throw_phase = "recover"
	elif _throw_phase != "recover":
		_throw_phase = "cancel" if _throw_w > 0.0 else ""
	match "cancel" if _throw_phase == "raise" and kind != _throw_kind and not over_or_low else _throw_phase:   ## another posture asked for with the arm up: down first, as a gun goes away first
		"raise":
			if (_weapon_up() if keeps else _aim_t <= 0.0) and (not _cover_live or _cover_throws or bool(state["cover_throw"])) and (_crouch_t < 0.0 if _posture_kind(state) == "standing" else _crouch_t >= float(_crouch["len"])):   ## the weapon is away first, or up, and he is down on his knee, or up
				_throw_w = move_toward(_throw_w, _throw_seq.marker_weight("cocked", 0.32) if over_or_low else ready_w, pace * dt)
		"cancel":
			_throw_w = move_toward(_throw_w, 0.0, pace * dt)
			if _throw_w <= 0.0:
				_throw_phase = ""
		"release":
			var u: float = clampf(float(state["throw_u"]) / ActorPose.THROW_RELEASE_FRACTION, 0.0, 1.0)
			_throw_w = maxf(_throw_w, lerpf(ready_w, released, u))
			if u >= 1.0:
				_throw_phase = "recover"
		"recover":
			_throw_w = move_toward(_throw_w, 1.0, pace * dt)
			if _throw_w >= 1.0:
				_throw_w = 0.0
				_throw_phase = ""
	_throw.weight = _throw_w
	_throw.active = _throw_w > 0.0
	if _throw_w <= 0.0 and _throw_at_rest:
		return
	_throw_at_rest = _throw_w <= 0.0
	## the grenade and the coat keys at the BODY's eased path weight, in step with the arms (MOVEMENT 2026-11-26, the gun's phase: the
	## linear weight the layer is handed put the grenade up to a frame ahead of the hand or behind it)
	var here: Dictionary = _throw_seq.at(_throw.eased_weight(_throw_w)) if _throw_w > 0.0 else {}
	if _throw_grenade != null:
		_throw_grenade.visible = _throw_w > 0.0 and bool(here["visible"])
		if _throw_w > 0.0:
			var xf: Transform3D = here["gun"] as Transform3D
			if _throw_grenade_scale > 0.0:   ## the row's one size (hand = flight = floor), not the timeline's per-figure scale
				xf.basis = xf.basis.orthonormalized().scaled(Vector3.ONE * _throw_grenade_scale)
			_throw_grenade_holder.transform = xf
		if _throw_grenade.visible and _throw_grenade_holder.is_inside_tree():
			_throw_last_hand = _throw_grenade_holder.global_position
	var weapon: Dictionary = here.get("weapon", {})
	if not weapon.is_empty() and _pistol != null:
		if _gun_hand != String(weapon["bone"]):
			_ride_on(weapon["bone"])
		_pistol.visible = true
		_pistol_holder.transform = weapon["gun"]
	if _coat_draw_shape >= 0 and here.has("coat") and (_aim_t <= 0.0 or not weapon.is_empty()):
		_set_coat_shape(_coat_draw_shape, float(here["coat"]) if _throw_w > 0.0 else 0.0)
	for key: String in _throw_morphs:
		if (_throw_w <= 0.0 or _throw_kind.begins_with("crouch")) and _coat_keys.has(key):
			continue   ## outside the throw, and all along on the knee, a shared key (IdleFix) is `_update_run_coat`'s
		_set_coat_shape(int(_throw_morphs[key]), float((here.get("morphs", {}) as Dictionary).get(key, 0.0)))


## Where the thrown grenade leaves: the last place it was in the hand (global), INF when this figure has thrown nothing yet with a timeline.
func throw_release_global() -> Vector3:
	return _throw_last_hand


## Whether the body is in the throw (raised, holding, releasing or coming back): the turn to the aim holds through it.
func _throwing() -> bool:
	return _throw_w > 0.0 or _throw_phase != ""


## The pistol in the hand: its placement comes from the poses (`props` meta: the Director's, set in Blender, or the default), one per stop, blended between the stops
## like the arms are. Missing model or bone: said loudly, the agent aims empty-handed.
func _build_pistol(stops: Array) -> void:
	_pistol_stops.clear()
	for stop: Array in stops:
		if bool(stop[2]):                   ## a passing stop carries no placement: the gun blends between the resting ones
			continue
		var props: Dictionary = (stop[1] as Animation).get_meta("props", {})
		_pistol_stops.append([float(stop[0]), props["pistol"] if props.has("pistol") else TripoFigureRef.prop_default("pistol")])
	var bone_name: String = _sequence.gun_bone() if _sequence != null else String((_pistol_stops[_pistol_stops.size() - 1][1] as Dictionary)["bone"])
	var hand: int = TripoFigureRef.find_bone(_skeleton, bone_name)
	var model_path: String = TripoFigureRef.prop_model("pistol")
	var scene := load(model_path) as PackedScene if model_path != "" else null
	if hand < 0 or scene == null:
		push_error("[ActorMesh3D] no bone '%s' or no pistol model (%s): the agent aims empty-handed" % [bone_name, model_path])
		_pistol_stops.clear()
		return
	var attach := BoneAttachment3D.new()
	attach.name = "PistolHand"
	attach.bone_name = _skeleton.get_bone_name(hand)
	_skeleton.add_child(attach)
	var holder := Node3D.new()   ## its transform is the pose's placement of the model's scene root
	attach.add_child(holder)
	attach.visible = false
	_pistol = attach
	_pistol_holder = holder
	_hold_model("pistol")


## MOVEMENT §11.6 step 2 — the model of the weapon row `id` in the hand, held like the family's reference: the timeline places the
## reference, the model sits in the reference's frame by its row's `held_rel_for(figure)`. Said loudly and left as it was when the row or its
## model is missing.
func _hold_model(id: String) -> void:
	if _pistol_holder == null or id == _held_id:
		return
	var w: WeaponDef = WeaponRegistry.shared().get_weapon(id)
	var scene := load(w.model_path) as PackedScene if w != null and w.model_path != "" else null
	if scene == null:
		push_error("[ActorMesh3D] weapon '%s' has no row or no model: the hand keeps '%s'" % [id, _held_id])
		_held_id = id   ## once, not every frame
		return
	for child in _pistol_holder.get_children():
		child.queue_free()
	_attach_node = null
	_attach_id = ""
	_attach_def = null
	var model := scene.instantiate() as Node3D
	## its own timeline places the model itself; the family's places the reference, so the row's grip on it (`held_like`)
	var own: bool = w.draw != "" and _set_key_for(w, w.held_as, "standing").trim_prefix(FROM_PACK) == _aim_key(w.draw, "standing")
	var rel: Transform3D = Transform3D.IDENTITY if own else w.held_rel_for(_figure)
	model.transform = rel
	_split_fx_pieces(model, w)   ## before the light: the split keeps the source materials the light converts
	_pistol_holder.add_child(model)
	_apply_board_light(model)
	_held_id = id
	_held_def = w
	_held_rel = rel


## The row's moving pieces split off the model it just loaded (`ShotProjectiles3D.split_part`); a named piece the model lacks is said once.
func _split_fx_pieces(model: Node3D, w: WeaponDef) -> void:
	_fx_part = null
	_fx_string = null
	_fx_spin = null
	_fx_spent = false
	_hook_handle = {}
	_fx_part = ShotProjectilesRef.split_part(model, w.fx_part)
	_fx_string = ShotProjectilesRef.split_part(model, w.fx_string) as MeshInstance3D
	_fx_spin = ShotProjectilesRef.split_part(model, w.fx_spin)
	for pair in [[w.fx_part, _fx_part], [w.fx_string, _fx_string], [w.fx_spin, _fx_spin]]:
		if String(pair[0]) != "" and pair[1] == null:
			push_error("[ActorMesh3D] weapon '%s' names the piece '%s' (fx) and its model has none: it does not move" % [w.id, pair[0]])
	if _fx_string != null:
		_fx_string_drawn = _fx_string.mesh
		_fx_string_fired = ShotProjectilesRef.fired_string_mesh(_fx_string)
	if _fx_spin != null and _fx_spin is MeshInstance3D:
		## The drum turns about the axis its box is longest or shortest along, the one unlike the other two (its round section is the pair).
		var box: AABB = (_fx_spin as MeshInstance3D).mesh.get_aabb()
		var e: Vector3 = box.size
		var odd: int = 0
		var best: float = -1.0
		for k in range(3):
			var others: Array = [e[(k + 1) % 3], e[(k + 2) % 3]]
			var diff: float = absf(e[k] - (float(others[0]) + float(others[1])) * 0.5)
			if diff > best:
				best = diff
				odd = k
		_fx_spin_axis = Vector3.ZERO
		_fx_spin_axis[odd] = 1.0
		_fx_spin_centre = box.get_center()
		_fx_spin_base = _fx_spin.transform


## A shot's own body leaves the gun (`WeaponDef.fx_projectile`): dart, probes, hook or flare, thrown at `to` (board-local; `normal`, `host`:
## the struck face and voxel, Vector3i.MAX none) by the board's `ShotProjectiles3D`. False when nothing could fly (no gun drawn, a tracer row).
func fire_projectile(to: Vector3, normal: Vector3, host: Vector3i) -> bool:
	if _held_def == null or _pistol == null or not _pistol.visible:
		return false
	var g: Vector3 = muzzle_global()
	if g == Vector3.INF:
		return false
	var from: Vector3 = _board.to_local(g)
	var upm: float = (_board.global_basis.inverse() * _pistol_holder.global_basis).x.length()
	var shots := ShotProjectilesRef.of(_board)
	var muzzle_now := func() -> Vector3:
		var m: Vector3 = muzzle_global()
		return Vector3.INF if m == Vector3.INF else _board.to_local(m)
	if _fx_spent:   ## fired again before it was put away: it reloads at once
		_fx_reload()
	var ok: bool = false
	match _held_def.fx_projectile:
		"dart":
			ok = shots.launch_dart(_held_def, _fx_part, from, to, normal, host)
		"hook":
			if not _hook_handle.is_empty() and not bool(_hook_handle.get("done", true)):
				return false   ## the hook is still out
			_hook_handle = shots.launch_hook(_held_def, _fx_part, from, to, muzzle_now, upm)
			ok = not _hook_handle.is_empty()
		"probes":
			ok = shots.launch_probes(_held_def, from, to, normal, host, muzzle_now, upm)
		"flare":
			ok = shots.launch_flare(_held_def, from, to, upm)
	if ok:
		_fx_spent = true
		if _fx_part != null:
			_fx_part.visible = false
		if _fx_string != null and _fx_string_fired != null:
			_fx_string.mesh = _fx_string_fired
	return ok


## The gun loaded again: the piece back on it, the string drawn, the drum at rest.
func _fx_reload() -> void:
	_fx_spent = false
	if _fx_part != null:
		_fx_part.visible = true
	if _fx_string != null and _fx_string_drawn != null:
		_fx_string.mesh = _fx_string_drawn
	if _fx_spin != null:
		_fx_spin.transform = _fx_spin_base


## Each frame: a gun put away comes back loaded; a hook wound back is on the gun again; the drum turns while its line winds.
func _update_fx(dt: float) -> void:
	if _pistol == null:
		return
	if not _hook_handle.is_empty():
		if bool(_hook_handle.get("winding", false)) and _fx_spin != null:
			var turn := Transform3D(Basis(_fx_spin_axis, -TAU * drum_turns_per_s * dt), Vector3.ZERO)
			var about := Transform3D(Basis.IDENTITY, _fx_spin_centre) * turn * Transform3D(Basis.IDENTITY, -_fx_spin_centre)
			_fx_spin.transform = _fx_spin.transform * about
		if bool(_hook_handle.get("done", false)):
			_hook_handle = {}
			_fx_reload()
	if _fx_spent and (not _pistol.visible or _low_t >= 1.0) and _hook_handle.is_empty():   ## and one he carries on with
		_fx_reload()


## The attachment `id` on the held weapon's muzzle ("" takes it off): its model in the holder, placed on that weapon's own muzzle.
func _hold_attachment(id: String) -> void:
	if _pistol_holder == null or _held_def == null or id == _attach_id:
		return
	if _attach_node != null:
		_attach_node.queue_free()
		_attach_node = null
	_attach_id = id
	_attach_def = null
	if id == "":
		return
	var a: AttachmentDef = AttachmentRegistry.shared().get_attachment(id)
	var scene := load(a.model_path) as PackedScene if a != null and a.model_path != "" else null
	if scene == null or _held_def.muzzle == Vector3.INF:
		push_error("[ActorMesh3D] attachment '%s' has no row, no model, or '%s' has no muzzle: none mounted" % [id, _held_id])
		return
	var rel: Transform3D = _held_rel
	_attach_node = scene.instantiate() as Node3D
	_attach_node.transform = rel * a.mount_in(_held_def, rel.basis.get_scale().x)
	_pistol_holder.add_child(_attach_node)
	_apply_board_light(_attach_node)   ## only the new model: a second pass over a lit one reads its ShaderMaterial as "no colour" (white)
	_attach_def = a


## Where the held model's round leaves, in the holder's frame: the row's muzzle carried by the model's own place there (`_held_rel`: its grip on
## the reference, or identity on a timeline of its own). INF when the row has no measured muzzle. (2026-12-01: it always took the grip on the
## reference, so a row drawn on its own timeline with a `held_like` flashed and fired from a point well off its barrel.)
func _held_muzzle() -> Vector3:
	if _held_def == null or _held_def.muzzle == Vector3.INF:
		return Vector3.INF
	if _attach_node != null and _attach_def != null and _attach_def.muzzle != Vector3.INF:
		return _attach_node.transform * _attach_def.muzzle   ## the round leaves the attachment's end
	return _held_rel * _held_def.muzzle


## The pistol's placement at `weight` of the aim path: the stops' placements blended with the same easing the arms use (`ActorAimPose3D`): position and scale lerped,
## rotation slerped; before the first stop it is the first one.
func _pistol_placement(weight: float) -> Transform3D:
	var k: int = 0
	while k < _pistol_stops.size() - 1 and weight > float(_pistol_stops[k][0]):
		k += 1
	var to: Dictionary = _pistol_stops[k][1]
	var from: Dictionary = to if k == 0 else _pistol_stops[k - 1][1]
	var from_w: float = 0.0 if k == 0 else float(_pistol_stops[k - 1][0])
	var t: float = smoothstep(0.0, 1.0, clampf((weight - from_w) / (float(_pistol_stops[k][0]) - from_w), 0.0, 1.0)) if k > 0 else 1.0
	var q: Quaternion = (from["quat"] as Quaternion).slerp(to["quat"] as Quaternion, t)
	var s: float = lerpf(float(from["scale"]), float(to["scale"]), t)
	return Transform3D(Basis(q).scaled(Vector3.ONE * s), (from["pos"] as Vector3).lerp(to["pos"] as Vector3, t))


## The aim layer's weight this frame: toward the stance's stop while the held weapon is aimed and the figure stands (or kneels, fully down), toward 0
## otherwise (the raise and the lowering are the same travel read both ways), eased; the gun is drawn only once the hand is at it. The stance's stop is
## the end of the timeline, or the long gun's `hip` marker for the hip shot.
func _update_aim(state: Dictionary) -> void:
	if _aim == null:
		return
	## Standing still only: the aim is a whole-body stance (the idle sways and must not show through), so a walking figure keeps its legs and lowers the gun.
	var dt: float = get_process_delta_time()
	_update_fx(dt)
	_shot_hold = maxf(0.0, _shot_hold - dt)
	if _shot_t != INF:
		_shot_t += dt
	var posture_kind: String = _posture_kind(state)
	var weapon_id: String = String(state.get("weapon_id", ""))
	if weapon_id == "":
		weapon_id = String(state["weapon"])   ## "" = the grip's default weapon (`ActorPose.weapon_id`): the family's reference row, `pistol` / `shotgun`
	var wdef: WeaponDef = WeaponRegistry.shared().get_weapon(weapon_id) if weapon_id != "" else null
	var kind: String = _set_key_for(wdef, String(state["weapon"]), posture_kind)
	if _aim_t <= 0.0 and kind != _aim_kind and not _aim_set(kind).is_empty():   ## the gun is away: the family's and the posture's own layer takes over
		_use_aim_set(kind)
	var turning: bool = String(state["turn_clip"]) != ""   ## his arms wait for a turn on the spot, and hold meanwhile what they hold
	var in_hand: bool = (bool(state.get("grip_moves", false)) or (turning and wdef != null and wdef.is_melee())) and _aim_t >= 1.0   ## he moves with the club at its grip: the path stays at its end, the legs the clip's
	var stands_ready: bool = kind == _aim_kind and (not _throwing() or _keeps_weapon()) and (float(state["walk"]) < 0.0 or in_hand) and (String(state["posture"]) == "standing" \
		or (posture_kind == "crouch" and not _crouch.is_empty() and _crouch_t >= float(_crouch["len"]))) \
		and not _disarmed and (_carry == null or (_carry.holding() and _source.one_shot == "" and (_carry_pistol or _carry.hold == _carry_alert)))   ## crouched: once fully down; a guard's pistol: once out of its place; his long gun: from the hip
	if weapon_id != _armed_id:
		_armed_id = weapon_id
		_armed = wdef != null and wdef.model_path != ""
	if kind == _aim_kind and _armed and _pistol != null and not _pistol.visible:
		_hold_model(weapon_id)   ## swapped only while the gun is out of sight (in the coat)
		_hold_attachment(String(state.get("attachment", "")))
	var stow: bool = bool(state.get("stow", false))   ## the actor is about to do something else: the gun goes away now (`ActorPose.stow_weapon`)
	if stow or bool(state["weapon_low"]):
		_shot_hold = 0.0
	var want: bool = not stow and stands_ready and _armed and (String(state["grip"]) == "_aimed" or _shot_hold > 0.0)
	var low: bool = bool(state["weapon_low"]) and not want and not stow and _armed and not _throwing() and kind == _aim_kind and not _low_of(kind).is_empty()
	_stance = String(state.get("stance", "aimed"))
	_wanted = want
	_aim_target = 0.0
	if want:
		_aim_target = _aim_hip_w if _stance == "hip" else 1.0
	elif low:
		_aim_target = _aim_t if _low_t > 0.0 else _low_stop(_low_of(kind)["ways"], _aim_t)
	if _aim.released and _aim_target < 1.0:
		_aim.take_last_from(_skeleton)   ## the way back starts from where the idle loop left the body
		_aim.released = false
	elif not _aim.released and _aim_t <= 0.0:
		_aim.restore_last()
	_hold_clip = ""
	if wdef != null and wdef.idle != "" and _player != null and _player.has_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, wdef.idle]):
		_hold_clip = wdef.idle
	if not turning and not (_throw_w > 0.0 and _throw_kind.get_slice("|", 2) != "") and not _update_low(low, state, dt):   ## in his other hand it waits for the arm to be back
		_aim_t = move_toward(_aim_t, _aim_target, dt / (_raise_s if _aim_target > _aim_t else _lower_s))
	_aim.weight = _aim_t
	_aim.active = _aim_t > 0.0 and _low_t <= 0.0
	_update_grip_arms(in_hand and (float(state["walk"]) >= 0.0 or turning), dt)
	if _recoil != null:
		_recoil.active = _recoil.busy()
	if _aim_t <= 0.0 and _aim_at_rest:
		_update_launch_pitch(state, false)
		return
	_aim_at_rest = _aim_t <= 0.0
	if _sequence != null:   ## his timeline: the coat, the gun's visibility and placement are what he keyed
		## read at the BODY's eased path weight (`ActorAimPose3D.eased_weight`), in step with the arms (MOVEMENT 2026-11-26, the gun's phase:
		## at the linear weight the gun showed out of the coat before the hand reached it and hung under the hands after they had closed)
		var here: Dictionary = _sequence.at(_aim.eased_weight(_aim_t))
		if _coat_draw_shape >= 0:
			_set_coat_shape(_coat_draw_shape, float(here["coat"]) * (1.0 - _lowered()))
		var morphs: Dictionary = here["morphs"]
		for morph: String in _aim_morphs:
			_set_coat_shape(int(_aim_morphs[morph]), float(morphs.get(morph, 0.0)))
		if _pistol != null and not (_throw_w > 0.0 and _throw_kind.get_slice("|", 2) != ""):   ## in his other hand it is where the throw has it
			if _gun_hand != String(here["bone"]):
				_ride_on(here["bone"])
			var placed: Transform3D = here["gun"]
			if _low_t > 0.0:
				placed = placed.interpolate_with(_lows[_aim_kind]["gun"], _lowered())
			_pistol.visible = bool(here["visible"]) or _low_t > 0.0
			_pistol_holder.transform = placed * _gun_kick(placed.basis.get_scale().x)
		_update_launch_pitch(state, want)
		return
	_update_launch_pitch(state, false)
	if _coat_draw_shape >= 0:
		var opened: float = smoothstep(0.0, PISTOL_SHOWN_FROM, _aim_t) if _aim_t <= PISTOL_SHOWN_FROM else 1.0 - smoothstep(PISTOL_SHOWN_FROM, DRAW_COAT_CLOSED_AT, _aim_t)
		_set_coat_shape(_coat_draw_shape, opened)
	if _pistol != null:
		_pistol.visible = not _disarmed and _aim_t > (PISTOL_SHOWN_FROM if _carry == null else 0.0)
		_pistol_holder.transform = _pistol_placement(_aim_t) * _gun_kick()


## The arms on the club while the legs walk or run: over the clip in `GRIP_ARMS_S`, and off it once the standing grip has taken over from the move.
func _update_grip_arms(moving: bool, dt: float) -> void:
	if moving and _grip_kind != _aim_kind and _sequence != null:
		_grip_kind = _aim_kind
		if _grip_arms != null:
			_grip_arms.queue_free()
			_grip_arms = null
			_grip_trunk.queue_free()
		var stops: Array = _stops_of(_sequence, _aim_kind)
		if not stops.is_empty():
			_grip_arms = _path_layer([[1.0, _arms_of(stops.back()[1]), false]], "GRIP_ARMS_" + _aim_kind, _aim)
			_grip_trunk = HeadTurnRef.new()
			for bone: String in TRUNK_BONES:
				_grip_trunk.bones.append(TripoFigureRef.find_bone(_skeleton, bone))
			_add_arm_layer(_grip_trunk, _aim)
	if _grip_arms == null:
		return
	if moving:
		_aim.released = true   ## the clip has the body: the whole-body path stands aside
	_grip_arms.weight = 1.0 if moving else move_toward(_grip_arms.weight, 0.0, dt / GRIP_ARMS_S)   ## at once: they are there already, and the club must not leave them
	_grip_turn = move_toward(_grip_turn, 1.0 if moving else 0.0, dt / TAKEN_BLEND_S)
	_grip_arms.active = _grip_arms.weight > 0.0
	_grip_yaw = deg_to_rad(GRIP_TRUNK_DEG) * smoothstep(0.0, 1.0, _grip_turn)
	_grip_trunk.set("yaw", _grip_yaw)
	_grip_trunk.active = _grip_turn > 0.0


## `pose` with the arms' tracks alone (shoulders to fingertips).
static func _arms_of(pose: Animation) -> Animation:
	var arms := pose.duplicate() as Animation
	for t in range(arms.get_track_count() - 1, -1, -1):
		var bone: String = String(arms.track_get_path(t)).get_slice(":", 1)
		if arms.track_get_type(t) != Animation.TYPE_ROTATION_3D or not ["Shoulder", "Arm", "ForeArm", "Hand"].any(func(part: String) -> bool: return bone.contains(part)):
			arms.remove_track(t)
	return arms


## A special blow's streak: along the club's head while it comes round to the man and just past him.
func _update_trail() -> void:
	var on: bool = _source.one_shot != "" and _source.one_shot_special and _source.one_shot_t >= TRAIL_FROM_S and _source.one_shot_t <= TRAIL_TO_S \
		and _pistol != null and _pistol.visible
	if on and _trail == null:
		_trail = SwingTrail3DRef.new()
		add_child(_trail)
		_skeleton.skeleton_updated.connect(_draw_trail)
	if _trail == null:
		return
	_trail_on = on
	if on and _club_ends.is_empty():
		var box: AABB = DroppedWeaponsRef.box_of(_pistol_holder)
		var along: int = box.size.max_axis_index()
		var head: Vector3 = box.get_center()
		var ends: Vector2 = Vector2(box.position[along], box.end[along])
		head[along] = ends.x if absf(ends.x) > absf(ends.y) else ends.y   ## the hands are on the other end
		_club_ends = [head, head * 0.45]
	if not on:
		_club_ends = []


## Once the skeleton is posed, the club with it: read in `_process` it is a frame behind, and the club goes a long way in one.
func _draw_trail() -> void:
	var on: bool = _trail_on and not _club_ends.is_empty()
	_trail.follow(_pistol_holder.global_transform * _club_ends[0] if on else Vector3.ZERO, _pistol_holder.global_transform * _club_ends[1] if on else Vector3.ZERO,
		on, get_process_delta_time())


## Which figure this is, "male" or "female".
func figure_name() -> String:
	return _figure


## How much taller than his figure he stands (`TRIPO_BY_FAMILY`'s `scale`).
func family_scale() -> float:
	return _family_scale


## MOVEMENT 2026-11-17 (Director: *"o agente saca, atira e guarda automaticamente antes de andar/correr/fazer outra coisa"*): whether the
## held weapon is still out: raised, held after a shot, or on its way back into the coat. What does not go with him waits for false (`may_set_off`).
func weapon_out() -> bool:
	return _aim != null and (_aim_t > 0.0 or _shot_hold > 0.0)


## What he has out, or is bringing out, can go with him: standing, a short weapon low in both hands, and when he is `fighting` a long gun at his hip. A club has a hold of its own
## (`ActorPose.grip_moves`).
func goes_low(fighting: bool) -> bool:
	if _aim == null or not _source.is_standing() or not (_source.weapon_low or _asked_to_draw()):
		return false
	var w: WeaponDef = _row_asked()
	if w == null or w.is_melee() or not (fighting or w.held_as == "pistol"):
		return false
	return not _low_of(_set_key_for(w, _source.weapon, "standing")).is_empty()


## He may set off: what he had out is back in the coat, or in the hold it goes with him in (`ActorPose.weapon_low`).
func may_set_off() -> bool:
	return _low_t >= 1.0 if _source.weapon_low else not weapon_out()


## The weapon is out, at the end of its draw.
func weapon_drawn() -> bool:
	return _aim != null and _aim_target >= 1.0 and _aim_t >= 1.0 and _low_t <= 0.0


## MOVEMENT §11.6 step 3: whether the held weapon is at the stance its shot is fired from (the long gun's hip, or the end of its draw), so the shot
## waits for it (`AgentShotController`). True when the figure is not drawing anything (no aim layer, a row with no model, a posture with no draw):
## there is nothing to wait for.
func weapon_at_stance() -> bool:
	return _aim == null or (absf(_aim_t - _aim_target) <= 1e-4 and _low_t <= 0.0 if _aim_target > 0.0 else not _asked_to_draw())


## A weapon he has a draw for has been asked of him: it is out, on its way, or has yet to begin (a turn on the spot or a throw's arm is over first).
func _asked_to_draw() -> bool:
	return _armed and _source.grip == "_aimed" and not _source.stow_weapon and (_source.is_standing() or _source.is_crouched()) \
		and not _aim_set(_set_key_for(_row_asked(), _source.weapon, "crouch" if _source.is_crouched() and _source.cover_step == Vector2i.ZERO and not _cover_live else "standing")).is_empty()


## The row of the weapon he is asked to hold; with none named (`ActorPose.weapon_id`), the grip's default: its family's reference row, `pistol` / `shotgun`.
func _row_asked() -> WeaponDef:
	return WeaponRegistry.shared().get_weapon(_source.weapon_id if _source.weapon_id != "" else _source.weapon)


## His arms are on their way somewhere: a draw, a raise, a throw's end, a weapon going back. A turn on the spot waits for them (`Agent.turn_to`).
func arms_busy() -> bool:
	if _throw != null and (_throwing() or _source.is_throwing()):
		return _throw_phase != "raise" or _throw_w < _throw_ready_w() - 1e-4 or bool(_source.throws_low) != _throw_kind.ends_with(THROW_LOW) and _source.is_standing()
	return _aim != null and (absf(_aim_t - _aim_target) > 1e-4 or (_aim_target <= 0.0 and _asked_to_draw()) or _low_t != (1.0 if _source.weapon_low else 0.0))


## The clip that takes him `quarters` round on his feet (`ActorPose.quarters_to`), "" when this figure has none. With a grenade ready he goes half way round
## to his LEFT: he stands wide, and the other way his hips would have to come down for his feet to reach.
func turn_clip_for(quarters: int) -> String:
	var clip: String = "half_turn_left" if quarters == -2 and _throw_w > 0.0 else String(WallVisitRef.TURN_CLIPS[quarters])
	return clip if has_clip(clip) else ""


## A guard's shot may leave (ENEMIES §12.21 B): the figure has taken the grip, faces its target, has a gun that can fire and holds it at the stance (the
## hip shot leaves from the alert's hold itself, so that passage has to be over too).
func shot_ready() -> bool:
	return _aim != null and _wanted and _facing_aim and _fire_holder() != null and absf(_aim_t - _aim_target) <= 1e-4 \
		and (_carry == null or _carry_pistol or _carry.settled())


## MOVEMENT §11.6 step 3 (Director, 2026-11-23): whether the body has finished turning to what it aims at (`ActorPose.shot_aim_dir`, `throw_aim_dir`), so the
## shot and the throw wait for it (`AgentShotController`, `GrenadeController`). True when no target is set.
func facing_aim() -> bool:
	return _facing_aim


## The gun's own kick in its model space (barrel +X, up +Y), as the last shot's recoil profile says (`ActorRecoil3D.gun_kick_*`; none for a long
## gun, which the body carries): back along the barrel (the figure's units: the model's own scale `model_scale` in the hand is divided out) and up
## about the grip, on the body's envelope.
func _gun_kick(model_scale: float = 1.0) -> Transform3D:
	if _recoil == null or _shot_t == INF:
		return Transform3D.IDENTITY
	var e: float = _recoil.envelope(_shot_t)
	if e <= 0.0:
		return Transform3D.IDENTITY
	return Transform3D(Basis(Vector3(0.0, 0.0, 1.0), deg_to_rad(_recoil.gun_kick_deg() * e)),
		Vector3(-_recoil.gun_kick_back() * e / maxf(model_scale, 1e-6), 0.0, 0.0))


## A shot from the gun in the hand: the body (and the pistol in the hand) kick by the recoil profile of the held family and the stance the shot
## leaves from (a long gun at the hip or at the shoulder), the aim is held through it, a case flies when the row throws one. False when no gun is
## drawn (the old rig).
func fire_kick() -> bool:
	var holder: Node3D = _fire_holder()
	if _recoil == null or holder == null:
		return false
	var gt: Transform3D = holder.global_transform
	## the held FAMILY at the stance the figure is held at (2026-12-01): a timeline of its own is keyed by its name, so the family read off that key
	## kicked every such long gun with the pistol's profile; and a launcher's hip is its timeline's end, so the weights read its launch as aimed
	## a burst's round kicks at its row's `burst.kick` share, its kicks adding up (MOVEMENT §11.6 step 5, 2026-12-03)
	_recoil.kick(gt.basis.z, _recoil.profile_for(_aim_family, "hip" if _stance == "hip" else "aimed"),
		_held_def.burst_kick if _held_def != null and _held_def.is_burst() else 1.0)
	_recoil.active = true
	_shot_t = 0.0
	_shot_hold = SHOT_HOLD_S
	if _held_def == null or _held_def.fx_case:
		_eject_case(gt)
	return true


## The spent case, from the port, in the board's space and at the gun's scale (the model is in metres).
func _eject_case(gt: Transform3D) -> void:
	var to_board: Basis = _board.global_basis.inverse()
	var local_basis: Basis = to_board * gt.basis
	var units_per_m: float = local_basis.x.length()
	var held: Vector3 = _held_muzzle()
	var tip: Vector3 = held if held != Vector3.INF else Vector3(1.0, 0.0, 0.0)
	var barrel: Vector3 = (to_board * (gt.basis * tip)).normalized()   ## grip -> muzzle, as the round leaves
	var right: Vector3 = barrel.cross(Vector3.UP).normalized()
	var vel: Vector3 = right * EJECT_RIGHT_M * randf_range(0.8, 1.2) + Vector3.UP * EJECT_UP_M * randf_range(0.85, 1.15) - barrel * EJECT_BACK_M
	ShellCasingsRef.of(_board).call("eject", _board.to_local(gt * EJECT_PORT), vel, units_per_m)


## HERITAGE T2 W4 — where the held weapon's round leaves, in GLOBAL space: the weapon row's `muzzle` (a point of the model)
## carried by the gun's real placement in the hand (the pose / the Director's draw timeline). INF when no weapon with a
## measured muzzle is drawn in the hand (not aiming, the old rig): the caller falls back to its old anchor.
func muzzle_global() -> Vector3:
	var holder: Node3D = _fire_holder()
	if holder == null:
		return Vector3.INF
	var tip: Vector3 = _held_muzzle()
	if tip == Vector3.INF:
		return Vector3.INF
	return holder.global_transform * tip


## A dev flag (`DevFlag`: the environment, then the APK's overrides file, then `fallback`).
func _dev_value(flag_name: String, fallback: String) -> String:
	return DevFlag.value(flag_name, fallback)


## The throw has its grenade in his hand (a figure with no throw, or none to show, has nothing to wait for).
func grenade_in_hand() -> bool:
	return _throw == null or _throw_grenade == null or _throw_grenade.visible


## Where the grenade in the raised hand is, in the world: the `hand_L` attachment's own origin, which the pose seeks every frame. Vector3(INF, INF, INF)
## ("none", the emitters' `NO_ANCHOR`) while that grenade is hidden (not in a throw's raise, or past the release).
func hand_grenade_world() -> Vector3:
	if _throw_grenade != null and _throw_grenade.visible and _throw_grenade_holder.is_inside_tree():
		return _throw_grenade_holder.global_position
	return Vector3(INF, INF, INF)


func _process(_delta: float) -> void:
	if not is_instance_valid(_source) or not is_instance_valid(_board):
		queue_free()
		return
	_sync()


func _sync() -> void:
	var parent: Node = _source.get_parent()
	visible = parent == null or (parent is CanvasItem and (parent as CanvasItem).is_visible_in_tree())
	if not visible:
		_unseen = true
		eyes_at = Vector3.INF
		eyes_yaw = NAN
		return
	## The pose node sits at its actor's origin, so the actor's 2D position IS where the feet are.
	position = _board.call("ground_point", (parent as Node2D).global_position)
	if _source.one_shot != "":
		position += _source.one_shot_shift
	var ground := Vector2(position.x, position.z)
	## GRAVITY (Director, 2026-10-18): the feet rest on what is under them (`Board3DLive.stand_height`: a pit's bed, a crater, a crust's plate, ice, a
	## quicksand), reached at a walking pace up and a falling one down, never snapped mid-step.
	var target: float = float(_board.call("stand_height", position, parent))
	if is_nan(_stand_y):
		_stand_y = target
	else:
		var dt: float = get_process_delta_time()
		_stand_y = move_toward(_stand_y, target, dt * (FALL_GU_S if target < _stand_y else CLIMB_GU_S))
	position.y += _stand_y
	var state: Dictionary = _source.mesh_state()
	if String(state["posture"]) == "crouch" and _cover_live and state["cover"] == Vector2i.ZERO:
		if _crouch_t < 0.0 and float(state["walk"]) < 0.0:
			_crouch_t = float(_crouch["len"])   ## off a wall he knelt at: the cover gives him back on his knee in the open, where the crouched walk opens
	elif String(state["posture"]) == "crouch" and (state["cover"] != Vector2i.ZERO or _cover_live):
		state["posture"] = "standing"   ## there his knee is the cover's (`ActorCoverStance3D`), and what he holds is as he holds it on his feet
		if _aim_hip_w < 1.0:
			state["stance"] = "aimed"   ## but for a long gun with both shots: from his knee it has the one at his eye alone, and is there before he leans out
	var body: Dictionary = _throw_at_cover(state)
	if _dress != String(state["dress"]):
		_dress = String(state["dress"])
		TripoFigureRef.wear(_body, _figure, _dress)
	var step: Vector2i = state["step"]
	if step != Vector2i.ZERO:
		_yaw = yaw_for_direction(Vector2(step))
	_update_visit(state)
	var want_yaw: float = _visit_facing + _visit.yaw if _visit != null else _yaw
	## What he points at: the throw's target until the grenade has left him (Director 2026-11-12), else the shot's while he stands (2026-11-23).
	var throwing_now: bool = _throw_phase == "raise" or _throw_phase == "release" or (String(state["throw"]) != "" and not bool(state["throw_reversed"]))
	var still: bool = float(state["walk"]) < 0.0
	var aim_dir: Vector2 = state["throw_dir"] if throwing_now else (state["shot_dir"] if still else Vector2.ZERO)
	## The Agent standing turns to it on his feet (`Agent.turn_to`), the rest of the way with his trunk (`_update_stance_turn`). Kneeling, or a guard: the whole body
	## goes round in place, at `THROW_TURN_RAD_S`, holds there, and comes back to the grid facing after. So does the kneeling Agent to a cell tapped (`turn_dir`).
	var on_feet: bool = _source.steps_round and (String(state["posture"]) == "standing" or String(state["turn_clip"]) != "")
	var in_place: Vector2 = Vector2.ZERO
	if not on_feet:
		in_place = state["turn_dir"] if state["turn_dir"] != Vector2.ZERO and still and not throwing_now else aim_dir
	if in_place != Vector2.ZERO:
		want_yaw = yaw_for_direction(in_place)
	if is_nan(_shown_yaw) or not (in_place != Vector2.ZERO or _throw_turning_back):   ## otherwise the facing snaps, as it always did (D47)
		_shown_yaw = want_yaw
	var turn: float = wrapf(want_yaw - _shown_yaw, -PI, PI)
	_shown_yaw += clampf(turn, -THROW_TURN_RAD_S * get_process_delta_time(), THROW_TURN_RAD_S * get_process_delta_time())
	_throw_turning_back = in_place != Vector2.ZERO or absf(wrapf(want_yaw - _shown_yaw, -PI, PI)) > 1e-4
	_facing_aim = aim_dir == Vector2.ZERO or in_place != aim_dir or absf(wrapf(want_yaw - _shown_yaw, -PI, PI)) <= AIM_FACING_EPS_RAD
	_turned = absf(wrapf(want_yaw - _shown_yaw, -PI, PI)) <= AIM_FACING_EPS_RAD
	_yaw_jump = wrapf(_shown_yaw + _front_yaw - _body.rotation.y, -PI, PI)
	_body.rotation.y = _shown_yaw + _front_yaw
	var body_yaw: float = _shown_yaw
	if not _arms_built and (String(state["grip"]) == "_aimed" or String(state["throw"]) != ""):
		_build_arms()
	_show_tripo(float(state["walk"]) >= 0.0, ground, body)
	_update_aim(state)
	_update_throw(body)
	_update_cover(state)
	_update_stance_turn(state, aim_dir if on_feet else Vector2.ZERO)
	_update_carry(float(state["walk"]) >= 0.0)
	if _source.steps_round:
		_update_breath(state, float(state["walk"]) >= 0.0, get_process_delta_time())
	if _gesture != null:
		_gesture.step(get_process_delta_time())
	_update_impact()
	_update_trail()
	if _head != null:
		var head: float = float(state["head"])
		var head_yaw: float = 0.0
		var behind_him: bool = false   ## the cone, for a figure that has turned its back to it
		if not is_nan(head) and String(state["posture"]) != "prone":
			## A grid angle: 0 = North (0, -1), +90 = East (1, 0), the guard's `vision_angle` convention.
			var rad: float = deg_to_rad(head)
			var want: float = yaw_for_direction(Vector2(sin(rad), -cos(rad)))
			var limit: float = deg_to_rad(ActorPose.HEAD_YAW_LIMIT_DEG)
			head_yaw = wrapf(want - body_yaw, -PI, PI)
			behind_him = absf(head_yaw) > deg_to_rad(VISIT_HEAD_FROM_BODY_DEG)
			if _trunk != null:
				var most: float = deg_to_rad(ALERT_TRUNK_LIMIT_DEG)
				var trunk_yaw: float = clampf(head_yaw * ALERT_TRUNK_SHARE, -most, most) * smoothstep(0.0, 1.0, _alert) * _carry.weight
				_trunk_yaw = trunk_yaw if _freeze_idle else move_toward(_trunk_yaw, trunk_yaw, TRUNK_RAD_S * get_process_delta_time())
				_trunk.set("yaw", _trunk_yaw)
				_trunk.active = not is_zero_approx(_trunk_yaw)
				head_yaw -= _trunk_yaw
			head_yaw = clampf(head_yaw, -limit, limit)
		if _visit != null:
			_head_eased = true
			if behind_him or _visit.stage != WallVisitRef.Stage.HOLD:
				head_yaw = 0.0   ## the passages lead with the head themselves
		_head_yaw = move_toward(_head_yaw, head_yaw, (VISIT_HEAD_RAD_S if _head_eased else HEAD_RAD_S) * get_process_delta_time()) if not _freeze_idle else head_yaw
		_head_eased = _head_eased and (_visit != null or not is_equal_approx(_head_yaw, head_yaw))
		var trunk: float = _grip_yaw + (_low_turn.yaw * _lowered() if _low_turn != null else 0.0)
		_head.set("yaw", _head_yaw - trunk)   ## he looks where he goes
		_head.active = not is_zero_approx(_head_yaw - trunk)


## A grenade in his hand while he is on his knee behind a cover: he throws it from there (Director, 2026-12-26: *"Esse arremeso é pra quando estamos atrás do cover"*), so under the throw his body
## is the kneel's own clip, down, and the cover says only where. The state the clip and the throw go by: `state` itself at any other moment.
func _throw_at_cover(state: Dictionary) -> Dictionary:
	var asked: bool = String(state["throw"]) != "" and state["cover"] != Vector2i.ZERO and (bool(state["cover_low"]) or bool(state["cover_knee"]))
	var ready_: bool = _cover_live and _cover.down_there() and _cover.goal["kind"] in [ActorCoverStanceRef.LOW, ActorCoverStanceRef.BRINK]
	var was: bool = _cover_throws
	_cover_throws = ready_ and (_throw_w > 0.0 or (asked and String(state["turn_clip"]) == ""))
	if not _cover_throws:
		if was:
			_crouch_t = -1.0
			_idle_t = IDLE_REFERENCE_FRAME / 24.0
		return state
	_crouch_t = float(_crouch["len"])
	var body: Dictionary = state.duplicate()
	body["posture"] = "crouch"
	return body


## He turns on his feet: the turn in progress under what he holds up, and his trunk to `aim_dir`, past the way he faces or is about to (`ActorTurnStance3D`).
func _update_stance_turn(state: Dictionary, aim_dir: Vector2) -> void:
	if _stance_turn == null:
		return
	var turning: bool = String(state["turn_clip"]) != ""
	var want: float = 0.0
	if _cover_live and aim_dir != Vector2.ZERO and not _cover_throws and not (_cover.there() and _cover.goal["kind"] in [ActorCoverStanceRef.OUT, ActorCoverStanceRef.UP, ActorCoverStanceRef.ROUND, ActorCoverStanceRef.ASIDE]):
		_facing_aim = false   ## on his way to the end of the wall, or up
	elif aim_dir != Vector2.ZERO:
		want = wrapf(yaw_for_direction(aim_dir) - yaw_for_direction(Vector2(state["turn_step"] if turning else state["step"])), -PI, PI)
		_facing_aim = not turning and absf(want - _aim_yaw) <= AIM_FACING_EPS_RAD and not _throw_turning_back
		if absf(want) > AIM_TRUNK_MOST_RAD:
			want = _aim_yaw   ## his feet have yet to begin
	var dt: float = get_process_delta_time()
	_aim_yaw += clampf((want - _aim_yaw) * minf(AIM_TRUNK_RATE * dt, 1.0), -AIM_TRUNK_RAD_S * dt, AIM_TRUNK_RAD_S * dt)
	if absf(want - _aim_yaw) < 1e-3:
		_aim_yaw = want
	var holds: bool = _throw_w > 0.0 or (_aim_t > 0.0 and _low_t <= 0.0 and not _aim.released)   ## low, the stance is the clip's own
	_stance_turn.clip = _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, state["turn_clip"]]) if turning and holds else null
	_stance_turn.t = state["turn_t"]
	_stance_turn.aim = _aim_yaw
	_stance_turn.active = _stance_turn.clip != null or _aim_yaw != 0.0


## He behind a cover (`ActorPose.cover_step`), a frame of it: to the wall, out to its end once his arms are over with the draw, and off it the way he faces then. On his way he is off it once
## `cover_lets_go`, and at the next one from his last step on (`ActorPose.stop_t`). A club he does not hold there.
func _update_cover(state: Dictionary) -> void:
	var step: Vector2i = state["cover"]
	var club: bool = _aim_t > 0.0 and _held_def != null and _held_def.is_melee()
	var walks: bool = float(state["walk"]) >= 0.0
	var asked: bool = step != Vector2i.ZERO and String(state["posture"]) == "standing" and (_crouch_t < 0.0 or _cover_throws or _knee_under) and (not walks or float(state["stop_t"]) >= 0.0) and not club
	_cover_out_throws = bool(state["cover_throw"]) or (_cover_out_throws and _throw_w > 0.0)   ## until his arm is down, whatever he is told meanwhile
	var aside: bool = _cover_out_throws and step != Vector2i.ZERO and not bool(state["cover_knee"]) and not bool(state["cover_low"])
	if _throwing() and not _cover_throws and not aside:
		asked = false
	if _cover_throws and _throw_w > 0.0 and not asked:
		return   ## his arm comes down first
	if not _cover_live:
		if not asked:
			_clear_yaw = _shown_yaw
			return
		if _cover == null:
			_build_cover()
		_cover_live = true
		_cover.from = {}
		_cover.to = ActorCoverStanceRef.place(ActorCoverStanceRef.STAND, _clear_yaw)
		_cover.u = 1.0
	var wall_yaw: float = yaw_for_direction(Vector2(step))
	var wall: float = minf(float(state["cover_face"]), COVER_LOW_MOST_GU if bool(state["cover_low"]) else COVER_WALL_MOST_GU) / _tripo_units
	var end: Vector2i = state["cover_end"]
	var side: int = 0 if end == Vector2i.ZERO else (1 if end == Vector2i(step.y, -step.x) else -1)
	if not asked:
		_cover.goal = ActorCoverStanceRef.place(ActorCoverStanceRef.STAND, yaw_for_direction(Vector2(state["step"])))
	elif aside:
		_cover.goal = ActorCoverStanceRef.place(ActorCoverStanceRef.ASIDE, wall_yaw, wall_yaw, side, wall)
		if bool(state["throw_low"]):
			_cover.goal["bowls"] = true
	elif bool(state["cover_knee"]):
		var on_knee_at: String = ActorCoverStanceRef.LOW
		if side != 0 and _cover_out_throws:
			on_knee_at = ActorCoverStanceRef.BRINK
		elif side != 0 and bool(state["cover_out"]) and not arms_busy():
			on_knee_at = ActorCoverStanceRef.ROUND
		_cover.goal = ActorCoverStanceRef.low_place(on_knee_at, wall_yaw, wall, side)
	elif bool(state["cover_low"]):
		_cover.goal = ActorCoverStanceRef.low_place(ActorCoverStanceRef.UP if bool(state["cover_out"]) and not arms_busy() else ActorCoverStanceRef.LOW, wall_yaw, wall)
	elif bool(state["cover_out"]) and side != 0 and not arms_busy():
		_cover.goal = ActorCoverStanceRef.place(ActorCoverStanceRef.OUT, 0.0, wall_yaw, side, wall)
	else:
		_cover.goal = ActorCoverStanceRef.place(ActorCoverStanceRef.PRESSED, 0.0, wall_yaw, side, wall)
	if bool(state["cover_looks"]) and _cover.goal["kind"] in [ActorCoverStanceRef.OUT, ActorCoverStanceRef.ROUND]:
		_cover.goal["look"] = true
	elif bool(state["cover_looks"]) and _cover.goal["kind"] == ActorCoverStanceRef.UP:
		_cover.goal["kind"] = ActorCoverStanceRef.PEEK
	var home: Vector2 = state["cover_home"]
	_cover.here = _on_the_ground(position)
	_cover.moving = bool(state["under_way"])
	_cover.stays_low = _source.stays_low
	_cover.from_knee = _source.is_crouched()
	_cover.turns_first = _source.creeping
	if asked and home != Vector2.INF:
		_cover.goal["home"] = _on_the_ground(_board.call("ground_point", home))
	if asked:   ## from one end to another, on his way there
		var past: float = float(state["cover_past"]) / _tripo_units
		_cover.past = past if _cover.from.is_empty() else move_toward(_cover.past, past, COVER_PAST_SPEED * get_process_delta_time())
		_cover.edge = 0.5 / _tripo_units + _cover.past
	_cover.step(get_process_delta_time())
	_cover.body_yaw = _shown_yaw
	_cover.thrown = 0.0
	_cover.held_tip = Vector3.INF
	_cover.throwing = 0.0
	_cover.out_to_throw = 0.0
	if _cover_out_throws and _throw_w > 0.0:
		var goes: float = _throw_seq.marker_weight("release", 0.56)
		var gone: float = _throw_seq.marker_weight("follow", 0.8)
		_cover.out_to_throw = smoothstep(_throw_ready_w(), goes, _throw_w) * (1.0 - smoothstep(gone, lerpf(gone, 1.0, 0.8), _throw_w))
		_cover.gone_from_hand = _throw_w > goes
	if _cover_throws and _throw_w > 0.0:
		var cocked: float = _throw_seq.marker_weight("cocked", 0.32)
		var follow: float = _throw_seq.marker_weight("follow", 0.8)
		_cover.over_it = not bool(state["cover_knee"])
		_cover.thrown = smoothstep(cocked * 0.8, cocked, _throw_w) * (1.0 - (smoothstep(0.92, 1.0, _throw_w) if _cover.over_it else smoothstep(follow, lerpf(follow, 1.0, 0.6), _throw_w)))
		var weapon: Dictionary = _throw_seq.at(_throw.eased_weight(_throw_w)).get("weapon", {})
		var tip: Vector3 = _held_muzzle() if String(weapon.get("bone", "")) == "LeftHand" else Vector3.INF
		if tip != Vector3.INF:
			var in_hand: Transform3D = weapon["gun"]
			_cover.held_tip = in_hand * tip
			_cover.held_butt = in_hand.orthonormalized() * _cover.gun_ends[0] if _cover.long_gun else Vector3.ZERO
			_cover.held_under = in_hand.orthonormalized() * _cover.gun_ends[2] if _cover.long_gun else _cover.held_tip
		## With a gun its path starts and ends in what he is in; without, he goes over to it and back
		var changed: float = _throw_seq.marker_weight("changed", 0.0)
		var keeps: bool = _throw_kind.get_slice("|", 2) != ""
		_cover.throwing = float(_throw_w > changed) if keeps else smoothstep(0.0, 0.12, _throw_w) * (1.0 - smoothstep(0.88, 1.0, _throw_w))
		_cover.other = smoothstep(changed, changed + 0.03, _throw_w) * (1.0 - smoothstep(0.97, 1.0, _throw_w)) if keeps else smoothstep(0.0, 0.3, _cover.throwing)
		if keeps and tip == Vector3.INF:
			_cover.other = 0.0   ## a pistol on its way from one hand to the other
	var on_knee: bool = _cover.to["kind"] in ActorCoverStanceRef.ON_KNEE
	_cover.hips_aim = 0.0 if on_knee else COVER_HIPS_AIM   ## on his knee he turns from the waist
	if _stance_turn != null:
		_stance_turn.hips_aim = _cover.hips_aim
	_cover.aims = _aim_yaw
	_cover.long_gun = _aim_t > 0.0 and _aim_family != "pistol"
	_cover.low = _lowered() if not _cover.long_gun else 0.0   ## carried or not, a long gun waits upright at a cover
	var held_from: float = _aim_hip_w if _cover.long_gun else 1.0
	_cover.reaching = _aim_t / held_from
	var goes_from: float = (_aim_sets[_aim_kind]["seq"] as AimSequenceRef).shown_from() if _cover.long_gun else COVER_READY_FROM   ## a long one from where it shows
	_cover.drawn = (1.0 - _cover.low) * smoothstep(goes_from, held_from, _aim_t) if _aim != null else 0.0
	if _pistol_holder != null:
		_cover.gun = _pistol_holder.transform.orthonormalized()
		_cover.gun_hand = "Left" if _cover.long_gun and _gun_hand.contains("Left") else "Right"
		_cover.gun_shown = _pistol.visible
		_cover.gun_held = _aim_t >= _aim_hip_w - 1e-3
		if _cover.long_gun:
			_cover_long_gun()
	_cover.armed = clampf(_aim_t * 4.0, 0.0, 1.0) if _aim != null else 0.0
	_cover.top = float(state["cover_top"]) / _tripo_units
	_cover.back = float((TripoFigureRef.COVER_BACK[_figure] as Dictionary)[_dress])
	_cover.skirt = COVER_SKIRT if bool(TripoFigureRef.DRESSES[_dress]["coat"]) else 0.0
	_cover_live = not _cover.over()
	_cover.active = _cover_live
	var under: Vector3 = to_local(_skeleton.global_transform * _cover.under) if _cover_live else Vector3.ZERO
	_contact_shadow.position = Vector3(under.x, 0.0, under.z)
	if not _cover_live:
		_clear_yaw = _shown_yaw


## A point of the board as `ActorCoverStance3D.here` has it.
func _on_the_ground(at: Vector3) -> Vector3:
	return Basis(Vector3.UP, -_front_yaw) * Vector3(at.x, 0.0, at.z) / _tripo_units


var _cover_out_throws: bool = false   ## and past a wall's end (`ActorPose.cover_throw`)
var _cover_throws: bool = false   ## he throws from his knee at a cover (`_throw_at_cover`)


## What stands narrow in the middle of the next GU he goes up to only so far (from the middle of his own): his body stays in his GU.
const COVER_WALL_MOST_GU: float = 0.625
const COVER_SKIRT: float = 0.09   ## his hand hangs outside the coat, on his knee
const COVER_LOW_MOST_GU: float = 0.875   ## a desk seen from the side it stands away from: he goes up to its face
const COVER_PAST_SPEED: float = 0.25   ## the 1 m figure's metres a second: a wall's 0.1 past his GU is there well before he is
const COVER_HIPS_AIM: float = 0.4   ## `ActorTurnStance3D.hips_aim` on his feet
const COVER_READY_FROM: float = 0.55   ## from here on in its draw the gun goes to where it waits at a wall


## What the cover's layer goes by with a long gun: the way its barrel and its top go in its own frame, read at the hip it is drawn to, its two ends, how low what hangs under it goes, and where on it his hands are there.
func _cover_long_gun() -> void:
	var key: String = "%s/%s" % [_aim_kind, _held_id]
	if key == _cover_gun_key:
		return
	_cover_gun_key = key
	var seq: AimSequenceRef = _aim_sets[_aim_kind]["seq"]
	var hip: Array = _stops_of(seq, _aim_kind).filter(func(stop: Array) -> bool: return is_equal_approx(float(stop[0]), _aim_hip_w))
	var at_hip: Dictionary = seq.at(_aim_hip_w)
	var muzzle: Vector3 = _held_muzzle()
	if hip.is_empty() or muzzle == Vector3.INF:
		push_warning("[ActorMesh3D] '%s' has no hip or no muzzle: at a cover its barrel is taken as its model's +X" % key)
		_cover.gun_ahead = Vector3.RIGHT
		_cover.gun_up = Vector3.UP
		_cover.gun_ends = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
		return
	var rots: Dictionary = TripoPoseKitRef.bone_rotations(_skeleton, _lib.get_animation(TRIPO_IDLE), IDLE_REFERENCE_FRAME / 24.0)
	rots.merge(TripoPoseKitRef.bone_rotations(_skeleton, hip[0][1], 0.0), true)
	var placed: Transform3D = TripoPoseKitRef.bone_global(_skeleton, TripoFigureRef.find_bone(_skeleton, String(at_hip["bone"])), rots, {}) * (at_hip["gun"] as Transform3D)
	var frame: Basis = placed.basis.orthonormalized().transposed()
	var ahead: Vector3 = frame * (placed * muzzle - placed.origin)
	var along: Vector3 = ahead.normalized()
	var top: Vector3 = frame * Vector3.UP
	top = (top - along * top.dot(along)).normalized()
	var box: AABB = DroppedWeaponsRef.box_of(_pistol_holder)
	var scale: float = placed.basis.get_scale().x
	var back: float = INF
	var under: float = INF
	var wide: float = 0.0
	for i in range(8):
		var corner: Vector3 = box.get_endpoint(i) * scale
		back = minf(back, corner.dot(along))
		under = minf(under, corner.dot(top))
		wide = maxf(wide, absf(corner.dot(along.cross(top))))
	_cover.gun_ahead = along
	_cover.gun_up = top
	_cover.gun_ends = [along * back, ahead, ahead.lerp(along * back, 0.5) + top * under]
	_cover.gun_wide = wide
	var gun: Transform3D = placed.orthonormalized().affine_inverse()
	for side: String in ["Right", "Left"]:
		_cover.gun_in[side] = gun * TripoPoseKitRef.bone_global(_skeleton, TripoFigureRef.find_bone(_skeleton, side + "Hand"), rots, {}).orthonormalized()


var _cover_gun_key: String = ""


func _build_cover() -> void:
	if not _arms_built:
		_build_arms()
	_cover = ActorCoverStanceRef.new()
	var clip: Animation = _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE])
	_cover.idle = TripoPoseKitRef.bone_rotations(_skeleton, clip, IDLE_REFERENCE_FRAME / 24.0)
	var at: Variant = TripoFigureRef._hips_at(clip, IDLE_REFERENCE_FRAME / 24.0)
	if at != null:
		_cover.idle_at = (at as Vector3) - _skeleton.get_bone_rest(TripoFigureRef.find_bone(_skeleton, TripoFigureRef.HIPS)).origin
	_cover.kneel = _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, CROUCH_CLIP])
	_cover.kneel_s = float(_crouch["len"])
	_cover.edge = 0.5 / _tripo_units
	_add_arm_layer(_cover)
	if _stance_turn != null:
		_skeleton.move_child(_cover, _stance_turn.get_index())


## Whether he is where a cover asks him to be, or off it when none does.
func cover_settled() -> bool:
	if not _cover_live:
		return _source.cover_step == Vector2i.ZERO or not (_source.is_standing() or _source.is_crouched())
	if _source.cover_step == Vector2i.ZERO and _cover.goal["kind"] != ActorCoverStanceRef.STAND:   ## told since the last frame
		return false
	return _cover.there() and (_cover.goal["kind"] in [ActorCoverStanceRef.OUT, ActorCoverStanceRef.UP, ActorCoverStanceRef.ROUND, ActorCoverStanceRef.PEEK]) == (_source.cover_out and (_source.cover_low or _source.cover_end != Vector2i.ZERO))


## The layer that plays a gesture over the pose he is in, hips and legs left where they are.
func gesture() -> ActorGestureRef:
	if _gesture == null:
		_gesture = ActorGestureRef.new()
		_add_arm_layer(_gesture)
	return _gesture


## Drawn facing the way he was told to: on his knee he goes round at a rate of his own.
func faces_his_way() -> bool:
	return _turned


## On his feet, neither kneeling nor on the way.
func on_his_feet() -> bool:
	return _crouch_t < 0.0


## Whether his back is on a tall cover: his body faces it, his chest looks away from it.
func cover_at_his_back() -> bool:
	return _cover_live and _cover.to["kind"] == ActorCoverStanceRef.PRESSED


## How far ahead of the middle of his GU the face of the cover he kneels at is, and how high it is, the 1 m figure's metres; INF away from any.
func cover_ahead() -> Vector2:
	return Vector2(float(_cover.to["wall"]), _cover.top) if _cover_live and _cover.to["kind"] == ActorCoverStanceRef.LOW else Vector2(INF, 0.0)


## He may set off from the cover he was at: off it, or so far that the rest is made on the way.
func cover_lets_go() -> bool:
	return cover_settled() or (_cover_live and _cover.lets_go())


## Where the head is above the feet in 2D canvas pixels on the N lattice (what `ActorPose.head_offset_px()` answers,
## and the agent's muzzle and throw origin are built on): the rig's `head` bone in its current pose, carried onto the
## lattice through the BASE view's basis, so it does not change when the camera turns. Standing, it reads about -165 px
## where the bake's head socket read -168.6 (the bone's head is the base of the skull, the socket a little above it).
func head_offset_px() -> Vector2:
	if _skeleton == null or _head_bone < 0:
		return Vector2.ZERO
	var head: Vector3 = (_skeleton.global_transform * _skeleton.get_bone_global_pose(_head_bone)).origin
	var d: Vector3 = head - global_position
	var lattice: Basis = _board.call("lattice_basis")
	var ppu: float = _board.call("px_per_unit")
	return Vector2(d.dot(lattice.x), -d.dot(lattice.y)) * ppu


## Where a round meets this figure, in world space: the middle of the chest. `Vector3.INF` when the rig has no such bone.
func chest_global() -> Vector3:
	var chest: int = TripoFigureRef.find_bone(_skeleton, "Spine2") if _skeleton != null else -1
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(chest).origin if chest >= 0 else Vector3.INF


## From now on his eyes are read (`eyes_at`, `eyes_yaw`, `eyes_down`, `eyes_moved`).
func follow_eyes() -> void:
	if _skeleton != null and _head_bone >= 0 and not _skeleton.skeleton_updated.is_connected(_read_eyes):
		_skeleton.skeleton_updated.connect(_read_eyes)


## The skeleton has just been posed, every modifier on it included (only here: right after, Godot puts the unmodified pose back).
func _read_eyes() -> void:
	if not visible:
		return
	var head: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(_head_bone)
	var face: Basis = head.basis.orthonormalized() * _face_in_head
	eyes_at = head.origin + face.y * EYE_ABOVE_HEAD_BONE + face.z * EYE_AHEAD_OF_HEAD_BONE   ## the bone sits at the base of the skull
	if is_nan(eyes_yaw) or Vector2(face.z.x, face.z.z).length() > EYES_BEARING_MIN:
		eyes_yaw = atan2(face.z.x, -face.z.z)
	eyes_down = -asin(clampf(face.z.y, -1.0, 1.0))
	eyes_moved.emit()


## The yaw that turns the rig's front (its local -Z: the toes and the knee pole) toward a BASE grid direction. Grid x is
## world +X, grid y is world +Z (`Board3DLive.ground_point()`).
static func yaw_for_direction(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)


## The Tripo Agent's clip this frame: the move clip while the actor walks, phased by the ground it has covered (`ground`: the feet
## on the board, world units), so one pass of the clip takes exactly its `travel_m` of ground; the idle on its own clock otherwise.
## The change between the two is a snap (D47's default; the transitions are MOVEMENT's next step).
func _show_tripo(walking: bool, ground: Vector2, state: Dictionary) -> void:
	_mute_reveal(_source.one_shot != "")
	_update_cut()
	if _source.one_shot != "" and _show_one_shot():
		if _taken:
			_apply_blend(_source.one_shot_t < _source.one_shot_waits)   ## struck where he leaned: over from the wall
		else:
			_end_blend()   ## it has the whole body from its first frame: nothing older comes back after it
		_shadow_under_hips()
		_hold_look(_source.one_shot_t)
		return
	if _show_turn(state):
		return
	var gait: String = String(state["gait"]) if walking else ""
	if gait == "run" and _run_pass <= 0.0:
		gait = "walk"
	var went: float = 0.0
	if walking and not is_nan(_last_ground.x):
		went = ground.distance_to(_last_ground)
		_walked += went * (_phase_k if _start_t < 0.0 else 1.0)
	_last_ground = ground
	## A move from standing opens on its gait's authored start; it hands over to the gait's clip on the start's last frame, its phase set to that frame.
	if walking and not _was_walking:
		_gait = _gait_row(gait, float(state.get("dash_rate", 0.0)))
		_walked = 0.0
		_start_t = 0.0 if not _gait.is_empty() and float(_gait["start_len"]) > 0.0 and float(state.get("dash_rate", 0.0)) > 0.0 else -1.0
		_plan_stop(float(state.get("dash_len", 0.0)), _start_t >= 0.0, gait)
		var at_rest: bool = _action == "%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE] and absf(_idle_t - IDLE_REFERENCE_FRAME / 24.0) < 0.1
		if _start_t < 0.0 or not (at_rest or _rising()):
			_take_over()   ## the start is authored on the idle's frame 90: out of any other moment of it, an idle act, half a kneel, or with no start at all
	var crept: bool = _was_walking and not walking and String(_gait.get("clip", "")) == "creep"
	if not walking:
		_gait = {}
		_start_t = -1.0
		_phase_k = 1.0
		_stop_side = ""
	var stop_t: float = float(state.get("stop_t", -1.0)) if walking and _stop_side != "" else -1.0
	if crept:
		_idle_t = IDLE_REFERENCE_FRAME / 24.0
		_knee_under = _source.is_crouched() and String(state["posture"]) != "crouch"
		if _source.is_crouched():
			_crouch_t = float(_crouch["len"])   ## he is on his knee already
		if not _was_stopping or _crouch_t < 0.0:
			_take_over()
	elif _was_stopping and not walking:
		_idle_t = IDLE_REFERENCE_FRAME / 24.0   ## the stop ends on the idle's frame 90: the idle carries on from there
	elif _was_walking and not walking:
		_idle_t = IDLE_REFERENCE_FRAME / 24.0
		_take_over()   ## a move too short for its stop (a run of one or two GU)
	_was_stopping = stop_t >= 0.0
	_was_walking = walking
	if _start_t >= 0.0:
		_start_t += get_process_delta_time() * float(state.get("dash_rate", 1.0))
		var over: float = _start_t - float(_gait["start_len"])
		if over >= 0.0:
			_start_t = -1.0
			var g_len: float = _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, _gait["clip"]]).length
			var past: float = clampf(over / maxf(get_process_delta_time() * float(state.get("dash_rate", 1.0)), 1e-6), 0.0, 1.0)   ## the part of this frame after the start's end is the gait's
			_walked = (float(_gait["start_handoff"]) / g_len * float(_gait["pass"]) if g_len > 0.0 else 0.0) + went * past * _phase_k
	if _source.stays_low and _source.is_crouched() and String(state["posture"]) != "crouch" and _crouch_t >= 0.0 and not walking:
		_knee_under = true   ## back to his cover from his knee before it, as one who came crouched
	if _knee_under and (walking or not _source.is_crouched() or (_cover_live and _cover.there())):
		_knee_under = false
		_crouch_t = -1.0   ## the cover has all of him
	var crouched: bool = not walking and not _crouch.is_empty() and (String(state["posture"]) == "crouch" or _knee_under)
	## The gun goes back into the coat BEFORE the kneel or the rise (Director, 2026-11-17): while the other posture's aim is still up, the body waits
	## (`_update_aim` lowers it the moment the posture changes, then the new posture's own aim takes over, raised again if the aim is still held).
	var gun_first: bool = (_aim_t > 0.0 and not _aim_kind.ends_with(":" + _posture_kind(state))) or (_throw_w > 0.0 and not _throw_kind.begins_with(_posture_kind(state)))
	if gun_first and (crouched or (_crouch_t >= 0.0 and not walking)):
		pass   ## the kneel (or the rise) holds where it is
	elif crouched:
		_crouch_t = minf(maxf(_crouch_t, 0.0) + get_process_delta_time(), float(_crouch["len"]))
	elif _crouch_t >= 0.0 and not walking:
		## standing up is the crouch played BACKWARDS (Director, 2026-11-15), coat keys included; it ends on the crouch's first frame,
		## the idle's frame 90, where the idle carries on
		_crouch_t -= get_process_delta_time()
		if _crouch_t <= 0.0:
			_crouch_t = -1.0
			_idle_t = IDLE_REFERENCE_FRAME / 24.0
	elif _crouch_t >= 0.0:
		_crouch_t = -1.0   ## the move opens on its rise when fully crouched, over the half kneel otherwise
		_idle_t = IDLE_REFERENCE_FRAME / 24.0
	_update_run_coat(gait == "run", walking, stop_t)
	if _crouch_t >= 0.0:
		var crouch_clip: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, CROUCH_CLIP]
		if crouch_clip != _action:
			_action = crouch_clip
			_player.play(crouch_clip)
		_player.seek(_crouch_t, true)
		_idle_variant_live = false
		if _blend_t < 1.0:
			_apply_blend()
		return
	var move_name: String = String(_gait["stop_clips"][_stop_side]) if stop_t >= 0.0 else (String(_gait["start_clip"]) if _start_t >= 0.0 else String(_gait.get("clip", _tripo_move)))
	if walking:
		_idle_variant_live = false
		if not _taken:
			_blend_t = 1.0
	if _visit != null:
		_show_visit()
		return
	var idle_name: String = _idle_variant if (not walking and _idle_variant != "" and _idle_variant_live) else TRIPO_IDLE
	var clip: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, move_name if walking else idle_name]
	if clip != _action:
		if not walking and _is_idle_act(_action) and _is_idle_act(clip):
			_capture_blend()
		_action = clip
		_player.play(clip)
	var length: float = _player.current_animation_length
	var t: float = 0.0
	if walking and stop_t >= 0.0:
		t = minf(stop_t, length)
	elif walking and _start_t >= 0.0:
		t = minf(_start_t, length)
	elif walking:
		var pass_m: float = float(_gait.get("pass", _move_pass))
		if pass_m > 0.0:
			t = fposmod(_walked / pass_m, 1.0) * length
	else:
		## The pose layers (aim, draw, throw) all start from the idle's frame 90 (Director 2026-11-13: 145 was farthest from the legs but its stance is crooked
		## on the female): the moment one is asked for, the idle CUTS to it and holds, no blend, no wait.
		var layered: bool = _pose_layer_up(state)
		if layered and _aim != null and _hold_clip != "" and _aim_t >= 1.0 and _aim_target >= 1.0:
			## a melee row at its grip (2026-12-04): its idle loop plays, from its first frame (the grip itself), the layer standing aside
			var hold: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, _hold_clip]
			if hold != _action:
				if _grip_arms != null and _grip_arms.weight > 0.0 and not _taken:
					_take_over()   ## he arrives with the club in his hands: the legs go over to the grip's stance, the arms are there
				_action = hold
				_player.play(hold)
				_hold_t = 0.0
			else:
				_hold_t = fposmod(_hold_t + get_process_delta_time(), _player.current_animation_length)
			_aim.released = true
			_player.seek(_hold_t, true)
			if _taken:
				_apply_blend()
			return
		if layered and idle_name != TRIPO_IDLE:   ## the layers all start from the plain idle's frame 90: back to it
			_idle_variant_live = false
			idle_name = TRIPO_IDLE
			_action = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE]
			_player.play(_action)
			length = _player.current_animation_length
		if layered:
			_idle_variant_live = false
			if _low_t <= 0.0:   ## a pistol he carries, or has low, goes up from any frame (`ActorRaisePose3D`): the idle only waits there, and is cut once the body is the pose's
				if not _idle_cut and _carry == null:
					_idle_t = minf(IDLE_REFERENCE_FRAME / 24.0, length)
				_idle_cut = true
		else:
			_idle_cut = false
			if not _idle_phased:
				_idle_phased = true
				if _source != null and _source.frame_family != "" and not _freeze_idle:
					_make_idle_deck()
					_deal_idle_act()
					_idle_t = float(floori(_idle_seed() / 7.0) % 1000) / 1000.0 * length   ## from the name: the same guard, the same phase, every run
			var leaves: bool = _cover_live and state["cover"] == Vector2i.ZERO
			if leaves and not _off_cover and absf(_idle_t - IDLE_REFERENCE_FRAME / 24.0) > 0.02:
				_take_over()
			_off_cover = leaves
			if leaves:
				_idle_variant_live = false
				_idle_t = minf(IDLE_REFERENCE_FRAME / 24.0, length)
			elif not _freeze_idle:
				if _idle_t + get_process_delta_time() >= length:
					_idle_variant_live = true   ## the plain idle ran its loop out: a variant may take over from its start
					if _idle_deck != null:
						_deal_idle_act()   ## the loop ran out: the deck deals the next act (every one once before any twice)
					else:
						_idle_t = fposmod(_idle_t + get_process_delta_time(), length)
				else:
					_idle_t += get_process_delta_time()
		t = _idle_t
	_player.seek(t, true)
	if _blend_t < 1.0:
		_apply_blend()


## A turn on the spot (`Agent.turn_to`), a frame of it; false when there is none. Its first and last frames are the idle's frame 90: a move that follows opens from
## there, and the facing has gone over to where the last frame has him. Taken half way by something else, the body goes on to its facing at the throw's pace.
func _show_turn(state: Dictionary) -> bool:
	var id: String = state["turn_clip"]
	if id == "":
		if _turn_shown != "":
			var over: bool = float(state["turn_t"]) >= clip_seconds(_turn_shown)
			_turn_shown = ""
			_idle_t = IDLE_REFERENCE_FRAME / 24.0
			if over:
				_action = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE]
				_player.play(_action)
				_player.seek(_idle_t, true)
			else:
				_throw_turning_back = true
				_take_over()
		return false
	var clip: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, id]
	if _turn_shown == "" and not (_action == "%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE] and absf(_idle_t - IDLE_REFERENCE_FRAME / 24.0) < 0.1):
		_take_over()
	_turn_shown = id
	_idle_variant_live = false
	if clip != _action:
		_action = clip
		_player.play(clip)
	_player.seek(minf(float(state["turn_t"]), clip_seconds(id)), true)
	if _blend_t < 1.0:
		_apply_blend()
	return true


## Whether an arm layer (the aim, the throw) has the standing body, or is about to: they all start from the idle's frame 90. A gun held low leaves it to the idle.
func _pose_layer_up(state: Dictionary) -> bool:
	return (_aim_t > 0.0 and _low_t < 1.0) or _throwing() or String(state["throw"]) != "" \
		or (_armed and String(state["grip"]) == "_aimed" and String(state["posture"]) == "standing" and not _aim_set(_aim_key(String(state["weapon"]), "standing")).is_empty())


## The visit to the wall, a frame of it: begun when the guard leans (`ActorPose.lean_step`), left when he no longer does. Anything that wants the body takes it (a step, a blow, a crouch, a
## weapon raised, a facing that is neither his own nor the wall's); an alarm makes him leave in his own order, faster, and he stays as the wall had him facing.
func _update_visit(state: Dictionary) -> void:
	var found: bool = _unseen
	_unseen = false
	var lean: Vector2i = state["lean"]
	if lean == Vector2i.ZERO:
		_visit_refused = false
	if found:
		_visit = null
	var free: bool = _source.one_shot == "" and float(state["walk"]) < 0.0 and String(state["posture"]) == "standing" and _crouch_t < 0.0 and not _pose_layer_up(state)
	if _visit == null:
		if lean == Vector2i.ZERO or not free or _freeze_idle or _visit_refused:
			return
		_make_idle_deck()
		_visit = _new_visit(lean, bool(state["lean_side"]))
		_visit_refused = _visit == null
		if _visit == null:
			return
		_visit_facing = _yaw
		_visit_new = not found
		_idle_phased = true
		if found:
			_end_blend()
			_visit.begin_leaning(_idle_rng.randf() * TripoFigureRef.WALL_SECONDS)
		return
	var turned: float = wrapf(_yaw - _visit_facing, -PI, PI)
	var with_the_wall: bool = absf(wrapf(turned - _visit.turned_by(), -PI, PI)) < 0.01
	if not free or (absf(turned) > 0.01 and not with_the_wall):
		_drop_visit()
		return
	if with_the_wall:
		_visit.stay_turned()
	if lean == Vector2i.ZERO:
		_visit.leave(_source.alert)
	if not _visit_new:
		_visit.step(get_process_delta_time())
	if _visit.stage == WallVisitRef.Stage.DONE:
		## back in the idle's stance: the skeleton is put in it as his facing has it (a turn's last frame has it turned), and the next act comes in over it
		_visit = null
		_action = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, TRIPO_IDLE]
		_player.play(_action)
		_player.seek(IDLE_REFERENCE_FRAME / 24.0, true)
		_deal_idle_act()
		_capture_blend()


## He is taken from the wall half way: the body turns to its facing at the throw's pace and the skeleton goes over to what comes next.
func _drop_visit() -> void:
	_visit = null
	_idle_variant = ""
	_idle_t = IDLE_REFERENCE_FRAME / 24.0
	_throw_turning_back = true
	_take_over()


## Where his body faces while he visits a wall, the turn in progress included (a grid angle, radians, as `GuardEnemy.vision_angle`); NAN when he does not.
func visit_heading() -> float:
	return -wrapf(_visit_facing + _visit.heading(), -PI, PI) if _visit != null else NAN


func _show_visit() -> void:
	if _visit_new:   ## over the act before it, as that one left the skeleton
		_visit_new = false
		_capture_blend()
	var clip: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, _visit.clip]
	if clip != _action:
		_action = clip
		_player.play(clip)
	_player.seek(_visit.t, true)
	if _blend_t < 1.0:
		_apply_blend()


## Whether a clip (`library/name`) is one of the idle acts: the plain idle or a bank variant (a visit to the wall blends itself in and out).
func _is_idle_act(clip: String) -> bool:
	var id: String = clip.get_slice("/", 1)
	return id == TRIPO_IDLE or TripoFigureRef.IDLE_VARIANTS.has(id)


## The skeleton as it stands, the start of an eased cut to the act that is about to play.
func _capture_blend() -> void:
	_blend_from.clear()
	for i in range(_skeleton.get_bone_count()):
		_blend_from.append(_skeleton.get_bone_pose_rotation(i))
	var hips: int = TripoFigureRef.find_bone(_skeleton, TripoFigureRef.HIPS)
	_blend_hips = _skeleton.get_bone_pose_position(hips) if hips >= 0 else Vector3.ZERO
	_blend_t = 0.0


## What he was doing is taken from him where it stands: the skeleton goes over from there to what comes next, a move included, in `TAKEN_BLEND_S`.
func _take_over() -> void:
	_capture_blend()
	_taken = true


## The start of the blend turned about the vertical: where the body's own yaw has just gone round, he is still seen as he stood.
func _turn_blend(yaw: float) -> void:
	var hips: int = TripoFigureRef.find_bone(_skeleton, TripoFigureRef.HIPS)
	if hips < 0:
		return
	var turn := Quaternion((_skeleton.global_basis.inverse() * Vector3.UP).normalized(), yaw)
	_blend_from[hips] = turn * _blend_from[hips]
	_blend_hips = turn * _blend_hips


func _hold_look(t: float) -> void:
	if _look_from.is_empty() or t >= LOOK_HELD_S.y:
		return
	var w: float = smoothstep(LOOK_HELD_S.x, LOOK_HELD_S.y, t)
	for bone: int in _look_from:
		_skeleton.set_bone_pose_rotation(bone, (_look_from[bone] as Quaternion).slerp(_skeleton.get_bone_pose_rotation(bone), w))


func _end_blend() -> void:
	_blend_t = 1.0
	_taken = false


## The new act's pose (just sought) taken over from the old one's by `ACT_BLEND_S`, bone by bone. `waits`: he stays in the old one yet.
func _apply_blend(waits: bool = false) -> void:
	if not waits:
		_blend_t += get_process_delta_time() / (TAKEN_BLEND_S if _taken else ACT_BLEND_S)
	if _blend_t >= 1.0 or _blend_from.size() != _skeleton.get_bone_count():
		_end_blend()
		return
	var w: float = smoothstep(0.0, 1.0, _blend_t)
	for i in range(_blend_from.size()):
		_skeleton.set_bone_pose_rotation(i, _blend_from[i].slerp(_skeleton.get_bone_pose_rotation(i), w))
	var hips: int = TripoFigureRef.find_bone(_skeleton, TripoFigureRef.HIPS)
	if hips >= 0:
		_skeleton.set_bone_pose_position(hips, _blend_hips.lerp(_skeleton.get_bone_pose_position(hips), w))


## A guard's deck of idle acts, made once, and his own random numbers with it.
func _make_idle_deck() -> void:
	if _idle_deck != null:
		return
	_idle_rng.seed = _idle_seed()
	var acts: PackedStringArray = [TRIPO_IDLE]   ## the plain idle is one act among the others for a guard
	for variant: String in TripoFigureRef.IDLE_VARIANTS:
		if variant == IDLE_BENDS and _carry != null and not _carry_pistol:
			continue   ## a long gun rides the hands, and the bend drives it into his belly (Director, 2026-12-21): the bend is for pistols and empty hands
		if _player.has_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, variant]):
			acts.append(variant)
	_idle_deck = IdleActsRef.new(acts)


func _idle_seed() -> int:
	var who: String = String(_source.get_parent().name) if _source.get_parent() != null else str(get_instance_id())
	return absi(hash(who + "_idle"))


## The next idle act of the guard's deck, from its start (`_idle_variant`, "" for the plain idle).
func _deal_idle_act() -> void:
	_idle_t = 0.0
	var act: String = _idle_deck.next(_idle_rng)
	_idle_variant = "" if act == TRIPO_IDLE else act


## The visit to the wall that has him facing `lean`, or null (said) when this figure has no clips for it. Which of the poses it is, is the look of it only, and dealt here (Director,
## 2026-12-21): unarmed or with a pistol he may cross his arms or pocket his hands; with a long gun he keeps the stance and holds the gun relaxed (an `_armed` pose leaves the arms to the
## carry layer).
func _new_visit(lean: Vector2i, side: bool) -> WallVisitRef:
	var long_gun: bool = _carry != null and not _carry_pistol and not _disarmed
	var ids: PackedStringArray = ["side"] if side else (["back_foot", "back"] if long_gun else ["back", "back_foot", "back_pockets"])
	var forced: String = DevFlag.value("IDLE_WALL_POSE")   ## the bench: that pose, when he can take it
	var id: String = (forced if ids.has(forced) else ids[_idle_rng.randi() % ids.size()]) + ("_armed" if long_gun else "")
	var solved: bool = false
	for tall: String in TripoFigureRef.WALL_SIZES[_figure]:   ## solved for a body of this one's size: the wall is as far in GU for all of them, not in their own metres
		if is_equal_approx(float(TripoFigureRef.WALL_SIZES[_figure][tall]), _family_scale):
			id += tall
			solved = true
			break
	if not solved:
		push_error("[ActorMesh3D] no wall pose is solved for a %s of size %.2f (`TripoFigure.WALL_SIZES`)" % [_figure, _family_scale])
		return null
	var held: String = TripoFigureRef.WALL_PREFIX + id
	var way: String = TripoFigureRef.LEAN_PREFIX + id
	var seconds: Dictionary = {}
	for clip: String in [held, way] + WallVisitRef.TURN_CLIPS.values():
		var anim_name: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, clip]
		if not _player.has_animation(anim_name):
			push_warning("[ActorMesh3D] the %s game set has no '%s': no visit to the wall (run godot/scripts/tools/tripo_game_clips.gd)" % [_figure, clip])
			return null
		seconds[clip] = _player.get_animation(anim_name).length
	return WallVisitRef.new(held, way, seconds, roundi(wrapf(yaw_for_direction(Vector2(lean)) - _yaw, -PI, PI) / (PI * 0.5)), ACT_BLEND_S)


## `ActorPose.one_shot`, the whole body's: true while it has the body this frame. At its end a held one stays on its last frame; another hands
## the body back.
func _show_one_shot() -> bool:
	var clip: String = "%s/%s" % [TripoFigureRef.LIBRARY_NAME, _source.one_shot]
	if not _player.has_animation(clip):
		push_error("[ActorMesh3D] the game set has no one-shot '%s' (run godot/scripts/tools/tripo_game_clips.gd)" % _source.one_shot)
		_source.one_shot = ""
		return false
	if clip != _action:
		if not _taken and _is_idle_act(_action):
			_take_over()   ## struck in any act, at any moment of it: the clip starts from its own stand
		if _source.one_shot_turned and _blend_t < 1.0:
			_turn_blend(-_yaw_jump)
		_look_from.clear()
		if _source.one_shot_turned and _blend_t < 1.0:
			for id: String in ["Neck", "Head"]:
				var bone: int = TripoFigureRef.find_bone(_skeleton, id)
				if bone >= 0:
					_look_from[bone] = _blend_from[bone]
		_action = clip
		_player.play(clip)
	var length: float = _player.current_animation_length
	_source.one_shot_t += get_process_delta_time()
	if _source.one_shot_t >= length and not _source.one_shot_held:
		if _aim_t <= 0.0:
			_take_over()   ## back to whatever act he was in; a weapon at its grip has its own way on (the swing ends on the grip)
		_source.one_shot = ""
		_action = ""
		_idle_t = IDLE_REFERENCE_FRAME / 24.0
		if _contact_shadow != null:
			_contact_shadow.position = Vector3.ZERO
		return false
	if _aim != null:
		_aim.released = true   ## the clip holds the arms: the aim layer stands aside
	_player.seek(minf(_source.one_shot_t, length), true)
	return true


## A one-shot may carry the body away from its cell's middle (the chokehold, a fall): the contact shadow goes with the hips.
func _shadow_under_hips() -> void:
	var hips: int = TripoFigureRef.find_bone(_skeleton, TripoFigureRef.HIPS)
	if hips < 0 or _contact_shadow == null:
		return
	var under: Vector3 = to_local(_skeleton.global_transform * _skeleton.get_bone_global_pose(hips).origin)
	_contact_shadow.position = Vector3(under.x, 0.0, under.z)


## The comic burst behind a struck head (`ImpactBurst3D`): it follows the head, on the far side of it from the camera.
func _update_impact() -> void:
	if _source.impact_t < 0.0 or _head_bone < 0:
		if _burst != null:
			_burst.visible = false
		return
	if _burst == null:
		_burst = ImpactBurst3DRef.new()
		add_child(_burst)
	_burst.set_kind(_source.impact_kind)
	_source.impact_t += get_process_delta_time()
	var struck: int = TripoFigureRef.find_bone(_skeleton, _source.impact_bone)
	var at: Vector3 = (_skeleton.global_transform * _skeleton.get_bone_global_pose(struck if struck >= 0 else _head_bone)).origin
	if _struck_gun != Vector3.INF:
		at = _struck_gun
	if not _burst.show_at(at, _source.impact_t):
		_source.impact_t = -1.0
		_struck_gun = Vector3.INF


## The row a move opens on: its gait's, the start replaced by the rise when he is fully crouched.
func _gait_row(gait: String, rate: float) -> Dictionary:
	var row: Dictionary = _gaits.get(gait, {})
	if not row.is_empty() and not (row["rise"] as Dictionary).is_empty() and fully_crouched() and rate > 0.0:
		row = row.duplicate()
		row.merge(row["rise"], true)
	return row


func fully_crouched() -> bool:
	return not _crouch.is_empty() and _crouch_t >= float(_crouch["len"]) - 0.001


## Whether the start in progress is a rise from the crouch.
func _rising() -> bool:
	return RISE_CLIPS.values().has(String(_gait.get("start_clip", "")))


## The foot a move of `length` GU ordered now would stop on ("" = no stop: too short), for the actor to pace its last cell; the mesh plans the same on the move's
## first frame (`_plan_stop`).
func stop_side_for(length: float) -> String:
	var row: Dictionary = _gait_row(_source.gait(), _source.dash_rate)
	return "" if row.is_empty() else String(_stop_for(row, length, float(row["start_len"]) > 0.0 and _source.dash_rate > 0.0)[0])


## Which stop this move ends on, and how much its gait's stride is evened for it (see `GAIT_PASSAGES`).
func _plan_stop(length: float, started: bool, gait: String) -> void:
	var plan: Array = _stop_for(_gait, length, started)
	_stop_side = plan[0]
	_phase_k = plan[1]
	if _source != null:
		_source.stop_side = _stop_side
	if _source == null or _source.frame_family == "":   ## the Agent's: a round of guards would fill the log
		print_debug("[RUN-PASSAGE] %s %s of %.0f GU: stop on the %s foot, stride x%.3f" % [_figure, gait, length, {"l": "left", "r": "right"}.get(_stop_side, "(none)"), _phase_k])


## [the foot, the stride's factor] for a move of `length` GU on the gait `row`; `started`: it opens on the authored start (whose ground and handoff phase come
## before the gait's own).
func _stop_for(row: Dictionary, length: float, started: bool) -> Array:
	var side_best: String = ""
	var k_best: float = 1.0
	var stops: Dictionary = row.get("stops", {})
	if stops.is_empty() or length <= 0.0:
		return [side_best, k_best]
	var g_len: float = _player.get_animation("%s/%s" % [TripoFigureRef.LIBRARY_NAME, row["clip"]]).length
	var g_pass: float = float(row["pass"])
	if g_len <= 0.0:
		return [side_best, k_best]
	var start_ground: float = 0.0
	var phase0: float = 0.0
	if started:
		var sd: PackedFloat32Array = (row["start_dist"] as Dictionary).get("dist", PackedFloat32Array())
		start_ground = sd[sd.size() - 1] if sd.size() > 0 else 0.0
		phase0 = float(row["start_handoff"]) / g_len
	var best: float = INF
	for side: String in stops:
		var ground: float = length - float(stops[side]["reach"]) - start_ground
		if ground <= 0.0:
			continue
		var phase: float = phase0 + ground / g_pass
		for loop in range(int(ceil(phase)) + 2):
			for contact: Array in row["contacts"]:
				if String(contact[1]) != side:
					continue
				var c: float = float(loop) + float(contact[0]) / 24.0 / g_len
				if c <= phase0:
					continue
				var k: float = (c - phase0) / (phase - phase0)
				if k < PHASE_K_RANGE.x or k > PHASE_K_RANGE.y or absf(k - 1.0) >= best:
					continue
				best = absf(k - 1.0)
				k_best = k
				side_best = side
	return [side_best, k_best]


## The coat keys of a move: the passage's own per frame (a start or a stop), else the gait's corrective key held (none while standing but the idle's).
func _update_run_coat(dash: bool, walking: bool, stop_t: float = -1.0) -> void:
	if _coat_keys.is_empty():
		return
	var passage: Dictionary = _gait.get("start_morphs", {})
	var frame: float = _start_t * float(_gait.get("start_fps", 24.0))
	var down: float = _crouch_t   ## the kneel's seconds: his own order's, or a low cover's
	if down < 0.0 and _cover_live and _cover.down() > 0.0:
		down = _cover.down() * float(_crouch["len"])
	if down >= 0.0:
		passage = _crouch["morphs"]
		frame = down * float(_crouch["fps"])
	elif stop_t >= 0.0:
		passage = _gait["stops"][_stop_side]["morphs"]
		frame = stop_t * float(_gait["stops"][_stop_side]["fps"])
	for key: String in _coat_keys:
		var v: float = 0.0
		if (_start_t >= 0.0 or stop_t >= 0.0 or down >= 0.0) and passage.has(key):
			var vals: PackedFloat32Array = passage[key]
			var a: int = clampi(int(floor(frame)), 0, vals.size() - 1)
			var b: int = mini(a + 1, vals.size() - 1)
			v = lerpf(vals[a], vals[b], clampf(frame - float(a), 0.0, 1.0))
		elif walking and String(_gait.get("coat", "")) != "":
			v = float(key == String(_gait["coat"]))
		elif key == RUN_COAT_KEY and dash:
			v = 1.0
		elif key == WALK_COAT_KEY and walking and not dash:
			v = 1.0
		elif key == IDLE_COAT_KEY and not walking:
			v = 1.0 - _aim_t * (1.0 - _lowered())   ## a throw's timeline takes it over while it plays (`_update_throw`)
		_set_coat_shape(int(_coat_keys[key]), v)


## One blend shape of the coat, written only when it changes (about thirty keys a frame were written over with what they already held).
func _set_coat_shape(idx: int, value: float) -> void:
	if _coat_shapes[idx] != value:
		_coat_shapes[idx] = value
		_coat.set_blend_shape_value(idx, value)


## Every surface becomes one board-lit material carrying the model's own albedo colour and texture (one per source
## material, shared across surfaces), registered with the board so the light rebuilds reach it.
func _apply_board_light(body: Node) -> void:
	var converted: Dictionary = {}
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in range(m.mesh.get_surface_count()):
			var src: Material = m.get_active_material(s)
			if not converted.has(src):
				var sm := ShaderMaterial.new()
				sm.shader = BoardLook.graded_shader(SHADER_PATH)
				sm.render_priority = FIGURE_PRIORITY
				var std := src as BaseMaterial3D
				if std != null:
					sm.set_shader_parameter("albedo", std.albedo_color)
					if std.albedo_texture != null:
						sm.set_shader_parameter("albedo_tex", std.albedo_texture)
						sm.set_shader_parameter("has_tex", 1.0)
				sm.set_meta(SOURCE_MATERIAL_META, src.resource_name if src != null else "")
				converted[src] = sm
				_materials.append(sm)
				_board.call("register_prop_light_material", sm)
			m.set_surface_override_material(s, converted[src])


## M6 F5 — what a liquid left on the actor, drawn over its board light: `color` (alpha = how much, 0 clears it), `pulse` 1 makes it breathe (a fire).
func set_status_tint(color: Color, pulse: float) -> void:
	for m: ShaderMaterial in _materials:
		m.set_shader_parameter("status_tint", color)
		m.set_shader_parameter("status_pulse", pulse)


## The actor's contact shadow (Director, 2026-11-09, replacing the diamond R3D-WORLD carried over from the 2D actor): a soft black disc flat on the ground under the feet, which the camera
## squashes into a horizontal ellipse in every view. The fade lives in the vertex colours, so it takes no texture and goes through the ground marks' own shader (depth-tested, never
## writing depth, not drawn behind a glass pane). The actor is also handed the board for its dev-vision draws.
func _build_contact_shadow(actor: Node) -> void:
	if actor == null:
		return
	_contact_shadow = contact_shadow_node()
	add_child(_contact_shadow)
	if actor.has_method("set_board3d"):
		actor.call("set_board3d", _board)


## The contact shadow as a node of its own, the same disc for every actor and (HERITAGE, 2026-11-11, Director: "a mesma
## sombrinha genérica que está embaixo dos atores") for a floating pickup, which scales it.
static func contact_shadow_node() -> MeshInstance3D:
	if _shadow_mesh == null:
		_shadow_mesh = _contact_shadow_mesh()
		_shadow_material = ShaderMaterial.new()
		_shadow_material.shader = load(SHADOW_SHADER)
	var node := MeshInstance3D.new()
	node.name = "ContactShadow"
	node.mesh = _shadow_mesh
	node.material_override = _shadow_material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


var _contact_shadow: MeshInstance3D = null
static var _shadow_mesh: ArrayMesh = null           ## the one disc every contact shadow draws, and its material
static var _shadow_material: ShaderMaterial = null


static func _contact_shadow_mesh() -> ArrayMesh:
	var verts := PackedVector3Array([Vector3(0.0, SHADOW_LIFT, 0.0)])
	var cols := PackedColorArray([Color(0.0, 0.0, 0.0, CONTACT_SHADOW_OPACITY)])
	var indices := PackedInt32Array()
	var n: int = CONTACT_SHADOW_SEGMENTS
	for r: int in range(CONTACT_SHADOW_RINGS.size()):
		var ring: Array = CONTACT_SHADOW_RINGS[r]
		var radius: float = CONTACT_SHADOW_RADIUS * float(ring[0])
		for s: int in range(n):
			var a: float = TAU * float(s) / float(n)
			verts.append(Vector3(cos(a) * radius, SHADOW_LIFT, sin(a) * radius))
			cols.append(Color(0.0, 0.0, 0.0, CONTACT_SHADOW_OPACITY * float(ring[1])))
			var next: int = (s + 1) % n
			var here: int = 1 + r * n
			if r == 0:
				indices.append_array(PackedInt32Array([0, here + s, here + next]))
			else:
				var inner: int = here - n
				indices.append_array(PackedInt32Array([inner + s, here + s, here + next, inner + s, here + next, inner + next]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A body folding over itself (a blow's reaction, the fall) covers its own parts by more than `depth_bias`, and the reveal would
## stripe them in the open: it is off while a one-shot plays (seen on the club take, 2026-12-13).
var _reveal_muted: bool = false


func _mute_reveal(muted: bool) -> void:
	if muted != _reveal_muted:
		_reveal_muted = muted
		_apply_reveal()


## Where the cut-away already shows him there is no silhouette: one or the other, never both (Director, 2026-12-30). The board is asked again
## when he has moved or what it shows has changed.
const CUT_POINTS_GU: Array[float] = [0.15, 0.45, 0.75, 1.05]   ## up his middle, over the two levels of wall the cut-away always leaves
var _in_cut: bool = false
var _cut_asked: Array = []


func _update_cut() -> void:
	if not reveal_behind_walls:
		return
	var asked: Array = [position.snappedf(0.1), _board.get("cut_serial")]
	if asked == _cut_asked:
		return
	_cut_asked = asked
	var points := PackedVector3Array()
	for height: float in CUT_POINTS_GU:
		points.append(position + Vector3.UP * height)
	var shown: bool = _board.call("cut_shows", points)
	if shown != _in_cut:
		_in_cut = shown
		_apply_reveal()


func _apply_reveal() -> void:
	if reveal_behind_walls and _silhouette == null:
		_silhouette = ShaderMaterial.new()
		_silhouette.shader = load(SILHOUETTE_SHADER_PATH)
		_silhouette.render_priority = SILHOUETTE_PRIORITY
		_silhouette.set_shader_parameter("phase", silhouette_phase)
		_apply_reveal_palette()
	for m: ShaderMaterial in _materials:
		m.next_pass = _silhouette if reveal_behind_walls and not _reveal_muted and not _in_cut else null


func _apply_reveal_palette() -> void:
	if _silhouette == null:
		return
	var palette: Dictionary = REVEAL_PALETTES.get(reveal_faction, {})
	for key: String in ["stripe_a", "stripe_b", "outline_color"]:
		if palette.has(key):
			_silhouette.set_shader_parameter(key, palette[key])


func _exit_tree() -> void:
	## Only if this mesh still owns the sprite: on a reload the NEW board's figure has already hidden it.
	if is_instance_valid(_source) and _source.has_meta("figure3d") and _source.get_meta("figure3d") == self:
		var actor: Node = _source.get_parent()
		if actor != null and actor.has_method("set_board3d"):
			actor.call("set_board3d", null)
	if is_instance_valid(_board):
		for m in _materials:
			_board.call("unregister_prop_light_material", m)
