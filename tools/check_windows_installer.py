#!/usr/bin/env python3
"""Exercise the installer in an explicitly marked, disposable Wine prefix.

Create PREFIX/.tkok-installer-test before running. Never use a personal prefix.
Wine is a compatibility check, not a substitute for clean Windows testing.
"""
import argparse
import getpass
import hashlib
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
KEY = r"HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TKoK"
FILES = ("TKoK.exe", "TKoK.pck", "README.txt", "GODOT-LICENSE.txt", "GODOT-COPYRIGHT.txt")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wine", required=True, type=Path)
    parser.add_argument("--prefix", required=True, type=Path)
    parser.add_argument("--installer", required=True, type=Path)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    prefix = args.prefix.resolve()
    if not (prefix / ".tkok-installer-test").is_file():
        parser.error("The prefix must have a .tkok-installer-test marker and contain no personal data.")
    env = dict(os.environ, WINEPREFIX=str(prefix), WINEARCH="win64", WINEDEBUG="-all",
               WINEDLLOVERRIDES="mscoree,mshtml,winemenubuilder.exe=")
    profile = prefix / "drive_c/users" / getpass.getuser()
    appdata = profile / "AppData/Roaming"
    installed = profile / "AppData/Local/Programs/TKoK"
    shortcuts = appdata / "Microsoft/Windows/Start Menu/Programs/TKoK"
    saves = appdata / "TKoK/saves"
    for path in (installed, shortcuts, saves):
        if not path.resolve().is_relative_to(prefix):
            parser.error(f"Test path escapes prefix: {path}")
    # Wine normally maps Desktop to the real host. Isolate it before uninstall.
    desktop = profile / "Desktop"
    if desktop.is_symlink():
        desktop.unlink()
    desktop.mkdir(exist_ok=True)

    def run(exe, *arguments, expected=0):
        result = subprocess.run([str(args.wine.resolve()), str(exe), *arguments],
                                env=env, capture_output=True, timeout=90)
        output = (result.stdout + result.stderr).decode("utf-8", errors="replace")
        if result.returncode != expected or "SCRIPT ERROR:" in output or "ERROR:" in output:
            raise RuntimeError(f"{Path(exe).name} returned {result.returncode}\n{output}")
        return output

    reg = prefix / "drive_c/windows/system32/reg.exe"

    def remove():
        # _?= runs the uninstaller in place, so subprocess waits for completion.
        win_path = "C:\\" + str(installed.relative_to(prefix / "drive_c")).replace("/", "\\")
        run(installed / "Uninstall.exe", "/S", "_?=" + win_path)
        # In-place execution cannot remove its own executable.
        (installed / "Uninstall.exe").unlink(missing_ok=True)

    if (installed / "Uninstall.exe").exists():
        remove()
    saves.mkdir(parents=True, exist_ok=True)
    legacy = {"schema_version": 1, "hero": {"name": "Installer check", "class_id": "warrior"},
              "mode": "solo", "location": {"area_id": "prototype_camp", "x": 270, "y": 380}}
    expected_saves = {"journey.json": json.dumps(legacy).encode(), "journey.backup.json": b"backup sentinel"}
    for name, content in expected_saves.items():
        (saves / name).write_bytes(content)

    def check_saves():
        for name, content in expected_saves.items():
            assert (saves / name).read_bytes() == content, f"Save changed: {name}"

    def check_payload():
        for name in FILES:
            assert (installed / name).read_bytes() == (ROOT / "build/windows" / name).read_bytes(), name
        assert (installed / "Uninstall.exe").is_file()
        for name in ("TKoK.lnk", "Uninstall TKoK.lnk"):
            assert (shortcuts / name).read_bytes()[:4] == b"L\0\0\0", name
        assert "DisplayVersion" in run(reg, "query", KEY)
        check_saves()

    setup = args.installer.resolve()
    run(setup, "/S")
    check_payload()
    print("PASS: install, payload, Start menu, uninstall registration, existing saves", flush=True)
    (installed / "keep-me.txt").write_text("unrelated file")
    run(installed / "TKoK.exe", "--headless", "--quit-after", "5")
    for test in ("test_combat.gd", "test_saves.gd", "test_difficulties.gd", "test_shell.gd", "test_broodmother.gd", "test_progression.gd", "test_campaign.gd", "test_gathering.gd"):
        script = "Z:" + str(ROOT / "game/tests" / test)
        flags = [] if args.render and test in ("test_shell.gd", "test_broodmother.gd", "test_progression.gd", "test_campaign.gd", "test_gathering.gd") else ["--headless"]
        output = run(installed / "TKoK.exe", *flags, "--script", script)
        assert "PASS:" in output, output
        print(f"PASS: installed Windows executable / {test}", flush=True)
    check_saves()
    run(setup, "/S")
    check_payload()
    print("PASS: reinstall preserves save/backup and replaces payload", flush=True)
    before = hashlib.sha256((installed / "TKoK.exe").read_bytes()).digest()
    run(reg, "add", KEY, "/v", "DisplayVersion", "/t", "REG_SZ", "/d", "99.0.0", "/f")
    run(setup, "/S", expected=1)
    assert hashlib.sha256((installed / "TKoK.exe").read_bytes()).digest() == before
    assert "99.0.0" in run(reg, "query", KEY)
    print("PASS: downgrade rejected without replacing the installed game", flush=True)
    remove()
    assert not any((installed / name).exists() for name in FILES)
    assert not shortcuts.exists()
    assert (installed / "keep-me.txt").read_text() == "unrelated file"
    run(reg, "query", KEY, expected=1)
    check_saves()
    print("PASS: uninstall removes game/shortcuts/registration and keeps saves/unrelated files", flush=True)


if __name__ == "__main__":
    main()
