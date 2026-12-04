"""launcher_draw.py — a grenade launcher's DRAW from beside the waist (2026-11-27; MOVEMENT §11.6, the H3 launchers).

The Director: "Grenade launchers não cabem na lapela, então o draw vai ser diferente: a mão esquerda afasta levemente a parte de baixo da
saia esquerda para fora, proximo da coxa, abrindo um espaço ao lado da cintura. A mão direita mergulha para baixo e pra esquerda, até chegar
próxima ao bolso esquerdo da frente. A arma se manifesta nessa posição, apontada pra baixo e a mão direita segurando no cabo/gatilho levanta e
apruma o launcher até a posição do hip, enquanto a mão esquerda soltou a saia e segue pra apoiar a parte da frente no hip. Pra guardar volta
ao contrário." No aimed stage: the timeline ENDS at the hip (the game reads only the `hip` marker, `AimSequence.marker_weight`).

INPUT: a launcher timeline whose `hip` stop is the hold (`HIP_cand_<nn>.blend`: `family_lab.py seq` on the shotgun timeline, then
`long_gun_pose.py hip` and, for a vertical fore-grip, `pump_grip ... foregrip`). Everything between the idle (frame 1) and the hip is
REBUILT, everything after the hip dropped (no aim):

  stop    what (frame)
  idle    1, as it was
  skirt   the left hand at the lower edge of the coat's left skirt, beside the thigh; the right hand starts to cross
  open    the left hand has pushed the skirt OUT (a gap beside the waist); the right hand has dived down and left, by the left front pocket
  appear  the launcher shows there, in the right hand on its grip, pointing DOWN (the gun is hidden before)
  lift    the right hand raises and turns it; the left hand has let the skirt go and comes forward
  join    the gun nearly level, the left hand just under its front
  hip     the hold, as it was

Each stop: the trunk at an eased share of the way from the idle to the hip (with a lean down and left while the right hand reaches the
pocket); the arms solved to targets (`family_lab._reach`, the elbow's plane kept); the right hand's fingers the hip's from `appear`.
Targets are in the FIGURE's frame measured from its own bones (the hip joint, the hip height H), so the same numbers serve both figures.
The gun RIDES THE RIGHTHAND bone (as the pistol: the left hand opens the coat), at its hip grip from `appear` on, so it never swims.
Coat: the inherited lapel-draw keys (`DrawFix_*`, `LongDrawFix_*`) go, an EMPTY `LauncherDrawFix_f<NN>` is made at each stop for the
Director to sculpt the skirt (`docs/pipelines/timeline_coat_keys.md`).

  blender -b --python launcher_draw.py -- build <HIP timeline .blend> <out .blend> [stops: skirt,open,appear,lift,join frames; 5,9,11,15,19]
  blender -b --python launcher_draw.py -- zero_moves <timeline> <out .blend>   (the fingers' moves cleared after the idle)
  blender -b --python launcher_draw.py -- flow <timeline> <out .blend>        (lift and join passed through, not stopped at)
  blender -b --python launcher_draw.py -- relax <timeline> <out .blend> [frame; the `skirt` marker]   (both hands at the rig's rest)
  blender -b --python launcher_draw.py -- transfer <finished launcher timeline> <HIP timeline .blend> <out .blend>
  blender -b --python launcher_draw.py -- other_figure <his finished launcher timeline> <her timeline holding her idle> <out .blend>
      (the other figure's draw from a finished one: `other_figure`'s docstring)
  blender -b --python launcher_draw.py -- other_figure <his> <hers> <out .blend> <hand bone> <coat key prefix> <markers, comma>
      the same for a timeline whose model rides another hand, with other coat keys and markers (the clubs: LeftHand LongDrawFix idle)
"""
import bpy, sys, os, math, json
from mathutils import Matrix, Vector, Quaternion

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import family_lab as FL
import long_gun_pose as LGP

P = FL.PREFIX
FINGERS = LGP.FINGERS
TRUNK = ("Spine", "Spine1", "Spine2")

# Targets in units of the hip height H, in the figure's frame: fwd (the way it faces), left, up; from the LEFT hip joint (LeftUpLeg's head).
# The Director's sketch (2026-11-27, after the first candidate: "os braços ficaram todos tortos ... a ideia é mais simples"): the LEFT hand
# takes the coat's FRONT edge at the thigh and draws it out to the side, opening the front; the RIGHT hand crosses to the FRONT of the left
# thigh, where the coat was, and the gun starts there pointing down, in the room there is, as if drawn from under the coat. Both hands keep
# the idle's turn (the first candidate's turned wrists bent the arms); the targets sit high on the thigh, since the Agent's arms are short
# (measured: the front of the thigh 0.10 H below the hip joint is 109-115 % of the right arm); the gun is turned about its own barrel so the right hand needs the
# least turn from its idle.
SKIRT_AT = (0.11, 0.07, -0.06)     # the left hand at the coat's front edge, over the left thigh
OPEN_AT = (0.07, 0.19, -0.05)      # the edge drawn out to the side
POCKET_AT = (0.15, 0.02, -0.02)    # the right hand's palm in front of the left thigh
LEAN_DEG = (6.0, 0.0)              # a slight bow while the right hand reaches (no side lean: the first candidate's 6 deg went with the twisted arms)
ARC_FWD, ARC_UP = 0.80, 0.30      # the lift's curve: its control point ahead of and above the middle of pocket -> hip (units of H)
REACH_CAP = 0.95                   # a hand target is taken no further than this share of the arm
LEVEL_EARLY = 1.0                  # the turn to level against the carry (t ** this; 1.0 measured best, 2026-11-27: 0-17 cut triangles a frame from 13 to 21)
TRUNK_SHARE = {"skirt": 0.0, "open": 0.05, "appear": 0.1, "lift": 0.5, "join": 0.85}


def fail(msg):
    print(f"[launcher_draw] ERROR: {msg}")
    sys.exit(1)


def _frame(arm):
    """The figure's frame in WORLD space: (fwd, left, up) unit vectors, the left hip joint, the hip height H."""
    pb = arm.pose.bones
    mw = arm.matrix_world
    hips = mw @ pb[P + "Hips"].head
    lhip, rhip = mw @ pb[P + "LeftUpLeg"].head, mw @ pb[P + "RightUpLeg"].head
    up = Vector((0.0, 0.0, 1.0))
    left = (lhip - rhip)
    left.z = 0.0
    left.normalize()
    fwd = up.cross(left).normalized() * -1.0         # left x up = back, so fwd = up x left reversed... checked below against the toes
    toe = mw @ pb[P + "LeftToeBase"].head if (P + "LeftToeBase") in pb else None
    if toe is not None and (toe - lhip).dot(fwd) < 0.0:
        fwd = -fwd
    floor = min((mw @ pb[P + s + "Foot"].head).z for s in ("Left", "Right"))
    return fwd, left, up, lhip, hips.z - floor


def _at(fr, off):
    fwd, left, up, lhip, H = fr
    return lhip + fwd * (off[0] * H) + left * (off[1] * H) + up * (off[2] * H)


def _drop(fc, pred):
    """Remove the keyframes whose frame `pred` accepts (by index, last first: a removed point invalidates the others' references)."""
    for i in range(len(fc.keyframe_points) - 1, -1, -1):
        if pred(round(fc.keyframe_points[i].co[0])):
            fc.keyframe_points.remove(fc.keyframe_points[i])


def _slerp_pose(arm, a, b, t, names):
    for n in names:
        qa, qb = a[n], b[n]
        if qa.dot(qb) < 0.0:
            qb = -qb
        arm.pose.bones[n].rotation_quaternion = qa.slerp(qb, t)


def build(src, out, stops=(5, 9, 11, 15, 19)):
    if os.path.exists(out) or os.path.realpath(out) == os.path.realpath(src):
        fail(f"{out} exists or is the input: a timeline is never written over")
    sc, arm, gun = LGP._open(src)
    markers = {m.name: m.frame for m in sc.timeline_markers}
    if "hip" not in markers or "idle" not in markers:
        fail("the timeline needs its idle and hip markers")
    f_idle, f_hip = markers["idle"], markers["hip"]
    names_st = ("skirt", "open", "appear", "lift", "join")
    S = dict(zip(names_st, stops))
    if not (f_idle < S["skirt"] < S["open"] < S["appear"] < S["lift"] < S["join"] < f_hip):
        fail(f"stops {S} must lie in order between the idle {f_idle} and the hip {f_hip}")
    pb = arm.pose.bones
    names = [b.name for b in pb]
    mw = arm.matrix_world
    to_a = mw.inverted()

    def pose_at(f):
        sc.frame_set(f)
        bpy.context.view_layer.update()
        return {n: pb[n].rotation_quaternion.copy() for n in names}, pb[P + "Hips"].location.copy()

    idle, hips_idle = pose_at(f_idle)
    hip, hips_hip = pose_at(f_hip)
    G_hip = gun.matrix_world.copy()
    RH_hip = mw @ pb[P + "RightHand"].matrix
    LH_hip = mw @ pb[P + "LeftHand"].matrix
    grip_r = RH_hip.inverted() @ G_hip                     # the gun in the right hand at the hip: kept from `appear` on
    left_on = G_hip.inverted() @ LH_hip                    # the left hand against the gun at the hip
    sc.frame_set(f_idle)
    bpy.context.view_layer.update()
    fr = _frame(arm)
    fwd, left, up, lhip, H = fr
    print(f"[launcher_draw] {os.path.basename(src)}: idle {f_idle}, hip {f_hip}, H {H:.3f}; stops {S}")

    # drop every key after the idle (the scaffold's lapel draw, the aim) except the hip's; the hip becomes the end
    ad = arm.animation_data
    for fc in FL._curves(ad):
        _drop(fc, lambda f: f_idle < f != f_hip)
    for fc in FL._curves(gun.animation_data):
        _drop(fc, lambda f: f > f_hip)
    for m in [m for m in sc.timeline_markers if m.name not in ("idle", "hip")]:
        sc.timeline_markers.remove(m)
    sc.frame_end = f_hip

    fingers_r = [n for n in names if n.startswith(P + "RightHand") and any(x in n for x in FINGERS)]
    arms_b = [P + n for n in LGP.ARMS]
    trunk_b = [P + n for n in TRUNK]

    # the gun's world place at appear / lift / join: pointing DOWN by the pocket, eased up to the hip's along an arc
    sc.frame_set(f_hip)
    bpy.context.view_layer.update()
    q_hip = G_hip.to_quaternion()
    scale_g = G_hip.to_scale()
    # the model's barrel axis in its own coordinates is not +X: measure it from the hip, where the barrel lies along the figure's fwd
    gx = G_hip.to_3x3().normalized()
    axes = [gx @ Vector(v) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1), (-1, 0, 0), (0, -1, 0), (0, 0, -1))]
    barrel_local = [Vector(v) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1), (-1, 0, 0), (0, -1, 0), (0, 0, -1))][max(range(6), key=lambda i: axes[i].dot(fwd))]
    barrel_w = gx @ barrel_local
    down_dir = (-up + fwd * 0.25).normalized()                     # barrel down, a little forward
    q_down0 = barrel_w.rotation_difference(down_dir) @ q_hip
    sc.frame_set(f_idle)
    bpy.context.view_layer.update()
    rh_idle_q = (mw @ pb[P + "RightHand"].matrix).to_quaternion()
    lh_idle_q = (mw @ pb[P + "LeftHand"].matrix).to_quaternion()
    q_grip = grip_r.to_quaternion()
    yaw = min(range(0, 360, 5), key=lambda d: ((Quaternion(down_dir, math.radians(d)) @ q_down0) @ q_grip.inverted()).rotation_difference(rh_idle_q).angle)
    q_down = Quaternion(down_dir, math.radians(yaw)) @ q_down0
    print(f"[launcher_draw] the gun turned {yaw} deg about its barrel at `appear`: the right hand "
          f"{math.degrees((q_down @ q_grip.inverted()).rotation_difference(rh_idle_q).angle):.0f} deg from its idle turn")
    sc.frame_set(f_hip)
    bpy.context.view_layer.update()
    palm_r_in_hand = pb[P + "RightHand"].matrix.inverted() @ ((pb[P + "RightHand"].head + pb[P + "RightHandMiddle1"].head) * 0.5)
    pocket = _at(fr, POCKET_AT)
    R_down = q_down.to_matrix().to_4x4()
    # the gun placed so the right PALM lands on the pocket point (a gun at the origin first, then moved by what is left)
    Gtmp = R_down @ Matrix.Diagonal(scale_g.to_4d())
    palm_tmp = (Gtmp @ grip_r.inverted()) @ palm_r_in_hand
    G_app = Matrix.Translation(pocket - palm_tmp) @ Gtmp

    def gun_at(t):
        """The gun between appear (0) and the hip (1). Measured on the first candidate: a straight path from the left side to the right
        hip runs the gun through the coat, the belt and the trousers. So it goes along a quadratic curve whose control point is AHEAD of
        both ends (`ARC_FWD`, `ARC_UP`): first forward, away from the body, then across to the hip; and it levels out early (the turn
        runs on t ** `LEVEL_EARLY`), so the barrel is not still pointing down while it crosses the legs."""
        e = FL._ease(t)
        q = q_down.slerp(q_hip if q_down.dot(q_hip) >= 0 else -q_hip, FL._ease(t ** LEVEL_EARLY))
        p0, p1 = G_app.to_translation(), G_hip.to_translation()
        c = (p0 + p1) * 0.5 + fwd * (ARC_FWD * H) + up * (ARC_UP * H)
        p = p0 * (1 - e) ** 2 + c * (2 * e * (1 - e)) + p1 * e ** 2
        return Matrix.Translation(p) @ q.to_matrix().to_4x4() @ Matrix.Diagonal(scale_g.to_4d())

    t_of = {"appear": 0.0, "lift": (S["lift"] - S["appear"]) / (f_hip - S["appear"]), "join": (S["join"] - S["appear"]) / (f_hip - S["appear"])}

    def key_pose(f, base_t, lean, lh_w, rh_w, fingers_from_hip):
        sc.frame_set(f)
        _slerp_pose(arm, idle, hip, base_t, names)
        pb[P + "Hips"].location = hips_idle.lerp(hips_hip, base_t)
        if lean:
            fw, sd = lean
            axis_side = (to_a.to_3x3() @ fwd).normalized()      # a lean to the left turns about the forward axis
            axis_fwd = (to_a.to_3x3() @ left).normalized()      # a bow forward turns about the left axis
            for n in trunk_b:
                b = pb[n]
                rot = Quaternion(axis_fwd, math.radians(fw / 3.0)) @ Quaternion(axis_side, math.radians(-sd / 3.0))
                M = b.matrix.copy()
                b.matrix = Matrix.Translation(M.to_translation()) @ (rot.to_matrix().to_4x4() @ M.to_3x3().to_4x4())
                bpy.context.view_layer.update()
        bpy.context.view_layer.update()
        miss = {}
        for side, W in (("Left", lh_w), ("Right", rh_w)):
            if W is not None:
                m, share = FL._reach(arm, side, to_a @ W)
                miss[side] = f"{m:.2f} cm at {share * 100:.0f} %"
        if fingers_from_hip:
            for n in fingers_r:
                pb[n].rotation_quaternion = hip[n]
        bpy.context.view_layer.update()
        for b in pb:
            prev = idle[b.name]
            if b.rotation_quaternion.dot(prev) < 0.0:
                b.rotation_quaternion = -b.rotation_quaternion
            b.keyframe_insert("rotation_quaternion", frame=f)
        pb[P + "Hips"].keyframe_insert("location", frame=f)
        print(f"[launcher_draw] {f}: trunk {base_t:.2f}, lean {lean or '-'}; {miss}")

    def hand_at(point, palm_side, turn_q):
        """A hand bone matrix (world) whose palm centre lands on `point`, turned `turn_q` (world)."""
        hb = pb[P + palm_side + "Hand"]
        pin = hb.matrix.inverted() @ ((hb.head + pb[P + palm_side + "HandMiddle1"].head) * 0.5)
        R_a = mw.to_quaternion().inverted() @ turn_q                     # the turn in armature space
        t_a = (to_a @ point) - (R_a.to_matrix() @ pin)
        return mw @ (Matrix.Translation(t_a) @ R_a.to_matrix().to_4x4())

    q_skirt = lh_idle_q
    sc.frame_set(f_idle)
    bpy.context.view_layer.update()
    rh_idle = mw @ pb[P + "RightHand"].matrix
    rh_cross = Matrix.Translation(rh_idle.to_translation().lerp(pocket, 0.35)) @ rh_idle.to_quaternion().to_matrix().to_4x4()

    key_pose(S["skirt"], TRUNK_SHARE["skirt"], None, hand_at(_at(fr, SKIRT_AT), "Left", q_skirt), rh_cross, False)
    RH_app = G_app @ grip_r.inverted()
    key_pose(S["open"], TRUNK_SHARE["open"], LEAN_DEG, hand_at(_at(fr, OPEN_AT), "Left", q_skirt),
             Matrix.Translation(RH_app.to_translation() + up * 0.03 * H) @ RH_app.to_quaternion().to_matrix().to_4x4(), True)
    key_pose(S["appear"], TRUNK_SHARE["appear"], LEAN_DEG, hand_at(_at(fr, OPEN_AT), "Left", q_skirt), RH_app, True)
    G_l, G_j = gun_at(t_of["lift"]), gun_at(t_of["join"])
    LH_join = G_j @ left_on
    LH_join = Matrix.Translation(LH_join.to_translation() - up * 0.05 * H) @ LH_join.to_quaternion().to_matrix().to_4x4()
    lh_lift_p = _at(fr, OPEN_AT).lerp(LH_join.to_translation(), 0.45) - left * 0.03 * H
    key_pose(S["lift"], TRUNK_SHARE["lift"], None,
             Matrix.Translation(lh_lift_p) @ q_skirt.slerp(LH_join.to_quaternion(), 0.5).to_matrix().to_4x4(), G_l @ grip_r.inverted(), True)
    # the left hand at `join`: toward its place under the gun's front as far as the arm reaches (`REACH_CAP`); it settles on the gun at the hip
    sc.frame_set(S["join"])
    _slerp_pose(arm, idle, hip, TRUNK_SHARE["join"], names)
    bpy.context.view_layer.update()
    sh = mw @ pb[P + "LeftArm"].head
    L_arm = (pb[P + "LeftArm"].bone.length + pb[P + "LeftForeArm"].bone.length) * mw.to_scale().x
    w = 1.0
    while w > 0.0 and (lh_lift_p.lerp(LH_join.to_translation(), w) - sh).length > REACH_CAP * L_arm:
        w -= 0.05
    LH_j = Matrix.Translation(lh_lift_p.lerp(LH_join.to_translation(), max(w, 0.0))) @ \
        q_skirt.slerp(LH_join.to_quaternion(), 0.5 + 0.5 * max(w, 0.0)).to_matrix().to_4x4()
    print(f"[launcher_draw] {S['join']}: the left hand {max(w, 0.0) * 100:.0f} % of the way to the gun's front (arm capped at {REACH_CAP * 100:.0f} %)")
    key_pose(S["join"], TRUNK_SHARE["join"], None, LH_j, G_j @ grip_r.inverted(), True)

    # the gun: hidden to `appear`, then keyed at every frame where the right hand holds it
    for path in ("hide_viewport", "hide_render"):
        if gun.animation_data and gun.animation_data.action:
            for fc in [fc for fc in FL._curves(gun.animation_data) if fc.data_path == path]:
                _drop(fc, lambda f: True)
    for fc in FL._curves(gun.animation_data):
        _drop(fc, lambda f: f_idle <= f < f_hip)
    gun.hide_viewport = gun.hide_render = True
    for path in ("hide_viewport", "hide_render"):
        gun.keyframe_insert(path, frame=f_idle)
        gun.keyframe_insert(path, frame=S["appear"] - 1)
    # the RIGHT hand carries the gun (Director 2026-11-27: "assim como nas pistolas, é a mão esquerda que levanta o casaco"): the prop rides
    # the RightHand bone at its hip grip, one constant placement from `appear` on; the left hand only helps (the lapel draws' long guns keep
    # the LeftHand). The read-back takes the bone from `lab_bone`, as for the pistol.
    sc.frame_set(f_hip)
    bpy.context.view_layer.update()
    for fc in [fc for fc in FL._curves(gun.animation_data) if fc.data_path in ("location", "rotation_quaternion", "rotation_euler", "scale")]:
        _drop(fc, lambda f: True)
    gun.parent_bone = P + "RightHand"
    gun.matrix_parent_inverse = Matrix.Identity(4)
    gun["lab_bone"] = "RightHand"
    bpy.context.view_layer.update()
    gun.matrix_world = G_hip
    bpy.context.view_layer.update()
    for f in (S["appear"], f_hip):
        gun.hide_viewport = gun.hide_render = False
        for path in ("location", "rotation_quaternion", "scale", "hide_viewport", "hide_render"):
            gun.keyframe_insert(path, frame=f)
    for fc in FL._curves(gun.animation_data):
        if fc.data_path in ("hide_viewport", "hide_render"):
            for k in fc.keyframe_points:
                k.interpolation = "CONSTANT"

    # the coat: the lapel draw's keys go, an empty key per stop
    coat = bpy.data.objects.get("Outfit_Coat")
    if coat is not None and coat.data.shape_keys:
        kb = coat.data.shape_keys.key_blocks
        for k in [k for k in kb if k.name.startswith("DrawFix") or k.name.startswith("LongDrawFix")]:
            coat.shape_key_remove(k)
        frames = [S[n] for n in names_st] + [f_hip]
        for i, f in enumerate(frames):
            k = coat.shape_key_add(name=f"LauncherDrawFix_f{f:02d}", from_mix=False)
            for ff, v in ((frames[i - 1] if i else f_idle, 0.0), (f, 1.0), (frames[i + 1] if i + 1 < len(frames) else None, 0.0)):
                if ff is not None:
                    k.value = v
                    k.keyframe_insert("value", frame=ff)
    for n in names_st:
        sc.timeline_markers.new(n, frame=S[n])
    arm["lab_launcher_draw"] = json.dumps({"src": os.path.basename(src), "stops": S, "skirt": SKIRT_AT, "open": OPEN_AT, "pocket": POCKET_AT,
                                           "lean": LEAN_DEG, "trunk": TRUNK_SHARE})
    relax_hands(sc, arm, S["skirt"])
    zero_finger_moves(sc, arm, f_idle)
    flow_through(sc, arm, gun)
    LGP._save(sc, arm, out)


def relax_hands(sc, arm, frame):
    """THE HANDS RESET at the stop after the idle (the Director, 2026-11-28): the idle's hands arrive turned and curled, and every later
    stop had its fingers fitted against that; so at `frame` both Hand bones and all their fingers go back to the rig's rest (rotation 0,
    location 0: the wrist straight on the forearm, the fingers in the rig's own pose) and are keyed there. From the 19 on; the 20 is kept."""
    sc.frame_set(frame)
    n = 0
    for b in arm.pose.bones:
        short = b.name[len(P):] if b.name.startswith(P) else b.name
        if short in ("LeftHand", "RightHand") or (short.startswith(("LeftHand", "RightHand")) and any(x in short for x in FINGERS)):
            b.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))
            b.location = Vector((0.0, 0.0, 0.0))
            b.keyframe_insert("rotation_quaternion", frame=frame)
            b.keyframe_insert("location", frame=frame)
            n += 1
    bpy.context.view_layer.update()
    print(f"[launcher_draw] frame {frame}: {n} hand and finger bones at the rig's rest")


def zero_finger_moves(sc, arm, after):
    """THE FINGERS ONLY TURN after the idle (the Director's convention, 2026-11-28): the idle clip carries a small MOVE on the finger
    bones (1 mm to 1.4 cm), right for the idle itself, but the game reads rotations only (the Hips' location aside), so a moved finger
    shows one way in Blender and another in the game. Every armature key after `after` gets location 0 on both hands' fingers;
    rotations untouched. From the 19 on; the 20 is kept."""
    frames = sorted({round(k.co[0]) for fc in FL._curves(arm.animation_data) for k in fc.keyframe_points if round(k.co[0]) > after})
    fingers = [b for b in arm.pose.bones if b.name[len(P):].startswith(("LeftHand", "RightHand")) and any(x in b.name for x in FINGERS)]
    # the idle keeps its moves: they had no key of their own there (held back from the next key), so they get one before the rest clears
    sc.frame_set(after)
    for b in fingers:
        b.keyframe_insert("location", frame=after)
    for f in frames:
        sc.frame_set(f)
        for b in fingers:
            b.location = Vector((0.0, 0.0, 0.0))
            b.keyframe_insert("location", frame=f)
    print(f"[launcher_draw] {len(fingers)} finger bones at location 0 on frames {frames}")


def zero_moves(src, out):
    if os.path.exists(out) or os.path.realpath(out) == os.path.realpath(src):
        fail(f"{out} exists or is the input: a timeline is never written over")
    sc, arm, gun = _open_any(src)
    zero_finger_moves(sc, arm, {m.name: m.frame for m in sc.timeline_markers}["idle"])
    LGP._save(sc, arm, out)


FLOW_STOPS = ("lift", "join")


def flow_through(sc, arm, gun, names=FLOW_STOPS):
    """THE LAST STOPS FLOW (the Director, 2026-11-29: "o movimento das duas ultimas paradas ficou meio clunky"): AUTO_CLAMPED handles
    bring every channel to rest at every key, so the arm all but stopped at lift and join (the right hand at 0.9 cm/frame against 3-8)
    and the gun stepped back after each. At those stops the body's and the gun's Bezier keys get AUTO handles: the same poses, passed
    through instead of stopped at. From the 19 on; the 20 is kept."""
    mk = {m.name: m.frame for m in sc.timeline_markers}
    at = {mk[n] for n in names if n in mk}
    n = 0
    for ob in (arm, gun):
        if ob is None or not ob.animation_data:
            continue
        for fc in FL._curves(ob.animation_data):
            for k in fc.keyframe_points:
                if round(k.co[0]) in at and k.interpolation == "BEZIER":
                    k.handle_left_type = k.handle_right_type = "AUTO"
                    n += 1
            fc.update()
    print(f"[launcher_draw] {n} keys pass through frames {sorted(at)}")


def flow(src, out):
    if os.path.exists(out) or os.path.realpath(out) == os.path.realpath(src):
        fail(f"{out} exists or is the input: a timeline is never written over")
    sc, arm, gun = _open_any(src)
    flow_through(sc, arm, gun)
    LGP._save(sc, arm, out)


def relax(src, out, frame=None):
    if os.path.exists(out) or os.path.realpath(out) == os.path.realpath(src):
        fail(f"{out} exists or is the input: a timeline is never written over")
    sc, arm, gun = _open_any(src)
    mk = {m.name: m.frame for m in sc.timeline_markers}
    relax_hands(sc, arm, frame if frame is not None else mk["skirt"])
    LGP._save(sc, arm, out)


def _open_any(path):
    """open a launcher timeline whatever hand its gun rides"""
    bpy.ops.wm.open_mainfile(filepath=path)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    gun = next((o for o in bpy.data.objects if o.name.startswith("PROP_") and o.type == "MESH"), None)
    if arm.mode != "OBJECT":
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.mode_set(mode="OBJECT")
    return bpy.context.scene, arm, gun


def transfer(ref, src, out):
    """ANOTHER LAUNCHER FROM A FINISHED ONE (2026-11-27: the Director finished the 20 by hand). `build` the launcher `src` (its own hip)
    as usual, then lay the REFERENCE timeline's body over every stop before the hip (each bone's rotation, the hips' location; the hip
    stays the launcher's own, whose grip he finishes) and copy the reference coat's `LauncherDrawFix_*` sculpt (the same coat mesh, as
    offsets from its Basis). The gun keeps its own hip grip, turned in the hand at each reference gun key as the reference turns against ITS hip grip."""
    bpy.ops.wm.open_mainfile(filepath=ref)
    sc = bpy.context.scene
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    mk = {m.name: m.frame for m in sc.timeline_markers}
    stops = sorted({round(k.co[0]) for fc in FL._curves(arm.animation_data) for k in fc.keyframe_points if mk["idle"] < round(k.co[0]) < mk["hip"]})
    poses = {}
    for f in stops:
        sc.frame_set(f)
        poses[f] = ({b.name: b.rotation_quaternion.copy() for b in arm.pose.bones}, {b.name: b.location.copy() for b in arm.pose.bones})
    gun = next(o for o in bpy.data.objects if o.name.startswith("PROP_"))
    if gun.parent_bone != P + "RightHand":
        fail("the reference's gun does not ride the RightHand")
    gun_keys = sorted({round(k.co[0]) for fc in FL._curves(gun.animation_data) if fc.data_path in ("location", "rotation_quaternion")
                       for k in fc.keyframe_points})
    sc.frame_set(mk["hip"])
    ref_hip_inv = gun.matrix_basis.inverted()
    turns = {}                                            # the gun's turn IN THE HAND at each of its keys, against its hip grip
    for f in gun_keys:
        sc.frame_set(f)
        turns[f] = gun.matrix_basis @ ref_hip_inv
    coat = bpy.data.objects.get("Outfit_Coat")
    sculpt, curves = {}, {}
    if coat is not None and coat.data.shape_keys:
        kb = coat.data.shape_keys.key_blocks
        base = [v.co.copy() for v in kb[0].data]
        for k in kb:
            if k.name.startswith("LauncherDrawFix"):
                sculpt[k.name] = [k.data[i].co - base[i] for i in range(len(base))]
        # and WHEN each key plays, as he keyed it (2026-11-27: the f09 opening holds at 100 % to the next stop, while the gun leaves)
        for fc in FL._curves(coat.data.shape_keys.animation_data):
            if "LauncherDrawFix" in fc.data_path:
                curves[fc.data_path] = [(tuple(k.co), tuple(k.handle_left), tuple(k.handle_right), k.interpolation,
                                         k.handle_left_type, k.handle_right_type) for k in fc.keyframe_points]
    names = [n for n in ("skirt", "open", "appear", "lift", "join")]
    build(src, out, tuple(mk[n] for n in names))
    bpy.ops.wm.open_mainfile(filepath=out)
    sc = bpy.context.scene
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for f in stops:
        sc.frame_set(f)
        rot, loc = poses[f]
        for b in arm.pose.bones:
            if b.name in rot:
                b.rotation_quaternion = rot[b.name]
                b.location = loc[b.name]
                b.keyframe_insert("rotation_quaternion", frame=f)
                b.keyframe_insert("location", frame=f)
    gun = next(o for o in bpy.data.objects if o.name.startswith("PROP_"))
    sc.frame_set(mk["hip"])
    own_hip = gun.matrix_basis.copy()
    for f, D in turns.items():
        sc.frame_set(f)
        gun.matrix_basis = D @ own_hip
        gun.keyframe_insert("location", frame=f)
        gun.keyframe_insert("rotation_quaternion", frame=f)
    coat = bpy.data.objects.get("Outfit_Coat")
    if sculpt and coat is not None:
        kb = coat.data.shape_keys.key_blocks
        if len(kb[0].data) != len(next(iter(sculpt.values()))):
            fail("the reference coat and this one differ in vertex count: the sculpt does not carry")
        for name, d in sculpt.items():
            if name not in kb:
                print(f"[launcher_draw] {name}: no such key here (the stops differ), skipped")
                continue
            for i, v in enumerate(kb[0].data):
                kb[name].data[i].co = v.co + d[i]
        for fc in FL._curves(coat.data.shape_keys.animation_data):
            if fc.data_path in curves:
                _drop(fc, lambda f: True)
                for co, hl, hr, it, hlt, hrt in curves[fc.data_path]:
                    k = fc.keyframe_points.insert(co[0], co[1])
                    k.interpolation, k.handle_left_type, k.handle_right_type = it, hlt, hrt
                    k.handle_left, k.handle_right = hl, hr
    relax_hands(sc, arm, mk["skirt"])
    zero_finger_moves(sc, arm, mk["idle"])
    flow_through(sc, arm, gun)
    arm["lab_launcher_draw_ref"] = os.path.basename(ref)
    print(f"[launcher_draw] {os.path.basename(out)}: the body of {os.path.basename(ref)} at {stops}, {len(sculpt)} coat keys copied, the gun's turn in the hand at {sorted(turns)}")
    LGP._save(sc, arm, out + ".tmp.blend")
    os.replace(out + ".tmp.blend", out)


def _short(n):
    return n[len(P):] if n.startswith(P) else n


def _hand_set(names, side):
    """the Hand bone of `side` and its fingers"""
    return [n for n in names if _short(n) == side + "Hand" or (_short(n).startswith(side + "Hand") and any(x in n for x in FINGERS))]


def _at_rest(q):
    return max(abs(q.x), abs(q.y), abs(q.z)) < 1e-5


def _rest_q(arm):
    """each bone's turn at the rig's rest, armature space"""
    return {b.name: b.matrix_local.to_quaternion().normalized() for b in arm.data.bones}


def _rest_frame(arm):
    """`_frame` at the REST pose, where the coat's Basis is bound: (fwd, left, up), the left hip joint, the hip height"""
    bl = arm.data.bones
    mw = arm.matrix_world
    lhip, rhip = mw @ bl[P + "LeftUpLeg"].head_local, mw @ bl[P + "RightUpLeg"].head_local
    up = Vector((0.0, 0.0, 1.0))
    left = lhip - rhip
    left.z = 0.0
    left.normalize()
    fwd = up.cross(left).normalized() * -1.0
    if (mw @ bl[P + "LeftToeBase"].head_local - lhip).dot(fwd) < 0.0:
        fwd = -fwd
    floor = min((mw @ bl[P + s + "Foot"].head_local).z for s in ("Left", "Right"))
    return fwd, left, up, lhip, (mw @ bl[P + "Hips"].head_local).z - floor


def _in_units(fr, p):
    """a world point in a figure's frame, in units of its hip height (`_at` reversed)"""
    fwd, left, up, o, H = fr
    d = p - o
    return Vector((d.dot(fwd), d.dot(left), d.dot(up))) / H


def _bary(p, a, b, c):
    """the barycentric weights of `p` (on the triangle) against its corners"""
    v0, v1, v2 = b - a, c - a, p - a
    d00, d01, d11, d20, d21 = v0.dot(v0), v0.dot(v1), v1.dot(v1), v2.dot(v0), v2.dot(v1)
    den = d00 * d11 - d01 * d01
    if abs(den) < 1e-18:
        return 1.0, 0.0, 0.0
    v = (d11 * d20 - d01 * d21) / den
    w = (d00 * d21 - d01 * d20) / den
    return 1.0 - v - w, v, w


def _relax_side(sc, arm, frame, side):
    """one hand and its fingers keyed at the rig's rest at `frame` (`relax_hands`, one side)"""
    sc.frame_set(frame)
    for n in _hand_set([b.name for b in arm.pose.bones], side):
        b = arm.pose.bones[n]
        b.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))
        b.location = Vector((0.0, 0.0, 0.0))
        b.keyframe_insert("rotation_quaternion", frame=frame)
        b.keyframe_insert("location", frame=frame)


def _read_finished(path, bone="RightHand", need=("idle", "hip"), coat_prefix="LauncherDrawFix"):
    """What `other_figure` takes from a finished launcher timeline (read, never saved): its stops, every bone's turn and the Hips' place at
    each, each hand's turn and palm in the world, the handle types per frame, the gun's place in the world at its keys (read off the keys:
    a hidden object is not re-evaluated) and its visibility, its mesh's name, and the coat's Basis, triangles, launcher keys and their curves."""
    bpy.ops.wm.open_mainfile(filepath=path)
    sc = bpy.context.scene
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    gun = next((o for o in bpy.data.objects if o.name.startswith("PROP_") and o.type == "MESH"), None)
    if gun is None or gun.parent is not arm or gun.parent_bone != P + bone or gun.rotation_mode != "QUATERNION":
        fail(f"{os.path.basename(path)}: no PROP_ riding the {bone} in quaternions")
    if arm.mode != "OBJECT":
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.mode_set(mode="OBJECT")
    mk = {m.name: m.frame for m in sc.timeline_markers}
    if any(n not in mk for n in need):
        fail(f"{os.path.basename(path)}: the timeline needs its {' and '.join(need)} markers")
    f_idle = mk["idle"]
    pb = arm.pose.bones
    keyed = sorted({round(k.co[0]) for fc in FL._curves(arm.animation_data) for k in fc.keyframe_points})
    d = {"figure": arm["lab_figure"], "props": json.loads(arm["lab_props"]), "pose": str(arm.get("lab_pose", "")), "idle": f_idle,
         "markers": sorted((m.frame, m.name) for m in sc.timeline_markers), "range": (sc.frame_start, sc.frame_end),
         "stops": [f for f in keyed if f > f_idle], "rest": _rest_q(arm), "rest_frame": _rest_frame(arm),
         "rot": {}, "hips": {}, "hand": {}, "palm": {}, "handles": {}, "gun": {},
         "lab": {k: str(arm[k]) for k in ("lab_launcher_draw",) if k in arm}}
    for f in [f_idle] + d["stops"]:
        sc.frame_set(f)
        bpy.context.view_layer.update()
        d["rot"][f] = {b.name: b.rotation_quaternion.copy() for b in pb}
        d["hips"][f] = pb[P + "Hips"].location.copy()
        d["hand"][f] = {s: (arm.matrix_world @ pb[P + s + "Hand"].matrix).to_quaternion() for s in ("Left", "Right")}
        d["palm"][f] = {s: FL._palm(arm, s) for s in ("Left", "Right")}
        if f == f_idle:
            d["frame"] = _frame(arm)
    for tag, ob in (("arm", arm), ("gun", gun)):
        hs = {}
        for fc in FL._curves(ob.animation_data):
            for k in fc.keyframe_points:
                if k.interpolation == "BEZIER":
                    hs.setdefault(round(k.co[0]), set()).update((k.handle_left_type, k.handle_right_type))
        d["handles"][tag] = hs
    chans = {(fc.data_path, fc.array_index): fc for fc in FL._curves(gun.animation_data)}
    hand = pb[P + bone]
    tail = Matrix.Translation((0.0, hand.bone.length, 0.0)) @ gun.matrix_parent_inverse
    for f in sorted({round(k.co[0]) for (p, _i), fc in chans.items() if p in ("location", "rotation_quaternion", "scale") for k in fc.keyframe_points}):
        sc.frame_set(f)
        bpy.context.view_layer.update()

        def val(path, n, now):
            return [chans[(path, i)].evaluate(f) if (path, i) in chans else now[i] for i in range(n)]
        basis = Matrix.LocRotScale(Vector(val("location", 3, gun.location)), Quaternion(val("rotation_quaternion", 4, gun.rotation_quaternion)).normalized(),
                                   Vector(val("scale", 3, gun.scale)))
        d["gun"][f] = arm.matrix_world @ hand.matrix @ tail @ basis
        if not gun.hide_viewport and max(abs(x - y) for ra, rb in zip(gun.matrix_world, d["gun"][f]) for x, y in zip(ra, rb)) > 1e-4:
            fail(f"{os.path.basename(path)}: the gun's keys at {f} do not give its place on the {bone}")
    d["vis"] = [(fc.data_path, fc.array_index, [(tuple(k.co), k.interpolation) for k in fc.keyframe_points])
                for fc in FL._curves(gun.animation_data) if fc.data_path.startswith("hide")]
    if any(s.link != "DATA" for s in gun.material_slots):
        fail(f"{os.path.basename(path)}: the gun has a material linked to the OBJECT: carrying it is not built")
    d["gun_name"], d["gun_mesh"], d["gun_node_scale"] = gun.name, gun.data.name, float(gun.get("lab_node_scale", 1.0))
    coat = bpy.data.objects["Outfit_Coat"]
    sk = coat.data.shape_keys
    kb = sk.key_blocks
    M = coat.matrix_world
    d["coat_base"] = [M @ v.co for v in kb[0].data]
    d["coat_tris"] = [(p.vertices[0], p.vertices[k], p.vertices[k + 1]) for p in coat.data.polygons for k in range(1, len(p.vertices) - 1)]
    keys = [k for k in kb if k.name.startswith(coat_prefix)]
    d["coat_keys"] = [(k.name, [M.to_3x3() @ (k.data[i].co - kb[0].data[i].co) for i in range(len(kb[0].data))]) for k in keys]
    d["coat_curves"] = {}
    for fc in FL._curves(sk.animation_data):
        name = fc.data_path.split('"')[1] if fc.data_path.startswith('key_blocks["') else None
        if name in {k.name for k in keys}:
            d["coat_curves"][name] = [(tuple(k.co), tuple(k.handle_left), tuple(k.handle_right), k.interpolation, k.handle_left_type,
                                       k.handle_right_type) for k in fc.keyframe_points]
    return d


def other_figure(his_path, base_path, out, bone="RightHand", need=("idle", "hip"), coat_prefix="LauncherDrawFix"):
    """THE OTHER FIGURE FROM A FINISHED LAUNCHER DRAW (2026-11-30, the Director: "vamos montar as sequências da female com o grenade launcher,
    tentando aproveitar os ossos e as chaves do casaco do male"). His finished timeline (`his_path`) is put on her; `base_path` is a timeline of
    hers holding her idle on the same frame, her coat and her `lab_*` (`SEQ_draw_shotgun_FEMALE.blend`). Both are read, never saved.
      - HER BODY at each of his stops: his CHANGE from his idle laid on her idle (in_step's recipe), each change turned into her bone's own
        axes: the two Tripo rigs rest with different bone axes (measured 2026-11-30: the right shoulder 54 deg apart, the neck 24, fingers up
        to 28), and a turn copied as it is would move her bone about another axis. Her hands and fingers take HIS pose the same way (not his
        change on hers), so his grip and his hands at the rig's rest are hers.
      - EACH HAND WHERE HIS IS: her palm's centre on his (in units of each figure's hip height, from its left hip joint at the idle), the hand
        turned as his hand's mesh turns, the arm solved for it (`family_lab._reach`, the elbow kept in the plane the copied pose gives it).
        Measured 2026-11-30: the turns alone (carried into her axes) leave her palms 0.4-2.9 cm from his (her shoulders sit 2 cm off, her arms
        are 0.97 of his; without the axes' correction, 2-8 cm), enough to take the gun off the path he cleared of the coat; the solve then turns
        an arm 2-23 deg. A hand he holds at the rig's rest stays there (the 19 / 21's right at `skirt`).
      - THE GUN, his mesh (any edit of his kept), at his place in the world at each of its keys, riding her RightHand; its visibility his.
      - HER COAT: the lapel draw's keys go (and their curves; any launcher key the base had too), each `LauncherDrawFix_f<NN>` of his is made on hers, the sculpt carried by the
        surface: each Basis vertex of hers takes the offset at the nearest point of his Basis, both in units of the hip height at the rest pose
        (one garment fitted to two bodies: her vertices lie a median 0.6 cm, at most 3.5 cm, from his surface), played by his value curves.
      - His handle types at each stop (the 19 / 21 pass through lift and join, the 20 stops), his markers, the finger moves cleared after her
        idle (`zero_finger_moves`).
    Written as a new file, never over one."""
    from mathutils.bvhtree import BVHTree
    if os.path.exists(out) or os.path.realpath(out) in (os.path.realpath(his_path), os.path.realpath(base_path)):
        fail(f"{out} exists or is an input: a timeline is never written over")
    H = _read_finished(his_path, bone, need, coat_prefix)
    prop = H["props"][0]
    f_idle = H["idle"]
    bpy.ops.wm.open_mainfile(filepath=base_path)
    sc = bpy.context.scene
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    bpy.context.view_layer.objects.active = arm
    if arm.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    if arm.get("lab_figure") == H["figure"]:
        fail(f"{os.path.basename(base_path)} is the {H['figure']}'s own: the base is the OTHER figure's")
    if any(b.rotation_mode != "QUATERNION" for b in arm.pose.bones):
        fail(f"{os.path.basename(base_path)}: a bone in an Euler mode (the timeline keys quaternions)")
    mk = {m.name: m.frame for m in sc.timeline_markers}
    if mk.get("idle") != f_idle:
        fail(f"{os.path.basename(base_path)}: her idle is on {mk.get('idle')}, his on {f_idle}")
    pb = arm.pose.bones
    names = [b.name for b in pb]
    if any(n not in H["rest"] for n in names):
        fail(f"the two rigs differ: {[n for n in names if n not in H['rest']][:5]}")
    sc.frame_set(f_idle)
    bpy.context.view_layer.update()
    idle = {n: pb[n].rotation_quaternion.copy() for n in names}
    hips_idle = pb[P + "Hips"].location.copy()
    fr = _frame(arm)
    if any(a.dot(b) < math.cos(math.radians(1.0)) for a, b in zip(fr[:3], H["frame"][:3])):
        fail("the two figures do not face the same way at their idle")
    ratio = fr[4] / H["frame"][4]
    rest = _rest_q(arm)
    C = {n: H["rest"][n].inverted() @ rest[n] for n in names}      # her rest axes seen from his
    hands = {s: _hand_set(names, s) for s in ("Left", "Right")}
    in_hand = set(hands["Left"]) | set(hands["Right"])
    print(f"[launcher_draw] other figure: {os.path.basename(his_path)} ({H['figure']}) on {os.path.basename(base_path)} ({arm['lab_figure']}): "
          f"stops {H['stops']}, hip height {fr[4]:.4f} / his {H['frame'][4]:.4f}")

    # her base stripped: the armature's keys after the idle, her gun, the markers
    for fc in FL._curves(arm.animation_data):
        _drop(fc, lambda f: f > f_idle)
    for o in [o for o in bpy.data.objects if o.name.startswith("PROP_")]:
        bpy.data.objects.remove(o)
    for m in list(sc.timeline_markers):
        sc.timeline_markers.remove(m)
    for f, n in H["markers"]:
        sc.timeline_markers.new(n, frame=f)
    sc.frame_start, sc.frame_end = H["range"]

    # her body at his stops, each hand where his is
    prev = dict(idle)
    report = {}
    rested = []
    for f in H["stops"]:
        sc.frame_set(f)
        for n in names:
            c = C[n]
            if n in in_hand:
                q = c.inverted() @ H["rot"][f][n] @ c
            else:
                q = (c.inverted() @ (H["rot"][f][n] @ H["rot"][f_idle][n].inverted()) @ c) @ idle[n]
            q.normalize()
            pb[n].rotation_quaternion = q
        pb[P + "Hips"].location = hips_idle + (C[P + "Hips"].inverted() @ (H["hips"][f] - H["hips"][f_idle])) * ratio
        bpy.context.view_layer.update()
        for side in ("Left", "Right"):
            if all(_at_rest(H["rot"][f][n]) for n in hands[side]):
                rested.append((f, side))
                continue
            before = {b: pb[P + side + b].rotation_quaternion.copy() for b in ("Arm", "ForeArm")}
            off0 = (FL._palm(arm, side) - _at(fr, _in_units(H["frame"], H["palm"][f][side]))).length
            hb = pb[P + side + "Hand"]
            pin = hb.matrix.inverted() @ ((hb.head + pb[P + side + "HandMiddle1"].head) * 0.5)
            turn = arm.matrix_world.to_quaternion().inverted() @ (H["hand"][f][side] @ C[P + side + "Hand"])
            target = (arm.matrix_world.inverted() @ _at(fr, _in_units(H["frame"], H["palm"][f][side]))) - (turn.to_matrix() @ pin)
            miss, share = FL._reach(arm, side, Matrix.Translation(target) @ turn.to_matrix().to_4x4())
            bent = max(math.degrees(pb[P + side + b].rotation_quaternion.rotation_difference(before[b]).angle) for b in ("Arm", "ForeArm"))
            report[(f, side)] = (off0 * 100.0, miss, share, bent)
        bpy.context.view_layer.update()
        for n in names:
            if pb[n].rotation_quaternion.dot(prev[n]) < 0.0:
                pb[n].rotation_quaternion = -pb[n].rotation_quaternion
            prev[n] = pb[n].rotation_quaternion.copy()
            pb[n].keyframe_insert("rotation_quaternion", frame=f)
        pb[P + "Hips"].keyframe_insert("location", frame=f)
    for (f, side), (off0, miss, share, bent) in sorted(report.items()):
        print(f"[launcher_draw]   {f:2d} {side:5s}: her palm {off0:4.1f} cm from his before the solve; the wrist misses by {miss:.2f} cm at "
              f"{share * 100:.0f} % of the arm; the arm turned {bent:.1f} deg from the copied pose")
    for f, side in rested:
        _relax_side(sc, arm, f, side)
        print(f"[launcher_draw]   {f:2d} {side:5s}: his hand at the rig's rest, hers too")
    zero_finger_moves(sc, arm, f_idle)

    # the gun: his mesh, at his place in the world at each of its keys, riding her RightHand
    with bpy.data.libraries.load(his_path, link=False) as (src, dst):
        dst.meshes = [H["gun_mesh"]]
    gun = bpy.data.objects.new(H["gun_name"], dst.meshes[0])
    arm.users_collection[0].objects.link(gun)
    gun.parent = arm
    gun.parent_type = "BONE"
    gun.parent_bone = P + bone
    gun.matrix_parent_inverse = Matrix.Identity(4)
    gun.rotation_mode = "QUATERNION"
    gun["lab_bone"] = bone
    gun["lab_node_scale"] = H["gun_node_scale"]
    gprev = None
    for f, G in sorted(H["gun"].items()):
        sc.frame_set(f)
        bpy.context.view_layer.update()
        loc, rot, scl = G.decompose()
        gun.matrix_world = Matrix.LocRotScale(_at(fr, _in_units(H["frame"], loc)), rot, scl)
        bpy.context.view_layer.update()
        if gprev is not None and gun.rotation_quaternion.dot(gprev) < 0.0:
            gun.rotation_quaternion = -gun.rotation_quaternion
        gprev = gun.rotation_quaternion.copy()
        for path in ("location", "rotation_quaternion", "scale"):
            gun.keyframe_insert(path, frame=f)
    for path, idx, keys in H["vis"]:
        gun.keyframe_insert(path, frame=keys[0][0][0])
        fc = next(c for c in FL._curves(gun.animation_data) if c.data_path == path and c.array_index == idx)
        fc.keyframe_points.clear()
        fc.keyframe_points.add(len(keys))
        for kp, (co, interp) in zip(fc.keyframe_points, keys):
            kp.co = co
            kp.interpolation = interp
        fc.update()
    print(f"[launcher_draw] the {prop} ({H['gun_mesh']}, his mesh) at his place in the world at {sorted(H['gun'])}, on her {bone}; visibility his")

    # his handle types: a stop he passes through (AUTO handles) she passes through
    for tag, ob in (("arm", arm), ("gun", gun)):
        flows = sorted(f for f, h in H["handles"][tag].items() if h == {"AUTO"})
        for fc in FL._curves(ob.animation_data):
            for k in fc.keyframe_points:
                if round(k.co[0]) in flows and k.interpolation == "BEZIER":
                    k.handle_left_type = k.handle_right_type = "AUTO"
            fc.update()
        print(f"[launcher_draw] {tag}: passes through {flows or 'no stop'}, as his")

    # her coat: the lapel draw's keys out, his launcher keys in, the sculpt carried by the surface, his curves
    coat = bpy.data.objects["Outfit_Coat"]
    sk = coat.data.shape_keys
    for k in [k for k in sk.key_blocks if k.name.startswith(("DrawFix", "LongDrawFix", "LauncherDrawFix"))]:
        coat.shape_key_remove(k)
    live = {k.name for k in sk.key_blocks}
    act = sk.animation_data.action if sk.animation_data else None
    for cb in ([cb for l in act.layers for st in l.strips for cb in st.channelbags] if act is not None else []):
        for fc in [fc for fc in cb.fcurves if fc.data_path.startswith('key_blocks["') and fc.data_path.split('"')[1] not in live]:
            cb.fcurves.remove(fc)
    hrf, srf = H["rest_frame"], _rest_frame(arm)
    rr = srf[4] / hrf[4]
    his_n = [_in_units(hrf, p) for p in H["coat_base"]]
    tree = BVHTree.FromPolygons(his_n, H["coat_tris"])
    Mc = coat.matrix_world
    kb = sk.key_blocks
    maps, dist = [], []
    for v in kb[0].data:
        near, _n, ti, dd = tree.find_nearest(_in_units(srf, Mc @ v.co))
        tri = H["coat_tris"][ti]
        maps.append((tri, _bary(near, *(his_n[j] for j in tri))))
        dist.append(dd * srf[4] * 100.0)
    to_local = Mc.to_3x3().inverted()
    for name, offs in H["coat_keys"]:
        k = coat.shape_key_add(name=name, from_mix=False)
        moved, top, far = 0, 0.0, 0.0
        for i, ((i0, i1, i2), (u, v, w)) in enumerate(maps):
            o = (offs[i0] * u + offs[i1] * v + offs[i2] * w) * rr
            k.data[i].co = kb[0].data[i].co + to_local @ o
            if o.length > 1e-5:
                moved += 1
                top = max(top, o.length)
                far = max(far, dist[i])
        mine = sum(1 for d in offs if d.length > 1e-5)
        print(f"[launcher_draw] coat {name}: his {mine} vertices moved, hers {moved}, the largest move {top * 100:.2f} cm"
              + (f"; her moved vertices lie at most {far:.2f} cm from his surface" if moved else ""))
    for name, pts in H["coat_curves"].items():
        kbk = kb[name]
        kbk.value = pts[0][0][1]
        kbk.keyframe_insert("value", frame=pts[0][0][0])
        fc = next(c for c in FL._curves(sk.animation_data) if c.data_path == f'key_blocks["{name}"].value')
        _drop(fc, lambda f: True)
        for co, hl, hr, it, hlt, hrt in pts:
            kp = fc.keyframe_points.insert(co[0], co[1])
            kp.interpolation, kp.handle_left_type, kp.handle_right_type = it, hlt, hrt
            kp.handle_left, kp.handle_right = hl, hr
        fc.update()
    print(f"[launcher_draw] coat: {len(H['coat_keys'])} launcher keys made, his value curves on {sorted(H['coat_curves'])}; her coat's vertices lie a median "
          f"{sorted(dist)[len(dist) // 2]:.2f} cm, at most {max(dist):.2f} cm, from his surface (rest pose, units of the hip height)")
    if not any(t.name.startswith("coat_key_follow") for t in bpy.data.texts):
        sys.path.insert(0, os.path.join(FL.ROOT, "tools", "asset_generation", "tripo"))
        import tripo_pose_lab as tpl
        tpl.embed_coat_follow()

    for k in ("lab_hip_natural", "lab_raise", "lab_grips", "lab_pump_grip", "lab_in_step", "lab_launcher_draw_ref"):
        if k in arm:
            del arm[k]
    arm["lab_props"] = json.dumps([prop])
    arm["lab_pose"] = H["pose"]
    for k, v in H["lab"].items():
        arm[k] = v
    arm["lab_other_figure"] = json.dumps({"his": os.path.basename(his_path), "base": os.path.basename(base_path), "hip_ratio": round(ratio, 5),
                                          "hands": {f"{f}{s[0]}": [round(x, 2) for x in r] for (f, s), r in sorted(report.items())},
                                          "rested": [f"{f}{s[0]}" for f, s in rested]})
    LGP._save(sc, arm, out)


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if len(a) >= 4 and a[0] == "other_figure":
        if len(a) == 7:   ## <bone> <coat key prefix> <markers, comma>: a club's draw (club_draw.py other_figure, 2026-12-04)
            other_figure(a[1], a[2], a[3], a[4], tuple(a[6].split(",")), a[5])
        else:
            other_figure(a[1], a[2], a[3])
        return
    if len(a) >= 3 and a[0] == "flow":
        flow(a[1], a[2])
        return
    if len(a) >= 3 and a[0] == "zero_moves":
        zero_moves(a[1], a[2])
    elif len(a) >= 3 and a[0] == "relax":
        relax(a[1], a[2], int(a[3]) if len(a) > 3 else None)
    elif len(a) >= 4 and a[0] == "transfer":
        transfer(a[1], a[2], a[3])
    elif len(a) >= 3 and a[0] == "build":
        build(a[1], a[2], tuple(int(x) for x in a[3].split(",")) if len(a) > 3 else (5, 9, 11, 15, 19))
    else:
        fail("usage: -- build <HIP timeline .blend> <out .blend> [skirt,open,appear,lift,join]")


if __name__ == "__main__":
    main()
