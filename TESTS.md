# FieldKit Inventory 1.0.8 | Midnight

python tests/run_packaged_tests.py passed with 51 distinct PASS messages (two baseline checks repeated). Includes simulated purchase rejection, storage rollback, duplicate order protection, per-character isolation, weapon rename, menu navigation, native vision state, fallback tint and six-zone recovery after depletion. VISE strict static validation on 49 import-normalized scripts passed. No in-game validation.

# FieldKit Inventory 1.0.7 | Hunt markers

48 offline checks passed, including boss-only attachment, toggle, duplicate prevention, missing API and removal. 47 scripts passed static validation. Live game display unverified.

# FieldKit Inventory 1.0.6 | Finance

46 offline host checks reported PASS including Finance trades, partial sales, liquidation, rejected payouts, failed saves and simulated drawing. Unified navigation passed. VISE static check passed on 47 import-normalized scripts. Payload and package budget checks passed. Windows and game runtime untested.

1.0.5 packaged simulations passed including guard containment and cancellation. SDK checked 46 normalized scripts. Live Windows tests pending.

1.0.4 packaged simulation passed with 44 PASS lines and party runtime. Includes automatic navigation and approach, banner rendering calls, XP receipt, placement, undo and shelter checks. SDK strict check on 45 import-normalized scripts passed. No Windows/game testing.

# FieldKit Inventory 1.0.3

1.0.2 packaged baseline passed before changes. 1.0.3 packaged regression passed (43 PASS lines and party runtime), including initialized output-buffer signature, matching hash, refusal/false/no-write/mismatch, one request, disabled setting, preserved reversible partner flag. SDK strict validation on normalized package imports: 43 files, zero errors/warnings. Five unchanged C harnesses passed when run from the package root (an initial audio harness run from the staging root failed to find its relative WAV files, then passed without code change). Payload and budget checks passed. Actual game/Windows test unavailable.

# FieldKit Inventory 1.0.2

Live user log confirmed Core and Luau both rejected 1.0.1 for exceeding 256 files. 1.0.2 changes only packaging, installation safeguards, release identifiers and docs. Tests verify every payload hash, total package file count (65 vs old 518; 85 with all 20 music slots), exact private-art migration, protected paths and source/asset equality. Package regression models a clean install, failed-package update, optional songs and extraneous-file refusal; the Windows fixture was extended but not run. Re-run the unified packaged simulation and strict normalized SDK validation as documented in docs/TEST_REPORT_1.0.2.txt. Actual VISE/game and Windows execution remain pending.

# FieldKit Inventory 1.0.1

Baseline: 31 unified groups passed. Updated actual main and modules: 31 unified groups passed under the existing Lua 5.3 mechanical syntax conversion with simulated VISE host; includes new live ammo metadata and Garage plate/metadata cases. 12 standalone Lua test files, including tracked horde exact-result, new tracked request/pool/map suite, plus two converted extra suites passed. Five C source harnesses compiled and passed, unchanged native binaries. Strict supplied VISE 1.0.0 validator passes 43 development and normalized staged sources. Its package-import checker rejects the documented @/ prefix (48 errors only); package-local dependency resolution checked separately. See release test report. Package and archive integrity verified separately. No Windows setup, manager or actual game execution. The included installer_windows_test.ps1 is the Windows fixture, not an executed result in this environment.

# FieldKit Inventory 1.0

Baseline 0.9.9r: 26 unified simulated groups passed before edits. New build: 31 unified simulated groups passed via python tests/run_unified_tests.py --lua53 (converted temporary fixtures, not native Luau execution). New cases cover settings and presets, snapshot, mutation cap, exact five Legendary rewards, protected loot, pickup count, extraction, simulated boss death and failed save retry, cooldown, reload, XP receipts, stats reset, hostile group/partner flag restoration, and exact two-lead profile lock/opt-out/readback.
Eleven standalone test files excluding the Luau-only party_runtime_test.lua passed via texlua. That party test is run correctly using python tests/run_extra.py --lua53; both party and response passed. Direct plain Lua invocation of Luau party source is not supported (syntax conversion required). Five C test programs passed (simulated Windows/SDK interfaces). VISE strict native/script validator: 40 scripts, zero errors and warnings. Payload manifest and ZIP checks performed separately. No actual Windows installer or game test. Use the verification checklist in FIELDKIT_USER_GUIDE.md.

# FieldKit Inventory 0.9.9r

26 unified simulated groups including F6 controls, 13 standalone Lua suites and five C test programs passed. 35 VISE scripts validated. native_music_test.c uses mock DirectShow calls. FFmpeg decoded the entire supplied MP3. Windows x64 plugin cross-compiled. Windows setup and in-game audio were not executed. Test in gameplay with radio off, radio on, a marked zone, both sources combined and a missing slot. Check that volume persists, pause resumes, and shutdown stops audio.

# FieldKit Inventory 0.9.9q

25 unified simulated groups passed with --lua53 including all 951 detail render calls, profile checks, extraction, ascension, stamina, Focus, thorns, ignition and marker cleanup. 12 standalone suites passed. VISE strict validation passed for 34 scripts. Three simulated Codex previews included. In game check both statuses, weapon switching, effects, save reload and multi-drop cleanup.

# FieldKit Inventory 0.9.9p

Unified Lua 5.3 host passed 22 groups including near-full migration, death callbacks across reload, missing pages and refused writes. VISE strict validator passed 33 scripts. No live Windows or game test.

# Verification for 0.9.9o

Before editing, 0.9.9n passed the unified simulated host. After changes, python tests/run_unified_tests.py --lua53 passed with 21 PASS groups. The host uses temporary Lua 5.3 syntax conversion and mocked game calls. Store cases cover simultaneous deaths, cached positions, probability, marker cleanup, trade protection, exact exchange, custom quantities, preset delivery, shared pools, insufficient funds, refused writes, refill-all, persistence and ascension damage. UI navigation cases follow the new ten-tab layout. docs/store-preview.png and docs/ascend-preview.png are mock draw traces.

VISE 0.9.9 validate-luau-scripts.py --strict --check scripts passed for 33 scripts. Ten texlua standalone suites passed (additions, arcade_elites, aviation, horde, loading, party_store, pet_protection, spawn_point, talent, unified_screen). python tests/run_extra.py passed the party runtime and emergency response fixtures. All four tests/native_*_test.c programs compiled with gcc -Inative/include and passed on Linux. Shipped plugins and assets match 0.9.9n.

Historical mock_host.luau outside the unified harness exceeded the Lua 5.3 local limit. With its scenarios scoped separately, both versions stopped at the same historical stored-weapon visibility assertion. Current unified locker tests passed. Reproduce with the original Luau CLI and a current locker log to investigate. No native Luau compilation, Windows PowerShell install, gameplay or FPS measurement was performed. Portable installer checks use python tests/verify_installer_payload.py and unzip -t.
