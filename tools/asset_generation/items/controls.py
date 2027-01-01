"""MOVEMENT §11.3 I2 / I3 / I4 — the terminal, the levers and the valves, made here (no free model had a handle a hand can hold: Poly Pizza, 2026-12-31). Six GLBs in ASSETS/props/controls/,
in metres, each of two meshes: `Fixed`, and `Moving` with its origin on the axis it turns about (the terminal has only the first). In the game's axes: +Y up, +Z towards whoever uses it; a wall's has its origin on
the wall's face, a floor's on the floor, the panel's and the terminal's on the desk's top. Every surface is named after what it is (body, dark, grip, pipe, wheel, door, text, hole, lamp_*): `Control3D` gives it a material.
The axis, the grip and the travel are `ControlScene.KINDS`'s: change them together. I5's locked door and his lockpicks are here too, and theirs are `LockScene`'s.
Run: /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/asset_generation/items/controls.py [-- <name> ...], all of them without a name"""
import math, os, sys
import bmesh, bpy
from mathutils import Matrix, Vector

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "ASSETS", "props", "controls")
V = Vector


def g(x, y, z):
    """The game's axes -> Blender's."""
    return V((x, -z, y))


class Part:
    def __init__(self, name, origin=(0, 0, 0)):
        self.name, self.origin, self.bm, self.mats = name, g(*origin), bmesh.new(), []

    def _paint(self, before, mat):
        if mat not in self.mats:
            self.mats.append(mat)
        for f in self.bm.faces:
            if f not in before:
                f.material_index = self.mats.index(mat)

    def box(self, mat, centre, size, bevel=0.006, turn=0.0):
        """`turn`: degrees about the game's X."""
        before = set(self.bm.faces)
        geom = bmesh.ops.create_cube(self.bm, size=1.0)
        bmesh.ops.scale(self.bm, vec=(size[0], size[2], size[1]), verts=geom["verts"])
        if bevel:
            edges = {e for v in geom["verts"] for e in v.link_edges}
            geom = bmesh.ops.bevel(self.bm, geom=list(edges), offset=bevel, segments=1, affect="EDGES")
        verts = list({v for f in self.bm.faces if f not in before for v in f.verts})
        bmesh.ops.rotate(self.bm, verts=verts, matrix=Matrix.Rotation(math.radians(turn), 3, "X"))
        bmesh.ops.translate(self.bm, vec=g(*centre), verts=verts)
        self._paint(before, mat)

    def rod(self, mat, a, b, r, r2=None, sides=12):
        before = set(self.bm.faces)
        a, b = g(*a), g(*b)
        turn = (b - a).to_track_quat("Z", "Y").to_matrix().to_4x4()
        bmesh.ops.create_cone(self.bm, cap_ends=True, segments=sides, radius1=r, radius2=r if r2 is None else r2, depth=(b - a).length,
                              matrix=Matrix.Translation((a + b) / 2) @ turn)
        self._paint(before, mat)

    def ring(self, mat, centre, axis, radius, tube, around=28, sides=8):
        before = set(self.bm.faces)
        axis = (g(*axis)).normalized()
        u = axis.orthogonal().normalized()
        w = axis.cross(u)
        rows = []
        for i in range(around):
            d = u * math.cos(2 * math.pi * i / around) + w * math.sin(2 * math.pi * i / around)
            rows.append([self.bm.verts.new(g(*centre) + d * (radius + tube * math.cos(2 * math.pi * k / sides)) + axis * tube * math.sin(2 * math.pi * k / sides)) for k in range(sides)])
        for i in range(around):
            for k in range(sides):
                a, b = rows[i], rows[(i + 1) % around]
                self.bm.faces.new((a[k], b[k], b[(k + 1) % sides], a[(k + 1) % sides]))
        self._paint(before, mat)

    def build(self):
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        mesh = bpy.data.meshes.new(self.name)
        bmesh.ops.translate(self.bm, vec=-self.origin, verts=self.bm.verts)
        self.bm.to_mesh(mesh)
        for mat in self.mats:
            mesh.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
        for p in mesh.polygons:
            p.use_smooth = False
        obj = bpy.data.objects.new(self.name, mesh)
        obj.location = self.origin
        bpy.context.scene.collection.objects.link(obj)
        return len(mesh.polygons)


def lever_floor():
    """A points lever: a rod as tall as his chest, its grip long enough for both hands."""
    f = Part("Fixed")
    f.box("dark", (0, 0.02, 0), (0.32, 0.04, 0.28), 0.008)
    f.box("body", (0, 0.10, 0), (0.20, 0.12, 0.24), 0.012)
    for x in (-0.055, 0.055):                                     # the two quarter plates the rod goes between
        for n in range(6):
            a, b = (math.radians(-45 + 15 * k) for k in (n, n + 1))
            m = (a + b) / 2
            f.box("dark", (x, 0.13 + 0.12 * math.cos(m), 0.12 * math.sin(m)), (0.014, 0.05, 0.036), 0.0, turn=math.degrees(m))
    for x in (-0.13, 0.13):
        for z in (-0.12, 0.12):
            f.rod("bolt", (x, 0.04, z), (x, 0.055, z), 0.016, sides=6)
    m = Part("Moving", (0, 0.13, 0))
    m.rod("bolt", (-0.075, 0.13, 0), (0.075, 0.13, 0), 0.022)
    m.rod("steel", (0, 0.10, 0), (0, 1.00, 0), 0.015)
    m.rod("grip", (0, 1.00, 0), (0, 1.27, 0), 0.021)
    m.rod("steel", (0, 0.985, 0), (0, 1.005, 0), 0.028)
    m.rod("steel", (0, 1.27, 0), (0, 1.285, 0), 0.026, 0.018)
    return f, m


def lever_wall():
    """A breaker's throw handle: a box on the wall, two arms and the bar between them."""
    f = Part("Fixed")
    f.box("dark", (0, 0, 0.01), (0.30, 0.46, 0.02), 0.006)
    f.box("body", (0, 0, 0.05), (0.21, 0.38, 0.08), 0.012)
    f.box("warn", (0, 0.135, 0.092), (0.13, 0.05, 0.006), 0.0)
    f.rod("lamp_red", (-0.04, -0.13, 0.09), (-0.04, -0.13, 0.102), 0.017)
    f.rod("lamp_green", (0.04, -0.13, 0.09), (0.04, -0.13, 0.102), 0.017)
    for x in (-0.118, 0.118):
        f.rod("bolt", (x - 0.013, 0, 0.05), (x + 0.013, 0, 0.05), 0.034)
    m = Part("Moving", (0, 0, 0.05))
    for x in (-0.14, 0.14):
        m.box("steel", (x, 0, 0.05 + 0.12), (0.014, 0.034, 0.27), 0.004)
    m.rod("steel", (-0.15, 0, 0.29), (0.15, 0, 0.29), 0.011)
    m.rod("grip", (-0.095, 0, 0.29), (0.095, 0, 0.29), 0.019)
    return f, m


def lever_panel():
    """A control desk's console: a sloped face of buttons and a throttle."""
    f = Part("Fixed")
    f.box("body", (0, 0.045, 0), (0.56, 0.09, 0.30), 0.010)
    f.box("body", (0, 0.15, -0.115), (0.56, 0.16, 0.07), 0.010)    # the back with its lamps and its dials
    f.box("dark", (0, 0.092, 0.02), (0.075, 0.008, 0.20), 0.0)     # the slot
    for i, mat in enumerate(("lamp_red", "warn", "lamp_green")):
        f.rod(mat, (-0.22 + 0.055 * i, 0.088, 0.07), (-0.22 + 0.055 * i, 0.102, 0.07), 0.018)
        f.rod("dark", (-0.22 + 0.055 * i, 0.088, 0.0), (-0.22 + 0.055 * i, 0.100, 0.0), 0.016)
        f.rod("dark", (0.11 + 0.055 * i, 0.088, 0.0), (0.11 + 0.055 * i, 0.100, 0.0), 0.016)
    f.rod("lamp_red", (0.20, 0.088, 0.075), (0.20, 0.108, 0.075), 0.030)
    for x in (-0.18, 0.0, 0.18):
        f.rod("steel", (x, 0.165, -0.082), (x, 0.165, -0.074), 0.044, sides=16)
        f.rod("screen", (x, 0.165, -0.076), (x, 0.165, -0.071), 0.036, sides=16)
    m = Part("Moving", (0, 0.06, 0.02))
    m.rod("steel", (0, 0.06, 0.02), (0, 0.275, 0.02), 0.011)
    m.rod("grip", (-0.062, 0.285, 0.02), (0.062, 0.285, 0.02), 0.019)
    return f, m


def wheel(m, centre, axis, radius):
    """A handwheel: a rim, four spokes dished a little to the hub, the hub and its nut."""
    c, n = V(centre), V(axis)
    m.ring("wheel", centre, axis, radius, 0.0145)
    u = V((1, 0, 0))
    w = n.cross(u)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        d = u * math.cos(a) + w * math.sin(a)
        m.rod("wheel", tuple(c - n * 0.018 + d * 0.02), tuple(c + d * radius), 0.0095, sides=8)
    m.rod("wheel", tuple(c - n * 0.04), tuple(c + n * 0.012), 0.034)
    m.rod("bolt", tuple(c + n * 0.012), tuple(c + n * 0.032), 0.018, sides=6)


def flange(f, a, b, r):
    """A joint of a pipe: two plates."""
    a, b = V(a), V(b)
    d = (b - a).normalized()
    f.rod("pipe_dark", tuple(a), tuple(a + d * 0.022), r, sides=16)
    f.rod("pipe_dark", tuple(a + d * 0.028), tuple(a + d * 0.05), r, sides=16)


def valve_wall():
    """A pipe down a wall and its valve, the wheel facing him."""
    f = Part("Fixed")
    f.rod("pipe", (0, -1.295, 0.075), (0, 0.27, 0.075), 0.05, sides=16)     # from the floor, 1.3 m under it, and into the wall over the wheel
    f.rod("pipe", (0, 0.27, 0.125), (0, 0.27, -0.02), 0.05, sides=16)
    for y in (-1.27, -0.65):
        f.box("dark", (0, y, 0.035), (0.16, 0.05, 0.07), 0.005)
        f.rod("dark", (0, y - 0.025, 0.075), (0, y + 0.025, 0.075), 0.06, sides=16)
    flange(f, (0, -0.20, 0.075), (0, 0, 0.075), 0.082)
    flange(f, (0, 0.15, 0.075), (0, 1, 0.075), 0.082)
    f.rod("pipe", (0, -0.13, 0.075), (0, 0.13, 0.075), 0.068, sides=16)
    f.rod("pipe_dark", (0, 0, 0.09), (0, 0, 0.17), 0.045, sides=12)
    f.rod("steel", (0, 0, 0.16), (0, 0, 0.26), 0.013)
    m = Part("Moving", (0, 0, 0.25))
    wheel(m, (0, 0, 0.25), (0, 0, 1), 0.19)
    return f, m


def valve_pipe():
    """A pipe across the floor on two stands and its valve on top, the wheel lying flat."""
    f = Part("Fixed")
    h = 0.60
    f.rod("pipe", (-0.78, h, 0), (0.78, h, 0), 0.085, sides=16)
    for x in (-0.55, 0.55):
        f.box("dark", (x, 0.015, 0), (0.16, 0.03, 0.30), 0.005)
        f.box("dark", (x, h / 2 - 0.04, 0), (0.06, h - 0.08, 0.10), 0.005)
        f.rod("dark", (x - 0.03, h, 0), (x + 0.03, h, 0), 0.098, sides=16)
    flange(f, (-0.22, h, 0), (0, h, 0), 0.128)
    flange(f, (0.17, h, 0), (1, h, 0), 0.128)
    f.rod("pipe", (-0.16, h, 0), (0.16, h, 0), 0.108, sides=16)
    f.rod("pipe_dark", (0, h + 0.08, 0), (0, h + 0.20, 0), 0.06, sides=12)
    f.rod("pipe_dark", (0, h + 0.13, 0), (0, h + 0.15, 0), 0.085, sides=12)
    f.rod("steel", (0, h + 0.18, 0), (0, 1.13, 0), 0.014)
    m = Part("Moving", (0, 1.12, 0))
    wheel(m, (0, 1.12, 0), (0, 1, 0), 0.20)
    return f, m


def terminal():
    """A console of one piece: a raised keyboard, high enough for our figures' short arms, and a tube screen behind it."""
    f = Part("Fixed")
    f.box("body", (0, 0.07, 0.01), (0.46, 0.14, 0.32), 0.012)
    f.box("body", (0, 0.145, 0.095), (0.46, 0.05, 0.16), 0.008, turn=12)
    for row in range(4):
        z = 0.145 - 0.030 * row
        y = 0.1705 - math.tan(math.radians(12)) * (z - 0.095) + 0.006
        if row == 0:
            f.box("dark", (0, y, z), (0.17, 0.014, 0.022), 0.0, turn=12)        # the space bar
            continue
        for k in range(11):
            f.box("grip" if (row, k) == (1, 10) else "dark", (-0.17 + 0.034 * k, y, z), (0.027, 0.014, 0.022), 0.0, turn=12)
    f.box("dark", (0, 0.16, -0.08), (0.22, 0.05, 0.14), 0.006)                  # the neck
    f.box("body", (0, 0.335, -0.09), (0.40, 0.31, 0.16), 0.016)
    f.box("body", (0, 0.335, -0.20), (0.28, 0.22, 0.10), 0.016)                 # the tube's back
    f.box("bolt", (0, 0.345, -0.008), (0.33, 0.235, 0.010), 0.0)
    for n, (x, wide) in enumerate(((-0.05, 0.19), (-0.02, 0.25), (-0.09, 0.11), (-0.035, 0.22), (-0.07, 0.15), (-0.13, 0.03))):
        f.box("text", (x, 0.435 - 0.036 * n, -0.002), (wide, 0.016, 0.004), 0.0)    # what is written on it
    f.rod("lamp_red", (0.16, 0.205, -0.012), (0.16, 0.205, -0.002), 0.008)
    return (f,)


def door_lock():
    """A steel door shut in its frame, its origin on the wall's face at the keyhole, 0.92 m over the floor, as low as a one-storey wall (1.6 m). `Moving`: the cylinder, which the wrench turns."""
    f = Part("Fixed")
    low, high, left, right = -0.92, 0.62, -0.74, 0.08
    mid, tall = (left + right) / 2, high - low
    f.box("door", (mid, (low + high) / 2, 0.015), (right - left, tall, 0.03), 0.004)
    for x in (left - 0.03, right + 0.03):
        f.box("dark", (x, (low + high + 0.03) / 2, 0.025), (0.06, tall + 0.03, 0.05), 0.004)
    f.box("dark", (mid, high + 0.015, 0.025), (right - left, 0.03, 0.05), 0.004)
    for y, h in ((-0.53, 0.50), (0.15, 0.62)):
        f.box("door", (mid - 0.03, y, 0.033), (0.54, h, 0.010), 0.003)              # two pressed panels
    f.box("steel", (0, 0.065, 0.034), (0.062, 0.29, 0.010), 0.003)                     # the lock's plate
    f.rod("steel", (0, 0, 0.036), (0, 0, 0.046), 0.024, sides=16)
    f.rod("steel", (0, 0.155, 0.036), (0, 0.155, 0.085), 0.012)                          # the handle, over the keyhole
    f.rod("steel", (0.008, 0.155, 0.080), (-0.125, 0.155, 0.080), 0.0095)
    m = Part("Moving", (0, 0, 0.05))
    m.rod("bolt", (0, 0, 0.040), (0, 0, 0.052), 0.016, sides=16)
    m.box("hole", (0, -0.002, 0.0525), (0.0045, 0.020, 0.002), 0.0)                    # the keyway
    return f, m


def lockpicks():
    """What he opens it with. `Pick`: from his fingers along -Z. `Wrench`: its origin in the keyhole, a leg into it along -Z and an arm along -Y to his fingers."""
    p = Part("Pick")
    p.rod("grip", (0, 0, 0.055), (0, 0, -0.022), 0.0062, sides=8)
    p.rod("steel", (0, 0, -0.022), (0, 0, -0.150), 0.0032, 0.0022, sides=6)
    w = Part("Wrench")
    w.box("steel", (0, 0, -0.012), (0.007, 0.0045, 0.034), 0.0)
    w.box("steel", (0, -0.052, 0.005), (0.008, 0.112, 0.0045), 0.0)
    w.box("grip", (0, -0.106, 0.005), (0.0125, 0.040, 0.0095), 0.0)
    return p, w


only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
os.makedirs(OUT, exist_ok=True)
for make in (lever_floor, lever_wall, lever_panel, valve_wall, valve_pipe, terminal, door_lock, lockpicks):
    if only and make.__name__ not in only:
        continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    faces = [p.build() for p in make()]
    path = os.path.join(OUT, make.__name__ + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_animations=False)
    print("[CONTROLS] %s: %s faces, %.1f KB" % (make.__name__, faces, os.path.getsize(path) / 1024))
