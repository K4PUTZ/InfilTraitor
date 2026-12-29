# Session record 2026-11-29/30 — AIM-DOME-3D: built, chosen, optimised, adopted

**Where it left off:** the grenade aim dome is the 3D one (commit `4f9d52b4`). Details: `INTERFACE_MASTER_PLAN` top blocks
(rounds 1-6 and the adoption), `DEVICE_DIAGNOSTICS_MASTER_PLAN` (Moto rows), POLISH-01 in `docs/production/milestones.md`
(refining the effect; `fcaab708` is the last commit with every variation behind flags).

- Look: LED crosses on the sphere (strong glow, curtain running up), lat/long grid, a light at the impact on the faces inside,
  the walls' section grid on the wall's own face. Old five passes, the shrapnel rays and all variations removed.
- Cost (Moto g04s, `tools/persistent/aim_dome_scenario.py`): aiming 24.0 ms (old dome 23.8), no aim unchanged, first aim
  79-82 ms (shaders warmed at load), PSS at rest +~20 MiB. `verify.py look` 0 px vs the pre-dome baseline.
- Found: a capture window takes the desktop's mouse (a take fired a grenade); a session card proposes the fix.

**Next (the launchers, from 2026-11-29's record):** the female's three launcher draws; the launcher 20 renders almost black; the
holster as the draw reversed; the MV-6 v2 conventions docs.
