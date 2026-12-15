#!/usr/bin/env python3
"""Fit an enemy's hands to the Agent's skeleton, as a BYTE edit of its finished .glb (ENEMIES_MASTER_PLAN §12.12).

A thug wears the Agent's skeleton, and Tripo drew some of them with smaller hands: the finger bones then stick out past the skin and
curling them barely moves a finger. Each hand is grown about its wrist (easing in over the first 2 cm) to the Agent's reach, and its
weights are read again from the Agent's hand, nearest points. UVs, textures and every other vertex keep their bytes.

Usage: glb_fit_hands.py <enemy.glb> <agent_light.glb> <out.glb>      (prints each hand's factor; under 1.08 it is left alone)
"""
import sys

import numpy as np

from glb_add_morph import read_glb, write_glb

DTYPE = {5121: "<u1", 5123: "<u2", 5126: "<f4"}
COUNT = {"SCALAR": 1, "VEC3": 3, "VEC4": 4, "MAT4": 16}
RAMP_M = 0.02
LEAVE_UNDER = 1.08


def view_of(doc, blob, index):
    """A writable view of an accessor (interleaved or not) over the blob."""
    a = doc["accessors"][index]
    v = doc["bufferViews"][a["bufferView"]]
    dtype = np.dtype(DTYPE[a["componentType"]])
    n = COUNT[a["type"]]
    stride = v.get("byteStride") or n * dtype.itemsize
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    size = (a["count"] - 1) * stride + n * dtype.itemsize
    return np.ndarray((a["count"], n), dtype=dtype, buffer=memoryview(blob)[start:start + size], strides=(stride, dtype.itemsize))


def load(path):
    doc, blob = read_glb(path)
    skin = doc["skins"][0]
    names = [doc["nodes"][n]["name"].split(":")[-1] for n in skin["joints"]]
    ibm = view_of(doc, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    bind = {n: np.linalg.inv(m)[:3, 3] for n, m in zip(names, ibm)}
    prims = [p["attributes"] for m in doc["meshes"] for p in m["primitives"] if "JOINTS_0" in p["attributes"]]
    return doc, blob, names, bind, prims


def weights_of(doc, blob, attr, joints):
    """(n, joints) dense weights of one primitive."""
    j = view_of(doc, blob, attr["JOINTS_0"]).astype(int)
    w = view_of(doc, blob, attr["WEIGHTS_0"]).astype(float)
    w = w / w.sum(1, keepdims=True)
    dense = np.zeros((len(j), joints))
    np.add.at(dense, (np.arange(len(j))[:, None], j), w)
    return dense


def reach(points, wrist):
    return np.sort(np.linalg.norm(points - wrist, axis=1))[-3:].mean()


def main():
    enemy_path, agent_path, out_path = sys.argv[1:4]
    doc, blob, names, bind, prims = load(enemy_path)
    adoc, ablob, anames, abind, aprims = load(agent_path)
    apos = np.vstack([view_of(adoc, ablob, a["POSITION"]) for a in aprims]).astype(float)
    adense = np.vstack([weights_of(adoc, ablob, a, len(anames)) for a in aprims])
    remap = [names.index(n) for n in anames]
    ashared = np.zeros((len(apos), len(names)))
    ashared[:, remap] = adense

    pos = [view_of(doc, blob, a["POSITION"]) for a in prims]
    dense = [weights_of(doc, blob, a, len(names)) for a in prims]
    everything = np.vstack(pos).astype(float)
    all_dense = np.vstack(dense)
    for side in ("Left", "Right"):
        hand = np.array([n.startswith(side + "Hand") for n in names])
        wrist = bind[side + "Hand"]
        mine = everything[all_dense[:, hand].sum(1) > 0.5]
        theirs_mask = ashared[:, hand].sum(1) > 0.5
        theirs = apos[theirs_mask]
        factor = reach(theirs, abind[side + "Hand"]) / reach(mine, wrist)
        print(f"[glb_fit_hands] {side}: skin reaches {reach(mine, wrist):.4f}, the Agent's {reach(theirs, abind[side + 'Hand']):.4f}: x{factor:.3f}")
        if factor < LEAVE_UNDER:
            continue
        axis = bind[side + "HandMiddle1"] - wrist
        axis /= np.linalg.norm(axis)
        shift = wrist - abind[side + "Hand"]
        ## ...and turned about the wrist onto the Agent's hand (rotation only, nearest points), so finger lies along finger bone
        target = theirs + shift - wrist
        cloud = (mine - wrist) * factor
        turn = np.eye(3)
        for _ in range(30):
            now = cloud @ turn.T
            dist = ((now[:, None, :] - target[None, :, :]) ** 2).sum(2)
            a_ = np.vstack([now, now[dist.argmin(0)]])          # each to its nearest, both ways
            b_ = np.vstack([target[dist.argmin(1)], target])
            u_, _s, vt = np.linalg.svd(a_.T @ b_)
            fix = vt.T @ np.diag([1.0, 1.0, np.sign(np.linalg.det(vt.T @ u_.T))]) @ u_.T
            turn = fix @ turn
        angle = np.degrees(np.arccos(np.clip((np.trace(turn) - 1.0) / 2.0, -1.0, 1.0)))
        print(f"[glb_fit_hands] {side}: turned {angle:.1f} deg about the wrist")
        for k, attr in enumerate(prims):
            p = pos[k].astype(float)
            hw = dense[k][:, hand].sum(1)
            u = np.clip((p - wrist) @ axis / RAMP_M, 0.0, 1.0)
            ease = u * u * (3 - 2 * u)
            grow = 1.0 + (factor - 1.0) * ease * np.minimum(1.0, hw * 2.0)
            moved = wrist + (p - wrist) * grow[:, None]
            moved = moved + ((moved - wrist) @ turn.T - (moved - wrist)) * (ease * np.minimum(1.0, hw * 2.0))[:, None]
            touched = hw > 0.0
            pos[k][touched] = moved[touched]
            again = np.where(hw > 0.5)[0]
            near = theirs + shift
            jw = view_of(doc, blob, attr["JOINTS_0"])
            ww = view_of(doc, blob, attr["WEIGHTS_0"])
            for i in again:
                d = np.linalg.norm(near - moved[i], axis=1)
                three = np.argsort(d)[:3]
                inv = 1.0 / (d[three] + 1e-4)
                new = (ashared[theirs_mask][three] * inv[:, None]).sum(0) / inv.sum()
                mix = dense[k][i] * (1.0 - ease[i]) + new * ease[i]
                top = np.argsort(mix)[::-1][:4]
                w = mix[top] / mix[top].sum()
                jw[i] = np.where(w > 0, top, 0)
                if ww.dtype == np.float32:
                    ww[i] = w
                else:
                    full = np.iinfo(ww.dtype).max
                    q = np.round(w * full).astype(int)
                    q[0] += full - q.sum()
                    ww[i] = q
    for k, attr in enumerate(prims):
        acc = doc["accessors"][attr["POSITION"]]
        acc["min"] = [float(v) for v in pos[k].min(0)]
        acc["max"] = [float(v) for v in pos[k].max(0)]
    del pos
    write_glb(out_path, doc, blob)
    print(f"[glb_fit_hands] wrote {out_path}")


if __name__ == "__main__":
    main()
