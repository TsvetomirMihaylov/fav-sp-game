#!/usr/bin/env python3
"""Recover difficulty setup literals and VX help from the reviewed 8e script."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from recover_slice_units import MAP_SHA256, SCRIPT_SHA256
from analyze_map import objects_v2

PROFILES = {
    "normal": "A7O", "legendary": "A8O", "heartcore": "A9O",
    "empowered_heartcore": "BAO", "nightmare": "BBO",
    "champion": "InitChampionMode", "victorious_general": "SetupGeneralChallenge",
    "hero_test": "BCO",
}
REFERENCES = ["ShowOptionsDialog", "ProcessGameOptions", "FinishGameOptions",
              "GetEmpHCMultiplier", "SetEmpTowerMultiplier", "SetPioneer", "SetVXQuest",
              "KHP", "K8N", "A5O", "A6O", "GetPioneerMaxLvl"]


def recover(extraction):
    manifest = json.loads((extraction / "manifest.json").read_text())
    raw = (extraction / "raw/war3map.j").read_bytes()
    if manifest["map_sha256"] != MAP_SHA256 or hashlib.sha256(raw).hexdigest() != SCRIPT_SHA256:
        raise ValueError("Expected the reviewed English 8e map/script")
    lines = raw.decode("utf-8-sig").splitlines()
    ability_bytes = (extraction / "raw/war3map.w3a").read_bytes()
    ability_hash = hashlib.sha256(ability_bytes).hexdigest()
    expected = next(e["sha256"] for e in manifest["entries"] if e["name"] == "war3map.w3a")
    if ability_hash != expected:
        raise ValueError("Ability object fingerprint mismatch")
    enrage = next(a for a in objects_v2(ability_bytes, True)["custom"] if a["new_id"] == "A00L")
    enrage["modifications"] = [m for m in enrage["modifications"] if m["id"] in ("Cac1", "atar", "alev")]

    def function(name):
        starts = [i for i, line in enumerate(lines) if line.startswith(f"function {name} takes ")]
        if len(starts) != 1:
            raise ValueError(f"Missing/ambiguous function: {name}")
        start = starts[0]
        end = lines.index("endfunction", start)
        body = "\n".join(lines[start:end + 1])
        return {"function": name, "start_line": start + 1, "end_line": end + 1,
                "normalized_sha256": hashlib.sha256(body.encode()).hexdigest()}, body

    profiles = {}
    for key, name in PROFILES.items():
        record, body = function(name)
        literals = {}
        for field, value in re.findall(r"^set (BVD|KV|LV|MV|OV|PV|UV|RV|bChampionMode|bGeneralMode)=(.+)$", body, re.M):
            literals[field] = {"true": True, "false": False}.get(value) if value in ("true", "false") else float(value)
        profiles[key] = {**record, "literals": literals}
    help_rows = []
    for index, line in enumerate(lines, 1):
        # Training-ground help only, not similarly named globals (VX=5).
        if (39461 <= index <= 39959 or 81200 <= index <= 81450) and "VX" in line:
            for value in re.findall(r'"([^"\r\n]*)"', line):
                if "VX" in value:
                    help_rows.append({"line": index, "text": re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", value)})
    return {"map_sha256": MAP_SHA256, "script_sha256": SCRIPT_SHA256,
            "abilities_sha256": ability_hash, "enrage_ability": enrage,
            "status": "Source setup/help; not complete encounter implementation or runtime validation.",
            "profiles": profiles, "references": [function(name)[0] for name in REFERENCES],
            "vx_help": help_rows}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("extraction", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(recover(args.extraction), indent=2, ensure_ascii=False) + "\n")
    print(f"Recovered difficulty setup and challenge help -> {args.output}")
