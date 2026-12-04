"""MOVEMENT_MASTER_PLAN §11.6 — the CLUBS' draw timelines (M2: the seven bats 25-31 of `family_lab.py`'s group `M2_CLUBS`).

The Director posed the first one by hand, `SEQ_draw_club_25_MALE.blend` (2026-12-03): the long guns' lapel draw, the club coming out
upside down in the LEFT hand, to the centre, the wrist turning it up, both hands meeting at the `grip` stop, the arms free (FK, the club
riding the LeftHand bone). His rulings the same evening:
  - "O movimento do draw vai servir pra todos os outros bastões (sai de ponta cabeça da lapela, segurado pela mão esquerda, vai pro
    centro, gira o pulso e vira pra cima, e as duas mãos se encontram. O casaco não muda. Pode copiar tudo como está pros demais
    bastões, com exceção do último frame (grip), usando a pose da família de bastões pra cada um."
  - "Tive que mudar um pouco a última pegada no grip. Vamos usar ela como fonte de posição base das outras animações pra esse bastão."

A club's timeline is named by its family number (`draw_club_<nn>`: the number he judges the clubs by), its weapon row by its model
(`weapons/<id>.json`, `model.draw` = `draw_club_<nn>`).

  blender -b --python club_draw.py -- copies <SEQ_draw_club_25 .blend> <FAMILY_M2_CLUBS_alert .blend> <out dir> [nn ...]
      SEQ_draw_club_<nn>_<FIG>.blend for each club (26-31 by default): his first timeline AS IT IS (every bone key, the coat's keys, the
      markers, the club's keys in the hand), club nn in its place, riding the LeftHand bone at its OWN family grip (its place in Agent nn's
      left hand in the alert line, carried by the change he made to the first club's place in the hand, frame by frame), and the last frame
      (`grip`) Agent nn's family pose, every bone. The club object is already the read-back's `PROP_<id>`. Never over a file that exists.
  blender -b --python club_draw.py -- prepare <SEQ_draw_club_<nn> .blend> <out .blend> [<markers from .blend>]
      A copy ready for `tripo_pose_lab.py sequence`: the club object named `PROP_<id>` with its bone (`lab_bone`) and the timeline's
      `lab_props`, for a timeline whose club still carries the lab's name (the first one: `GUN_25 ...`). The Director's file is only read.
      With a third file (the first timeline), a timeline that LOST its markers gets that one's back in the copy (the read-back rests a
      stop only at a marker: without them the lapel would pass); one that has markers keeps its own. Said loudly either way.
  blender -b --python club_draw.py -- smooth <SEQ_draw_club_<nn> .blend> <out .blend> [<from> <to> <key> ...]   (default 16 26 19 22)
      THE TURN EVENED OUT (the Director, 2026-12-03, on the 28: "O movimento do giro do center até chegar no grip está meio duro, veja se
      consegue deixar mais suave nas chaves 19 e 22"). Measured on his 28 as Blender plays it: the club turned 96 degrees over 16-19, 147
      over 19-22 (up to 59 a frame) and 59 over 22-26, the far end of the club braking from 21 to 5 cm a frame across 21-22. The keys
      between <from> and <to> are moved ALONG HIS PATH: each takes the whole pose (every bone, the Hips' place, the club's place in the
      hand) his curves give at the moment the club has turned an equal share of the whole turn (thirds for two keys), and the curves pass
      through them (AUTO handles: AUTO_CLAMPED rests every channel at its extremes, MOVEMENT §11.9 rule 5). The path is his; only how
      fast it is travelled changes. Prints the turn per frame before and after. Never over a file that exists or over the input.

  blender -b --python club_draw.py -- idle <SEQ_draw_club_<nn> .blend> <FAMILY_M2_CLUBS_alert .blend> <out .blend>
      THE CLUB IDLE (the Director, 2026-12-04, "Agora o idle com bastão"; his ruling of 12-03: the idle starts from his grip at 26). The
      alert line's loop (Agent nn's: the idle's 90->359 cycle as frames 1-269, the legs, the Hips, the trunk, neck and head and the
      shoulders keyed, the arms not) carried onto his grip: each keyed bone at frame f = his grip's rotation times the loop's turn since
      its frame 1 (grip @ a1^-1 @ af), the Hips' place his grip's plus the loop's move since frame 1; the arms, hands and fingers and the
      club's place in the hand are his grip's, held. So frame 1 IS his grip (the draw ends where the loop starts) and the club rides the
      chest's sway. The coat's keys are held at their grip values. Never over a file that exists.

The model id is the source file's name, lowered (`Baseball_Bat-i2JCd3w8gh.glb` -> `baseball_bat_i2jcd3w8gh`, an `_edit` copy the same id);
`tripo_pose_lab.PROP_GLB[<id>]` must be that source (the read-back loads the model from there).
"""
import bpy, sys, os, re, json, math
from mathutils import Matrix

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset_generation", "tripo"))
import tripo_pose_lab as tpl   # noqa: E402

P = "mixamorig:"
HAND = "LeftHand"
NUMS = ["25", "26", "27", "28", "29", "30", "31"]


def fail(msg):
    print(f"[club_draw] ERROR: {msg}")
    sys.exit(1)


def model_id(source):
    """The weapon id of a club's source glb: its file name, `_edit` dropped, lowered, every other run of characters one underscore."""
    base = os.path.splitext(os.path.basename(source))[0]
    base = re.sub(r"_edit$", "", base)
    return re.sub(r"[^a-z0-9]+", "_", base.lower()).strip("_")


def bags(idb):
    ad = idb.animation_data
    if ad is None or ad.action is None:
        return []
    return [cb for lay in ad.action.layers for st in lay.strips for cb in st.channelbags]


def club_of(rig):
    """The club on the timeline: the one object riding a hand bone of the armature (a lab `GUN_` or a read-back `PROP_`)."""
    found = [o for o in bpy.data.objects if o.parent is rig and o.parent_type == "BONE" and o.name.startswith(("GUN_", "PROP_"))]
    if len(found) != 1:
        fail(f"expected one club on the armature's hand, found {[o.name for o in found]}")
    return found[0]


def hand_world(rig):
    return rig.matrix_world @ rig.pose.bones[P + HAND].matrix


def mute_hide(obj, mute):
    """A hidden object is not re-evaluated by Blender (its matrix goes stale): its visibility curves are muted while it is measured."""
    for cb in bags(obj):
        for fc in cb.fcurves:
            if fc.data_path.startswith("hide"):
                fc.mute = mute


def check_source(club):
    source = club.get("lab_source", "")
    if not source:
        fail(f"{club.name} carries no `lab_source`: its model cannot be named")
    wid = model_id(source)
    if os.path.normpath(os.path.join(ROOT, source)) != os.path.normpath(tpl.PROP_GLB.get(wid, "")):
        fail(f"tripo_pose_lab.PROP_GLB['{wid}'] must be {source} (the read-back loads the model from there)")
    return wid


def as_read_back(rig, club, wid, nn):
    club.name = "PROP_" + wid
    club["lab_bone"] = HAND
    rig["lab_props"] = json.dumps([wid])
    rig["lab_pose"] = "draw_club_" + nn


def prepare(blend, out, markers_from=None):
    if os.path.exists(out):
        fail(f"{out} exists")
    marks = None
    if markers_from:
        bpy.ops.wm.open_mainfile(filepath=markers_from)
        marks = {m.name: m.frame for m in bpy.context.scene.timeline_markers}
        if not marks:
            fail(f"{os.path.basename(markers_from)} has no markers to give")
    bpy.ops.wm.open_mainfile(filepath=blend)
    sc = bpy.context.scene
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    club = club_of(rig)
    if club.parent_bone != P + HAND:
        fail(f"{club.name} rides {club.parent_bone}, the clubs ride {P + HAND}")
    wid = check_source(club)
    m = re.search(r"draw_club_(\d+)", os.path.basename(blend))
    as_read_back(rig, club, wid, m.group(1) if m else "")
    if marks is not None:
        own = {mk.name: mk.frame for mk in sc.timeline_markers}
        if own:
            print(f"[club_draw] {os.path.basename(blend)} keeps its own markers {own}")
        else:
            if max(marks.values()) != sc.frame_end:
                fail(f"the markers of {os.path.basename(markers_from)} end at {max(marks.values())}, this timeline at {sc.frame_end}")
            for name, f in marks.items():
                sc.timeline_markers.new(name, frame=f)
            print(f"[club_draw] {os.path.basename(blend)} had NO markers: {marks} put back in the copy, from {os.path.basename(markers_from)}")
    bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
    print(f"[club_draw] {os.path.basename(blend)} -> {out}: the club is PROP_{wid} on {HAND}")


def copies(first, family, out_dir, nums):
    # the family's grips: each Agent's pose at the alert loop's first frame, its club's place in its left hand
    bpy.ops.wm.open_mainfile(filepath=family)
    sc = bpy.context.scene
    sc.frame_set(1)
    bpy.context.view_layer.update()
    fam = {}
    for nn in nums:
        gun = next((o for o in bpy.data.objects if o.name.startswith("GUN_" + nn + " ")), None)
        if gun is None or gun.parent is None or gun.parent_bone != P + HAND:
            fail(f"{os.path.basename(family)}: no GUN_{nn} on an Agent's {HAND}")
        arm = gun.parent
        if any(pb.rotation_mode != "QUATERNION" for pb in arm.pose.bones):
            fail(f"{os.path.basename(family)}: Agent {nn} has a bone in an Euler mode")
        fam[nn] = {"name": gun.name, "wid": check_source(gun),
                   "rel": hand_world(arm).inverted() @ gun.matrix_world,
                   "rot": {pb.name: pb.rotation_quaternion.copy() for pb in arm.pose.bones},
                   "hips": arm.pose.bones[P + "Hips"].location.copy()}

    # the first club's keys in the hand, as he left them
    bpy.ops.wm.open_mainfile(filepath=first)
    sc = bpy.context.scene
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    club = club_of(rig)
    markers = {m.name: m.frame for m in sc.timeline_markers}
    grip = markers.get("grip", sc.frame_end)
    if grip != sc.frame_end:
        fail(f"the `grip` marker is at {grip}, the timeline ends at {sc.frame_end}: the grip is the draw's last frame")
    frames = sorted({round(k.co[0]) for cb in bags(club) for fc in cb.fcurves for k in fc.keyframe_points})
    mute_hide(club, True)
    rel, hidden = {}, {}
    for f in frames:
        sc.frame_set(f)
        bpy.context.view_layer.update()
        rel[f] = hand_world(rig).inverted() @ club.matrix_world
    mute_hide(club, False)
    for f in frames:
        sc.frame_set(f)
        hidden[f] = (club.hide_viewport, club.hide_render)
    lift = {f: rel[f] @ rel[grip].inverted() for f in frames}    # his change of the club's place in the hand, relative to the grip

    for nn in nums:
        out = os.path.join(out_dir, os.path.basename(first).replace("club_25", "club_" + nn))
        if out == first or os.path.exists(out):
            fail(f"{out} exists: it may hold the Director's work and is never rebuilt")
        bpy.ops.wm.open_mainfile(filepath=first)
        sc = bpy.context.scene
        rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
        old = club_of(rig)
        cols = list(old.users_collection)
        bpy.data.objects.remove(old)
        with bpy.data.libraries.load(family) as (src, dst):
            dst.objects = [fam[nn]["name"]]
        new = dst.objects[0]
        for c in cols:
            c.objects.link(new)
        new.animation_data_clear()
        new.parent = rig
        new.parent_type = "BONE"
        new.parent_bone = P + HAND
        new.matrix_parent_inverse.identity()
        new.rotation_mode = "QUATERNION"
        # the grip: Agent nn's family pose, every bone (keyed over the first club's grip)
        sc.frame_set(grip - 1)
        bpy.context.view_layer.update()
        before = {pb.name: pb.rotation_quaternion.copy() for pb in rig.pose.bones}
        for pb in rig.pose.bones:
            q = fam[nn]["rot"][pb.name].copy()
            if before[pb.name].dot(q) < 0.0:
                q.negate()   # the same turn on the near side of the sphere: the in-between takes the short way
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=grip)
        hb = rig.pose.bones[P + "Hips"]
        hb.location = fam[nn]["hips"]
        hb.keyframe_insert("location", frame=grip)
        # the club in the left hand at every key of the first club: its own family place, moved as he moved the first one in the hand
        for f in frames:
            sc.frame_set(f)
            bpy.context.view_layer.update()
            new.matrix_world = hand_world(rig) @ lift[f] @ fam[nn]["rel"]
            new.hide_viewport, new.hide_render = hidden[f]
            for path in ("location", "rotation_quaternion", "scale", "hide_viewport", "hide_render"):
                new.keyframe_insert(path, frame=f)
        for cb in bags(new):
            for fc in cb.fcurves:
                if fc.data_path.startswith("hide"):
                    for k in fc.keyframe_points:
                        k.interpolation = "CONSTANT"
        as_read_back(rig, new, fam[nn]["wid"], nn)
        # the check: at the grip the body is Agent nn's and the club sits in the left hand where it sits in the family line
        sc.frame_set(grip)
        bpy.context.view_layer.update()
        body = max(min((pb.rotation_quaternion - fam[nn]["rot"][pb.name]).magnitude, (pb.rotation_quaternion + fam[nn]["rot"][pb.name]).magnitude)
                   for pb in rig.pose.bones)
        here = hand_world(rig).inverted() @ new.matrix_world
        place = max(abs(x) for row in (here - fam[nn]["rel"]) for x in row)
        sc.frame_set(1)
        tpl.lock_locations(rig)
        bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
        print(f"[club_draw] {os.path.basename(out)}: PROP_{fam[nn]['wid']} on {HAND}, keys {frames}; at the grip ({grip}) the body is off "
              f"Agent {nn}'s by {body:.1e} and the club off its family place by {place:.1e}")


def turn_path(sc, club, a, b, steps=8):
    """The club's turn from frame a to b as Blender plays it: [(frame, degrees turned since a)], one sample every 1/steps of a frame."""
    out, prev, total = [], None, 0.0
    for i in range((b - a) * steps + 1):
        f = a + i / steps
        sc.frame_set(int(f), subframe=f - int(f))
        bpy.context.view_layer.update()
        q = club.matrix_world.to_3x3().normalized().to_quaternion()
        if prev is not None:
            total += math.degrees(2.0 * math.acos(min(1.0, abs(prev.dot(q)))))
        out.append((f, total))
        prev = q
    return out


def at_share(path, share):
    """The frame at which the turn reaches `share` of its whole (linear between samples)."""
    goal = share * path[-1][1]
    for (f0, s0), (f1, s1) in zip(path, path[1:]):
        if s1 >= goal:
            return f0 + (f1 - f0) * ((goal - s0) / (s1 - s0) if s1 > s0 else 0.0)
    return path[-1][0]


def per_frame(path, a, b):
    at = dict(path)
    return [round(at[f + 1] - at[f], 1) for f in range(a, b)]


def smooth(src, out, a, b, keys):
    if os.path.exists(out) or os.path.realpath(out) == os.path.realpath(src):
        fail(f"{out} exists or is the input: a timeline is never written over")
    if not keys or not (a < min(keys) and max(keys) < b) or sorted(keys) != keys:
        fail(f"the keys {keys} must ascend strictly between {a} and {b}")
    bpy.ops.wm.open_mainfile(filepath=src)
    sc = bpy.context.scene
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    club = club_of(rig)
    if club.rotation_mode != "QUATERNION" or any(pb.rotation_mode != "QUATERNION" for pb in rig.pose.bones):
        fail("a bone or the club turns in an Euler mode")
    mute_hide(club, True)
    before = turn_path(sc, club, a, b)
    taus = [at_share(before, (i + 1) / (len(keys) + 1)) for i in range(len(keys))]
    # each key's new pose: his curves at the moment the club has turned its share
    poses = {}
    for k, tau in zip(keys, taus):
        sc.frame_set(int(tau), subframe=tau - int(tau))
        bpy.context.view_layer.update()
        poses[k] = {"rot": {pb.name: pb.rotation_quaternion.copy() for pb in rig.pose.bones},
                    "hips": rig.pose.bones[P + "Hips"].location.copy(),
                    "club": (club.location.copy(), club.rotation_quaternion.copy(), club.scale.copy())}
    for k in keys:
        for pb in rig.pose.bones:
            pb.rotation_quaternion = poses[k]["rot"][pb.name]
            pb.keyframe_insert("rotation_quaternion", frame=k)
        hb = rig.pose.bones[P + "Hips"]
        hb.location = poses[k]["hips"]
        hb.keyframe_insert("location", frame=k)
        club.location, club.rotation_quaternion, club.scale = poses[k]["club"]
        club.hide_viewport = club.hide_render = False
        for path in ("location", "rotation_quaternion", "scale", "hide_viewport", "hide_render"):
            club.keyframe_insert(path, frame=k)
    n = 0
    for ob in (rig, club):
        for cb in bags(ob):
            for fc in cb.fcurves:
                for kp in fc.keyframe_points:
                    if fc.data_path.startswith("hide"):
                        kp.interpolation = "CONSTANT"
                    elif round(kp.co[0]) in keys and kp.interpolation == "BEZIER":
                        kp.handle_left_type = kp.handle_right_type = "AUTO"
                        n += 1
                fc.update()
    after = turn_path(sc, club, a, b)
    # the check: at each key the body and the club are his path's at its moment
    worst = 0.0
    for k in keys:
        sc.frame_set(k)
        bpy.context.view_layer.update()
        worst = max([worst] + [min((pb.rotation_quaternion - poses[k]["rot"][pb.name]).magnitude,
                                   (pb.rotation_quaternion + poses[k]["rot"][pb.name]).magnitude) for pb in rig.pose.bones])
    mute_hide(club, False)
    sc.frame_set(1)
    tpl.lock_locations(rig)
    bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
    print(f"[club_draw] {os.path.basename(src)} -> {out}: the keys {keys} take his path's poses at "
          f"{[round(t, 2) for t in taus]} (the club's turn in {len(keys) + 1} equal shares of {before[-1][1]:.0f} degrees over {a}-{b}); "
          f"{n} keys pass through; at the keys off his path by {worst:.1e}")
    print(f"[club_draw] the turn per frame {a}-{b}, before: {per_frame(before, a, b)}")
    print(f"[club_draw] the turn per frame {a}-{b}, after:  {per_frame(after, a, b)} (whole {after[-1][1]:.0f} degrees)")


def idle(draw, line, out):
    if os.path.exists(out):
        fail(f"{out} exists")
    m = re.search(r"draw_club_(\d+)", os.path.basename(draw))
    if not m:
        fail(f"{draw} is not a draw_club_<nn> timeline")
    nn = m.group(1)
    # the loop: Agent nn of the alert line, its keyed bones frame by frame
    bpy.ops.wm.open_mainfile(filepath=line)
    sc = bpy.context.scene
    gun = next((o for o in bpy.data.objects if o.name.startswith("GUN_" + nn)), None)
    if gun is None:
        fail(f"no GUN_{nn} in {os.path.basename(line)}")
    arm = gun.parent
    keyed = sorted({cb_fc.data_path.split('"')[1] for cb in bags(arm) for cb_fc in cb.fcurves if cb_fc.data_path.startswith("pose.bones")})
    f0, f1 = int(sc.frame_start), int(sc.frame_end)
    loop = []
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        loop.append(({b: arm.pose.bones[b].rotation_quaternion.copy() for b in keyed}, arm.pose.bones[P + "Hips"].location.copy()))
    # his grip: the draw's last frame
    bpy.ops.wm.open_mainfile(filepath=draw)
    sc = bpy.context.scene
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    club = club_of(rig)
    if any(pb.rotation_mode != "QUATERNION" for pb in rig.pose.bones):
        fail("a bone turns in an Euler mode")
    grip_f = int(sc.frame_end)
    sc.frame_set(grip_f)
    grip = {pb.name: pb.rotation_quaternion.copy() for pb in rig.pose.bones}
    grip_hips = rig.pose.bones[P + "Hips"].location.copy()
    club_at = (club.location.copy(), club.rotation_quaternion.copy() if club.rotation_mode == "QUATERNION" else None,
               club.rotation_euler.copy(), club.scale.copy())
    off = max(min((grip[b] - loop[0][0][b]).magnitude, (grip[b] + loop[0][0][b]).magnitude) for b in keyed)
    shapes = []
    for o in bpy.data.objects:
        if o.type == "MESH" and o.data.shape_keys and o.data.shape_keys.animation_data:
            vals = {kb.name: kb.value for kb in o.data.shape_keys.key_blocks}
            o.data.shape_keys.animation_data_clear()
            for kb in o.data.shape_keys.key_blocks:
                kb.value = vals[kb.name]
            shapes.append(o.name)
    for o in bpy.data.objects:
        if o is not rig and o is not club and o.animation_data and o.animation_data.action:
            print(f"[club_draw] note: {o.name} keeps its own keys")
    rig.animation_data_clear()
    club.animation_data_clear()
    club.location = club_at[0]
    if club_at[1] is not None:
        club.rotation_quaternion = club_at[1]
    else:
        club.rotation_euler = club_at[2]
    club.scale = club_at[3]
    club.hide_viewport = club.hide_render = False
    for m_ in list(sc.timeline_markers):
        sc.timeline_markers.remove(m_)
    a1, h1 = loop[0]
    for i, (af, hf) in enumerate(loop):
        f = 1 + i
        for pb in rig.pose.bones:
            if pb.name in af:
                pb.rotation_quaternion = grip[pb.name] @ a1[pb.name].inverted() @ af[pb.name]
                pb.keyframe_insert("rotation_quaternion", frame=f)
            elif i in (0, len(loop) - 1):
                pb.rotation_quaternion = grip[pb.name]
                pb.keyframe_insert("rotation_quaternion", frame=f)
        hb = rig.pose.bones[P + "Hips"]
        hb.location = grip_hips + (hf - h1)
        hb.keyframe_insert("location", frame=f)
    sc.frame_start, sc.frame_end = 1, len(loop)
    rig["lab_pose"] = "idle_club_" + nn
    sc.frame_set(1)
    tpl.lock_locations(rig)
    bpy.ops.wm.save_as_mainfile(filepath=out, copy=True)
    print(f"[club_draw] {os.path.basename(draw)} (grip at {grip_f}) + Agent {nn}'s loop of {os.path.basename(line)} ({f0}-{f1}, "
          f"{len(keyed)} bones) -> {out}: frames 1-{len(loop)}; the line's frame 1 off his grip by {off:.2e} on those bones; "
          f"coat keys held on {shapes}")


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if not a:
        fail(__doc__)
    if a[0] == "copies" and len(a) >= 4:
        copies(a[1], a[2], a[3], a[4:] or NUMS[1:])
    elif a[0] == "prepare" and len(a) in (3, 4):
        prepare(a[1], a[2], a[3] if len(a) == 4 else None)
    elif a[0] == "smooth" and (len(a) == 3 or len(a) >= 6):
        a_, b_, keys = (int(a[3]), int(a[4]), [int(x) for x in a[5:]]) if len(a) >= 6 else (16, 26, [19, 22])
        smooth(a[1], a[2], a_, b_, keys)
    elif a[0] == "idle" and len(a) == 4:
        idle(a[1], a[2], a[3])
    else:
        fail(__doc__)


main()
