# Source acquisition record

## Requested target: 3.5.15 English Version 8e

- Listing: <https://wc3maps.com/map/453370>
- Download endpoint: <https://wc3maps.com/api/download/453370>
- Storage URL returned by that endpoint: <https://storagebox.wc3maps.com/453370/TKoK_Eastern-3515-8e.w3x>
- Result: HTTP 403, Cloudflare HTML browser-check response, not map bytes. Retrying with a browser-compatible HTTP client did not resolve it. No browser is connected to this session.
- Alternative-source searches did not locate another verified 8e download.
- Status: **not acquired**. No target SHA-256 or embedded-version confirmation is available.

## Downloaded reference: 3.5.15 English Version 8

- Source page: <https://tkokrpg.com/downloads/>
- Stable download link: <https://tkokrpg.com/download/36452/>
- The link redirected to MediaFire and delivered an actual Warcraft map.
- Local file: `maps/reference/TKoK_Eastern-3515-8.w3x` (ignored by Git).
- Size: **22,402,405 bytes**.
- SHA-256: `86fe8955e06ee585abdeaba0ab530520f1f61c17f4cf24f08088cf5699ab0ebf`.
- Verified metadata: `war3map.w3i` contains `English Version 8 - 2023/07/14` and the map title `TKoK - Eastern Kingdom - 3.5.15`.
- Read using StormLib 9.22, Ubuntu package `9.22-1build1`, with `MPQ_OPEN_READ_ONLY`.
- Recovered `war3map.w3i` (915 bytes) and `war3map.j` (5,815,792 bytes) under `extracted/<sha256>/raw/`. `war3map.wts` was not accessible by that name; no conclusion about missing localization or extraction completeness follows.
- The script has not been analyzed for gameplay. Archive opening and member reads do not verify playability.

**This is an older reference, not a replacement for 8e.** No mechanics from this file may be labeled verified for 8e without comparison against the target. The target specification remains unpopulated.

The reference download establishes that file acquisition and MPQ reading work in this environment; the remaining blocker is access to the exact target release.
