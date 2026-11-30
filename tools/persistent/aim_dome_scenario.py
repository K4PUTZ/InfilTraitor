#!/usr/bin/env python3
##
## aim_dome_scenario.py — what the grenade aim dome costs on a handset (INTERFACE_MASTER_PLAN, AIM-DOME-3D, 2026-11-29): the old
## dome (five passes over everything) against the 3D prototype (`AIM_DOME_3D=1`), and the prototype layer by layer.
##
## WHAT IT MEASURES. One boot per run: PLAYGROUND, portrait, the gameplay zoom 1.0, view N, the camera on 23,4 (the brick wall the
## `aim_dome_proto*` takes aim at). Segment `idle`: nothing drawn, no aim (with the flag on, the world tint is compiled into the
## board but off). Segment `aim`: the launcher out and the aim held on 23,4. `bench_analyze.py` reads the board's frame time per
## segment; the run's `aim - idle` is what the aim costs. Uncapped (MAX_FPS=0): the frame time is the GPU's.
##
## RUNS. Each positional argument is one boot, `label[@KEY=value@...]`: a label starting with `off` leaves AIM_DOME_3D unset, any
## other sets it; the pairs are more dev flags. The layer ablation is `AIM_DOME_LAYERS` (ghost, shell, world, or none; the
## lat/long grid is drawn in the shell's pass since the round-5 optimisation, `AIM_DOME_GRID=0` drops it). Every run's log line
## `[DevFlags] N override(s) ...` is printed: a flag counts only once the handset says so.
##
## USAGE
##     python3 tools/persistent/aim_dome_scenario.py --device ZF524T5TG5 off on off on
##     python3 tools/persistent/aim_dome_scenario.py --device ZF524T5TG5 full "none@AIM_DOME_LAYERS=none" \
##         "world@AIM_DOME_LAYERS=world" "shell@AIM_DOME_LAYERS=shell" "nogrid@AIM_DOME_GRID=0"
## The APK must carry the code (`export_android.py --out temp/apk/<name>.apk --install --device <serial>`); the phone's screen on
## and unlocked. Logs land in `--out` (default temp/measure/aim_dome); the handset's dev_flags.cfg is removed at the end.
## Moto g04s, 2026-11-29: idle 18.1 / 18.4 ms (flag off / on), aim 24.4 (old dome) / 28.3 (3D); layers: no dome 18.8, world +1.7,
## ghost +0.0, shell +3.7, grid +3.4. Boots repeated to 0.1 ms. Round 5 (the tint in per-chunk twins, the grid in the shell's pass):
## idle 18.1 / 18.0, aim 23.8 / 25.0; no dome 18.2, shell + grid +4.0, world +2.3.
import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FILES = "/sdcard/Android/data/com.example.infiltraitor/files"
SCENARIO = ("framing portrait; centre 23,4; zoom 1.0; perspective N; frames 60; wait 8; mark idle; wait 12; "
            "draw grenade_launcher_zkvwhvu4tv; wait 3; aim 23,4; wait 3; mark aim; wait 16; quit")


## The `idle` and `aim` rows of one bench_analyze table: {segment: (ms/frame, render gpu)}.
def _segments(table: str) -> dict:
    seg = {}
    for ln in table.splitlines():
        cells = [c.strip() for c in ln.strip().strip("|").split("|")]
        if len(cells) >= 8 and cells[0] in ("idle", "aim") and cells[1] == "portrait":
            seg[cells[0]] = (float(cells[5]), float(cells[7]))
    return seg


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--device", required=True, help="adb serial (Moto g04s ZF524T5TG5, Galaxy A16 R5CY8122K7D)")
    ap.add_argument("--out", default=str(ROOT / "temp/measure/aim_dome"))
    ap.add_argument("--seconds", type=int, default=170)
    ap.add_argument("runs", nargs="+", help="label[@KEY=value@...]; a label starting with 'off' leaves AIM_DOME_3D unset")
    args = ap.parse_args()
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import device_run
    adb = device_run._find_adb()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    results = []
    try:
        for i, spec in enumerate(args.runs):
            parts = spec.split("@")
            label = parts[0]
            flags = {"MAP": "PLAYGROUND", "RNG_SEED": "1", "TELEMETRY": "1", "FRAME_PROBE": "1", "MAX_FPS": "0", "SCENARIO": SCENARIO}
            if not label.startswith("off"):
                flags["AIM_DOME_3D"] = "1"
            for kv in parts[1:]:
                key, _, value = kv.partition("=")
                flags[key] = value
            cfg = out / "dev_flags.cfg"
            cfg.write_text("".join("%s=%s\n" % kv for kv in flags.items()))
            log = out / ("%02d_%s.log" % (i, label))
            subprocess.run([adb, "-s", args.device, "shell", "mkdir", "-p", FILES], check=True)
            subprocess.run([adb, "-s", args.device, "push", str(cfg), FILES + "/dev_flags.cfg"], check=True, capture_output=True)
            print("=== %02d %s ===" % (i, label), flush=True)
            subprocess.run([sys.executable, str(ROOT / "tools/persistent/device_run.py"), "--device", args.device,
                            "--seconds", str(args.seconds), "--mem-poll", "4", "--save", str(log)], capture_output=True)
            confirm = [ln for ln in log.read_text(errors="ignore").splitlines() if "[DevFlags]" in ln]
            print("   " + (confirm[0].strip() if confirm else "NO [DevFlags] LINE: the flags never reached the game"), flush=True)
            bench = subprocess.run([sys.executable, str(ROOT / "tools/persistent/bench_analyze.py"), str(log)],
                                   capture_output=True, text=True)
            (out / ("%02d_%s.bench.txt" % (i, label))).write_text(bench.stdout + bench.stderr)
            results.append((label, _segments(bench.stdout)))
    finally:
        subprocess.run([adb, "-s", args.device, "shell", "rm", "-f", FILES + "/dev_flags.cfg"])
    print("\n| run | idle ms | idle gpu | aim ms | aim gpu | aim - idle |")
    print("|---|---|---|---|---|---|")
    for label, seg in results:
        if "idle" in seg and "aim" in seg:
            (im, ig), (am, ag) = seg["idle"], seg["aim"]
            print("| %s | %.1f | %.1f | %.1f | %.1f | %+.1f |" % (label, im, ig, am, ag, am - im))
        else:
            print("| %s | a segment is missing (%s): read its .bench.txt |" % (label, ", ".join(seg) or "none"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
