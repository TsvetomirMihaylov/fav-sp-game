#!/usr/bin/env python3
"""Select encounter source records for the standalone Broodmother rehearsal."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from recover_slice_units import MAP_SHA256, SCRIPT_SHA256, select_row

FUNCTIONS = ["WKR", "V0R", "CWV", "CXV", "CYV", "VMR", "VNR", "VOR", "VVR",
             "V8R", "V9R", "WGR", "WIR", "WAR",
             "I9N", "OLM", "OMM", "KGN", "WQT", "XIL", "D3U", "D4U",
             "CRV", "CSV", "CTV", "CUV", "CVV", "E6O", "FFO", "BMN"]
RECTS = ["MAA", "MBA", "MCA", "MDA", "MEA", "MFA", "MGA", "MHA", "MIA", "MJA",
         "MLA", "MMA", "MNA", "MOA", "MPA"]


def recover(extraction):
    manifest = json.loads((extraction / "manifest.json").read_text())
    if manifest["map_sha256"] != MAP_SHA256:
        raise ValueError("Wrong map")
    entries = {e["name"].replace("\\", "/"): e for e in manifest["entries"]}
    hashes = {}

    def read(name):
        raw = (extraction / "raw" / name).read_bytes()
        digest = hashlib.sha256(raw).hexdigest()
        if digest != entries[name]["sha256"]:
            raise ValueError(f"Fingerprint mismatch: {name}")
        hashes[name] = digest
        return raw.decode("utf-8-sig")

    script = read("war3map.j")
    if hashes["war3map.j"] != SCRIPT_SHA256:
        raise ValueError("Expected the reviewed8e script")
    lines = script.splitlines()
    functions, rectangles = [], {}
    for name in FUNCTIONS:
        start = next(i for i, line in enumerate(lines) if line.startswith(f"function {name} takes "))
        end = lines.index("endfunction", start)
        body = "\n".join(lines[start:end + 1])
        functions.append({"name": name, "start_line": start + 1, "end_line": end + 1,
                          "normalized_sha256": hashlib.sha256(body.encode()).hexdigest()})
    for index, line in enumerate(lines, 1):
        match = re.fullmatch(r"set (\w+)=Rect\((.+)\)", line)
        if match and match[1] in RECTS:
            rectangles[match[1]] = {"bounds": [float(n) for n in match[2].split(",")], "line": index}
    if set(rectangles) != set(RECTS):
        raise ValueError("Missing arena rectangles")
    units = {key: {} for key in ("n00M", "n02H", "n02I", "n02K")}
    fields = {"level", "HP", "def", "spd", "collision", "rangeN1", "cool1", "dice1", "sides1", "dmgplus1", "dmgpt1"}
    for name, key in [("UnitBalance", "unitBalanceID"), ("UnitWeapons", "unitWeapID")]:
        path = f"Units/{name}.slk"
        table = read(path)
        for rawcode in units:
            row = select_row(table, key, rawcode)
            units[rawcode][name] = {"source": path, "row": row["row"],
                "fields": {k: v for k, v in row["fields"].items() if k in fields or k == key},
                "field_lines": {k: v for k, v in row["field_lines"].items() if k in fields or k == key}}
    return {"map_sha256": MAP_SHA256, "source_sha256": hashes,
            "status": "Source inputs, not final native stat snapshots. Standalone adaptations are documented separately.",
            "functions": functions, "rectangles": rectangles, "units": units}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("extraction", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(recover(args.extraction), indent=2) + "\n")
    print(f"Recovered Broodmother source inputs -> {args.output}")
