"""agent_black_maps.py: the shirt, the tie, the belt and the gloves of the Agent's black dress, made from the maps he comes with (`TripoFigure.DRESSES`, 2026-12-25).

Each is its own map in one near-black, a touch blue, the cloth's grain kept: the brightest of it at the share of white the table says, the shirt the
lightest so the tie, the belt, the gloves and the pack read on it. They go to his `game/` folder, where the game lays them over his own; its trousers' map is the FULL
Agent's dark pair. A new map is imported as its neighbours are (compressed for the GPU, no mipmaps). Reimport after it.

  python3 tools/asset_generation/tripo/agent_black_maps.py
"""
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path.insert(0, os.path.join(ROOT, "tools/asset_generation"))
import model_paths as mp  # noqa: E402

SHARE = {"Outfit_Shirt": ("shirt_black", 0.30), "Outfit_Tie": ("tie_black", 0.16), "Outfit_Belt": ("belt_black", 0.16), "Body_Hands": ("hands_black", 0.20)}


def main():
    os.chdir(ROOT)
    for figure in mp.FIGURES:
        stem = mp.agent(figure, "game", f"AGENT_{figure.upper()}_LIGHT_{figure}_")
        settings = open(stem + "trousers_black.png.import").read().split("[params]")[1]
        for piece, (part, share) in SHARE.items():
            a = np.asarray(Image.open(stem + piece + ".png").convert("RGB")).astype(float)
            grey = a.mean(axis=2) if piece == "Outfit_Shirt" else a.max(axis=2)
            grey *= 255.0 * share / np.percentile(grey, 95)
            out = np.stack([grey * 0.98, grey * 0.98, grey * 1.06], axis=2)
            Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(stem + part + ".png")
            if not os.path.exists(stem + part + ".png.import"):
                with open(stem + part + ".png.import", "w") as f:
                    f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]' + settings)
            print(f"[agent_black_maps] {stem}{part}.png")


if __name__ == "__main__":
    main()
