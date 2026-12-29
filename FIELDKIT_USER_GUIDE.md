# FieldKit 2.1.0 — Korean localization (한국어)

Korean is the ninth supported interface locale (saved ID 9; the original IDs 1–8 are unchanged). In-game choose Settings → Language → Interface language → 한국어. Setup provides option 9 or the command-line locale ko-KR (alias ko). Korean is opt-in; existing languages and settings remain selected during normal updates. The Korean dictionary covers 1,845 entries, including all 1,311 unique existing base/expansion translation keys plus 534 additional entries, notably Settings descriptions and Fractured controls. 1,715 static Korean label rasters and a separate OFL Korean font subset with 655 bitmap glyphs support native-atlas-independent rendering and dynamic numeric text. The original eight-language files and all other shared art are unchanged. Legacy English-only item names, some unregistered status/details, authored narrative, external mod labels, and user-generated names may remain English. Translation has not been reviewed by a native Korean speaker or tested in the live Windows game.

The existing add-on manifest API v1 remains compatible. The optional `ko-KR` field can be supplied on display name, description, and recipe names. Older eight-language JSON manifests remain valid and unchanged; Korean uses the built-in translation for known English labels and otherwise uses English. New optional Korean strings must use glyphs from the bundled subset. Copy custom manifests into the new release and re-prepare as usual. No gameplay functionality or save structure changes other than accepting language ID 9.

# FieldKit Inventory 2.0.1 — Add-ons switch consistency

The Add-ons manager now uses the exact shared FieldKit Settings toggle renderer for master, individual local, and cooperative mod switches. A confirmed ON is green with its knob at the right; OFF is red with the knob at the left. The localized state label remains visible. Confirmation, waiting for acknowledgement, refusal and conflict are neutral statuses, not misleading switches. Recipes, refresh and external menu actions remain action rows. This is a presentation-only patch; no add-on API, limits, state ownership, storage format or installer behavior changed.

# FieldKit Inventory 2.0.0 — Add-ons Framework

**Settings → Add-ons** introduces an opt-in, data-only extension framework and cooperative VISE mod discovery. Developer manifests live in the release's `addons/` folder; run `FieldKit_Prepare_Addons.bat`, then normal Setup and restart. Local add-ons use one existing package registry and zero additional script slots, have enforced size/capability limits, require localized text and explicit per-manifest approval, and craft through the existing backpack transaction. The supplied Supply Workshop is disabled by default. Existing SDK UI Kit mods can expose their menus; adapter-enabled mods can report and accept a targeted feature toggle. No arbitrary script execution or forced mod unloading is provided. See FIELDKIT_2.0_GUIDE.md and addons/README.md.

# FieldKit Inventory 1.9.0 — Farm & Livestock

New **Base of Operations → Farm**: two 6×6 interactive grids, 12 resource types, manual care and worker automation, crop irrigation, herd breeding, persistent plots, settlement food/processed cotton bandages, wallet/BUCK ME confirmed purchases, full controller navigation, and eight-language localization. Existing six base pages and identifiers remain intact. See FIELDKIT_1.9_GUIDE.md for controls, prices, economy, and rollback guidance. All growth uses the existing eligible free-roam settlement tick; no physical crops/livestock are spawned or offline progress granted.

# FieldKit Inventory 1.8.3 — Settler armament

Open **Base of Operations → Settlers**. Each unarmed settler has a visible BUY WEAPON action and $2,500 quote. Up/down selects a settler; left/right selects one of the displayed actions; Enter/A executes it. Select BUY WEAPON and confirm twice to purchase a weapon kit with the configured Wallet or BUCK ME account. USE AMMO CACHE instead consumes one existing mixed ammo cache. The weapon kit arms the selected settler immediately in the existing settlement simulation, rather than spawning a firearm or adding one to the backpack. Armed settlers contribute increased attack and defense, as before. They can then be trained with a two-step paid confirmation; CHANGE ROLE cycles their five assignments. Rename and dispatch retain their existing remappable context/remove controls.

Deployed settlers cannot be armed or trained; select another or wait for their return. Purchases are verified by the existing debit/save/refund mechanism, and pending quotes reset on navigation, close, or character change. No save format changes. The cash price is a new balancing choice; the existing cache path remains available. All new interface labels, account-dependent text, notifications and instructions have eight-language entries, fitted widths and updated regional glyph/image fallback.


# 1.5.4 controls

See FIELDKIT_1.5.4_GUIDE.md for the current Hideout, fuel input, vendor Back and Medical navigation. The new generator tank replaces direct fuel consumption from the backpack for new batches; previously queued batches are unchanged.

# 1.5.3 update

See FIELDKIT_1.5.3_GUIDE.md for the new Shop specialist tiles and reputation, Hideout, Party Expedition and Settings > Camera > Bodycam FPS. All existing controls and prior guides remain valid.

# 1.4.6 — Native weather and VISE 1.2

See FIELDKIT_1.4.6_GUIDE.md for native radiation weather, unaffected filter use, NPC exposure, story settings scrolling and SDK compatibility. For older 1.4.5 instructions, ignore references to the removed synthetic dust tint.

# 1.4.5 — Radiation and navigation

See FIELDKIT_1.4.5_GUIDE.md for settings, masks, treatments, story-mode Medical, localization, and installation.

# 1.4 — Contracts of Leonida

See FIELDKIT_1.4_GUIDE.md for all ten contract objective types, controls, payouts, settings, limitations and verification steps.

# 1.3 LAZARUS expansion

See FIELDKIT_1.3_GUIDE.md for biomechanical implants, Medical changes, purchased treatment, and verification. All existing guide sections remain below.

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

Close the game and runner. Back up your saves, VISE data including scripts/.data and existing FieldKit installation. Extract the entire archive and run FieldKit_Setup.bat on Windows. Choose Update for an existing install. Keep your previous build and matching data backup together for rollback. Save in game after changing your portfolio.

Personal use only. See docs/WeaponSources.csv for 70 images adapted from your PDF and 47 legacy entries. Distribution rights remain unverified. Older notes below describe earlier versions.

## Controls

- Face a solid surface closely. Hold J, RB + X or R1 + Square. Push forward to climb and crest, back to descend, or release grip to drop. Use A/D to move sideways. F6 → Movement controls grip, stamina and requested civilian density. Spend character points on Run Speed.
- F6 → Camera offers first person via the optional Windows VISE Menu local control pipe. Use Delete or controller X for reset. F6 → Language selects the interface language.
- Shop → Buy uses Y or right click to cycle categories, T or right stick click to sort, slash or left stick click to search. Enable Expanded supplies. See docs/Consumables.csv for effects and prices.
- F6 → Loot defaults to sending eligible weapons to Trade. Choose Keep or manual pickup instead if preferred. Recover manual drops using Nearby. Select a supported pack stack and choose Drop to specify quantity.
- Building uses T or left stick click to refresh local props. Try J or X to copy a nearby prop when no suitable model is listed.

## Limits

Climbing estimates running drain from observed movement with a fallback. Geometry and landing remain engine dependent. Population requests can be throttled. Camera integration requires compatible VISE support and omits unverified shake, sensitivity and aiming controls. Translations cover common labels only. Effects use scripted visuals. Drops use FieldKit caches for supported stacks, trade weapons and eligible named gear. Native weapon and clothing removal remains unsupported. Missing finance records cannot be reconstructed. Scanning cannot guarantee a valid model. Weapon statistics and image coverage are incomplete.


---

# FieldKit Inventory 1.0.9c — Wall and fence grip

In free roam, stand close and aim the camera straight at a wall or fence. Hold J, Xbox RB + X or PlayStation R1 + Square. Use W/S or left stick forward/back to climb or descend. Center the stick or release movement to hold. Release grip to drop. Keep pushing forward at the top to move onto a roof or over a narrow fence. Check the far side first. Landing safety is not guaranteed.

Remap Wall / fence grip (hold) in FieldKit controls. An existing conflicting game shortcut takes priority on upgrade. No equipment is required. This uses collision probes and velocity, without a new animation or teleport. Mesh gaps, overhangs, native climbing and unsupported collision geometry can interrupt grip. No player save schema changes.

Simulation checks ascent, holding, descent, clear and blocked ledges, loss of contact and ragdoll. Live controls, wall detection, ledge clearance and landing need game testing. Earlier release notes follow.

# FieldKit Inventory 1.0.9b

**One-time setup** In VISE Menu, enable Local Control Pipe (Stream Deck). This optional Windows control interface permits local commands from your Windows user account. Leave it disabled if you do not want that access. FieldKit never turns on the pipe itself.

**Switch views** During gameplay open FieldKit with F6. Under General press Delete or controller X (Square). Select First-Person View. Wait for ON or OFF, then press Enter or A (Cross) to toggle. Right requests ON and left requests OFF. Close the window to play. The mode and vehicle behavior follow VISE's current settings. The separate Leave camera to VISE control prevents competing third-person overrides. It turns on after confirmed first person. To resume custom FieldKit third person, first switch off First-Person View, then disable Leave camera to VISE.

The new Windows bridge uses VISE Menu's local control pipe, lists camera rows, matches the English First-Person View label, requests a change and reads the row again. Open the page again to refresh external changes. If unconfirmed, verify the English VISE menu, pipe and fieldkit-view.asi, then reopen Camera. The bridge never guesses a row. A live VISE connection, non-English labels, SteamOS and actual first-person rendering are unverified. Tested with simulated Luau callbacks and C parser fixtures. No structural snapping is required.

# FieldKit Inventory 1.0.9 • Expansion preview

This is an offline test build for VISE 1.0.0. Keep your 1.0.8 ZIP. Close the game and runner. Back up story saves and the whole VISE data directory including scripts/.data. Extract everything to a separate folder. Run FieldKit_Setup.bat and select 2 for update or 1 for install. Confirm the active VISE folder. No soundtrack MP3 is included. Use a test save first.

## First session

1. In free roam open Inventory with B on keyboard or LB + Y on Xbox, L1 + Triangle on PlayStation. Use Tab or Shift+Tab and LB/RB to switch pages. Arrows or D-pad navigate. Enter or A confirms. Escape or B backs out. PlayStation face equivalents for A/B/X/Y are Cross/Circle/Square/Triangle.
2. F6 opens Settings. Q/E or LT/RT switches sections. Keyboard and Controller have separate bindings. Select a row and confirm to capture, or cycle with left/right. Use Delete or Y to restore one, R or X for all. F6 stays available. See docs/Controls.csv for defaults. Some fixed hints still show defaults.
3. In Pets select an owned pet and cycle to Rename. Type, or choose each character with D-pad left/right and add with Y. X erases, A saves, B cancels. A blank name restores the default. Names follow the roster ID.
4. In Shop > Buy search Named for permanent helmets and armor kits. Confirm twice. Equip under Armor. Scout, Vanguard, Blackout and Crown of Ash helmets grant 4/7/10/14% mitigation. Patrol, Bulwark, Ironclad and Last Bastion grant 8/13/19/26%. The two slots multiply the remaining damage. These are stat items with no model or durability. Keep Powers, Clothing and Armor enabled.

## Construction

1. Open Building. Left/right selects a role for the next model. Any validated standalone prop can represent a station. Pick a row and confirm to leave the menu. F4 enters directly. The starter models are candidates checked on use. If refused, choose Free build and copy a separate prop. Use V or RS to prioritize favorites and / to search labels. Recent models follow favorites.
2. Aim the preview. D-pad left/right rotates and up/down changes distance. Use RT/LT or I/K for height. Hold Shift or RB for precision with keyboard movement. G or RS cycles free, quarter-metre and metre grids. Green/red highlights indicate pivot checks only. Enter/A places repeatedly. N/Y cycles. J/X samples a prop. F4 or B exits. Backspace/RB+X removes the last empty piece. R/RB+A restores it when you leave placement. H/RB+LS copies the last piece and V/RB+RS moves it.
3. M or LS marks a shelter at your feet. Repeat inside it to remove the designation, leaving props intact. O/L/U or LB+X/A/B selects, posts and removes guards. Move away after posting. Guards are session-only. Under Building use Q/E or triggers for My Bases. Select a shelter, cycle Rename, Make primary or Toggle map marker and confirm. Enable Outbreak indoor safe zones for spawn exclusion. Existing enemies can approach.
4. F6 > General > RMB/Y opens Building controls. Change preview opacity, turn speed, distance, fine control, clipping checks, object and stream limits, radius, rest hours and automatic gates. Repeat to return. Disabling stops construction without erasing records.
5. Stand within 6 m of a piece. In Building press RMB/Y for the nearest object. Left/right chooses an action, up/down chooses supplies. Confirm transfers one or a stack. Retrieve supplies before removal. Moving keeps the ID. Duplicates have empty storage. A supply locker takes FieldKit supplies. Fridges take food and drinks. Medical stations take medical-category supplies. Retrieve before using from pack. Coffee makers add Black Coffee with an 80-second session cooldown. Workbenches open existing upgrades. Beds request a clock change and partial healing outside missions and nearby tracked infections. Gates lift five metres. Close from 3–6 m, then lock. Never stand under a gate.
6. In Building use Delete/X for Blueprints. Select Capture nearby with left/right and confirm a name. Stand at the desired pivot during capture. Pieces inside the configured radius are recorded without contents. Use up/down to select a plan, then Preview and adjust the group. Wait for all pieces before confirming. Exit to cancel. Rename, duplicate and delete are local actions.

## Outbreak

F6 > Outbreak > RMB/Y opens Presets. Up/down previews the next entry. Left/right selects Apply, Save current as new, Rename, Duplicate, Update from current or Delete twice. Confirm with Enter/A. Editing live values shows Modified when no saved profile matches. Built-ins stay available. The Outbreak master switch is independent. Existing players retain preferences until they apply a profile.

| Setting | Low Chaos | Medium Chaos | Max Chaos |
|---|---:|---:|---:|
| Population | 20% | 50% | 90% |
| Managed cap | 15 | 40 | 75 |
| Nearby target minimum | 1 | 5 | 12 |
| Spawn minimum | 60 m | 60 m | 60 m |
| Movement | Brisk | Mixed | Sprint |
| Rate request | 1× | 2× | 3× |
| Hordes | Off | On | On |
| Chaos | Off | Off | On |
| Reanimation | Off | On | On |
| Traffic laws | On | On | Off |
| Traffic intensity | 0 | 0 | 3 |
| Emergency reinforcements | Off | On | On |
| Night activity | Off | On | On |
| Noise attraction | On | On | On |
| Replacement | On | On | On |

Low leaves more space to build. Medium uses the original 50% and 40 cap with hordes. Max raises movement, population and traffic pressure without changing HP. Existing health, drops, boss rules, audio, other settings and missions remain outside the preset. Limits are targets subject to streamed NPCs, path checks and queue capacity. Max is the heaviest and has no measured frame-rate guarantee.

## Camera

F6 > General > Delete/X opens experimental Camera. Leave switches off for stock behavior. Adjust Foot or Car settings and turn on that view. Zero FOV follows the gameplay sample. Nonzero FOV is clamped to 15–115 degrees. Position is in centimetres relative to the sampled camera. Positive distance pulls back. Close menus to view changes. RMB/Y inside this page opens the same preset manager with Vanilla and custom entries. F9 in gameplay resets both views. A remappable Reset camera shortcut also exists. Avoid other scripted camera plugins and keep disabled if tracking, aiming or transitions are unstable.

## Supplies

In Shop > Buy search the item or category. Use left/right for 1–10 units. Confirm twice. In Inventory > Pack select the item and consume it. See docs/Consumables.csv for every base price and effect. These are fictional game modifiers. Guard contributes to resistance and Melee modifies unarmed power during eligible RPG gameplay. Satiety and Hydration slow survival drain. Infection shield reduces exposure gains. Reusing a channel replaces its prior effect. Cooldowns are per item. Timers clear on death, character change, story generation change and unload. Talents and caps can change effective values.

F6 > Inventory independently controls Active consumables, Expanded supplies, Consumable penalties and Ground loot markers. Disabling extra goods preserves owned stacks. Markers default off for new configurations. Nearby collection is independent.

## Recovery

If anything behaves incorrectly, exit without overwriting your backup. Run this version's setup option 3, reinstall 1.0.8 and restore both matching save and VISE data backups. Older versions cannot parse new supply and box records. Keep both backups together. Setup does not roll back story data.

# FieldKit Inventory 1.0.8 | Midnight

1. Open Inventory with B or your mapped controller shortcut. Nearby is the first category. Inventory opens on All to preserve quick equip. Q/E or LT/RT cycles categories. From All, go left once for Loadout or twice for Nearby.
2. In Shop > Buy, search for Helmet ($3,500), Armor ($8,500) or NVG ($12,500). Confirm twice. Native pieces must pass the outfit streaming check before payment. The Shop uses the payment source set in Settings. Purchased gear is stored locally per character. It does not unlock items in the game's own wardrobe.
3. Open Armor to put on the helmet and vest. In Loadout, move right from Primary to Helmet, right again to NVG, then right to Body Armor. Move down to browse clothing. Use RMB or Y on equipped gear to swap it. The center shows the selected item, health and native armor.
4. Select NVG and press Enter or A (Cross) to switch on. Close the menu for the green view. Repeat to turn it off. If the runner does not confirm native night vision, the GREEN FILTER label means color tint only. NVG is a functional slot without an attached goggle mesh.
5. F6 > Powers > Unbreakable body armor defaults on. A worn vest restores protection across six native zones to at least 100 total or the highest observed total. This is periodic recovery during eligible gameplay. Damage may still reach your health. Remove the vest or turn the switch off to stop recovery. Check armor means the native reading or write could not be verified.
6. On an owned weapon use RMB or Y > Rename. Enter up to 22 letters, digits or spaces. With a controller use left/right to select a character, Y to add, X to delete, A to save and B to cancel. Save an empty name to restore the original. Aliases are per character and weapon hash. Other menus can still show the original model.
7. Before relying on the update, test a purchase on a backup, check the selected account once, equip gear, toggle NVG at night and compare armor after damage with the switch on and off. Reload and check equipment ownership, names and previous progression.

# FieldKit Inventory 1.0.7 | Hunt markers

Settings > Fractured > Interface > Native boss marker defaults on. Look for a moving red map blip on each verified hunt boss. The yellow mission marker stays at the site. Neither reinforcements nor ordinary infected receive a boss marker. Boss target indicator controls the separate overhead diamond. Native map visibility and color depend on runner support.

# FieldKit Inventory 1.0.6 | Finance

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

# FieldKit Inventory 1.0.4 — Player guide

Offline story mode. Target: GTA VI game build 1.0.2.1, Vodka 0.9.2 and VISE 1.0.0 (Windows x64). Start with a backup save; this release has been tested using simulated game calls, not a live game session.

## 1. Install, update or uninstall

1. Close the game and Vodka. Back up your story saves and VISE's scripts/.data directory. Install or update your runner to VISE 1.0.0 first.
2. Extract the entire ZIP into its own folder, outside the game or VISE folder.
3. Run **FieldKit_Setup.bat**. Choose 1 Install, 2 Update, or 3 Uninstall.
4. Confirm the active VISE folder (normally %LOCALAPPDATA%\vodka; the path in vise.log is authoritative).
5. Start Vodka, load story mode and press B. F6 opens the control center.
6. Keep the installer backup. If you roll back to a previous FieldKit version, restore your pre-update save data as well as the old mod files.

Install and Update verify file hashes, migrate earlier flat FieldKit files into packages/fieldkit_inventory, back up changed files, and preserve saves, settings and unrelated mods. All artwork stays in shared scripts/fieldkit_assets. The corrected executable package has 68 total files (88 if all 20 soundtrack slots are populated), below VISE 1.0's 256-file total package limit. On update from 1.0.1, setup removes the obsolete 453 private images and checks the actual total. 1.0.3 fixes a logged Outbreak native registration failure. Confirm FieldKit appears in VISE Manager after launch. Use this installer instead of copying only the package folder. If FieldKit is disabled in VISE Manager, enable it before setup. The supplied ZIP does not contain the game, runner, or a copyrighted soundtrack. See installer/README.txt for manual recovery instructions.

## 2. Controls

| Action | Keyboard | PlayStation-style controller |
|---|---|---|
| Open Inventory | B | L1 + Triangle (R1 + Triangle alternate) |
| Character Sheet | C | L3 |
| Settings | F6 | L1 + D-pad Left |
| Party | P | R1 + D-pad Down |
| Lab | F8 | R1 + D-pad Up |
| Flight / land | F7 | R1 + R3 |
| Invisibility | F10 | L1 + L3 |
| Trade with targeted civilian | G | R1 + D-pad Right |
| Emergency stop | F11 | L1 + D-pad Down |
| Main tabs | Tab | L1 / R1 |
| Local categories | Q / E | L2 / R2 |
| Select / navigate | Arrows | D-pad |
| Use / confirm | Enter | Cross |
| Item menu | Right mouse | Triangle |
| Remove / drop | Delete | Square |
| Close / back | Esc | Circle |

Other inventory shortcuts: / search, K locker, T sort, V favorite, H holster, Page Up/Down pages. Use F6 > Keyboard or Controller to change binds. Mouse buttons operate the highlighted item; navigate with the arrows or D-pad. Main tabs share one screen.

## 3. Inventory and backpack

- Open Inventory. The left gear panel shows assigned weapon/clothing slots. The grid shows live owned items, clothing, Pack, Medical, Nearby, Favorites, Locker and Trade.
- Select an item and confirm to equip, wear or use it. Open the context menu for item-specific options (consume, drop, split cash, collect, etc.). Empty a gear slot with Remove.
- Nearby is the collection screen for supported world pickups and generated loot. Choose the stack you want.
- The locker lists verified storage items. Select a weapon to request an actual native transfer and equip. If the runner refuses, use the stock locker; displayed ownership alone does not guarantee transfer.
- Pack is FieldKit's saved storage for supplies, trade items and reserve ammo. It is separate from the game's usable on-hand ammo. Purchase capacity upgrades in Shop > Buy or the applicable upgrade panel.
- Medical supplies, food, water, adrenaline and drugs can be used or traded through supported actions. Native effects depend on the item and the runner.

## 4. Character, talents and prestige

- C opens the live character sheet. Each lead has separate experience, points and progression. The XP HUD shows progress to the next level.
- Damage, kills and supported mission completions give XP. Each level grants two points. Use +/− to allocate or review supported stat increases; the base level cap is 1,000, configurable up to 5,000.
- Talents lists the tree, rank requirements, point costs, usable effects and Prestige. Review the requirements before purchasing. Cosmetic/unsupported effects are not advertised as active native changes.
- Codex contains the full existing character, weapon and clothing talent catalogs and Ascension details. Switch local sections with Q/E or L2/R2; up/down selects one entry, left/right jumps ten.

## 5. Shop, currencies and upgrades

- Shop is a main tab, not an Inventory filter. Change between Buy, Sell, Ammunition and extraction/sacrifice sections with Q/E or L2/R2.
- Buy offers available equipment, consumables, ammunition reserve boxes and pack upgrades. Select Wallet or BuckMe in Settings if the corresponding balance is validated.
- To buy usable ammunition, use **Shop > Ammunition**, select a compatible weapon or pool, choose 10/30/100, Custom, Refill Weapon, Refill Type, or Refill All. Review the total, confirm, wait for native readback. Custom uses RMB/Triangle to increase and V/Square to decrease. Shared pools are deduplicated. FieldKit does not charge success for an unconfirmed delivery; check balances after partial/refused transactions.
- Weapons acquired as FieldKit trade stock can be sold for cash or exchanged for ascension currency. At a corpse cache use Nearby > RMB/Triangle > Collect for trade BEFORE claiming natively. Native claimed or protected guns are not sacrificed by guessing native removal calls.
- The Weapon Upgrades main tab lets you select an owned firearm, view existing ranks, weapon stats, mastery, compatible supported modifications and projected upgrades. Clothing Upgrades has equipment-specific perks, armor progression and its own talent catalog. Body armor and weapon mastery go up to 10,000; the equipped-item bonuses and every-ten-level talent stacks follow the saved gear's level.
- F8 / FieldKit Lab is another entry point to upgrades and available phone-shop functions. Esc closes a local modal. Read every transaction confirmation before paying.

### Ascension

Professional criminal profile permits Angelic Grace extraction; Irredeemable permits Demonic Blessing extraction. Eligible trade weapons pay 1/2/3/5/7/10/25 by tier. The current verified profile determines which extraction and ascension route is available. In Weapon Upgrades select a weapon and confirm the appropriate ascension twice; it costs 50 matching currency. Existing upgrades remain, and a later criminal-profile change does not remove an earned ascension. The Demonic path includes flame resistance/recovery, ignition and thorns; Angelic includes regeneration, lightning and supported stamina/Focus maintenance while active. See Codex for caps and actual runtime restrictions. An equipped ascended weapon is required for its associated effects. Do not rely on these effects to prevent lethal native damage.

## 6. Party, pets and garage

- Party: recruit Regular, Police or Military from the plus/recruit rows, review the rising hire cost, summon eligible members, level them to 100 and dismiss as needed. Actor creation is queued and requires verified world spawning.
- Pets: select a supported animal; purchase, summon, train, release or dismiss using the offered actions. Level 1–100 grants configured passive bonuses. The invincibility toggle is in Settings. Spawning depends on available models and valid ground.
- Garage: browse verified owned or available vehicles on the left and supported modifications on the right. Preview cost and confirm each upgrade. Features unsupported by the runner must not be confused with working native mods.

## 7. Outbreak

1. Open F6 > Outbreak and turn Outbreak on. Start at moderate population and active cap.
2. Choose population, minimum nearby zombies, spawn distance, speed, health, infection, night activity, police/military behavior, traffic, weather, emergency response, zombie sounds and corpse retention. Street Thrash and arcade elite switches use validated model requests with ordinary fallback where needed.
3. **Lock criminal profile** defaults ON. It captures Jason's and Lucia's exact current native scores and condition flags separately, restores unexpected changes at a short interval and stops writing when switched off. It does not make a Professional character Irredeemable, or vice versa. To change status through ordinary gameplay, disable the lock first. A new save/activation captures its own state. It runs in verified free roam, not scripted missions.
4. **Infected enemy relationships** and **Keep story partner** default ON. They assign tagged infected to a hostile group, retain the actual accompanying partner with a reversible group flag and allow them to engage nearby hostiles. They do not forcibly spawn an absent story character; scripted relationship decisions may override the flags.
5. Kill infected. Approach the corpse glow and open Nearby. Loot types have color-coded glows; protected reward caches can remain after corpse despawn. Choose collect/use or Collect for trade.
6. Turn Outbreak off to release owned hostile/partner flags, stop profile correction and stop new infected/Hunts. Earned loot is not removed. Native settings such as wanted behavior have their own toggles.

### VISE 1.0 Garage controls

Select a nearby tracked vehicle. The detail header shows the live plate, fitted mod-kit hash and group count when supported. Choose **FieldKit plate / restore** in the services panel and press Enter/A to apply the selected vehicle's FieldKit plate; press again to restore the original during that session. Native readback is required. The complete stock garage/car list and cosmetic mod application are not exposed by the verified API.

## 8. Fracture Hunts

See the automatic hunt instructions above. To register an optional site, visit it outdoors and use F6 > Fractured > Mission Configuration > Mark current Target or Illegal Operation.

**Difficulty presets** (future encounters only; preview with left/right, Apply Preset, confirm twice):

| Preset | Health | Damage | Legendary rewards |
|---|---:|---:|---:|
| Casual | 5× | 1× | 3 |
| Standard | 10× | 1× | 5 |
| Veteran | 20× | 1.5× | 7 |
| Nightmare | 35× | 2× | 10 |
| Cataclysm | 50× | 3× | 15 |
| Extinction | 100× | 5× | 25 |

Individual sliders can override these values (shown as Custom). One encounter may contain up to five bosses. Rewards are per encounter, not per boss. No overlapping encounters.

**Fractured categories**
- General: automation, repeatability, site reuse, names and tracking.
- Boss Configuration: health, damage, speed, boss count. Existing boss models/glow are used; physical enlargement has no verified API.
- Combat Modifiers: optional regeneration, sampled damage resistance, enrage, supporting zombies, and mutations Titan, Berserker, Stalker, Undying, Juggernaut, Overlord, Ravager and Abomination. Off by default; enable mutation types individually. Damage amplification uses observed, attributable surviving-player damage; lethal native hits cannot be reversed.
- Rewards: guaranteed quantity/rarity, bonus Blessings/XP, separate Demonic roll, ordinary loot and cache preservation.
- Mission Configuration: types, cooldown, spawn/activation/cleanup distances and registration. Unavailable or conflicting locations delay generation.
- Difficulty Presets: six presets and optional bounded progressive scaling.
- Interface: boss HUD, numbers, mutations, indicator, objectives, notices, previews and loot highlights. Mission map marker adds an owned world blip at an active registered site on supported runners. If refused, HUD distance/objective tracking remains.
- Lifetime Statistics: confirmed per-character completions, defeats, failures, deaths, loot, bonus XP/currency and timing. Reset Stats requires confirmation and does not erase inventory or progression.
- Performance: sampling interval.
- Diagnostics: optional rate-limited logging; disabled by default.

Settings affecting gameplay are frozen per encounter. Display changes apply live. Leaving the encounter area, death or disabling Hunts ends the encounter; uncollected saved rewards are kept if protected. Active entity handles cannot safely survive a game reload, so interrupted encounters are marked failed on reload. The saved cooldown can restart at its last stored value. Restore Defaults keeps the site list and progression.

## 9. Soundtrack

Use your own compatible MP3. With the game closed, place it in VISE/packages/fieldkit_inventory/plugins/fieldkit-soundtrack as 01.mp3 through 20.mp3. Select the slot in F6 > Soundtrack. Default volume 40%, looping, 2 s fade-in, 1.5 s fade-out and 1 s resume delay. Turn the feature off any time. Vehicles use station detection; mark venue zones for ambient music. Score-only suppression is unavailable in this SDK; master audio, dialogue, effects and radios are not muted. No MP3 is included.

## 10. Troubleshooting and verification

- Open F6 even if other tabs are unavailable; F11 is the emergency stop. Close menus and switch to a safe free-roam area before retrying unsupported actions.
- If loot is missing, enable Inventory loot diagnostics and Fractured diagnostics, kill a boss, and check vise.log for the encounter ID, spawn confirmation, death and reward registration.
- Verify the first boss's health against a standard infected, collect exactly five Legendary rewards, save/reload and check inventory and lifetime stats. Enable optional modifiers only after this works.
- Verify lock using a backup save: note the exact current profile on Character Sheet, enable Outbreak/lock, observe it after fights, switch characters and check both. Disable lock and confirm normal profile behavior. The setter shapes are externally documented but this package has not been tested in a live game.
- Verify ammunition counts before/after purchase, reload and switch weapons. If ammo delivery or equip refuses, capture the relevant FieldKit lines from vise.log.
- Do not delete your save or scripts/.data to troubleshoot. See KNOWN_ISSUES.md and TESTS.md. Report your game/runner version and log.


## 1.1.2
For the 1.1.2 controls, karma requirements, pets, upgrades and install language choices, see docs/RELEASE_1.1.2.md.

### Codex — Back Story (1.1.3)
Open FieldKit and navigate to Codex. Back Story is the first section. Read **FIELD KIT — Until Death, and Beyond**, the origin of Project LAZARUS and the Fractured. Up/Down or D-pad Up/Down scroll (hold to repeat), Page Up/Page Down scroll a screen, Left/Right or D-pad Left/Right jump between chapters. Q/E or LT/RT change Codex sections; Tab or LB/RB change main tabs. Reading position is remembered during the current session. The story is in its original English text.

## Leonida Wilds — collectible trading cards (1.1.6)

Open FieldKit → Codex → Collectibles (Q/E or LT/RT cycles sections).
All 100 entries are numbered and initially hidden. Use arrows/D-pad to
select a card; Page Up/Down moves by six. The detail panel reveals the
original illustration, rarity and copy count once picked up. Totals track
unique discoveries and duplicate copies across both playable characters.

Infected deaths independently roll for a card. Defaults: normal 5%, fast 8%,
elite 25%, boss 100%; stronger infected have better rarity odds. Walk within
3 m of a drop to collect it automatically. Nearby small rarity-colored
markers identify cards even after corpses disappear. The collection does not
consume pack capacity. No selling, card battles or external card packs are
required. Change the toggle and four chances in F6 Settings → Outbreak.
Turning off collectible drops also pauses collection; already saved cards
and pending drops are retained.

Collection storage uses a single shared VISE storage entry
`fieldkit.cards.v1`. It persists independently of character inventory; back
up VISE storage before updates. Existing saves start with an empty collection.

## Artifacts of Lazarus (1.1.7)
- Open Character Sheet, move down past Run Speed to Artifact Slot, press Enter/A
  to open the Artifacts Codex. Or open Codex and cycle sections to Artifacts.
- Move through the numbered grid using arrows/D-pad; select a discovered
  artifact and press Enter/A to equip or unequip. One slot per character.
- Discoveries and duplicate counts are shared across Jason and Lucia; each
  can equip a different artifact. No backpack space is used for artifacts.
- Walk within 3 metres of the small rarity marker to claim a drop. Gold is
  Legendary; crimson is Mythic. Default rates: regular 0.25%, fast 0.5%,
  elite 3%, boss 15%, verified Fracture boss 25%. Legendary 85%, Mythic 15%.
- Change all five chances and the artifact-drop toggle in F6 → Outbreak.
  Disabling drops pauses collection but keeps existing equipped bonuses and
  discoveries. Pending drops remain in the ledger.
- See docs/ARTIFACT_CATALOG.csv for all 28 actual effects. Tomas’s Shoe
  requests 1.45x running rate before the existing combined movement cap.
- Emergency recovery requires living critical HP; true resurrection isn't
  implemented. Infinite Magazine adds native reserve only below 30 rounds
  within verified capacity. Other engine-bound alternatives are described
  in the Codex, not advertised as original unsupported effects.
- Inventory backups should include VISE storage key fieldkit.artifacts.v1,
  which holds ownership, per-character slots and cooldowns.


## Factions of Leonida (1.1.8)

1. Open FieldKit (C / L3, or the existing inventory control) and cycle tabs using Tab or L1/R1 to **Factions**.
2. Enable Outbreak in Settings > Outbreak. Survivor factions and Faction warfare are enabled by default; you can disable either. Faction warfare controls rival human encounters. Disabling Survivor factions removes faction-directed behavior; Outbreak and its loot/XP systems continue.
3. Use Up/Down or D-pad Up/Down to inspect The Remnants, The Forsaken, The Sanctuary, The Ascended, The Black Division and The Infected. Standings are per character. At +40 or above a survivor faction is allied; below 0 is wary; at -40 or below it is hostile. The Infected are always -100 and cannot be recruited.
4. Kill infected near eligible living survivors to gain +2 per witnessing faction (within 45 m). Confirmed player kills of human faction members cost -12 for their faction. Other NPC kills, unconfirmed attribution and repeat callbacks do not grant standing. Karma and criminal profile remain separate.
5. Travel around the world to discover procedural 240 m sectors. A cell has a stable initial claim and local crew name; displayed nearby counts come from the streamed NPCs, not an offline simulation. A majority of at least three members for ten seconds can change local control, even to infected. Neighboring cells show projected claims, not native map markers. Up to 256 captured cells are retained in the save.
6. Hostile armed survivors attack; unarmed survivors may flee. Faction warfare lets rival humans fight. Existing global Chaos overrides ordinary faction target selection. NPC allies use the existing defenses, and hostile ambient recruitment is refused. Factions never automatically join your party.
7. Settings persist through the existing config; a separate faction ledger stores character standings and shared territory changes. Switch characters to see their respective standings.

Default standings: Remnants +10, Forsaken -60, Sanctuary +25, Ascended -20, Black Division -5, Infected -100 (locked).


## Emergency recovery (1.1.9)
- Character Sheet > Artifact slot: equip Heart of Lazarus or Phoenix Feather; they must already be discovered. At 15% HP (Heart) or 25% HP (Phoenix) or lower, while still alive in valid gameplay, recovery attempts to restore maximum HP. The cooldown is five or two minutes respectively.
- Codex > Artifacts: select either recovery artifact to view **RECOVERY READY**, remaining minutes/seconds, or clock/storage availability.
- Cooldowns are shared by the two recovery artifacts for each character, persist across saves/restarts, and use real Unix time. Switching characters uses the other character's separate cooldown. Unequipping does not reset it.
- Last Stand retains its own 90-second cooldown and 8-second effect, now using the same supported clock.
- No reset of existing discoveries, loadouts or faction standing is required. An immediately lethal hit may still kill the player before the periodic recovery check.

## Advanced medical and vehicle registration (1.2.0)
See FIELDKIT_1.2.0_GUIDE.md for new feature instructions, controls, costs and runtime limitations.

## Project LAZARUS (1.2.1)
Open Research after Factions, select a branch and spend samples with Enter/A. Find samples among infected loot in Inventory → Nearby. Codex → LAZARUS lists all branches and effects. See FIELDKIT_1.2.1_GUIDE.md for full rules, drops and cost table.
