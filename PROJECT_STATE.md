# FieldKit Inventory 1.0.8 | Midnight

1.0.8 packaged for VISE 1.0.0. Live verification pending. Original 1.0.7 preserved.

# FieldKit Inventory 1.0.6 | Finance

Finance integrated after Shop. Test BUCK ME settlement and character switching in game before relying on a portfolio.

# FieldKit Inventory 1.0.5 | Shelter guards

In free roam press F4, then M to create a shelter if you have none. Stand inside, face the intended direction and press O to cycle Police, Military / tactical and Civilian. Press L and step two meters away within 18 seconds. U cancels the pending order or dismisses the last guard. Removing a shelter releases its guards. Exit with F4.

Free, session-only posts (24 total) use tracked models and native loadouts. Some may be unarmed. They stay at their posts and target nearby Outbreak infected within 25 m. They do not follow you. Dismissal releases the NPC to the game. Character resets and unload clear posts. Model availability, live targeting and physical containment require in-game verification. A pending engine spawn may outlive an unload.

# FieldKit Inventory 1.0.4 | Wild Rifts and Build Mode

Enable Outbreak and Fracture Hunts in F6, then explore outdoors in free roam with Backpack and Weapons enabled. Automatic outdoor sites uses nearby navigation data across the map. Follow the active marker or HUD. A banner appears 30 m before activation, normally at 95 m. Enter 65 m to begin. Completion shows actual weapon count, Blessings, mission bonus XP and duration after reward confirmation. Combat XP remains on the usual HUD. Bonus XP defaults off. Turn on Bonus XP under Rewards to earn a hunt bonus. Difficulty banners are in Fractured > Interface. Manual sites remain optional. A hunt needs valid streamed terrain and available reward storage.

Session-only modular prop placement and Outbreak shelters added. See player guide. Live testing pending.

# FieldKit Inventory 1.0.3

Retained 1.0.2 build and installer. User confirmed package discovery, and VISE log showed Outbreak relationship registration native fault. Source-level cause confirmed: null writable output argument. Corrected documented buf call and readback gate; no feature removal. Save keys unchanged. 1.0.3 tests pass offline; next check is actual Outbreak initialization and continued game stability.

# FieldKit Inventory 1.0.2

Working source FieldKit_1.0.2, based on retained 1.0.1 source and prior ZIP. Latest issue confirmed in live log: both VISE Core and Luau rejected the 518-file package against the 256-file limit. Corrected package is 65 files; assets and plugin binaries preserved. 516 exact legacy removal candidates, including all 453 previous private images. Save keys and schema unchanged. Actual Windows/load confirmation pending. Next check: log package scan active and FieldKit 1.0.2 loaded.

# FieldKit Inventory 1.0.1

Baseline FieldKit_1.0 and installer retained. Latest source FieldKit_1.0.1; package payload built using tools/build_vise_package.py. VISE 1.0.0 target, previous save formats and storage identifiers unchanged. 1.0.0 runner and SDK supplied locally. No original plugin binary was rebuilt; all five preserved. User guide contains updated installation and testing instructions. Actual Windows and in-game validation still required. See TESTS and KNOWN_ISSUES.

# FieldKit Inventory 1.0

Baseline copy and installer 0.9.9r preserved outside the new release. Updated source FieldKit_1.0, complete new archive, VISE 0.9.9 and Vodka 0.9.2 target unchanged. Prior feature code retained except needed settings, corpse/loot, entity and progression integrations. Older saves initialize missing Fractured fields; back up before install, use the pre-update save when reverting. 31 unified groups passed. Live GTA/Windows unavailable. Next steps: verify native HP, exact boss loot, profile lock, partner reaction and selected stock location in gameplay. See user guide and known issues.

# FieldKit Inventory 0.9.9r

Based on 0.9.9q. No story schema changes. Updates use the existing settings_v1 object. Personal package contains the user MP3. NoMusic omits that file.

# FieldKit Inventory 0.9.9q

Baseline 0.9.9p. The previous installer remains unchanged. Back up before updating. Earlier releases cannot read new Angelic records.

# FieldKit Inventory 0.9.9p

Baseline 0.9.9o. Target Vodka 0.9.2 with VISE 0.9.9 Windows x64. No plugin rebuild or installation path changes. Preserve the baseline installer and a pre-update story save plus scripts/.data for rollback. Read ARCHITECTURE.md, KNOWN_ISSUES.md and TESTS.md before changing transaction code. Keep the watched main script under 262144 bytes. Next verification needs live gameplay with loot diagnostics enabled and the resulting vise.log.
