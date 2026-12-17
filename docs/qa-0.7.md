# Windows QA — 0.7.0 baseline

Purpose: check real Windows installation, controls and saved collection progress. This is not a request to validate the full game, farm to level6 or defeat Broodmother; those systems are incomplete. Automated and Wine checks already cover numerical contracts and installer lifecycle.

Use `build/TKoK-0.7.0-windows-x64-setup.exe`. No development tools or Warcraft required. If you have an existing journey you want to keep, copy `%APPDATA%\TKoK\saves` somewhere safe first or test under another Windows account: New Warrior currently replaces the current journey.

1. Install for your account and launch from Start. Report Windows10/11 version and whether install/launch succeeds.
2. Start a Warrior, or Continue an existing Normal journey. Check movement, clicks, Q/R/C/J, Escape, focus loss and window resizing. All four action buttons should remain visible when Slam is ready and on cooldown.
3. For a fresh character: talk to the Royal Guard, visit the Village Elder and accept Vormur Temple. Travel through Vormur Forest to the temple. Priest Thadious offers Medicinal Purposes without requiring level3 to accept it.
4. Return to the forest, enter the herb glade, collect two or three samples, then deliver them to Thadious. Combat must end before interaction; the campfire restores resources. The journal should show the correct partial delivery count. The reward requires all six samples and level3; there is no need to finish it for this test.
5. Close the game after saving, relaunch and Continue. The delivered count should persist and collected sample locations should stay empty. Report any change or duplication.

Report build version, Windows version, character/difficulty, the failing step, expected vs actual behavior and whether it repeats. A screenshot or copy of the test save is useful if available. Do not send passwords/account credentials. Uninstall/update save preservation is another useful later test, but is not necessary for this first smoke test.

Status: pending user execution on real Windows. Passing this smoke test does not by itself complete final release validation.
