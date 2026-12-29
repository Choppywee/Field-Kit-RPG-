# FieldKit 2.1.0 — Korean localization (한국어)

Korean is the ninth supported interface locale (saved ID 9; the original IDs 1–8 are unchanged). In-game choose Settings → Language → Interface language → 한국어. Setup provides option 9 or the command-line locale ko-KR (alias ko). Korean is opt-in; existing languages and settings remain selected during normal updates. The Korean dictionary covers 1,845 entries, including all 1,311 unique existing base/expansion translation keys plus 534 additional entries, notably Settings descriptions and Fractured controls. 1,715 static Korean label rasters and a separate OFL Korean font subset with 655 bitmap glyphs support native-atlas-independent rendering and dynamic numeric text. The original eight-language files and all other shared art are unchanged. Legacy English-only item names, some unregistered status/details, authored narrative, external mod labels, and user-generated names may remain English. Translation has not been reviewed by a native Korean speaker or tested in the live Windows game.

The existing add-on manifest API v1 remains compatible. The optional `ko-KR` field can be supplied on display name, description, and recipe names. Older eight-language JSON manifests remain valid and unchanged; Korean uses the built-in translation for known English labels and otherwise uses English. New optional Korean strings must use glyphs from the bundled subset. Copy custom manifests into the new release and re-prepare as usual. No gameplay functionality or save structure changes other than accepting language ID 9.

# FieldKit Inventory 2.0.1 — Add-ons switch consistency

The Add-ons manager now uses the exact shared FieldKit Settings toggle renderer for master, individual local, and cooperative mod switches. A confirmed ON is green with its knob at the right; OFF is red with the knob at the left. The localized state label remains visible. Confirmation, waiting for acknowledgement, refusal and conflict are neutral statuses, not misleading switches. Recipes, refresh and external menu actions remain action rows. This is a presentation-only patch; no add-on API, limits, state ownership, storage format or installer behavior changed.

# FieldKit Inventory 2.0.0 — Add-ons Framework

**Settings → Add-ons** introduces an opt-in, data-only extension framework and cooperative VISE mod discovery. Developer manifests live in the release's `addons/` folder; run `FieldKit_Prepare_Addons.bat`, then normal Setup and restart. Local add-ons use one existing package registry and zero additional script slots, have enforced size/capability limits, require localized text and explicit per-manifest approval, and craft through the existing backpack transaction. The supplied Supply Workshop is disabled by default. Existing SDK UI Kit mods can expose their menus; adapter-enabled mods can report and accept a targeted feature toggle. No arbitrary script execution or forced mod unloading is provided. See FIELDKIT_2.0_GUIDE.md and addons/README.md.

# 1.9.0 farm verification limits

Farm simulation and UI are verified in the portable mocked host, not actual VISE gameplay on Windows. Farming does not spawn or render physical world crops/animals, simulate disease or death, or accrue offline production. Food is the existing abstract settlement resource; cotton becomes bandages in Stash. Balancing (prices, six assignments per settler, 30-second cycle, three plot levels) is provisional. Existing save-size caps are preserved: additional plots can be refused in unusually full legacy saves. New sparse plot records require 1.9.0+; keep a pre-update save backup for rollback. Native-speaker translation review and live native raster rendering are not performed. Existing legacy localization limitations remain.

# 1.8.2 verification limits

The relationship-group ABI is verified against the supplied VISE SDK; the game may separately classify police models internally. No verified cop-classification setter or per-attacker damage-block ABI was available. The fix prevents intentional managed targeting and clears hostile tasks; it cannot guarantee immunity from all hard-scripted or incidental damage. Live wanted-level combat with police/military recruits still requires in-game validation. Current UI artwork and translations were checked offline, not in-game.

## 1.8.1 localization limitations

The new 1.8 expansion text, shared purchase/expedition feedback and generated glyph coverage were audited. Legacy content outside this expansion (especially user-defined names, brand names, rare dynamic messages and older item/Codex text) may still use English fallback. No actual VISE/Windows rendering or native-speaker linguistic review was performed. Unknown custom Unicode glyphs retain the existing safe fallback rather than sending unsupported characters to the native atlas.

# 1.8.0 limitations

- Banking is fictional, daily simulated FX based on public reference quotes. The ATM history is not a global purchase ledger. Native cash readback and actual protection remain to be tested in VISE. An uncertain receipt stays locked against double credit.
- Settlement campaign is strategic/off-screen; map sites do not instantiate world settlements or drive physical spawn points. Residents do not spawn as 100 NPCs. No offline time accrual. Settler resource/level behavior uses active gameplay only.
- Companion profiles use a supplied-equipment flag, one specialization progression, sampled simulated injury and role-specific existing expeditions; no full NPC equipment inventory, branching skill trees or dialogue missions. Injury samples can miss damage healed between samples; native actor protection can be refused by a runner.
- Stash supports supply/ammo and unique trade weapons, not stock/native items; existing character save size applies. New labels may fall back to English.
- Fall safeguard temporarily blocks all native damage while descending and through landing grace when the native accepts the request; unavailable during restricted gameplay. Retain 1.7.8 backups for downgrade.

# 1.7.8 limitations

- VISE-owned native Display > FieldKit boolean rows use VISE/game styling; the documented row registration API does not expose custom color arguments. FieldKit-owned Control Center uses the new colors in normal and protected views. Real game visual verification remains pending.

# 1.7.7 limitations

- Actual runner/game and Windows setup are not executable in this environment. Report screenshot, runner version and log if Chinese still fails. Bitmap fallback can be more expensive than cached label images; unknown custom glyphs use visible English/codepoint fallback.
- Battery charge is fictional prepaid energy, not real electrical kWh or a separate continuous idle-drain simulation. Existing prepaid jobs are not billed twice; power capacity uses existing generator rating. No offline energy/production accrual.
- Refund on an unconfirmed native currency call remains subject to the runner’s acknowledgment. Back up saves before rolling back to older versions.

# 1.7.6 limitations

- Offline fixtures can reproduce ped/entity divergence and missing Focus gate/measurement, but native behavior, actual limits and Focus unlock/scale in the user’s runner are not yet confirmed. No verified separate Focus capacity setter. Actual runner refusal is shown rather than fabricating a value.
- Fuel is prepaid for automatic cycles: after the ten-second active-gameplay grace the tank may legitimately drop below full. Grace is session-local; manual production is unaffected. Existing game/Windows verification limitations remain.

# 1.7.5 limitations

- Real in-game native behavior is unverified here. VISE profile lacks a verified maximum-stamina setter and distinct Focus capacity setter (meter 0–100), and no verified total damage-resistance getter. Show native values and acknowledged requests separately. Criticals operate on health-loss observations, not a native per-bullet event, and cannot deliver a synthetic finishing blow. Jump/flight remain subject to native movement and collision; temporary wardrobe fallback is limited to 1.5 seconds.
- District population and transmission figures are fictional, not game entity counts. User-supplied map is schematic/unverified, optional two-point calibration only. Faction bases mean saved war claims and surveyed sectors, not physical HQ structures. Map redistribution permission has not been independently established.
- New localized headings and character detail labels use the existing eight-language infrastructure; dynamic/untranslated item talent names can fall back to English.

## 1.7.2

GPU hash rates, draw and income are fictional. Estimated net uses undiscounted canister price; no real crypto or real hardware use. Old installations can update without resetting saves; reverting an upgraded save containing new IDs or IG rows requires the pre-update backup. New primary headings localized; legacy/dynamic strings may fall back to English. Live VISE rendering, input, and currency behavior remain to be tested in-game.

## 1.7.1

The obsolete native top-level pause row and recovery-only editor are intentionally removed. Use a configured modern overlay shortcut or phone tile. Restart the game after installing. Native game/VISE discovery and Windows installer execution still require in-game verification; portable checks do not establish them.

## 1.6.0 warfare limitations

Actual VISE/game and Windows installer execution are not available on the build host. Combat tasks, eligible ambient peds and native death attribution are tested under the existing simulated host; live runner behavior still needs verification. Diplomacy is local-event based (no fabricated distant armies, casualties or offscreen territorial simulation). Neutral human groups can become allies, but game-native unrelated AI and Chaos mode may still attack; protected entities are not recruited into warfare. Existing economy and vendor reputation are not directly repriced by diplomacy. New long explanatory text uses the existing English fallback; core status labels have eight-language translations. An unreadable war ledger suspends dynamic warfare without overwriting either ledger; back up it before troubleshooting.

## 1.5.10 installer limitations

Discovery is bounded, relies on local paths, launcher JSON hints and known layouts, and cannot guarantee discovery of all arbitrary portable installations. Manual VISE path remains available. Native Linux-only VISE cannot load FieldKit Windows ASIs; existing Windows/Wine VISE required. Windows execution and individual live runner compatibility remain unverified in this Linux build environment.

# 1.5.9 QA scope

- No unresolved failure in completed portable release QA. Actual game/VISE runner behavior, Windows installation, controller hardware, GPU text/mesh rendering, and runner-specific native signatures remain unverified. Existing runner limitations below still apply; no claim of a bug-free game runtime.
- Existing save and config schemas retained. The old compiled recovery-only pause editor remains English; native ASI binaries unchanged. Keep a save backup before any update.

# 1.5.8 limitations

- Live VISE font atlas behavior, actual screen clipping at each resolution, and real controller/gameplay operation need in-game verification. Some item/talent names, long Codex content and other dynamic text still fall back to English. The font subset is not a full Chinese IME or all-Unicode font. Existing legacy compiled native pause fallback remains English and uses its previous B default only before receiving the current script snapshot. No native binaries changed.
- Traditional Taiwan and Hong Kong/Macau are separate localized variants with explicit region terminology and font faces. Conversion seeded the remaining phrases; full native-speaker review and Macau-specific copyediting have not been completed. Traditional text coverage matches translated base phrases rather than all game content.


# 1.5.7 limitations

- Sampled bone volumes are not mesh geometry. No verified renderer-specific body-part culling or near-clip setter signature; some clothing/animation combinations may still clip. Collision sweep is conditional on native support; the engine may briefly show its normal camera while the scripted mount is paused. VISE FPS uses its own lens, requires the Local Control Pipe, and is not modified.
- Full custom binding access is through FieldKit's Settings (F6), not the old compiled fallback editor. Native gameplay controls, text editing keys, emergency F6/F11/F9, and certain legacy recovery/UI aliases remain fixed. Text entry may still require keyboard unless the page supplies the controller character picker. Live controller/runner testing remains necessary.

# 1.5.5 phone input

FieldKit no longer sends its phone-action suppression outside an actual menu. The supported PAD input probe yields to detected native phone requests, but runner-specific physical mappings, native story restrictions, other mods and actual phone visibility have not been verified in-game.

# 1.5.4 limitations

- No live Windows/VISE or game testing in this environment. Real display, controller hardware, and game save loading need user verification. Map has a functional fallback if VISE image drawing fails.
- No real-world/offline fuel drain: existing batch timers and per-batch resource model retained. Virtual base is separate from physical construction.
- Downgrade to 1.5.3 after filling the tank requires the pre-update save backup. Dynamic localized strings may still use existing English fallback.

# 1.5.3 runtime considerations

- Native scripted camera mounting and FOV/aim behavior require runner testing. Native VISE FPS uses its own lens. FieldKit cannot independently aim the weapon or apply true scene distortion via the verified VISE overlay API; optional manual ReShade technique is not compiled or GPU-tested.
- Production/deployment timers use active eligible gameplay, not offline elapsed time. Interrupted cash receipts remain locked to protect against duplication.
- Newly added static labels are localized; dynamic composite descriptions/status text may use English fallback. Portrait directory uses keyboard/controller selection; click confirms highlighted card.
- Reputation is awarded after a successful existing transaction; a separately refused reputation save does not roll back a delivered purchase. No changes to native faction relations/karma.
- Preserve a 1.4.6 save backup for downgrade; older scripts do not understand the new records.

# 1.4.6 current limits

- No verified native dust-storm preset. Uses loaded native severe/haze options, with binary-verified thunder/fog fallback and no synthetic overlay. Acquisition respects existing overrides; an external weather change after acquisition cannot always be distinguished.
- NPC coverage is bounded to the shared nearby scan, compatible native health reads and verified ambient/outdoor actors. Radiation death classification is a session ledger, not a persistent corpse save. Masks remain virtual gear.
- VISE 1.2 SDK verified offline; actual native execution, runtime compatibility, Windows installer and weather appearance need in-game testing. See the detailed audit for unavailable score, camera, character profile, weapon and model features.

# 1.4.5 runtime limitations

- No verified native dust-storm preset; supported fog plus a lightweight warm dust overlay is used. External weather ownership changes after acquisition cannot be distinguished. Respirators are virtual equipment, not native clothing attachments. Unsupported shelter probes suspend exposure rather than guessing.
- Protected cutscenes are read-only; safe on-foot mission Medical is supported, but actual native story-script control interactions and font layout at every resolution need runner testing.
- New RD/RF records are backward-compatible when loading older saves in this version. Downgrading after writing radiation state may require restoring a pre-update save backup.

# 1.4 Contracts runtime limitations

- Actual runner performance and game behavior remain unverified. Target actors, response vehicles, navmesh sites and map APIs depend on the runner and current world. No new boss, wave, leader or convoy spawning is forced; existing ambient activity is needed. Recovery uses a position-bound supply handoff rather than a physical prop. Difficulty scales requirements and cash, not enemy stats.
- Transient targets reacquire after reload; at most a short interval of unflushed progress may be lost on abrupt shutdown. An uncertain payout stays reserved, which deliberately favors avoiding duplication over automatic recovery. Downgrading after writing contract records requires a pre-1.4 backup since old decoders do not recognize CT/CA. Existing 1.3.2 saves load without migration steps.
- Static new labels translate through the current locale system, with English fallback for generated and dynamic text. All previous limitations remain applicable.

# 1.3.2

- Mission/cutscene story view is intentionally read-only; Shop, Finance, Garage, Building and upgrade services show a protected-service notice. Inventory and character information may be cached. When the game resumes, reopen the UI for transactions. With Free roam only off, ordinary safe on-foot mission gameplay retains existing interactive behavior.
- Cutscene detection uses the already-supported ANIMSCENE::_IS_CUTSCENE_PLAYING native. Some engine sequences may not report this flag or render a VISE overlay. Game/runtime testing is unavailable; protected viewing does not intercept native game input during scripted sequences.

# 1.3.1

Medical treatment grid and exact selected-region care validated in mock host; live rendering and physical controller use remain unverified. Paid recovery uses existing 1.3 transaction and remains $500. All underlying game-native limitations from 1.3 remain.

# 1.3 limitations

- Live runner/Windows testing unavailable. Previous purchase grant mode differed from the working pickup path, and timeout discarded receipt; revised mode and refund validated in simulation, but actual native delivery is not yet confirmed. Indeterminate grants remain pending rather than risk issuing free weapons; abrupt process exit during pending native delivery cannot guarantee refund.
- Running damage origin not confirmed with live diagnostics. Known survival strain is excluded; small un-attributed damage while moving/exhausted is filtered. Real hostile damage and untreated-bleed consequences remain; native exhaustion damage is not suppressed.
- Prosthetics and lost limbs affect RPG function rather than physically replacing or dismembering the active character model. Implant artwork is schematic and effects rely on enabled existing native systems and caps.
- New interface text uses English fallback for untranslated strings. Existing languages and selection remain.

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

# 1.0.9 preview • incomplete scope

- Live VISE, actual controller hardware, Windows setup, device-specific hints, performance, streaming stability, camera motion and actual gameplay effects remain unverified. The scripted camera may clip or freeze. Aim suspension checks RMB/LT and cutscene support requires the runner probe. Full scope, cover and custom aim detection, collision, direct control of VISE first person, shake, smoothing, cinematic tuning, live menu preview and calibrated Tactical/Wide/Immersive presets are unavailable.
- Building uses seven model candidates and runtime prop sampling. No complete verified structural library, surface alignment, pitch/roll, geometry clearance, resource costs, arbitrary multi-select or full edit history. Alpha and tint depend on the model. Gate lift and lock are FieldKit interactions. No NPC navigation or obstruction guarantee. Furniture roles use chosen props rather than matching models. No light controls, cooking, respawn beds, equipment loadout lockers or native gun/ammo transfers. Beds cannot detect all hostile humans. Guard leash and AI need field testing.
- My Bases groups pieces spatially. No timestamps, independent base deletion, waypoint routing or full container browser. Maximum 12 shelter designations, up to 64 props per character. Storage is tied to story backpack and local prop IDs. Restoring only one side or using different saves for the same character may orphan contents. Use test saves. Layouts and profiles have no external import/export. Only single or stack transfers. No guarantee against a runner failing deletion.
- The Outbreak presets cover the 15 documented fields only. No adaptive FPS policy or new cleanup slider. No verified camera-facing spawn exclusion. Custom lists have no coded count limit but VISE storage limits apply.
- No global device auto-detection, full remap of fixed shortcuts, adjustable deadzones or hold timing. Some static hints and notifications use default labels. Pet names appear in roster. Other messages may show species or ID. No complete PlayStation glyph set.
- Consumables share icons and five modifier channels. No dedicated new stress, morale, tolerance, dependency, withdrawal, overdose, spoilage, delayed crash or distortion simulation. New negative effects use a shared toggle. No location-specific pharmacy, restaurant or supply-drop tables. A refused native health write may consume an item with an unconfirmed heal message. No test of every combination with talents.
- Older documentation below applies to its stated release.

# FieldKit Inventory 1.0.8 | Midnight

The center uses actual equipped item art instead of a live 3D model. No physical NVG mesh. Native night visibility and armor durability depend on runtime behavior. A tint does not amplify light. A hit can deplete protection between checks. A removed native vest stops recovery. Clothing streaming does not guarantee an individual model will display correctly. Character-local purchases and names are shared across story slots for that character. Back up VISE storage and story saves together. Windows installer and game runtime untested.

# FieldKit Inventory 1.0.6 | Finance

The portfolio save and game bank cannot commit atomically. Avoid quitting during settlement. If trading locks, verify the balance and restore a consistent backup before trading again. No live game tests.

# FieldKit Inventory 1.0.5 | Shelter guards

In free roam press F4, then M to create a shelter if you have none. Stand inside, face the intended direction and press O to cycle Police, Military / tactical and Civilian. Press L and step two meters away within 18 seconds. U cancels the pending order or dismisses the last guard. Removing a shelter releases its guards. Exit with F4.

Free, session-only posts (24 total) use tracked models and native loadouts. Some may be unarmed. They stay at their posts and target nearby Outbreak infected within 25 m. They do not follow you. Dismissal releases the NPC to the game. Character resets and unload clear posts. Model availability, live targeting and physical containment require in-game verification. A pending engine spawn may outlive an unload.

# FieldKit Inventory 1.0.4 | Wild Rifts and Build Mode

Enable Outbreak and Fracture Hunts in F6, then explore outdoors in free roam with Backpack and Weapons enabled. Automatic outdoor sites uses nearby navigation data across the map. Follow the active marker or HUD. A banner appears 30 m before activation, normally at 95 m. Enter 65 m to begin. Completion shows actual weapon count, Blessings, mission bonus XP and duration after reward confirmation. Combat XP remains on the usual HUD. Bonus XP defaults off. Turn on Bonus XP under Rewards to earn a hunt bonus. Difficulty banners are in Fractured > Interface. Manual sites remain optional. A hunt needs valid streamed terrain and available reward storage.

Session-only modular prop placement and Outbreak shelters added. See player guide. Live testing pending.

# FieldKit Inventory 1.0.3

The VISE log identifies a caught null-output native access violation in Outbreak; the launcher subsequently reported a distinct engine address. Corrected the confirmed invalid call, but full game crash resolution is unverified. Modmee caused a roughly 253 ms tick hitch in that session; no fatal Modmee exception was recorded. If further crashes occur, obtain the new vise.log and launcher crash location, and isolate one mod at a time without deleting saves. If custom group registration is refused or returns an unexpected hash, no group writes are attempted; explicit infected combat and partner retention remain in place.

# FieldKit Inventory 1.0.2

- The confirmed 1.0.1 package-discovery defect (518 files against a 256-file total cap) is corrected at the packaging and installer levels. Actual VISE loading requires a live launch; no in-game success claimed.
- All artwork is external in shared scripts/fieldkit_assets, so use complete installer, not package-folder-only import. VISE package ID and save path unchanged. Extra unknown package files must be moved out if the installer reports projected count >256; it will not delete them.
- The 1.0.0 SDK validator rejects documented @/ imports as described in historical notes. The equivalent normalized source is strict-checked and shipped private imports are verified separately.

# VISE 1.0.1 limitations

- Supplied strict validator rejects documented package @/ imports; normalized staged source passes, and package dependency paths are separately verified.
- Runtime testing and Windows installer execution unavailable. New package discovery, native plugins, tracked spawn readback, map blips, plate writes and ammo metadata must be verified on the actual runner; simulated tests do not establish game behavior.
- A tracked request release is not a guaranteed cancel or delete; if a canceled engine request materializes later it is not claimed or charged by FieldKit. Legacy correlation remains only if tracked API missing. Emergency/aviation retain proven legacy queues.
- Guarded fallback refuses pools with >64 actors or uncertain reads rather than misrepresenting a partial scan. Healthy native bridge is always preferred.
- No verified stock mission-list/physical scaling, full owned-car collection or mod-kit application APIs were identified. Garage group count is metadata, not installed cosmetic management. Reversible plate original is session-only.
- New verified weapon metadata does not implement arbitrary damage/fire-rate or locker writes. Existing locker transfer continues its native guarded path; no guarantee for a refusal. No score-only suppression or exact ambient music detection added by this migration.
- VISE package private art cap 4,096 means item icons remain shared. Install the whole ZIP using setup. No MP3 included. Earlier VISE versions do not support the migrated layout; use the retained 1.0 installer and pre-update backup for rollback.

# FieldKit Inventory 1.0

- No baseline Fracture coordinator or verified native Targets/Illegal Operations location API was present. Hunts use user-marked actual sites through F6 in free roam; native missions are not modified. One active encounter, configurable one to five bosses. Overlap prevention always active. Physical enlargement and native map blips are not verified; current boss model/glow and HUD direction/distance substitute.
- Boss modifiers use sampled HP/native actor readbacks. Resistance cannot restore lethal damage, extra boss damage requires confirmed last-damage attribution to the surviving player. Visuals, model loading, actual damage, spawning, animation and ownership must be checked in-game. Interrupted active encounters cannot be resumed with stale native handles; counted failed. Cooldown can restart at last stored value. Protected cache generation waits on available shared pack space and confirmed save, rather than discarding previous items.
- Criminal profile protection restores precisely the captured score and condition; no interpolation or forced tier. Supported native setter shapes have external research evidence, but live VISE calls were not tested here. Periodic restoration permits brief native changes; it does not suppress invisible internal crime events. Stops during scripted gameplay, unknown reads, unavailable save identity or when disabled. No promise of undoing scripted story consequences. Group retention plus hostile relation does not guarantee all scripted partner anger/departure behaviors; not an unconditional story relationship override.
- No Windows/actual gameplay test. Previous limits remain unless explicitly superseded. The soundtrack is user-provided separately; native score suppression remains unavailable.

# FieldKit Inventory 0.9.9r

Read README for score and detection limits. Native suppression is marked unavailable. Tuned stations and marked locations do not prove sound is audible. Windows DirectShow playback, radio hash behavior, game dialogue and volume coexistence need live verification.

# FieldKit Inventory 0.9.9q

No live game or Windows installation test. Demonic uses projected flames, extinguishing and recovery of sampled HP loss while burning. Lethal hits can bypass this and concurrent damage can also be restored. Thorns uses the last hostile source for observed HP loss. Ignition uses tracked enemies. Angelic maintains unlocked Focus when the runner accepts refills. Native highlights depend on corpse streaming and renderer support. Fallback glows stay at saved coordinates. Profiles without a verified condition and matching status cannot extract or ascend.

# Scope and limits

* No live GTA VI / VISE session  was available. The old death path waited for a missing scan record and required a still-valid corpse with live coordinates. The previous reserve purchase could charge before live transfer was verified. These are confirmed code paths. The particular observed in-game failures remain unconfirmed.
* Collect for trade is required before native claim. The supplied SDK lacks a verified permanent individual native removal signature. Native stock, equipped, assigned, favorited and already claimed weapons are protected. Pack > Enter transfers a trade weapon to the native claim path permanently. Native registration and ownership across game restarts depend on the runner.
* Markers are screen projections of location-bound caches. Aim priority uses distance from screen center. There are no generated physics props, terrain snapping or occlusion tests. Fully despawned entities with no observed death cannot be rewarded reliably. Persistent caches have no new timed expiry. Existing limits include 16188 bytes per logical pack (4096 per key, subject to runner storage availability), 48 shared ground slots, 12 ground weapons, 28 native claims and 40 total weapon records. Full or unavailable storage can refuse a drop. Old unclaimed generated loot may rotate.
* Refill skips unverifiable pools, including locker-only weapons. The SDK magazine fallback is a conservative ceiling if reserve queries fail. Refill weapon and type share the same native pool. Native writes and wallet changes are separate calls. An abrupt shutdown, external balance change, character switch, late write or refused rollback can leave a partial order. Check native counts and wallet before retrying. Avoid changing saves during confirmations.
* Mouse buttons operate the highlighted row. Use arrows or controller to select. No free-pointer hit testing. Native pause fallback has a fixed schema. Use F6 for diagnostics.

The supplied log showed 4095-byte saves and failed registrations. Live multi-page story persistence requires verification. Back up prior saves for rollback.


## 1.1.2
Unverified naked infected outfit capability, incomplete dynamic text localization, actual VISE/Windows glyph and installer behavior, and physical climbing at real-world roof/fence geometry. See docs/RELEASE_1.1.2.md.

### 1.1.6 collectibles
- No live GTA VI/Windows runner was available. Verify VISE storage persistence,
  coordinate pickup, HUD projection and artwork rendering in game.
- Card drops use virtual location caches, not new physical game props; they
  remain collectable after corpses despawn. At most 128 pending drops are stored;
  new drops are skipped while full. New labels/card names use English fallback.
- Cards are original illustrated collectibles, not an imported commercial card
  set. Card trading, sale and gameplay battles are not implemented.

### 1.1.7 Artifact limitations
Actual gameplay is not verified. Existing verified movement and HP native
signatures are reused, but the live runner may clamp values or refuse them.
- Heart of Lazarus and Phoenix Feather prevent death through observed living
  critical HP recovery (5/2-minute persistent cooldown), not post-death revival.
  Instant lethal hits can bypass recovery. Both share a cooldown per character.
- Lucifer's Eye/Broken Halo double ascended firearm damage, not every elemental
  effect. Reaper, Frost and Thunder depend on observed player-attributed damage
  samples. Lightning arcs use existing strike and direct damage calls, not a
  new native chain system; bonus kills may not credit native player attribution.
- Companion damage depends on observed survivor hits; pet damage boosts the
  existing passive player bonus, not a separate pet AI attack system.
- Infinite Magazine refills verified native reserve when below 30 rounds; it
  doesn't turn off ammo depletion. Refill can be delayed/refused by the runner.
- Leviathan uses a 2x swimming movement-rate request plus swim healing, not
  oxygen immunity. Gravity Anchor gives up to 85% resistance while falling,
  not full fall/knockback immunity. Infernal Core extinguishes and refunds
  observed burn loss, not proof flags.
- Void Crystal doubles FieldKit jump impulse, not guaranteed measured height.
  Tomas's Shoe uses the existing combined 70% movement bonus cap; actual
  speed may differ with game physics. Native stamina rank limits still apply.
- Architect's Sigil increases placement range because building is already free.
  Atlas expands pack weight but item/stack/save limits remain; excess items
  are retained on unequip and no new additions fit until capacity permits.
- XP multiplier affects ordinary progression, not Fracture snapshot rewards.
  Weapon rarity bonus does not alter guaranteed encounter rewards.
- Artifact cache markers are virtual world caches, not new native props or
  corpse shaders. Maximum 96 pending caches; new drops are skipped when full.
  New artifact English labels use existing locale fallback. Artwork is original
  stylized item illustration rather than photorealistic renders.


### 1.1.8 Factions limitations
- Uses streamed eligible ambient NPCs. No guarantees of full-map physical populations, fixed faction bases, bespoke outfits, or offline wars; the 3×3 display is a procedural claim projection, not the native map. Occupation changes require observed local majority, and stored captures are bounded to 256 sectors.
- Faction roles depend on verified existing civilian/armed/police/military classification and the existing response medic model identifier. Researcher/worshipper affiliation is procedural, not a new model.
- Faction combat, recruitment guard, companion defensive targeting and save behavior are simulation-tested using existing natives. Actual in-game VISE behavior, density, and combat balance still need user verification. UI fixed faction labels have six-language translations; dynamic prose and descriptions can use the existing English fallback.
- If faction storage refuses a write, standing/control are not changed. An unreadable ledger is preserved rather than overwritten.
- Historical (resolved in 1.1.9): 1.1.7–1.1.8 artifact recovery used a guarded `os.time` call unavailable in VISE. 1.1.9 replaces it with the supported VISE clock; the strict validator is now clean.


### 1.1.9 recovery limitations
- Requires VISE's documented `vise.time.now()` and successful storage/health native calls. An unavailable or invalid clock fails closed; no healing or cooldown is consumed.
- Recovery checks a living, eligible player in the existing periodic gameplay tick. It does not revive a dead character or guarantee survival against a single immediately lethal attack.
- If the health write outcome is uncertain, or the rollback save is refused, the previously persisted cooldown remains reserved to prevent a reload exploit. An observed unchanged health value normally restores the previous cooldown.
- Actual in-game verification on VISE 1.1+ is still required; both artifacts, their deadlines, and the Last Stand clock were exercised through simulated host tests.

### 1.2.0 limitations
The SDK lists damage-profile and limb natives but supplies no established safe player-specific dismemberment interface or verified ABI for last-hit bone attribution. The model remains intact, zeroed limbs are simulated disabilities, and hit location is deliberately randomized. Native HP sampling sees net observable damage rather than exact hit events and can miss concurrent healing. Unsafe gameplay pauses trauma. Unstreamed vehicles are last-known, not live; re-observation depends on model/plate, not verified native VIN. No native title transfer, forced vehicle persistence, or respawn. Older versions cannot decode new TR/VG rows; keep pre-update saves for rollback.

### 1.2.1
Research material caches are virtual and bounded by existing ground capacity. Existing loot markers are optional. Native stat updates respect existing safety gates, caps and runtime availability. New labels use English fallback for untranslated locale entries. Actual game and Windows installer execution not verified; no new native signatures introduced.

## 1.7.0
- Live VISE game testing is not available here. Fall-specific damage API was not verified; footwear uses the existing total damage multiplier only while falling/short landing grace (other incoming damage may be affected; scripted fall damage may ignore it).
- Expanded localizations use English fallback for untranslated legacy text. Not all old item/talent/story text has been translated.
- Mining is active gameplay time only. Receipt ambiguity locks the cycle for manual account reconciliation; no automatic duplicate payout.
- Older mod builds do not understand new backpack records; save backups before updating.

## 1.7.3
Power ratings are simulated allocations. No offline history or live electrical measurement. Production/history follow existing eligible-gameplay scheduler; live runner rendering and save behavior still require Windows/in-game testing.
