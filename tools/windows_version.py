"""One package version, taken from the Godot project (strip milestone suffix)."""
from pathlib import Path
import re

project = Path(__file__).resolve().parents[1] / "game/project.godot"
match = re.search(r'^config/version="(\d+\.\d+\.\d+)(?:-[A-Za-z0-9.-]+)?"$', project.read_text(), re.M)
if not match:
    raise SystemExit("Expected a semantic config/version in game/project.godot")
print(match[1])
