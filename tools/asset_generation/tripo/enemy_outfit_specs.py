"""The thugs' outfits on the shared body, as data (ENEMIES_MASTER_PLAN §12.17).

One grammar for every faction: the same garments, the same places, the same sizes. An outfit only picks colours (sRGB 0-255) and
which trimmings it wears. Sizes are metres on the figure (1 m tall), heights are placed between the skeleton's joints by
enemy_outfit.py, so one spec fits both figures.

Trimmings and their rule (why each is there):
  collar     "none" | "crew" | "point" (a dress / uniform collar) | "stand" (tactical)
  closure    "henley" (three buttons to mid-chest) | "zip" (quarter zip) | "buttons" (full placket)
  chest      patch pockets with flap and button, a pair: only a uniform carries them
  sleeve     zip pocket on each upper arm: only the field shirt (the chest is under a vest there)
  shoulders  "none" | "epaulettes" (rank is worn) | "reinforced" (a rifle sling and a vest rub there)
  cuffs      "rib" (knit) | "button" (woven)
  elbows     reinforcement patch: field wear only
  trousers   "jeans" (curved front pockets, coin pocket, back patch pockets, gold thread)
             "cargo" (slant pockets, thigh cargo pockets, knee patches, double seat)
             "dress" (slant pockets, pressed crease, back welt pockets)
             "uniform" (dress cut, side stripe)
  belt       every trouser has loops; "leather" (holes, pin buckle) | "webbing" (stitched rows)
  boots      "work" | "combat" (high lacing) | "dress" (toe seam, no lacing seen)
"""

OUTFITS = {
    "bunsen": {
        "shirt": {"colour": (98, 104, 66), "weave": "knit", "collar": "crew", "closure": "henley", "cuffs": "rib", "hem_rib": True},
        "trousers": {"colour": (84, 112, 138), "kind": "jeans", "thread": (178, 142, 78)},
        "belt": {"kind": "leather", "colour": (62, 40, 24), "metal": (150, 146, 138)},
        "shoes": {"kind": "work", "colour": (38, 32, 28), "sole": (20, 18, 17), "lace": (24, 20, 18)},
    },
    "calm_waters": {
        "shirt": {"colour": (112, 114, 114), "panel": (66, 68, 70), "weave": "knit", "collar": "stand", "closure": "zip",
                  "shoulders": "reinforced", "sleeve": True, "elbows": True, "cuffs": "button"},
        "trousers": {"colour": (70, 71, 73), "kind": "cargo", "thread": (108, 108, 108)},
        "belt": {"kind": "webbing", "colour": (38, 38, 38), "metal": (62, 62, 64)},
        "shoes": {"kind": "combat", "colour": (30, 29, 28), "sole": (16, 16, 16), "lace": (58, 56, 52)},
    },
    "corp": {
        "shirt": {"colour": (74, 40, 80), "weave": "poplin", "collar": "point", "closure": "buttons", "cuffs": "button",
                  "button": (36, 24, 40)},
        "trousers": {"colour": (30, 29, 32), "kind": "dress", "thread": (62, 60, 66)},
        "belt": {"kind": "leather", "colour": (22, 20, 20), "metal": (168, 170, 174)},
        "shoes": {"kind": "dress", "colour": (20, 18, 18), "sole": (10, 10, 10), "lace": (14, 14, 14)},
    },
    "fid": {
        "shirt": {"colour": (58, 104, 162), "weave": "poplin", "collar": "point", "closure": "buttons", "chest": True,
                  "shoulders": "epaulettes", "cuffs": "button", "button": (34, 58, 96)},
        "trousers": {"colour": (34, 42, 72), "kind": "uniform", "thread": (70, 82, 120), "stripe": (206, 210, 216)},
        "belt": {"kind": "webbing", "colour": (26, 28, 36), "metal": (172, 160, 120)},
        "shoes": {"kind": "combat", "colour": (24, 23, 24), "sole": (12, 12, 12), "lace": (42, 40, 40)},
    },
}
