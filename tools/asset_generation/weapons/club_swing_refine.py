"""The strike refined on the Director's save: the downswing accelerating into the impact, a bump at the contact (the arms and the club
rebound, the body keeps going), a decelerating follow-through to the finish (moved +SHIFT frames, everything after it too), and the
right hand glued to the club from the windup to the finish (its place on the club interpolated between his stops, so his stops stay as
he posed them; the right arm solved to it at every frame in between). His keys at the windup, the impact and the finish are untouched.

  blender -b --python club_swing_refine.py -- <in .blend> <out .blend> [rebound = 0.08] [shift = 2]
"""
import bpy, sys, os, math
from mathutils import Matrix, Vector, Quaternion

ROOT = "/Volumes/Expansion/----- PESSOAL -----/PYTHON/INFILTRAITOR"
sys.path.insert(0, os.path.join(ROOT, "tools", "asset_generation", "tripo"))
import tripo_pose_lab as tpl   # noqa: E402

a = sys.argv[sys.argv.index("--") + 1:]
src, out = a[0], a[1]
REB = float(a[2]) if len(a) > 2 else 0.08
SHIFT = int(a[3]) if len(a) > 3 else 2
PX = "mixamorig:"
if os.path.exists(out):
    raise SystemExit(f"{out} exists")
bpy.ops.wm.open_mainfile(filepath=src)
sc = bpy.context.scene
arm, rig = tpl.load_rig_from_blend()
assert arm.matrix_world == Matrix.Identity(4)
club = next(o for o in bpy.data.objects if o.parent is arm and o.parent_type == "BONE" and o.name.startswith(("GUN_", "PROP_")))
assert club.parent_bone == PX + "LeftHand", club.parent_bone
mk = {m.name: m.frame for m in sc.timeline_markers}
W, I, F = mk["windup"], mk["impact"], mk["finish"]
names = rig.names
assert all(pb.rotation_mode == "QUATERNION" for pb in arm.pose.bones)


def fcurves(ob):
    for l in ob.animation_data.action.layers:
        for s in l.strips:
            for cb in s.channelbags:
                yield from cb.fcurves


keyed = sorted({round(k.co[0]) for fc in fcurves(arm) for k in fc.keyframe_points})
inside = [f for f in keyed if W < f < F and f != I]
if inside:
    raise SystemExit(f"armature keys between the windup and the finish besides the impact: {inside}")


def basis(f):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    return {pb.name[len(PX):]: (pb.rotation_quaternion.copy(), pb.location.copy()) for pb in arm.pose.bones}


def hand_rel(f):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    C = club.matrix_world.inverted()
    h, m = arm.pose.bones[PX + "RightHand"], arm.pose.bones[PX + "RightHandMiddle1"]
    return C @ h.matrix, C @ ((h.head + m.head) * 0.5)


def axis_point(x):
    """the handle's axis at x along it (club local; measured on the mesh: the knob's ring centred at z 0.0065, the taper's at 0.0104)"""
    return Vector((x, 0.0, 0.0065 + (0.0104 - 0.0065) / 0.28 * (x + 0.03)))


PW, PI, PF = basis(W), basis(I), basis(F)
rels = {}
for f in (W, I, F):
    M, palm = hand_rel(f)
    rels[f] = (M, axis_point(palm.x))
for f0, f1 in ((W, I), (I, F)):
    flips = [n for n in names if PW[n][0].dot((PI if f1 == I else PF)[n][0]) < 0.0] if f0 == W else [n for n in names if PI[n][0].dot(PF[n][0]) < 0.0]
    if flips:
        print(f"[refine] note: opposite quaternion signs between {f0} and {f1} on {flips}")

# ---- the finish and everything after it move SHIFT frames later
for ob in (arm, club):
    for fc in fcurves(ob):
        for k in fc.keyframe_points:
            if k.co[0] >= F - 0.5:
                k.co[0] += SHIFT
                k.handle_left[0] += SHIFT
                k.handle_right[0] += SHIFT
        fc.update()
for m in sc.timeline_markers:
    if m.frame >= F:
        m.frame += SHIFT
sc.frame_end += SHIFT
F2 = F + SHIFT

# ---- the plan: frame -> ((body path, k), (arms path, k)); "down" = windup -> impact, "follow" = impact -> finish
plan = {}
for f in range(W + 1, I):
    t = (f - W) / float(I - W)
    plan[f] = (("down", t ** 1.3), ("down", t ** 2.0))          # the body leads, the arms and the club whip in late
plan[I + 1] = (("follow", 0.10), ("down", 1.0 - REB))          # the bump: the club and the arms knocked back, the body keeps going
plan[I + 2] = (("follow", 0.19), ("follow", 0.03))
FT0 = I + 2
for f in range(FT0 + 1, F2):
    u = (f - FT0) / float(F2 - FT0)
    e = 1.0 - (1.0 - u) ** 2                                       # the follow-through slowing into the finish
    plan[f] = (("follow", 0.19 + 0.81 * e), ("follow", 0.03 + 0.97 * e))
ARMS = {n for n in names if n.startswith(("LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand"))}
CHAIN = ("RightArm", "RightForeArm", "RightHand")


def pose_on(n, path, k):
    q0, l0 = (PW if path == "down" else PI)[n]
    q1, l1 = (PI if path == "down" else PF)[n]
    if q0.dot(q1) < 0.0:
        q1 = -q1
    return q0.slerp(q1, k), l0.lerp(l1, k)


prev = {n: PW[n][0].copy() for n in names}
for f in sorted(plan):
    for n in names:
        path, k = plan[f][1] if n in ARMS else plan[f][0]
        q, loc = pose_on(n, path, k)
        if prev[n].dot(q) < 0.0:
            q.negate()
        prev[n] = q
        pb = arm.pose.bones[PX + n]
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=f)
        if n == "Hips":
            pb.location = loc
            pb.keyframe_insert("location", frame=f)
    if f == I - 1:
        prev = {n: (PI[n][0] if PI[n][0].dot(prev[n]) >= 0 else -PI[n][0]) for n in names}

# ---- the right hand glued: its place on the club interpolated between his stops (about the handle's axis), the arm solved to it


def rel_between(f0, f1, k):
    (A, pA), (B, pB) = rels[f0], rels[f1]
    RA, RB = A.to_3x3().normalized(), B.to_3x3().normalized()
    qa, qb = RA.to_quaternion(), RB.to_quaternion()
    if qa.dot(qb) < 0.0:
        qb.negate()
    R = qa.slerp(qb, k).to_matrix()
    o = (RA.transposed() @ (A.translation - pA)).lerp(RB.transposed() @ (B.translation - pB), k)
    M = R.to_4x4()
    M.translation = pA.lerp(pB, k) + R @ o
    return M


rest_head = {n: arm.data.bones[PX + n].head_local.copy() for n in names}


def local(P, n):
    p = rig.parent[n]
    return (rig.R[n].transposed() @ rig.R[p] @ P[p].transposed() @ P[n]).to_quaternion()


targets = {}
prevc = {n: PW[n][0].copy() for n in CHAIN}
for f in sorted(plan):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    path, k = plan[f][1]
    rel = rel_between(W, I, k) if path == "down" else rel_between(I, F, k)
    T = club.matrix_world @ rel
    targets[f] = T
    P = {n: arm.pose.bones[PX + n].matrix.to_3x3().normalized() for n in names}
    pos = {n: arm.pose.bones[PX + n].head.copy() for n in names}
    reach = tpl._place_arm(P, pos, rest_head, "Right", T.to_3x3().normalized(), T.translation, pos["RightForeArm"] - pos["RightArm"])
    for n in CHAIN:
        q = local(P, n)
        if prevc[n].dot(q) < 0.0:
            q.negate()
        prevc[n] = q
        pb = arm.pose.bones[PX + n]
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=f)
    if f == I - 1:
        prevc = {n: (PI[n][0] if PI[n][0].dot(prevc[n]) >= 0 else -PI[n][0]) for n in CHAIN}
    if reach > 0.995:
        print(f"[refine] {f}: the right arm at full reach ({reach:.3f})")

# ---- the check: the right hand where it was asked at every frame; his stops unchanged; the club's speed
worst_p, worst_a = 0.0, 0.0
for f in sorted(plan):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    H = arm.pose.bones[PX + "RightHand"].matrix
    worst_p = max(worst_p, (H.translation - targets[f].translation).length)
    worst_a = max(worst_a, math.degrees(H.to_quaternion().rotation_difference(targets[f].to_quaternion()).angle))
moved = 0.0
for f, P0 in ((W, PW), (I, PI), (F2, PF)):
    P1 = basis(f)
    moved = max(moved, max(math.degrees(P0[n][0].rotation_difference(P1[n][0]).angle) for n in names))
print(f"[refine] the right hand within {worst_p * 1000:.2f} mm / {worst_a:.2f} deg of its glued place at every frame {min(plan)}-{max(plan)}; "
      f"his stops {W}, {I}, {F2} moved at most {moved:.4f} deg")
tip_prev = None
line = []
for f in range(W - 1, F2 + 3):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    tip = club.matrix_world @ Vector((0.354, 0.0, 0.0105))
    if tip_prev is not None:
        line.append(f"{f}:{(tip - tip_prev).length * 1000:.0f}")
    tip_prev = tip
print("[refine] the club's tip, mm per frame:", " ".join(line))
sc.frame_set(I + 1)
bpy.context.view_layer.update()
t16 = club.matrix_world @ Vector((0.354, 0.0, 0.0105))
sc.frame_set(I)
bpy.context.view_layer.update()
t15 = club.matrix_world @ Vector((0.354, 0.0, 0.0105))
print(f"[refine] the bump: the tip knocked back {(t16 - t15).length * 1000:.0f} mm at {I + 1}")
sc.frame_set(sc.frame_start)
tpl.lock_locations(arm)
bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
print(f"[refine] -> {out} (frames {sc.frame_start}-{sc.frame_end}, markers {sorted((m.frame, m.name) for m in sc.timeline_markers)})")
