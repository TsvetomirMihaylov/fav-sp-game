#!/usr/bin/env bash
set -euo pipefail
tkok_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tkok_version="$(python3 "$tkok_root/tools/windows_version.py")"
tkok_engine="${TKOK_GODOT:-$tkok_root/.tools/godot/Godot_v4.5.1-stable_linux.x86_64}"
if [[ ! -x "$tkok_engine" ]]; then
  echo "Set TKOK_GODOT to the Godot 4.5.1 standard executable." >&2
  exit 1
fi
if [[ "$("$tkok_engine" --version)" != 4.5.1.stable.* ]]; then
  echo "This export is pinned to Godot 4.5.1 stable." >&2
  exit 1
fi
if [[ ! -f "$tkok_root/.tools/godot/templates/windows_release_x86_64.exe" ]]; then
  echo "Install the pinned export template as described in docs/windows-build.md." >&2
  exit 1
fi
mkdir -p "$tkok_root/build/windows"
"$tkok_engine" --headless --path "$tkok_root/game" --export-release "Windows x64" "$tkok_root/build/windows/TKoK.exe"
cp "$tkok_root/packaging/GODOT-LICENSE.txt" "$tkok_root/build/windows/"
cp "$tkok_root/packaging/GODOT-COPYRIGHT.txt" "$tkok_root/build/windows/"
cp "$tkok_root/packaging/WINDOWS-README.txt" "$tkok_root/build/windows/README.txt"
python3 - "$tkok_root" "$tkok_version" <<'PY'
import hashlib
from pathlib import Path
import sys
from zipfile import ZipFile, ZIP_DEFLATED
root = Path(sys.argv[1])
archive = root / f'build/TKoK-{sys.argv[2]}-windows-x64.zip'
with ZipFile(archive, 'w', compression=ZIP_DEFLATED) as z:
    for name in ('TKoK.exe', 'TKoK.pck', 'README.txt', 'GODOT-LICENSE.txt', 'GODOT-COPYRIGHT.txt'):
        z.write(root / 'build/windows' / name, 'TKoK/' + name)
with archive.open('rb') as f:
    digest = hashlib.file_digest(f, 'sha256').hexdigest()
archive.with_suffix('.zip.sha256').write_text(f'{digest}  {archive.name}\n')
print(f'Windows package: {archive}\nSHA256: {digest}')
PY
