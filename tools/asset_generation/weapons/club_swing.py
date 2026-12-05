"""MOVEMENT_MASTER_PLAN §11.6 — the CLUBS' SWINGS (M2: the two-hand clubs 25-31). The first: the swing FROM THE RIGHT.

The Director, 2026-12-04: "Começando a partir do idle com bastão, vamos simular um swing de direita, segurando com as duas mãos. A perna
esquerda dá um pequeno passo pra frente, enquanto os dois braços e ombros giram pra trás, o tronco fica mais ou menos no lugar, e em seguida
o corpo todo gira com o bastão pra frente, pra baixo e pra esquerda. Em seguida gira de volta pra pose idle, e a perna esquerda volta pro
centro." His ruling of 2026-12-03: the swings and the throws use the arms FIXED to the club ("Vamos usar os fixos nos swings/throwing"), the
IK rig of `FAMILY_M2_CLUBS_alert_IK_MALE.blend`: the club rides Spine2, an empty at each wrist rides the club, each forearm reaches its empty
(IK, two bones, no pole) and each hand copies its empty's turn. Moving or turning the club carries both arms.

  blender -b --python club_swing.py -- right <SEQ_idle_club_<nn>_<FIG> .blend> <out .blend>
      SEQ_swing_right_club_<nn>_<FIG>.blend: a starting timeline for the Director's hand, built from the club idle (its frame 1 IS his grip,
      the draw's last frame). Frame 1 and the last frame are the grip. The stops (`RIGHT`, 24 fps):
        1 idle   6 (passing: the left foot in the air)   11 windup (the club over the right shoulder, the left foot down a step ahead)
        13 (passing)   15 impact (passing: the club level and straight ahead, the arms long)   17 (passing)   19 finish (the club down and
        to the left)   24 (passing: back up through the same plane)   29 (passing: the left foot in the air, going home)   34 grip
      THE STRIKE is one plane: its normal `N_PLANE` up and to the figure's left, a 45 degree diagonal from high right to low left. The club
      turns in it about that normal (the club's local Z is the normal at every plane stop; its face, local Y, leads), the hands on an arc
      about the midpoint of the shoulder joints (`alpha` the club's turn from the impact, `phi` the arms', so `alpha - phi` is the wrists'
      cock: 60 degrees at the top, none at the impact). Where both arms cannot reach the hands at `r` the handle point is drawn in along the
      same ray until they do at `REACH_MAX` (said in the report).
      THE BODY at each stop is the grip's with: the Hips moved and turned about the vertical, the trunk's twist / lean / side bend shared by
      Spine, Spine1, Spine2, the neck giving back most of the body's turn (the head keeps looking ahead), the clavicles forward / up; the
      legs solved to the feet (two bones, each knee toward the grip's knee direction turned with the hips by its share, the bend kept on
      the knee's hinge): the left ankle moved a step ahead (lifted in the air on the way), the right foot turned about its ball (heel up)
      as the hips open.
      THE KEYS: every stop is keyed in FK (every bone, the Hips' place, the club's place under Spine2), the arms solved by the same two-bone
      IK the rig runs, so the IK live and the FK keys agree at every stop (the report measures it); the passing stops get AUTO handles on
      every key (MOVEMENT §11.9 rule 5), the others keep Blender's AUTO_CLAMPED. The coat's keys stay as the idle holds them. Locations
      locked (§11.9 rule 2). Never over a file that exists.

  blender -b --python club_swing.py -- release <SEQ_swing_right_club_<nn>_<FIG> .blend> <out .blend> [theta deg = -40] [open = 0.5]
      THE RIGHT HAND LETS GO over the idle -> windup (the Director, 2026-12-04: "a mão direita não gira, ela abre os dedos, solta o cabo e
      fica aberta enquanto o cabo está subindo e girando, e depois aperta de novo. O cotovelo pra baixo complementa o movimento"; "A mão
      nasce desconectada já no primeiro frame, abrindo levemente os dedos, chega no meio das duas paradas na abertura máxima, começa a
      apertar de novo e termina no windup"; "faz só até o windup"). The right hand is let go of the club (its IK, its copy of the empty's
      turn and the empty go; the left hand stays on through its IK) and the right arm is keyed in FK at every stop: after the windup
      exactly as the IK held it (baked: nothing there moves); over the idle -> windup the hand loose on the handle, the handle turning in
      it about its own axis (the hand's place on the club turned `theta` * (f - first) / (windup - first) about the handle, so it grips
      again at the windup turned `theta`), the fingers opening from the grip toward the rig's rest, most (`open` of the way) half way, and
      closed on the handle again at the windup; the elbow there swivelled down from where the IK had it until the coat's right sleeve
      first crosses the coat's side (the ribs), part of the way at the stops between. -40 is the most the grip turns and the right arm
      still reaches the handle at the finish (measured on his 17:45 save), should the turned grip be kept through the strike.

Not done here: the read-back (it reads the FK keys: a stop the Director re-poses through the IK has to be baked into them first), the
female (§11.9 rule 8), the other clubs, the swings from the left and overhead.
"""
import bpy, sys, os, math
from mathutils import Matrix, Vector, Quaternion
from mathutils.bvhtree import BVHTree

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset_generation", "tripo"))
import tripo_pose_lab as tpl   # noqa: E402

PX = "mixamorig:"
SIDES = ("Left", "Right")
N_PLANE = Vector((1.0, 0.0, 1.0)).normalized()     # the strike's plane: its normal up and to the figure's left (a 45 degree diagonal)
FWD = Vector((0.0, -1.0, 0.0))                     # the figure faces -Y; its left is +X, up +Z
REACH_MAX = 0.96                                   # of an arm's length (shoulder joint to wrist), at most

# THE RIGHT SWING's stops. Against the grip: hips = the Hips' move (figure units: the figure is 1 tall) and yaw = their turn about the
# vertical (deg, + toward the figure's left); twist / lean / side = the trunk's turn over Spine..Spine2 (deg; lean + forward, side + toward
# the left); head = (the share of the body's turn the neck gives back, the head's nod in deg, + down); clavR / clavL = (forward, up) deg;
# lfoot = the left ankle's move (dx, dy, lift) and the foot's (turn, toes up) deg; rfoot = the right foot's (heel up, turn about the ball)
# deg; knee = the share of the hips' yaw each knee (left, right) turns with; club = ("plane", alpha, phi, r) or ("mix", from, to, t, offset)
# (the club's turn slerped and the handle point lerped between two stops or the grip, then moved by offset).
RIGHT = [
    dict(f=1, m="idle", grip=True),
    dict(f=6, m=None, passing=True, hips=(-0.004, -0.008, -0.010), yaw=-3, twist=-7, lean=-1, side=-1, head=(0.85, 0),
         clavR=(-4, 5), clavL=(5, 1), lfoot=(0.008, -0.05, 0.035, 0, 10), rfoot=(0, 0), knee=(0.0, 0.0),
         club=("mix", "grip", 11, 0.5, (0.0, 0.0, 0.015))),
    dict(f=11, m="windup", hips=(0.0, -0.030, -0.024), yaw=-5, twist=-12, lean=-2, side=-2, head=(0.85, 0),
         clavR=(-7, 9), clavL=(9, 2), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(0, 0), knee=(0.0, 0.0),
         club=("plane", -120.0, -60.0, 0.18)),
    dict(f=13, m=None, passing=True, hips=(0.008, -0.040, -0.028), yaw=8, twist=-2, lean=3, side=0, head=(0.85, 3),
         clavR=(3, 5), clavL=(4, 0), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(6, 8), knee=(0.3, 0.6),
         club=("plane", -60.0, -28.0, 0.21)),
    dict(f=15, m="impact", passing=True, hips=(0.016, -0.050, -0.030), yaw=20, twist=10, lean=7, side=2, head=(0.85, 6),
         clavR=(10, 0), clavL=(-3, 0), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(12, 18), knee=(0.3, 0.75),
         club=("plane", 0.0, 0.0, 0.24)),
    dict(f=17, m=None, passing=True, hips=(0.022, -0.056, -0.030), yaw=29, twist=16, lean=11, side=5, head=(0.85, 8),
         clavR=(12, -1), clavL=(-6, 2), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(20, 28), knee=(0.3, 0.8),
         club=("plane", 38.0, 26.0, 0.23)),
    dict(f=19, m="finish", hips=(0.024, -0.058, -0.030), yaw=34, twist=20, lean=14, side=7, head=(0.85, 9),
         clavR=(12, -2), clavL=(-8, 4), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(24, 34), knee=(0.3, 0.8),
         club=("plane", 70.0, 50.0, 0.21)),
    dict(f=24, m=None, passing=True, hips=(0.016, -0.045, -0.024), yaw=22, twist=10, lean=7, side=3, head=(0.85, 5),
         clavR=(8, 0), clavL=(-3, 0), lfoot=(0.015, -0.10, 0.0, 0, 0), rfoot=(10, 16), knee=(0.3, 0.7),
         club=("plane", 20.0, 15.0, 0.22)),
    dict(f=29, m=None, passing=True, hips=(0.006, -0.020, -0.012), yaw=8, twist=3, lean=3, side=1, head=(0.85, 2),
         clavR=(3, 0), clavL=(-1, 0), lfoot=(0.008, -0.05, 0.030, 0, 8), rfoot=(3, 5), knee=(0.15, 0.4),
         club=("mix", 24, "grip", 0.55, (0.0, -0.04, 0.02))),
    dict(f=34, m="grip", grip=True),
]


def fail(msg):
    print(f"[club_swing] ERROR: {msg}")
    sys.exit(1)


def bags(idb):
    ad = idb.animation_data
    if ad is None or ad.action is None:
        return []
    return [cb for lay in ad.action.layers for st in lay.strips for cb in st.channelbags]


def rz(deg):
    return Matrix.Rotation(math.radians(deg), 3, "Z")


def rot(deg, axis):
    return Matrix.Rotation(math.radians(deg), 3, Vector(axis).normalized())


def frame_of(u, n):
    """columns: u, n made perpendicular to u, u x n"""
    u = u.normalized()
    n = (n - u * n.dot(u)).normalized()
    return Matrix((u, n, u.cross(n))).transposed()


def flat(v):
    return Vector((v.x, v.y, 0.0)).normalized()


def swing(src, out, stops):
    if os.path.exists(out):
        fail(f"{out} exists")
    bpy.ops.wm.open_mainfile(filepath=src)
    sc = bpy.context.scene
    arm, rig = tpl.load_rig_from_blend()
    club = next((o for o in bpy.data.objects if o.parent is arm and o.parent_type == "BONE" and o.name.startswith(("GUN_", "PROP_"))), None)
    if club is None or club.parent_bone != PX + "LeftHand":
        fail("no club riding the LeftHand: the source is not a club idle")
    if any(pb.rotation_mode != "QUATERNION" for pb in arm.pose.bones):
        fail("a bone turns in an Euler mode")
    nn = club.name[4:6]
    names = rig.names
    rest_head = {n: arm.data.bones[PX + n].head_local.copy() for n in names}
    children = {n: [c for c in names if rig.parent[c] == n] for n in names}

    def subtree(n):
        o = [n]
        for c in children[n]:
            o += subtree(c)
        return o

    def fk(P, hips_pos):
        pos = {}
        for n in names:
            p = rig.parent[n]
            pos[n] = hips_pos.copy() if not p else pos[p] + P[p] @ rig.R[p].transposed() @ (rest_head[n] - rest_head[p])
        return pos

    def turn(P, root, R):
        for n in subtree(root):
            P[n] = (R @ P[n]).normalized()

    def seg(x, y):
        return (rest_head[y] - rest_head[x]).length

    # ---- the grip: the idle's frame 1
    sc.frame_set(1)
    bpy.context.view_layer.update()
    P0 = {n: arm.pose.bones[PX + n].matrix.to_3x3().normalized() for n in names}
    H0 = {n: arm.pose.bones[PX + n].head.copy() for n in names}
    hips0 = H0["Hips"].copy()
    M0 = club.matrix_world.copy()
    S = M0.to_scale()
    R0 = M0.to_3x3().normalized()
    hand_rel = {s: M0.inverted() @ (arm.matrix_world @ arm.pose.bones[PX + s + "Hand"].matrix) for s in SIDES}
    # the handle point: the wrists' midpoint dropped onto the club's axis (its local X through its box's centre)
    c_bb = sum((Vector(c) for c in club.bound_box), Vector()) / 8.0
    wm = (hand_rel["Left"].translation + hand_rel["Right"].translation) * 0.5
    hp = c_bb + Vector((1, 0, 0)) * (wm - c_bb).x
    H_grip = M0 @ hp
    print(f"[club_swing] {club.name}: the grip's handle point {tuple(round(v, 3) for v in H_grip)}, "
          f"its axis {tuple(round(v, 3) for v in R0.col[0])}")

    def club_world(H, R):
        return Matrix.Translation(H - R @ Vector((hp.x * S.x, hp.y * S.y, hp.z * S.z))) @ R.to_4x4() @ Matrix.Diagonal((S.x, S.y, S.z, 1.0))

    def wrists(M):
        return {s: (M @ hand_rel[s]).translation for s in SIDES}

    # the strike plane: the club's frame at the impact (its axis straight ahead, its face - local Y - leading to the left and down, its
    # local Z the plane's normal); a plane stop is that frame turned about the normal
    R_imp = Matrix((FWD, N_PLANE.cross(FWD), N_PLANE)).transposed()

    def plane_rot(alpha):
        return (rot(alpha, N_PLANE) @ R_imp).normalized()

    def plane_dir(phi):
        return rot(phi, N_PLANE) @ FWD

    # the grip's knees and elbows: each one's direction off its hip-ankle / shoulder-wrist line
    def off_line(a, b, c):
        u = (H0[c] - H0[a]).normalized()
        k = H0[b] - H0[a]
        return (k - u * k.dot(u)).normalized()

    kdir0 = {s: off_line(s + "UpLeg", s + "Leg", s + "Foot") for s in SIDES}
    edir0 = {s: off_line(s + "Arm", s + "ForeArm", s + "Hand") for s in SIDES}
    fingers = {s: {n: P0[s + "Hand"].transposed() @ P0[n] for n in names if n.startswith(s + "Hand") and n != s + "Hand"} for s in SIDES}

    def solve_leg(P, pos, s, ankle, R_foot, R_toe, kdir):
        """two bones from the hip to `ankle`, the knee toward `kdir`; each bone turned by the change of its (bone, hinge) frame, so the
        knee bends on the grip's hinge. -> (the reach, how far the ankle is from where it was asked)"""
        A = pos[s + "UpLeg"]
        a, b = seg(s + "UpLeg", s + "Leg"), seg(s + "Leg", s + "Foot")
        K, C = tpl._two_bone(A, ankle, a, b, A + kdir)
        A0, K0, C0 = H0[s + "UpLeg"], H0[s + "Leg"], H0[s + "Foot"]
        n0, n = (K0 - A0).cross(C0 - K0), (K - A).cross(C - K)
        P[s + "UpLeg"] = (frame_of(K - A, n) @ frame_of(K0 - A0, n0).transposed() @ P0[s + "UpLeg"]).normalized()
        P[s + "Leg"] = (frame_of(C - K, n) @ frame_of(C0 - K0, n0).transposed() @ P0[s + "Leg"]).normalized()
        P[s + "Foot"] = (R_foot @ P0[s + "Foot"]).normalized()
        for t in (s + "ToeBase", s + "Toe_End"):
            P[t] = (R_toe @ P0[t]).normalized()
        return (ankle - A).length / (a + b), (C - ankle).length

    def foot_side(s):
        """the foot's side axis (heel to toe, flat, crossed with up): a turn about it by + lifts the toes"""
        return flat(H0[s + "Toe_End"] - H0[s + "Foot"]).cross(Vector((0, 0, 1))).normalized()

    def body(st):
        """the stop's body without the arms: its pose, the Hips' place, the FK positions, the chest's turn against the grip, the legs' report"""
        P = {n: m.copy() for n, m in P0.items()}
        yaw, twist = st["yaw"], st["twist"]
        turn(P, "Hips", rz(yaw))
        g = yaw + 0.5 * twist                                   # the trunk's facing turn, for its lean and side-bend axes
        lat, back = rz(g) @ Vector((1, 0, 0)), rz(g) @ Vector((0, 1, 0))
        R_trunk = rz(twist) @ rot(st["lean"], lat) @ rot(st["side"], back)
        third = Quaternion().slerp(R_trunk.to_quaternion(), 1.0 / 3.0).to_matrix()
        for n in ("Spine", "Spine1", "Spine2"):
            turn(P, n, third)
        give, nod = st["head"]
        turn(P, "Neck", rz(-give * (yaw + twist)))
        turn(P, "Head", rot(nod, rz(yaw + twist * (1.0 - give)) @ Vector((1, 0, 0))))
        hips_pos = hips0 + Vector(st["hips"])
        pos = fk(P, hips_pos)
        chest = (P["Spine2"] @ P0["Spine2"].transposed()).normalized()
        ahead = flat(chest @ FWD)
        for s, (fw, up) in (("Right", st["clavR"]), ("Left", st["clavL"])):
            d = flat(pos[s + "Arm"] - pos[s + "Shoulder"])
            turn(P, s + "Shoulder", rot(fw, d.cross(ahead)) @ rot(up, d.cross(Vector((0, 0, 1)))))
        pos = fk(P, hips_pos)
        dx, dy, lift, lturn, ltoe = st["lfoot"]
        R_lf = rz(lturn) @ rot(ltoe, foot_side("Left"))             # + lifts the toes
        heel, piv = st["rfoot"]
        R_rf = rz(piv) @ rot(-heel, foot_side("Right"))           # the toes down about the ball: the heel up
        ball = H0["RightToeBase"]
        kl, kr = st["knee"]
        legs = (solve_leg(P, pos, "Left", H0["LeftFoot"] + Vector((dx, dy, lift)), R_lf, R_lf if lift > 0.0 else rz(lturn),
                          rz(kl * yaw) @ kdir0["Left"]),
                solve_leg(P, pos, "Right", ball + R_rf @ (H0["RightFoot"] - ball), R_rf, rz(piv), rz(kr * yaw) @ kdir0["Right"]))
        return P, hips_pos, fk(P, hips_pos), chest, legs

    def max_reach(pos, M):
        w = wrists(M)
        return max((w[s] - pos[s + "Arm"]).length / (seg(s + "Arm", s + "ForeArm") + seg(s + "ForeArm", s + "Hand")) for s in SIDES)

    def fit(pos, C, E, R, r_want):
        """the handle point on the ray C + r E: r as asked, or the most at which both arms reach (REACH_MAX)"""
        if max_reach(pos, club_world(C + E * r_want, R)) <= REACH_MAX:
            return r_want
        lo, hi = 0.02, r_want
        for _ in range(40):
            mid = 0.5 * (lo + hi)
            lo, hi = (mid, hi) if max_reach(pos, club_world(C + E * mid, R)) <= REACH_MAX else (lo, mid)
        return lo

    # ---- the poses: every body first, then the plane stops' club, then the mixed stops' club (they read the plane stops), then the arms
    poses = {}
    for st in stops:
        if st.get("grip"):
            poses[st["f"]] = dict(P={n: m.copy() for n, m in P0.items()}, hips=hips0.copy(), M=M0.copy(), note="the grip")
        else:
            P, hips_pos, pos, chest, legs = body(st)
            poses[st["f"]] = dict(P=P, hips=hips_pos, pos=pos, chest=chest, legs=legs)
    for kind in ("plane", "mix"):
        for st in stops:
            if st.get("grip") or st["club"][0] != kind:
                continue
            q = poses[st["f"]]
            C = (q["pos"]["LeftArm"] + q["pos"]["RightArm"]) * 0.5       # the shoulder joints' midpoint
            if kind == "plane":
                _k, alpha, phi, r = st["club"]
                R, E = plane_rot(alpha), plane_dir(phi)
                q["note"] = f"plane: alpha {alpha:.0f}, phi {phi:.0f}"
            else:
                _k, fa, fb, t, off = st["club"]
                qa = R0.to_quaternion() if fa == "grip" else poses[fa]["R"].to_quaternion()
                qb = R0.to_quaternion() if fb == "grip" else poses[fb]["R"].to_quaternion()
                R = qa.slerp(qb, t).to_matrix()
                H = (H_grip if fa == "grip" else poses[fa]["H"]).lerp(H_grip if fb == "grip" else poses[fb]["H"], t) + Vector(off)
                E, r = (H - C).normalized(), (H - C).length
                q["note"] = f"between {fa} and {fb} at {t}"
            r_got = fit(q["pos"], C, E, R, r)
            if r_got < r - 1e-6:
                q["note"] += f", the handle point drawn in to {r_got:.3f} from {r:.3f} (the arms' reach)"
            q["H"], q["R"] = C + E * r_got, R
            q["M"] = club_world(q["H"], R)
    for q in poses.values():
        if "pos" in q:
            w = wrists(q["M"])
            q["reach"] = {}
            for s in SIDES:
                q["reach"][s] = tpl._place_arm(q["P"], q["pos"], rest_head, s, (q["M"] @ hand_rel[s]).to_3x3().normalized(), w[s],
                                               q["chest"] @ edir0[s])
                for n, rel in fingers[s].items():
                    q["P"][n] = (q["P"][s + "Hand"] @ rel).normalized()

    # ---- the timeline
    arm.animation_data_clear()
    club.animation_data_clear()
    for m in list(sc.timeline_markers):
        sc.timeline_markers.remove(m)
    mw = club.matrix_world.copy()
    club.parent_bone = PX + "Spine2"
    bpy.context.view_layer.update()
    club.matrix_world = mw
    club.rotation_mode = "QUATERNION"
    bpy.context.view_layer.update()
    empties = {}
    for s in SIDES:
        e = bpy.data.objects.new(f"IK_{s[0]}_{nn}", None)
        e.empty_display_type = "SPHERE"
        e.empty_display_size = 0.012
        for c in club.users_collection:
            c.objects.link(e)
        e.parent = club
        e.matrix_world = arm.matrix_world @ arm.pose.bones[PX + s + "Hand"].matrix
        empties[s] = e
    bpy.context.view_layer.update()

    def apply(P, hips_pos):
        for n in names:
            pb = arm.pose.bones[PX + n]
            p = rig.parent[n]
            rp = rig.R[p] if p else Matrix.Identity(3)
            pp = P[p] if p else Matrix.Identity(3)
            pb.rotation_quaternion = (rig.R[n].transposed() @ rp @ pp.transposed() @ P[n]).to_quaternion()
            pb.location = (0.0, 0.0, 0.0)
        bpy.context.view_layer.update()
        h = arm.pose.bones[PX + "Hips"]
        m = h.matrix.copy()
        m.translation = hips_pos
        h.matrix = m
        bpy.context.view_layer.update()

    prev, prev_club = {}, None
    for f, q in sorted(poses.items()):
        sc.frame_set(f)
        apply(q["P"], q["hips"])
        club.matrix_world = q["M"]
        bpy.context.view_layer.update()
        for pb in arm.pose.bones:
            qq = pb.rotation_quaternion.copy()
            if pb.name in prev and prev[pb.name].dot(qq) < 0.0:
                qq.negate()             # the same turn on the near side: the in-between takes the short way
            pb.rotation_quaternion = qq
            prev[pb.name] = qq
            pb.keyframe_insert("rotation_quaternion", frame=f)
        arm.pose.bones[PX + "Hips"].keyframe_insert("location", frame=f)
        cq = club.rotation_quaternion.copy()
        if prev_club is not None and prev_club.dot(cq) < 0.0:
            cq.negate()
        club.rotation_quaternion = cq
        prev_club = cq
        for path in ("location", "rotation_quaternion", "scale"):
            club.keyframe_insert(path, frame=f)
    passing = {st["f"] for st in stops if st.get("passing")}
    for ob in (arm, club):
        for cb in bags(ob):
            for fc in cb.fcurves:
                for kp in fc.keyframe_points:
                    if round(kp.co[0]) in passing:
                        kp.handle_left_type = kp.handle_right_type = "AUTO"
                fc.update()
    for st in stops:
        if st["m"]:
            sc.timeline_markers.new(st["m"], frame=st["f"])
    sc.frame_start, sc.frame_end = stops[0]["f"], stops[-1]["f"]
    for s in SIDES:
        ik = arm.pose.bones[PX + s + "ForeArm"].constraints.new("IK")
        ik.target = empties[s]
        ik.chain_count = 2
        ik.use_stretch = False
        arm.pose.bones[PX + s + "Hand"].constraints.new("COPY_ROTATION").target = empties[s]
    bpy.context.view_layer.update()

    # ---- the check: each wrist against its empty with the IK live (as Blender shows it) and muted (the FK keys, as the read-back reads them)
    def gaps():
        out = {}
        for f in range(sc.frame_start, sc.frame_end + 1):
            sc.frame_set(f)
            bpy.context.view_layer.update()
            out[f] = {s: (arm.pose.bones[PX + s + "Hand"].head - empties[s].matrix_world.translation).length for s in SIDES}
        return out
    live = gaps()
    cons = [c for pb in arm.pose.bones for c in pb.constraints]
    for c in cons:
        c.mute = True
    fkg = gaps()
    for c in cons:
        c.mute = False
    for f, q in sorted(poses.items()):
        line = f"[club_swing] {f:2d}: {q['note']}"
        if "reach" in q:
            (rl, ol), (rr, orr) = q["legs"]
            line += (f"; the arms reach L {q['reach']['Left']:.2f} R {q['reach']['Right']:.2f}, the legs L {rl:.2f} R {rr:.2f} "
                     f"(ankles off by {ol * 1000:.1f} / {orr * 1000:.1f} mm)")
        line += f"; wrists off their empties, IK {max(live[f].values()) * 1000:.1f} mm, FK {max(fkg[f].values()) * 1000:.1f} mm"
        print(line)
    worst = max((max(v.values()), f) for f, v in fkg.items())
    print(f"[club_swing] the FK keys alone (between the stops): the worst wrist {worst[0] * 1000:.1f} mm off its empty, at frame {worst[1]}")
    sc.frame_set(1)
    arm["lab_pose"] = "swing_right_club_" + nn
    tpl.lock_locations(arm)
    bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
    print(f"[club_swing] -> {out}: frames {sc.frame_start}-{sc.frame_end} at {sc.render.fps} fps, markers "
          f"{[(m.frame, m.name) for m in sorted(sc.timeline_markers, key=lambda m: m.frame)]}, passing {sorted(passing)}")


def release(src, out, theta, open_):
    """`release` (the module's header): the right hand let go of the club over the idle -> windup."""
    if os.path.exists(out):
        fail(f"{out} exists")
    bpy.ops.wm.open_mainfile(filepath=src)
    sc = bpy.context.scene
    arm, rig = tpl.load_rig_from_blend()
    if arm.matrix_world != Matrix.Identity(4):
        fail("the armature is not at the world's origin")
    club = next((o for o in bpy.data.objects if o.parent is arm and o.parent_type == "BONE" and o.name.startswith(("GUN_", "PROP_"))), None)
    if club is None or club.parent_bone != PX + "Spine2":
        fail("no club riding Spine2: the source is not a swing timeline")
    coat = bpy.data.objects.get("Outfit_Coat")
    if coat is None:
        fail("no Outfit_Coat: the elbow's contact is measured on it")
    fore, hand = arm.pose.bones[PX + "RightForeArm"], arm.pose.bones[PX + "RightHand"]
    locks = [(fore, c) for c in fore.constraints if c.type == "IK"] + [(hand, c) for c in hand.constraints if c.type == "COPY_ROTATION"]
    if not locks:
        fail("the right hand is not held on the club (no IK on RightForeArm): it is let go already")
    windup = next((m.frame for m in sc.timeline_markers if m.name == "windup"), None)
    if windup is None:
        fail("no 'windup' marker")
    names = rig.names
    rest_head = {n: arm.data.bones[PX + n].head_local.copy() for n in names}
    curves = {}
    for cb in bags(arm):
        for fc in cb.fcurves:
            if fc.data_path.endswith(".rotation_quaternion"):
                curves[(fc.data_path.split('"')[1][len(PX):], fc.array_index)] = fc
    stops = sorted({round(k.co[0]) for fc in curves.values() for k in fc.keyframe_points})
    first = stops[0]
    if first != sc.frame_start or windup not in stops:
        fail(f"the stops {stops} do not start at the first frame or miss the windup ({windup})")

    def read(f):
        sc.frame_set(f)
        bpy.context.view_layer.update()
        return dict(P={n: arm.pose.bones[PX + n].matrix.to_3x3().normalized() for n in names},
                    pos={n: arm.pose.bones[PX + n].head.copy() for n in names}, M=club.matrix_world.copy())

    live = {f: read(f) for f in stops}                 # as the Director sees it: both hands on the club through the IK
    sc.frame_set(first)
    bpy.context.view_layer.update()
    M1 = live[first]["M"]
    hand_rel = M1.inverted() @ hand.matrix              # the right hand's place on the club at the grip
    left_rel = M1.inverted() @ arm.pose.bones[PX + "LeftHand"].matrix
    c_bb = sum((Vector(c) for c in club.bound_box), Vector()) / 8.0
    hp = c_bb + Vector((1, 0, 0)) * ((hand_rel.translation + left_rel.translation) * 0.5 - c_bb).x    # a point of the handle's axis
    fingers = [n for n in names if n.startswith("RightHand") and n != "RightHand"]
    grip_q = {n: arm.pose.bones[PX + n].rotation_quaternion.copy() for n in fingers}
    a_len, b_len = (rest_head["RightForeArm"] - rest_head["RightArm"]).length, (rest_head["RightHand"] - rest_head["RightForeArm"]).length
    q0 = rig.R["RightForeArm"].transposed() @ rig.R["RightHand"]

    def about_handle(th):
        return Matrix.Translation(hp) @ Matrix.Rotation(math.radians(th), 4, "X") @ Matrix.Translation(-hp)

    def axes(J, w):
        ax = (w - J).normalized()
        down = Vector((0.0, 0.0, -1.0))
        down = (down - ax * down.dot(ax)).normalized()
        return ax, down, ax.cross(down)

    def swivel_of(J, w, e):
        """the elbow's swivel about the shoulder -> wrist line, in degrees from straight down"""
        ax, down, side = axes(J, w)
        d = e - J
        d -= ax * d.dot(ax)
        return math.degrees(math.atan2(d.dot(side), d.dot(down)))

    def solve(f, th, psi):
        """the right arm at stop f: the hand on the club turned th about the handle, the elbow swivelled psi from straight down"""
        L = live[f]
        P = {n: m.copy() for n, m in L["P"].items()}
        Hm = L["M"] @ about_handle(th) @ hand_rel
        w, J = Hm.translation, L["pos"]["RightArm"]
        _ax, down, side = axes(J, w)
        pole = down * math.cos(math.radians(psi)) + side * math.sin(math.radians(psi))
        return P, tpl._place_arm(P, L["pos"], rest_head, "Right", Hm.to_3x3().normalized(), w, pole), w

    def local(P, n):
        p = rig.parent[n]
        return (rig.R[n].transposed() @ rig.R[p] @ P[p].transposed() @ P[n]).to_quaternion()

    def bend(P):
        """the wrist's bend from the rig's rest (degrees) and its remaining twist"""
        D = q0.transposed() @ (P["RightForeArm"].transposed() @ P["RightHand"])
        q = D.to_quaternion()
        return math.degrees(math.acos(max(-1.0, min(1.0, D.col[1].normalized().y)))), (math.degrees(2.0 * math.atan2(q.y, q.w)) + 180.0) % 360.0 - 180.0

    # ---- let go: the right hand's IK, its copy of the empty's turn, the empty
    targets = {c.target for _pb, c in locks if getattr(c, "target", None) is not None}
    kinds = [f"{c.type} on {pb.name[len(PX):]}" for pb, c in locks]
    for pb, c in locks:
        pb.constraints.remove(c)
    gone = []
    for e in targets:
        if e.type == "EMPTY" and e.parent is club and not any(getattr(c, "target", None) is e for pb in arm.pose.bones for c in pb.constraints):
            gone.append(e.name)
            bpy.data.objects.remove(e, do_unlink=True)
    print(f"[club_swing] the right hand let go: {kinds} removed, the empties {gone}")

    # ---- the windup: the elbow swivelled from where the IK had it toward straight down until the right sleeve crosses the coat's side
    gn = {g.index: g.name for g in coat.vertex_groups}
    dom = [gn.get(max(v.groups, key=lambda x: x.weight).group, "") if v.groups else "" for v in coat.data.vertices]
    polys = [tuple(p.vertices) for p in coat.data.polygons]
    torso = [p for p in polys if all(dom[i] in {PX + "Hips", PX + "Spine", PX + "Spine1", PX + "Spine2"} for i in p)]
    sleeve = [p for p in polys if all(dom[i] in {PX + "RightArm", PX + "RightForeArm"} for i in p)]

    def contact():
        """faces of the right sleeve within 8 cm of the elbow crossing faces of the coat's torso, in the pose the scene holds now"""
        ev = coat.evaluated_get(bpy.context.evaluated_depsgraph_get())
        me = ev.to_mesh()
        vs = [coat.matrix_world @ v.co for v in me.vertices]
        ev.to_mesh_clear()
        el = arm.pose.bones[PX + "RightForeArm"].head
        near = [p for p in sleeve if min((vs[i] - el).length for i in p) < 0.08]
        return len(BVHTree.FromPolygons(vs, torso).overlap(BVHTree.FromPolygons(vs, near)))

    def pose_arm(P):
        for n in ("RightArm", "RightForeArm", "RightHand"):
            arm.pose.bones[PX + n].rotation_quaternion = local(P, n)
        bpy.context.view_layer.update()

    sc.frame_set(windup)
    bpy.context.view_layer.update()
    Lw = live[windup]
    psi0 = swivel_of(Lw["pos"]["RightArm"], (Lw["M"] @ about_handle(theta) @ hand_rel).translation, Lw["pos"]["RightForeArm"])
    step = 1.0 if psi0 < 0.0 else -1.0
    psi_w = None
    for i in range(181):
        P, _r, w = solve(windup, theta, psi0 + step * i)
        pose_arm(P)
        if i == 0 and (arm.pose.bones[PX + "RightHand"].head - w).length > 1e-4:
            fail("the posed arm did not hold in the scene (the animation took it back)")
        if contact():
            psi_w = psi0 + step * i
            break
    if psi_w is None:
        fail(f"the right elbow never reaches the ribs swivelling down from {psi0:.0f} degrees")

    # ---- the plan: (turn about the handle, the elbow's swivel, how open the fingers are) at the windup and the stops before it
    plan = {windup: (theta, psi_w, 0.0)}
    for f in stops:
        if first < f < windup:
            t = (f - first) / float(windup - first)
            L = live[f]
            w = (L["M"] @ about_handle(theta * t) @ hand_rel).translation
            psi_old = swivel_of(L["pos"]["RightArm"], w, L["pos"]["RightForeArm"])
            plan[f] = (theta * t, psi_old + (psi_w - psi_old) * t, open_ * (1.0 - abs(2.0 * t - 1.0)))
    values = {}           # (bone, stop) -> its new turn
    for f in stops:
        if f in plan:
            th, psi, op = plan[f]
            P, reach, w = solve(f, th, psi)
            for n in fingers:
                values[(n, f)] = grip_q[n].slerp(Quaternion(), op) if op > 0.0 else grip_q[n].copy()
            sw, tw = bend(P)
            print(f"[club_swing] {f:2d}: the hand turned {th:.0f} about the handle, the elbow swivelled {psi:.0f} from down, "
                  f"the fingers {op:.2f} open; the arm reaches {reach:.2f}; the wrist bent {sw:.0f} (twist {tw:.0f})")
        else:
            P = live[f]["P"]              # as the IK held it
        for n in ("RightArm", "RightForeArm", "RightHand"):
            values[(n, f)] = local(P, n)
    # ---- the keys: written into the existing ones, each turn on the near side of the stop before it
    for n in ("RightArm", "RightForeArm", "RightHand") + tuple(fingers):
        prev = None
        for f in stops:
            q = values.get((n, f))
            if q is None:
                q = Quaternion([next(k.co[1] for k in curves[(n, i)].keyframe_points if round(k.co[0]) == f) for i in range(4)])
            elif prev is not None and prev.dot(q) < 0.0:
                q.negate()
            if (n, f) in values:
                for i in range(4):
                    k = next((k for k in curves[(n, i)].keyframe_points if round(k.co[0]) == f), None)
                    if k is None:
                        fail(f"{n} has no key at {f}")
                    k.co[1] = q[i]
            prev = q
    for fc in curves.values():
        fc.update()
    # ---- the check: at every stop the right wrist where it was asked (on the turned grip, or where the IK held it)
    worst = 0.0
    for f in stops:
        sc.frame_set(f)
        bpy.context.view_layer.update()
        want = (live[f]["M"] @ about_handle(plan[f][0]) @ hand_rel).translation if f in plan else live[f]["pos"]["RightHand"]
        worst = max(worst, (arm.pose.bones[PX + "RightHand"].head - want).length)
    sc.frame_set(windup)
    bpy.context.view_layer.update()
    el = arm.pose.bones[PX + "RightForeArm"].head
    print(f"[club_swing] the windup's elbow at z {el.z:.3f} (the shoulder {live[windup]['pos']['RightArm'].z:.3f}), its sleeve on the ribs "
          f"({contact()} face pairs crossing); every stop's right wrist within {worst * 1000:.1f} mm of where it was asked")
    sc.frame_set(first)
    tpl.lock_locations(arm)
    bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
    print(f"[club_swing] -> {out}")


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if len(a) == 3 and a[0] == "right":
        swing(a[1], a[2], RIGHT)
    elif 3 <= len(a) <= 5 and a[0] == "release":
        release(a[1], a[2], float(a[3]) if len(a) > 3 else -40.0, float(a[4]) if len(a) > 4 else 0.5)
    else:
        fail(__doc__)


main()
