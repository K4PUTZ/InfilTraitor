"""Takes the images out of a GLB whose maps the game reads from textures/ itself (`ActorMesh3D.TRIPO_BY_FAMILY`, `maps`).

An image left inside is extracted beside the model by Godot's importer, uncompressed and with mipmaps, and stays in the phone's
memory although the game replaces it at load: 21 MiB for a 2048 map (2026-12-18, PERFORMANCE_BUDGET_MASTER_PLAN).

    python3 glb_strip_images.py <glb> [...]        in place; a GLB without images is left alone
"""
import json
import struct
import sys

for path in sys.argv[1:]:
    raw = open(path, "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    j, blob = json.loads(raw[20:20 + n]), raw[28 + n:]
    if not j.get("images"):
        print(f"[glb_strip_images] {path}: no image inside")
        continue
    gone = {im["bufferView"] for im in j["images"]}
    for m in j.get("materials", []):
        if {k for k in m if k.endswith("Texture")} or set(m.get("pbrMetallicRoughness", {})) & {"metallicRoughnessTexture"}:
            raise SystemExit(f"[glb_strip_images] {path}: {m['name']} carries more than a colour map, which the game would lose")
        m.get("pbrMetallicRoughness", {}).pop("baseColorTexture", None)
    for k in ("images", "textures", "samplers"):
        j.pop(k, None)
    views, out, where = [], bytearray(), {}
    for i, v in enumerate(j["bufferViews"]):
        if i in gone:
            continue
        while len(out) % 4:
            out.append(0)
        at = v.get("byteOffset", 0)
        where[i] = len(views)
        views.append(dict(v, byteOffset=len(out)))
        out += blob[at:at + v["byteLength"]]
    while len(out) % 4:
        out.append(0)
    j["bufferViews"] = views
    for a in j["accessors"]:
        a["bufferView"] = where[a["bufferView"]]
    j["buffers"] = [{"byteLength": len(out)}]
    text = json.dumps(j, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(out)) + struct.pack("<II", len(text), 0x4E4F534A) + text
                + struct.pack("<II", len(out), 0x004E4942) + out)
    print(f"[glb_strip_images] {path}: {len(gone)} images out, {len(raw) // 1024} -> {(28 + len(text) + len(out)) // 1024} KB")
