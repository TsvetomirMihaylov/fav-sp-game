# Warrior versus Spider — first standalone combat prototype

Implemented 2026-12-06. This is a repeatable **practice encounter**, not the Broodmother campaign. The user authorized removing Warcraft-specific limitations; source mechanics and deliberate port choices are distinguished below. No original-runtime match or final balance claim is made.

## Playable behavior

Create a Warrior with Normal, Legendary, Heartcore or Nightmare, or continue a saved Warrior. [Difficulty rules](difficulties.md) detail enemy scaling and the full mode scope. Click the Spider to select it, approach and repeatedly attack. WASD/arrows or a ground click cancel the current player windup and auto-attack; the target remains selected for Q. Shield Slam requires a live target within 140 units, spends 10 mana and starts a 3.5-second cooldown only on a successful cast. There is no stun at the starting Improved Shield Slam rank of zero and no invented periodic damage. The initial talent point is assigned to Shield Slam for this fixed starting build; talent selection and progression are not implemented.

The Spider acquires the hero within 250 units, approaches, and telegraphs its attack with an orange radius for 0.5 seconds. Moving outside 100 units before impact makes it miss. Retreating beyond 350 units from its spawn causes it to return home, cancel attacks and refill when it arrives; it cannot be damaged during that return. These acquisition/leash/reset rules and telegraph presentation are standalone practice rules. The enemy's movement speed275, range100, attack windup0.5 and interval1.4 use the recovered n00C weapon/unit records. The bonus attack-speed accumulator is not converted into cadence yet.

Death offers retry at camp or return to the title. Rest (R/button) within110 units of the campfire, outside combat, restores HP/mana and resets the practice Spider. No XP, loot, penalty or campaign progress is granted or lost by this test encounter. Rest/retry are practice controls, not proposed final farming rules. Scenery and actors do not yet have physical collision; range uses center distances. World navigation remains a placeholder.

## Rebuilt starting stats

`warrior_stats.gd` is a pure rebuild, not an incremental load-time replay. It uses H003 native attributes4/2/1, the recovered new-hero substat counts `[11,11,11,1,2,1,1,2,1]`, and the ordered fractional conversion in [slice units](slice-units-v8e.md). This adds6/1/0, producing STR10/AGI3/INT1.

The following recipe is an explicit standalone composition of recovered coefficients. It is not a measured Warcraft starting snapshot. In particular, omitted native base defense is chosen as0 for this prototype, and HP/mana bases are treated as excluding attribute contributions.

| Stat | Recipe | Result |
| --- | --- | ---: |
| HP | 175 + 3×STR + 3×sCon | 238 |
| Mana | 105 + INT + sSpi | 108 |
| AP | .8×STR + .4×AGI + .775×sStr + .5×sDex | 18.225 |
| Armor | base0 + AGI base1 + .22×AGI + .35×(sEnd+sDur) + level1 armor | 6.86 |
| Block chance (%) | 2.25 + .025×STR + .125×sEnd | 3.875 |
| Dodge chance (%) | 1.25 + .015×AGI + .1×sRef | 1.495 |
| Attack crit chance (%) | 3.675 + .022×AGI + .09×sInt | 3.831 |
| Attack crit power (%) | 20 + .3×(sRef+sInt) | 20.9 |
| Mana/sec | .75 + .005×sSpi + .005×INT | .765 |

Source coefficients: S5O, SJO…SRO, R8O/R9O/SAO, CIP/CFP, H003 SLK and Misc fields already documented in the source studies. HP does not regenerate during this first prototype; use camp rest. Native mana initialization750 is replaced by starting at the computed maximum108. Equipment, passive stances, talents beyond the granted Shield Slam and high-stat diminishing returns are not simulated by this level1-only build.

## Direct damage decisions

- Basic attack: uniform integer2…5 plus STR10, interval2 seconds, windup.55 seconds, range125. The dice, timing and native STR attack coefficient come from H003; their direct composition and omission of untraced attack hooks are provisional standalone decisions. A canceled or out-of-range swing still consumes its attack interval.
- Shield Slam: `20 + 1.6*AP = 49.16` before modifiers, with source BNN ±4.5% variation, then attack crit. Source costs/timing are used directly without native ability resets. Rank bonuses, conditional boss bonuses and buffs are absent from this starting build.
- Both attacks can crit using the displayed chance and `1 + crit_power/100`. Spider attacks can be dodged or blocked; successful block halves the hit. No stance reduction is applied because no stance is learned. Event state is local; damage never reenters an engine-native health event.
- Physical armor, **chosen standalone rule**: `damage / (1 + max(armor,0)*.01)`, applied exactly once after crit/block. Truncate the final nonnegative result toward zero. For example100 damage against25 armor yields80; a20% crit plus50% block yields48. This coefficient is informed by the map's DefenseArmor=.01; the equation/order are port decisions, not native-runtime verification. Negative armor is not supported by this build.
- On Normal, the Spider has127 HP from the previously recovered Normal single-player request127.2875 after truncation, armor13, and attack dice8…10 plus the recovered real bonus3.456. Retaining that real bonus until final damage rounding is an explicit replacement for Warcraft's integer ability-bonus machinery. Spider crits and additional template hooks remain unimplemented.

No universal damage-type enum or unused spell resolver is needed for this physical-only fight. Add spell resistance and other meaningful interactions when their content arrives. Never treat this narrow resolver as complete class/encounter combat.

## Timing and saves

The scene advances movement and combat in fixed1/60-second steps, with at most.25 seconds of simulation per rendered frame to avoid unbounded catch-up after a stall. Pausing/focus loss halts movement, windups, regeneration and cooldowns. Damage checks range at impact; Shield Slam resolves immediately. A fight's RNG can be seeded for replay tests; checkpoints outside combat do not promise to preserve future random sequences.

Save schema3 contains health, mana, remaining Shield Slam cooldown, the Spider-defeated flag and the stable difficulty ID. Version2 migrates to Normal with its existing combat state. Stats are rebuilt from the starting build, never serialized as derived bonuses. Version1 saves migrate in memory while preserving name/class/mode/area/position and receive a fresh full-health encounter; reading alone never rewrites the old file. The next successful save retains a previous valid backup.

Save and autosave wait until the Spider is idle/dead and no player attack is winding up. Saving while defeated is rejected. A failed close-time save leaves the game open with the error and a Quit without saving option. Escaping and saving preserves current HP/mana; Continue does not refill them or resurrect a defeated Spider. Combat RNG, target selection and attack animation timers are transient because saves are outside combat. Retry/rest intentionally reset the practice fight.

## Validation and limits

`test_combat.gd` checks independent starting-stat expectations, one-pass armor arithmetic, damage bounds, rejected casts without spending resources, windups, avoiding attacks by movement, leash/reset, death/retry and seeded determinism. `test_saves.gd` covers schema1 migration, combat-state round-trip and existing corruption/future-version/write-failure behavior. `test_shell.gd` exercises the rendered UI commands through a won encounter, pause, Save/Continue and retained damage/victory. Existing42 Python source tests remain separate.

Windows export and installer packaging now exist; installed Windows gameplay and lifecycle checks pass under Wine. Clean Windows validation, original-game feel comparisons, richer builds, collision/navigation, equipment/progression and Broodmother remain separate milestones.
