# TKoK continuation — standalone prototype active

Updated 2026-12-05. Standalone direction and the initial offline Godot shell milestone are complete. The larger RPG is NOT complete: no combat, Windows export or installer yet. Read this file before resuming; reconcile it with git status/log.

## Objective and constraints

Reconstruct TKoK 3.5.15 **English Version 8e** as an offline standalone RPG, with pure solo and eventual AI-companion modes sharing an engine. On 2026-12-05 the user explicitly authorized removing Warcraft III lobby artifacts/limitations, including damage-type machinery and loading codes, and analogous platform workarounds. Preserve meaningful builds, combat, defenses, progression and encounter challenge. Do NOT keep reconstructing native event plumbing or old save-code loaders as implementation gates. Begin incremental playable features using recovered gameplay and explicit adaptations; do not invent unknown mechanics without labeling decisions. Placeholder graphics are acceptable. This supersedes earlier strict source-completion/native-emulation instructions. `docs/standalone-decisions.md` is the current policy.

User clarified: deliver an **installable Windows desktop game for another computer**. Default Windows 10/11 x64. Bundle executable/runtime/data, with no editor, Python/Node, repository or Warcraft map required on the player's machine. Prototype/export/installer and clean-Windows validation gates are in `docs/architecture.md` and `docs/roadmap.md`. Godot 4.5.1 standard is now downloaded to ignored `.tools/godot/Godot_v4.5.1-stable_linux.x86_64`. NSIS/Wine and export templates have not been installed/configured.

## Repository and evidence

- Root `/home/vibehacker/My_stuff/vibe_coding/tkok`; branch `main`; remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`. User previously authorized pushing. Use the already-read `github-local-auth` skill/helper; never print credentials. This continuation started clean at pushed `24197bd`. Hero-loader investigation was read-only before the user redirected scope. Check current status/log for final publication state.
- Target `maps/TKoK_Eastern-3515-8e.w3x`, 22,429,766 bytes, SHA-256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`.
- Raw source: `extracted/<hash>/raw/war3map.j`; 191,441 lines / 9,183 functions. Script SHA-256 `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Always select this exact extraction, not a glob: an older release is also present.
- 1,610 enumerated files extracted and hashes verified earlier. Python object/SLK analysis is primary. Node wc3maptranslator 4.0.4 is optional/lossy; comparison accounts for Latin-1, float rounding, and NUL-ID substitutions. See `docs/tooling.md`. Maps/raw assets/dependencies stay ignored; reviewed `data/source/` artifacts are tracked.
- Candidate slice: Warrior H003, Shield Slam A01M, approach route into Broodmother, source-defined reward. Mandible is the candidate equipment reward from the original four-item epic pool, not a guaranteed drop.

## Recovered source findings — reference, not mandatory port behavior

- `docs/mechanics-v8e.md`: initial scaling, damage pipeline, Shield Slam, Broodmother phases. `docs/warrior-v8e.md`: talent gates, AP contribution paths, block/stance and buff effects. `docs/damage-hooks-v8e.md`: 320 lexical sites (IU43/LU236/OU41), stable equal-priority sorting; sites are not live callback counts/order.
- AP talent contribution H9O replaces old JXG; refreshes must not accumulate it. R5O → QUM(14) → J9L14 → I9U → H9O; R7O → RCM(16) → KSL16 → I8U → H8O. Block has soft thresholds 70/80; stance and block reduce multiplicatively.
- Broodmother's K9H template flag makes the FGN bonus branch true. FGN's ambient GetFilterUnit behavior remains questionable for other targets. FND's default timer is nonperiodic: do not infer a bleed from its registered-but-unscheduled damage callback.
- FOD L1G maps to armor, MBG to attack critical power (soft threshold 400 with hidden raw state); MXG is not an ESO generic reflection stat. Buff refresh removes old contributions, clears fields, then reapplies. A2Q overwrites shared FQD on EVERY cast; delayed A1Q does not capture its caster. Native cooldown/mana timing remains unmeasured. Explicit A4Q reflection uses attacker-indexed talents; do not silently fix it.
- S6N restores PT from local BJN before EVERY callback condition, including false ones. Direct PT edits disappear before a later callback. SSN resets shared accumulators after nested damage; RBM/HVU/S6N do not restore parent modifiers. OU RT mutations occur after arithmetic. Runtime event/sleep behavior remains unverified.
- `docs/rewards-v8e.md`: real death dispatch, HLE egg-death invalidation versus L5O cleanup suppression, HME/HOE conditions, epic pool and roll counts, quality scaling and Mandible contributions. Ordinary WAR drops draw flat-list offsets -1..count-1 and apply B8 to stored template IDs; later A8 reset/cap prevents assuming identity. Do not repair or assign guessed probabilities.
- `tools/recover_broodmother_rewards.py` extracts four named templates to `data/source/v8e/broodmother_epics.json`, with source IDs/lines/fingerprint. It is a narrow reader, not a JASS interpreter. I04K Web, I04L Mandible, I04M Archmage Signet, I04N Fighter Signet. Actual drop eligibility/quality belongs to the documented source branches.
- `docs/progression-v8e.md` and `data/source/v8e/progression.json`: all 81 EMA literals, EJP/GZP save lookup, UGM cap and native forwarding, kill XP range/order, CIP initialization and registered CNP level-up path. Native C9D is sampled using GetHeroXP/SetHeroLevel at 97854–97869; its values remain unknown. GC stays zero, so it does not resolve QB cap 90749 vs EMA[80]=90759. Save lookup maps 90749→79,90759→80,90760→1. Do not substitute EMA for native leveling.
- CNP grants 1 talent point on even levels, also odd levels≥45, plus 2 at level 50. Armor increment is 1 through 50, 5 through 70, 25 afterward. It refills HP/mana before stat updates. CKD suppresses load-time level events. S7O and CNP both refresh R5O/R7O. Warrior CWL defaults are now recovered below; full loading/native growth remain open.
- UV is **Empowered Heartcore**, distinct from bChampionMode. `epic_drop_budget` parameter names reflect UV; BMN's separate Champion branch uses bChampionMode.

## Previous milestone — Warrior and approach enemy

- `docs/slice-units-v8e.md` and `data/source/v8e/slice_units.json`: exact H003/n00C SLK rows with field lines/hashes, Warrior CWL base/growth, all 11 region 2 rectangles plus Broodmother entrance/arena/inside entry/phase rectangle. `tools/recover_slice_units.py` reproduces these after fingerprint checks. They are literal records, not final character snapshots.
- CWL order sStr/sCon/sEnd/sDex/sRef/sInt/sWis/sSpi/sDur. Base `[10,9,9,1,2,1,1,2,1]`, growth `[1,2,2,0,0,0,0,0,0]`. S5O new hero uses base+growth. SYO effective level: l through50,2l-50 through70,3l-120 afterward. S7O applies growth1/2/3 times and grants4/8/12 unspent points. Extra high-level STO calls occur BEFORE explicit SBO; each substat call itself can convert fractions.
- SJO…SRO contribution table is documented. SBO converts `R2I(fraction+.001)` and retains `fraction-whole`; negative -1 produces whole0, remainder-1. From zero fractions, initial substat sequence contributes STR6/AGI1/INT0 with remainders .2/.15/.75. These are isolated contributions. R4O clears Warrior spell power. S5O's HSG reload application calls SRO, while SZO calls SSO: unresolved anomaly (71561–71563).
- H003 native fields STR4/AGI2/INT1/HP175/maxmana105/initialmana750. Native growth and def cells absent; do not zero-fill. Native dice basis2–5 is not final attack damage.
- Selected approach enemy ordinary Spider n00C, template5/zone2, baseXP3/gold2. Raw level5/HP75/def13/type large/speed275, melee dice basis8–10/cooldown1.4. Region2 selects five enemy templates5…9, not Spider only. FNA2=12 but inclusive IWP loop creates13 units. IQP uses random one of11 rectangles; IVP movement order `$D0016` every15s. TIP respawn stores FJA=J9A[index], initial IWP stores index: unresolved indirection.
- Candidate NBB→NAB→MKA is geometric only, not verified walkability. Centers21072,2016→21808,3360→22560,2752. Arena/entry rectangles preserved.
- K8N Normal zone<9 BL: scale=BSD+(.3 ifBTD1 else.5); HP request=baseHP*scale*.985+level*6.25, attack-speed bonus delta=scale*.4*1.35+level*.4, damage bonus delta=scale*.7*1.6+level*.4. MAM/MBM→GPG/WWN;MDM/MEM→GOG/WSN. Retain real bonus accumulators, truncate for native abilities. For Spider BSD=BTD=1:127.2875HP request→WZN integer127, bonus2.702/3.456. Native resulting damage/cadence not tested.

## Previous milestone — native damage boundary (source reference)

- `docs/native-damage-v8e.md`, `data/source/v8e/native_damage.json`, `tools/recover_native_damage.py`: native interception/deferred replay, dispatch selection, local Warrior hook order; 22 function ranges/body hashes, 15 Misc literals and reviewed lexical hook sites. Exact manifest/script checks; artifact reproduces byte-for-byte.
- TON clears HS/GS/FS and registers native damage; main invokes TRN at164695. TPN filters event damage<1 from this handler, NOT from native damage itself. OT=0 invokes QHN; TQN still has trailing TNN/Q9M bookkeeping. QHN uses native life/max when FS=false, shared GS/HS otherwise. GS+d<=HS restores life then RBM category1; overflow schedules QGN/QFN at zero delay and requests +15000 max life only if FS was false.
- QFN uses current shared FS/GS; it does not capture per-hit life. Only the first pending replay seeing FS=true requests current max-15000, but every replay restores current GS. S6N non-attack entries and IJP spawn setup can write GS. L8M→GRL/B7U→WZN truncates max-life requests and applies abilities; studies preserve requests/symbolic native reads, not claimed actual HP effects.
- S6N post-OU absorb→R2I gate must reach1 for native call. Category8 then uses pre-OU BJN even after partial absorb/last OU PT edits; full absorb or sub1 gate prevents it. Others use integer PT; NORMAL only when S9N and current OT!=1, otherwise UNIVERSAL. Native call arguments/HP loss/return value differ: TDN reads shared PT AFTER native handlers. Study key `pre_native_pt` replaces the preexisting misleading `reported`; threat/display side effects and native handler mutations are not simulated.
- CHP H003 branch guards J6L120/P7U with FMD. P7U registers LU A0Q→AYQ then executes slots335/336/337/338: LU CGQ→CHQ, LU B2Q→B3Q, IU A4Q→A5Q, LU CCQ→CDQ. M9O startup at164707 registers eight LU callbacks ending L7O→L8O. Local relative orders resolved; full runtime callback order remains open. Named duplicate bodies are not extra live hooks.
- DefenseArmor=.01 and seven eight-entry DamageBonus rows of1 are preserved, not sufficient to infer engine armor/immune behavior. EtherealDamageBonus has seven entries. No original-runtime behavior has been newly measured.

## Latest milestone — standalone shell (completed)

- `game/project.godot`, `game/main.tscn`, `game/scripts/main.gd`: offline title, named Warrior creation, WASD/arrows/click movement within bounds, pause/focus pause, Save/Continue, autosave after 30 active seconds and save on close/return to title. Placeholder scenery has no collision; no combat/XP/equipment/companions yet. Source speed300 is used, pixel scale/feel uncalibrated.
- `game/scripts/save_store.gd`: version1 JSON contains only name/class, solo mode, area/position. `user://saves` is separate from installation (`~/.local/share/TKoK/saves` on this Linux host; expected `%APPDATA%/TKoK/saves` on Windows). Validate temp writes, retain previous valid backup, recover missing/corrupt primary; reject newer versions without fallback/overwrite. No legacy save codes or server APIs. Tests use unique cache folders, not player saves.
- `docs/standalone-decisions.md` records removed platform mechanisms and preserved gameplay; architecture/spec/roadmap/README revised. Keep physical/spell/defense distinctions when meaningful, but do not port Warcraft enum matrices, native damage interception, +15000 health protection, shared-state bugs, player slots, lobby/host/network checks or staged save-code loading. Explicit damage-event state and canonical saves replace those systems.
- Read-only hero-load investigation before the redirect: S5O really calls SRO for HSG, but s__SLLoad_callback loads Greed at stage33 (86899–86901), after CMP/CJP begins at22; FAP applies Greed with SSO at39 (83850). Do not claim ordinary loads always corrupt Greed. This old loader investigation is deferred as unnecessary for standalone saving.

## Checks and current changes

- Source Python suite: **42 tests pass**, retaining the previous 73 numerical cases and16 saved-level boundaries. These still document the source, not mandatory standalone bugs.
- Godot4.5.1 editor import/parse passed. `game/tests/test_saves.gd` passed round-trip, Unicode, corruption/missing-primary recovery, future-version protection, malformed state, and actual write-failure preservation.
- `game/tests/test_shell.gd` passed scene flow, movement, pause, Save/Continue. Rendered with Linux OpenGL compatibility on Intel UHD630; world preview inspected. No Windows execution or installer checks.
- Current changes: new `game/` project/scripts/tests/README, standalone decisions doc, updated root README, architecture/spec/roadmap/reverse-engineering docs and this handoff. No preexisting user changes. Engine/archive and `.godot` cache stay ignored. This checkpoint is saved before final commit/push; inspect actual status/log. No pending questions or approvals.

## Next concrete actions

1. Implement canonical Warrior stats from recovered base/growth/substat rules, with explicit standalone defaults where meaningful source mechanics are unresolved. Derived stats are rebuilt once, not persisted as replayed bonuses.
2. Add a direct combat resolver with event-local state; retain relevant physical/spell/armor/resistance/crit/block rules. Document adapted decisions and test source-derived arithmetic plus the chosen standalone rules. No native-event emulation.
3. Add targeting, basic attack, Shield Slam/resource/cooldown behavior and an ordinary Spider to the runnable shell. Then source the remaining Broodmother encounter helpers, aggro/reset and walkable arena geometry needed by that feature.
4. Extend canonical saves with migrations as stats/progression/equipment arrive. Choose one explicit XP representation and resolve meaningful curve/cap decisions; do not reimplement original code encoding/load pipelines.
5. Establish Windows x64 export and installer packaging, then validate install/play/save/load/update/uninstall on clean Windows. Linux-only checks do not meet that delivery gate.
6. Add complete boss/reward/progression gameplay, then deliberate solo adaptations and AI companions. Both modes are single-player.

Useful commands (repository root):

```sh
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --path game
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_saves.gd
.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_shell.gd
python3 -m unittest discover -s tests -q
```

Remove `--headless` from the shell test to render previews in the OS cache directory. Original-runtime observations remain useful for gameplay comparison, but absent Warcraft is not a blanket prototype blocker. Refresh this checkpoint at milestones; do not treat it as completing the RPG.
