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
