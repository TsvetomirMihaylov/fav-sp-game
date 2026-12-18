# Shared combat contracts — P02 in progress

The first P02 migration preserves the0.7 gameplay and schema6 save format. It introduces two shared entry points; it does not yet complete multi-actor combat or campaign boss integration.

`character_build.gd::stats(progression)` derives Warrior level and allocated substats from validated canonical progression. Campaign entry, combat leveling, quest leveling, attribute allocation and save validation use this entry point. Every call returns fresh derived totals; callers cannot contaminate the next rebuild by modifying a returned dictionary. XP/gold/allocations remain saved inputs. Historical save migration and initial default construction retain their existing level-one values. Talent/equipment composition will extend this boundary in P03, without serializing derived bonuses.

`damage_rules.gd::physical_damage` is a pure, event-local calculation shared by ordinary combat and the internal boss fixture. It reads no actor, player, RNG or global event state and changes no resources. Callers still own target validation, hit rolls, resource changes and events. `warrior_stats.gd` retains a compatibility forwarding method for old fixtures, with no second damage implementation.

The existing standalone physical rule remains: clamp raw damage to nonnegative; multiply by `1 + critical_power/100`; halve on block; divide once by `1 + max(armor,0)×.01`; truncate once and clamp the result to nonnegative. Dodge and crit/block decisions remain with the caller, preserving random draw order and seeded replays. For example,100 raw damage,20 critical power, block and25 armor resolve to48. This is the documented standalone armor adaptation, not Warcraft's native armor formula.

The boss still uses its explicitly isolated training loadout. Sharing damage arithmetic does not give it an earned campaign character, rewards or legal consumables. Spell damage/effects, actor IDs, targeting, collision, multi-enemy handling, effect cleanup, separate loot RNG and encounter reward transactions remain P02 work.

Validation: all eight Godot headless suites pass after the migration, including earned quest progression, save failure/migration, seeded combat and boss fixture isolation. The progression suite additionally checks that stat calculation leaves canonical data unchanged and that modifying returned totals cannot affect subsequent rebuilds. No numerical balance, UI or save-schema change is intended. Windows packaging waits for the completed playable P02 gate; the existing0.7 installer does not include this refactor.
