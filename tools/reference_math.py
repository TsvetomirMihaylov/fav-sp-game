"""Source arithmetic studies for TKoK 8e, not a game runtime or JASS emulator.

Uses Python binary64. Native rounding, RNG, callbacks and event order are excluded.
See docs/warrior-v8e.md and tests/fixtures/source_math_v8e.json for provenance.
"""


def boss_damage(damage, difficulty, champion, party_count, scaling_count):
    value = damage
    if difficulty != 1:
        column = 0 if damage <= 200 else 1 if damage <= 400 else 2
        if champion:
            value *= (1.55, 1.46, 1.44)[column]
        elif difficulty in (2, 3, 4):
            value *= {2: (1.35, 1.28, 1.22), 3: (1.5, 1.41, 1.39),
                      4: (1.65, 1.54, 1.56)}[difficulty][column]
    if party_count != 1:
        value *= .9 + scaling_count * .07
    return value * .8


def damage_roll_bounds(damage):
    spread = .045 if damage <= 125 else .03 if damage <= 600 else .01
    # Bounds after BNN's at-least-one clamp, not native RNG samples.
    return [max(1., damage * (1 - spread)), max(1., damage * (1 + spread))]


def shield_slam(attack_power, spike_rank, improved_rank, fgn_result):
    damage = (20. + 1.6 * attack_power) * (1. + .15 * spike_rank)
    if fgn_result:
        damage *= 1. + .16 * improved_rank
    return damage


def warrior_attribute_attack_power(strength, agility):
    return strength * .8 + agility * .4


def warrior_talent_attack_power(strength, level, veteran_rank, aggressive):
    # H9O replaces its previous tracked contribution; do not add every refresh.
    return strength * (veteran_rank * .1) + (level if aggressive else 0)


def diminished_stat(raw, threshold):
    if raw <= threshold:
        return raw
    if threshold == 70:
        return 70. + 30. * (raw - 70.) / (raw + 28.)
    if threshold == 80:
        return 80. + 20. * (raw - 80.) / (raw + 32.)
    raise ValueError('This study only includes the verified 70/80 chance-stat branches')


def stack_reduction(current, addition):
    return min(1., current + (1. - current) * addition)


def damage_arithmetic(damage, preliminary_reduction, amplification, flat_bonus,
                      reduction, flat_reduction):
    # S6N arithmetic block only, before OU callbacks, absorb, R2I and native armor.
    damage = damage - damage * preliminary_reduction
    bonus = damage * amplification + flat_bonus
    removed = (damage + bonus) * reduction + flat_reduction
    return damage + (bonus - removed)
