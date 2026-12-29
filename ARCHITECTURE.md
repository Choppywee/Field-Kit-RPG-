# FieldKit 2.1.0 — Korean localization (한국어)

Korean is the ninth supported interface locale (saved ID 9; the original IDs 1–8 are unchanged). In-game choose Settings → Language → Interface language → 한국어. Setup provides option 9 or the command-line locale ko-KR (alias ko). Korean is opt-in; existing languages and settings remain selected during normal updates. The Korean dictionary covers 1,845 entries, including all 1,311 unique existing base/expansion translation keys plus 534 additional entries, notably Settings descriptions and Fractured controls. 1,715 static Korean label rasters and a separate OFL Korean font subset with 655 bitmap glyphs support native-atlas-independent rendering and dynamic numeric text. The original eight-language files and all other shared art are unchanged. Legacy English-only item names, some unregistered status/details, authored narrative, external mod labels, and user-generated names may remain English. Translation has not been reviewed by a native Korean speaker or tested in the live Windows game.

The existing add-on manifest API v1 remains compatible. The optional `ko-KR` field can be supplied on display name, description, and recipe names. Older eight-language JSON manifests remain valid and unchanged; Korean uses the built-in translation for known English labels and otherwise uses English. New optional Korean strings must use glyphs from the bundled subset. Copy custom manifests into the new release and re-prepare as usual. No gameplay functionality or save structure changes other than accepting language ID 9.

# FieldKit Inventory 2.0.1 — Add-ons switch consistency

The Add-ons manager now uses the exact shared FieldKit Settings toggle renderer for master, individual local, and cooperative mod switches. A confirmed ON is green with its knob at the right; OFF is red with the knob at the left. The localized state label remains visible. Confirmation, waiting for acknowledgement, refusal and conflict are neutral statuses, not misleading switches. Recipes, refresh and external menu actions remain action rows. This is a presentation-only patch; no add-on API, limits, state ownership, storage format or installer behavior changed.

# FieldKit Inventory 2.0.0 — Add-ons Framework

**Settings → Add-ons** introduces an opt-in, data-only extension framework and cooperative VISE mod discovery. Developer manifests live in the release's `addons/` folder; run `FieldKit_Prepare_Addons.bat`, then normal Setup and restart. Local add-ons use one existing package registry and zero additional script slots, have enforced size/capability limits, require localized text and explicit per-manifest approval, and craft through the existing backpack transaction. The supplied Supply Workshop is disabled by default. Existing SDK UI Kit mods can expose their menus; adapter-enabled mods can report and accept a targeted feature toggle. No arbitrary script execution or forced mod unloading is provided. See FIELDKIT_2.0_GUIDE.md and addons/README.md.

# 1.9.0 farm architecture

fieldkit_farm contains fixed catalogs, bounded 72-slot records, crop care, irrigation, herd breeding, worker assignment, deterministic rotating tick priorities, and capacity-checked harvests. fieldkit_farm_ui owns only transient focus, selectors and confirmation quotes. Colony owns persistent state; its existing copy/encode/decode/valid paths carry sparse X8Y records. The existing 30-second free-roam settlement coordinator advances agriculture in the same copy/commit transaction as colony consumption and companion sampling. All farm purchases use the existing exact-debit/save/refund path, with preflight capacity and same-account quotes. No native changes, new installer paths, global timers, extra actor pools, or replacement to existing roles. Artwork remains in shared fieldkit_assets/settlement. Localization extends the existing eight-language tables and regional glyph/raster assets.

# 1.8.3 settlement armament

C.settlerActions, C.settlerTraining and C.settlerArmCost are shared across the existing settlement input and presentation. The new weapon kit sets the existing persistent armed flag via purchaseUpgrade; it does not mint a player weapon. Cache equips consume a single existing supply. Screen/section/character transitions clear the confirmation quote. The existing C.strength calculation and save schema are untouched.

# 1.8.2 shared presentation and loyalty

fieldkit_polish centralizes original art, stat cards, icon selection and lower tabs without owning game state. fieldkit_party_loyalty is party-manager-owned, scopes native relationship and event blocking to claimed actors, and verifies friendly relations before accepting law hires. It never changes global wanted state. Karma HUD is a missing-field default-on preference with no save-schema change.

## 1.8.1 localization

The existing Settings translator is still the shared entry point. fieldkit_locale180.luau holds eight-column UTF-8 phrase rows, with numbered substitution slots and a bounded 512-entry dynamic lookup cache. fieldkit_locale180_art.luau indexes generated local images. Shared font subsets and glyph sources provide atlas-independent fallback. Colony and expedition pages supply optional width budgets to the existing text renderer. No localized text is persisted as an item or state ID. tools/build_locale181.py and tools/build_cjk_glyphs.py reproduce assets from Noto CJK OFL fonts.

# 1.8.0 integration

FieldKit_colony contains bounded save rows, FX quotes, simulation and exact stash transfers; fieldkit_colony_ui presents new local subtabs and coordinates transactions with the existing backpack publisher. Foreign balances use integer hundredths; temporary ATM receipts persist before native cash edits. Settlement simulation shares Factions diplomacy and PowerGrid energy, but has distinct abstract sites. Trade firearm stash membership tags existing weapon IDs without cloning loot metadata. Companion profiles share the character ledger and the existing Party and Expedition runtimes. Fall protection tracks native flag ownership and velocity before regional medical updates.

# 1.7.8 settings visual integration

- fieldkit_toggle_ui is a shared, pure drawing helper. Control Center passes actual boolean state; draw labels/knobs using the existing text/rectangle primitives. Action, unavailable and numeric rows retain their previous rendering.

# 1.7.7 integration

- fieldkit_powergrid owns generator/battery source, charge, capacity and shared prepaid energy reservations. Hideout and industry use the same reserve path; HB,count,charge,enabled is an optional character ledger record. Battery purchases and charges use shared backpack copies and commits.
- H.confirmRefill binds missing units, price and payment account to a confirmation; automatic reservations are suspended while the base tab is visible.
- fieldkit_glyph_renderer uses lazy regional glyph tables generated from bundled OFL font subsets. Existing exact image labels stay first; unsupported characters fall back visibly. Settings.clearBindings clears one device only with access/navigation guard.

# 1.7.6 telemetry and fuel integration

- fieldkit_progress owns paired entity/ped health reads and cap reconciliation, uses existing companion/outbreak entity setter ABI only after a confirmed cap difference, preserves the original ped baseline, and reports unconfirmed native requests. fieldkit_character_stats consumes published native data and renders two independently focused panes with original lines/rects. Focus read is separate from eligibility for writes.
- fieldkit_hideout.H.confirmRefill is the single paid-refill path; all base/industry entry points route to it, through X.purchaseUpgrade and published backpack commit. fieldkit_industry holds only new auto reservations for a ten-second active-gameplay grace; no new persistent fields or changes to receipt payouts.

# 1.7.5 Character and intelligence integration

- fieldkit_character_stats: shared critical formula and readback-gated damage on existing combat observations; five read-only detail pages consume current effect snapshots. fieldkit_progress owns native vitals and attributes; fieldkit_powers owns movement/armor; fieldkit_combat owns weapon modifier calculation. No parallel progression ledger.
- fieldkit_intel: bounded modeled district timeline with separate actual faction claims/losses, surveyed presence and confirmed death counters; fieldkit.intel.v1 storage. Uses existing warfare and death callbacks.

## 1.7.2 — GPU racks and station views

The industrial registry defines stable GPU indices, IDs, prices, simulated watts and rates. IP continues to store total GPUs/active frozen receipt; IG rows store typed installed counts and the remaining total represents legacy GPUs. The original backpack encoding, shared inventory copy/commit and receipt journal remain authoritative. I.rig computes bounded payout and fuel. H passes its original methods to I's station UI; scope filters existing recipe/job rows, while Module Batches calls original facility upgrade/start/claim. No new scheduler or bank implementation.

## 1.7.1 — Retired native pause entry

The modern overlay and its Settings renderer remain the only FieldKit full interface. The former fieldkit-pause ASI and fieldkit.pause event bridge are removed. Independent native Display options and phone integration still use their existing registration functions. The installer removes the obsolete ASI by exact owned path; no save migration.

## 1.6.0 faction warfare

`fieldkit_factions.luau` owns the existing actor registry affiliations, character standings and territory claims, plus ten symmetric human faction pairs in `fieldkit.faction_war.v1` (FKWAR1). Original `fieldkit.factions.v1` (FKFAC1) remains unchanged. Diplomacy uses the existing Outbreak scan, at most one local update per 30 active seconds, and confirmed native death attribution. No new actors, loops, native bindings or independent transactions. Existing `targetFor` consumes `opposed`; finite native combat leases re-evaluate after ceasefires. Territory capture requires a wartime enemy while warfare is active. Existing contract captures and player-hostile recruitment/defense remain authoritative; the contract screen displays target rivalry. Infected and Forsaken/Sanctuary are immutable. New UI state and notices are not save-critical.

## 1.5.10 installer discovery

The installer collects local candidate roots from configuration hints, fixed drives and selected folder layouts. Read-only bounded traversal uses case-insensitive deduplication and checks the existing VISE DLL and INI, refusing reparse points. Explicit root overrides discovery; multiple targets require selection. Files still route through configured VISE directories and existing exact manifest, backup and rollback functions.

# 1.5.9 QA fixes

Backpack.persistedCapacity(p) centralizes the maximum allowed previous earned capacity, including persisted Hideout storage; it is used only by the decoder and reserved transfer completion. Backpack.capacityNow remains authoritative for newly acquired items. Settings.defaults validates automatic/default bindings against saved user bindings and restores required access only if both devices are unbound. A one-time keyAudit159 marker persists the repair; F9 recovery yields to another assigned gameplay binding. The localized draw path releases pushed fonts even when drawing refuses and allows normal fallback.

# 1.5.8 input and localization

Settings.defaults migrates B/Shift inventory bindings once using setBind collision validation, saves inventoryKey158 with the existing settings_v1 object, and preserves subsequent user selections. Build I (raise) remains scoped to placement. Native pause plugin receives the saved settings snapshot. The compiled recovery-only fallback retains its old pre-snapshot default and English text.

Shared phrase keys and cached raster label mapping are extended without changing item IDs or locale indices. Known dynamic numeric/currency headings translate while values and custom names remain unchanged. Font subset builder preserves earlier glyphs and all translated Chinese/Russian characters; font sizing rounds down after fitting.
Traditional variants load lazily from fieldkit_hant.luau. ICU conversion is the initial basis for existing localized phrases, with separate Taiwanese and Hong Kong/Macau terminology mappings and manually authored navigation labels. Each uses its own Noto CJK TC/HK glyph face, raster assets and font cache keys. Setup IDs 7 and 8 append to the existing six.


# 1.5.7 camera and input

Bodycam uses SDK-documented spine/head/arm indices, bounded relative pose sampling (20 Hz, plus sharp turns), the existing native look rotation and armed/shooting checks, a single optional asynchronous capsule check, and a scripted camera handle exclusively owned by the existing camera controller. No mesh or animation writes. Pose/obstruction failures release the camera. Three profiles apply only rig options, and preserve the master enable and visual overlays.

New input actions use existing saved bindKeys/bindPads tables. Scoped talent, shop, building and tab actions reuse the existing input router. Legacy native pause fields use only the fixed nativeActions prefix; new bindings are available through the full Luau settings interface.

# 1.5.6 talent presentation

Only the rendering portion of fieldkit_talent_ui changes. The existing ledger and registry remain the authoritative source for every rank, gate, cost and effect. A read-only context callback uses Settings.fitLabel for localized width fitting. Talent input, selection, search, filters, pagination and actions remain unchanged. Existing shared artwork and native plugins retained.

# 1.5.4 integration

Hideout uses H.defs as the shared registry for grid bays, module selector, recipe and prerequisites. One optional HF record (1–50) persists tank fuel in the per-character backpack ledger; omitted is zero. H.refuel atomically copies and commits pack consumption plus tank addition. H.start consumes tank fuel and recipe materials in the same copy/commit. Map draw uses a shared original PNG; fallback remains functional without imagery. Store overview() is the common back path. Medical M.cell and M.treatmentMove share the rendered grid and sparse navigation; region focus never consumes supplies.

# 1.5.3 additions

The existing backpack ledger now delegates optional EX (expedition), HO (hideout), VR (vendor reputation) records to small modules. All reuse B.copy/encode/decode and existing atomic published save-bank paths. The Party store owns actor identity; Expedition controls temporary assignment exclusion and staged cash/weapon reward receipt. Hideout uses the item definitions, capacity, normal cash charge and production journal. Store selects specific vendor category and assigns reputation only after confirmed transaction. Reputation never writes native profile/karma. Bodycam owns a scripted camera handle or VISE view ownership, and releases in unsafe contexts. UI uses existing tab navigation and shared imagery. No new native binary dependency.

# 1.4.6 integration

- Radiation owns only its weather lease, bounded NPC batch, and 256-entry lifetime-of-entity environmental death ledger. The shared backpack still owns dose and filter records. Outbreak guards conversion/reanimation and reward callbacks; Progress excludes environment-attributed damage/deaths. Nearby scan remains shared.
- Pool fallback holds sampled ped occupancy and effective density; no entities are created/removed by that check. Music uses known radio state when available. Settings.scroll is shared by normal and protected story view.

# 1.4.5 radiation and UI integration

- `fieldkit_radiation.luau`: shared gear and supply definitions, optional RD/RF save extensions, five-second exposure, runtime weather ownership, UI meter and Codex. Backpack owns persistent exposure/filter state; gear owns respirator entitlements and equip. Medical strain hook distinguishes environmental HP loss from combat.
- `fieldkit_screen.luau`/settings: centralized per-tab color and translated width measurement using exact local raster widths or UTF-8 fallback. Existing input routing and tab IDs preserved. Mission review temporarily grants only Medical the existing pack-action guard after safe actor and control checks; other protected actions untouched.

# 1.4 Contracts integration

fieldkit_contracts owns the data-driven board, validated snapshots, tracking and state machine. Backpack encode/decode/copy handles optional CT/CA rows; no new independent currency/store. Outbreak checkLoot reports confirmed deaths once before corpse cleanup and faction/loot processing. Existing Frontier validates positions and Map owns only the tracked blip. Rescue temporarily excludes its validated ambient actor from conversion/recruitment; finite follow tasks expire on unsafe transitions. Response supplies verified drivers/vehicles; faction cells use the existing persistent territory ledger. Cash reserve stage is persisted before native credit; exact balance readback confirms payout, and an ambiguous receipt is never retried. The Contracts settings are Luau-only so the legacy ASI settings snapshot stays unchanged.

# 1.3.2 protected story UI

fieldkit_screen owns hotkey edge/debounce, primary requests, safe-state checks and protected story navigation. Main caches actual mission state once per tick, separately tracks cutscene state, and routes unsafe story input through read-only review rather than live action handlers. Scripted gameplay safety remains independent. Native pause settings retain the existing handshake. Protected Codex artifact navigation explicitly rejects equip. Existing native ABI and save schema unchanged.

# 1.3.1 Medical treatment UI

fieldkit_medical centralizes actions and supply alternatives. fieldkit_trauma.T.consume accepts an optional anatomical target for direct burn/wound infection treatment; the ordinary inventory path remains automatic. Main useSupply validates the selected target before committing a transaction, retaining existing effect cooldowns and persistence. No new save fields or native API dependencies.

# 1.3 integration

- fieldkit_implants: centralized 8-slot/5-tier registry, stable local IDs, IM/IA per-character save records, validation, shared transaction API, original UI and shared icon assets. Research merges enabled implants into existing cached bonus calculations, with shared caps.
- fieldkit_trauma: MX/MY records augment existing body region ledger, supplies and drug effects. Existing injury and Outbreak callbacks separate known survival damage from wound creation. Healing uses the existing transaction and health verification paths.
- fieldkit_weapon_purchase: verified ownership readbacks, loot-compatible grant mode, pending transaction receipt and refund for definitive refusal; attempts are scoped to active character and save generation.
- New shared assets remain outside the private VISE package; native binaries and ABI unchanged.

# 1.0.9 additions

Under packages/fieldkit_inventory/scripts, fieldkit_inventory.luau routes tick, purchase, save, UI and cleanup. lib/fieldkit_settings owns keyboard and pad actions and settings_v1. Keep Luau-only rows excluded from the compiled native schema. fieldkit_screen owns primary navigation. fieldkit_progress hosts XP drawing.
- Add validated prop candidates and parallel labels/categories to fieldkit_build. Only tracked creations are editable. fieldkit_layouts captures relative transforms and stages collision-free handles until confirmation. fieldkit_stations owns roles and validates supply types. Add role actions there. Keep copies free of UID and inventory.
- Per-character VISE storage bases109_<hex> schema 1 stores placements and zones. _backup retains the last record and _plans stores geometry. gear108_<hex> stores equipment and names, including pet_<id>. Do not restore one independently of the pack. Profile lists use chaos109 and camera109. For settings storage check the active VISE scripts/.data directory.
- fieldkit_backpack encodes BX rows and optional S rows in fieldkit.pack.<hex> story blobs or existing local fallback. Both sides of a transfer are published together through commitPack. Keep supply IDs lowercase letters and underscores. Append fieldkit_consumables group entries and keep original name-derived ID stable. For a new timed channel implement its bounded effect in update and corresponding live consumer. Avoid editing base stats. Shop quantities use fieldkit_store preview and purchaseUpgrade compensation. Existing prices use talent discounts.
- fieldkit_presets defines population fields and value vectors. Extend together with settings ranges and Outbreak live application. fieldkit_horde skips configured base spawn points. fieldkit_camera mirrors sample transforms using the supplied VISE helper and freecam ABIs. No native game camera mode is replaced by default. fieldkit_companion_ui reuses fieldkit_gear name entry.
- The installer contains staged sources. Use tests/run_packaged_tests.py for simulation. The historical flat-checkout builder is for its original release only.

# FieldKit Inventory 1.0.8 | Midnight

fieldkit_midnight.luau owns presentation and slot navigation. fieldkit_gear.luau owns pricing, character-local gear108_<hash> storage, NVG lifecycle and six-zone restoration. The host checks streaming in a copied outfit before charging through existing Shop payment code. No backpack schema change. Do not use PED::SET_PED_ARMOUR on this build.

# FieldKit Inventory 1.0.6 | Finance

fieldkit_finance.luau stores fixed-point holdings and market days under fieldkit.fin.<character> using the pack storage backend. The host binds BANK, game clock and controls. Orders revalidate the preview, save holdings and verify settlement with rollback on confirmed refusal.

# 1.0.3 Outbreak relationship registration

fieldkit_outbreak_allies uses PED::ADD_RELATIONSHIP_GROUP with u32,buf->b and a four-byte writable Luau buffer. SDK vise_game.hpp declares u32* outGroupHash32; SDK vise.d.luau documents buf as the buffer address. Require successful BOOL and matching output hash before assigning group edges or infected membership. Failure blocks only custom group writes; explicit combat and story-partner flag ownership remain independent. Request once per script lifetime.

# VISE 1.0.2 discovery correction

VISE 1.0.0 user's live log supersedes the previous assumption about the package size cap: the 256-file limit applies to the whole package. Keep every image in shared scripts/fieldkit_assets. Only manifest, private Luau sources, native plugins and their small DLL-relative audio support remain under packages/fieldkit_inventory. Storage identity is unchanged. Installer checks final projected count across existing files and exact manifest operations. It refuses an oversized resulting package, including unowned extras, rather than deleting user files. Historical 1.0.1 private-art references below are superseded.

# VISE 1.0.1 integration

Package ID fieldkit_inventory matches the old entry stem, so VISE storage still uses scripts/.data/fieldkit_inventory.json. Story blob names/schema unchanged. Package private modules use @/ imports; private art uses @/assets; shared 5,021 item icons keep old relative paths because package asset cap is 4,096. Package-native plugins use existing binaries, ABI 1.10 compatibility, and DLL-relative audio resources. Build from flat dev source with tools/build_vise_package.py. In the shipped package tests/run_packaged_tests.py reconstructs a temporary test-only flat fixture. Installer migrates exact paths, checks hashes and copies local MP3 slots only if absent.

fieldkit_tracked_spawn centralizes tracked ped submission, exact result polling and release; horde/party/pets preserve their existing model/identity/claim/cap/payment protocols. No second call on native refusal. fieldkit_pool_fallback supplies complete small snapshots only when the current bridge stalls and uses the same scan receivers. fieldkit_fracture_map manages one owned blip independently of rewards. Garage reads metadata and verifies plate writes; no global vehicle/weapon metadata edits. Ammo family prefers live GUID/ped/default native, then verified read-only SDK field; economy still uses real reserves and capacity.

# 1.0 Fractured integration

- fieldkit_fracture_config: centralized settings, tiers, difficulty tables, mutations, bounds and immutable snapshot; settings_v1 retains preferences and up to 64 marked sites. fieldkit_fracture_ui: F6 category navigation, supported read-only limits, HUD and Codex.
- fieldkit_fractured: one mutually exclusive mission, shared horde request role tags, verified death, observed HP/combat modifiers, bounded support wave and cleanup. fieldkit_outbreak applies the snapshot HP once and suppresses ordinary boss drops by encounter identity. No second mission engine or arbitrary native identifiers.
- fieldkit_weapon_loot.huntRewards uses existing registry and pack commit for rewards, funds and stats; boss reward items carry hunt/protected tags. Persistent pack FT/FS/FU/FL records, progression count separate from resettable stats. Character XP uses a persisted receipt to make retries idempotent. Journal of interrupted encounters records failure rather than restoring unsafe entity handles. Normal loot limits and prior data remain; protected reward capacity is separately reserved.
- fieldkit_outbreak_allies owns reversible group relationship/partner flags per verified entity. fieldkit_outbreak_profile samples two native score/condition pairs every 0.2 active seconds, only writes changed values, confirms readback and resets on opt-out or new story scope. Uses existing game native names from VISE 1.0.2.1 profile; documented setter shapes and exact key evidence: https://kerosene.gg/research/player/criminal-profile/ . Derived profile tier is not written.
- No change to installation paths, storage keys, native binaries, economy, soundtrack or prior item progression.

# FieldKit Inventory 0.9.9r

fieldkit_music.luau samples gameplay and station hashes at most five times per second. It reuses fieldkit.response.scan and publishes fieldkit.music commands to fieldkit-music.asi. One worker owns the DirectShow graph and pauses after a lost heartbeat. F6 overlay rows are excluded from the fixed native pause schema. Build with Zig 0.14.0 using zig cc -target x86_64-windows-gnu -shared -O2 -s -std=c11 -I native/include native/fieldkit_music.c -o plugins/fieldkit-music.asi -lole32 -lstrmiids -luuid. Exclude the import library.

# FieldKit Inventory 0.9.9q

fieldkit_codex reads the existing registries. X.ascensionPath checks native condition and level. G and H in the backpack store Grace and Angelic hashes. Existing Blessings and Demonic flags remain intact. Combat.aura runs on the held gun. Loot body handles stay in memory only.

# FieldKit Inventory 0.9.9p

Existing pack key stores inline data up to 4096 bytes. Larger saves use a 3900-byte prefix and up to three alternating .a1–3 or .b1–3 pages, published root last. B.restore checks generation via the host reader, length and fingerprint before decoding.

# Implementation notes

scripts/fieldkit_inventory.luau connects the existing unified screen and stock transaction handlers to scripts/lib/fieldkit_store.luau. The store uses fieldkit_ammo_shop.rows/find/capacity, the live ammo-type count and the existing discounted price calculation. S.presets controls quantities. Refill enumerates distinct compatible pools, checks the quote again, serializes writes and waits for two exact observations per pool. Only after final validation does X.debit charge once. A failed order attempts reverse-order restoration. Ordinary reserve boxes use X.buyAmmo and the pre-existing backpack transfer journal. No second live ammunition balance exists.

fieldkit_outbreak.checkLoot checks a bounded rotating sample and repeats on enrollment and retirement. The progress observer shares the managed handle with fieldkit_weapon_loot.death. Supply chance remains separate from ammo and the 2–3 infected weapon interval. During a pack transfer up to 256 events can wait in memory. Only committed backpack entries feed markers. Marker projection runs at approximately 150 ms intervals when visible, capped at 14 nearest entries, prioritizing screen center and distance for three expanded labels. M.display controls thresholds, scale, opacity, colors and details. F6 > Inventory controls markers and rate-limited diagnostics.

fieldkit_backpack.luau stores g ground, s trade stock, p pending native claim, o owned. The original pack key is unchanged. Schema 10 adds B and D records. B.market holds prices, Blessings by rarity, color and damage bonus. B.exchangeGun deletes the specific trade record, ranks, level and ascension and stages the reward on one copy. Sacrifice and B.ascend each commit once. Cash sale checks wallet readback and attempts restoration on a verified refusal. B.factor supplies both the item comparison and fieldkit_combat damage multiplier. Existing character, pet and conditional bonuses may change total damage.


## 1.1.2
Progression uses optional FIELDKIT_KARMA in the existing encoded ledger. Pet care uses scoped VISE storage. Settings owns language labels and shared raster/font rendering; Combat owns the ascension effects table. Helmet and vest remain independent upgrade records.

### 1.1.3 Codex reader
`fieldkit_backstory.luau` holds the complete author-provided narrative, prewraps it once, and exposes bounded read-only scrolling and chapter navigation. `fieldkit_codex.luau` renders only visible rows and routes the existing menu inputs. Reading position is session-local; no save schema, native API or gameplay effects changed.

### Collectibles (1.1.6)
`fieldkit_cards.luau` owns a data-driven 100-card catalog, rarity pools,
chance tables, browser and shared string ledger (`fieldkit.cards.v1`).
The Outbreak confirmed-death path invokes a distinct card callback after the
existing one-time loot guard and before ordinary hunt-loot suppression.
No changes to ordinary loot chances. Pending card coordinates and ownership
are committed together; a refused write leaves prior state untouched.
The update checks only pending cards at 0.3-second intervals and draws at most
four nearby projections. Pending drops are capped at 128. The original art
generator is in `tools/build_collectible_cards.py`; all 100 card PNGs live in
the shared `scripts/fieldkit_assets/cards` directory, not in the VISE package.

### Artifacts (1.1.7)
fieldkit_artifacts.luau: registry, standalone save-first ledger, shared
discovery counts, per-character equipped slot and cooldown, bounded
proximity cache projection, gallery, and health/combat callbacks.
Existing progress effects, power movement/resistance, companion loops,
Outbreak target selection/rate, weapon rarity rolls, XP calculations,
backpack capacity, and building placement range consume artifact modifiers.
All other saves and native plugin binaries remain unchanged. Drop odds
are Outbreak settings, excluded from positional native pause schema.


### Factions (1.1.8)

`fieldkit_factions.luau` owns definitions, deterministic sector/crew labels, standing, bounded occupation, validated `fieldkit.factions.v1` storage, the Factions renderer and selection. `fieldkit_outbreak.luau` assigns affiliation after its existing population finalization, consumes existing target/AI leases and reports confirmed deaths before loot or corpse cleanup. No extra population pool, entity scan, relationship group, thread, new native signature, or save format mutation. Territory majority uses the existing scan cadence; captures commit after ten seconds, at most once per fifteen seconds, with up to 256 persisted changes. Citizens aren't assigned to the infected faction just because they enter an infected-occupied sector. Infected membership derives from actual Outbreak classification. Reputation changes are bounded, committed after confirmed attribution and deduplicated per observed record life. Mission/player/group/managed actor exclusions and companion defense remain in the original coordinator. The character bind resets local state, not stored standing. New toggles are excluded from the native pause positional ABI.


### 1.1.9 recovery timer
Artifact `r:now()` validates the sandbox API `host.time.now()` (VISE runner 1.0.1 `vise.d.luau`: Unix seconds) and reuses the existing FKART1 absolute `T character deadline` ledger. Main Last Stand reuses that time source with its existing progression deadline. No wall-clock native, new plugin or clock migration. Recovery reserves the deadline durably, invokes the existing health native, checks actual readback, and rolls back the prior ledger on confirmed unchanged health where storage permits. Ambiguous outcomes retain the reservation. Cooldown status is read-only; failure retry/notice throttles are transient.

### 1.2.0 additions
fieldkit_medical.luau owns localized trauma, treatment planning, penalties and optional HUD. TR regional and VG vehicle records extend the existing Backpack codec and copy path; treatment removes an inventory unit and updates regions in one publication. Garage reuses existing payment and map helpers, never independent currency. Model/plate observations are validated; a single tracker marker is managed. No new raw addresses or guessed native damage-profile calls.

### 1.2.1 — LAZARUS research
fieldkit_research owns the registry, rates, costs, modifier projection, and both views. fieldkit_backpack registers three loot-only supplies and persists LR,branch,rank records in the existing story/local character backpack. The deduplicated infected-death callback retains artifact drops and separately commits sample caches; pending ammo transfers defer through the existing loot queue. R.advance copies and debits materials in a single verified save transaction. The artifact modifier projection is cached and composed rather than overwriting the equipped artifact. Medical and Outbreak consume the new modifiers; existing RPG combat/stamina/XP/native movement bindings handle other effects.

## 1.7.0
Industry state is encoded through the existing backpack copy/encode/decode, with IP/IB/IJ records. Shared hideout tank, active-time scheduler and job inputs are committed before outputs; native BANK payouts use a write-before-credit receipt. Gear entitlement ledger gear108_ retains existing keys, adds feet/leftRing/rightRing/necklace. Set stats are calculated from active ownership once per tick. The progress effect manager preserves HP on verified max-health writes; Character Sheet rank changes invalidate its refresh clock rather than calling it without modifiers.

## 1.7.3 power budget

fieldkit_powergrid defines per-level per-station standby, legacy batch, and recipe-slot watts. Industry configures the worst-case budget from its recipe/GPU registries and supplies telemetry via its existing tick; Hideout and Industry validate prospective ledger copies before committing new work. No extra threads, save fields, or native calls. History is bounded and character-local.

## 1.7.4 generator refill
H.refillQuote derives the missing tank units and current canister tariff. H.confirmRefill shares the quote-bound two-confirmation action across Base and Industry, copies the ledger, and calls the existing purchase callback with forceWallet=true. No inventory material or schema changes.
