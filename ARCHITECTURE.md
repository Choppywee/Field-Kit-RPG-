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
