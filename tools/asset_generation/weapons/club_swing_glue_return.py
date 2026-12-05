"""The right hand glued to the club through the RETURN (finish -> grip), as a RING on the handle: its place along the handle and the
handle's line through the hand are held (going from his finish's to the grip's), while its turn ABOUT the handle (a round handle: it does
not show) is free, chosen at every frame as the turn that brings the hand nearest to where the arm takes it without the glue (the
timeline's own path); then smoothed, 0 at the finish and the whole unwinding at the grip. The right arm is solved to it at every frame
between (the elbow and the wrist's twist as the arm's own path has them; the clavicle reaching forward where the arm is short).

  blender -b --python club_swing_glue_return.py -- <in .blend> <out .blend>
"""
import bpy, sys, os, math
from mathutils import Matrix, Vector, Quaternion

ROOT = "/Volumes/Expansion/----- PESSOAL -----/PYTHON/INFILTRAITOR"
sys.path.insert(0, os.path.join(ROOT, "tools", "asset_generation", "tripo"))
import tripo_pose_lab as tpl   # noqa: E402

a = sys.argv[sys.argv.index("--") + 1:]
src, out = a[0], a[1]
PX = "mixamorig:"
if os.path.exists(out):
    raise SystemExit(f"{out} exists")
bpy.ops.wm.open_mainfile(filepath=src)
sc = bpy.context.scene
arm, rig = tpl.load_rig_from_blend()
assert arm.matrix_world == Matrix.Identity(4)
club = next(o for o in bpy.data.objects if o.parent is arm and o.parent_type == "BONE" and o.name.startswith(("GUN_", "PROP_")))
assert club.parent_bone == PX + "LeftHand"
mk = {m.name: m.frame for m in sc.timeline_markers}
F, G = mk["finish"], mk["grip"]
assert G == sc.frame_end
names = rig.names
CHAIN = ("RightArm", "RightForeArm", "RightHand")
X = Vector((1.0, 0.0, 0.0))


def at(f):
    sc.frame_set(f)
    bpy.context.view_layer.update()


def rel_now():
    return club.matrix_world.inverted() @ arm.pose.bones[PX + "RightHand"].matrix


def palm_now():
    h, m = arm.pose.bones[PX + "RightHand"], arm.pose.bones[PX + "RightHandMiddle1"]
    return club.matrix_world.inverted() @ ((h.head + m.head) * 0.5)


def twist_deg(q):
    """the turn about the handle (club local X) in q, degrees in (-180, 180]"""
    ang = math.degrees(2.0 * math.atan2(q.x, q.w))
    return (ang + 180.0) % 360.0 - 180.0


def axis_point(x):
    return Vector((x, 0.0, 0.0065 + (0.0104 - 0.0065) / 0.28 * (x + 0.03)))


def about_handle(p, deg):
    return Matrix.Translation(p) @ Matrix.Rotation(math.radians(deg), 4, "X") @ Matrix.Translation(-p)


# ---- how far the hand turned about the handle from the grip (frame 1) to the finish, frame by frame (unwrapped)
at(sc.frame_start)
prev = rel_now().to_3x3().normalized()
wound = 0.0
for f in range(sc.frame_start + 1, F + 1):
    at(f)
    r = rel_now().to_3x3().normalized()
    wound += twist_deg((r @ prev.transposed()).to_quaternion())
    prev = r
at(F)
relF, palmF = rel_now(), palm_now()
locF = {n: arm.pose.bones[PX + n].rotation_quaternion.copy() for n in CHAIN}
at(G)
relG, palmG = rel_now(), palm_now()
locG = {n: arm.pose.bones[PX + n].rotation_quaternion.copy() for n in CHAIN}
p = axis_point((palmF.x + palmG.x) * 0.5)
M = relG @ relF.inverted()
tau0 = twist_deg(M.to_3x3().normalized().to_quaternion())
tau = min((tau0 - 360.0, tau0, tau0 + 360.0), key=lambda t: abs(t + wound))
resid = about_handle(p, tau).inverted() @ M
r_q = resid.to_3x3().normalized().to_quaternion()
r_t = resid.translation.copy()
print(f"[return] wound {wound:.1f} deg about the handle from the grip to the finish; the return unwinds {tau:.1f} "
      f"(the shortest way would be {tau0:.1f}); the rest of the change {math.degrees(r_q.angle):.1f} deg, {r_t.length * 1000:.1f} mm")


def rel_at(k):
    R = Quaternion().slerp(r_q, k).to_matrix().to_4x4()
    R.translation = r_t * k
    return about_handle(p, tau * k) @ R @ relF


rest_head = {n: arm.data.bones[PX + n].head_local.copy() for n in names}


def local(P, n):
    q = rig.parent[n]
    return (rig.R[n].transposed() @ rig.R[q] @ P[q].transposed() @ P[n]).to_quaternion()

a_len = (rest_head["RightForeArm"] - rest_head["RightArm"]).length
b_len = (rest_head["RightHand"] - rest_head["RightForeArm"]).length
q0 = rig.R["RightForeArm"].transposed() @ rig.R["RightHand"]
REACH = 0.995
EDIT = ("RightShoulder",) + CHAIN
frames = list(range(F + 1, G))


def wrap(d):
    return (d + 180.0) % 360.0 - 180.0


def wrist_twist(fore, hand):
    q = (q0.transposed() @ (fore.transposed() @ hand)).to_quaternion()
    return wrap(math.degrees(2.0 * math.atan2(q.y, q.w)))


def mats():
    return {n: arm.pose.bones[PX + n].matrix.to_3x3().normalized() for n in names}


def glued(C, th):
    """the hand on the ring turned th deg about the handle from the finish's place (the small rest of the change in step)"""
    s = max(0.0, min(1.0, th / tau)) if abs(tau) > 1e-6 else 1.0
    R = Quaternion().slerp(r_q, s).to_matrix().to_4x4()
    R.translation = r_t * s
    return C @ about_handle(p, th) @ R @ relF


# ---- the arm's own path (no glue): where it takes the hand, its elbow, its wrist's twist
hint = {}
for f in frames:
    at(f)
    P = mats()
    hint[f] = dict(H=arm.pose.bones[PX + "RightHand"].matrix.copy(), C=club.matrix_world.copy(), loc={n: arm.pose.bones[PX + n].rotation_quaternion.copy() for n in EDIT},
                   tw=wrist_twist(P["RightForeArm"], P["RightHand"]))


def cost(f, th):
    T = glued(hint[f]["C"], th)
    Hh = hint[f]["H"]
    return math.degrees(T.to_quaternion().rotation_difference(Hh.to_quaternion()).angle) % 360.0 + 0.5 * (T.translation - Hh.translation).length * 1000.0


raw = {}
lo_t, hi_t = min(0.0, tau) - 60.0, max(0.0, tau) + 60.0
for f in frames:
    best = min((cost(f, lo_t + i), lo_t + i) for i in range(int(hi_t - lo_t) + 1))
    th = best[1]
    for step in (0.5, 0.25, 0.1):
        th = min((th - step, th, th + step), key=lambda t: cost(f, t))
    raw[f] = th
seq = [0.0] + [raw[f] for f in frames] + [tau]
sm = seq[:]
for _ in range(2):
    sm = [sm[0]] + [(sm[i - 1] + 2.0 * sm[i] + sm[i + 1]) / 4.0 for i in range(1, len(sm) - 1)] + [sm[-1]]
theta = {f: sm[i + 1] for i, f in enumerate(frames)}
print("[ring] the turn about the handle from the finish (raw -> smoothed):", " ".join(f"{f}:{raw[f]:.0f}->{theta[f]:.0f}" for f in frames))


def place_clavicle(T, alpha):
    if alpha <= 0.0:
        return
    sh = arm.pose.bones[PX + "RightShoulder"]
    c, J = sh.head.copy(), arm.pose.bones[PX + "RightArm"].head.copy()
    ax = (J - c).cross(T.translation - c)
    if ax.length > 1e-9:
        Pn = mats()
        Pn["RightShoulder"] = (Matrix.Rotation(math.radians(alpha), 3, ax.normalized()) @ Pn["RightShoulder"]).normalized()
        sh.rotation_quaternion = local(Pn, "RightShoulder")
        bpy.context.view_layer.update()


def reach_of(T):
    return (T.translation - arm.pose.bones[PX + "RightArm"].head).length / (a_len + b_len)


need = {}
for f in frames:
    T = glued(hint[f]["C"], theta[f])
    at(f)
    if reach_of(T) <= REACH:
        need[f] = 0.0
        continue
    lo, hi = 0.0, 30.0
    for _ in range(30):
        mid = (lo + hi) * 0.5
        at(f)
        place_clavicle(T, mid)
        if reach_of(T) > REACH:
            lo = mid
        else:
            hi = mid
    need[f] = hi
FALL = (1.0, 0.6, 0.25, 0.08)
alpha = {f: max([need[g] * FALL[abs(f - g)] for g in frames if abs(f - g) < len(FALL)] + [0.0]) for f in frames}
print("[ring] the clavicle forward (deg):", " ".join(f"{f}:{alpha[f]:.1f}" for f in frames if alpha[f] > 0.0) or "none")

plan, targets, tws = {}, {}, {}
at(F)
prevq = {n: arm.pose.bones[PX + n].rotation_quaternion.copy() for n in EDIT}
for f in frames:
    T = glued(hint[f]["C"], theta[f])
    targets[f] = T
    at(f)
    place_clavicle(T, alpha[f])
    P = mats()
    pos = {n: arm.pose.bones[PX + n].head.copy() for n in names}
    J = pos["RightArm"]
    elbow, w_at = tpl._two_bone(J, T.translation, a_len, b_len, pos["RightForeArm"])
    P["RightArm"] = tpl._aim_bone(P["RightArm"], J, elbow)
    fore = tpl._aim_bone(P["RightForeArm"], elbow, w_at)
    R_hand = T.to_3x3().normalized()
    want = hint[f]["tw"]
    for _ in range(8):
        err = wrap(wrist_twist(fore, R_hand) - want)
        if abs(err) < 0.01:
            break
        y = fore.col[1].normalized()
        a1 = (Matrix.Rotation(math.radians(err), 3, y) @ fore).normalized()
        a2 = (Matrix.Rotation(math.radians(-err), 3, y) @ fore).normalized()
        fore = a1 if abs(wrap(wrist_twist(a1, R_hand) - want)) < abs(wrap(wrist_twist(a2, R_hand) - want)) else a2
    P["RightForeArm"], P["RightHand"] = fore, R_hand
    tws[f] = (wrist_twist(fore, R_hand), want)
    for n in EDIT:
        q = local(P, n)
        if prevq[n].dot(q) < 0.0:
            q.negate()
        prevq[n] = q
        plan[(n, f)] = q
for (n, f), q in plan.items():
    pb = arm.pose.bones[PX + n]
    pb.rotation_quaternion = q
    pb.keyframe_insert("rotation_quaternion", frame=f)
print("[ring] the wrist's twist (got / the arm's own path):", " ".join(f"{f}:{g:.0f}/{w:.0f}" for f, (g, w) in sorted(tws.items())))

worst_p = worst_a = 0.0
for f in frames:
    at(f)
    H = arm.pose.bones[PX + "RightHand"].matrix
    worst_p = max(worst_p, (H.translation - targets[f].translation).length)
    worst_a = max(worst_a, math.degrees(H.to_quaternion().rotation_difference(targets[f].to_quaternion()).angle))
dev = []
for f in frames:
    at(f)
    H = arm.pose.bones[PX + "RightHand"].matrix
    dev.append(f"{f}:{math.degrees(H.to_quaternion().rotation_difference(hint[f]['H'].to_quaternion()).angle):.0f}/{(H.translation - hint[f]['H'].translation).length * 1000:.0f}")
print(f"[ring] the right hand within {worst_p * 1000:.2f} mm / {worst_a:.2f} deg of its glued place at every frame {F + 1}-{G - 1}")
print("[ring] the hand against the arm's own path (deg / mm):", " ".join(dev))
sc.frame_set(sc.frame_start)
tpl.lock_locations(arm)
bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
print(f"[ring] -> {out}")
