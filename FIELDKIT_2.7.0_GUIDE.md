# FieldKit 2.7.0 — Control Center & Ammunition Logistics (preview)

This is a full-package **development preview**, not certification that every modernization requirement is complete. Install on a backed-up test save before using a main profile.

## Install / migrate
Extract the complete ZIP and run FieldKit_Setup.bat. Choose Update/Repair for an existing install. The installer keeps the established package ID, exact file ownership and native plugins; existing user saves, addons and custom tracks are not intentionally removed. Keep a separate backup of your game saves and FieldKit data before updating. Settings keep their stored names and the prior schema is backed up as part of migration. The older launcher 0.4.0 is retained; its internal package-baseline label predates 2.7.0. The manifest, in-game settings and load log indicate the actual package release.

## Control center
Open using F6, the existing controller shortcut, Settings main tab or the existing FieldKit Lab link. Use L1/R1 for main tabs and Q/E or L2/R2 for settings categories (depending on existing binding/context). Up/down selects a row; left/right adjusts choices and sliders; Enter/A activates or toggles. Red OFF and green ON remain. The visible category list follows the selected category. Back closes the current menu using the existing bindings. Special binding, camera, Fractured, addon and construction pages remain available.

Search using the existing Search binding (default slash on keyboard) or Find Settings. Enter ASCII search terms, press Enter, select a result and confirm to jump to its category. Y/context or sort switches filters; Remove clears search. Results match IDs, English and selected-language localized labels. Arbitrary IME/Unicode text entry, dynamically generated special pages and universal mouse search are not yet supported.

Configuration Profiles has three numbered slots: select with left/right, save/apply/delete with a second confirmation. Applying or resetting backs up the current supported settings. Restore backup and restore defaults are available. Profiles cover scalar registered preferences only; they intentionally exclude inventory, character state, currency, saved world data, music zones and keybinding tables. Rename, duplicate, profile file import/export, and per-category defaults remain future work. Tabs visibility and existing module activation remain different features.

## Ammo logistics
Ammunition & Magazines groups the existing round loading, auto-load and new optional settings:
- Magazine management (default ON): enable purchases, manual loading and transfer, preserve containers if disabled. Unloading and empty container management remain recovery options.
- Round loading: preserves the existing manual loading preference.
- Limit combined carried rounds (default OFF): when enabled, FieldKit's rig refills and reserve-to-native transfers use observed same-ammo-pool counts and a usable native capacity readback; unavailable capacity refuses strict actions. This is not a native enforcement hook and it does not intercept pickups or game scripts.
- Automatic magazine refill (default OFF): refill existing compatible pouch magazines once on entering rig, from loose stored reserve, at most one save.
- Transfer rounds to native pool in the rig: move the selected amount of compatible pouch rounds through the existing native count transaction, with the pouch debit reserved before native write. Empty magazines stay in the pouch. Confirmed partial results restore the untransferred balance to loose reserve. Keep space for possible returns. Do not exit or switch protagonist during a pending transaction. Unconfirmed native writes retain the existing conservative recovery policy, rather than retrying blindly.

A native pool transfer does **not** install or switch the weapon's currently loaded native magazine. The game still controls native shots, reloads and on-hand ammunition. Strict combined rounds counts only FieldKit's live ammo pool and virtual pouches, not all loose stored reserve or native inventory. No new ammunition variant combat effects or unverified weapon capacity guesses are introduced.

## Input and mouse
Existing keyboard/controller navigation and VISE overlay mouse controls remain. Controls & Input adds Extended menu input capture (default ON). This makes additional per-frame camera, vehicle and weapon control requests through the established PAD blocker. Its action-name effectiveness is not certified in game. An additional bounded release guard limits held fire/aim after closing; it does not hold a permanent native lock. The custom cursor is listed as unavailable, not a functional switch. See docs/Mouse_Input_Research_2.7.0.md for the development probe and next gates.

## Troubleshooting
Use the existing emergency stop and close shortcuts if a game input or menu state behaves unexpectedly. Close the game before replacing files. Keep the prior 2.6.4 archive and backed-up configuration available. Do not use weapon or camera native requests marked experimental as if supported. Consult the implementation report and QA log for tested scope and remaining Windows/live game tests.
