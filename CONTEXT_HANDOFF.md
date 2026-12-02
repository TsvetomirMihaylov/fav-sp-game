# TKoK continuation — Phase 1 active

Updated 2026-12-02. The resumed source-analysis milestone is complete; the larger game project and Phase 1 are not complete. Read `docs/mechanics-v8e.md` and `docs/reverse-engineering.md` before continuing.

## Objective and constraints

Reconstruct TKoK 3.5.15 English Version 8e as a mechanically faithful standalone RPG, eventually with pure solo and AI party modes. First resolve a structured source specification. Do not invent missing mechanics or generate the full game. Prior session authorized pushing to `TsvetomirMihaylov/fav-sp-game`, remote `origin`, branch `main`. Existing GitHub authentication skill supplies credentials without exposing them.

## State and completed work

- Previous session `01a232ef-7d56-7a82-acca-249b238b6037` stopped at a usage limit during SLK parsing. This session resumed from that failure, not from stale README claims that the map was missing.
- Target: `maps/TKoK_Eastern-3515-8e.w3x`, 22,429,766 bytes, SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Embedded English Version 8e — 2026/09/01.
- All 1,610 enumerated files are in `extracted/<hash>/raw/`; manifest and original map hashes verified. Raw content is ignored by Git.
- Fixed `tools/analyze_map.py` to carry F-record cell coordinates, preserve spreadsheet error cells, and retain field line locations. Full analysis succeeds: 1,128 custom abilities, 526 custom buffs, 1,455 unit rows, 1,490 item rows, 191,441 JASS lines / 9,183 functions.
- Python decoder is primary: UTF-8, exact float bytes, strict binary consumption. Node 4.0.4 is optional and lossy: Latin-1 text, three-decimal floats, NUL-to-zero ID substitution. `tools/verify_analysis.py` accounts for those limits; all 18,876 field modifications compare successfully under its documented rules. Never substitute Node JSON for primary evidence.
- Nine parser/extraction regression tests passed; all 1,610 hashes verified; Python compilation and diff whitespace checks passed. See `docs/tooling.md` for commands. No Warcraft runtime tests were run.
- Updated source acquisition, source catalog/report, mechanical spec, roadmap, architecture, and README. Added `docs/mechanics-v8e.md` with source line/offset evidence for damage/scaling/Shield Slam/XP/Broodmother and explicit unresolved dependencies.
- Candidate slice: Warrior H003 with Shield Slam A01M plus Broodmother, source route and reward still to resolve. No playable runtime exists.
- At session start the package files and three extraction/analysis tools were untracked prior-agent work; they were reviewed and included in this milestone. No unrelated user changes were found. Check git status/log for publication state rather than relying on a stale commit hash here.

## Next concrete actions

1. Finish Warrior stat/skill graph: `H8O` 64061–64130, `A2Q` 101830–101869, FGN predicate, stat construction, talent indexing, registration/update paths, mana/cooldown and stances.
2. Inventory all IU/LU/OU damage callbacks, priority ordering and nested-event behavior. `S6N` 56327–56480; RBM → KQL[1] → HVU. BMN 42398–42436 and BNN 42453–42460 are documented. Do not infer native armor from DefenseArmor=0.01 alone.
3. Complete Broodmother helpers/geometry/aggro/loot. Timers are 35/35/5 seconds; registered phase callbacks CWV/CXV/CYV are at 182249–182366, not just the named duplicate phase functions. WKR/WIR/WAR entry points are documented.
4. Investigate VVR's first VOR(0) call despite HWE initialization at slots 1–4. Nightmare mitigation callbacks are in OU after mitigation arithmetic; do not assume advertised reduction takes effect. No speculative repairs.
5. Resolve progression discrepancy: UGM caps QB at 90749 (28127–28133), EMA[80]=90759 (87295), with native AddHeroXP receiving the original award. Also resolve one approach enemy and full reward/drop path.
6. Produce source-backed numerical fixtures and original-runtime traces, then implement the combat prototype only after the slice specification gate is met. Keep solo/companion adaptations separate.

No pending user questions or approvals; no known running processes. Original-runtime verification still needs a compatible Warcraft installation/recordings, but substantial source tracing can continue locally.
