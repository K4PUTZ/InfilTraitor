#!/usr/bin/env python3
"""The pack under the coat: a low, soft bump on the back of the Agent's `Outfit_Coat`, as the morph `PackBump` (Director, 2026-12-26: "um pequeno calombo no
casaco ... bem mais compacto [que a mochila] ... com as bordas suavizadas"; the faction's emblem must not be distorted). `TripoFigure.wear` sets it on a figure that has the pack.

A BYTE edit of the finished light GLB (ACTOR D108), run after `glb_add_morph.py`: a rebuild of the Agent loses it as it loses the draw's keys. Two steps:
  1. the triangles of the coat's OUTER wall under the bump are split until no edge is longer than EDGE_M. A split is the middle of an edge in every attribute and in every
     morph, so at rest and in every key the coat keeps its shape. Run again, it finds nothing left to split;
  2. `PackBump` moves them straight back by HEIGHT over a flat top, falling to nothing over a soft slope. The whole of the emblem's art lies on the flat top: it is carried back,
     not bent, and the tool stops if any of it does not;
  3. what lies on it moves as one piece (the Director, 2026-12-26: the emblem on the female's coat was "ligeiramente distorcido"): its points followed the arms and even a thigh, each by
     its own share, and lay on small creases. There the skin goes to the spine alone, by height, the coat's keys lose their wrinkles and the bump its creases, all of it fading out down the slope.

  python3 tools/asset_generation/tripo/glb_pack_bump.py            both figures, in place; then let Godot import them
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
sys.path.insert(0, HERE)
import glb_add_morph as glb  # noqa: E402

glb.TYPE_COUNT.update({"VEC2": 2, "VEC4": 4})
NAME, COAT = "PackBump", "Outfit_Coat"
DONE = "emblem_smoothed"      # in the mesh's extras: step 3 is done once, on the coat as it was
EMBLEM = os.path.join(ROOT, "ASSETS/emblems/emblem_police.png")
EDGE_M = 0.026
HEIGHT = 0.026                # of the 1 m figure: under half of the pack's own depth
# half its width, its foot and its top on the 1 m figure, the slope included: about the outline of the pack itself (`agent_backpack.BAG`)
SHAPE = {"male": (0.084, 0.642, 0.850), "female": (0.082, 0.626, 0.812)}
SLOPE, CORNER = 0.036, 0.050


def read(doc, blob, index):
    """an accessor's values; one with no view of its own is zeros, and a sparse one is its few values laid over that"""
    acc = doc["accessors"][index]
    n, kind = glb.TYPE_COUNT[acc["type"]], glb.COMPONENT_DTYPE[acc["componentType"]]
    out = np.array(glb.accessor(doc, blob, index)) if "bufferView" in acc else np.zeros((acc["count"], n) if n > 1 else acc["count"], kind)
    if "sparse" in acc:
        few = acc["sparse"]
        def part(d, dtype, count):
            start = doc["bufferViews"][d["bufferView"]].get("byteOffset", 0) + d.get("byteOffset", 0)
            return np.frombuffer(bytes(blob[start:start + count * np.dtype(dtype).itemsize]), dtype)
        at = part(few["indices"], glb.COMPONENT_DTYPE[few["indices"]["componentType"]], few["count"])
        vals = part(few["values"], kind, few["count"] * n)
        out[at] = vals.reshape(-1, n) if n > 1 else vals
    return out


def bump(pos, fig):
    """0 outside, 1 on the flat top; a rounded rectangle seen from behind"""
    half, low, high = SHAPE[fig]
    q = np.abs(np.stack([pos[:, 0], pos[:, 1] - (low + high) / 2], 1)) - np.array([half, (high - low) / 2]) + CORNER
    inside = CORNER - np.linalg.norm(np.maximum(q, 0), axis=1) - np.minimum(q.max(1), 0)      # how far in from the edge
    t = np.clip(inside / SLOPE, 0, 1)
    return t * t * (3 - 2 * t)


def smooth(values, pos, f):
    """`values` over the flat top laid on one smooth surface of x and y; -> what that surface says at every vertex"""
    def terms(p):
        x, y = p[:, 0] / 0.1, (p[:, 1] - 0.74) / 0.1
        return np.stack([np.ones(len(p)), x, y, x * x, x * y, y * y], 1)
    on = f > 0.99
    return terms(pos) @ np.linalg.lstsq(terms(pos[on]), values[on], rcond=None)[0]


def to_the_spine(attrs, pos, f, joints):
    """the skin of the flat top on the spine alone, its shares a smooth function of the height; the slope goes from that to what it was"""
    full = np.zeros((len(pos), len(joints)))
    for k in range(4):
        np.add.at(full, (np.arange(len(pos)), attrs["JOINTS_0"][:, k]), attrs["WEIGHTS_0"][:, k])
    spine = [i for i, n in enumerate(joints) if n.split(":")[-1] in ("Spine", "Spine1", "Spine2")]
    on = f > 0.99
    line = np.stack([np.ones(len(pos)), pos[:, 1]], 1)
    share = np.clip(line @ np.linalg.lstsq(line[on], full[on][:, spine], rcond=None)[0], 0, None)
    want = np.zeros_like(full)
    want[:, spine] = share / share.sum(1, keepdims=True)
    full = full * (1 - f[:, None]) + want * f[:, None]
    touched = np.where(f > 0)[0]
    best = np.argsort(-full[touched], axis=1)[:, :4]
    w = np.take_along_axis(full[touched], best, 1)
    attrs["JOINTS_0"][touched] = best
    attrs["WEIGHTS_0"][touched] = w / w.sum(1, keepdims=True)


def outer_back(pos, tris):
    n = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    return (n[:, 2] < -0.2) & (pos[tris][:, :, 2].mean(1) < -0.045)


def split(attrs, tris, fig):
    """one round: every long edge of the outer wall that the bump touches gets its middle; the triangles on both sides follow it"""
    pos = attrs["POSITION"]
    mine = outer_back(pos, tris)
    key = {}
    where = np.array([key.setdefault(tuple(np.round(p, 6)), len(key)) for p in pos])      # a seam's two vertices are one place
    cut = set()
    for t in tris[mine]:
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
            along = pos[a] + (pos[b] - pos[a]) * np.linspace(0, 1, 9)[:, None]
            if np.linalg.norm(pos[a] - pos[b]) > EDGE_M and bump(along, fig).max() > 0:
                cut.add(frozenset((where[a], where[b])))
    if not cut:
        return attrs, tris, 0
    pairs, middle, out = [], {}, []

    def mid(a, b):
        if frozenset((where[a], where[b])) not in cut:
            return None
        k = (min(a, b), max(a, b))
        if k not in middle:
            middle[k] = len(pos) + len(pairs)
            pairs.append(k)
        return middle[k]

    for a, b, c in tris:
        m = [mid(a, b), mid(b, c), mid(c, a)]
        n = sum(x is not None for x in m)
        if n == 0:
            out.append((a, b, c))
            continue
        v = [a, b, c]
        if n == 3:
            out += [(a, m[0], m[2]), (m[0], b, m[1]), (m[2], m[1], c), (m[0], m[1], m[2])]
            continue
        while m[0] is None or (n == 2 and m[1] is None):      # turned until the cut edges come first
            v, m = v[1:] + v[:1], m[1:] + m[:1]
        if n == 1:
            out += [(v[0], m[0], v[2]), (m[0], v[1], v[2])]
        else:
            out += [(m[0], v[1], m[1]), (v[0], m[0], m[1]), (v[0], m[1], v[2])]
    p = np.array(pairs)
    grown = {}
    for name, val in attrs.items():
        if name in ("JOINTS_0", "WEIGHTS_0"):
            continue
        half = (val[p[:, 0]].astype(float) + val[p[:, 1]].astype(float)) / 2
        if name == "NORMAL":
            half /= np.maximum(np.linalg.norm(half, axis=1, keepdims=True), 1e-12)
        grown[name] = np.concatenate([val, np.round(half).astype(val.dtype) if val.dtype.kind == "u" else half.astype(val.dtype)])
    joints, weights = [], []
    for a, b in pairs:
        sums = {}
        for v in (a, b):
            for j, w in zip(attrs["JOINTS_0"][v], attrs["WEIGHTS_0"][v]):
                sums[int(j)] = sums.get(int(j), 0.0) + float(w) / 2
        best = sorted(sums.items(), key=lambda x: -x[1])[:4]
        best += [(0, 0.0)] * (4 - len(best))
        joints.append([j for j, _ in best])
        weights.append(np.array([w for _, w in best]) / sum(w for _, w in best))
    grown["JOINTS_0"] = np.concatenate([attrs["JOINTS_0"], np.array(joints, attrs["JOINTS_0"].dtype)])
    grown["WEIGHTS_0"] = np.concatenate([attrs["WEIGHTS_0"], np.array(weights, "<f4")])
    return grown, np.array(out, tris.dtype), len(pairs)


def put(doc, blob, values, like):
    """`values` as a new accessor of the kind of accessor `like`"""
    blob.extend(b"\0" * (-len(blob) % 4))
    raw = np.ascontiguousarray(values).tobytes()
    old = doc["accessors"][like]
    view = {"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw)}
    if "bufferView" in old and "target" in doc["bufferViews"][old["bufferView"]]:
        view["target"] = doc["bufferViews"][old["bufferView"]]["target"]
    doc["bufferViews"].append(view)
    blob.extend(raw)
    acc = {k: v for k, v in old.items() if k in ("componentType", "type", "normalized")}
    acc.update(bufferView=len(doc["bufferViews"]) - 1, count=len(values))
    if "min" in old:
        acc["min"], acc["max"] = [x.reshape(-1).tolist() for x in (values.min(0), values.max(0))]
    doc["accessors"].append(acc)
    return len(doc["accessors"]) - 1


def compact(doc, blob):
    """the accessors, views and bytes nothing reads any more leave the file"""
    prims = [p for m in doc["meshes"] for p in m["primitives"]]
    slots = [(p, "indices") for p in prims if "indices" in p] + [(d, k) for p in prims for d in [p["attributes"], *p.get("targets", [])] for k in d]
    slots += [(s, "inverseBindMatrices") for s in doc.get("skins", []) if "inverseBindMatrices" in s]
    slots += [(s, k) for a in doc.get("animations", []) for s in a["samplers"] for k in ("input", "output")]
    used = sorted({d[k] for d, k in slots})
    to = {a: i for i, a in enumerate(used)}
    for d, k in slots:
        d[k] = to[d[k]]
    doc["accessors"] = [doc["accessors"][a] for a in used]
    holders = [a for a in doc["accessors"] if "bufferView" in a] + [a["sparse"][k] for a in doc["accessors"] if "sparse" in a for k in ("indices", "values")] + [i for i in doc.get("images", []) if "bufferView" in i]
    views, out, new = {}, bytearray(), []
    for h in holders:
        v = h["bufferView"]
        if v not in views:
            old = doc["bufferViews"][v]
            out.extend(b"\0" * (-len(out) % 4))
            start = old.get("byteOffset", 0)
            views[v] = len(new)
            new.append({**old, "byteOffset": len(out)})
            out.extend(blob[start:start + old["byteLength"]])
        h["bufferView"] = views[v]
    doc["bufferViews"] = new
    doc["buffers"][0]["byteLength"] = len(out) + (-len(out) % 4)
    return out


def run(fig):
    path = os.path.join(ROOT, f"ASSETS/MODELS/actors/agent/{fig}/game/AGENT_{fig.upper()}_LIGHT.glb")
    doc, blob = glb.read_glb(path)
    mesh = next(m for m in doc["meshes"] if m["name"] == COAT)
    prim = mesh["primitives"][0]
    names = mesh["extras"]["targetNames"]
    if NAME in names:                  # made again from the coat as it is
        i = names.index(NAME)
        del names[i], prim["targets"][i], mesh["weights"][i]
    attrs = {k: read(doc, blob, a) for k, a in prim["attributes"].items()}
    for i, t in enumerate(prim["targets"]):
        attrs.update({(i, k): read(doc, blob, a) for k, a in t.items()})
    tris = read(doc, blob, prim["indices"]).reshape(-1, 3)
    before = (len(attrs["POSITION"]), len(tris))
    for _ in range(8):
        attrs, tris, cut = split(attrs, tris, fig)
        if not cut:
            break
    # a middle between a vertex with the emblem's mask and one far off has just half of it: under half, or it counts as the emblem's outside its zone (`coat_push_selftest`)
    stray = ((attrs["TEXCOORD_1"] < -0.15) | (attrs["TEXCOORD_1"] > 1.15)).any(1)
    stray[:before[0]] = False
    attrs["COLOR_0"][stray, 2] = np.minimum(attrs["COLOR_0"][stray, 2], int(0.49 * 65535))
    pos = attrs["POSITION"].astype(float)
    f = np.zeros(len(pos))
    back = np.unique(tris[outer_back(pos, tris)])
    f[back] = bump(pos[back], fig)
    near = {tuple(np.round(p, 6)): 0.0 for p in pos}
    for p, x in zip(pos, f):
        k = tuple(np.round(p, 6))
        near[k] = max(near[k], x)
    f = np.array([near[tuple(np.round(p, 6))] for p in pos])      # both sides of a seam go together
    delta = np.zeros_like(pos)
    delta[:, 2] = f * (smooth(pos[:, 2], pos, f) - pos[:, 2] - HEIGHT)
    if not mesh["extras"].get(DONE):
        to_the_spine(attrs, pos, f, [doc["nodes"][j]["name"] for j in doc["skins"][0]["joints"]])
        for i in range(len(prim["targets"])):
            d = attrs[(i, "POSITION")].astype(float)
            if np.abs(d[f > 0]).max() > 1e-6:
                attrs[(i, "POSITION")] = (d + f[:, None] * (smooth(d, pos, f) - d)).astype("<f4")
        mesh["extras"][DONE] = True
    key = {}
    weld = np.array([key.setdefault(tuple(np.round(p, 6)), len(key)) for p in pos])
    first = np.array([np.where(weld == k)[0][0] for k in range(len(key))])
    normals = lambda p: glb.vertex_normals(p[first], weld[tris])[weld]
    turn = normals(pos + delta) - normals(pos)
    turn[np.linalg.norm(turn, axis=1) < 1e-4] = 0.0
    turn[f == 0] *= (np.isin(np.arange(len(pos)), back))[f == 0][:, None]

    alpha = np.asarray(Image.open(EMBLEM).convert("RGBA"))[:, :, 3]
    ys, xs = np.where(alpha > 8)
    uv = attrs["TEXCOORD_1"].astype(float)
    on = (attrs["COLOR_0"][:, 2] > 0) & (uv > 0).all(1) & (uv < 1).all(1)
    fit = np.linalg.lstsq(np.c_[pos[on, :2], np.ones(on.sum())], uv[on], rcond=None)[0]
    high, wide = alpha.shape
    zone = json.load(open(os.path.join(HERE, "coat_decal_zone.json")))["aspect_h_over_w"]
    full = max(high, wide * zone), max(wide, high / zone)       # `CoatEmblem.fitted`: the logo whole in the zone, centred, never stretched
    art = (np.stack([(xs + 0.5 - wide / 2) / full[1] + 0.5, (ys + 0.5 - high / 2) / full[0] + 0.5], 1) - fit[2]) @ np.linalg.inv(fit[:2])
    flat = bump(art, fig)
    print(f"[glb_pack_bump] {fig}: vertices {before[0]} -> {len(pos)}, triangles {before[1]} -> {len(tris)}; the emblem's art x {art[:, 0].min():.3f}..{art[:, 0].max():.3f} "
          f"y {art[:, 1].min():.3f}..{art[:, 1].max():.3f}, the bump under it {flat.min():.3f}..{flat.max():.3f}")
    if flat.min() < 0.995:
        sys.exit("[glb_pack_bump] part of the emblem lies on the slope: nothing written")

    for k, a in list(prim["attributes"].items()):
        prim["attributes"][k] = put(doc, blob, attrs[k], a)
    for i, t in enumerate(prim["targets"]):
        for k, a in list(t.items()):
            t[k] = put(doc, blob, attrs[(i, k)], a)
    like = prim["targets"][0]
    prim["indices"] = put(doc, blob, tris.reshape(-1), prim["indices"])
    prim["targets"].append({"POSITION": put(doc, blob, delta.astype("<f4"), like["POSITION"]), "NORMAL": put(doc, blob, turn.astype("<f4"), like["NORMAL"])})
    names.append(NAME)
    mesh["weights"].append(0)
    glb.write_glb(path, doc, compact(doc, blob))


if __name__ == "__main__":
    for figure in SHAPE:
        run(figure)
