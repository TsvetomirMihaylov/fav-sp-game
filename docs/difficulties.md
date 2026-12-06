# Difficulties and challenge modes

The user explicitly requested all difficulties and modifiers on 2026-12-06. They remain part of the standalone scope. Version0.3.0 implements the **four base difficulties in the Spider practice encounter** and adds an in-game guide to the remaining modes. The guide labels unfinished modes; it does not offer inactive switches or claim the boss challenges work already.

## Source catalog and implementation status

All references use English8e map SHA256 `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. [The extracted catalog](../data/source/v8e/difficulties.json) records setup literals, source function ranges/hashes and training-ground VX/Ultra VX help. Reproduce with:

```sh
python3 tools/recover_difficulties.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a data/source/v8e/difficulties.json
```

| Mode or modifier | Meaning and source | Standalone status |
| --- | --- | --- |
| Normal | BVD1, A7O | Playable practice scaling |
| Legendary | BVD2, A8O | Playable practice scaling |
| Heartcore | BVD3, A9O | Playable practice scaling; not a permadeath toggle |
| Nightmare | BVD4, BBO | Playable practice scaling; boss mechanics still pending |
| Champion | BVD3 + bChampionMode, InitChampionMode; selected boss and fixed hero level | Pending boss/build systems; not just a Heartcore multiplier |
| Empowered Heartcore | BVD3 + UV, BAO; levels2–6 in ShowOptionsDialog | Pending explicit outgoing/incoming damage, reward and World Level rules |
| VX | Boss-specific optional objectives and rewards | Pending each boss encounter; source help catalogued |
| Ultra VX / UVX | Additional Nightmare encounter objectives | Pending phase/kill/arena conditions and reward dispatch |
| Task VX | bVXQuestGuide; Heartcore story bosses in order, restricted teleports, World Level quest | Pending campaign quest/travel/progression |
| Empowered Tower | bEmpTower on Nightmare; FinishGameOptions also sets UV/VV | Pending Ommog encounters and World Level eligibility |
| Pioneer | bPioneer; World Level0 and boss-progress hero-level limits | Pending progression/achievement system |
| Victorious General | SetupGeneralChallenge: BVD2+bGeneralMode, fresh characters through The Twins VX, separate balance | Pending campaign/challenge-run system |
| Practice | A9D; unlimited revives, reduced teleport gates, original reward/save restrictions | Prototype has unlimited camp retry; separate campaign reward records pending |
| Hero Test | BCO: BVD1+RV; testing/hero setup, no extra options | Pending build/equipment sandbox |

`UV` is **Empowered Heartcore**, not Ultra VX. VX is also an unrelated numeric constant elsewhere in the script; do not identify modes by symbol names alone. Champion and Empowered Heartcore are distinct despite sharing BVD3. The source interface exposes Task VX only in non-Champion Heartcore; empowered levels2–6 only with UV; Empowered Tower only in Nightmare; Pioneer only without UV and without Champion. The ordering of option finalization matters (Tower sets UV afterward). Do not advertise all arbitrary combinations as valid.

GetEmpHCMultiplier returns1.70/2.30/2.80/3.30/3.80 at levels2/3/4/5/6. ProcessGameOptions sets WV to that value and XV to `1-1/WV`; BAO's initial globals instead start WV1.8/XV.444, with czLevel2. Resolve this default-versus-explicit-selection difference in the standalone rules rather than reproducing hidden UI history. A5O/A6O scope the original damage modifiers by unit categories; they are not a blanket multiplier to apply to every event. Empowered Tower has separate contextual multipliers. No such factors are applied to the current four base modes.

The original host selector,60-second setup limit, human-slot counts, loading codes, and bans on resuming a challenge are platform restrictions. Replace them with explicit offline setup and resumable challenge state. Preserve meaningful eligibility, encounter objectives, restrictions and separate rewards. Hero Test is a sandbox, not an additional campaign difficulty. Multiplayer-only objectives need deliberate solo/companion adaptations as their bosses arrive.

## Playable Spider scaling

`game/scripts/difficulty_rules.gd` applies K8N's early-zone ordinary-unit path with explicit single-hero inputs BSD=BTD=1. Each L8M/WZN health setter truncates separately: `int(int(75*MV) * (1.3+LAN) * .985 + 5*6.25)`. Normal has no initial scaling setter, equivalently75. The ordinary attack bonus is `(1.3+LAN)*.7*1.6 + 5*.4 + LBN`.

| Difficulty | MV | LAN | LBN | Spider HP | Attack bonus | Enrage factor |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | 1 | 0 | 0 | 127 | 3.456 | 1 |
| Legendary | 1.35 | .35 | 5 | 195 | 8.848 | 1.09 |
| Heartcore | 1.435 | 1.35 | 8 | 310 | 12.968 | 1.15 |
| Nightmare | 2.123 | 1.65 | 12 | 493 | 17.304 | 1.23 |

Initializers are59077–59176; K8N is48317–48440. K8N grants abilityA00L at ranks1/2/3 for Legendary/Heartcore/Nightmare. The decoded custom ability derives from ACac, with self targets and Cac1 values.09/.15/.23 (rank4 .27 belongs to Tower). The current explicit adaptation is `(dice8…10 + real_bonus) * enrage`, then the existing one-pass armor/block resolver and final truncation. This avoids native aura/buff plumbing and integer bonus abilities; it is not a measured Warcraft damage snapshot.

Hero stats, armor13, speed275, windup.5s, interval1.4s and practice rest/retry remain unchanged. Source bonus attack-speed accumulators are still not mapped into native cadence; boss spell scaling (BMN), advanced-zone scaling (K0N), rewards and special-mode mechanics must not be inferred from this Spider formula. Nightmare is intentionally dangerous for this fixed level1 build; this is a selectable combat test, not a balanced full campaign start.

Schema3 stores a stable difficulty ID. Version1 and2 migrate to Normal, preserving identity/location and existing version2 combat resources/victory. Reading never rewrites an old file. Unsupported mode IDs are rejected, not silently mapped to Normal. Continue, camp retry, rest and leash reset rebuild the same enemy profile; a new journey is required to select a different base difficulty in this milestone.

## VX / UVX implementation order

Implement Broodmother phases and eggs first, then explicit objective state per encounter, with no reward on abandonment/wipe. The source help says preserve eggs for VX and hatchlings too for Nightmare Ultra VX. The actual source reward condition is more specific: HLE records ordinary egg deaths; scripted hatching uses suppressed cleanup; Nightmare HME is evaluated at death as `HOE>1 and HLE`; phase2 increments HOE, and a relevant add leaving the arena can set it to-1. See [reward dispatch](rewards-v8e.md). Do not substitute help prose for that full state machine or promise UVX rewards merely for selecting Nightmare.

Next wire objective progress into the boss HUD, persist completed records separately from transient encounter attempts, and apply source-defined reward eligibility. Then add Champion boss selection/fixed builds, Empowered Heartcore levels, and campaign-dependent modes. Keep both pure solo and companion play offline; redesign human-count-dependent objectives explicitly rather than deleting the challenge.
