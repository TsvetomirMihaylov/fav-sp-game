# Windows0.9 smoke test — Warrior builds and supplies

Build: `build/TKoK-0.9.0-windows-x64-setup.exe` (`0.9.0-builds`). This checkpoint adds talents/skills, equipment, an outfitter and purchased supplies. P03 preparation pacing remains unfinished; public Broodmother entry is not included. The roughly60-minute opening target is recorded in [the earned ledger](preparation-ledger.md).

1. Install and launch from Start. Continue an existing Normal journey, or create a test Warrior. New Warrior replaces the current journey; keep a copy of `%APPDATA%\TKoK\saves` first if you need that character. Existing XP, attributes, quests and equipment should remain through an upgrade. Migration does not grant free gear/potions.
2. Open T. Confirm Slam has the initial point and learned/locked skills make sense for your level. Spend an earned point outside combat. Try the corresponding Q/1/2/3 skill, then reset talents near camp and choose again. Improved Charge should show damage/control, with no taunt or threat text.
3. Visit the outfitter in northern Tol'Calm. Buy an affordable armor piece or sword and equip it with I. Check bonuses on the character screen. Unequip/re-equip; this should neither stack stats nor erase missing HP/MP. Sell an unequipped spare and confirm it pays once. Ordinary enemy drops should appear in inventory.
4. Buy a health potion (15gold) and mana potion (22gold), and Spirit elixir (60gold) if affordable. During a fight, use4 after taking damage, then try5: health/mana share the displayed cooldown. Use6; mana should receive a periodic tick every3seconds while Spirit is active. Opening inventory pauses the timer.
5. Save outside combat, quit and Continue. Owned/equipped items, used supply counts, cooldowns and Spirit duration should persist. Rest restores HP/MP but must not return spent potions or reset their cooldown. Check readable panels/HUD while resizing, and Escape/focus-loss pause.

If starting fresh, the Elder and portal/mail work provide purchase money; use existing earned progress if available. There is no need to grind to level8 for this smoke test. Report Windows version, failing step, expected/actual behavior and reproducibility; a screenshot or test save can help diagnose a problem.

Real Windows10/11 execution: **pending user QA**. All16 Godot suites pass on Linux and against the installed Windows executable/PCK under Wine;48 Python tests pass. Linux and Wine talent/supply views were inspected. Installation, payload/shortcuts/registry, reinstall, downgrade rejection and save-preserving uninstall pass. ZIP CRC, exact-five-file payload/export equality and SHA sidecars pass. This is compatibility evidence, not execution on Microsoft's Windows kernel/drivers.

Artifacts verified2026-12-20:

- Installer SHA256: `637af3ff9c2ecd28ed4aafe75f62a0b72c97c1966a93703c691fbc55ec065a85`.
- Portable ZIP SHA256: `abf3b76dac4dc2c6c39479f5ae41e6cae3c27a810e581699fc4df3680833a3fe`.
- Local ignored logs: `build/windows-build-0.9.log`, `build/windows-check-0.9.log`.

The earned preparation audit passes three seeds and exact stat reconstruction after Continue. It exposes excessive repeated fights and gold surplus; these remain open P03 acceptance work, not approved gameplay pacing.
