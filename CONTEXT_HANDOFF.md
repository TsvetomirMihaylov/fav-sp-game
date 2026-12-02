# TKoK continuation — Phase 1 active

Updated 2026-12-03. The Warrior/callback/arithmetic analysis milestone is complete; the larger game project and Phase 1 are not complete. Read `docs/warrior-v8e.md`, `docs/damage-hooks-v8e.md`, and `docs/mechanics-v8e.md` before continuing.

## Objective and constraints

User clarification 2026-12-03: deliver an installable Windows desktop game for another computer. Default Windows 10/11 x64; bundle required game/runtime/data files. No Godot/Python/Node/repository/raw map required on the player's machine. Add Windows export and installer validation to the prototype/slice milestones. See docs/architecture.md.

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

## Latest continuation results

- Windows 10/11 x64 installable desktop game is the delivery target; installer must bundle the executable and all required game/runtime data. The other computer must not need developer tools or the Warcraft map. Windows export/installer/clean-machine validation gates are recorded in architecture and roadmap. Godot, NSIS/makensis and Wine were not found in this environment; no export/installer exists yet.
- Added `tools/index_damage_hooks.py`: 320 lexical registration sites (IU 43, LU 236, OU 41), zero unresolved stage calls/attachments in this source. Output is `analysis/damage-hooks.json`. These are sites, not live callbacks; generated duplicates and branch reachability must not be conflated. Priorities are all initialized to 10 and equal-priority sorting is stable.
- Added `tools/reference_math.py` and 35 manually calculated source fixtures. The 16-test suite passes, including parser/indexer checks and numerical subcases. Python binary64 math is NOT JASS/native runtime validation.
- Warrior talent names/rank gates, AP attribute/talent/equipment contribution paths and update dispatch are documented. `H9O` replaces prior tracked AP contribution; don't accumulate on refresh. `R5O -> QUM(14) -> J9L[14] -> I9U -> H9O`; `R7O -> RCM(16) -> KSL[16] -> I8U -> H8O`.
- Block uses preliminary ST reduction and stacks multiplicatively with 5% stance reduction. V2N/URN implement soft thresholds 70/80, not hard caps. Raw 100 produces 77.03125 / 83.030303.
- Broodmother's K9H template flag plus WKR's FJA assignment closes her FGN bonus branch. General FGN still uses ambient GetFilterUnit incorrectly/suspiciously.
- Shield Slam FND is configured nonperiodic (interval 0), so default buff timer does not invoke its QAU damage callback. Do not invent bleed damage from a named callback. Indomitable starts FPD=true and alternates an ability reset on first cast, no reset on second. Native cooldown effects still unmeasured.
- Explicit reflection predicate A4Q checks target buff but attacker-indexed talents; generic MXG buff reflection effects and nested damage remain unresolved. Do not silently change DU to BU.

## Next concrete actions

1. Close remaining Warrior initialization/load/level and generic buff-effect paths. Trace MXG/MBG/L1G effect application, native cooldown reset, and simultaneous-cast FQD state. Talent names/gates, AP contribution formulas, and R5O/R7O dispatch are already documented; do not redo them.
2. Use the completed lexical IU/LU/OU inventory to trace actual runtime registration order and nested-event behavior. `S6N` 56327–56480; RBM → KQL[1] → HVU. BMN 42398–42436 and BNN 42453–42460 are documented. Do not infer native armor from DefenseArmor=0.01 alone.
3. Complete Broodmother helpers/geometry/aggro/loot. Timers are 35/35/5 seconds; registered phase callbacks CWV/CXV/CYV are at 182249–182366, not just the named duplicate phase functions. WKR/WIR/WAR entry points are documented.
4. Investigate VVR's first VOR(0) call despite HWE initialization at slots 1–4. Nightmare mitigation callbacks are in OU after mitigation arithmetic; do not assume advertised reduction takes effect. No speculative repairs.
5. Resolve progression discrepancy: UGM caps QB at 90749 (28127–28133), EMA[80]=90759 (87295), with native AddHeroXP receiving the original award. Also resolve one approach enemy and full reward/drop path.
6. Extend the existing numerical fixtures and obtain original-runtime traces; then build the combat prototype with Windows export/packaging. Keep solo/companion adaptations separate and do not claim Windows validation based on Linux tests/export alone.

No pending user questions or approvals; no known running processes. Original-runtime verification still needs a compatible Warcraft installation/recordings, but substantial source tracing can continue locally.
