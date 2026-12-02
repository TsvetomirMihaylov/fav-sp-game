#!/usr/bin/env python3
"""Read-only Linux StormLib extraction with an inventory and source hashes.

No extracted content is executed. Unknown names and missing standard files do
not establish that a map lacks a system. Requires a compatible libstorm ABI.
"""

import argparse
import ctypes as C
import ctypes.util
import hashlib
import json
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
DWORD = C.c_uint32
HANDLE = C.c_void_p
STANDARD = [
    "(listfile)", "(attributes)", "war3map.j", "Scripts\\war3map.j",
    "war3map.lua", "war3map.w3i", "war3map.wts", "war3map.w3u",
    "war3map.w3t", "war3map.w3a", "war3map.w3h", "war3map.w3q",
    "war3map.w3b", "war3map.w3d", "war3map.w3e", "war3map.wpm",
    "war3mapUnits.doo", "war3map.doo", "war3map.w3r", "war3map.wtg",
    "war3map.wct", "war3map.imp", "war3mapMisc.txt", "war3mapSkin.txt",
]


class FindData(C.Structure):
    # StormPort.h defines MAX_PATH as 1024 on Linux, not Windows' 260.
    _fields_ = [("name", C.c_char * 1024), ("plain_name", C.c_void_p)] + [
        (name, DWORD) for name in ("hash_index", "block_index", "size",
        "flags", "compressed_size", "time_lo", "time_hi", "locale")
    ]


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def safe_path(root, name):
    normalized = name.replace("\\", "/")
    parts = PurePosixPath(normalized)
    if (parts.is_absolute() or not parts.parts or ".." in parts.parts
            or ":" in normalized or any(ord(ch) < 32 for ch in normalized)):
        raise ValueError(f"Unsafe archive member: {name!r}")
    target = root.joinpath(*parts.parts)
    if not target.resolve().is_relative_to(root.resolve()) or target == root:
        raise ValueError(f"Archive member escapes output: {name!r}")
    return target


def load_library(path=None):
    local = ROOT / ".tools/stormlib/root/usr/lib"
    if path is None and (local / "libstorm.so.9.22.0").exists():
        for dependency in ("libtommath.so.1.2.1", "libtomcrypt.so.1.0.1"):
            candidate = local / "x86_64-linux-gnu" / dependency
            if candidate.exists():
                C.CDLL(str(candidate), mode=C.RTLD_GLOBAL)
        path = str(local / "libstorm.so.9.22.0")
    path = path or ctypes_library()
    lib = C.CDLL(path)
    signatures = {
        "SFileOpenArchive": ([C.c_char_p, DWORD, DWORD, C.POINTER(HANDLE)], C.c_bool),
        "SFileCloseArchive": ([HANDLE], C.c_bool),
        "SFileOpenFileEx": ([HANDLE, C.c_char_p, DWORD, C.POINTER(HANDLE)], C.c_bool),
        "SFileCloseFile": ([HANDLE], C.c_bool),
        "SFileGetFileSize": ([HANDLE, C.POINTER(DWORD)], DWORD),
        "SFileReadFile": ([HANDLE, C.c_void_p, DWORD, C.POINTER(DWORD), C.c_void_p], C.c_bool),
        "SFileFindFirstFile": ([HANDLE, C.c_char_p, C.POINTER(FindData), C.c_char_p], HANDLE),
        "SFileFindNextFile": ([HANDLE, C.POINTER(FindData)], C.c_bool),
        "SFileFindClose": ([HANDLE], C.c_bool),
        "GetLastError": ([], DWORD),
    }
    for name, (arguments, result) in signatures.items():
        function = getattr(lib, name)
        function.argtypes, function.restype = arguments, result
    return lib, path


def ctypes_library():
    result = C.util.find_library("storm")
    if not result:
        raise RuntimeError("StormLib not found. See docs/tooling.md or pass --library.")
    return result


def extract(source, output, library=None):
    original_hash = sha256(source)
    output = output / original_hash
    raw = output / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    lib, library_path = load_library(library)
    archive = HANDLE()
    if not lib.SFileOpenArchive(str(source.resolve()).encode(), 0, 0x100, C.byref(archive)):
        raise RuntimeError(f"Cannot open MPQ: StormLib error {lib.GetLastError()}")
    manifest = {"map_sha256": original_hash, "map_bytes": source.stat().st_size,
                "library": library_path, "read_only": True, "entries": [],
                "probes": [], "enumeration_complete": False}
    inventory = {}
    try:
        data = FindData()
        found = lib.SFileFindFirstFile(archive, b"*", C.byref(data), None)
        if found and found != C.c_void_p(-1).value:
            try:
                while True:
                    name = data.name.decode("latin1")
                    inventory[(name, data.locale)] = {
                        "name": name, "locale": data.locale, "block_index": data.block_index,
                        "size": data.size, "compressed_size": data.compressed_size,
                    }
                    if len(inventory) > 20000:
                        raise RuntimeError("Archive exceeds the 20,000-member inventory limit")
                    if not lib.SFileFindNextFile(found, C.byref(data)):
                        manifest["enumeration_end_code"] = lib.GetLastError()
                        manifest["enumeration_complete"] = lib.GetLastError() == 1001
                        break
            finally:
                lib.SFileFindClose(found)
        else:
            manifest["enumeration_error"] = lib.GetLastError()
        manifest["enumerated_count"] = len(inventory)
        existing = {name.lower() for name, _ in inventory}
        for name in STANDARD:
            if name.lower() not in existing:
                inventory[(name, 0)] = {"name": name, "locale": 0, "standard_probe": True}
        total = 0
        for (_, _), entry in sorted(inventory.items()):
            destination_list = manifest["probes"] if entry.get("standard_probe") else manifest["entries"]
            destination_list.append(entry)
            if entry["locale"] != 0:
                entry["status"] = "non_neutral_locale_not_extracted"
                continue
            file = HANDLE()
            if not lib.SFileOpenFileEx(archive, entry["name"].encode("latin1"), 0, C.byref(file)):
                entry.update(status="open_failed", error=lib.GetLastError())
                continue
            try:
                high = DWORD()
                size = lib.SFileGetFileSize(file, C.byref(high))
                if high.value or size > 64 * 1024 * 1024 or total + size > 512 * 1024 * 1024:
                    entry["status"] = "extraction_size_limit"
                    continue
                target = safe_path(raw, entry["name"])
                content = C.create_string_buffer(size)
                read = DWORD()
                if size and (not lib.SFileReadFile(file, content, size, C.byref(read), None) or read.value != size):
                    entry.update(status="read_failed", error=lib.GetLastError(), bytes_read=read.value)
                    continue
                payload = content.raw[:size]
                if target.exists() and target.read_bytes() != payload:
                    raise ValueError("Refusing to overwrite different extracted content")
                target.parent.mkdir(parents=True, exist_ok=True)
                if not target.exists():
                    with target.open("xb") as stream:
                        stream.write(payload)
                entry.update(status="extracted", size=size, sha256=hashlib.sha256(payload).hexdigest(),
                             output=str(target.relative_to(output)))
                total += size
            except (OSError, ValueError) as error:
                entry.update(status="output_failed", error=str(error))
            finally:
                lib.SFileCloseFile(file)
    finally:
        lib.SFileCloseArchive(archive)
    manifest["source_unchanged"] = sha256(source) == original_hash
    manifest["extracted_bytes"] = total
    (output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    if not manifest["source_unchanged"]:
        raise RuntimeError("Source changed during extraction")
    all_entries = manifest["entries"] + manifest["probes"]
    print(json.dumps({"output": str(output), "map_sha256": original_hash,
                      "enumerated": manifest["enumerated_count"],
                      "extracted": sum(e["status"] == "extracted" for e in all_entries),
                      "extracted_bytes": total,
                      "source_unchanged": manifest["source_unchanged"]}, indent=2))
    return manifest


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("map", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / "extracted")
    parser.add_argument("--library")
    args = parser.parse_args()
    extract(args.map, args.output, args.library)
