# Community references supplied by the user

Received and inspected 2026-12-08. These references supplement the exact English Version8e map; they do not automatically override it. No full copies are stored here.

## Item and reward reference

[TKoK 3.5.15 Droplist — AngelSpirit](https://pastebin.com/93Q7pjQJ) identifies version3.5.15-8 ENG and organizes item stats, slots, level requirements and special effects by quest/boss. Use it to find candidate reward definitions, then trace the matching8e template and reward dispatch.

Checked against local `war3map.j`: Vormur Battle Shield has level8, armor5, life8 and block2.24 (VIM28642 onward; name37267). Broodmother's Mandible agrees with the already recovered level8 epic template: strength6, armor10, life14, block3.88; see `rewards-v8e.md`. The quest label also agrees with the map's Proving Your Worth definition at59425–59429. These are spot checks, not a validation of every item or a reason to grant boss rewards before the boss.

## Mechanics and progression reference

[TKoK Miscellaneous Data — AngelSpirit](https://pastebin.com/nnKThi4K) identifies version3.5.15-8 ENG and a2023-06-18 update. It covers special drops, Task VX, luck, Pioneer, Victorious General, Fate Cards, spell scaling and stat soft limits. Its early Normal solo spell multiplier agrees with the traced BMN .8 factor.

Its Pioneer chart lists Broodmother, Narith, Sand Golem, Karrix, Karavnos, Tal'Navi, M'Karsa, Ancient Hydra, Ortakna and The Twins. Treat that as a progression cross-check, not an exhaustive quest/boss dependency graph. Pioneer level limits are challenge eligibility rules, not required levels for ordinary Normal kills. Do not copy multiplayer eligibility or account services into the offline game without a deliberate adaptation.

## Application to current work

The user's development order remains each boss Normal → Legendary → Heartcore, then the next boss; UVX and Champion later. First implement the real opening quests, equipment and saved character needed for Broodmother. The guides do not establish native XP thresholds or a balanced solo Warrior build by themselves. Continue matching relevant entries to source as each system is implemented.
