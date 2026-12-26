# FieldKit Inventory 1.0.8 | Midnight

Close the game, back up saves and VISE storage, extract the entire ZIP and run FieldKit_Setup.bat. Select 2 to update or 1 for a new installation. Keep the original 1.0.7 archive for rollback.

1. Open Inventory with B or your mapped controller shortcut. Nearby is the first category. Inventory opens on All to preserve quick equip. Q/E or LT/RT cycles categories. From All, go left once for Loadout or twice for Nearby.
2. In Shop > Buy, search for Helmet ($3,500), Armor ($8,500) or NVG ($12,500). Confirm twice. Native pieces must pass the outfit streaming check before payment. The Shop uses the payment source set in Settings. Purchased gear is stored locally per character. It does not unlock items in the game's own wardrobe.
3. Open Armor to put on the helmet and vest. In Loadout, move right from Primary to Helmet, right again to NVG, then right to Body Armor. Move down to browse clothing. Use RMB or Y on equipped gear to swap it. The center shows the selected item, health and native armor.
4. Select NVG and press Enter or A (Cross) to switch on. Close the menu for the green view. Repeat to turn it off. If the runner does not confirm native night vision, the GREEN FILTER label means color tint only. NVG is a functional slot without an attached goggle mesh.
5. F6 > Powers > Unbreakable body armor defaults on. A worn vest restores protection across six native zones to at least 100 total or the highest observed total. This is periodic recovery during eligible gameplay. Damage may still reach your health. Remove the vest or turn the switch off to stop recovery. Check armor means the native reading or write could not be verified.
6. On an owned weapon use RMB or Y > Rename. Enter up to 22 letters, digits or spaces. With a controller use left/right to select a character, Y to add, X to delete, A to save and B to cancel. Save an empty name to restore the original. Aliases are per character and weapon hash. Other menus can still show the original model.
7. Before relying on the update, test a purchase on a backup, check the selected account once, equip gear, toggle NVG at night and compare armor after damage with the switch on and off. Reload and check equipment ownership, names and previous progression.

# FieldKit Inventory 1.0.7 | Hunt markers

Extract the archive and run FieldKit_Setup.bat. Choose 2 to update. Back up your save first.

Settings > Fractured > Interface > Native boss marker defaults on. Look for a moving red map blip on each verified hunt boss. The yellow mission marker stays at the site. Neither reinforcements nor ordinary infected receive a boss marker. Boss target indicator controls the separate overhead diamond. Native map visibility and color depend on runner support.

# FieldKit Inventory 1.0.6 | Finance

Extract the complete archive and run FieldKit_Setup.bat. Choose 2 to update. Back up your save first.

Open FieldKit with B and use Tab to reach Finance after Shop. Use Q/E or LT/RT to switch stocks and crypto. Up/down selects an asset. Left/right adjusts units. Right-click or press Triangle/Y to cycle Buy, Sell, Sell All Units and, under Stocks, Sell All Stocks. Enter or Cross/A reviews the bank change. Press again to confirm or right-click or press Triangle/Y to cancel.

BUCK ME pays for purchases and receives proceeds regardless of Shop settings. Sell All Units clears one asset. Sell All Stocks liquidates all equities together and leaves crypto alone. Purchases round up and payouts round down to whole dollars per order. Sales below $1 are blocked.

The 14 stocks and six cryptocurrencies use a December 2026 reference snapshot. Earlier chart points beyond the prior close are simulated. Prices change with game days. The dotted seven-day outlook is fictional and does not set future prices. No live feed or real-money trading.

# FieldKit Inventory 1.0.5 | Shelter guards

In free roam press F4, then M to create a shelter if you have none. Stand inside, face the intended direction and press O to cycle Police, Military / tactical and Civilian. Press L and step two meters away within 18 seconds. U cancels the pending order or dismisses the last guard. Removing a shelter releases its guards. Exit with F4.

Free, session-only posts (24 total) use tracked models and native loadouts. Some may be unarmed. They stay at their posts and target nearby Outbreak infected within 25 m. They do not follow you. Dismissal releases the NPC to the game. Character resets and unload clear posts. Model availability, live targeting and physical containment require in-game verification. A pending engine spawn may outlive an unload.

# FieldKit Inventory 1.0.4 | Wild Rifts and Build Mode

Enable Outbreak and Fracture Hunts in F6, then explore outdoors in free roam with Backpack and Weapons enabled. Automatic outdoor sites uses nearby navigation data across the map. Follow the active marker or HUD. A banner appears 30 m before activation, normally at 95 m. Enter 65 m to begin. Completion shows actual weapon count, Blessings, mission bonus XP and duration after reward confirmation. Combat XP remains on the usual HUD. Bonus XP defaults off. Turn on Bonus XP under Rewards to earn a hunt bonus. Difficulty banners are in Fractured > Interface. Manual sites remain optional. A hunt needs valid streamed terrain and available reward storage.

## Build mode
Press F4 in free roam. Aim the camera to move a floating piece. N cycles candidate barriers and props accepted by the game. J samples the model of a standalone object under the crosshair within 30 m. Buildings baked into the map cannot be sampled. Use arrows for rotation and distance, I/K for height and Shift for precision. Enter places a frozen copy with collision requested. Backspace undoes the last placement. F4 exits. Keep clear of the placement point.

Press M while building to designate a 10 m radius shelter at your feet, extending 4 m above and below. Press M inside to remove it. Enable Safe Zones in Outbreak to apply the interior targeting rules. This does not grant invulnerability. Up to 64 pieces and 12 shelters per session. Builds clear on player reset, switch or unload. No permanent edits to buildings. Keyboard controls only. Model availability, physical collision, input conflicts and cleanup require live runner verification. Pending spawns can outlive an unload.

Close the game, back up saves, extract everything and run FieldKit_Setup.bat > 2 Update. All five plugin binaries retained. No bundled MP3.

# FieldKit Inventory 1.0.3 — Outbreak native crash-safety fix

**Start here: [FIELDKIT_USER_GUIDE.md](FIELDKIT_USER_GUIDE.md).** Complete replacement for FieldKit 1.0 through 1.0.2. Target VISE 1.0.0 (ABI 1.10), Windows x64 story mode.

The user-supplied VISE log confirmed that 1.0.1 was rejected both by VISE Core and by the Luau loader: **the package has more than 256 files**. The old unified package contained 518 files, including 453 images. This release keeps only 65 files inside the executable package and moves all 5,474 existing artwork files to the documented shared `scripts/fieldkit_assets` location. The installer removes precisely the old private artwork paths and verifies the projected and resulting total package size. With all 20 optional local soundtrack slots, the package contains 85 files. The 1.0.2 user log confirms FieldKit now loads. In the same session an Outbreak native fault was observed.

Run **FieldKit_Setup.bat > Update** with the game closed. All 1.0.1 gameplay changes (tracked NPC spawning, ammo metadata, Fracture map markers, Garage metadata and plate service), features, progression, identifiers, native plugins and save blobs are retained. The only gameplay code change is the relationship-group registration ABI correction: a writable four-byte output buffer replaces the invalid NULL pointer. The return hash must match before group assignment. Companion retention and explicit combat tasks still run independently. The supplied ZIP does not include copyrighted soundtrack music. Any local soundtrack slots are preserved.

Existing historical notes below remain for reference; older flat installation paths and runner requirements are superseded by the current instructions.

**Crash verification:** after Update, start story mode with Outbreak enabled and confirm the log shows FieldKit 1.0.3 loaded and a confirmed infected relationship group with matching requested/returned hashes. Report any new native trampoline fault. The previous launcher crash had a different engine offset; this source correction does not prove that all crashes are resolved. Modmee produced a 253 ms tick hitch, not a recorded fatal exception.

Back up before updating. Overflow pages are automatic. Older builds cannot open paged saves. With diagnostics on, look for registered=true and check Nearby. Save and reload to verify remaining caches.

## Custom soundtrack on Windows

The public 1.0.3 ZIP excludes the copyrighted MP3. Existing locally installed soundtracks are retained by Update. To use your own file, put it in the installed VISE packages/fieldkit_inventory/plugins/fieldkit-soundtrack folder as 01.mp3 through 20.mp3. Select the matching slot under F6 > Soundtrack. Close the game before replacing files. Updates retain a modified 01.mp3.

The player starts after gameplay loads. Default volume is 40% with looping, 2 seconds of fade-in, 1.5 seconds of fade-out and 1 second clear before resuming. Settings, loading transitions and inactive gameplay can pause the track. Use the soundtrack toggle to stop and restart. Playback position is kept during automatic pauses within the session.

**Score suppression is unavailable.** Native music may overlap. VISE 0.9.9 has no verified global score-only switch in the supplied material. FieldKit does not modify master, radio or SFX volume. Use a separate score-only game setting if your build offers one.

Vehicle detection uses station hashes, not a measurement of audibility. If an off station is still detected, switch the radio off and choose Learn radio OFF in F6. If the runner always reports the last station, this cannot distinguish all cases. Nearby detection samples up to 12 vehicles from the shared list within 6 m, with an 8 m exit threshold. Mark clubs or speakers via F6 > Soundtrack > Mark / remove venue. Return within the zone and press Enter again to remove it. Up to 32 locations are saved. Zones are spatial proxies and pause even if the venue is silent. Street performers and unmarked fixed sources are not detected automatically.

Troubleshooting: check vise.log for FieldKit Music. If a slot fails, check the file and Windows MP3 decoding support, then switch away and back. The plugin uses Windows DirectShow. Playback is unverified on compatibility layers.

# Installation

Close GTA VI and Vodka. Back up your story saves and scripts/.data. Extract the entire ZIP outside VISE and run FieldKit_Setup.bat > Update (or Install for a new installation). Confirm the active VISE folder. Existing backpack versions 2–9 load with zero Blessings. Version 10 is written when trade stock, Blessings or Demonic flags require it. Restore pre-update data if rolling back.

## Quick verification

1. Enable Outbreak, backpack, weapons, random weapon drops and ground markers. Optional F6 > Inventory > Loot diagnostics writes rate-limited lines to vise.log. Kill several infected, approach highlighted bodies and open Inventory > Nearby.
2. Enter/A requests native ownership. To keep a weapon eligible for exchange, use RMB/Y > Collect for trade instead. Review it under Pack. Do not claim it natively if you intend to trade.
3. Tab or R1 from Inventory opens Shop. Q/E or LT/RT changes section. Up/Down selects, Enter/A reviews and confirms. Delete/Square opens the Shop Codex.
4. Buy offers reserve boxes. Ammunition uses Left/Right for 10, 30, 100, Custom, weapon, type or all. Custom uses RMB/Y to increase and V/X to decrease. Review totals and missing rounds. Confirm, wait for readback, switch weapons and check the shared reserve.
5. Shop > Extract uses your current verified profile. Professional yields Angelic Grace and Irredeemable yields Demonic Blessings. Extraction permanently consumes a trade weapon. Both paths pay 1/2/3/5/7/10/25 by tier. Sell remains available for cash.
6. Weapon Upgrades > choose the firearm and press Right twice on ascension. This costs 50 of the matching currency. Save and reload. A later profile change does not remove an earned upgrade.
7. Codex is between Garage and Weapon Upgrades. Use Q/E or LT/RT for Ascension, Character, Weapons and Clothing. Up/down moves one entry, left/right moves ten. See docs/codex_*-preview.png for simulated previews.
8. Corpses glow by weapon rarity first, then rare kits, health (green), cash (gold), supplies (orange) or ammo (blue). After despawn or reload a small glow marks the cache. The Nearby pickup distance is unchanged.


See KNOWN_ISSUES.md for runner limits and TESTS.md for test coverage. The older notes below describe previous versions. The instructions above supersede old Shop locations, schema and loot limits.

# FIELDKIT 0.9.9n — 500 additional equipment talents

Original offline single-player inventory mod for GTA VI game build 1.0.2.1, **VODKA 0.9.2 / VISE 0.9.9 Windows x64**. This is a complete replacement for earlier FieldKit releases, including the 0.9.1a weapon equip hotfix and 0.9.1b firearm-targeting fix, not an add-on that should run alongside them. Does not include the game, a loader, extracted game artwork, or other mods.

## 0.9.9n — Equipment talent expansion

Each 10 mastery levels now awards one original stack and one bonus stack. Weapon mastery has 50 original and 250 bonus talents. Body armor has 20 original Clothing Talents and 250 bonus talents. All other garments retain their individual upgrades. Earlier release notes below describe the old counts.

Open the appropriate upgrade tab, select a firearm or body armor and press Delete / Square. Right jumps to bonus talents, Left returns to originals. Scroll with Up/Down or page with Page Up/Down. Each bonus combines two stats with a condition. A plus sign between conditions requires both. Effects use existing stat caps and require equipped gear. The Codex shows per-stack amounts before caps.

The new track cycles every 2,500 levels. Level 10,000 grants four stacks of each new talent and 2,000 total stacks including originals. Existing gear automatically receives earned bonuses from its saved level. No extra charge or new save format. Tested with simulated VISE calls and strict script validation. Live gameplay and balance remain unverified.

## Windows one-click setup

1. Close GTA VI and Vodka.
2. Extract this entire ZIP into a separate folder (for example Downloads).
3. Double-click **FieldKit_Setup.bat** and choose **Install**, **Update** or **Uninstall**.
4. Confirm the detected active VISE directory (usually `%LOCALAPPDATA%\vodka`), review the file counts, and confirm.

Setup uses Windows PowerShell 5.1 (included in Windows 10/11). It supports custom `plugins_dir` and `scripts_dir` values from the selected `vise.ini`. Existing FieldKit files that change are backed up into `FieldKit_Backups` in the VISE root. Uninstall removes only the exact files from this and earlier FieldKit distributions, leaving game saves, progression, `scripts/.data`, other mods and VISE configuration intact. Keep the extracted installer (or ZIP) for future uninstall. Setup never enables or disables VISE features or requests administrator rights. The launcher uses a process-only PowerShell execution policy, without changing your Windows policy.

The previous manual installation instructions below are still supported. This release retains all 0.9.9l features, ten loading backgrounds and the installer. It adds randomized enemy weapons, guaranteed observed-zombie ammunition, adjustable spawn distance, armor and weapon mastery, equipment talents and detailed stat sheets. Automatic on-hand ammo still works. See `installer/README.txt` for command-line usage, supported paths and recovery details.

## Manual install / upgrade

1. Exit GTA VI and Vodka. Back up game saves and the active VISE `scripts/.data` directory; keep the previous FieldKit ZIP for rollback. The 0.9.8 progression ledger is extended with talent/prestige data; older builds do not understand it. Restore the pre-upgrade save and data backup when rolling back. The backpack can now write version 9 when randomized weapon, zombie-ammo, or equipment mastery records exist; previous version 2–8 backpack blobs remain readable, and existing supplies, ammunition, upgrades, and caches are preserved. Back up the game save and VISE data before updating; versions before 0.9.9m cannot read a version-9 backpack.
2. In the active folder containing `vise_core.dll` and `vise.ini`, merge the included **plugins/** and **scripts/** folders. Overwrite the same FieldKit files, including **all four ASI plugins** and the new `plugins/fieldkit-audio/` sound folder; never keep duplicate FieldKit main scripts. Do not overwrite VISE itself, PandaMart, Wardrobe Studio or other mods.
3. Verify the existing `[vise]` section of `vise.ini`: `game_tick = frame`, `enable_luau_watch = true`, `enable_overlay = true`, and `game_ui_phone = true`. Preserve every other setting. The VISE Luau plugin and overlay/menu plugin must be enabled. Use the VISE root shown in the current vise.log, not an arbitrary launcher folder.
4. Start through Vodka and load a story-mode free-roam save. Check for “FieldKit: 0.9.9o loaded” in vise.log. Also check for “FieldKit Locker: native storage bridge loaded”. Wait for inventory scan. First test **F6**, then **Esc → FieldKit**. If the native row still fails, close the pause menu and use F6; provide the log lines beginning `FieldKit:`. If possible send the exact VISE build/log.

## 0.9.9m — Randomized weapons, zombie ammo and spawn distance

- **Ordinary enemy loot:** observed, verified hostile human NPC deaths can create randomized firearm caches. Off by setting or adjustable from 0–100% (default 100%). Hostility is confirmed by native combat or hostile relationship, or tracked Outbreak infection. Non-hostile civilians, players and party members are not deliberately selected. No dependence on the XP toggle or on the player landing the final blow.
- **Outbreak loot:** each confirmed infected death generates 12–30 ammunition rounds (uses the current firearm's verified ammo family first, then a carried weapon or a verified native stock ammo type). If no verified ammo type is available, the existing ammo-cache supply is used. Every randomly selected two to three infected deaths triggers a weapon roll, independent of the ordinary enemy probability. The original food, medical, cash and rare supply loot remains separate. Elite and boss infected use better rarity odds.
- **Existing FieldKit tiers:** Stock (grey, 0–1 total ranks), Enhanced (green, 2–3), Special (blue, 4–7), Elite (purple, 8–15), Ascendant (pink, 16–31), Legendary (gold, 32–40). Ordinary roll weights are 40/30/16/9/4/1 percent; elite 8/18/30/27/13/4; boss 2/8/18/32/27/13. Random ranks are distributed across damage and accuracy, the supported per-weapon effects, and are marked as already earned. Unavailable fire-rate, ballistic-range and attachment setters are not invented. Loot rarity follows the existing Workshop rank rules.
- **Collecting loot:** within 3 m (plus the existing talent bonus), open Inventory → Nearby and select a marked firearm or ammunition stack. Enter/Cross picks it up. The optional Ground loot markers setting displays colored nearby world labels (not physical props). Compatible recovered ammo queues the existing automatic on-hand loader; overflow remains in Pack. A unique firearm gets its own VISE-registered weapon/spec/item identity, display suffix, native template and independent rank record. It is not a paid Shop listing and does not change any stock or other unique firearm.
- **Native safety:** weapon registration is attempted using the SDK's custom weapon interface. Pickup first reserves its saved record, then submits the SDK custom-weapon grant, and only finalizes after ownership readback. Explicit refusal retains the drop; ambiguous native requests remain pending and are not automatically replayed. On loading the save, claimed definitions are re-registered as the native bridge becomes ready; actual native inventory survival across game restarts is game-dependent and needs a live test.
- **Bounds:** up to 28 collected or pending unique definitions and 12 unclaimed weapon caches per character, subject to the game's registration capacity and VISE's existing 4096-byte backpack limit. At the ground-weapon limit the farthest unclaimed roll is replaced, never a collected gun. Generated ammo caches can merge or replace the farthest old generated ammo cache at the shared cache limit, never a user-created drop. If the save or game cannot accept more, the system refuses rather than corrupting existing data. A pending normal ammo transfer temporarily queues eligible enemy deaths (64 event maximum). Deaths outside observed/streamed peds cannot be guaranteed.
- **Spawn distance:** F6 → Outbreak → Minimum zombie spawn distance (m). Default **35 m**, adjustable **15–65 m** in 5 m steps. Ambient first-time conversions respect the distance; new ordinary horde and Street Thrash reinforcement points use a randomized ring outside it, require verified road or nearby navigation mesh, avoid occupied points, and recheck the player's distance immediately before the native create request. If a safe point is unavailable, spawning waits instead of moving closer. Existing infected approach normally, and intentional nearby corpse reanimation is preserved. The new distance does not replace the configured infected population, minimum horde target or maximum active limit.
- **Settings:** F6 → Inventory → Random enemy weapon drops, Weapon drop chance (%), Ground loot markers; F6 → Outbreak → Minimum zombie spawn distance (m). The same settings are present in the themed FieldKit pause overlay; the older native pause ABI fallback has its original fixed schema and may require F6 for these new rows.
- **Verification:** strict supplied VISE SDK validation, actual-script simulated-host tests, and ten standalone regressions passed; see `docs/TEST_REPORT_0.9.9m.txt`. No live GTA VI/Vodka or Windows installer execution was available.

### Equipment mastery: weapon and body armor levels

- **Clothing Upgrades → Body Armor:** choose an owned armor kit using RMB / Triangle, then raise/lower its independent level with Left/Right or D-pad. Page Up/Down changes 50 levels at a time; cost is the sum of the ranks purchased. Effects require worn gear and are applied to eligible free-roam gameplay. Other clothing and backpack upgrade limits and their established powers are unchanged.
- **Weapon Upgrades → Workshop → Weapon level:** select any owned firearm (including eligible locker and registered unique weapons), then use its Weapon level row. Level progression is additional to the existing individual Workshop ranks and purchased weapon powers. Selection does not equip the firearm. Bonuses follow the actual weapon in use. Both main-menu and phone Lab share these purchases.
- Both mastery paths cap at **10,000**. The price for each new level n in game dollars is 12,500 + 250n + floor(n²/40): $12,750 at level 1 and $5,012,500 at level 10,000. Purchases use the existing Wallet / BUCK ME selection. Lowering a level removes its effects without refund; restoring previously paid levels is free. Each item has its own ledger, saved per character.
- **Rarity**: 0–49 Stock (grey), 50–99 Enhanced (green), 100–149 Special (blue), 150–199 Elite (purple), 200–249 Ascendant (pink), 250 Legendary +1 (gold). Every further 50 levels adds another Legendary rank, ending at Legendary +196. Existing Workshop rarity is retained if it is higher; randomized weapons begin at the corresponding mastery tier (0/50/100/150/200/250), in addition to rolled stat ranks.
- Every ten mastery levels unlocks a stacking equipment talent. **20 distinct Clothing Talents** for body armor and **50 distinct Weapon Talents**; 1,000 total stacks per item at the cap. After the last talent, the sequence repeats. These are independent of Character Talents and prestige. Available bonuses include native damage, accuracy, incoming damage mitigation, maximum HP, XP, stamina, stamina efficiency, noise and focus. Some require health, Outbreak, day/night, wanted status or verified ammunition conditions. Bonuses are bounded and only active while the appropriate gear is equipped. 
- Base body armor grants +0.01% max HP, +0.005% incoming damage mitigation and +0.02% XP per level (at cap +100% max HP, 50% mitigation, +200% XP before talent effects). Native maximum health is integer-rounded and capped safely at 1,000; armor means reduced incoming damage, not a perpetually refilled expendable vest gauge. Base weapon mastery grants +0.01% damage, +0.006% accuracy improvement and +0.01% XP per level, subject to equipment talent effect caps. Existing game/FieldKit effects and character talent caps still apply.
- **Detailed comparison sheets** show the selected item's image, name, rarity, level, current stats, projected next +1 upgrade, exact numeric difference and comparison bars. The weapon sheet shows damage multiplier, accuracy improvement, fire rate, ballistic range, power-ray reach, item XP and live on-hand ammunition where verified. Garment sheets show their supported effects; body armor shows HP, damage mitigation, XP and talent stacks. Estimates are item-local unconditional modifiers, not invented base DPS/RPM or a promise of final stacked character damage. Native fire rate, ballistic range and attachment setters remain locked when not verified. Conditional effects are explained in the Codex.
- **Equipment Codex:** inside either upgrade page press Delete / Square to open or close the corresponding talent list. Scroll with Up/Down or Page Up/Down. View each talent's name, effect, requirement, unlock level/earned stacks and next milestone. The Codex is part of the existing upgrade tabs, not a separate screen or purchase system.
- The four UI previews in docs are generated from the actual script's simulated-host draw commands. They are not live game screenshots. See the updated test report for verification and live native limitations.


## 0.9.9l — Automatic on-hand ammunition

- **Shop purchase fix:** purchased rounds/refills are persisted first, then automatically transferred to the game's real ammo pool for the exact verified ammo family when a compatible weapon is carried. No separate Pack withdrawal required. The weapon remains equipped as before; the game handles normal magazine loading/reloading.
- **Existing reserves:** opening Inventory automatically transfers compatible saved ammo up to verified capacity, including older purchases. A completed FieldKit equip in Inventory requeues that weapon's compatible ammo. Ammo for locker-only weapons remains saved until they are carried, and shared ammo families are transferred only once, not multiplied across weapons.
- **OH display:** gear weapon tiles show actual on-hand (OH) count; primary and secondary weapon tiles also show pack overflow when present. Weapon details separate game and pack amounts. The Shop explains automatic transfer. Values update from native count readback, never from a projected or fabricated HUD value.
- **Limits:** native ammo-type capacity, then carried weapon capacity, then a real verified magazine capacity as a conservative minimum target if both reserve queries are unavailable. The latter fills only up to one magazine's worth of total on-hand rounds; the rest stays saved. When no capacity is verified, no ammo mutation occurs. Exact current weapon GUID mapping supports differing runtime weapon/item hashes. No invented ammo type or cap is used.
- **Transaction safety:** saved journals reserve exact rounds before each native request. Automatic loading first probes at most 30 rounds per family per menu visit, then only transfers additional reserve after exact confirmation, capped at verified capacity. Full capacity, unsupported capacity, or uncarried weapons do not cause a repeated write loop. Stable partial readback reconciles observed quantity in a protected session. Ambiguous/timeout native writes retain the existing conservative reservation rule: no blind refund/replay (up to the initial 30 rounds if the first auto request is unconfirmed). Inspect vise.log's Ammo transfer lines if the engine refuses a request.
- **Setting:** F6 → Inventory → **Auto-load on-hand ammo** defaults ON. OFF retains prior manual-only reserve behavior. Explicit Store/Withdraw/Drop actions remain available in Pack. Manual deposit/drop suppresses automatic withdrawal for that family for the rest of the current Inventory visit (unless you buy more ammo or equip that weapon from FieldKit). Opening Inventory again permits automatic refill.
- Auto loading runs only during a protected FieldKit Inventory session, not repeatedly while firing or outside the menu. This avoids overwriting shot consumption with absolute-value native requests. All other menus, upgrade selectors, features, settings, prices, saved gear/progression and ASIs remain intact. Existing save schema stays v8.
- Verified with SDK strict validation, actual-script simulated host, and separate module regressions. The new screenshot-like mock render in `docs/Preview_Auto_Ammo.png` reproduces the Kozlov Hind purchase with 40 on-hand and 20 overflow in a simulated 40-round capacity. That capacity is only a test fixture, not a claim about the real weapon's native capacity. Actual game behavior still requires live testing. See `docs/TEST_REPORT_0.9.9l.txt`.

## 0.9.9k — Multi-item Weapon and Clothing Upgrades

- **Weapon Upgrades:** opens on the actual verified firearm when available, but does not lock to that firearm. Enter/Cross or right mouse/Triangle opens the scrollable owned firearms list. Up/down or D-pad browses; Page Up/Down jumps six entries; Enter/Cross confirms a target and returns to its stats. Right mouse/Triangle cancels selection, preserving the previous target. Left/right adjusts the selected weapon's available ranks. The list includes owned sidearms and long guns, including verified locker weapons (when the locker feature is enabled). Utility items, melee weapons and throwables are excluded. No equip action or payment occurs when selecting an upgrade target.
- **Clothing Upgrades:** highlight shoes, pants, shirt, jacket or gloves, then right mouse/Triangle to browse all owned garments for that slot. Up/down navigates; Enter/Cross chooses the garment. Left/right adjusts its rank; on the shoes stat row Enter/Cross still toggles purchased flight. Non-shoe category rows can also open the selector with Enter/Cross. The backpack is not a selectable garment: its existing capacity upgrade remains the fixed final row. Each distinct native base kit keeps its own ranks; variants that share a base kit share that kit's upgrades, consistent with the existing save format. An owned garment does not need to be worn to purchase upgrades, but its effects are active only when worn.
- Weapon damage and accuracy follow the actual firearm in use. A positively verified current weapon GUID can map a differing native wielded weapon type back to the paid inventory identity, including locker items, without creating another ownership or rank record. Without verified identity, the prior native weapon-type behavior is retained.
- Both the main menu and phone/F8 Lab offer the same selectors and share the same existing unlock ledger. Ownership is checked again before payment; unavailable items cannot silently fall back to another weapon/garment or charge funds. Existing prices, rarity tiers, global ammo/perks, pack rank, save schema v8 and character separation are unchanged. Paid ranks are retained; no save reset required.
- Native capabilities are unchanged: fire rate and gun attachment purchasing remain locked without verified setters; range upgrades affect the FieldKit power ray only. Actual inventory/wardrobe enumeration and gameplay effects depend on the game/VISE build and are not live-tested here.
- Verification: strict SDK validation and simulated-host regression tests passed, including independent pistol/rifle/locker ranks, runtime weapon-type aliases, variant deduplication, unworn clothing, selection with no equip/cash, stale ownership refusal and persistence. Two rendered UI previews are in docs. See `docs/TEST_REPORT_0.9.9k.txt`.

The following release notes describe historical changes; the 0.9.9k controls above supersede older fixed-target Workshop behavior, and 0.9.9l automatic ammo supersedes older manual-only ammo purchase behavior.

## 0.9.9j — Ammo transfer, pack capacity and integrated upgrades

### Ammunition and ground caches

- The supplied 0.9.9h VISE log showed successful ammo purchases through BUCK ME, but repeated `Game ammunition capacity unavailable` messages on withdrawal and `Native drop ABI unavailable; item unchanged` when selecting stock items. The old ammo Delete/X action also deposited live rounds instead of dropping stored rounds.
- The transfer path now resolves the exact carried weapon/ammo type (including the active weapon GUID when available). It tries the VISE SDK's ammo-type capacity query, then its weapon-specific capacity query for a verified compatible carried weapon. No guessed ammo capacity or incompatible gun is used. If both capacity queries fail, the saved reserve remains intact. Transfer diagnostics include the type, capacity source, before/requested/observed count and settlement result.
- **Inventory → Shop:** buy ammo/refills as before. **Inventory → Pack:** select compatible ammo. Enter/Cross withdraws up to 15 rounds into actual game ammunition. **Right mouse / Triangle (Y)** opens Withdraw 15, Withdraw available (up to the verified live capacity and 500 per request), Store 15 live rounds, Drop 15 or Drop all. Delete/Square (X) drops up to 15 stored rounds; it no longer deposits live ammo. A compatible carried weapon is required to transfer, but not to drop stored reserve. The game handles loading its magazine normally.
- Transactions are saved before the native request, sent once, and checked against live readback. Exact confirmation settles normally. A stable partial movement within one continuously protected menu session reconciles the observed amount after a timeout; interrupted/unknown requests retain the prior conservative reservation behavior instead of replaying a native write. An unconfirmed withdrawal is not blindly refunded. Do not repeatedly retry an uncertain native result.
- Drop FieldKit-managed food, medical supplies, drugs, valuables and reserve ammo via their item actions (cash retains its existing custom drop controls). Recover a saved cache in the Nearby filter within 3 m plus applicable talent bonuses. Caches are virtual and location-bound, not visible physical game props. Player drops have additional cache slots without increasing the normal Outbreak loot budget. A full cache/save refuses the action without spending the stored item.
- **Native stock consumables are still separate.** The VISE references expose no verified script removal/consume argument layout; FieldKit does not guess a pointer/signature or clone a native item. Their original consumption is available through the stock wheel. Drop is clearly labeled unavailable and leaves the item unchanged. The FieldKit-managed equivalents can be dropped.

### Backpack upgrade

- Buy **Backpack capacity upgrade** from Inventory → Shop or Pack, or from the last row of Clothing Upgrades. Capacity increases by 5 kg per permanent rank; 10 ranks increase the 15 kg base to 65 kg. Rank 1 costs $2,500; price increases by $2,500 every rank (rank 10 costs $25,000). Existing talent capacity bonuses stack; item-specific and ammo-type limits remain unchanged.
- Capacity is independently persistent for Jason and Lucia, and payments obey the Wallet / BUCK ME setting. Maximum rank prevents extra charges. Refused save transactions refund the original account where supported. The pack/header display reflects the actual effective capacity.

### Two new main-menu pages

Open the normal Character or Inventory screen and use Tab / L1 R1 to switch primary pages. The header now has **Character Sheet, Talents, Inventory, Party, Pets, Garage, Weapon Upgrades, Clothing Upgrades, Settings**. The existing `FieldKit Lab` setting controls whether the two Lab tabs are enabled. Native pause continues to open Settings; resume gameplay to use other tabs.

- **Weapon Upgrades:** select your verified carried firearm before opening the tab. The Workshop shows weapon art, rarity, current ranks, next-rank cost and native availability. Left/right lowers or raises a supported rank. Q/E or LT/RT switches between Workshop and Ammo & Perks (explosive ammo, global damage, rocket blast, invisibility, storm lightning, incendiary ammo and force push). Enter/Cross toggles applicable perks. Draw a different gun and reopen the tab to change target. No charge for unavailable fire-rate/attachment setters; range is the existing power-ray reach upgrade, not ballistic range.
- **Clothing Upgrades:** actual worn shoes, pants, shirt, jacket and gloves, upgrade level, effect and next price; left/right modifies the rank and Enter/Cross on shoes toggles purchased flight. The last row buys pack capacity. Empty slots cannot debit funds.
- Both pages reuse the phone/F8 FieldKit Lab purchase and rank functions. A purchased unlock is shared with the phone, not a second copy; downgrading/restoring a paid rank follows existing no-double-charge rules. Dealers remain on the phone and existing Trade/Shop features remain unchanged.
- Six interface loading images updated for the new header; four original cinematic images retained. Two separate mock-render previews included in docs. They are not live game screenshots.

**Verification:** strict VISE validation and simulated-host regression passed, including nine menu tabs at three viewport sizes, wallet/bank transaction safety, ammo cache round trips, upgrade persistence, and cross-menu unlock ownership. Actual native behavior on the user's VISE 0.9.10 build still requires a live test. See `docs/TEST_REPORT_0.9.9j.txt`.

## 0.9.9i — Pet protection and Party controls

- **Pet invincibility defaults ON.** All verified, living deployed owned pets receive native damage immunity; the Pets header reports the number with confirmed damage protection. Preexisting pets are protected when deployed, without repurchase or retraining.
- Toggle using **Triangle / Y or right mouse button** in the Pets tab (uses the configurable context action), or **F6 → Settings → General → Pet invincibility**. Protection is applied after ownership confirmation and checked periodically. Turning it off or releasing/abandoning a pet restores its original damageable flag where the engine permits. Ambient animals and human recruits are not modified. The existing twice-confirmed Kill command temporarily lifts protection and restores it if the death is refused or unconfirmed.
- **Party shortcut: P on keyboard, R1 + D-pad Down on PlayStation (RB + D-pad Down on Xbox).** Opens Party directly or switches from another FieldKit tab; press again after release to close. Holding the chord does not cycle tabs. Customize **Party menu** in the Keyboard/Controller pages of FieldKit settings; for a controller chord, hold the shoulder and press the second button. If the new default conflicts with a previous custom binding, that device's Party shortcut starts unassigned rather than replacing the prior bind.
- **Party ON/OFF** via Triangle / Y or right mouse button while on Party (or existing General → Survivor party). Off recalls/releases managed allies without erasing the saved roster, purchases or levels; On resumes normal deployment. Retains separate settings for pets and party.
- Party/Pets loading-screen menu previews updated. All other features, save formats, prices, artwork and native ASIs are preserved. Existing native pause fallback field positions are unchanged; the new settings are available in the full Luau Settings UI via F6 or the native pause entry.

**Verification:** Offline integration and strict VISE validation passed. Actual in-game behavior still requires testing: the engine's damageable flag is used, not an artificial resurrection loop. Scripted deletion, forced death or game transitions can bypass ordinary damage protection. Cleanup is best effort if the native interface or entity becomes unavailable. See docs/TEST_REPORT_0.9.9i.txt.

## 0.9.9h — Loading artwork

- Ten 1920×1080 rotating backgrounds: four original cinematic survival scenes and six FieldKit interface previews (Character Sheet, Talents, Inventory, Party, Pets and Garage). Previews are recorded from the actual FieldKit menu draw routines using simulated data; these are not live GTA VI screenshots.
- Enabled by default. Open **F6 → Settings → General → Loading screen artwork** to disable it, or use the VISE overlay settings fallback. The native pause entry opens the same FieldKit control center when its Luau renderer is available.
- Artwork only draws when the VISE native loading screen or initial loading screen flag is positively confirmed. Images advance every eight seconds while loading, and the next image appears on the next detected load. It does not simulate progress, delay the game, intercept inputs, or replace game files.
- Missing artwork, unavailable native flags/renderer or stale loading state leave the stock loading screen alone. Widescreen and ultrawide rendering preserves image proportions.
- **Runtime limitation:** VISE must already be running and rendering the HUD callback. Early startup, suspended rendering and loading phases without confirmed flags may still show the normal game artwork. Live in-game visibility remains to be verified; the overlay path and toggle passed offline simulated-host tests.

All previous features, ASIs, gameplay assets, save formats and prices are retained. See docs/TEST_REPORT_0.9.9h.txt.

## 0.9.9g — Companion spawning and aviation reliability

This full release preserves 0.9.9f settings, save formats, controls, progression, item inventories, prices, pets, garage, Outbreak population/behavior, persistent corpses, Street Thrash and other world features. All four ASIs and the existing image/audio assets are unchanged. There are no new settings or required migrations.

### Changes

- **Party:** retained all original candidates and added 14 ordinary reinforcement model hashes from successful 0.9.9f log entries, plus six known Coast Guard uniform candidates. All candidates are checked by the running game before requesting them. The existing nearby-civilian recruitment and fallback remain; a direct purchase can try another validated model of the same tier if model streaming fails or times out before creation. No second creation is sent after a submitted creation times out. Existing prices, training, roster ownership and per-character persistence are unchanged.
- **Pets:** the same 53 animal candidates, observed-animal entries, ownership, level cap, passive bonuses, training and actions remain. Accept either mission-marked or non-mission newly created exact-model animals after matching the reserved clear point and excluding every preexisting scanned handle. Confirm mission ownership before charging. No silent substitution of another animal. The optional VISE spawn event adds diagnostic corroboration. Unconfirmed purchases are not charged.
- **Spawn coordination:** direct companion requests temporarily release in-progress background horde, emergency-response and aviation creation jobs, while leaving all managed existing units alone. Pending companion orders (not just submitted jobs) block new background planning until they are handled. Both requests continue through unified menu tab changes. Background scheduling resumes with existing settings; a background native submission that was already accepted can still arrive as ambient. No population limits, movement speed, health, loot or world-frequency settings have been changed.
- **Ground search:** Pets, Party and aircraft pilots share a near-first 7–13 m ring and wider 16–24 m fallback. Verified navmesh or road ground, elevation, and occupied-point checks remain required; navmesh points can use 5 m vehicle clearance instead of 7 m on roads. Nearby entity positions are fetched once per search. Pending purchases have a 45-second staging window and confirmed submissions up to 30 seconds for arrival. Logs distinguish scan starvation, competing jobs, invalid/occupied ground, validation, streaming, creation and ownership.
- **Aviation:** crew ground staging now accepts verified navmesh as well as roads and retries staging points; unavailable original pilot models can use validated alternatives. Military/response crew selection prefers military and police candidates, with a civilian fallback if no uniform model is available. No changes to aircraft frequency, security levels, crash probability, wanted behavior, or existing managed flights.

### Test and troubleshooting

The supplied live 0.9.9f logs showed repeated civilian catalog rejection, pet pre-creation staging timeout, military request timeout and pilot-unavailable messages. The same logs contained 18 confirmed Street Thrash spawns and regular reinforcements, so the shared native create service is not universally failing. Offline regressions exercise the actual scripts with a simulated VISE host: mission-marked pet purchase when the near ring fails, cancelled paused background jobs without touching existing units, civilian fallback when old candidates reject, pilot fallback with the original model rejected, and prior UI/inventory/loadout/roster behavior. See docs/TEST_REPORT_0.9.9g.txt.

Live model streaming, actual appearance, placement and engine acceptance still require an in-game test. The expanded ordinary pool is drawn from successful reinforcement IDs (not a verified whole-game civilian catalog); visual variants depend on the running game. If a purchase still fails, send the new lines beginning `FieldKit: Pets:`, `FieldKit: Party:` and `FieldKit: Aviation:`. For normal testing, leave Outbreak and your usual settings enabled, open Pets or Party while outdoors on foot, select a purchase and wait for confirmation. Do not delete save data.

## 0.9.9f — Recruit Shop, inventory stability and world events

### Shop closure — reproduced and fixed

The supplied log identifies VISE 0.9.10 running FieldKit 0.9.9d. It contains repeated Street Thrash and emergency-spawn timeouts, and both confirmed and failed locker equip attempts. It does not contain an explicit Shop error trace. In the offline actual-script integration test, adding an unnamed live-catalog throwable reproduces the reported complete failure when the Shop filter renders. All live catalog entries now receive a stable type/hash-based fallback label; unsigned hashes are checked and valid signed forms normalized. Ammo offers have defensive labels and stable sorting. Invalid or missing artwork is safely replaced by category art, and a filter's data/render error no longer shuts the entire mod down. Unanticipated main-loop exceptions still restore stock controls and disable for the current session, without deliberately persisting the failure as a user setting.

### Party — direct recruits

In the Party tab, select a plus row on the right and press Enter / Cross (A), or the keyboard plus key. The VISE overlay also offers clickable + recruit buttons; close that overlay to allow a queued purchase to proceed. Native HUD drawing does not expose mouse-position hit testing in the supplied SDK, so the full-screen plus rows use existing keyboard/controller navigation. Nearby healthy civilian recruitment remains available below the three shop entries.

| Type | First purchase | Extra cost per successful lifetime hire |
|---|---:|---:|
| Civilian | $10,000 | $10,000 |
| Police | $25,000 | $20,000 |
| Military / tactical | $50,000 | $40,000 |

Each tier randomly selects a model from its currently validated candidate pool. Military models are the supplied Coast Guard tactical uniform identifiers; no new game assets or invented native IDs are installed. Uniform variants and their natural equipment depend on which models stream in the active game. The same persistent per-character roster and level 1–100 upgrades apply, with no FieldKit roster-size cap. New direct purchase is charged only after a freshly created exact-model actor is found at the reserved clear spawn point and its claim is confirmed. Payment uses the existing Wallet / BUCK ME toggle. A failed arrival, model load or charge does not intentionally spend money; a save failure requests a refund. Existing hires keep their levels and model hashes, and historical hire count drives pricing.

### World security and aviation

Open **F6 → Outbreak** to configure the new options, independent of Outbreak mode. Defaults are OFF for new chaos features.

- **Simulated six-star activity** — local police and military/tactical units and checkpoints, military-style helicopters and fighter aircraft without assigning an actual wanted level. Real existing wanted status and the independent Outbreak No Wanted toggle are not changed. The game may still create normal police reactions; this is not a stock six-star mode.
- **Additional commercial flights** — additional local airframes selected from validated civilian plane models. Frequency selector 1–10x adjusts the target scheduling interval (18 seconds at 1x down to a two-second scheduler floor), not a guaranteed multiplication of stock global flights. Bounded to ten managed commercial airframes and single creation job; native streaming, the vehicle/ped scan range, clear spawn points, and game pool availability limit real throughput. Aircraft and crews are confirmed before airborne placement and bounded scripted cruise behavior. Stock aircraft and pilot flight AI are not replaced.
- **Random aircraft failures** — separate opt-in, 0–100% probability (default 5%). Every five seconds, newly observed eligible airborne planes receive one random roll, with a five-second delay before a selected native engine-failure and downward-velocity request. Does not intentionally target the player's current/last vehicle or stock mission aircraft. Actual crash trajectory and impact are game-physics dependent. Turn the switch off to cancel pending failures; already applied failures are not undone.
- Spawn requests are paused during missions/unsafe gameplay and the regular screen. Turning FieldKit or world features off cancels pending model loads and releases tracked entities without intentionally deleting stock actors. Some already submitted VISE creations can arrive late and become ambient.

### Outbreak / Street Thrash

The provided log shows that the old three Street Thrash identifiers reported loaded and creation submitted, but repeated confirmation timeouts. Horde spawn points are now selected 10–18 m from the player on safe navmesh/road height (previously 32–42 m); actor identity is correlated against the preexisting snapshot, exact requested model and clear local point. Explicitly correlated newly created mission-marked peds can be released to the ambient logic; unrelated mission actors are protected. A longer confirmation window, cooldown after failure, optional VISE spawn telemetry log and ordinary fallback allow the horde to keep filling instead of continuously issuing arcade-only requests. Confirmed arcade actors can be enrolled even if optional civilian weapon/cop classification is unavailable. Blood pack override is requested before applying the documented blood pack; real blood visual acceptance still depends on the game. No minigame assets have been extracted, and the original three model hashes remain optional. The log indicated 0 confirmed blood effects and very few infected; the new code addresses confirmation and retry behavior but actual mini-game models and gore remain unverified in live play.

### Integration / performance

FieldKit now coalesces its shared native pedestrian and vehicle enumeration requests at 0.30/0.48-second minimum intervals. Party, Pets, Garage, Outbreak, Security and Aviation manager exceptions are isolated with cleanup and a five-second retry rather than automatically disabling unrelated features. The old ASI plugins and story-save formats are unchanged, and the previous inventory/XP/talents/pets/garage/Outbreak/Lab capabilities are retained. The native-only pause fallback retains the previous setting schema; use F6 for the new world settings. Locker transfers still need an actual stock available slot and verification; declined transfers in the submitted log were not corrected by blindly granting weapons.

### Verification limits

The provided profile/SDK for validation is VISE 0.9.9, while your log shows VISE 0.9.10; the target build matches 1.0.2.1. No live game session was attached. Strict validation and offline mock tests passed, including the exact Shop crash regression, three direct recruit tiers, spawn refusals, arcade model/mission-flag arrival checks, and bounded aviation job/crash state machine. Verify actual streaming and flight appearance during live gameplay. See docs/TEST_REPORT_0.9.9f.txt. Previous Garage limitation (tracked live vehicle instances only, not all stored vehicles or cosmetic mods) still applies.

## 0.9.9e — Pets, Garage and input stability

One screen now contains **Character Sheet / Talents / Inventory / Party / Pets / Garage / Settings**. Use Tab, L1 or R1 to navigate. B, either L1 + Triangle or R1 + Triangle (LB/RB + Y on Xbox), C / L3 and F6 retain their direct shortcuts. Lab remains a separate phone application.

### Pets

- The Pets tab displays the owned roster on the left and animal shop on the right. 53 candidate animal models are taken from identifiers in the supplied reference; availability is checked by the game's model natives. Other verified observed land-animal models can appear. Each candidate has an original illustrated icon, not a screenshot from the game.
- Buy with Enter / A; the selected Wallet or BUCK ME payment account is charged only after a new animal is actually found and claimed. Prices range from $2,000 to $18,000. The roster is persistent per character/story-save generation, with no FieldKit-imposed pet-count limit. Game entity pools, streaming, scanning, save capacity and performance still limit practical numbers.
- In the left panel, Q / E or LT / RT cycles Summon, Release (recall but retain ownership), Train, Kill and Abandon. Enter / A confirms. Kill and permanent abandonment require a second confirmation. Fallen animals cannot be trained or revived. Summon recalls an owned model without a second purchase.
- Train from level 1 to 100. First upgrade costs $500; each subsequent upgrade costs $100 more. Living deployed pets within 35 m give +0.1% weapon damage and +0.05% XP per level; total bonuses capped at +25% damage and +15% XP, respectively, and respect existing combat and XP switches. These are FieldKit bonus requests, not changes to base attributes.
- Pets attempt to follow outdoors and are excluded from outbreak conversion. Animal spawning and following depend on native model and AI support; birds, reptiles and some unusual models may not support all expected behaviors. No promise of every animal model or unlimited simultaneous active entities.
- The General settings page allows Pets to be disabled without deleting the roster.

### Garage

- Displays valid current, last and previously driven vehicle instances tracked in the current session, separately for the active character. Lists on the left, selected vehicle details and original vehicle-type artwork on the right.
- For a streamed, reachable supported vehicle, repair, wash, reinforce tyres, engine power tuning, door locking and engine on/off are available. Current engine/body/tank health, dirt, estimated maximum speed and status are displayed when the native supplies them. Enter / A applies the selected service; Delete / X decreases tuning. Tuning has five tiers, +5% engine power per tier, applied while driving that tracked instance. Services are free and tuning resets safely on exit.
- The supplied VISE ABI does **not** expose a verified callable stock-owned fleet enumeration, permanent customisation save, or stock cosmetic modification slot catalog. This release therefore does not enumerate all stored owned cars, modify distant stored vehicles or offer all stock visual upgrades. Tracked live vehicles are not necessarily owned. Garage tuning is session-only. Unknown vehicle names use their model hash; artwork is an original type illustration.
- Garage can be disabled in General without changing stock ownership.

### Hotkeys and combat inventory

- F6 is release-debounced, so holding it no longer alternates open and closed every frame. Both shoulder + Triangle orders are recognised; old default and alternate controller shortcuts work.
- **F6 → General → Inventory during combat** (default on): inventory may open and remain open while wanted or taking damage, and the equip transaction can complete with the inventory visible. A wanted activity that sets the native mission flag enables only personal Inventory, not the other live gameplay tabs. Unsafe motion, dead/vehicle/phone states, and input isolation still have safety checks. Brief falling/flinch blocks can queue the shortcut for up to one second.
- Both switches and new pages use the unified UI. The existing precompiled Esc → FieldKit native-only fallback retains its earlier setting schema if game script ticks are stopped; use F6 after resuming for new settings.

### Verification

The offline mock drives the actual main-script tick and renderer at three viewport sizes, including all seven pages, equip while open, held F6, both shoulder chords, wanted/damage paths, pet purchase/refund/training/persistence and Garage services with mock readback. The VISE strict native validator was run against the supplied 0.9.9 profile. The two companion previews in docs are rendered from those actual UI draw commands using example data, not live game screenshots. A live Vodka game session was unavailable; in-game spawning, actual effects and engine behavior are not yet verified.

## 0.9.9d — Inventory equip without closing the window

- Fixed the unified menu tick incorrectly cancelling a queued equip with “Equip cancelled: FieldKit menu opened”. Select any owned carried or stored weapon with **Enter / Cross (A)**; the inventory stays visible while the existing native equip / locker retrieval transaction progresses. The original weapon GUID, native trunk materialization and actual in-hand verification remain intact.
- The footer displays the pending weapon and controls until the equip succeeds, fails or is cancelled. Repeated confirm presses cannot start a second transaction. Gameplay controls remain blocked while FieldKit is open. After a confirmed draw, the selected equipment slot and inventory are refreshed.
- **Esc / Circle (B)** cancels a pending request; the next Back closes the screen. **B / L1 + Triangle** (or your custom inventory shortcut) can close or reopen the overlay without cancelling the pending equip. A submitted native storage transaction may already have taken effect; cancellation does not grant, duplicate or delete the weapon.
- Settings / real pause, stock phone or Lab, player damage, unsafe movement, vehicle entry, character/save changes, disabled inventory and input-protection failure remain cancellation boundaries. When storage is refused, close the overlay to use the stock locker fallback; the 30-second native pass remains available.
- All 0.9.9c systems and four ASIs are included. No new save format, unlocks or progression reset. This build is the targeted equip fix; the requested Pets and Garage expansion is not included.
- Offline regression tests exercise the actual main tick/render under a mock VISE host, including carried weapons, native stock locker transfer with an alternate live weapon hash, refusal and missing acknowledgment, repeated confirm, menu close/reopen, manual cancellation and safety checks. The strict VISE 0.9.9 validator passes. Actual Vodka game execution has not been verified here.

## 0.9.9c — One FieldKit screen

The old separate Character, Talent, Inventory, Party and Control Center overlays now use one mutually exclusive screen state, one fixed header and one content viewport. The existing equipment grid, backpack, shop, locker, trades, talent tree, character stats, recruitment roster, and full F6 settings pages retain their original functionality. No save format or progression reset is introduced.

| Action | Keyboard | Controller (default) |
|---|---|---|
| Open directly to Character Sheet | C | L3 / LS |
| Open directly to Inventory | B | L1 + Triangle / LB + Y |
| Open directly to Settings | F6 | L1 + D-pad Left |
| Next primary tab | Tab | R1 / RB |
| Previous primary tab | Shift + Tab | L1 / LB |
| Local inventory filter / Settings category | Q / E | L2 / R2 (LT / RT) |
| Talent branch | Z / V | L2 / R2 |
| Select | Arrow keys | D-pad |
| Confirm / use | Enter | Cross / A |
| Close screen | Escape (or repeat current direct entry shortcut) | Circle / B |

- Primary order: **Character Sheet → Talents → Inventory → Party → Settings**. All five tabs appear on every main page; disabled features are dimmed and skipped by cycling. Default shoulder/category binds migrate to triggers; alternate user-specific bindings are retained. Plain shoulders and Tab are reserved in menu navigation. Lab retains its original phone/F8 entry and shoulder page navigation because it is a separate in-game phone application.
- Pressing a shortcut for a different tab changes pages in the same shell. The selected inventory filter, cursor and settings category persist within the same screen session. The inventory grid is uniformly reduced to fit below the fixed strip, including all 11 filters; no clipping or independent floating tab.
- Active search, context menu, key capture and transaction guards prevent unrelated page actions. A single input handler handles each frame; leaving a page clears its transient confirmations. The unified gameplay shell closes when hurt, in unsafe movement/vehicles, on save or character change, or when protection cannot run. Settings remains available while FieldKit is disabled.
- **Real game pause:** Esc → FieldKit still opens Settings. While the stock game is truly paused, the scripted UI locks live gameplay tabs to prevent unsafe game mutations; resume and use any of the three shortcuts to reach all five. The existing native-only recovery panel remains Settings-only if the engine stops script ticks. Its four ASI files are unchanged.
- Tested with actual main script tick/render functions under the offline VISE mock (Lua 5.3 compatibility conversion), including all five pages across three viewport sizes, button and keyboard navigation, subcategories, direct shortcuts, input capture, native pause ownership, closed/disabled state, unsafe transitions and damage. Strict VISE native validation passes. Live Vodka playtesting remains necessary.

## 0.9.9b — Survivor Party (historical controls superseded by 0.9.9c)

The Character screen now contains **Character / Talents / Party** tabs. Press **C / L3** to open Character, then **Tab / E / R1 (RB)** to cycle forward or **L1 (LB)** to cycle backwards; **P** jumps from Character to Party. Escape / Circle returns to Character. Current attribute, XP, talent, prestige and Outbreak features remain intact.

- **Recruit**: walk within 12 m of living, non-infected, non-mission civilian NPCs on foot outdoors. Open the Party tab. The right panel lists eligible nearby civilians. Choose with Up/Down (D-pad), then Enter / Cross (A). Only verified eligible NPCs are recruitable; cops, military, infected, mission actors, existing party members, and vehicle occupants are excluded. Payment occurs after mission-entity ownership is confirmed.
- **Pricing**: first recruit $10,000, second $20,000, third $30,000, etc. Each successful lifetime recruit raises the next fee by $10,000; dismissing or losing a member does not reset it. The existing wallet / BUCK ME toggle controls payment. Unconfirmed recruitment does not intentionally debit funds; a failed save triggers the existing verified refund path.
- **Manage**: Left/Right switches between the nearby civilians and roster. Up/Down scrolls through all members; Page Up/Down jumps eight entries. Enter / Cross (A) buys a level for the selected active member in the roster. Delete / Square (X) twice dismisses the selected member, without refund. Fallen members can be dismissed, but cannot be leveled or resurrected by FieldKit.
- **Levels**: independent level 1–100 per member. Upgrades cost $1,000 for the first level increase; each subsequent increase costs $250 more. Each purchased level above 1 adds 1% of baseline max HP, 0.2 accuracy points (rounded down, native accuracy capped at 100), and 0.3% movement-rate multiplier. Level 100 gives +99% base HP, up to +19 accuracy points, +29.7% movement. These are requests to existing native setters, not changes to player attributes.
- **Companion AI**: follows the active protagonist outdoors on foot, fights nearby confirmed infected, and can defend against a nearby verified ambient NPC already in combat with the player. Zombies can target live party members; active party members are excluded from normal Outbreak conversion and trade selection. A recruit retains their current equipment; FieldKit does not grant weapons. No vehicle seating or mission-companion system is added.
- **Persistence**: independent per-character paged roster keyed to the current story-save generation (local fallback matches the backpack's backend). Model identifiers, levels and roster status persist. Deployed live NPCs are released when the mod suspends or changes character; active roster members attempt gradual redeployment in safe free roam. The same model is requested, not an exact outfit, individual face, or weapon loadout. If a death is observed and saved, the member is permanently fallen. No FieldKit-imposed party-size cap: the 64-member save pages and bounded update batches are not a party-size limit. Native entity capacity, save storage, streaming, payment balances and performance still limit practical size. Respawn placement and native requests are conditional; the roster remains stored if a member cannot be deployed.
- **Toggle**: F6 → General → Survivor party (default on); disabling releases deployed actors without deleting the roster. It is also on the scripted pause-menu control center; the precompiled native fallback uses its unchanged setting schema, so use F6 for the new switch if only that fallback is available.

**Testing:** checked against the supplied VISE 0.9.9 native catalog and exercised the new party ledger and AI logic with mocked native responses. No live game session was available. Native recruitment/following/respawn/fighting, exact appearance and stat acceptance require in-game confirmation.

## 0.9.9a — Mixed elite infected

- In **F6 → Outbreak**, enable **Elite and boss infected**, **Street Thrash zombie appearances**, and the new **Street Thrash elite variants** toggle (default ON). The last option is separately saved. The Street Thrash streaming queue also requires Replace lost infected, an eligible exterior spawn location, and room within the global infected cap.
- Confirmed new Street Thrash recruits are classified as elite (98% of deterministic roll buckets) or boss (2%). Traditional NPCs retain the original mix: 88% standard, 10% elite and 2% boss. Arcade elites use FieldKit's existing purple glow, 1.7× elite health factor, improved loot and optional ignition; arcade bosses use gold glow, 3× boss health factor and configured boss movement. The health factors compose with global outbreak health and level scaling. Native application is still subject to engine acceptance.
- Disabling the new toggle makes future Street Thrash recruits ordinary infected. Disabling the global elite option removes elite/boss classification for new infected. The arcade-specific toggle only affects new conversions, not a living NPC's already assigned tier in the middle of combat.
- Three confirmed living arcade reinforcements are the local maximum. Ordinary horde reinforcements continue to be selected when the arcade quota is filled. Existing normal NPCs are not replaced, so the overall population remains mixed. Optional marker labels distinguish ARCADE ELITE, ARCADE BOSS and ARCADE INFECTED. The HUD also counts arcade elites.
- Clean up current NPC effects before resetting the arcade tracking queue. No game assets or Leonida script code redistributed; the exact model IDs and safe fallbacks remain unchanged. If arcade models do not stream in free roam, traditional elite variants still operate. All 0.9.9 inventories, progression, icons and other features are retained.
- Both toggles are available through the normal script-rendered F6 and pause menus. The older native pause fallback does not expose the new arcade elite row; use F6. The four native ASIs remain identical. Offline tests do not establish live appearance or health readbacks.

## 0.9.9 — Outbreak options, ammunition and integrated Character tabs (historical controls)

### Character / Talents
- Open Character with **C / L3**. A persistent top tab strip now displays CHARACTER and TALENTS on both views. Press **Tab, E, L1 or R1** to enter Talents from Character, and Tab/Q/E/L1/R1 or Esc/Circle to return. T/Triangle still opens Talents from Character.
- Within Talents, switch branches with **Z/V or L2/R2**, select using arrows/D-pad, upgrade using Enter/Cross. F/Triangle filters, R/Square respecs, P/R3 prestiges. The top-level shoulders no longer change talent branches.
- The tab opens even when the character save is unavailable, with an explicit diagnostic instead of silently refusing or losing the selected page. Purchases require the verified persisted ledger; legacy progression remains readable if migration backup/save is refused. Other 0.9.8 progression and attributes are retained.

### Outbreak
- **F6 → Outbreak → Persistent corpses** (default OFF): keep up to 48 verified nearby dead ambient humanoids or recognized Street Thrash actors using the game's entity-lifetime native. No living actor or pre-existing mission entity is claimed. Reanimation gets first priority; after infected are killed, or reanimation is unavailable/has expired, eligible corpses can be retained. Bodies return to ordinary engine cleanup beyond 150 m, on the 48-body cap, disabling the option/Outbreak, changing character/mission, or script unload. The HUD counts confirmed claims. Scene retention is session-local, not saved corpse resurrection on loading a new game. Streaming/engine cleanup may still remove corpses. This lifetime native's live behavior is unverified.
- **F6 → Outbreak → Street Thrash zombie appearances** (default ON): dedicated pool of the three exact 64-bit model identifiers from the user-provided reference. A model can now be requested directly even if a generic pre-stream model-type check declines it, but is only enrolled after loaded-model confirmation and a newly observed matching ped that passes non-player, non-mission, on-foot and location guards. Dedicated trials aim for up to three nearby minigame-model infected independently of ordinary horde mode, provided Outbreak and Replace lost infected are enabled, eligible exterior space exists, and the active infected cap has room. Existing nearby ordinary infected are not deleted or forcibly replaced. Turning the toggle off prevents new requests; an already-submitted native request or existing actor may remain. 
- See vise.log for **Outbreak Street Thrash: requested model**, **model loaded; creation submitted**, **Outbreak horde: Street Thrash confirmed**, or distinct streaming/creation/actor-confirmation failure reasons. HUD ARCADE count tracks confirmed living arcade arrivals. If the game cannot load the original minigame models in free roam, no assets are ported and ordinary ambient infected remain. The three identifiers are the only pre-load validation exceptions; no arbitrary model or game assets are redistributed. 
- Normal script-rendered F6 and pause settings contain both new toggles. The retained older native fallback ASI does not contain the new rows; if the game opens the fallback rather than the FieldKit settings overlay, use F6.

### Inventory shop and icons
- **B / L1+Triangle → Shop** now leads with distinct ammo types verified against owned weapons, including shared ammo deduplication. Buy 30 ordinary rounds or 5 throwable refills (smaller batches when backpack capacity requires). Price is proportional to the actual batch; ammo-discount and purchase talents apply.
- Flash Grenade, Frag Grenade, Molotov and Sticky Bomb first purchases use the existing native item purchase path. Once owned and the native ammo type has been verified, the Shop offers repeatable refill packs. Refill and firearm ammo purchases are persistent backpack reserves, not unlimited direct weapon grants. In the Pack tab, select the compatible reserve and press Enter/Cross to withdraw up to 15 at a time into the real game ammo inventory; native maximum capacity and weapon ownership are checked. No unknown ammo hashes guessed; weapons lacking a verified ammo type do not offer refill packs. Prices are in-game economy defaults.
- Wallet/BUCK ME selection, purchase debit and rollback on failed backpack save are unchanged. First native throwable purchase follows the existing asynchronous ownership verification.
- Original item icons: **4,836 known clothing IDs, 117 known weapon IDs, 19 backpack supplies and 10 native consumables**, plus category, ammo, cash and accessory icons. Clothes should be recognized by their illustrative category and hash; these images are not exact native clothing meshes or accurate variants/colors. Runtime-discovered unknown items use generated representative type icons, not empty placeholders. See `docs/item-icon-preview.png`.

The backpack/progression formats remain compatible with 0.9.8. All previous features and four ASIs remain. Offline validation does not establish real in-game behavior; the live model/corpse native results still need testing.

## 0.9.8 — Talents, Prestige and Street Thrash model trials

**The original eight attributes, level glide path and two attribute points per level are retained.** Talents have a separate point balance and do not consume attribute points. Jason and Lucia independently retain their talents, XP, prestige and cooldowns in the existing character-specific progression save.

- **64 usable talent nodes across the supported branches.** The catalog contains 381 original/requested definitions (346 requested + 35 additional); 317 have no verified FieldKit effect path and are reference-only. They are not displayed as purchasable talents. In-game engine effects are integration targets, not guarantees that every game build honors the native request. The included 381 custom PNG insignias use original geometric artwork; the tree loads the relevant icon only.
- Open **C → T**, or on the controller open Character with left-stick click and press **Triangle/Y**. Use Q/E or LB/RB to move between branches, arrow keys/D-pad to navigate, Enter/A to spend talent points. F/Y cycles filters, / searches the current branch, Page Up/Down changes the node page. Select a node to view rank, current and next effect, cost and prerequisites. Connected prerequisites appear between nodes on the same page; cross-branch/page requirements appear in the detail panel. Escape/B goes back to Character. Keyboard/controller UI, not a mouse-drag/zoom canvas.
- **Talent points:** 5 starting, 1 more at each multiple of five levels, up to 205 earned by level 1000 per cycle. Existing characters receive points based on their current level once. Most talents have five ranks (costs 1/1/1/2/3), with individual level/prerequisite gates. Persistent earned/spent balances prevent repeated claims by reloading or switching protagonists.
- Available talent effects span recognized sidearm/longarm damage and accuracy, conditional damage, armor resistance, unarmed damage, stamina, max health, Focus, jump, quiet movement, driving torque, backpack capacity, ammunition reserve, pickup reach, supply pricing, medical restoration, survival, infection treatment, Outbreak loot and XP. Effects compose with FieldKit's existing owners, with bounded combined modifiers. Some activate only during verified free roam, with the relevant modules and switch settings enabled.
- **Prestige:** at level 1000 by default, press P/right-stick click in the talent screen twice to confirm. This resets XP and level to 1, retains the existing attributes and available attribute points, all purchased talent ranks, points, gear and backpack, and starts another talent point cycle. Up to 10 prestige cycles; custom title and counter. Each cycle can earn another 205 talent points. The XP cap, prestige level, maximum prestige count, starting points and interval are independent configurable values; do not set the prestige threshold above the progression cap unless raising the cap too.
- **Respec:** press R/X (Xbox) or Square (PlayStation) twice. Talent ranks refunded at their actual purchase cost; $5,000 by default using the selected wallet/BUCK ME source. One free respec per cycle at level 500 or higher. No inventory or attributes are reset. Excess carried weight or ammo after respec is retained; further pickups are blocked until below the new limits.
- Settings: edit `scripts/lib/fieldkit_talent_config.luau` before launch to enable/disable the feature, control points, prestige, cost, category/individual talent availability and effect caps. Talent-specific F6 slider controls are not included in this release; existing F6 progression/combat/Outbreak controls still apply. The upgrade creates a `.pre_talents` copy of the original character progress blob before first migration and a `.backup` before respec/prestige. Corrupt/unreadable primary data fails closed rather than creating a new progression ledger. Restore your saved pre-install files for rollback; no automatic backup recovery UI.
- **Street Thrash appearance trials:** the user-supplied Leonida reference contains model identifiers `ag_beuz_m_00`, `ag_beuz_m_01`, `ag_beuz_f_00`. FieldKit's own horde spawner can request them through VISE for new actors (55% alternate-pool attempt rate). Eligible candidates must be valid, stream successfully and pass the existing actor checks. Ordinary civilian fallback remains; minigame scope/streaming may prevent these appearances working outside the minigame. Optional UFO candidates remain disabled by default. No original executable code or assets from Leonida or GTA VI are included.

See `docs/TALENT_STATUS.csv` and `docs/TALENT_CATALOG.json` for every talent and its exact implemented behavior or reason for exclusion. See `docs/TEST_REPORT_0.9.8.txt` for offline checks. The 0.9.7 native ASIs are unchanged. Live Vodka gameplay, native effect confirmation, new model streaming and the full Luau host regression suite have not been run on this machine.

## 0.9.7 — Larger hordes and optional appearance pool

- Enable **Outbreak → Horde encounters** and **Replace lost infected** in F6 or the pause menu. Set Minimum nearby infected to 15–20 and Maximum active zombies to 60 (or 80 if performance allows). Existing saved settings are retained; no surprise activation.
- Horde mode now targets 16 nearby infected between surges and 35 during a surge, or the configured minimum if higher, subject to the active limit. The first surge starts after 15 seconds, lasts 45 seconds, and repeats roughly every 90 seconds.
- When ambient conversion cannot fill the target, the script attempts to stream and create additional normal civilian peds on unobstructed road positions at 32–42 m stand-off. Up to 24 extra living horde actors by default; one accepted creation at a time, coordinated with emergency-service spawning. The script confirms a new matching human, non-mission actor before treating it as an infected. Extra actors use FieldKit's existing blood, unarmed AI, XP, loot and variants. They are not copied or extracted game assets.
- No new spawns when the infected population is zero, the configured cap is reached, the player is sheltered, the scan is stale, or the creation API refuses the request. Actor models are validated at runtime. Nearby streamed ambient actors may be fewer than the configured target, so 35 or 60 is not a guaranteed live count.
- New HUD counter shows confirmed living horde reinforcements; vise.log reports `Outbreak horde:` lines. Native progress bridge still enumerates up to 64 ambient peds per scan; separately confirmed reinforcements can be retained in the internal list up to 96 entries. Per-tick work stays bounded.
- Optional appearance config: `scripts/lib/fieldkit_horde_models.luau`. No identifiable Street Thrash zombie model was found in the supplied VISE and Modmee catalogs, so the Street Thrash list is empty. If a confirmed model name is found, add it to `streetThrashModels`. The provided UFO-related candidate names are not verified alien models; turn on **Experimental UFO appearances** in F6 or the script-rendered pause settings (default Off). The config file also supports an explicit opt-in. A valid model is not proof of the intended appearance. Invalid models fall back to ordinary civilian models. No minigame assets are ported, no alien event is introduced, and no original game assets are redistributed.
- The previously compiled four ASIs remain unchanged; the script-side settings still operate through the existing 0.9.6 native fallback. Its older description may still refer to ambient hordes and it cannot display the new experimental UFO toggle; the Luau F6 and normal pause menus can. This release is source-validated and the new Lua-compatible queue was tested offline; live VISE creation, appearance and crowd performance are unverified.

## 0.9.6 — Emergency response & panic

Open **F6 → Outbreak** or **Esc → FieldKit → Outbreak**. Turn Outbreak on, turn **NPCs obey traffic laws** off, and set **Traffic chaos intensity** to 3 (Extreme). Leave Police/Military infection off for organized emergency and military response. New settings:

- **Infected movement rate:** 2× by default; **Boss movement rate:** 4× by default (1–4×). Adds a native movement-rate override to repeated unarmed pursuit tasks. Fast and boss variants request sprint movement blend. The engine may clamp the speed or interrupt movement during attacks, obstacles and animation transitions.
- **Civilian panic:** unarmed survivors near infected receive repeated advanced flee tasks and sprint blend requests. Armed and configured defensive survivors may still fight.
- **Crowd panic sounds:** five local excerpts from two user-provided recordings (three crowd-panic clips and two zombie-crowd clips). Plays around groups of fleeing civilians near infected, rather than constant looping. Uses the same distance/pan and sound volume system as existing zombie voices; crowd cadence is independently capped.
- **Traffic chaos intensity:** 0–3, default 3. With traffic laws off, faster emergency escape routes, more frequent route refreshes, reduced avoidance, density requests and bounded forward-speed recovery for stalled, intact road vehicles. Real collisions remain enabled. Exact crash frequency is engine-dependent; no random forced explosions.
- **Ambulance response:** up to two ambulances approach outbreak areas with sirens and fast route requests.
- **Police response:** up to two police units attempt road interception of infected, not the player. Stock AI and collisions remain in control.
- **Fire truck response:** one fire truck prioritizes observed burning vehicles, and requests local fire suppression when it reaches the fire. No arbitrary ignition or global fire removal.
- **Military checkpoints:** one military vehicle attempts to hold a nearby valid road position, and up to two reinforcement guards hold or fight nearby infected when available. This is a vehicle-and-ped checkpoint, not a constructed barricade; guard equipment depends on the loaded game model.
- **Emergency reinforcements:** on by default. Reuses eligible ambient service vehicles before requesting extra crews and vehicles via supported VISE creation natives. One creation job at a time; model, location, and driver seat must be confirmed before enrollment. Off means ambient units only.

The HUD counts assigned EMS, police, fire and military units. See vise.log for `Outbreak response:` messages. If native spawning, nearby vehicle discovery, model loading or route tasks are refused, the corresponding service may not appear. Emergency units are released when disabled or streamed too far away; late accepted creations may remain ordinary ambient entities. The new native bridge and settings require the full ZIP. This release is tested offline against a mocked VISE host, not in a live game session.

## 0.9.5 — Zombie sounds

Four supplied MP3 recordings are trimmed and edited into ten mono PCM sound effects, shipped with an original Windows audio bridge (fieldkit-audio.asi). These are the user's supplied effects, not game audio or newly generated sounds.

- Regular walkers use two longer vocalization excerpts; faster infected use short growls.
- Female infected use four separate screams. Elites and bosses use a deeper version of the supplied growl.
- An observed infected death requests one of two dying sounds, once per corpse. Distant or sheltered actors are silent.
- Randomized-looking, handle-derived per-actor cooldowns and a shared 0.9 s minimum interval keep groups from all shouting together. The mixer has four simultaneous voices and gives death clips priority. Sounds within 40 m attenuate with distance and pan left/right relative to the active camera at the moment of playback. This is stereo positioning, not continuously moving native game 3D sound; stock NPC voices are unchanged.
- **F6 → Outbreak** (or **Esc → FieldKit → Outbreak**) → scroll down to **Zombie vocalizations** (default On) and **Outbreak sound volume (%)** (default 70%). Zero mutes. Opening FieldKit/phone UI, disabling Outbreak, or stopping script ticks silences the mixer. Safe interiors are quiet when enabled; a heartbeat stops queued sound after about 1.2 s if the script stops ticking.

Installation: copy the new folder with its numbered WAVs in addition to all four ASIs. Watch for "FieldKit Audio: ready (15/15 clips, Windows stereo mixer)" in vise.log. If there is no line or it reports initialization failure, verify the ASI and asset folder are in the active VISE plugins directory and that a Windows default playback device is available. Missing audio files or unavailable audio output do not stop the rest of FieldKit. This uses the default Windows audio output and its per-app mixer, independently of the game's internal volume settings. Test in the actual game; the Windows playback/device and spatial results have not been verified there.

## 0.9.4 — Retained Outbreak improvements

- **Blood:** full-strength game damage pack, explicit damage-pack override, native blood-status checks and retries, optional nearby blood pools, and a crimson highlight fallback when the game does not confirm the pack. Elite and boss colors remain distinct.
- **Infected population:** a configurable minimum of five infected within 45 m, independent of the normal 50% target. Eligible streamed actors and the maximum cap still limit actual numbers. When replacement is enabled and the minimum is unmet, requests increased ambient pedestrian density. No direct infected spawning; a density setting of 0% explicitly disables ordinary conversion.
- **Pursuit:** infected keep a target longer, close the distance before requesting melee combat, and get more frequent task updates. The weapon selection disable/holster request is checked before every combat task; infected never receive firearm combat tasks from FieldKit.
- **Panic traffic:** turn **NPCs obey traffic laws** OFF in Outbreak settings. Nearby eligible civilian road drivers receive escape routes away from the player, high cruise speed and traffic-avoidance disable requests. Normal collision and damage physics remain enabled; crash frequency is not scripted or guaranteed. Turning the setting back ON or disabling Outbreak restores the traffic flags and requests normal wandering for managed drivers, not their original exact route. Player, service and mission vehicles are excluded.
- **Faster reanimation:** nearby observed human deaths (including occupants who die in crashes) become eligible for one resurrection attempt after approximately 0.8 seconds, provided the body is outside the vehicle. The existing cap, safety filters and native success checks still apply.

Use **F6 → Q → Outbreak** or **Esc → FieldKit → Outbreak**; scroll to the bottom for the new minimum, traffic and blood-trail settings. The log periodically reports "Outbreak nearby: ... | blood confirmed ... unconfirmed ... | panic drivers ...". If infected remain visually clean, send that line and the installed game's exact build. A confirmed native blood flag is not a guarantee of identical visible coverage on every ped model. The traffic native names/semantics are still provisional and driving-style values are compatibility assumptions; live results must be checked in the game.

## 0.9.3 — Retained features

### Payment source (all FieldKit purchases)
Open F6 → Inventory → **Pay with BUCK ME**. OFF uses the wallet; ON uses the real BUCK ME bank currency through VISE's cash bridge. Applies uniformly to the inventory shop, catalog gun purchases, wholesale/black market, clothing upgrades, weapon perks and workshop ranks. The Lab and shop action labels show the selected payment account. An insufficient or unreadable balance refuses the purchase, without drawing from the other account. A rejected save refunds the same account if the debit was confirmed. A native queued weapon purchase with an ambiguous outcome remains unconfirmed rather than automatically duplicating or retrying it. Physical cash drops/collection and trade sale proceeds still use the wallet. Stock game shops, other mods and their purchases are not intercepted.

### Outbreak
Open **F6 → Q** (or Esc → FieldKit → Outbreak). Enter/A toggles; Left/Right changes selections and numeric values. Scroll down to see all settings. Outbreak is OFF by default and only runs in verified story free roam. The 50% target is approximate, within the managed streamed population. Infected are converted from streamed NPCs; optional emergency-service reinforcements are requested separately. No aircraft are introduced. The mode pauses in cutscenes and missions; F11 is the emergency shutdown.

| Setting | Options / default |
|---|---|
| Outbreak mode | Off / On — default Off |
| Infected population | 0–100%, default 50% |
| Civilian fighters | 0–100%, default 35% of unarmed survivors |
| Bloodied appearance, markers, HUD | Individual toggles |
| Infected blood trails | On; bounded native blood-pool requests |
| Zombie vocalizations | On; supplied audio for infected and deaths |
| Zombie sound volume | 0–100%, default 70% |
| Minimum nearby infected | 0–20, default 5; within 45 m, subject to cap and eligibility |
| NPCs obey traffic laws | On by default; Off requests aggressive evacuation driving |
| Maximum active zombies | 10–100, default 40; the current nearby native typically returns at most 32 peds, bridge accepts up to 64 |
| Zombie speed | Slow / Fast / Mixed (default mixed) |
| Zombie health | 1–10× base multiplier, default 1× |
| Infection | On by default; player exposure follows confirmed infected damage and persists during the current protagonist session |
| Loot probability | 0–100%, default 50%; elites/bosses improve the odds |
| Infected police, infected military | Off = fight zombies; On = eligible members may become infected; attempts to holster rather than delete existing weapons |
| Disable wanted system | Off by default; temporarily caps native wanted level at 0, restores prior cap when possible |
| Apocalyptic weather | Game / Fog / Storm / Overcast; won't override an already-active external override |
| Chaos mode | Off / On; eligible NPCs also fight each other |
| Outbreak XP multiplier | 0.25–10×, default 1×; overrides normal gain multiplier while active |
| Indoor safe zones | On; verified interiors excluded from Outbreak target and conversion requests |
| Ambient robbery encounters | On; local armed NPC confrontations with fleeing victims (not stock robbery scripts) |
| Gunfire attraction | On; nearby infected prioritize a shooting player for nine seconds |
| Night activity | On; extends target detection after 20:00 until 06:00 |
| Replace lost infected | On; newly streamed and eligible surviving NPCs can fill gaps in the target density |
| Dead NPCs reanimate | On; observed nearby ordinary human corpses receive one delayed native resurrection request; only confirmed revived actors become infected, subject to cap |
| Hunger and hydration | On; separate session meters, gradual drain and food/drink restoration |
| Level-scaled infected | On; bounded health scaling up to +150% based on character level |
| Elite and boss infected | On; deterministic rare variants, 1.7×/3× health before the base/level multiplier |
| Elite and boss glow | On; purple elites, gold bosses, colored label fallback |
| Elite ignition | On; elite/boss can ignite a nearby outdoor NPC combat target, on an 8-second cooldown |
| Horde encounters | Off; first local density surge after 90 seconds, 25-second horde window, then 120-second interval; still capped |
| Survival objectives | Off; verified player kills count toward a 10-infected objective; completion drops a rare upgrade kit cache |

Infected attack the player **or nearby NPCs**. Unarmed survivors flee or defend; armed civilians and eligible police/military fight. When security infection is enabled, the mod asks a security NPC to holster an existing weapon and waits for unarmed status before requesting melee combat. Military/coast-guard recognition covers the known ambient model IDs from the Kerosene catalog; no new military or police units are spawned. The player can use the standard XP system when damage or kills are observed; no duplicate separate zombie XP grant. Elite/boss loot may include a rare upgrade kit. Highlights are cosmetic; actual ignition is a separate native fire request, and game fire spread/material behavior is not guaranteed. No alien, dropship, furry, or similar events are included.

**Reanimation:** only previously tracked alive humans with observed death can rise, after roughly 0.8 seconds and within the cap. Observed vehicle occupants, including drivers, are tracked; resurrection waits until the body is outside the vehicle. Untracked corpses, story NPCs, other player characters, protected companions and sheltered NPCs are not manipulated. An infected corpse is not resurrected repeatedly. The engine can refuse to resurrect a fully dead or damaged actor; FieldKit does not force the matter. A native resurrection cannot be undone when the mode is switched off, although subsequent Outbreak behavior is released.

**Survival and loot:** the Outbreak HUD shows local infected/human counts, infection, food and water; optional objective and horde notices show underneath. The survival meters are independent of stock profile values and are reset when the active player handle changes or the mod reloads. Food/water can be used at full health to replenish the meters. Medkits, bandages and other FieldKit medical supplies reduce exposure; the new purchasable antidote clears it. At empty food/water or full infection, a slow bounded non-lethal health strain applies. Corpse loot uses persistent virtual ground caches in the **Nearby** tab, within 3 m. Drops can contain food, drinks, medical items, cash, or an ammo cache. Use an ammo cache with an owned firearm drawn to store up to 30 rounds of that gun's verified ammo type in the backpack, then use existing ammo transfer controls. Rare upgrade kits provide two workshop ranks for the drawn owned firearm at no charge, raising its existing rarity. No artificial native loot objects or new unique firearms are manufactured, and objective rewards require available persistent cache space. The old story save remains authoritative for backpack items.

**Blood and missing limbs:** the bloody damage pack `0xFA2CAD42` is documented for VI 1.0.2.1; Outbreak requests the full-strength pack and override, retries when the native bloody flag is not confirmed, and requests bounded blood pools. Regular infected with unconfirmed blood get a crimson highlight fallback; this does not represent actual blood. The provided GoreVI archive contains compiled plugins and global gore probability settings, not a supported per-actor dismemberment API. Random missing limbs at infection/spawn are **not yet implemented**. GoreVI can continue to process the game's normal eligible dismemberment damage. Its EasyGore/FullLimbs settings are global, not zombie-only. No GoreVI binaries or raw game-memory patches are bundled.

**Safe zones:** only buildings/interiors the game recognizes as valid receive the protection. FieldKit stops pursuing an indoor target and avoids issuing new zombie attacks on inside actors; it does not create a physical barricade or make the player invulnerable to other gameplay, natural fire or existing NPC AI. Zombies may linger or go after exterior survivors until the player leaves. If the installed native interior check refuses all reads, disable this option to test conversion.

## 0.9.1e retained changes

- **Controller:** Hold L1 and tap Triangle (Xbox LB+Y) to open or close inventory. B remains the default keyboard shortcut. On first launch, saved controller inventory binding changes to LB+Y, and the optional single-shoulder/Tab shortcut is disabled; a conflicting gameplay chord is cleared. Other settings and keyboard bindings are preserved. You can remap in F6 afterwards. The stock wheel stays suppressed when Replace Weapon Wheel is enabled; the separate optional Tab/LB shortcut can be enabled again.
- **Inventory tab layout:** the filter strip now uses available panel width, including Trade. The selected tab remains visible as filters are added or removed; Q/E and L1/R1 cycle the tabs.
- **Locker weapon equip:** Live 0.9.1d logs proved the existing weapon GUID was verified but the locker weapon had no spawned weapon object. The direct selection calls timed out and the generic inventory return `3014656` (0x2E0000) has a false low byte. For the verified stock trunk weapon slot `7A78C04D`, FieldKit now uses a dedicated native bridge to request the game’s actual take-from-storage transaction. It checks the character inventory, existing item GUID, parent container, slot, capacity and eligibility, submits one transaction, retains the native argument storage, and waits for the weapon to become available before drawing it. The item hash and live weapon-type alias are handled separately. No weapon grants, cloning or deletion. If transfer is refused or unconfirmed, FieldKit does not repeat the mutation; the stock interaction is enabled for 30 seconds. B or L1+Triangle returns to FieldKit. Other storage classes and remote vehicle trunks retain their prior bounded handoff. Live success requires confirmation on the user’s game.
- **Weapon Workshop:** tracks the actual wielded and selected weapon separately from the current attach-point utility. It locks onto your verified equipped or selected firearm when opening Lab, and preserves that firearm when the phone temporarily becomes the current utility. Utilities (including the reported item ending in 784F) cannot be upgrade targets or receive new workshop ranks. If no firearm can be resolved, the interface asks you to draw one and reopen Lab. Close/reopen Lab after changing guns. Ownership is rechecked before charging, and the chosen hash is the same one used for the displayed ranks and cash transaction. Live damage/accuracy effects use the corrected combat-weapon resolver. Native-group classification supports previously unclassified real firearms; an unknown model may still display its category and hash rather than a stock name.
- Existing settings, paid ranks, owned equipment and XP migrate. The version-7 ledger now recognizes additional Outbreak supply IDs; older builds may refuse the latest ledger. An old erroneously purchased utility rank is left in the save but ignored by Workshop and combat; no automatic refund or unrelated save rewrite.
- All earlier FieldKit features and all four Windows x64 native bridges are included, unchanged where this update did not require modifications. No separate DeepPockets installation is required.

## Controls (default, rebindable)

| Action | Keyboard | Controller |
|---|---|---|
| Inventory | B | L1 + Triangle (LB + Y) |
| Character | C | Left stick click (LS) |
| FieldKit Lab | F8 or phone tile | RB + D-pad up |
| Control Center | F6 or Esc → FieldKit | LB + D-pad left |
| Flight / land | F7 | RB + right stick click |
| Invisibility | F10 | LB + left stick click |
| Emergency combat stop | F11 | LB + D-pad down |
| Sell / Trade | G | RB + D-pad right |
| Menu movement | Arrows | D-pad |
| Confirm/action | Enter | Cross (A) |
| Item menu | RMB | Y |
| Remove/drop | Delete | X |
| Previous/next tab | Q / E | LB / RB |
| Close/back | Escape | B |
| Search, sort, favorite | /, T, V | configurable |

F6 and F11 remain permanent recovery keys. The Control Center uses fixed Q/E (LB/RB) tab navigation; up/down selection, left/right adjustment, Enter/A toggle or capture, Escape/B back. In the Keyboard/Controller tabs press Enter/A to capture a new key/button, or left/right to cycle supported choices. R/X resets bindings. The native fallback uses left/right cycling while script ticks are paused. A standard XInput-compatible controller is required in the native fallback; the Luau UI uses VISE controller input. Existing custom controller bindings are preserved except the old default RB+X Character mapping, which migrates once to LS.

## Control Center

Seven FieldKit-themed tabs: General, Inventory, Progression, Powers, Keyboard, Controller, Outbreak. Master switch and individual switches for inventory/character/Lab, phone tile, backpack, weapons, clothing, medical, shop, locker, favorites, pickup, expanded longarm carry capacity, trade, workshop, upgrades and HUD/notifications. XP can be switched off without deleting either protagonist's progress. XP multiplier **0.25x–10x**, step 0.25; cap **1,000–5,000**, step 100. Existing levels/ranks higher than a newly lowered cap are preserved, with additional XP and spending blocked until a suitable cap is restored. Native gameplay value limits remain bounded (native health/stamina etc. are not rewritten to 5,000). XP effects retain diminishing marginal increases after level 1,000. Both protagonists retain independent progression and two points per earned level.

The native pause row now uses sticky readiness rather than requiring a heartbeat that can expire while the game is paused. An independent native HUD fallback draws the seven-tab Control Center if the script stops ticking. It queues edits for the script's next tick; the standard Luau screen saves immediately. This is a revised bridge tested against a mocked VISE host, not a confirmation that the actual paused game will render it on every Vodka build.

## Inventory, locker and pickup

- Native inventory IDs such as 0xC0000002 can be signed negative numbers. Previous versions incorrectly rejected them; 0.9.1 accepts valid nonzero, non-minus-one IDs.
- Inventory merges carried weapons with catalog-matched items reported by the current ped/character inventory. Stored weapons appear in inventory and Locker. Selecting queues a confirmed native equip, using the verified original item GUID and the new stock trunk take transaction for supported locker weapons. A verified carry-limit setting requests **50 longarms** (native maximum), without overriding the shortarm/class-1 limits. Disable it to restore the stock longarm cap. This does not grant or clone weapons.
- If the engine refuses equipping a stored weapon or hides it in a remote locker container, use the existing stock locker/trunk handoff. The new transfer handles the verified current-character trunk weapon container, not arbitrary remote containers. VISE's public API does not expose a universal all-owned-items enumerator. Trunk reads use the nearby last vehicle's actual inventory when supported.
- Nearby tab retains persistent ground caches and now sweeps short-range collision probes for actual pickup objects. Select one to request PED::GIVE_PED_PICKUP_OBJECT directly, with no mod-scripted animation. Weapon-pickup validity/item identity and distance are rechecked. The game may still run its own native pickup animation or refuse the request. Detection is bounded and collision-dependent; not a complete nearby object pool.
- Native pocket cash appears in All and Pack. Right-click/Y opens custom amount, $10/$100/$1000, half or all; left/right adjusts custom amount by $1 (hold Shift or assigned boost control for $100 steps). Confirm to debit game cash and create a persistent location-bound virtual cache. Recover via Nearby. It does not spawn a physical money prop.
- Game-native Adrenaline and known medical/food counts are displayed when their item IDs are available. Existing native consumables still hand off to the game wheel because the native consume/drop transaction layout is not verified. A separate FieldKit adrenaline shot can be bought from the supply shop and used for a FieldKit health effect. FieldKit supplies stack to 10. Persistent backpack stores the mod's supplies, ammo transfers, trade goods, cash caches, and paid upgrades separately from game-native inventory.
- Shop adds catalog-matched valid combat weapons, priced by category. Purchases use the selected wallet or BUCK ME debit and VISE's native store-without-equipping give request (fit 3); ownership is checked on later ticks. An explicit refusal requests a refund; an ambiguous asynchronous result is reported rather than automatically retrying/refunding and duplicating a weapon. Check the selected account and game ownership before retrying. Unlisted utility/story items are not given.

## Lab pages

Open the phone FieldKit Lab tile or F8. Q/E or LB/RB cycles six pages:
1. Clothing (existing paid shoe jump/flight, armor, glove strength).
2. Weapon Upgrades & Perks.
3. Settings shortcuts (F6 for full Control Center).
4. Weapon Workshop (owned-firearm selector, per-hash persistent rank).
5. Wholesale Dealer.
6. Black Market.

### Combat powers

Explosive ammo now requests actual native explosions on a fresh shot, using a verified targeted entity or a short async camera collision sweep. The prior unreliable last-impact output and explosive-cheat flag are no longer relied on. Rocket blast adds blast strength and extra offset explosions to explosive ammo, not just rockets. A direct vehicle hit requests engine destruction and the game's explosion call. Storm lightning calls the game's lightning strike/flash, plus a small native impact blast and a physical impulse when a valid target is hit. Incendiary requests a script fire at the hit surface, a Molotov-type blast and native entity ignition when appropriate. Fire spreading depends on engine/material behavior. Force push ($9,000 once) applies a velocity impulse to the hit physics entity. Upgrades are throttled and safe-state gated; game mission/cutscene/menu safety restrictions still apply. Accuracy, rifle dispersion and camera-ray versus actual projectile trajectory can differ. Missed shots produce no effect. **Slow motion has been removed** (old paid bit is kept only for save compatibility; no refund/money creation).

Clothing flight keeps the smooth coordinate-controlled hover and momentum, leaves collision enabled, and requires a cleared capsule sweep before each movement. Hitting obstacles stops movement while remaining airborne. It does not deliberately apply ragdoll/crash damage. Failed or timed-out sweeps hover rather than move into an obstruction. Gravity, freeze, collision ownership and ragdoll are restored on landing/stop.

### Weapon Workshop

In the phone/F8 Lab, navigate to Weapon Workshop. Enter/Cross or right mouse/Triangle opens the owned-firearm selector; browse with up/down and confirm with Enter/Cross. The current firearm is only the initial target when verified. You can select a different owned firearm without equipping it. Ranks (0–20 each) bought with cash per point; first level costs $500, each next level costs $250 more. Lowering a rank is free, and restoring a previously paid rank is free. Damage uses an actual per-held-weapon native damage multiplier, +5% per rank composed with existing global damage tiers. Accuracy reduces the actual requested local shot-inaccuracy multiplier and composes with RPG marksmanship (no verified getter). Range can increase **only the range of FieldKit's power collision ray**, not the game's ordinary weapon ballistic range; clearly labeled. Fire rate is locked because the supplied SDK has no verified live setter. The stock weapon catalog does not expose the four absolute baseline weapon stats, so the UI uses relative upgrade ranks and explicitly labels baseline data unavailable. The listed clip/scope/suppressor/grip/flashlight rows are locked; no cash charged for unsupported attachment purchases. Use the stock gun shop for real attachments. Weapon hashes/names/base data remain unchanged, and unique/directly found weapons can use the same reversible rank effects without cloning or modifying their native definition. No verified unique-item identity is available beyond weapon hash, so rarity is a FieldKit overlay on the weapon type, not a native rarity field.

Rarity: grey 0–1, green 2–3, blue 4–7, purple 8–15, pink 16–31, gold 32+ total ranks. Pink at 16 is retained per request; gold is the additional legendary tier above it.

### Trade

Wholesale Dealer sells cheap persistent FieldKit cocaine, pills, cannabis, methamphetamine and heroin units. Black Market sells FieldKit diamonds, jewelry, marked bills and collectables. These are **mod-owned game trade goods**, not the stock game's mission/drug/collectable inventory, and do not advance collection quests. To sell, face a nearby non-police civilian (or target one) and press G / RB+D-pad right; the Trade inventory shows owned sale stock. Enter/A sells one at the listed game-cash price, and item context permits selling or dropping. The bridge selects a nearby alive human non-player non-cop and rechecks distance/eligibility on sale. It does not patch the game's native Defuse/Provoke prompt. A FieldKit prompt appears when a valid customer is found. There is no verified native Tyrone transaction, so FieldKit's civilian trading is independent of Tyrone's stock sale system. No claim is made that all stock drugs, marked bills or quest collectibles are covered.

## Verification and known limitations

- All 9 Luau source files compile and pass the supplied VISE 1.0.2.1 strict catalog validator (0 errors, 0 warnings). The new native bridge hashes were checked against the same catalog.
- Offline regression tests cover the new native locker take, materialization, signed inventory and weapon alias, false low-byte result, cancellation, refusal, retained arguments, and the reported missing direct GUID and subsequent generic equip refusal, direct GUID mode 4/mode 0/toggle, actual recorded slot fallback, native in-hand GUID identity, alternate GUID DWORD order, refusal/carry-slot safety, and controller chord migration and opening. Offline integration tests also cover model, previous save migration, transaction safety, effects/cleanup, phone lifecycle, F6/keybinds, native pause open events, signed inventory IDs, XP, upgraded ranks/rarities, wholesale purchase, police exclusion, civilian sale and exact cash drop.
- Native locker, pause and progression bridges tested against mock hosts; the audio parser/mixer and supplied clip decoding were tested offline. All four shipped as Windows x64 ASIs. No GTA VI/Vodka runtime is available here. Actual in-game pause rendering, locker ownership/equip, shop giving, pickup behavior, collision flags, lightning/fire, and vehicle damage need live confirmation on the user's game. No unsupported raw game memory patches are used.
- Native profile fields nutrition/calories/sleep/body-fat/weight kg are still not exposed by verified read methods. Existing profile shows true available values. XP coverage is still limited by verified observed nearby/aimed ped damage/deaths and story advancement inference/manual quest confirmation; it is not a universal game event hook.
- Controls are keyboard/controller menus, not full mouse-drag interaction. Selected-account payment operations and native effects are requests whose runtime results may depend on the build.
- Avoid running other mods that modify the same carry caps, invulnerability/health, shooting modifiers or pause entries. If a gameplay modifier sticks on exit, restart the game. Back up your save before testing.

The supplied previews depict earlier screens, not current in-game screenshots. Source, tests and licenses are included. 

## Native locker bridge build and diagnostics

Build from the package root with Zig 0.14.0: `zig cc -target x86_64-windows-gnu -shared -O2 -s -std=c11 -I native/include native/fieldkit_locker.c -o plugins/fieldkit-locker.asi`. The source and MIT notices are included. The pause bridge has been rebuilt using the expanded settings schema; the progression bridge is unchanged. For locker troubleshooting, look for `native trunk take requested`, `storage_transaction_accepted` and `native trunk weapon ready` in vise.log. These are distinct from a confirmed in-hand equip.
