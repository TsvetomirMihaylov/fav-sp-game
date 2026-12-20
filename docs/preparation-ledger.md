# Earned Warrior preparation audit — 0.9

**P03 remains active.** The build, ownership and supply systems now support an earned level8 character. The current compact route does not satisfy the intended preparation experience. On2026-12-20 the user set a target of **about60 minutes from a fresh Warrior to the first serious Broodmother attempt**, including exploration, quests and gearing. The route measured below is repetitive and too shallow; this is a baseline to fix, not an accepted progression loop or boss win.

## Reproduce and evidence boundary

Run `game/tests/test_preparation.gd` with the pinned Godot executable. Optional arguments after `--` include `--route-seed=719`. The default seed is311. Each run writes `tkok-preparation-<seed>.json` in the OS cache and deletes its temporary save directory. It never uses the player's save. The same test also runs against the installed Windows package.

The audit starts with `SaveStore.new_character`, then uses player movement, interaction, purchases, allocation, talents, targeting, basic attacks and Slam. It does not assign XP, gold, items, damage, enemy health or player resources. Camp rests are actual current-game actions; encounters and quest rewards go through their normal receipt/save paths. RNG seeds control reproducibility without altering probabilities. All six implemented opening quests are completed, all pickups collected and delivered, and Proving is accepted but not completed. No unimplemented bounty, class shield or boss reward contributes.

The automated driver knows the map, reacts immediately and spends no time reading or choosing. Its time is accumulated live-process steps at0.1-second resolution, including walking, returning to camp and waiting for effects. UI pauses/reading/decisions and the later boss approach are excluded. It is not a prediction of first-time human completion time. Combat/effect-active time is measured separately; instantaneous killing casts add no simulated duration.

## Actual route and budget

1. Royal Guard → Elder → accept Temple, portal and mail work. Fight/rest in the forest until level2.
2. Reach the Temple, deliver scroll/letter, accept herbs and Proving. Return through the portal and claim the delivery rewards. Allocate points and buy missing sword/chest pieces; equip useful drops and sell spares.
3. Clear the two-Gnoll glade, gather six herbs, deliver/claim. Accept Jarod's egg work, clear the approach and nursery, gather five eggs. Repeat the nursery fight until level6.
4. Claim the egg reward, sell/equip spares, repeat cave-approach fights to level8. Return to the outfitter, fill the ten legal tier0 slots, buy3 health potions,2 mana potions and1 Spirit elixir. Rest, save, quit to title and Continue.

The main build allocates14 Strength and14 Constitution points and learns Slam1, Aggressive1 and Improved Slam3 at their legal levels. Slot choices use earned grades where available; shield/soul remain empty. No early Storm Shield or tier1 equipment appears.

| Seed | Kills | Camp rests | Simulated route | Quest/kill gold | Sales | Purchases | Gold left |
|---|---:|---:|---:|---:|---:|---:|---:|
|311|296|292|18.53 min|815|657|187|1285|
|719|294|290|20.80 min|811|760|193|1378|
|2026|290|286|20.26 min|803|710|231|1282|

All three runs survive without deaths. These very weak repeat fights do not test boss readiness. Seed311 checkpoints: deliveries at52.7s/8 kills/level3; level6 at599.1s/122 kills; level8 at1108.2s/296 kills; fully equipped/supplied/continued at1111.8s. The final gold equation is815+657−187=1285.

A complete quality0 baseline costs **370 gold in equipment +149 in supplies =519 gold**: seven Bronze armor pieces, Striker/Killer sword, ring and amulet;3×15 health,2×22 mana and60 Spirit. Even excluding all drops and resale, each measured route's quest/kill gold exceeds that amount. This establishes affordability without rare-drop dependence at the measured kill count. It does not establish a good income rate for a future shorter, varied route. Frequent drops currently replace purchases and create excessive surplus; both the repeated population and resulting economy need tuning together.

## Legal alternatives and resource decisions

After the earned route, the audit uses the real free camp respec to compare three five-point builds with the same earned equipment and attributes, then restores the original build. XP, ownership and supply counts remain identical. Seed311's comparison:

| Choice | HP | AP | Block | Noncritical Slam vs15 armor |
|---|---:|---:|---:|---:|
|Slam1, Aggressive1, Improved Slam3|465|100.12|0%|231|
|Slam1, Defensive1, Bellow1, Mitigation2|489|92.12|18.33%|145|
|Slam1, Aggressive1, Charge1, Whirlslash1, Improved Charge1|465|100.12|0%|156|

All have115 maximum mana and59.05 armor in this earned equipment set. Damage entries apply the boss-target Slam rank modifier and ordinary shared physical arithmetic, without crit. They are calculated hit comparisons, **not completed boss fights**. Defensive control gives up Slam damage for24HP, block and Bellow's enemy damage/attack-speed reduction. Charge/Whirlslash trades the Improved Slam investment for movement, burst and area attacks. Improved Charge has a solo damage/control effect and no taunt. These are meaningful available choices; their relative encounter viability remains to be demonstrated during P05, especially because the new active skills' boss controls are not integrated yet.

A60-second resource probe with this115MP/.8MP-per-second character can fund16 ten-mana Slams and ends at3MP without supplies. One Spirit elixir allows all18 cooldown-ready casts and ends at69MP. That probe assumes continuous available targets and no other skills; it is not an arena strategy. Health and mana potions share a cooldown, so spending a mana potion can deny emergency healing for24 seconds. Spirit's separate group supports sustained casting while preserving that choice. Charging, Bellow and Whirlslash add mana pressure; indiscriminately pressing every skill is not a free upgrade.

The second seed exposed floating-point addition depending on the order of equipped slots after JSON loading (`100.20028` versus `100.20027999999999` AP). Equipment bonuses now sum in canonical slot order. The test requires exact canonical stats after Continue, and the equipment suite separately reverses saved key order.

## Pacing decision and next acceptance work

Keep the reviewed EMA floors and earned-save values for this checkpoint: `0,30,115,228,369,538,735,961,1214,1495`. They are an explicit standalone curve, not a measured native Warcraft curve. No XP multiplier, level grant or resource multiplier has been added to force this audit to pass. Raising the grind duration would move in the wrong direction: the problem is too many trivial repeats, not too little waiting.

P03 cannot close its pacing/readiness gate from these results. The next steps, in dependency order, are:

1. Budget the remaining source-informed forest/cave work, ordinary enemy tiers/groups, travel and quest rewards against the60-minute target. Separate necessary progression from optional gearing; do not count named side encounters before implementation.
2. Choose any XP/income/stock/drop adjustments from that concrete route budget. Preserve existing earned levels and owned resources if a curve migration becomes necessary. Show the player where to progress when low-level enemies cease giving useful XP.
3. Re-run the earned ledger with sensible recovery frequency and resource purchases; validate alternative skills in relevant ordinary groups. Mark P03's build/economy gate complete only when this preparation path is acceptable.
4. P04 completes the opening population/quest/run implementation and measures a continuous route without hundreds of placeholder rest kills. A human pass then checks the roughly60-minute target; the automated driver supplies a reproducible lower bound.
5. P05 integrates Normal Broodmother and tests actual earned builds, counterplay, supply use, victory/failure and rewards. No second viable boss build is claimed merely because this table has three rows.
