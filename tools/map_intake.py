#!/usr/bin/env python3
"""Read-only map preflight. Does not extract, execute, or verify map contents."""

import argparse
import ctypes.util
import hashlib
import json
from pathlib import Path
import shutil
import sys


ROOT = Path(__file__).resolve().parents[1]


def candidates():
    """Only examine the project root and designated source-map directory."""
    return sorted(
        p for directory in (ROOT, ROOT / "maps") if directory.is_dir()
        for p in directory.iterdir()
        if p.is_file() and p.suffix.lower() in {".w3x", ".w3m"}
    )


def inspect(path):
    digest = hashlib.sha256()
    markers = []
    size = 0
    prefix = b""
    # MPQ headers are normally searched on 512-byte boundaries. This is only
    # a signature check; StormLib must validate archive structure afterwards.
    with path.open("rb") as stream:
        while chunk := stream.read(1024 * 1024):
            if size == 0:
                prefix = chunk[:4]
            digest.update(chunk)
            for offset in range(0, len(chunk) - 3, 512):
                if chunk[offset:offset + 4] == b"MPQ\x1a":
                    markers.append(size + offset)
            size += len(chunk)
    return {
        "file": str(path.resolve()),
        "bytes": size,
        "sha256": digest.hexdigest(),
        "warcraft_header_marker": prefix == b"HM3W",
        "aligned_mpq_header_candidates": markers,
        "archive_validated": False,
        "target_version_verified": False,
        "mechanics_verified": False,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("map", nargs="?", type=Path)
    args = parser.parse_args()
    paths = [args.map] if args.map else candidates()
    report = {
        "target": "TKoK 3.5.15 English Version 8e",
        "tools": {
            "python": sys.version.split()[0],
            "stormlib": ctypes.util.find_library("storm"),
            **{name: shutil.which(name) for name in
               ("node", "npm", "godot", "godot4", "dotnet")},
        },
    }
    if len(paths) != 1:
        report.update(status="source_missing" if not paths else "selection_required",
                      candidates=[str(p) for p in paths],
                      next_step="Supply exactly one map path; no archive was inspected.")
        code = 2
    else:
        try:
            report["map"] = inspect(paths[0])
            report["status"] = "intake_only"
            report["next_step"] = "Validate and extract read-only with StormLib; verify embedded version."
            code = 0
        except OSError as error:
            report.update(status="read_failed", error=str(error))
            code = 2
    print(json.dumps(report, indent=2))
    return code


if __name__ == "__main__":
    raise SystemExit(main())
