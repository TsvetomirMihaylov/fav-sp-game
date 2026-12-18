# TKoK — full completion plan; P02 active

Updated2026-12-18. **Plan written/read back; P00/0.7 and P01 planning inventory complete. P02 shared contracts active.** Read `docs/COMPLETION_PLAN.md` and root `AGENTS.md` before substantive work. The full game and campaign Broodmother are NOT complete.

## User objective and latest decisions

Offline standalone Windows10/11 x64 RPG inspired by exact TKoK3.5.15 English Version8e. No Warcraft/dev tools/repository on player PC. User explicitly requested a deep full-game plan, then reading and executing it step by step.

Confirmed2026-12-17/18: **Warrior through full campaign/endgame first, then other classes. Pure solo first, then companions.** Each boss Normal → Legendary → Heartcore before next boss, Broodmother first; UVX then Champion later; other required modes retained. Public practice removed; internal fixtures allowed.

**Latest clarification: NOT1:1 recreation. Preserve atmosphere, leveling/item progression and challenging boss fights.** Use droplist boss-item levels as approximate encounter-readiness anchors (user guidance Legendary+1, HC+2), map unit levels/XP and talent trees to derive builds. Highest relevant available rarity/stats inform gear; never award post-boss items before a first kill. Make documented standalone choices instead of blocking on native quirks or broken generated-loot indexing. No original runtime traces required to advance unrelated work.

User can provide memories, possibly original saves, and QA our builds. Exact pre-boss build question answered with the above guidance; no further memory question pending. Difficulty/character continuity not answered; choose/source-check a sensible flow and ask only if a material design decision remains. Original save analysis could be read-only evidence, not player save-code import.

## Repository and milestones

Root `/home/vibehacker/My_stuff/vibe_coding/tkok`, main, remote `https://github.com/TsvetomirMihaylov/fav-sp-game.git`. This continuation began clean at pushed `a770a76` (0.6). All current changes are ours; no preexisting user edits. P00/plan checkpoint committed/pushed as `55f8be4`. P01 initial catalog is pushed as `fe2b43b`; expanded inventory committed as `a5e6177`; shared-contract continuation follows. Check status/log before publication.

0.7: `gathering.gd`, six herbs for Medicinal Purposes (level3 reward42XP/49gold), five eggs for Eggtastic (level6 reward50XP/78gold), acceptance-only Proving Your Worth (no boss win/reward). Temple Thadious offers herbs; scroll delivery opens temple Cleric's cave mission; acceptance opens nursery and Tol'Calm Jarod's egg quest. Glade has Gnoll, nursery Spider. Compact placeholder geometry/population. Pickups finite, hidden until accepted/after picked; partial delivery saved; no duplicates after rest/Continue. Journal scrolls. Action bar overflow fixed (shorter Slam text/font14), ready and cooldown views inspected including smaller window.

Schema6 adds gathering vectors/delivery counts, three quests/two area flags. v5 retains existing progress and adds unstarted quests. Older migrations retained. `docs/gathering-v8e.md` records evidence/adaptations. Recovery tool/JSON extended for these declarations/callbacks. `test_gathering.gd` covers gates, partial delivery, source rewards, save failures, persistence/invalid state and v5 migration. Level3/6 reward checks use explicit fixtures, not a fully balanced earned path. Existing campaign test still earns level3 with real combat/quests.

0.6 foundation: four opening quests, NPC interaction/click approach/E, journalJ, Tol'Calm/forest/temple/cave travel, portal restoration, persistent area kills and Gnoll Fighter. Old cave ID `prototype_camp` retained. Only Normal campaign exposed.

## Verification and artifacts

All eight Godot suites pass headless and against installed Windows build under Wine; rendered shell/Broodmother/progression/campaign/gathering pass. 42 Python tests pass. Source evidence reproduction, py_compile and diff checks pass. Rendered Linux previews `/home/vibehacker/.cache/tkok-gathering-{journal,nursery}.png`, `tkok-shell-combat.png` inspected. Source objects/screens are still placeholders.

Final0.7 build and checker exited0 after an earlier compression process was interrupted(exit143); that interruption was resolved by rebuilding/rechecking. Install/payload/Start menu/registry, reinstall, downgrade rejection and save-preserving uninstall pass. Artifact SHA256/ZIP CRC/exact-five-file checks pass. No running task processes.

- Installer `build/TKoK-0.7.0-windows-x64-setup.exe`, SHA256 `88c1f99f4ca2050ac21009e339b3ed8589f8921f538f40c1d21e516c5064638b`.
- ZIP `build/TKoK-0.7.0-windows-x64.zip`, SHA256 `b2fe1ac495a34a988e41d0b644ab092f5337d71e298f55661e875b12a894570a`.
- Ignored logs `build/windows-build.log`, `build/windows-check.log`. **Real Windows QA pending.** Short manual task `docs/qa-0.7.md`; no need for user to grind level6 or recreate all map data.

## Plan order and current milestone

P00 complete → **P01 complete at planning/inventory depth** → **P02 active** → P03 lawful gear/talents/economy → P04 real opening route/run persistence → P05 BroodmotherN → P06 L thenHC → P07 each further boss likewise → P08 Nightmare/UVX → P09 Champion → P10 advanced modes → P11 remaining classes → P12 companions → P13 release.

P01 outputs: `docs/content-coverage.md`, `docs/first-boss-preparation.md`, `data/source/v8e/content_inventory.json`, `data/source/v8e/campaign_dependencies.json`; recoverers in `tools/recover_{content_inventory,campaign_dependencies}.py`. Verified60 quests,20 boss-name IDs,17 ordered TXM story stages,19 separate DOO travel/progress milestones,18 selectable classes plus2 hidden placeholders,155 templates (36elite/42boss+variant/77add),28 regions. Six new Python checks;48total pass. Source fingerprints and exact catalog reproduction verified before commit. No gameplay claims from these catalogs.

Critical findings: Karnos precedes Avnos in TXM challenge (not forced ordinary travel order). Later Ommog progression Parvin→Villard→Arkham→Arthas→Talus→Ripper. Necromancer/Fighter hidden selection19/20 explicitly rejected; actual18 classes remain required, forms grouped. Warrior H003 reward index2 maps to C9L[5] **Vormur Storm Shield**, not Battle Shield; only after Proving claim. Brood death offers Gardens separately. Tier1 equipment vendor is in Gardens (postboss); preboss curated tier0 Tol'Calm equipment. Health/mana potions15/22gold and Spirit elixir60gold sold in Tol'Calm; potion shared AIhe cooldown. Early Warrior5points at8/9,6at10; no Battle Orders before12. `first-boss-preparation.md` specifies lawful candidate builds/acquisition and implementation boundaries; no combat viability claim yet.

P01 later detailed keys/loot/skill numbers are assigned to their consuming implementation gates. Preserve all source variants/side/mode families; don't let exact reverse engineering block the opening.

**Next concrete actions (P02 checklist in plan):**
1. COMPLETE: `damage_rules.gd` now owns physical arithmetic; ordinary/boss callers migrated; Stats forwarding method retains fixture compatibility.
2. INITIAL MIGRATION COMPLETE: `character_build.gd` derives stats from validated progression; main entry/combat and quest leveling/allocation/save validation migrated. Schema6 unchanged. Talents/equipment composition remains P03.
3. IN PROGRESS: `enemy_actor.gd` + CombatSession actor registry, target ID/windup locking, instance events, reset/death cleanup; existing single-enemy fields are forwarding properties. Main movement uses swept collision. Internal `game/fixtures/two_enemies.tscn` demonstrates two normal Gnolls with level-one stats. No campaign groups yet; schema6 group snapshot returns an invalid empty record, restore refuses it, and can_save returnsfalse. Next navigation/retreat routing and per-actor persistent reward transactions.
4. Effect/timing lifecycle and cleanup.
5. Earned-character encounter contract/reward transactions with isolated RNG; boss remains internal until P05.
6. Regression/render checks and Windows package at complete P02 gate. Don't equate arithmetic extraction with completed P02.

Current continuation edits are all ours; no user edits, no pending new questions/approval. P01 committed as `a5e6177`. P02 initial migration implemented and all eight Godot headless suites pass; `test_progression.gd` adds canonical-data/nonaccumulation checks. See `docs/shared-combat-contract.md`. P02 initial migration is the current checkpoint; consult git log/status for its commit and publication state. No Windows rebuild needed until playable P02 gate. No running processes. Real Windows0.7 QA can proceed independently.

## Essential references and commands

Exact map hash `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`; source `extracted/<hash>/raw/war3map.j`191441lines, script hash `3f379c87d5964dc204349f4ca170105c5bb9fa3c62fb5ea90272c0dd06b9e920`. Avoid ambiguous globs (older map exists). Source studies in docs/*-v8e.md. Level1–8 standalone floors `[0,30,115,228,369,538,735,961]` adopt EMA save lookup, not verified native XP;4attributes/level. No talents/gear/shops yet. Boss fixture2600HP/180AP is NOT an earned campaign build. Read docs/broodmother-prototype.md; Normal boss4097HP armor15. No guaranteed Mandible; VX/UVX eligibility distinct; UV means Empowered Heartcore.

`.tools/godot/Godot_v4.5.1-stable_linux.x86_64 --headless --path game --script res://tests/test_gathering.gd` (omit headless for render). `python3 -m unittest discover -s tests -q`. `bash tools/build_windows_installer.sh`. Checker uses `.tools/wine/root/usr/lib/wine/wine64`, disposable `.tools/wine/test-prefix` only. Build outputs ignored.

Standing push authorization; github-local-auth skill was read in this conversation: `/home/vibehacker/.codex/skills/github-local-auth/SKILL.md`. Use `python3 /home/vibehacker/.codex/skills/github-local-auth/scripts/git-auth.py push origin HEAD:main`. Never print secrets.

Latest continuation: started clean at pushed `e93cda4`; all current edits ours. Actor migration, two-enemy fixture and `test_actors.gd` are implemented. All nine Godot headless suites pass; rendered fixture screenshot `/home/vibehacker/.cache/tkok-two-enemies.png` inspected (both telegraphs/selected second target). Fixed attack-distance float stall with .01 tolerance. No running processes or new user questions. Existing Windows0.7 package unchanged.

Next resume P02 step3: add navigation around actor blockers (current swept collision can stop behind another enemy; retreat currently moves directly), then design per-actor defeat/reward save transactions before public group encounters. Current campaign remains one enemy per area; fixture never reads/writes campaign saves. Continue timed-effect lifecycle and earned-character encounter contracts after this. Do not claim P02 complete or expose boss training stats. Source catalog/48Python tests passed at previous checkpoint; gameplay changes verified with all nine Godot suites.
