# Difficulties and challenge modes

The user explicitly requested all difficulties and modifiers on 2026-12-06 and confirmed that implementation may be deferred, provided it remains a written commitment. **VX, UVX, Champion and Empowered Heartcore already exist in TKoK. Their existence is established, including by the user's experience.** In this document, pending or unfinished always means not yet implemented in our standalone game. These are required future features, not speculative modes or optional stretch goals.

**Updated user direction, 2026-12-07:** regular gameplay first. Complete each boss on Normal, Legendary and Heartcore before moving to the next boss. UVX and Champion follow that work. A separate practice mode is not wanted. Version0.5.0 removes the public arena entry and exposes Normal character progression only; existing other-difficulty saves remain preserved. The older four-difficulty Spider scaling and Broodmother objective code remain internal foundations, not completed campaigns. See [the campaign contract](campaign.md).

## Source catalog and implementation status

All references use English8e map SHA256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. [The extracted catalog](../data/source/v8e/difficulties.json) records setup literals, source function ranges/hashes and training-ground VX/Ultra VX help. Reproduce with:

```sh
python3 tools/recover_difficulties.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/difficulties.json
```

| Mode or modifier | Meaning and source | Standalone status |
| --- | --- | --- |
| Normal | BVD1, A7O | Ordinary combat and saved character growth; full opening route/boss pending |
| Legendary | BVD2, A8O | Internal scaling fixture; campaign pending |
| Heartcore | BVD3, A9O | Internal scaling fixture; campaign pending; campaign death/revival rules still pending |
| Nightmare | BVD4, BBO | Internal scaling fixture; campaign pending; boss mechanics still pending |
| Champion | BVD3 + bChampionMode, InitChampionMode; selected boss and fixed hero level | Pending boss/build systems; not just a Heartcore multiplier |
| Empowered Heartcore | BVD3 + UV, BAO; levels2–6 in ShowOptionsDialog | Pending explicit outgoing/incoming damage, reward and World Level rules |
| VX | Boss-specific optional objectives and rewards | Internal Normal Broodmother predicate implemented; campaign loot/records and other encounters pending |
| Ultra VX / UVX | Additional Nightmare encounter objectives | Pending phase/kill/arena conditions and reward dispatch |
| Task VX | bVXQuestGuide; Heartcore story bosses in order, restricted teleports, World Level quest | Pending campaign quest/travel/progression |
| Empowered Tower | bEmpTower on Nightmare; FinishGameOptions also sets UV/VV | Pending Ommog encounters and World Level eligibility |
| Pioneer | bPioneer; World Level0 and boss-progress hero-level limits | Pending progression/achievement system |
| Victorious General | SetupGeneralChallenge: BVD2+bGeneralMode, fresh characters through The Twins VX, separate balance | Pending campaign/challenge-run system |
| Practice | A9D; unlimited revives, reduced teleport gates, original reward/save restrictions | Removed from requested player-facing scope; developer fixtures only |
| Hero Test | BCO: BVD1+RV; testing/hero setup, no extra options | Pending build/equipment sandbox |

`UV` is **Empowered Heartcore**, not Ultra VX. VX is also an unrelated numeric constant elsewhere in the script; do not identify modes by symbol names alone. Champion and Empowered Heartcore are distinct despite sharing BVD3. The source interface exposes Task VX only in non-Champion Heartcore; empowered levels2–6 only with UV; Empowered Tower only in Nightmare; Pioneer only without UV and without Champion. The ordering of option finalization matters (Tower sets UV afterward). Do not advertise all arbitrary combinations as valid.

GetEmpHCMultiplier returns1.70/2.30/2.80/3.30/3.80 at levels2/3/4/5/6. ProcessGameOptions sets WV to that value and XV to `1-1/WV`; BAO's initial globals instead start WV1.8/XV.444, with czLevel2. Resolve this default-versus-explicit-selection difference in the standalone rules rather than reproducing hidden UI history. A5O/A6O scope the original damage modifiers by unit categories; they are not a blanket multiplier to apply to every event. Empowered Tower has separate contextual multipliers. No such factors are applied to the current four base modes.

Replace the original host selector,60-second setup limit, human-slot counts and loading codes with explicit offline setup and local challenge state. Preserve meaningful eligibility, encounter objectives, death/failure rules and separate rewards. Suspending/resuming a living run must not erase a defeat or bypass an objective; distinguish session continuity from gameplay restrictions before adapting save behavior. Hero Test is a sandbox, not an additional campaign difficulty. Multiplayer-only objectives need deliberate solo/companion adaptations as their bosses arrive.

## Community references

Researched2026-12-06 after the user requested a deeper internet search. These complement the exact8e source; older guides and other map builds can differ in numerical details.

- [Broodmother VX/UVX guide](https://tkokrpg.com/bosses/broodmother/): documents egg preservation for VX and an Ultra VX route requiring two egg phases plus preservation of hatchlings. It distinguishes hatchlings from colored phase adds, describes their hazards, and lists separate Ultra VX rewards. Use these distinctions when tracing the corresponding8e encounter handlers.
- [Xibron's newcomers' guide](https://tkokrpg.com/xibrons-newcomers-guide/): explicitly lists Empowered Heartcore and the abbreviation `emp hc`, describes it as a later-game mode, and discusses Heartcore death consequences. Its displayed update date is2019-03-07; exact8e eligibility and balance still come from the target source.
- [Champion Ancient Hydra, three players](https://www.youtube.com/watch?v=zL2Xy-QKBxc): indexed video title and description identify Champion Mode, `TKoK_Eastern-3515-8-alpha4`, and Druid/Warrior/Medicaster participants; published2023-05-18.
- [Champion VX Tal'navi](https://www.youtube.com/watch?v=LJbHSRzxen4): indexed title/description identify a3.5.15 Korean-version Champion VX run with level33 heroes; published2019-10-02. Champion and VX therefore must not be assumed mutually exclusive simply because they are separate concepts.

The video pages were not playable through the research tool; only indexed metadata was inspected. Do not claim frame-by-frame observation or infer exact mechanics from those titles. The target map already contains Champion and Empowered Heartcore implementations; external references are additional research material, not proof the user must supply.

## Required implementation plan

Implementation can follow the core combat, boss and progression dependencies. Every unchecked item below remains required work. A mode is complete only when its rules, UI, rewards/records, persistence and regression checks function in the standalone game.

- [ ] **Complete Normal, Legendary, Heartcore and Nightmare beyond practice scaling.** Apply enemy and boss behavior, XP/gold/loot, eligibility, and death/revival consequences. Verify that practice retries cannot bypass campaign or challenge failures. The four selector entries are only the first step.
- [ ] **VX, starting with Broodmother, then each supported boss.** Implement boss-specific triggers and objectives, visible progress/failure, reset/abandon behavior, victory qualification and corresponding loot/records. Check both success and failure paths, including scripted hatching versus an actual egg kill.
- [ ] **UVX, starting with Nightmare Broodmother, then each supported boss.** Implement additional phase, survival, add and arena rules; distinguish protected hatchlings from killable colored adds. Verify phase-count and premature-kill conditions, wipe/reset, rewards and records. Trace exact8e behavior before adopting older guide numbers.
- [ ] **Champion.** Add boss selection, prescribed hero level/build/equipment setup, Champion balance and result records. Support applicable boss objectives, including VX, rather than flattening Champion into a stat multiplier. Validate each supported encounter and preserve a suspended run without permitting a fresh-build/reward exploit.
- [ ] **Empowered Heartcore.** Add the source-supported empowered levels and eligibility, correctly scoped outgoing/incoming damage and encounter changes, reward/quality rules, and persistent run configuration. Resolve the default-versus-explicit-level discrepancy documented above. Validate levels separately and keep this mode distinct from UVX.
- [ ] **Task VX.** Implement the ordered boss quest, travel limits, qualification/failure, World Level rewards and saved progress once campaign travel and progression exist.
- [ ] **Pioneer.** Implement World Level0 eligibility, progress-dependent hero-level caps, encounter qualification and achievement records.
- [ ] **Empowered Tower.** Implement Nightmare/Tower eligibility, contextual encounter multipliers, relevant mechanics and rewards once Ommog and advanced progression exist.
- [ ] **Victorious General.** Implement fresh-character run setup, distinct balance, progression restrictions, The Twins VX completion and achievement/reward accounting.
- **Practice removed from requested scope (2026-12-07).** Keep internal encounter/build fixtures for regression testing; do not expose them as normal gameplay. Hero Test is deferred behind the requested campaign and modes.
- [ ] **Cross-mode validation.** Verify allowed combinations from source and play evidence, solo and companion adaptations, save/load without lost objectives or free resets, migration, and Windows execution. Preserve mechanics that create challenge while removing Warcraft lobby/loading-code constraints.

Required order: regular opening progression → Broodmother Normal → Broodmother Legendary → Broodmother Heartcore → next boss on those same three difficulties → repeat through the campaign → UVX → Champion. Other requested modes follow their dependencies. Do not advance to the next boss or prioritize isolated UVX/Champion work before the current boss has ordinary campaign support on all three difficulties.

## Source Spider scaling retained

`game/scripts/difficulty_rules.gd` applies K8N's early-zone ordinary-unit path with explicit single-hero inputs BSD=BTD=1. Each L8M/WZN health setter truncates separately: `int(int(75*MV) * (1.3+LAN) * .985 + 5*6.25)`. Normal has no initial scaling setter, equivalently75. The ordinary attack bonus is `(1.3+LAN)*.7*1.6 + 5*.4 + LBN`.

| Difficulty | MV | LAN | LBN | Spider HP | Attack bonus | Enrage factor |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | 1 | 0 | 0 | 127 | 3.456 | 1 |
| Legendary | 1.35 | .35 | 5 | 195 | 8.848 | 1.09 |
| Heartcore | 1.435 | 1.35 | 8 | 310 | 12.968 | 1.15 |
| Nightmare | 2.123 | 1.65 | 12 | 493 | 17.304 | 1.23 |

Initializers are59077–59176; K8N is48317–48440. K8N grants abilityA00L at ranks1/2/3 for Legendary/Heartcore/Nightmare. The decoded custom ability derives from ACac, with self targets and Cac1 values.09/.15/.23 (rank4 .27 belongs to Tower). The current explicit adaptation is `(dice8…10 + real_bonus) * enrage`, then the existing one-pass armor/block resolver and final truncation. This avoids native aura/buff plumbing and integer bonus abilities; it is not a measured Warcraft damage snapshot.

Hero stats, armor13, speed275, windup.5s, interval1.4s and practice rest/retry remain unchanged. Source bonus attack-speed accumulators are still not mapped into native cadence; boss spell scaling (BMN), advanced-zone scaling (K0N), rewards and special-mode mechanics must not be inferred from this Spider formula. Nightmare is intentionally dangerous for this fixed level1 build; this is a selectable combat test, not a balanced full campaign start.

Schema3 introduced a stable difficulty ID; schema4 preserves it while adding character growth. Only Normal is currently exposed for campaign play; other legacy journeys are preserved until supported. Version1 and2 migrate to Normal, preserving identity/location and existing version2 combat resources/victory. Reading never rewrites an old file. Unsupported mode IDs are rejected, not silently mapped to Normal. Continue, camp retry, rest and leash reset rebuild the same enemy profile; a new journey is required to select a different base difficulty in this milestone.

## VX / UVX implementation order

The internal Normal Broodmother fixture has phases, eggs and per-attempt VX state, with no rewards and no campaign-save changes. Next complete Normal character/quest/equipment progression, campaign integration and reward records; the objective layer alone does not complete VX/UVX. The source help says preserve eggs for VX and hatchlings too for Nightmare Ultra VX. The actual source reward condition is more specific: HLE records ordinary egg deaths; scripted hatching uses suppressed cleanup; Nightmare HME is evaluated at death as `HOE>1 and HLE`; phase2 increments HOE, and a relevant add leaving the arena can set it to-1. See [reward dispatch](rewards-v8e.md). Do not substitute help prose for that full state machine or promise UVX rewards merely for selecting Nightmare.

Next integrate the Normal objective HUD into regular campaign progression, persist completed records separately from transient encounter attempts, and apply source-defined reward eligibility. Complete that boss on Legendary and Heartcore before moving on. Nightmare/UVX mechanics and Champion fixed builds follow the requested campaign sequence. Keep both pure solo and companion play offline; redesign human-count-dependent objectives explicitly rather than deleting the challenge.
