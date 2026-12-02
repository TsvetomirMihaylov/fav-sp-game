# Source acquisition record

## Acquired target: 3.5.15 English Version 8e

The user supplied `/home/vibehacker/Downloads/TKoK_Eastern-3515-8e.w3x` on 2026-12-01 after automated downloads were blocked. The project copy is `maps/TKoK_Eastern-3515-8e.w3x`.

- Size: **22,429,766 bytes**.
- SHA-256: `0965a1268c7559693ea6e5a4fe069d0389f74b1b297f2dfec9948f4c6e01d20a`.
- Embedded `war3map.w3i` title: `TKoK - Eastern Kingdom - 3.5.15` (with color codes).
- Embedded description: `English Version 8e - 2026/09/01`; requests classic graphics. Author string: `Omega Astr`.
- StormLib 9.22 opened the map read-only. All **1,610 enumerated entries**, totaling **43,221,956 extracted bytes**, were recovered. Twelve additional standard-name probes failed; see the extraction manifest.
- The map hash and all 1,610 extracted file hashes were reverified on 2026-12-02. Local output: `extracted/<sha256>/manifest.json` and `analysis/verification.json`.
- `war3map.j`: 191,441 lines; `war3map.w3i`: header format 25. The main analyzer reads only its header strings, not the complete map-info structure.

This verifies the supplied file's embedded identity and extraction integrity. It does not authenticate the publisher or prove playability.

### Earlier automated download attempts

- Listing: <https://wc3maps.com/map/453370>
- Download endpoint: <https://wc3maps.com/api/download/453370>
- Storage URL returned by that endpoint: <https://storagebox.wc3maps.com/453370/TKoK_Eastern-3515-8e.w3x>
- Result: HTTP 403, Cloudflare HTML browser-check response, not map bytes. Retrying with a browser-compatible HTTP client did not resolve it. No browser is connected to this session.
- Alternative-source searches did not locate another verified 8e download.
- Historical result: not acquired by automation. Superseded by the user-supplied file above.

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

**This is an older reference, not a replacement for 8e.** No mechanics from this file may be labeled verified for 8e without comparison against the target. The current specification uses the acquired 8e file.

The reference was useful for testing MPQ access. Target acquisition is now resolved; further analysis uses the fingerprinted 8e file above.
