# Damage callback inventory — 8e

Source hash: `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`. Generated with:

```sh
python3 tools/index_damage_hooks.py extracted/0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a
```

The output `analysis/damage-hooks.json` records every literal SUN/SWN/SYN registration site, its containing function, trigger creation location, attached condition/action names, and callback definition ranges. The script hash is checked against the extraction manifest before indexing.

## Scope and counts

| Registration helper | Stage | Sites | Position in S6N |
| --- | --- | --- | --- |
| SUN | IU | 43 | Before attack dodge and preliminary reduction |
| SWN | LU | 236 | Before ST, spell resistance, bonus/reduction arithmetic |
| SYN | OU | 41 | After that arithmetic, before absorb, integer conversion, native damage |

All 320 literal sites have attached actions in the lexical inventory. There are no unparsed stage registrations or unresolved attachments at those sites for this source. **These are source sites, not 320 live callbacks:** the file includes generated wrappers, alternate modes, conditional initialization, and encounter-local registration. An unexecuted registration has no runtime effect. Site line order is not runtime order.

The index tracks the nearest textual binding inside one function and splits a reused scratch variable at each CreateTrigger or assignment. It preserves attached action handles and flags unsupported callback expressions. It does not interpret branches, loops, aliases across functions, variable merge points, or handle identity. Conditional results require manual call/control-flow tracing. In particular, do not treat it as a complete semantic call graph.

## Priorities and ordering

SUN/SWN/SYN initialize JU/MU/PU priority to hexadecimal A = 10 (56187–56259). The only writes found to those arrays are the registration defaults and their sorting routines. STN/SVN/SXN use insertion sorts whose stop condition is prior_priority <= current_priority, preserving insertion order among equal priorities (56164–56250).

Thus the examined source supplies stable registration order within a stage; there is no evidence for a distinct per-class numeric priority. To establish a complete event trace, resolve the order in which initialization and encounter functions actually execute. S6N evaluates each condition, checks AU, executes the action, and can exit early via FB. Callbacks can alter globals and invoke nested damage. The inventory deliberately does not reorder or simulate them.

## Verified paths relevant to the candidate slice

| Registration site | Stage | Condition → action | Finding |
| --- | --- | --- | --- |
| M9O:67776 | LU | L7O → L8O | Warrior stance contributes 5% to preliminary reduction |
| P7U:175746 | LU | A0Q → AYQ | Registered Warrior initialization path installs category-1 block handling |
| RegisterWarrior_DE:101777 | LU | A0Q → AYQ | Named duplicate registration; do not count both as active without tracing callers |
| RegisterShieldSlam:101881 | IU | A4Q → A5Q | Reflection path reverses source/target; attacker-indexed talent predicate needs investigation |
| WKR:132267 | OU | V1R → V2R | Broodmother egg callback; its RT mutation is after mitigation arithmetic |
| WKR:132271 | OU | V3R → V7R | Nightmare callback; same late-mitigation caveat and possible nested events |

Further Warrior ability registration is reached through P7U's J6L[335..338] dispatch. The named source bodies alone are not proof that those bodies themselves run. Follow registered wrapper targets as done for the phase and buff paths in [Warrior dependencies](warrior-v8e.md).

The [native damage follow-up](native-damage-v8e.md) now traces this local order: P7U installs LU A0Q→AYQ, then slots 335/336/337/338 install LU CGQ→CHQ, LU B2Q→B3Q, IU A4Q→A5Q, and LU CCQ→CDQ respectively. CHP's H003 branch guards that initialization with FMD. M9O's startup registrations and their local order are also recovered. This remains a partial order, not a complete live callback list.

## Per-callback resets and nested damage

S6N restores PT from its local BJN **before every callback's condition**, including conditions that evaluate false: IU at 56362, LU at 56398, OU at 56427. It also restores source, target, category and several identity fields. LU uses the original BJN; immediately before OU the code assigns BJN=PT from the arithmetic result (56413). Thus a direct PT write in one callback is overwritten before a later callback is evaluated. For example, with input 100 and no modifiers, a LU callback setting PT=40 followed by a false-condition callback leaves PT=100 for the arithmetic. Persistent modifier accumulators such as ST/QT/RT behave differently.

SSN resets PT, QT, RT, ST, TT, UT, WT, VT, source/target, identity fields, critical and absorb flags (56142–56163). S6N calls SSN on dodge and on normal return (56378, 56476). It neither snapshots those accumulators on entry nor restores a parent event on return. RBM only assigns dispatch arguments (26807–26816); HVU immediately calls S6N (172962–172965). UnitDamageUnit also uses shared XT/VT before RBM (67537–67568).

Consequently nested calls use the same modifier state and can reset the enclosing event's accumulators when they return. The enclosing loop restores some fields before its next callback, but not QT/RT/ST/TT/UT or absorb state. This is a source-visible dependency on callback order, not a reason to silently replace it with an isolated event stack. For OU specifically, late RT mutations are not automatically reapplied to damage; direct PT mutations may also disappear at the next callback. Native events, TriggerExecute behavior and callbacks that sleep still require a runtime trace before claiming exact resulting HP loss.

## Required validation

Create original-runtime traces for an ordinary attack, blocked attack, Shield Slam on a regular enemy, Shield Slam on Broodmother, reflected attack, and Nightmare egg damage. Record stage entry/exit values PT/ST/RT/QT/TT/UT, AU/FB flags, callback order, nested-call depth, native damage events, and before/after HP. These traces should settle whether late mutations or nested state resets affect subsequent callbacks. Until then, isolated formula tests validate arithmetic only.
