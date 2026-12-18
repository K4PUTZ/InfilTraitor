"""What the game loads of the pool thugs, packed from their whole models (ENEMIES_MASTER_PLAN §12.18, 2026-12-18).

A whole model (<character>/work/ENEMY_<CHARACTER>_POOL.glb, written by enemy_pool_export.py, its garments laid out by
enemy_outfit.py) is head + hands + five garments on the Agent's skeleton, with the head's images inside. On the board that was 7
draws a thug, one copy of the same body per character, and every head map twice in the phone's memory (2026-12-18: 92 MiB never
drawn). Packed:

    enemies/shared/game/POOL_BODY_<FIG>.glb          the five garments as ONE surface (Enemy_body); one file for the whole figure
    <character>/game/ENEMY_<CHARACTER>_POOL.glb      the head and the hands as ONE surface (Enemy_head), the hair map's if it has one

No image is inside: the game reads textures/ (`ActorMesh3D.TRIPO_BY_FAMILY`, `maps`). The hands read ONE SPOT of the head's own map,
the widest flat patch of the neck's skin in the colour the export gave them, so the map has to keep bare skin there; repainted
skin reaches the hands when this is run again.

    python3 enemy_pool_pack.py [character ...]       all of them by default (run from the repo root)
"""
import json
import os
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import model_paths as mp  # noqa: E402

TAG = "[enemy_pool_pack]"
## character -> (faction, figure, its head's map in textures/)
THUGS = {
    "biker_male": ("BUNSEN", "male", "enemy_biker_male_head.png"),
    "biker_female": ("BUNSEN", "female", "enemy_biker_female_head.png"),
    "soldier_male": ("CALM_WATERS", "male", "enemy_soldier_male_head.png"),
    "corp_male": ("CORP", "male", "enemy_corp_male_head.png"),
    "guard_male": ("FID", "male", "enemy_fid_male_head.png"),
}
GARMENTS = ("Pool_Outfit_Shirt", "Pool_Outfit_Trousers", "Pool_Outfit_Shoes", "Pool_Outfit_Belt", "Pool_Outfit_Buckle")
HANDS = "Pool_Body_Hands"
DTYPE = {5121: np.dtype("u1"), 5123: np.dtype("<u2"), 5125: np.dtype("<u4"), 5126: np.dtype("<f4")}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
ATTRIBUTES = ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0")
NECK = 0.35            # the part of a head, from its lowest vertex, whose skin the hands may read
PATCH = range(24, 5, -2)   # half the side of the flat patch looked for, in texels of a 2048 map, the widest first
OFF = 1.5              # how far a texel of that patch may be from the hands' colour, in 8-bit levels


def stop(text):
    raise SystemExit(f"{TAG} {text}")


class Glb:
    def __init__(self, path):
        raw = open(path, "rb").read()
        n = struct.unpack("<I", raw[12:16])[0]
        self.path, self.json, self.bin = path, json.loads(raw[20:20 + n]), raw[28 + n:]

    def array(self, i):
        a = self.json["accessors"][i]
        view = self.json["bufferViews"][a["bufferView"]]
        if "byteStride" in view:
            stop(f"{self.path}: an interleaved buffer, not expected from Blender")
        w = WIDTH[a["type"]]
        at = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        return np.frombuffer(self.bin, DTYPE[a["componentType"]], a["count"] * w, at).reshape(-1, w)

    def node(self, name):
        hit = [n for n in self.json["nodes"] if "mesh" in n and (n["name"] == name or (name == "Head" and n["name"].startswith("Head")))]
        if len(hit) != 1:
            stop(f"{self.path}: {len(hit)} pieces called {name}")
        return hit[0]

    def surfaces(self, name):
        """[(material, {attribute: array}, triangles)] of a piece"""
        out = []
        for p in self.json["meshes"][self.node(name)["mesh"]]["primitives"]:
            if set(p["attributes"]) != set(ATTRIBUTES) or p.get("targets"):
                stop(f"{self.path}: {name} carries {sorted(p['attributes'])}, expected {ATTRIBUTES}")
            out.append((self.json["materials"][p["material"]], {k: self.array(p["attributes"][k]) for k in ATTRIBUTES},
                        self.array(p["indices"]).reshape(-1).astype(np.int64)))
        return out


def join(parts):
    """several surfaces as one, the vertices they repeat written once"""
    cols, tris, base = {k: [] for k in ATTRIBUTES}, [], 0
    for attrs, idx in parts:
        for k in ATTRIBUTES:
            cols[k].append(attrs[k])
        tris.append(idx + base)
        base += len(attrs["POSITION"])
    cols = {k: np.concatenate([c.astype(np.result_type(*v)) for c in v]) for k, v in cols.items()}
    row = np.concatenate([cols[k].copy().view("u1").reshape(base, -1) for k in ATTRIBUTES], axis=1)
    _, first, where = np.unique(row, axis=0, return_index=True, return_inverse=True)
    order = np.argsort(first)                      # the kept vertices in the order they came
    rank = np.empty_like(order)
    rank[order] = np.arange(len(order))
    return {k: cols[k][first[order]] for k in ATTRIBUTES}, rank[where.reshape(-1)][np.concatenate(tris)]


def srgb(lin):
    lin = np.asarray(lin, float)
    return 255.0 * np.where(lin <= 0.0031308, 12.92 * lin, 1.055 * np.power(np.maximum(lin, 1e-9), 1 / 2.4) - 0.055)


def skin_spot(character, attrs, idx, want, image):
    """UV of the middle of the widest flat patch of `want` on the skin the head's neck wears"""
    img = Image.open(image).convert("RGB")
    w, h = img.size
    uv, y, tri = attrs["TEXCOORD_0"], attrs["POSITION"][:, 1], idx.reshape(-1, 3)
    low = y.min() + NECK * (y.max() - y.min())
    mask = Image.new("L", (w, h))
    pen = ImageDraw.Draw(mask)
    for t in tri[y[tri].mean(axis=1) < low]:
        pen.polygon([(uv[i][0] * w, uv[i][1] * h) for i in t], fill=255)
    off = np.abs(np.asarray(img).astype(np.int16) - np.round(want).astype(np.int16)).max(axis=2)
    bad = (off > OFF) | (np.asarray(mask) == 0)
    count = np.pad(bad.astype(np.int64).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    for half in PATCH:
        r = max(3, half * w // 2048)
        k = 2 * r + 1
        clean = np.argwhere(count[k:, k:] - count[:-k, k:] - count[k:, :-k] + count[:-k, :-k] == 0)
        if len(clean):
            cy, cx = clean[len(clean) // 2] + r
            print(f"{TAG} {character}: hands read ({cx}, {cy}) of {os.path.basename(image)}, {k} x {k} texels of {np.asarray(img)[cy, cx].tolist()}")
            return (cx + 0.5) / w, (cy + 0.5) / h
    stop(f"{character}: no flat patch of the hands' colour {np.round(want).tolist()} on the neck in {image}: run enemy_pool_export.py "
         "after a repaint of the skin, or leave some of it bare")


def write(path, source, name, surfaces):
    """`surfaces` [(material, attributes, triangles)] as the one mesh `name` on `source`'s skeleton, and nothing else of `source`"""
    src = source.json
    joints = src["skins"][0]["joints"]
    if sorted(joints) != list(range(len(joints))) or len(src["skins"]) != 1:
        stop(f"{source.path}: the joints are not the first nodes of its one skin")
    views, accessors, blob = [], [], bytearray()

    def add(array, kind, target=None, bounds=False):
        while len(blob) % 4:
            blob.append(0)
        view = {"buffer": 0, "byteOffset": len(blob), "byteLength": array.nbytes}
        if target:
            view["target"] = target
        views.append(view)
        blob.extend(array.tobytes())
        a = {"bufferView": len(views) - 1, "componentType": next(c for c, d in DTYPE.items() if d == array.dtype),
             "count": len(array), "type": kind}
        if bounds:
            a["min"], a["max"] = array.min(axis=0).tolist(), array.max(axis=0).tolist()
        accessors.append(a)
        return len(accessors) - 1

    primitives, materials = [], []
    for material, attrs, idx in surfaces:
        plain = json.loads(json.dumps(material))
        plain["pbrMetallicRoughness"].pop("baseColorTexture", None)
        materials.append(plain)
        kinds = {"POSITION": "VEC3", "NORMAL": "VEC3", "TEXCOORD_0": "VEC2", "JOINTS_0": "VEC4", "WEIGHTS_0": "VEC4"}
        if len(attrs["POSITION"]) > 65535:
            stop(f"{path}: {len(attrs['POSITION'])} vertices do not fit 16-bit indices")
        primitives.append({"attributes": {k: add(attrs[k], kinds[k], 34962, k == "POSITION") for k in ATTRIBUTES},
                           "indices": add(idx.astype("<u2"), "SCALAR", 34963), "material": len(materials) - 1})
    nodes = src["nodes"][:len(joints)]
    roots = sorted(set(joints) - {c for n in nodes for c in n.get("children", [])})
    nodes += [{"mesh": 0, "name": name, "skin": 0}, {"children": roots + [len(joints)], "name": "Armature"}]   # the clips' tracks name it
    out = {"asset": {"generator": "enemy_pool_pack.py", "version": "2.0"}, "scene": 0, "scenes": [{"name": "Scene", "nodes": [len(nodes) - 1]}],
           "nodes": nodes, "materials": materials, "meshes": [{"name": name, "primitives": primitives}],
           "skins": [{"inverseBindMatrices": add(source.array(src["skins"][0]["inverseBindMatrices"]), "MAT4"), "joints": joints, "name": "Armature"}],
           "accessors": accessors, "bufferViews": views}
    while len(blob) % 4:
        blob.append(0)
    out["buffers"] = [{"byteLength": len(blob)}]
    text = json.dumps(out, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(blob)) + struct.pack("<II", len(text), 0x4E4F534A) + text
                + struct.pack("<II", len(blob), 0x004E4942) + blob)
    shown = " + ".join(f"{m['name']} {len(i) // 3} tris {len(a['POSITION'])} verts" for m, a, i in surfaces)
    print(f"{TAG} {path}: {shown}, {os.path.getsize(path) // 1024} KB")


def garments(source):
    """the five garments as one surface, and the numbers two bodies are compared by"""
    parts = [source.surfaces(g) for g in GARMENTS]
    if any(len(p) != 1 or p[0][0]["name"] != "Enemy_body" for p in parts):
        stop(f"{source.path}: a garment without its Enemy_body atlas: run enemy_outfit.py --install on it first")
    attrs, idx = join([(p[0][1], p[0][2]) for p in parts])
    binds = source.array(source.json["skins"][0]["inverseBindMatrices"])
    return (parts[0][0][0], attrs, idx), [attrs[k] for k in ATTRIBUTES] + [idx, binds]


def main():
    asked = sys.argv[1:] or list(THUGS)
    for character in asked:
        if character not in THUGS:
            stop(f"no pool thug {character!r} (have {', '.join(THUGS)})")
    models = {c: Glb(mp.enemy(THUGS[c][0], c, "work", f"ENEMY_{c.upper()}_POOL.glb")) for c in THUGS}
    for figure in sorted({THUGS[c][1] for c in asked}):
        same, first, body = None, None, None
        for c in [c for c in THUGS if THUGS[c][1] == figure]:      # every thug of the figure wears this one body, asked for or not
            surface, numbers = garments(models[c])
            if same is None:
                same, first, body = numbers, c, surface
            elif not all(a.shape == b.shape and np.array_equal(a, b) for a, b in zip(same, numbers)):
                stop(f"the {figure} bodies of {first} and {c} differ: export both from one bench and lay both out again (enemy_outfit.py --install)")
        write(mp.enemy_shared(f"game/POOL_BODY_{figure.upper()}.glb"), models[first], "Pool_Body", [body])
    for c in asked:
        source = models[c]
        head = {m["name"]: (m, a, i) for m, a, i in source.surfaces("Head")}
        if "Enemy_head" not in head:
            stop(f"{source.path}: the head has no Enemy_head surface ({sorted(head)})")
        material, attrs, idx = head.pop("Enemy_head")
        (skin, hands, hands_idx), = source.surfaces(HANDS)
        spot = skin_spot(c, attrs, idx, srgb(skin["pbrMetallicRoughness"]["baseColorFactor"][:3]), mp.enemy(THUGS[c][0], c, "textures", THUGS[c][2]))
        hands = dict(hands, TEXCOORD_0=np.tile(np.array(spot, "<f4"), (len(hands["POSITION"]), 1)))
        own, own_idx = join([(attrs, idx), (hands, hands_idx)])
        write(mp.enemy(THUGS[c][0], c, "game", f"ENEMY_{c.upper()}_POOL.glb"), source, "Pool_Head", [(material, own, own_idx), *head.values()])


if __name__ == "__main__":
    main()
