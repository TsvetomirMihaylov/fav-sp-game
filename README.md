# TKoK standalone RPG

Reconstruct **TKoK — Eastern Kingdom 3.5.15, English Version 8e** as a standalone single-player RPG. Mechanical fidelity, difficulty, and build depth take priority over graphics.

One shared engine is intended to support:

- **Pure solo:** one hero; explicit encounter adaptations preserve positioning, timing, cooldown decisions, and class differences.
- **Companion party:** one controlled hero plus tank, healer, DPS, and support AI as required by the source encounters.

## Current state

Phase 1 preparation only. No source map has been supplied or successfully downloaded. No combat formulas, classes, items, or encounters have been verified, and there is no playable build yet. Full game implementation must wait for source inspection and a mechanical specification.

The matching [map listing](https://wc3maps.com/map/453370) identifies English Version 8e. Attempts to download it returned HTTP 403; a listing is not proof of the contents of a local map.

## Start the analysis

Place the `.w3x` or `.w3m` file in `maps/` (or the project root), then run:

```sh
python3 tools/map_intake.py
# Or select a specific file explicitly:
python3 tools/map_intake.py maps/TKoK_Eastern-3515-8e.w3x
```

This read-only preflight prints JSON with a SHA-256 fingerprint, basic container markers, and locally available tools. It does **not** extract the archive, confirm its version, or establish that a map is playable. Raw maps and extraction output stay local; source-derived mechanics should retain provenance in reviewed specifications.

## Project documents

- [Reverse-engineering status and procedure](docs/reverse-engineering.md)
- [Mechanical specification and evidence rules](docs/mechanical-specification.md)
- [Proposed architecture and vertical slice](docs/architecture.md)
- [Development roadmap and validation gates](docs/roadmap.md)

Do not introduce systems absent from the source. Keep original mechanics separate from adaptations and label uncertainty explicitly.
