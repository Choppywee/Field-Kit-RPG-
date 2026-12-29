# 2.1.0 Korean localization validation

214 portable PASS records; 1,845 Korean lookup entries, 1,715 raster images, 655 glyphs, 9 saved IDs and installer options, 27 locale/viewport combinations in each farm and Add-ons UI fixture, 72 shared page/language combinations, 20-tab width test, exact SDK and payload manifest validation. Windows installer and live game not exercised. Full log: docs/QA_2.1.0.txt.

# 2.0.1 UI consistency validation

212 portable PASS records, including the new exact shared toggle rendering test (green ON right knob, red OFF left knob, eight locales, persisted local state, denied save, neutral recipe/action and remote acknowledgement/refusal/conflict states). All prior regressions and SDK, installer payload, locale and asset checks passed. Full log: docs/QA_2.0.1.txt. No Windows/game runtime verification.

# 2.0.0 Add-ons framework validation

Final staged 2.0.0 suite: 211 PASS records, no failed checks. Includes exact VISE Developer SDK 1.2 comparison (325 native names, three ABI structs), original portable regression coverage, eight locale entries for 43 Add-ons strings, 24 locale/viewport combinations, fallback raster/glyph coverage, manifest validation and refusal, recipe transaction and save refusal, default-off persistence, explicit confirmations, controller input, cooperative protocol matching, adapter refusal/replay, and bounded discovery. Setup and installer PowerShell plus all five ASI binaries are byte-for-byte identical to 1.9.0. 113 watched package files / 133 with all optional tracks against the 256-file limit; largest Luau source 261882 bytes under 262144. The 211 records are from the staged portable suite; the installer/native comparison is recorded separately. Full log: docs/QA_2.0.0.txt. Windows installer and actual game/runner behavior remain unverified.

# 1.9.0 farm validation

Baseline 1.8.3 portable QA: 203 PASS records. Final staged 1.9.0: 206 PASS records, no failed checks. New coverage includes 72 farm slots, crop/livestock state, manual care, irrigation, feed, breeding, auto harvest, stash capacity, worker limits and deployments, save compatibility and malformed records, actual keyboard/controller input, wallet/BUCK ME payments, refused-save refunds, confirmation cancellation, free-roam timing, eight locales across 24 viewport/language combinations, 26 original sprites, 79 farm localization entries, dynamic placeholders and bitmap glyph fallback. The existing menu, equipment, bank, settlement, native-source, installer and package-budget tests all passed. Existing installer/native binaries match 1.8.3 byte-for-byte. Full log: docs/QA_1.9.0.txt. Exact SDK comparison was not rerun because no SDK archive was supplied; Windows installer/game runtime are unverified.

# 1.8.3 validation

Baseline 1.8.2: 201 PASS records. Final staged suite: 204 PASS records, no failures. Tested actual menu keyboard/controller purchases, wallet and BUCK ME selection, exact rollback on rejected save, no fallback with insufficient funds, quote cancellation, cache use, deployed settler rejection, training confirmation, persisted armed flag, attack/defense effects, and all eight language templates and action tile width limits. Installer manifest and VISE SDK profile passed. No live game or Windows installer execution was available.

# 1.8.2 validation

Baseline 1.8.1: 198 PASS records. Final staged portable suite: 201 PASS records, no failed checks. Verified the SDK relationship-group names and exact LIKE enum; simulated police/military recruitment, refusal without debiting, recovery after hostile group resets, original wanted state, HUD toggle persistence and karma preservation. The prior syntax error in the new presentation module and an incorrect test expectation about PNG mode were corrected and rerun. All eight languages, updated glyphs, 58 original settlement/party assets, package structure and file hashes passed. Windows installer execution and in-game behavior are not verified.

# 1.8.1 localization regression

Baseline 1.8.0: 195 PASS records. Tests now cover all 219 locale rows, matching parameter sets, 1,533 translated entries, 980 new image dimensions, actual bundled glyph coverage, preference persistence, translated width, runtime template substitution, simulated glyph rendering when native images fail, and 56 page/language render combinations. An initial standalone test-harness import omission for the added locale module was corrected; no gameplay failure was observed. See docs/QA_1.8.1.txt. Windows and actual in-game verification remain pending.

# 1.8.0 regression

Baseline: 1.7.8 packaged QA log (188 PASS). New scenarios: ATM success and compensating rollback, reserved receipts, daily FX, 40-site faction campaign, resident growth/return, migration and invalid rows, stash supply/ammo/unique gun transfers, companion scoped protection and long descent detection/flag restoration. Final staged suite: 195 PASS records, exit 0 (docs/QA_1.8.0.txt), including the VISE 1.2 SDK names and selected ABI audit. A targeted bank arithmetic issue and an outdated test version assertion were corrected before final QA. Windows setup and actual game sessions are not verified.

# 1.7.8 additional validation

Every Boolean Control Center switch is rendered in both states with simulated colors and knob geometry. Actions and unavailable switches remain neutral. Final staged suite: 188 PASS records, exit 0; see docs/QA_1.7.8.txt. VISE 1.2 SDK audit passed. Initial standalone test preloader dependency was corrected and full suite rerun.

# 1.7.7 additional validation

Portable tests cover paid refill across all three screens, account selection, refused purchase/save, full tank, automated reservation pause, ten-battery limit, charge, corruption checks, battery batch/crafting/mining, payout at empty charge, locale bitmap fallback, and clear-all bind persistence. Final staged suite: 187 PASS records, exit 0. See docs/QA_1.7.7.txt. No in-game or Windows setup verification.

# 1.7.6 additional validation

Baseline 1.7.5: 180 PASS records. Final 1.7.6: 181 PASS records (docs/QA_1.7.6.txt), all portable checks exit 0. Independent health and Focus state tests, split-cap correction/refusal/rollback, directional keyboard/D-pad and card geometry, controller context paid refill, exact wallet price, grace and downstream existing production. Initial Lua 5.3 harness rejection of a new continue conversion was corrected via ordinary conditional; all final tests passed. SDK audit covers names and selected ABI structs, not live runner acceptance.

# 1.7.5 additional validation
Final portable suite: 180 PASS output records, exit 0. See docs/QA_1.7.5.txt. Initial failures were corrected test fixtures for additional map artwork, floating-point calibration equality, missing mock implant tables and character selection. No live game or Windows test.

Run tests/run_qa.py with the supplied VISE 1.2 SDK. Added character critical formula, readback/refusal/protected state, ordinary repeated jump, flight ownership/collision/teardown and intelligence model/faction/calibration tests. No live GTA gameplay or Windows installer execution available.

## 1.6.0 faction warfare

Run `python tests/run_qa.py --sdk <VISE SDK ZIP>` on the staged artifact. Expanded factions standalone test covers both independent ledgers, ten symmetric pairs, immutable enemies, contested sectors, casualties and deduplication, peace exhaustion, truce, alliance, persistence, fail-closed corrupt data and write refusal. Existing Outbreak host cases now also exercise former-rival retargeting after ceasefire. Unified UI traversal includes new Codex section, and the localization pass verifies glyph coverage. See docs/TEST_REPORT_1.6.0.txt for actual QA output. No in-game or Windows execution.

## 1.5.10 installer validation

Run python tests/runner_discovery_static_test.py for source-level pattern checks. On Windows run tests/runner_discovery_windows_test.ps1 for actual isolated multi-runner discovery, config hints, deduplication, selection, Linux exclusion and process-name checks; tests/installer_windows_test.ps1 covers install/update/uninstall/rollback-related safeguards. Windows execution is not available on the build host.

# 1.5.9 release QA

Baseline: 131 packaged simulated groups. New cases reproduce partial legacy key conflicts, all-disabled access, invalid UTF-8 scalars, font refusal, legal high-capacity save and reserved ammo completion, and 356 malformed/truncated save cases. Header regression now exercises eight locales. Use tests/run_qa.py --sdk <VISE SDK ZIP> on the staged artifact; results and limits are recorded in docs/TEST_REPORT_1.5.9.txt. The C tests compile source and execute mocks/parser only; no Windows or game execution.

# 1.5.8 validation

Baseline 1.5.7: 127 passing packaged simulated groups. Updated: 131 passing groups including default I in real script host, B/Shift migration, conflicts, post-update remapping, controller and locale preservation, translated dynamic labels, raster and font selection. Static localization test: 1,217 raster dimensions, 1,370 font characters, every non-ASCII Chinese/Russian phrase character, installer BOM and language IDs. Run tests/run_packaged_tests.py and tests/localization158_test.py; no real game or Windows execution.
Traditional locale tests verify 674 regional phrase keys, regional font and 669 raster labels per variant, separate saved IDs and language selector input. Static setup tests include zh-Hans / zh-Hant-TW / zh-Hant-HK and UTF-8 BOM.


# 1.5.7 validation

Baseline: 1.5.6, 124 packaged simulation groups. Targeted simulated bodycam pose, angles, mount, obstruction, profile routing and saved-remapping checks plus full packaged regression and SDK audit. Actual game rendering and Windows installer execution are not verified here.

# 1.5.6 validation

Baseline 1.5.5: 123 packaged simulation checks. Updated: 124 passing packaged checks plus direct talent tests covering all 381 definitions/icons, 64 enabled talents and rendering of categories, rank states, filters, searches, pages, prerequisite reasons, confirmations and unchanged ledger data. Actual mock-host draw capture rendered and visually inspected. No live game or Windows installer execution. See docs/TEST_REPORT_1.5.6.txt.

# 1.5.5 validation

Baseline 1.5.4: 122 packaged simulation groups. Added mock-host phone input isolation checks (idle, closed UI, deliberate UI lock, conflicting wheel/shortcuts, native phone ownership, flight safety list, placement). See docs/TEST_REPORT_1.5.5.txt.

# 1.5.4 validation

1.5.3 baseline: 118 passing packaged simulation groups. Updated regressions cover tank transfer/capacity/save refusal, old jobs, map lighting and selector, actual mock-host vendor/fuel/production UI, vendor back, Medical four-way/region selection and payment safety. See docs/TEST_REPORT_1.5.4.txt for exact results.

# 1.5.3 validation

118 packaged Lua/Luau-simulation groups passed, including all 111 baseline groups, Bodycam camera ownership, controllers, and targeted 28-facility/84-level/recipe, expedition cash/weapon receipt, vendor and reputation regressions. Full test log and SDK/installer verification results are in docs/TEST_REPORT_1.5.3.txt. This is simulated/source validation, not actual Windows or in-game execution.

# 1.4.6 validation

- 1.4.5 baseline: 106 passing simulated groups. Updated: 111 passing groups via packaged regression harness, including native weather list/fallback, no fake fullscreen layer, NPC damage/death/reanimation guards, ped-pool pressure, local-radio priority, and protected-story selection viewport. Existing regressions remain passing.
- Six native C harnesses compiled against the supplied 1.2 SDK header and passed (view test only parses the menu row; Windows pipe functions not linked or invoked). ABI structure and canonical-native name checks pass via tests/audit_vise_sdk.py. No Windows/in-game testing.
- Installer manifest, package budget and archive tested separately.

# 1.4.5 validation

- Baseline 1.4: 102 passing packaged test groups. 1.4.5: 106 passing groups, including radiation hazard/filter/save/refusal/ownership, actual simulated Shop mask purchase and loadout equip, medical on-foot mission treatment and paid confirmation, and six-locale header fitting.
- Full shipped mock-native regression suite: `python tests/run_packaged_tests.py`. Native gameplay, Windows installer execution and actual VISE font/render/music behavior are not tested here.
- The installer payload and package-count test scripts verify generated manifest hashes, package files, clean install/update path projection and no soundtrack MP3.

# 1.4 validation

Baseline: 99 groups. Final 102 simulated regression groups (python tests/run_packaged_tests.py), including all ten objective state transitions, actual backpack delivery/consumption, verified cash readback, five-active cap, save refusal, uncertain credit lock, existing save loads and actual controller menu dispatch to BUCK ME credit after reload. Existing Outbreak integration checks confirm once-only death callback alongside faction logic. Existing UI tab/navigation and native pause ABI tests updated solely for new tab and excluded settings. No actual game or Windows installer verification. Portable installer manifest, package budget and ZIP integrity checks accompany delivery.

# 1.3.2 validation

Baseline 96 packaged simulated regression groups passed; final 99 passed (tests/story_ui_host_cases.luau). Cases cover keyboard, F6, shoulder chords, held-input debounce, all enabled main tabs, safe settings browsing, no equip/payment/control suppression/spawn, cutscene in a vehicle/falling, close and normal reopen, and existing live-mission opt-in. Existing medical grid, paid Heal All, implants, loot, quests and other regression tests retained. Installer manifest and VISE package-budget checks passed. Game/Windows verification pending.

# 1.3.1 validation

94 baseline regression groups passed. Final 96 simulated VISE regression groups passed, including always-visible pink paid recovery in both expanded trauma modes, all sixteen actions rendered, selected-region care and supply preservation on invalid targets, actual timed effects, treatment transactions and paid shortcut/confirmation. Run python tests/run_packaged_tests.py and the existing manifest and package budget validators. Windows/game rendering and controller testing remain pending.

# 1.3 validation

Baseline: 88 packaged regression groups passed. Final: 94 groups passed via python tests/run_packaged_tests.py (Lua 5.3 VISE simulation). Added tests exercise verified weapon delivery/refunds, medical treatment and recovery, all 40 implants through level 1000, tier exclusivity, UI and Shop confirmation, shared effect integration, persistence and restart. Tests verify settings and existing features in mock host only. python tests/verify_installer_payload.py and python tests/package_budget_regression.py passed: 6,459 payload files, 87 private package files (107 including optional local tracks), 516 exact legacy paths, 6,372 shared artwork files. New artwork generated from original procedural designs. No in-game, Windows installer or new SDK strict validator execution claimed.

# FieldKit Inventory 1.1.1 — Building stability update

The user reported a native game crash on navigating to Building after updating both FieldKit and VISE to 1.1. The supplied log confirms successful FieldKit 1.1 initialization, saved data reads, and active Outbreak (100% target) including Street Thrash spawns. It ends without an exception or stack trace. The precise crash cause remains unverified.

- Building entry no longer automatically snapshots the live object pool or probes candidate models. The construction page displays cached data and validates a candidate on explicit selection.
- T / left stick click requests one nearby-object discovery using VISE's guarded nearest-object API. Explicit discovery validates live entity existence and object type before obtaining its model. Invalid results leave the menu usable. Rescan is throttled. Move to another prop and rescan or use Free build / J (controller X) to sample a standalone object directly.
- A model validity check precedes the object-type native for uncached candidate hashes. No bulk snapshot is used by Building. Live preview placement, walking, bases, guards, blueprints, persistence and all other FieldKit features are preserved.
- Added session log markers for opening Building and explicit model discovery. If a native crash recurs, send the complete vise.log, runner crash report and the last action taken.

Compatibility checks used the supplied VISE Developer SDK 1.1.0. Its C ABI 1.10 and game-native profile are unchanged from SDK 1.0.1. This package keeps the existing ABI, identifiers, save formats and six native plugin binaries. All six native mock tests compiled against the new header and passed. 72 simulated regression groups passed, including Building navigation without object pool access, stale object rejection, and explicit discovery. A separate 120-cycle simulated menu open/close test exercised image API refusal/error on the previous 1.1 build. All 55 scripts passed strict validation with the 1.1.0 native profile using the 1.0.1 runner validator. Installer payload and package budget verified. No Windows game runtime or 1.1.0 runner executable was supplied, so native crash resolution requires in-game retest.

Extract the ZIP, close GTA VI and VISE, back up saves and scripts/.data, and run FieldKit_Setup.bat. Select Update and retain your language preference. Open Building before pressing T/LS. No game data reset is required. Previous artwork and translation limitations remain unchanged.

## Earlier release notes

# FieldKit Inventory 1.1 • Personal preview

Close the game, back up your VISE data, extract all files and run FieldKit_Setup.bat. Select Update and press Enter at the language prompt to keep your preference.

Select a piece in Building and start placement. Walk with WASD or the left stick while aiming the preview. The menu itself still blocks movement. Combat, sprint and vehicle entry stay blocked during placement. Duplicate last defaults to H or RB + left stick click. Old build bindings on WASD move to free keys. Check F6 bindings if you customized them.

71 simulated test groups and 55 static script checks passed. Installer payload and budget checks passed. Windows installation and live gameplay remain unverified. Previous translation and artwork limitations still apply.

## Earlier release notes

# FieldKit Inventory 1.0.9e • Personal preview

Extract the full ZIP. Close the game, back up your VISE data and run FieldKit_Setup.bat. Choose Install or Update. Enter 1 English, 2 简体中文, 3 Deutsch, 4 Español or 5 Français. Enter alone preserves the current preference or starts in English. The choice applies once on launch. Change it later in F6 → Language. For scripted setup use -Language en, zh-CN, de, es, fr or keep. Unattended setup defaults to keep.

Key folder and confirmation prompts follow the selected language. Technical messages and portions of the game interface remain in English. Manual file copying skips the language prompt. Prior artwork restrictions still apply.

70 simulated groups passed, including the five language choices and persistence. 55 scripts passed static validation. Payload and package budget checks passed. Windows setup, font rendering and in-game behavior remain unverified.

## Previous release notes

# FieldKit Inventory 1.0.9d • Personal preview


69 simulated groups passed. Installer manifest, package budget regression and VISE static validator passed (54 scripts using normalized import paths in a temporary copy). See docs/Simulation.txt. No live game, controller, rendering, Windows installer execution or performance verification. Test on a backup save before relying on storage or trading.


---

# FieldKit Inventory 1.0.9c — Wall and fence grip

In free roam, stand close and aim the camera straight at a wall or fence. Hold J, Xbox RB + X or PlayStation R1 + Square. Use W/S or left stick forward/back to climb or descend. Center the stick or release movement to hold. Release grip to drop. Keep pushing forward at the top to move onto a roof or over a narrow fence. Check the far side first. Landing safety is not guaranteed.

Remap Wall / fence grip (hold) in FieldKit controls. An existing conflicting game shortcut takes priority on upgrade. No equipment is required. This uses collision probes and velocity, without a new animation or teleport. Mesh gaps, overhangs, native climbing and unsupported collision geometry can interrupt grip. No player save schema changes.

Simulation checks ascent, holding, descent, clear and blocked ledges, loss of contact and ragdoll. Live controls, wall detection, ledge clearance and landing need game testing. Earlier release notes follow.

# 1.0.9 preview

Run python tests/run_packaged_tests.py with Python 3 and texlua. The shim converts Luau syntax in a temporary tree. The integrated cases at the end of gear_host_cases.luau exercise 60 items, named gear, settings, camera and blueprint rollback. See docs/Simulation.txt for console output. VISE static validation used normalized temporary require paths. Verify installer hashes with tests/verify_installer_payload.py and package counts with tests/package_budget_regression.py.

Live acceptance still required. Use a copy of a story save. Verify the installer, select each device, place and move objects, test collidable gates from both sides, store and withdraw supplies after a full restart and switch characters. Check markers, nearby pickup, active hunt rewards and each preset under sustained load. Verify weapon and armor stats after effect expiry. Test stock camera first and reset F9 after each vehicle, scope or cutscene transition. Restore both backups before testing rollback.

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


## 1.1.2
74 PASS groups in the complete packaged Lua simulation; strict native/script validation 55 scripts, zero errors/warnings; no actual game or Windows setup execution.

Six native C fixtures passed (audio, locker, music, pause, progress, camera pipe parser). Audio fixture must run from package root; camera parser linked with unused Windows I/O sections excluded. The first direct root invocation and unpruned Windows import link failed as environment/fixture issues, not game failures.

## 1.1.3
Baseline 1.1.2: 74 PASS groups plus installer payload validation. Updated 1.1.3: 75 PASS simulation groups including exact narrative reconstruction from wrapped rows, every row reachable, all nine chapters and epilogue, bounded scroll, chapter jump, held-scroll repeat, default first section, old Codex page navigation and all 951 talent details; payload verification passed for 6273 files. No native API changes. No actual in-game or Windows install test. Story text is in English.

### 1.1.6 — Verified in the packaged mock host
`python tests/run_packaged_tests.py`: 77 PASS lines, including previous
regressions, native pause ABI width, one-time card death callback, catalog
uniqueness, tier counts, deterministic odds, disabled drop/collection,
shared persistence, failed-save protection, duplicate count, corrupted data
protection, Codex navigation, hidden/revealed artwork, coordinate tuple,
marker projection and proximity collection. Lua 5.3 simulation via the
existing mechanical Luau converter; not an actual runner execution.
`python tests/verify_installer_payload.py`: passed; 6,374 hashed paths,
6,294 shared art assets, 80 total package files, 516 exact legacy paths.
No Windows or actual game runtime validation; six existing native plugin
binaries are unchanged.

### 1.1.7
Packaged test suite: 79 PASS lines. Includes the existing 1.1.6 regression
suite, artifact registry/odds/ownership/rollback/save tests, one-time death
callback, native mock movement rate 1.45 and removal, actual progression
XP factor, carry increase, regen and kill healing, persisted critical-heal
cooldown, locked/revealed UI. All new artifact module native symbol names
were checked against the supplied VISE 1.1.0 SDK native profile; signatures
are reused from existing code. Not actual in-game or Windows installer
execution; several runtime effects remain to be verified (KNOWN_ISSUES.md).


### 1.1.8
- Baseline: 79 passing packaged simulation groups on 1.1.7.
- Updated: 81 passing groups; actual unified renderer across 14 tabs and 42 viewport/page combinations; existing native pause schema and all old gameplay tests maintained. Added standalone faction ledger tests and a focused Outbreak native-mock integration test (safe classification, hostile targeting, rival targeting, party/guard threat, disabled cleanup, confirmed death and repeat prevention).
- Faction module cases verify six definitions, symmetric enemy matrix, permanent infected hostility, weighted stable affiliation, per-faction witness deduplication, refused writes, character isolation, sustained control capture and infected takeover, corrupt ledger protection.
- Installer verification checks the unchanged native binaries, version, manifest paths/hashes, package count and file sizes. Actual Windows install/runtime tests not executed in this environment.
- The five modified/new Luau scripts pass strict SDK-profile validation (0 errors/warnings). Full-source strict validation found two existing sandbox errors (`os.time` references in the 1.1.7 artifact emergency-recovery path); the unchanged baseline has the same diagnostics. The faction release adds no new diagnostics. Historical package-budget fixture updated for current 82 files (102 with 20 optional tracks), preserving unknown user files and the previous 518-file rejection case.


### 1.1.9
- Baseline 1.1.8: 81 packaged simulation groups passed.
- 83 packaged groups passed after repair, including actual main-script mock integration and a standalone sandbox test with the OS library absent. Covers both recovery thresholds, persisted absolute cooldown deadlines, character isolation, swapping/reloading, expiry, existing legacy deadline, absent/invalid/refusing clock, storage refusal, native refusal, readback, rollback/ambiguous outcome, dead/disabled guards and Last Stand timing.
- Strict VISE 1.0.1 validator with VISE 1.1.0 SDK native profile: all 59 scripts, 0 errors, 0 warnings (normalized package-local import names only for the offline validator). The two previously reported artifact sandbox errors are eliminated.
- Actual live game and Windows installer execution have not been performed.

### 1.2.0
- Baseline 1.1.9: packaged suite passed before edits (83 PASS groups).
- Updated suite: 86 PASS groups, including 15-tab keyboard/controller and 45 page/viewport combinations, medical random injury, light/heavy bleed, fractures, simulated lost limbs, first-aid/tourniquet/bandage/splint transactions, missing-tourniquet migration, persisted records, injury HUD off by default and live statuses, garage registration/trackers/pricing/refusal, model/plate rebind, marker cleanup/last known and save reload.
- Strict VISE 1.1 SDK-profile validation: 60 Luau files, zero errors/warnings. Main source within 262,144-byte cap. Installer manifest and archive tested, package file count 83 (103 with optional track budget).
- Automated Lua53 compatibility simulation and static native profile checks only; Windows installer execution and actual game verification were not available. Native dismemberment and native ownership persistence are explicitly not claimed.

### 1.2.1
Baseline 1.2.0: 86 PASS groups. Updated: 88 PASS groups including all 50 ranks, costs, drop classes, pickup, refused commits, save compatibility, corrupt-rank rejection, artifact composition, fracture resistance, actual host UI controller routing and purchase, active modifier, boss drop hook and reload. Sixteen main tab renderers, 48 viewport/page combinations. Lua 5.3 compatibility simulation; not live game or native SDK runtime verification.

Installer manifest hashes and sizes, shared artwork count, package budget (84 files; 104 with optional tracks), archive CRC and version verified.

## 1.7.0 focused regressions
Packaged simulated tests cover cardiac rank-spend health retention and genuine damage, all 37 crafting recipe inputs/outputs, blueprint persistence, reserved fuel, paused mining, exactly-once confirmed Buck Me deposits, gear ID uniqueness, per-character jewelry/set thresholds, fall-phase state, single-opener configuration, and eight-language tab fit. Run tests/run_qa.py on the final staged build; actual in-game checks are listed in FIELDKIT_1.7.0_GUIDE.md.

Final staged 1.7.0 run: portable QA passed (packaged simulated host, standalone cases, Lua 5.3 compatibility compilation, six native C unit tests, all shared PNGs, VISE 1.2 SDK name/ABI audit, payload hashes, old rejected-package budget regression, eight-language Unicode fonts and runner discovery static validation). Windows PowerShell installer execution and actual GTA/VISE gameplay are not tested. Historic path-count tests were updated to account for nine additional shared icons and the industry module; their original integrity and budget checks remain intact.

## 1.7.1 — Native pause entry retirement

Full packaged portable QA passed with the VISE 1.2 SDK: no obsolete native pause callbacks, snapshot or heartbeat, modern Settings opens via the existing shortcut, payment changes persist through the actual Settings page, controller remaps and queued-equip cancellation remain functional. The remaining five native plugins are unchanged and pass PE/export checks. Manifest contains the exact obsolete packaged and flat ASI paths; modeled install/update removes them without touching saves or other mods. Windows fixture now also checks removal of the old packaged ASI. Windows installer execution and live GTA/VISE verification were not performed.

## 1.7.2 — GPU rack and station management

Full portable QA passed against the VISE 1.2 SDK. All eleven new GPU offers tested through the actual simulated Wrench Shop UI, with exact payment and inventory delivery; model-specific install/removal, previous generic GPU active-cycle migration, typed rack save/reload, cap, corrupted duplicate ledger rejection, insufficient fuel, refused save, exact multi-canister reservation, confirmed Buck Me payout and restart deduplication. All 28 station tables use existing facility state; filtered recipe/queue rows, direct controller workshop entry, visible Bitcoin management/batch actions, dashboard fuel transfer, and Q/E return tested. Existing 37 recipes and all other portable regression groups passed. No Windows install or live game verification performed.

## 1.7.3 — Power Grid
Packaged host tests cover 62,025 W maximum draw, rating tiers, category and facility totals, paused/completed work, power-off behavior, rejected reservations, session isolation, bounded history, and actual UI route. See docs/TEST_REPORT_1.7.3.txt for final QA.

## 1.7.4 — Paid generator refill
Packaged host exercises all three UI entry points, wallet isolation, insufficient funds, commit refusal/refund, exact cost and tank delivery, full tank, quote changes, backpack preservation and production. See docs/TEST_REPORT_1.7.4.txt.

2.1.1: farm stock model and actual packaged host tests in `tests/colony_host_cases.luau` cover migration, validated stock record, exact cost, stock-first consumption, growth bonuses, bounded orders, independent account, refund on refused save, keyboard/controller, persistence and 27 localized viewports. Full portable release suite required; live game is not simulated certification.
