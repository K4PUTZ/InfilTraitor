# Session summary — 2026-12-18: the pool thugs' outfits, then what they cost

## Done
- **The outfits, painted by rule** (ENEMIES §12.17, `d30bff57` to `8d499a80`): `enemy_outfit_specs.py` (one grammar, four outfits:
  Bunsen, Calm Waters, Corporation, FID) and `enemy_outfit.py` paint the Agent's coatless body, one 1024 atlas per thug. The Director's
  corrections on the way: the side seam and the stripe follow the leg below the knee; no stitch line on the shins; one fly stitch and
  two scoop pockets on the jeans; the lacing lies along each shoe's own sole. He approved the proofs and saw them in the game.
- **The Moto's benchmark he asked for**: PLAYGROUND had been back at the 1 024 MiB ceiling since the pool entered the game on 12-17.
- **One shared body, arms only where used** (ENEMIES §12.18, `ebf82ed6`; he asked for everything that could make it more efficient):
  `enemy_pool_pack.py` writes `enemies/shared/game/POOL_BODY_<FIG>.glb` and a head per thug from the whole models, which live in `work/`
  now; no image in any of them. `ActorMesh3D`: a pool row's `body`, the arms' layers built at the first weapon or throw, the pose paths
  and timelines shared per figure, idle layers switched off.
- **Found: biker_female had stood frozen in the rest pose since 12-17** (her skeleton was `Armature_F`, no track found it). Fixed.

## Numbers (Moto g04s, PLAYGROUND; `PERFORMANCE_BUDGET_MASTER_PLAN`, the 2026-12-18 block)
- TOTAL PSS peak 1 025 -> 739 MiB; engine video peak 276.2 -> 143.9; the characters' load 4.6 -> 1.35 s; the map opens 3.3 s sooner.
- CPU per frame 14.0 -> 11.8 ms (all threads). The frame itself is the GPU's and stays at 21.7 ms uncapped (it was 21.9).
- Look: 4 440 film frames of both Agents and the guards, old code against new, all identical; the smaller textures change 10 to 24 pixels of a
  guard by more than 8/255 at the closest zoom.

## Open
- **Weapons in the guards' hands: BUILT the same day** (ENEMIES §12.19), then made to vary: four relaxed holds (five for the shotgun) that
  change with time, one hand or both standing, both walking; the guards now walk instead of sliding, at 0.56 s a cell and all at once
  while nobody is in combat (to be judged at the GAMEPLAY milestone). Next: his look, then the alert / search
  poses and the pistol-only ones. The Moto has not been measured with the weapons on.
- **biker_female has no club blow nor falls**: the one-shots of 12-14 are in the male game set only. Struck, she stays standing and the
  log says which clip is missing.
- The old `*_LIGHT.glb` thug bodies stay in `TRIPO_BY_FAMILY`, unused by PLAYGROUND.
- The officer (guard 5) left PLAYGROUND and the old rig was deleted later on (`RESUMO_SESSAO_2026-12-19_GUARDS_HOLDS_ALERT_PISTOLS.md`).
