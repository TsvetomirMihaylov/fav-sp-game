#!/usr/bin/env bash
set -euo pipefail
tkok_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tkok_compiler="${TKOK_MAKENSIS:-}"
if [[ -z "$tkok_compiler" ]]; then
  if command -v makensis >/dev/null 2>&1; then
    tkok_compiler="$(command -v makensis)"
  else
    tkok_compiler="$tkok_root/.tools/nsis/root/usr/bin/makensis"
    export NSISDIR="$tkok_root/.tools/nsis/root/usr/share/nsis"
  fi
fi
if [[ ! -x "$tkok_compiler" ]]; then
  echo "Install NSIS 3.09+ or set TKOK_MAKENSIS; see docs/windows-build.md." >&2
  exit 1
fi
bash "$tkok_root/tools/export_windows.sh"
tkok_version="$(python3 "$tkok_root/tools/windows_version.py")"
tkok_setup="$tkok_root/build/TKoK-$tkok_version-windows-x64-setup.exe"
"$tkok_compiler" -V3 -WX \
  "-DTKOK_PACKAGE_DIR=$tkok_root/build/windows" \
  "-DTKOK_VERSION=$tkok_version" \
  "-DTKOK_OUT_FILE=$tkok_setup" \
  "$tkok_root/packaging/windows-installer.nsi"
python3 - "$tkok_setup" <<'PY'
import hashlib
from pathlib import Path
import sys
installer = Path(sys.argv[1])
with installer.open('rb') as f:
    digest = hashlib.file_digest(f, 'sha256').hexdigest()
installer.with_suffix('.exe.sha256').write_text(f'{digest}  {installer.name}\n')
print(f'Windows installer: {installer}\nSHA256: {digest}')
PY
