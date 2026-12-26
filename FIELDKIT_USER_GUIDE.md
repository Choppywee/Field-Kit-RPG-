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
