# Session record 2026-12-10 to 12 — the four thugs' faces, the light textures as default, the Agents' painted faces in the game

Continues `RESUMO_SESSAO_2026-12-09_THUGS_THREE_INSTALLED.md`. Commits `8cf2321a` to `4c936a79`, all on `main`. The details live in the
owner plans named below; this file is the resume point.

## Done
- **The four thugs wear the Director's faces** (`ENEMIES_MASTER_PLAN` §12.16). biker_male: two temple holes closed and his beard joined
  into the head. biker_female: her ponytail on a map of its own, her jeans' UV folds moved, a hole beside her mouth closed, her face,
  hair and body paint his. The Director accepted the four meshes as they are.
- **The fine-tooth mesh check** (`enemy_mesh_check.py`) is a step for every new model: `docs/pipelines/enemy_thug_pipeline.md`, step 12b.
- **Face PSDs left git**: they live only on the Director's disk (`biker_female`'s hair PSD stays versioned).
- **The light textures are the default** (*"usar a versão mais leve como default"*): the thugs' heads read at 1024, the light Agents' maps
  compressed, no mipmaps on heads. On the Moto, PLAYGROUND's total memory went from 996-1 013 to 738-767 MiB.
- **The "high" tier was evaluated, not built** (`PERFORMANCE_BUDGET_MASTER_PLAN` §1a): possible, no gain visible; belongs to M7.0.
- **The faces he painted for the Agents on 2026-11-08 reached the game**, both figures, and their hands match the skin
  (`CHARACTER_MASTER_PLAN` §7a). Godot draws the PNG beside an Agent's GLB; `glb_swap_image.py` writes both now.
- `verify.py look` PASSED at the end; the stored light baseline is of the final look.

## State to know
- **The Moto has an older build**, without the Agents' new faces and hands. The Director wants no new build now (2026-12-12).
- **The memory margin is thin:** one to five more distinct characters on PLAYGROUND reopen the phone's 256 MiB block.
- **An Agent's face does not update by itself** when its master is saved: 512 map, then `glb_swap_image.py`, then a game capture; the
  hands again if the skin's tone changed. A thug's head PNG is read directly.
- **Uncommitted on purpose, the Director's:** `HEAD_BODY_CORP_MALE.blend`, `HEAD_BODY_BIKER_FEMALE.blend`,
  `enemy_soldier_male_head.jpg`, and the `.DS_Store` files. The game reads none of them.

## Next
1. The club test on a thug; the FID guard's Black head on corp_male's body, with dark hands (`ENEMIES` §12.16).
2. The enemies' faction, rank and palette by map data, and a weapon in sight (`ENEMIES` §12.15, §5a; waits for GAMEPLAY-01).
3. At POLISH-01: the four thugs' texture looked at again, the purple triangle on biker_female's forehead included.
4. At M7.0: the device profiles; smoothed edges are a candidate there (light dots on the hair's edge, phone cost unmeasured).
