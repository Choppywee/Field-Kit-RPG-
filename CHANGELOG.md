# FieldKit 2.3.0 — Garage & Vehicle Keys

Redesigned three-panel garage, all 15 actions visible, live vehicle condition and speed, persistent one-per-vehicle key cloning ($750), verified free key use, key revocation, bounded optional SDK recovery for selected saved vehicles, nine-language localization, original switch styling and controller navigation. Existing native bridges remain untouched. See FIELDKIT_2.3.0_GUIDE.md, docs/QA_2.3.0.txt and the new actual mock-render previews.

# FieldKit 2.2.1 — Stability and QA update

Maintenance release for 2.2.0: conquest odds and distributed defense, recovery status, settlement purchase and confirmation safety, long-running tick rollover, idle UI cost, and malformed add-on isolation. Existing settings, nine locales, switch styling, native bridges, assets, and save schema are retained. See FIELDKIT_2.2.1_GUIDE.md and docs/QA_2.2.1.txt. Live Windows/VISE validation remains outstanding.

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


# 1.8.2 — Settlement and party refinement

- Original pixel portraits and role-colored visual cards for settlers and companions; framed settlement facility rows, icons, actual population, attack, defense and resource totals.
- Visible bottom tabs for base operations, party and equipment upgrades. Weapon workshop/global powers and clothing/backpack navigation remain mapped to the existing local-tab controls. Upgrade lists scroll around the selected row; no changes to prices, level caps or modifier math.
- Settings → Progression → Karma HUD toggles only the bottom bar; defaults on, retains existing karma and ascension.
- Owned police and military recruits are removed from their original active NPC relationship group, assigned to a registered private party group with mutual LIKE edges to the player/partner, and have verified native event blocking. Hostile combat tasks against the player or partner are cleared; managed friendly targets are rejected. No changes to ambient law enforcement or global wanted level. If the required native relationship verification fails, the hire is refused before charging. Existing roster members are checked on deployment. Restore original native group/blocking state when releasing an actor.
- Localized new labels, status templates and toolbar hints in all eight supported languages, with regenerated regional raster and glyph fallback. Existing legacy text is not a claim of perfect complete translation.
- Existing saves, surveys, equipment, settlers, companions and all progression preserved.


# 1.8.1 — Localization hotfix

- Added 219 exact or parameterized phrases for all seven non-English locales (1,533 translated table entries).
- Added independent Simplified Chinese, Traditional Taiwan and Traditional Hong Kong/Macau wording; expanded regional OFL font subsets and bitmap glyph maps.
- Added 980 locally bundled raster labels and bounded dynamic phrase caching; translated notifications before truncation; fit long labels in their existing panels.
- Covered Bank/ATM receipts and currencies, settlements, stash, companion profiles, expeditions, and their navigation and feedback.
- No gameplay, economy, native plugin, save schema or installer flow changes.

# 1.8.0 — Settlement & banking expansion

- Added Finance Bank / ATM, verified native balance transfer, three persistent simulated foreign wallets, journal, conversion preview and conservative rollback.
- Expanded Party with owned-actor invincibility, nearer follow leash, companion profiles, specialization, injuries and squad expedition assignments.
- Added a 5–100 resident settlement, eight upgrade facilities, needs, 40 strategic faction sites, selected resident expeditions and persistent stash.
- Reinforced high-fall footwear with independent descent detection, velocity cap and scoped native damage protection.
- Preserve original FieldKit packages and existing save generations; new records are additive.

# 1.7.8 — Toggle readability

- Shared green ON and red OFF switches with a contrasting state label and directional knob in all FieldKit settings pages.
- Match generator, battery backup, mining and other explicit ON/OFF controls to the same colors. Preserve unavailable, restricted, action and slider states.
- Visual-only; no functional settings, defaults, persistence or controls changed.

# 1.7.7 — Power and accessibility

- Stabilize paid refills across Base, Bitcoin Farm and Power Grid; pause automatic new reservations during base management; quote Wallet or explicitly selected Buck Me fallback; distinguish owned fuel insertion from buying.
- Add ten persistent battery expansion slots, charging, stored-energy reserve and generator/backup controls with live power-source indicators.
- Render Chinese/Russian dynamic labels and failed image labels from embedded regional glyph bitmaps using verified UI rectangles. Extend bundled fonts and retain prior locale artwork and language settings.
- Add independent clear-all keyboard/controller rows and protect the other device’s access and navigation.

# 1.7.6 — Character telemetry and generator refill

- Health displays the actual entity maximum, requested cap and separate ped maximum when different. Native maximum reconciliation, independent baseline restoration, genuine full/partial HP preservation and bounded retry. Health-aware player effects prefer the same entity capacity.
- Independent Focus meter and availability reads; zero is valid; unknown, locked and unreadable are distinguished. No forced unlock or invented maximum.
- Five detail tabs navigate in both directions; explicit pane focus preserves rank spending/refunding and protected story safety. Original stat icons and bordered cards, fitted localized labels.
- Paid generator refill accepts confirm/context without transferring canisters; verifies full 50-unit tank, exact missing fuel pricing. Ten active-gameplay seconds before new automatic fuel reservations, with reservation notices.
- Save format unchanged. 181 portable PASS records; live runtime remains unverified.

# 1.7.5 — Character telemetry and Outbreak Intelligence

- Added five live Character detail pages, native readbacks and green upgrade indicators; retained attribute progression and artifact controls.
- Kept passive damage resistance and equipped ascension modifiers stable across main-menu navigation; fixed virtual equipment and bounded wardrobe read fallback.
- Added observed firearm critical chance/damage with verified HP loss, bounded modifiers and native-kill protection.
- Normal jump action now triggers one boost per verified native jump; flight eligibility and worn kit lookup improved.
- Added animated Intel district simulation, separately displayed confirmed death and warfare data, optional reference-map calibration and persistent telemetry.
- Added translations and font coverage for new Character and Intel labels.

# 1.7.4 — Generator cash refill

- Added Buy Refill controls to the generator, Power Grid and Bitcoin Farm.
- Exact missing fuel at existing talent-adjusted price; cash wallet only.
- Confirmation, full tank/unbuilt guards, and existing transaction refund handling.
- Preserves backpack canisters, fuel consumption, power grid and save format.

# 1.7.3 — Power Grid

- Generator ratings: 30/55/75 kW; maximum combined workload 62,025 W.
- Overview meter and Power Grid tab with per-facility usage and session history.
- New production admission checks preserve fuel and ingredients on insufficient power.
- Existing jobs, fuel economics, solar discounts, GPU payouts and saves preserved.

# 1.7.2 — Mining & station production

- Five AMD, one Intel and five NVIDIA GPUs with US launch-list-price base prices, fictional hash and power, four original hardware icon styles, and existing Wrench transactions.
- Mixed racks and model-specific removal, capacity, fuel reservation, verified Buck Me deposit and legacy-cycle migration. Legacy GPU price adjusted to $449; hash/output retained.
- Visible Open Station action and filtered Recipes / Queue / Module Batches screens. Existing production, upgrades, fuel and weapon transactions reused. Direct generator refuel in mining dashboard.
- Translated new primary headings and added new CJK/Russian glyphs and static label images; existing locale fallback retained.

# 1.7.1 — Modern menu cleanup

- Retired the native top-level FieldKit Start/pause entry, its ASI and obsolete event bridge.
- Modern main overlay, configurable shortcuts, phone tile, and independent Display settings retained.
- Installer removes the exact obsolete plugin path on updates; no save or configuration schema changes.

# 1.7.0 — Industry & Relics

- Base of Operations: 37 recipes, verified weapon crafts, industrial materials/blueprints, persistent production and GPU-powered Buck Me deposits.
- Fixed Character Sheet stat changes calling the native effect manager without implant modifiers; preserve HP across verified maximum-health writes.
- Added 19 tab symbols, optional keyboard/controller shortcuts with one accessible entry, three $1m fall-protection shoes and two 3-piece jewelry sets at Father Ash.
- Expanded eight-language interface dictionaries and CJK fonts. No claim of total legacy translation, native fall-specific immunity or actual game testing.

# 1.6.0 — Faction Warfare

- Dynamic symmetric human-faction relations, initial rivalries, fixed Infected hostility and Forsaken/Sanctuary rivalry.
- Actual local groups contest territories, confirmed faction casualties modify diplomacy, peaceful groups under shared infected pressure build alliances, and wars can exhaust into ceasefires.
- Bounded world diplomacy ledger, separate from character reputation and territory saves. Failed writes do not apply changes; malformed diplomacy disables warfare only.
- Factions matrix shows pair relation, losses, war/truce status and notifications. Existing Outbreak HUD announces declarations and ceasefires; territory contracts display current sector and rivalry. Added Codex entry and wider two-row Codex sections.
- Core new status labels translated for all eight locales. Existing spawn limits, combat tasks, allies, loot, missions, vendor prices and economy remain unchanged.

# 1.5.10 — Multi-runner installer

- Added bounded read-only runner detection, configuration hints, named selection and manual parent-folder resolution.
- Support dedicated Coroq/Kelvaroq hook folders; refuse native Linux-only targets.
- Extended runner process guards before writing and added read-only -ListRunners. Existing destination, backup, language and package safeguards retained. Gameplay unchanged apart from version display.

# 1.5.9 — QA and stability

- Fixed a valid full backpack being refused on reload when Hideout storage, artifact carry, and talent carry bonuses were combined. Reserved ammo deposit completion now uses the same earned permanent-capacity allowance. Live capacity, item limits and storage schema remain unchanged.
- Repaired collisions introduced by missing/legacy defaults (including I and F9), preserved custom bindings, recovered corrupt all-disabled inventory/settings/tab access, and kept F9 from resetting the camera when assigned to another gameplay action.
- Corrected invalid UTF-8 scalar rejection and localized font-draw refusal fallback. Added all eight languages to header-width regression checks.
- Expanded QA to eight additional standalone test files, six C-source units, exact SDK comparison, full shared PNG integrity, and 356 deterministic save corruption cases.

# 1.5.8

- Inventory keyboard default is I; saved B/Shift migrates once if I is free, other custom binds and controller defaults remain. Explicit remapping afterward is retained.
- Added 158 Chinese and Russian interface phrase keys for talents, settings, controls, shop, party, medical, implants, finance, factions and hideout. Added 315 shared localized label images, expanded Noto Sans SC from 875 to 1,370 encoded characters, and improved dynamic label translation and fitted font sizing.
- Eight installer languages, BOM, save formats and package identity retained.
- Added separate zh-Hans, zh-Hant-TW and zh-Hant-HK locale choices. Preserved legacy IDs (Simplified 2, Russian 6), added 7 and 8, and replaced the numeric appearance with a left/right language selector. 674 Traditional phrase keys per region; 1,338 regional raster labels and two regional Noto font subsets.


# 1.5.7

- Bodycam defaults to a 42 cm forward mount (was fixed 27 cm); optional adaptive animated head/upper-arm clearance, weapon-state spacing, look-direction mount, bounded retreat and angle hysteresis. Capsule obstacle checks when supported; native gameplay view during obstructed/unsafe chest pose. Confirmed VISE FPS fallback on rig failure; no mesh hiding or skeletal changes.
- Select Bodycam, Tactical FPS or Immersive FPS; profiles do not turn the feature on. Adjustable mount, 85–120 FOV, six-language camera labels, prior optical settings retained on migration.
- Audited input routing and added main-tab navigation, talent branch/filter/respec/prestige/open, quest receipt, shop sort/text-entry/ammo decrease, building scan/favorite and placement exit bindings. Existing shared menu actions serve other tabs. Native pause snapshot width/order unchanged, contextual conflict validation and access-key protections retained.
- No inventory, character, talent ledger, economy, or other gameplay save changes.

# 1.5.6 — Talent tree presentation

- Refreshed the Talents page using the shared modern FieldKit palette and blue tab accent.
- Added branch progress tracks, visible filter/search state, clearer talent cards and rank pips, and a selected-talent inspector with side-by-side rank effects and explicit prerequisites. Existing talent artwork and all real prerequisite links retained.
- Fit labels to the existing translated-width helper; existing language fallback retained. No talent registry, point economy, ranks, effects, requirements, input routing, save format or native plugin changes.

# 1.5.5

- Restricted phone suppression to actual FieldKit or Lab menus; removed it from flight and placement blocks.
- Native phone request takes priority over overlapping standalone shortcuts and idle stock-wheel replacement. No force-enabling game controls or native phone overlay takeover.
- Existing intentional controller shoulder chords, all existing features and save schema unchanged.

# 1.5.4

- Reworked Hideout into an original rectangular floor plan and bottom module rail. Constructed bays light up; locked bays dim. Live recipe, level and output state.
- Added persistent generator tank and atomic transfer of purchased fuel (1 or fill, max 50); production draws tank fuel once. Old queued batches continue, old purchased stock stays in pack.
- Shop Back returns to portrait overview and highlights the previous specialist; modal cancellation and outstanding native writes retain priority.
- Medical directional tile navigation and explicit region focus; confirmation, regional treatment and story guards preserved.
- Added six-language entries for new UI labels using the existing font fallback. No new native dependencies.

## 1.5.3 — Base of Operations, Expedition, vendors and Bodycam

- New persistent 28-facility Hideout, 84 reachable facility levels, fuel/material batches, real backpack outputs, capacity and expedition-speed upgrades.
- Ten timed companion expeditions; exact unique trade weapon and confirmed cash claims; persistent receipt protection.
- Nine original vendor portraits, specialist-filtered storefronts, full-catalog fallback, Father Ash extraction, per-character reputation and rank-based cash sale bonuses.
- Opt-in upper-torso Bodycam, VISE first-person control fallback, FOV and motion controls, native aim protection, sensor overlays, timestamp and optional manual ReShade effect.
- Codex, localized new labels and shared art; unchanged existing six native plugins and package identity.
- Fixes: hideout missing item ID detected through exhaustive recipe test, locked-room production quote, idle menu unnecessary save checks, search from vendor directory, menu regression navigation indexes.

## 1.4.6 — Native environmental effects and story navigation

- Removed the simulated screen tint; native severe weather/haze uses verified loaded presets. Existing mask filter depletion, replacement and dose persistence unchanged.
- Optional nearby non-infected ambient NPC radiation damage, guarded by classification, distance, shelter and protected entity checks; no environmental kill credit, reward or reanimation.
- Native local radio on/off query and OFF hash, plus a low-frequency actual ped-pool capacity safeguard for civilian density. Existing fallback and settings remain.
- Protected story settings keep selected rows visible on keyboard or controller, including long Outbreak list; no mutation allowed.
- Audited VISE 1.2 ABI/native declarations; retained compatibility with earlier hosts. No new dependency or save migration.

## 1.4.5 — Radiation and interface refinement

- Disabled-by-default radiation mode, configurable intensity/dust atmosphere/HUD; persistent dose and respirator filters. Four masks, two new consumables, independent loadout slot, Character Sheet meter and Codex page.
- All 18 tabs have theme-appropriate colors and locale-aware width fitting. Russian/Chinese missing tab labels added; settings labels fit available widths.
- Safe on-foot story Medical actions and confirmed paid recovery; mission navigation uses verified existing control suppression. Cutscenes remain read-only.
- Existing contract, RPG, inventory, survival and installer features retained.

## 1.4 — Contracts of Leonida

- Main Contracts tab: ten repeatable objective categories, changing offers, five difficulty tiers, up to five accepted contracts, one tracked objective, conditional map/HUD, accept/complete banners and a Codex entry.
- Actual death attribution, survivor escort, validated supply cache recovery, research materials, captured territory, response vehicle escort and boss/material operations. Existing faction, loot, Fractured and inventory systems preserved.
- Persistent progress, fixed payouts ($20,000–$2,500,000), explicit abandonment, configured Wallet/BUCK ME credit, persistent anti-duplicate receipt. Settings toggles and localized static menu labels.
- 102 packaged regression groups passed (99 baseline, three new groups); live game testing pending.

## 1.3.2 — Mission and cutscene UI access

- Separated story UI entry from live gameplay safety gates. Protected viewing uses the shared main tabs, keyboard/controller shortcuts and existing navigation. F6 opens read-only Settings; Codex browsing does not equip artifacts.
- Mission/cutscene restrictions still prevent unsafe purchases, equipment changes, world placement, and native input suppression. Live-service tabs explain why actions are unavailable; safe gameplay returns to normal on reopening. Existing wanted-only inventory opt-in retained.
- Fixed shoulder-chord hold turning into an unintended tab change. No new save fields, native binaries, artwork, or soundtrack files.
- All 99 packaged regression groups passed (96 baseline plus three story UI groups). Live runner verification pending.

## 1.3.1 — Medical treatment panel

- Replaced the four-card scrolling treatment row with a visible 16-action grid. Pink paid Heal All stays bottom right, including when expanded trauma is off. Price and selected payment account displayed; confirmation required.
- Direct selected-region burn and wound-infection treatment using existing consumables and their real inventory transactions, timed effects, cooldowns, and persistence. Added direct pain relief, concussion care, organ surgery, blood transfusion/saline, prosthetic, regeneration, reinforcement and Outbreak antidote actions alongside the original four.
- Display supply counts, availability and treatment description. Up/down selects region; left/right selects treatment; page up/down shifts four cards; Y/RMB selects paid recovery; Enter/A applies.
- No new save schema or native functions. Existing content and inventory remain intact. 96 packaged regression groups passed; live gameplay testing pending.

## 1.3 — LAZARUS Biomechanical Expansion

- Eight anatomical implant slots, 40 distinct models and original icons, five tiers each, level 1–1000, confirmed purchases and batch upgrade quotes, persistent ownership and active loadouts. New Implants page, Shop category, Codex entry and general setting.
- Implant bonuses integrate with existing Research, armor, artifacts, talent and medical systems; no competing stat engine.
- Expanded Medical: blood, transfusions, surgery, concussion, burns, infection, organ damage, prosthetic function, rare regeneration and region reinforcement, proficiency, and medical interactions for existing drug consumables. Added five treatment-item icons.
- Paid full recovery ($500 provisional balance), existing first-aid treatment retained.
- Weapon Shop transaction now uses the existing loot grant mode and verifies delivery; retains receipts for definitive failed-grant refunds.
- Known survival strain no longer registers as fresh wounds, small un-attributed running damage is filtered, and bleeding readback avoids a wound feedback loop.
- Preserves previous 1.2.1 research and prior content, native binaries, installer language choices and save paths. 94 packaged simulated regression groups passed; installer integrity and VISE package budget passed. Live runtime confirmation pending.

## 1.2.0 — Advanced Medical & Vehicle Registry

- Medical page after Character Sheet; original anatomical scanner artwork, seven-region condition, severity-based bleeding, fractures, simulated lost limbs, speed and melee consequences, targeted bandage/tourniquet/splint care and single-kit Heal All. Medical and HUD default off.
- Added tourniquets to existing Shop/Medical inventory; reused existing splint ID and normal-mode behavior.
- Free FieldKit vehicle registration and paid Standard/Advanced trackers, persistent model/plate records, map markers and last-known fallback.
- Existing backpack transaction/character scopes, six-language static labels and installer payload extended. No verified native physical player dismemberment interface.

## 1.1.9 — Artifact emergency recovery repair

- Replaced the unsupported `os.time()` dependency with the documented VISE `vise.time.now()` Unix-seconds API. Existing absolute artifact cooldown records remain compatible.
- Heart of Lazarus heals to maximum HP at 15% health or lower, with a 300-second cooldown; Phoenix Feather at 25% or lower, with a 120-second cooldown. A single persisted cooldown per character applies across both artifacts, preventing swapping/reloading from bypassing it.
- The Artifact Codex displays readiness, remaining cooldown, or clock/storage unavailability. Full-heal success is announced only after health readback; an unchanged HP readback rolls back the previous deadline when storage permits. Ambiguous outcomes retain the reservation to avoid duplicate rescues. Refusals are throttled.
- Fixed the same unsupported clock in the existing Last Stand talent (90-second cooldown and 8-second effect unchanged).
- Existing factions, artifacts, saves, balance, UI, audio settings, content, native binaries and installer paths preserved. No migration or player reset.
- 83 packaged simulation groups passed; all 59 Luau scripts passed strict SDK-profile validation with zero errors and warnings. Actual live game testing remains pending.

## 1.1.8 — Factions of Leonida

- New main Factions tab: six factions, color-coded relationship bars, nearby counts, inter-faction rivalries, current sector occupation and a 3×3 neighboring claim projection.
- Five original survivor factions gain procedurally assigned local crews and stable 240 m sectors; infected are a sixth, permanently hostile faction. Existing streamed eligible humans are tagged by role, equipment and region. No separate actor spawner or new model identifiers.
- Hostile survivors may target the player; rivals can fight or flee using Outbreak's existing finite combat tasks. Party members and base guards can respond to a hostile attack. Protected mission, companion, traffic, emergency and horde actors retain existing handling.
- Player-confirmed survivor kills cost 12 faction standing; infected kills award 2 per distinct eligible nearby witnessing faction within 45 m. Standing is character-specific, bounded to ±100 and separate from karma; infected standing is immutable. Hostile survivors cannot be recruited through ambient recruitment.
- A local majority of at least three observed members held for ten seconds can change sector control, including infected takeover. Capture writes are throttled; remembered captures and per-character standings persist in a separate validated ledger.
- Settings > Outbreak: Survivor factions and Faction warfare; both enabled by default, only while Outbreak free roam is active. Existing Chaos mode remains independent. The native pause positional schema is unchanged.
- Existing 1.1.7 features, save keys, package ID and six plugins retained. New data has independent defaults. No soundtrack file bundled.

## 1.1.7 — Artifacts of Lazarus
- 28 original artifacts (Legendary and Mythic), dedicated single Character Sheet slot, Codex gallery with locked numbered slots, ownership and equipped state.
- Shared discoveries; separately equipped artifacts for Jason and Lucia. Configurable infected drops, rarity markers, proximity pickup, duplicate counts and persistent recovery cooldown.
- Tomas’s Shoe applies +45% running rate through the existing movement controller. Artifact effects use existing health, stamina, combat, XP, pack and Outbreak functions.
- Engine-limited alternatives are documented in the artifact catalog and known issues. No unsafe native calls or unverified resurrection, underwater oxygen or infinite-ammo flag changes.
- No existing progression reset, native plugin changes or changes to the Leonida Wilds collection.

## 1.1.6 — Leonida Wilds
- Added 100 original illustrated creature collectibles and five rarity tiers (40/25/20/10/5 unique cards).
- Codex collection browser with six numbered slots per page, locked artwork, detail preview, rarity progress, collection totals and duplicate counts.
- Configurable independent infected-death card drops, including guaranteed default boss drops; stronger enemies have higher rarity odds.
- Nearby card markers and automatic 3 m collection, shared persistent ledger, duplicate count, save-first collection and bounded pending drops.
- Existing weapon, XP, ordinary loot, ascension and game-save formats unchanged. No Pokémon artwork or soundtrack bundled.

## 1.1.5
- Global powers use current character karma consistently; per-weapon ascension bonuses remain separate. Lightning respects saved intent. Explicit activation enables the corresponding effect setting.

## 1.1.4 — Power status tooltips

Clarifies ownership, karma eligibility and saved activation settings in both weapon power views. No save or activation logic changes.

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


Updated wall contact, crest handling and stamina, character movement, camera controls, density requests, five-language menu selection, 100 extra consumables and icons, temporary effects, shop filtering, manual cache drops, automatic weapon pickup and notices. Added portfolio readback checks, migration for older attribute records and local building prop discovery.


---

# FieldKit Inventory 1.0.9c — Wall and fence grip

In free roam, stand close and aim the camera straight at a wall or fence. Hold J, Xbox RB + X or PlayStation R1 + Square. Use W/S or left stick forward/back to climb or descend. Center the stick or release movement to hold. Release grip to drop. Keep pushing forward at the top to move onto a roof or over a narrow fence. Check the far side first. Landing safety is not guaranteed.

Remap Wall / fence grip (hold) in FieldKit controls. An existing conflicting game shortcut takes priority on upgrade. No equipment is required. This uses collision probes and velocity, without a new animation or teleport. Mesh gaps, overhangs, native climbing and unsupported collision geometry can interrupt grip. No player save schema changes.

Simulation checks ascent, holding, descent, clear and blocked ledges, loss of contact and ragdoll. Live controls, wall detection, ledge clearance and landing need game testing. Earlier release notes follow.

# FieldKit Inventory 1.0.9b

**One-time setup** In VISE Menu, enable Local Control Pipe (Stream Deck). This optional Windows control interface permits local commands from your Windows user account. Leave it disabled if you do not want that access. FieldKit never turns on the pipe itself.

**Switch views** During gameplay open FieldKit with F6. Under General press Delete or controller X (Square). Select First-Person View. Wait for ON or OFF, then press Enter or A (Cross) to toggle. Right requests ON and left requests OFF. Close the window to play. The mode and vehicle behavior follow VISE's current settings. The separate Leave camera to VISE control prevents competing third-person overrides. It turns on after confirmed first person. To resume custom FieldKit third person, first switch off First-Person View, then disable Leave camera to VISE.

The new Windows bridge uses VISE Menu's local control pipe, lists camera rows, matches the English First-Person View label, requests a change and reads the row again. Open the page again to refresh external changes. If unconfirmed, verify the English VISE menu, pipe and fieldkit-view.asi, then reopen Camera. The bridge never guesses a row. A live VISE connection, non-English labels, SteamOS and actual first-person rendering are unverified. Tested with simulated Luau callbacks and C parser fixtures. No structural snapping is required.

# 1.0.9 expansion preview

- Added Building, controller placement bindings, persistent character props and shelter markers, local layouts, station roles and supply transfers.
- Added eight permanent named protection items and pet roster aliases.
- Added 60 consumables, shared timed effects, shop quantities, category search and variation in ordinary infected supplies. Special rewards remain separate.
- Added three population presets and local custom profiles. Live population changes no longer force a complete Outbreak reset. Default minimum distance is 60 m. Ground loot markers default off when absent.
- Added optional scripted vehicle and foot camera controls, Vanilla and custom saves. Adjusted shared navigation for 13 tabs. Preserved the native pause binding indices.
- Fixed missing guard update dispatch. Protected stored supplies against removal and layout duplication. Capped restoration at one tracked request at a time.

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


## 1.1.2
Karma and two ascension paths, pet needs, 20 named gloves, 10,000-rank helmets, expanded Russian/Chinese labels, installer hardening, climbing changes.

## 1.1.3 — Until Death, and Beyond
- The complete author-supplied Back Story is now Codex Entry 001 and the first Codex section. All nine chapters and epilogue are available in a scrollable reader with a chapter index, reading progress bar, and held directional scroll. No gameplay or persistence changes.

## 1.2.1 — Project LAZARUS
- Added 50 named permanent biological projects across ten five-rank branches, main Research tab and read-only LAZARUS Codex page.
- Added three unique loot-only research supplies and icons, enemy-class drop rules, persistent position-bound loot and optional corpse tint.
- Integrated research with artifact modifiers, RPG combat/XP/movement, medical fracture and bleeding calculations, and infection resistance.
- Legacy saves initialize with no samples or research.
- Updated 16-tab regression, package and installer tests.

## 2.1.1 — Farm Supply Management
- Farm stock summary and context-accessible purchase/management panel; seeds, fertilizer, water, feed. Bulk purchase and independent payment account.
- Character-bound stock, configurable auto-restock thresholds, bounded eligible-tick orders with failure cooldown; existing settlement water/food fallback and optional crop boosters.
- Existing shared green/red toggle and remappable input, nine-language labels and font fallback. Existing facility, farm and add-on paths retained.

## 2.2.0 — Settlement & Territory Campaign
- Controller/keyboard settler hiring with housing caps, price quote, existing payment and refund transactions, and stable character-bound roster.
- 40-site strategy: faction-linked chance of success, first-capture supply rewards, recurring income, losses and temporary injury/recovery tied to farm work and medical care.
- Existing faction alignment controls capture risk and allied trade; Factions displays campaign holdings. Existing world diplomacy remains authoritative.
- Settings → Tabs: individual persisted red/green visibility switches for 19 main pages; Settings cannot be hidden.
- Add-ons: batch recipes (1–5) and opt-in declarative farm or settlement delivery destinations, capacity caps, strict compiler checks, developer example. Existing v1 manifests remain compatible.
- Nine-language entries, glyphs, raster labels, mock previews, new campaign and add-on tests; no new native hooks or script slots.
