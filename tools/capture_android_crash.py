"""Capture a ONE PAIR crash without reinstalling the game or clearing its data.

Only game-process logs, crash reports naming the package, and matching system
messages are written. Other apps' logs are discarded in memory. Nothing uploads.
"""
import argparse
import datetime
import json
from pathlib import Path
import re
import subprocess
import threading
import time

PACKAGE = "com.onepair.game.prototype"
LINE = re.compile(r"^\d\d-\d\d\s+\S+\s+(\d+)\s+(\d+)\s+[VDIWEF]\s+([^:]+):")


def select_game_lines(lines, game_pids):
    # Native tombstones are emitted by a separate crash-report process.
    crash_pids = set()
    for line in lines:
        match = LINE.match(line)
        if match and match[3].strip() in ("DEBUG", "AndroidRuntime") and PACKAGE in line:
            crash_pids.add(match[1])
    selected = []
    for line in lines:
        match = LINE.match(line)
        if PACKAGE in line or (match and (
            match[1] in game_pids or
            (match[1] in crash_pids and match[3].strip() in ("DEBUG", "AndroidRuntime"))
        )):
            selected.append(line)
    return selected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--adb", type=Path, required=True)
    parser.add_argument("--device")
    parser.add_argument("--seconds", type=int, default=60)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if not 10 <= args.seconds <= 180:
        parser.error("Capture duration must be 10 to 180 seconds.")
    adb = str(args.adb.resolve())
    listing = subprocess.run([adb, "devices"], capture_output=True, text=True, check=True).stdout
    entries = [line.split()[:2] for line in listing.splitlines()[1:] if len(line.split()) >= 2]
    if args.device:
        entries = [entry for entry in entries if entry[0] == args.device]
    usable = [entry[0] for entry in entries if entry[1] == "device"]
    if not usable:
        raise SystemExit("No authorized phone connected. Connect by USB, enable USB debugging, and accept the phone's Allow USB debugging prompt.")
    if len(usable) != 1:
        raise SystemExit("More than one device is connected. Select one with --device SERIAL.")
    prefix = [adb, "-s", usable[0]]

    def run(*command):
        result = subprocess.run(prefix + list(command), capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=20)
        if result.returncode:
            raise RuntimeError(result.stderr.strip() or result.stdout.strip())
        return result.stdout.strip()

    if not run("shell", "pm", "path", PACKAGE).startswith("package:"):
        raise SystemExit("ONE PAIR is not installed on this phone.")
    info = {"captured_at": datetime.datetime.now().isoformat(), "package": PACKAGE}
    for name, prop in [("model", "ro.product.model"), ("android", "ro.build.version.release"),
                       ("sdk", "ro.build.version.sdk"), ("abis", "ro.product.cpu.abilist")]:
        info[name] = run("shell", "getprop", prop)
    package_details = run("shell", "dumpsys", "package", PACKAGE)
    info["installed_version"] = [line.strip() for line in package_details.splitlines() if "versionCode=" in line or "versionName=" in line]
    lines = []
    capture = subprocess.Popen(prefix + ["logcat", "-b", "main", "-b", "system", "-b", "crash", "-v", "threadtime", "-T", "1"],
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, encoding="utf-8", errors="replace")
    def read_logs():
        for line in capture.stdout:
            lines.append(line.rstrip())
    reader = threading.Thread(target=read_logs, daemon=True)
    reader.start()
    pids = set()
    try:
        run("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER", "-p", PACKAGE)
        print(f"Recording for {args.seconds} seconds. On the phone, open Play Together, then tap Solo Practice. Leave the app closed if it crashes.", flush=True)
        deadline = time.monotonic() + args.seconds
        while time.monotonic() < deadline:
            # pidof exits 1 when the app is closed; that is expected after a crash.
            state = subprocess.run(prefix + ["shell", "pidof", PACKAGE], capture_output=True, text=True, timeout=5)
            pids.update(value for value in state.stdout.split() if value.isdecimal())
            time.sleep(1)
    finally:
        capture.terminate()
        try:
            capture.wait(timeout=5)
        except subprocess.TimeoutExpired:
            capture.kill(); capture.wait(timeout=5)
        reader.join(timeout=5)
    selected = select_game_lines(lines, pids)
    info["observed_game_pids"] = sorted(pids)
    info["log_lines"] = len(selected)
    info["native_or_java_crash_logged"] = any("Fatal signal" in line or "FATAL EXCEPTION" in line or ">>> " + PACKAGE in line for line in selected)
    folder = args.output.resolve() / datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    folder.mkdir(parents=True, exist_ok=False)
    (folder / "phone.json").write_text(json.dumps(info, indent=2), encoding="utf-8")
    (folder / "one-pair-crash.log").write_text("\n".join(selected) + "\n", encoding="utf-8")
    print("Capture saved locally to: " + str(folder), flush=True)
    print("No data was cleared or uploaded. A missing fatal line does not prove the app is healthy.", flush=True)


if __name__ == "__main__":
    main()
