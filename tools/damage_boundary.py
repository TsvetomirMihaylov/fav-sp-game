"""8e source-operation studies, not a Warcraft event loop or HP simulator.

Native reads remain symbolic. Caller-supplied values represent observations at
each function entry; no armor formula, timer ordering or callback set is assumed.
See docs/native-damage-v8e.md for exact scope and source locations.
"""


def native_entry(event_damage, category, life, max_life, protected=False,
                 saved_life=None, saved_max=None):
    """List interception operations only; TQN's trailing bookkeeping is omitted.

    A filtered event still belongs to the native engine. It does not mean zero
    damage, and a life/max-life request is not a predicted successful mutation.
    """
    if event_damage < 1:
        return {'route': 'filtered', 'operations': []}
    if category != 0:
        return {'route': 'scripted_event', 'operations': []}
    if protected:
        if saved_life is None or saved_max is None:
            raise ValueError('Protected entry requires the shared GS/HS snapshot')
        snapshot_life, snapshot_max = saved_life, saved_max
    else:
        snapshot_life, snapshot_max = life, max_life
    operations = []
    if not protected:
        operations.append(['cache_HS_GS', snapshot_max, snapshot_life])
    if snapshot_life + event_damage > snapshot_max:
        if not protected:
            operations.extend([['set_FS', True], ['request_max_life', snapshot_max + 15000]])
        operations.extend([['set_life_to_current_max'], ['schedule_QFN', 0, event_damage]])
        route = 'deferred'
    else:
        operations.extend([['set_life', snapshot_life + event_damage],
                           ['dispatch_RBM', event_damage, 1, False, 1]])
        route = 'immediate'
    return {'route': route, 'operations': operations}


def deferred_replay(protected, shared_life, event_damage):
    # QFN reads FS/GS NOW, not at scheduling time. Native max-life reads stay symbolic.
    operations = []
    if protected:
        operations.extend([['set_FS', False], ['set_life_to_current_max'],
                           ['request_max_life_minus', 15000]])
    operations.extend([['set_life', shared_life],
                       ['dispatch_RBM', event_damage, 1, False, 1]])
    return operations


def native_dispatch(category, armor_enabled, arithmetic_damage, callback_damage,
                    absorb=0, full_absorb=False):
    """Study S6N's absorb/gate and native-call selection in isolation.

    category is current OT, not necessarily the entry S8N after nested callbacks.
    arithmetic_damage is BJN saved BEFORE OU, not original input. Assume no
    intervening shared-state edits by display/threat calls. pre_native_pt is the
    value just before UnitDamageTarget, NOT actual HP loss or S6N's return value:
    synchronous native handlers can still mutate PT before TDN reads it.
    """
    after_absorb = 0 if full_absorb else callback_damage - absorb
    gate = int(after_absorb)
    if gate < 1:
        return {'gate': gate, 'amount': None, 'damage_type': None, 'pre_native_pt': gate}
    if category == 8:
        amount = arithmetic_damage
    else:
        amount = gate
    damage_type = 'normal' if armor_enabled and category not in (1, 8) else 'universal'
    return {'gate': gate, 'amount': amount, 'damage_type': damage_type, 'pre_native_pt': amount}
