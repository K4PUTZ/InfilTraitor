"""holsters.py: the enemies' pistol holsters, built in code (ENEMIES_MASTER_PLAN §12.20; the Director, 2026-12-19: no CC0 one exists, "a gente mesmo
monta, é um objeto simples de couro preto ou marrom").

Two, for each figure, on the skeleton of the shared body and so worn like any other piece of it:
  HOLSTER_BELT_<FIG>.glb    an open leather sleeve on the belt, at the right hip
  HOLSTER_ARMPIT_<FIG>.glb  the same sleeve under the left arm, its harness over both shoulders and crossed at the back, a magazine pouch on the right
The sleeve is modelled in the GUN's own frame (barrel +X, sights +Y, the right flank +Z) round the family's pistols, and placed where the pose file says
the gun is stowed (`carry_pose.gd` `STOWS` -> `carry_pistol_reach_<place>.json` "stow"): move the gun there and run this again. The harness is a ribbon
laid on the body's own surface and skinned like the cloth under it.

  python3 tools/asset_generation/weapons/holsters.py      writes the four files; then let Godot import them
"""
import json
import os
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path[:0] = [os.path.join(ROOT, "tools/asset_generation"), os.path.join(ROOT, "tools/asset_generation/tripo")]
import model_paths as mp  # noqa: E402
from enemy_pool_pack import Glb, write  # noqa: E402

LEATHER = "2a2624"      # sRGB, the black of the bodies' belts; brown leather is 5a3a24
POSE = "ASSETS/ANIMATIONS/poses/%s/carry_pistol_reach_%s.json"
# the sleeve: its outline (x, y) from the mouth's top round the trigger guard and the muzzle, and how far its two faces stand off the gun's middle
OUTLINE = [(0.010, 0.053), (0.010, -0.003), (0.046, -0.004), (0.060, 0.011), (0.094, 0.014), (0.100, 0.022), (0.100, 0.045), (0.094, 0.053)]
OUTER, INNER = 0.0155, 0.0115
WELT, INSET, DEPTH = 0.0015, 0.007, 0.030             # half the seam's thickness, how far in the faces start, how deep the mouth is open
LOOP = ((-0.032, 0.030), (0.008, 0.042), (-0.0150, -0.0115))      # the belt loop behind it, a plate in the gun's x, y, z
POUCH = [(-0.020, -0.013), (0.020, -0.013), (0.020, 0.013), (-0.020, 0.013)]
STRAP_HALF, STRAP_THICK, STRAP_STEP = 0.009, 0.004, 0.013
ARM = ("Arm", "ForeArm", "Hand")


class Mesh:
    """triangles with their normals and skin weights"""

    def __init__(self):
        self.pos, self.nor, self.joints, self.weights = [], [], [], []

    def flat(self, points, skin):
        """a flat convex face, counter-clockwise from outside; `skin` = (joints, weights) of the whole face"""
        p = np.asarray(points, float)
        n = np.cross(p[1] - p[0], p[2] - p[0])
        if np.linalg.norm(n) < 1e-12:
            n = np.cross(p[2] - p[0], p[3] - p[0])
        n = n / np.linalg.norm(n)
        for k in range(1, len(p) - 1):
            for q in (p[0], p[k], p[k + 1]):
                self.add(q, n, skin)

    def add(self, p, n, skin):
        self.pos.append(p)
        self.nor.append(n)
        self.joints.append(skin[0])
        self.weights.append(skin[1])

    def place(self, m, start=0):
        """everything from vertex `start` on moved by the 4 x 4 `m`"""
        turn = m[:3, :3] / np.linalg.norm(m[:3, 0])
        for k in range(start, len(self.pos)):
            self.pos[k] = m[:3, :3] @ self.pos[k] + m[:3, 3]
            self.nor[k] = turn @ self.nor[k]

    def surface(self, colour, name="Leather"):
        c = np.array([int(colour[k:k + 2], 16) / 255.0 for k in (0, 2, 4)])
        lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
        material = {"name": name, "pbrMetallicRoughness": {"baseColorFactor": [*lin.tolist(), 1.0], "metallicFactor": 0.0, "roughnessFactor": 0.5}}
        cols = {"POSITION": np.array(self.pos, "<f4"), "NORMAL": np.array(self.nor, "<f4"), "TEXCOORD_0": np.zeros((len(self.pos), 2), "<f4"),
                "JOINTS_0": np.array(self.joints, "u1"), "WEIGHTS_0": np.array(self.weights, "<f4")}
        row = np.concatenate([cols[k].copy().view("u1").reshape(len(self.pos), -1) for k in cols], axis=1)
        _, first, where = np.unique(row, axis=0, return_index=True, return_inverse=True)
        return material, {k: v[first] for k, v in cols.items()}, where.reshape(-1).astype(np.int64)


def pillow(mesh, outline, outer, inner, skin, mouth=False):
    """two leather faces sewn along `outline`, standing off `outer` (+z) and `inner` (-z); `mouth`: the first edge is open"""
    o = np.array(outline, float)
    n = len(o)
    area = sum(o[k][0] * o[(k + 1) % n][1] - o[(k + 1) % n][0] * o[k][1] for k in range(n))
    if area < 0:
        raise ValueError("the outline must run counter-clockwise seen from +z")
    ins = []
    for k in range(n):
        a, b = o[k] - o[k - 1], o[(k + 1) % n] - o[k]
        na, nb = np.array([-a[1], a[0]]) / np.hypot(*a), np.array([-b[1], b[0]]) / np.hypot(*b)
        m = na + nb
        ins.append(o[k] + m * INSET / max(m @ na, 0.35))
    ins = np.array(ins)
    if mouth:
        ins[0][0], ins[1][0] = o[0][0], o[1][0]      # the faces run right up to the open edge
    for z, side in ((outer, 1), (-inner, -1)):
        ring = [(*p, side * WELT) for p in o]
        face = [(*p, z) for p in ins]
        for k in range(1 if mouth else 0, n):
            j = (k + 1) % n
            quad = [ring[k], ring[j], face[j], face[k]]
            mesh.flat(quad if side > 0 else quad[::-1], skin)
        mesh.flat(face if side > 0 else face[::-1], skin)
    for k in range(1 if mouth else 0, n):            # the seam's edge
        j = (k + 1) % n
        mesh.flat([(*o[k], -WELT), (*o[j], -WELT), (*o[j], WELT), (*o[k], WELT)], skin)
    if mouth:
        rim = [(*o[0], WELT), (*ins[0], outer), (*ins[1], outer), (*o[1], WELT), (*o[1], -WELT), (*ins[1], -inner), (*ins[0], -inner), (*o[0], -WELT)]
        deep = [(p[0] + DEPTH, 0.025 + (p[1] - 0.025) * 0.85, p[2] * 0.85) for p in rim]
        for k in range(len(rim)):
            j = (k + 1) % len(rim)
            mesh.flat([rim[j], rim[k], deep[k], deep[j]], skin)
        mesh.flat(deep, skin)


def plate(mesh, x, y, z, skin):
    for axis in range(3):
        for side in (0, 1):
            box = (x, y, z)
            u, v = [a for a in range(3) if a != axis]
            corners = []
            for a, b in ((0, 0), (1, 0), (1, 1), (0, 1)):
                p = [0.0] * 3
                p[axis], p[u], p[v] = box[axis][side], box[u][a], box[v][b]
                corners.append(p)
            turned = (axis == 1) == (side == 1)
            mesh.flat(corners[::-1] if turned else corners, skin)


class Body:
    """a clothed trunk in its bind pose: the piece `cloth` of the model at `path`, or the enemies' shared body"""

    def __init__(self, figure, path="", cloth="Pool_Body"):
        self.glb = Glb(path or mp.enemy_shared(f"game/POOL_BODY_{figure.upper()}.glb"))
        (_, self.attrs, idx), = self.glb.surfaces(cloth)
        skin = self.glb.json["skins"][0]
        self.names = [self.glb.json["nodes"][j]["name"].split(":")[-1] for j in skin["joints"]]
        inverse = self.glb.array(skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float)
        self.joint = {n: np.linalg.inv(m) for n, m in zip(self.names, inverse)}
        w = self.attrs["WEIGHTS_0"].astype(float)
        if self.attrs["WEIGHTS_0"].dtype != np.float32:
            w /= np.iinfo(self.attrs["WEIGHTS_0"].dtype).max
        self.full = np.zeros((len(w), len(self.names)))
        for k in range(4):
            np.add.at(self.full, (np.arange(len(w)), self.attrs["JOINTS_0"][:, k]), w[:, k])
        limb = [k for k, n in enumerate(self.names) if n.startswith(("Left", "Right")) and any(a in n for a in ARM)]
        tri = idx.reshape(-1, 3)
        self.tri = tri[self.full[:, limb].sum(axis=1)[tri].mean(axis=1) < 0.5]      # the trunk, no sleeve
        self.p = self.attrs["POSITION"].astype(float)
        self.n = self.attrs["NORMAL"].astype(float)

    def at(self, name):
        return self.joint[name][:3, 3]

    def nearest(self, q):
        """the trunk's surface nearest to `q`: the point, its normal, its weights"""
        a, b, c = (self.p[self.tri[:, k]] for k in range(3))
        ab, ac, aq = b - a, c - a, q - a
        d1, d2 = (ab * aq).sum(1), (ac * aq).sum(1)
        bq, cq = q - b, q - c
        d3, d4, d5, d6 = (ab * bq).sum(1), (ac * bq).sum(1), (ab * cq).sum(1), (ac * cq).sum(1)
        va, vb, vc = d3 * d6 - d5 * d4, d5 * d2 - d1 * d6, d1 * d4 - d3 * d2
        total = np.where(np.abs(va + vb + vc) < 1e-18, 1e-18, va + vb + vc)
        v, w = vb / total, vc / total
        eps = 1e-18
        e_bc = np.clip((d4 - d3) / np.maximum((d4 - d3) + (d5 - d6), eps), 0, 1)
        out = (va <= 0) & (d4 - d3 >= 0) & (d5 - d6 >= 0)
        v, w = np.where(out, 1 - e_bc, v), np.where(out, e_bc, w)
        out = (vb <= 0) & (d2 >= 0) & (d6 <= 0)
        v, w = np.where(out, 0, v), np.where(out, np.clip(d2 / np.maximum(d2 - d6, eps), 0, 1), w)
        out = (vc <= 0) & (d1 >= 0) & (d3 <= 0)
        v, w = np.where(out, np.clip(d1 / np.maximum(d1 - d3, eps), 0, 1), v), np.where(out, 0, w)
        for corner, (cv, cw) in (((d1 <= 0) & (d2 <= 0), (0, 0)), ((d3 >= 0) & (d4 <= d3), (1, 0)), ((d6 >= 0) & (d5 <= d6), (0, 1))):
            v, w = np.where(corner, cv, v), np.where(corner, cw, w)
        hit = a + ab * v[:, None] + ac * w[:, None]
        k = int(np.argmin(((hit - q) ** 2).sum(1)))
        mix = np.array([1 - v[k] - w[k], v[k], w[k]])
        normal = mix @ self.n[self.tri[k]]
        full = mix @ self.full[self.tri[k]]
        top = np.argsort(-full)[:4]
        return hit[k], normal / np.linalg.norm(normal), (top, full[top] / full[top].sum())

    def rigid(self, name):
        return np.array([self.names.index(name), 0, 0, 0]), np.array([1.0, 0, 0, 0])


def seat(body, figure, place):
    """the stowed gun's frame in the bind pose, and the joint it hangs on"""
    path = POSE % (figure, place)
    s = json.load(open(path))["stow"]
    x, y, z, w = s["quat"]
    m = np.eye(4)
    m[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                          [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                          [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * s["scale"]
    m[:3, 3] = s["pos"]
    return body.joint[s["bone"]] @ m, s["bone"]


def strap(mesh, body, guides, closed, half=STRAP_HALF, step=STRAP_STEP, thick=STRAP_THICK):
    """a ribbon through `guides` (points near the body), laid on its surface: `half` its width, a row every `step`"""
    g = np.array(guides, float)
    n = len(g)
    line = []
    for k in range(n if closed else n - 1):           # Catmull-Rom through them
        p0, p1, p2, p3 = (g[(k + d) % n] if closed else g[min(max(k + d, 0), n - 1)] for d in (-1, 0, 1, 2))
        steps = max(1, int(round(np.linalg.norm(p2 - p1) / step)))
        for t in np.arange(steps) / steps:
            line.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    if not closed:
        line.append(g[-1])
    line = np.array([body.nearest(p)[0] for p in line])
    m = len(line)
    rows = []
    for k in range(m):
        along = line[(k + 1) % m] - line[k - 1] if closed else line[min(k + 1, m - 1)] - line[max(k - 1, 0)]
        _, normal, _ = body.nearest(line[k])
        side = np.cross(normal, along / np.linalg.norm(along))
        side /= np.linalg.norm(side)
        row = []
        for off, lift in ((-1.0, -0.001), (-0.8, thick), (0.8, thick), (1.0, -0.001)):
            p, normal_here, skin = body.nearest(line[k] + side * off * half)
            row.append((p + normal_here * lift, normal_here, skin, side * off))
        rows.append(row)
    for k in range(m if closed else m - 1):
        a, b = rows[k], rows[(k + 1) % m]
        for c in range(3):
            for p, side_of in ((a[c], c), (b[c], c), (b[c + 1], c), (a[c], c), (b[c + 1], c), (a[c + 1], c)):
                up = p[1] if side_of == 1 else p[1] * 0.35 + p[3] / np.linalg.norm(p[3]) * 0.94      # the cut edges face sideways
                mesh.add(p[0], up / np.linalg.norm(up), p[2])


def belt(figure):
    body, mesh = Body(figure), Mesh()
    where, bone = seat(body, figure, "belt")
    pillow(mesh, OUTLINE, OUTER, INNER, body.rigid(bone), mouth=True)
    plate(mesh, *LOOP, body.rigid(bone))
    mesh.place(where)
    return body, mesh


def armpit(figure):
    body, mesh = Body(figure), Mesh()
    where, bone = seat(body, figure, "armpit")
    pillow(mesh, OUTLINE, OUTER, INNER, body.rigid(bone), mouth=True)
    mesh.place(where)
    neck, chest = body.at("Neck"), body.at("Spine2")
    cross = np.array([0.0, chest[1] + 0.030, chest[2] - 0.08])
    for s, side in ((1, "Left"), (-1, "Right")):
        arm = body.at(side + "Arm")
        reach = abs(arm[0])
        top = neck + (arm - neck) * 0.55
        strap(mesh, body, [
            cross,
            (s * reach * 0.42, arm[1] + 0.010, chest[2] - 0.06),
            (top[0], top[1] + 0.05, top[2]),
            (s * reach * 0.72, arm[1] - 0.005, chest[2] + 0.09),
            (s * reach * 0.86, chest[1] - 0.010, chest[2] + 0.08),
            (s * (reach + 0.02), chest[1] - 0.030, chest[2] + 0.030),
            (s * reach * 0.75, chest[1] - 0.010, chest[2] - 0.06),
        ], True)
    side, normal, skin = body.nearest(np.array([body.at("RightArm")[0] - 0.02, chest[1] - 0.050, chest[2] + 0.035]))
    start = len(mesh.pos)
    pillow(mesh, POUCH, 0.011, 0.002, skin)
    up = np.array([0.0, 1.0, 0.0]) - normal * normal[1]
    up /= np.linalg.norm(up)
    m = np.eye(4)
    m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = up, np.cross(normal, up), normal, side + normal * 0.002
    mesh.place(m, start)
    return body, mesh


def main():
    os.chdir(ROOT)
    for figure in mp.FIGURES:
        for place, build in (("belt", belt), ("armpit", armpit)):
            body, mesh = build(figure)
            write(mp.enemy_shared(f"game/HOLSTER_{place.upper()}_{figure.upper()}.glb"), body.glb, "Holster", [mesh.surface(LEATHER)])


if __name__ == "__main__":
    main()
