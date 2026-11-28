#!/usr/bin/env bash
# Windows test build: the game pack plus the official Godot Windows runtime, zipped.
#
#   tools/build_windows.sh <godot linux binary> <Godot_v4.7.2-stable_win64.exe>
#
# Writes build/windows/RaiseAbyss.{pck,exe} and build/RaiseAbyss_Windows.zip
# (RaiseAbyss/RaiseAbyss.exe, RaiseAbyss.pck, 실행방법.txt). The exe loads the .pck of the
# same name beside it, so no Windows export templates are needed. build/ is gitignored.
set -euo pipefail
GODOT="${1:?godot binary}"
WINEXE="${2:?Godot win64 exe}"
cd "$(dirname "$0")/.."
mkdir -p build/windows
"$GODOT" --headless --path . --export-pack "Windows Desktop" build/windows/RaiseAbyss.pck >/dev/null
cp "$WINEXE" build/windows/RaiseAbyss.exe
cp tools/windows_readme_ko.txt "build/windows/실행방법.txt"
python3 - <<'PY'
import os, zipfile
with zipfile.ZipFile("build/RaiseAbyss_Windows.zip", "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for f in ("RaiseAbyss.exe", "RaiseAbyss.pck", "실행방법.txt"):
        z.write(os.path.join("build/windows", f), "RaiseAbyss/" + f)
print("build/RaiseAbyss_Windows.zip", os.path.getsize("build/RaiseAbyss_Windows.zip") // 1048576, "MB")
PY
