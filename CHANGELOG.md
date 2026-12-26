# FieldKit Inventory 1.0.8 | Midnight

Midnight inventory, three-column item grid, Loadout, armor and clothing groups, weapon aliases, gear sales, native NVG request with green fallback and configurable zone restoration.

# FieldKit Inventory 1.0.7 | Hunt markers

Settings > Fractured > Interface > Native boss marker defaults on. Look for a moving red map blip on each verified hunt boss. The yellow mission marker stays at the site. Neither reinforcements nor ordinary infected receive a boss marker. Boss target indicator controls the separate overhead diamond. Native map visibility and color depend on runner support.

# FieldKit Inventory 1.0.6 | Finance

Added Finance with BUCK ME settlement, separate stock and crypto holdings, daily prices, projections, partial sales and equity liquidation.

# FieldKit Inventory 1.0.5 | Shelter guards

In free roam press F4, then M to create a shelter if you have none. Stand inside, face the intended direction and press O to cycle Police, Military / tactical and Civilian. Press L and step two meters away within 18 seconds. U cancels the pending order or dismisses the last guard. Removing a shelter releases its guards. Exit with F4.

Free, session-only posts (24 total) use tracked models and native loadouts. Some may be unarmed. They stay at their posts and target nearby Outbreak infected within 25 m. They do not follow you. Dismissal releases the NPC to the game. Character resets and unload clear posts. Model availability, live targeting and physical containment require in-game verification. A pending engine spawn may outlive an unload.

# FieldKit Inventory 1.0.4 | Wild Rifts and Build Mode

Enable Outbreak and Fracture Hunts in F6, then explore outdoors in free roam with Backpack and Weapons enabled. Automatic outdoor sites uses nearby navigation data across the map. Follow the active marker or HUD. A banner appears 30 m before activation, normally at 95 m. Enter 65 m to begin. Completion shows actual weapon count, Blessings, mission bonus XP and duration after reward confirmation. Combat XP remains on the usual HUD. Bonus XP defaults off. Turn on Bonus XP under Rewards to earn a hunt bonus. Difficulty banners are in Fractured > Interface. Manual sites remain optional. A hunt needs valid streamed terrain and available reward storage.

Session-only modular prop placement and Outbreak shelters added. See player guide. Live testing pending.

# FieldKit Inventory 1.0.3 — Outbreak native crash-safety

- Confirmed live VISE 1.0.0 error: PED::ADD_RELATIONSHIP_GROUP attempted to write to address zero when Outbreak initialized. Replace the NULL output argument with a writable u32 buffer as documented by VISE SDK. Accept only a matching returned group hash. No unsafe retries or relationship changes when registration fails.
- Existing enemy and companion settings, explicit combat, profile protection, all other gameplay features, save/config data, soundtrack player (no included MP3), five native plugins and 65-file package layout preserved.
- Modmee hitch logged separately; the launcher crash stack has a different offset. Actual in-game crash resolution requires verification.

# FieldKit Inventory 1.0.2 — package detection repair

- Confirmed from user VISE 1.0.0 log: package rejected by both Core and Luau because total file count exceeded 256.
- Move all 453 private artwork files out of the package into their original shared asset paths; preserve all 5,474 images and 5 native plugins byte for byte. 518 files reduced to 65 (85 with all 20 track slots).
- Exact legacy migration removes old private images; setup checks projected and installed total and refuses unknown extras rather than deleting them.
- All 1.0.1 functionality, package ID, script identity and save/config schema unchanged. No music redistributed. No gameplay code changes except release strings.
- Corrected validation checks total package files, not per-category counts. Actual game and Windows setup execution still unavailable.

# FieldKit Inventory 1.0.1 — VISE 1.0.0 compatibility

- Unified VISE package with stable fieldkit_inventory identity; legacy updater, exact file migration and full shared artwork.
- Tracked asynchronous Outbreak, Fracture, Party and Pet spawns, guarded legacy fallback, request release and ambient-enrollment guard.
- Stale bridge fallback through guarded SDK pools, withholding incomplete or oversized snapshots.
- Default-ammo metadata fallback; no change to transaction validation/pricing.
- Fracture world marker setting and cleanup. Existing HUD and locations retained.
- Garage live plate/mod-kit metadata and reversible FieldKit plate service.
- User MP3 migration without redistribution, save/schema and native plugin compatibility preserved.
- Updated installer, user guide and regression fixtures. Actual game/Windows remains unverified.

# FieldKit Inventory 1.0

- Fractured control center: ten categories, six difficulty presets, marked Target/Illegal Operation locations, repeatable hunts, finite shared spawn queue, cooldown and snapshots. Default one boss, 10× ordinary infected HP, five Legendary weapons, five minutes.
- Optional regeneration, resistance, enrage, reinforcement waves, eight mutations, progressive difficulty, configurable loot and separate bonus rewards.
- Persistent per-character reward receipts, protected caches, stats and XP receipt, Codex and lightweight boss HUD. One exclusive encounter with up to five bosses.
- Default Outbreak criminal profile lock captures exact score and condition independently per lead, restores changed native values with readback, without forcing status; configurable hostile relationships and reversible story-partner retention.
- Existing 0.9.9r systems retained; public ZIP contains no copyrighted soundtrack file. See FIELDKIT_USER_GUIDE.md.

# FieldKit Inventory 0.9.9r

Added Windows MP3 player, F6 Soundtrack controls, station-based pauses, saved venue zones, fades, resume delay, 20 selectable files and user track preservation. Native musical score suppression remains unavailable.

# FieldKit Inventory 0.9.9q

Professional and Irredeemable extraction and ascension, permanent Angelic and Demonic weapon bonuses, main Codex tab and corpse glow in place of loot lines.

# FieldKit Inventory 0.9.9p

Fixed pack overflow blocking loot and transactions. Ignore zero corpse coordinates and prefer the last tracked location. Loot rates unchanged.

# FieldKit Inventory 0.9.9o

* Shop now follows Inventory on the main tab bar. Buy preserves merchandise and explicitly sells Pack reserve boxes. Sell offers NPC sales and trade-stock sales. Ammunition delivers directly to verified game pools. Sacrifice converts trade stock to Blessings.
* Outbreak checks tracked infected before cleanup and during enrollment, falls back to last observed positions and prioritizes current infected classification. Ammo caches no longer consume the separate supply quota. Optional diagnostics are under F6 > Inventory.
* Lightweight HUD beams, rings and contextual text use the persistent cache positions. Defaults are 40 m visibility, 15 m names, 5 m details and the original pickup distance.
* Added persistent per-character Blessings, crimson Demonic ascension, stock-relative previews and a Shop Codex. Existing levels and talents remain intact.
