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
    if threshold == 400:
        return 400. + 650. * (raw - 400.) / (raw + 400.)
    raise ValueError('This study only includes the verified 70/80/400 stat branches')


def stack_reduction(current, addition):
    return min(1., current + (1. - current) * addition)


def damage_arithmetic(damage, preliminary_reduction, amplification, flat_bonus,
                      reduction, flat_reduction):
    # S6N arithmetic block only, before OU callbacks, absorb, R2I and native armor.
    damage = damage - damage * preliminary_reduction
    bonus = damage * amplification + flat_bonus
    removed = (damage + bonus) * reduction + flat_reduction
    return damage + (bonus - removed)


def standard_broodmother_drop_attempts(difficulty, player_count_at_pull):
    # WAR's inclusive 0..F5N loop only runs outside Nightmare.
    if difficulty == 4:
        return 0
    return max(0, difficulty + 2 + int(player_count_at_pull * .35))


def epic_drop_budget(difficulty, player_count, empowered_heartcore, empowered_level,
                     account_multiplier, luck_bonus, pioneer_enabled):
    # CalculateBossEpicDrops only. RYO applies the KJD buff and other branches later.
    value = 0.
    if difficulty == 1:
        value = .18 + player_count * .02
    elif difficulty == 2:
        value = 1. + player_count * .1
    elif difficulty == 3:
        value = 1. + player_count * .5
        if empowered_heartcore:
            value *= .5 + .5 * empowered_level
    elif difficulty == 4:
        value = 1.5 + player_count * .5
    value = value * account_multiplier + luck_bonus
    if pioneer_enabled:
        value += difficulty * 2
    return value


def rounded_drop_count(budget, roll, extra):
    # RYO's final rounding after budget adjustments, excluding General Mode.
    # Strict < matters at both integer budgets and exact fractional boundaries.
    whole = int(budget)
    return whole + (1 if roll < budget - whole else 0) + extra


def equipment_quality_factor(quality):
    # J4N explicitly initializes indices 0..50; other indices are outside this study.
    if not isinstance(quality, int) or not 0 <= quality <= 50:
        raise ValueError('Expected an initialized quality index, 0..50')
    return 1. + .02778 * quality


def saved_level_lookup(xp, thresholds):
    # EJP/GZP table lookup for save data, NOT native Warcraft leveling.
    if xp < 0 or xp > 90759:
        return 1
    if xp == 90759:
        return 80
    level = 2
    while xp >= thresholds[level]:
        level += 1
    return level - 1


def script_xp_award(current, award):
    # UGM caps only QB and forwards the unchanged award to AddHeroXP.
    return [min(current + award, 90749), award]


def level_up_talent_points(level):
    # CNP's per-event grant, excluding the initial point in CIP.
    return int(level % 2 == 0) + int(level % 2 == 1 and level >= 45) + (2 if level == 50 else 0)


def level_up_armor(level):
    return 1 + (4 if level > 50 else 0) + (20 if level > 70 else 0)


def substat_effective_level(level):
    # SYO, also the cumulative CWL growth schedule in S7O.
    return 3 * level - 120 if level > 70 else 2 * level - 50 if level > 50 else level


def automatic_substats(level, base, growth):
    # SZO's target counts, excluding allocated/account/equipment/buff contributions.
    effective = substat_effective_level(level)
    return [b + effective * g for b, g in zip(base, growth)]


def attribute_accumulator(value):
    # SBO: R2I truncates toward zero AFTER adding .001, including negative inputs.
    whole = int(value + .001)
    return [whole, value - whole]


def normal_region_enemy_adjustments(base_hp, level, player_count, scaling_count):
    # K8N, z<9, BVD=1, BL only. Return requested HP and bonus accumulator deltas.
    # Native HP setter truncates separately; attack speed/damage retain raw reals.
    scale = scaling_count + (.3 if player_count == 1 else .5)
    return [base_hp * scale * .985 + level * 6.25,
            scale * .4 * 1.35 + level * .4,
            scale * .7 * 1.6 + level * .4]
