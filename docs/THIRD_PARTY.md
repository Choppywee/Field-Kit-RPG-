# Third-party notices

FieldKit's inventory model, visual design, and integration script are original. It does not ship any original game artwork, textures, sounds, meshes, binary code, or other extracted game assets. The 0.9.5 release includes only sound recordings supplied by the user, edited for playback.

The compatibility table in `scripts/lib/fieldkit_catalog.luau` is an adapted subset of the open-source VISE trainer catalogs, used for resolving native item identifiers and grouping them into original equipment slots. It uses stock weapon display names as identification metadata. The clothing table keeps only item hashes and generic slot mappings, not the original wardrobe name strings or art.

- VISE, copyright (c) 2026 letilav0. MIT License; see VISE-MIT-LICENSE.txt.
- VISE weapon catalog: https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/weapon_catalog.hpp
- VISE wardrobe catalog: https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/wardrobe_catalog_data.hpp
- VISE's wardrobe catalog credits ACDevkit/Kerosene (MIT), copyright (c) 2026 ACDevkit and the Kerosene contributors. Source: https://github.com/ACDevkit/Kerosene. See KEROSENE-MIT-LICENSE.txt.
- No VISE binaries or code loader are redistributed. Install the official VISE release separately.

## 0.6.0 pause bridge and references

The new original C bridge includes the public vise.h SDK header from the
MIT-licensed VISE project; see VISE-MIT-LICENSE.txt. Its source and build
instructions are included. No PandaMart, Modmee, Deep Pockets or VISE runner
binaries are bundled. Those user-supplied archives were consulted solely
for interoperability and GUI reference. Item thumbnails are original
generated generic category art, not extracted GTA VI or Deep Pockets assets.

## 0.8.0 progression references

The nearby managed native array ABI and native fitness stat, character hash, attribute rank and criminal-profile mappings were reviewed in the supplied VISE catalog / upstream MIT VISE source, including its Kerosene MIT-attributed research (`scarlett_runtime.cpp`, `training_levels.hpp`, `ped_attributes.hpp`, `criminal_profile.hpp` and VISE reference documentation). FieldKit's original C bridge copies only the native-returned array, with conservative bounds and OS checked read. The code is original to FieldKit; no trainer binaries or original game assets are included. See the included VISE and Kerosene MIT licenses.

## 0.9.1e locker transaction reference

The original FieldKit locker C bridge adapts the native trunk transaction ABI and argument-list layout documented by the MIT-licensed DeepPockets project, specifically `changeGuns` in [src/game.cpp](https://github.com/tv7/DeepPockets/blob/main/src/game.cpp). See DEEP-POCKETS-MIT-LICENSE.txt for the original notice. No DeepPockets binary, UI, or art is redistributed.

## 0.9.3 Outbreak references
Ambient military/coast-guard model names are sourced from [Kerosene's MIT catalog](https://github.com/ACDevkit/Kerosene/blob/main/data/peds.txt); only small model identification metadata is included, hashed with the documented VISE model hash. Native ABI research uses [rage.tools VI native database](https://github.com/ragetools/vi-natives), including `_IS_BLOODY`, `_SET_HIGHLIGHT_FOR_ENTITY`, `RESURRECT_PED`, wanted/weather, fire, and entity health APIs. The supplied VISE world helpers were consulted for weather signatures. The supplied GoreVI/BrutalFistfights archive was inspected for interoperability; no third-party binary, INI, or extracted asset is redistributed.

## 0.9.4 Outbreak research
Native references for the blood override, verification, weapon selection and traffic integration: [damage pack override](https://github.com/ragetools/vi-natives/blob/main/natives/PED/_SetOverridePedDamagePacks.md), [blood status](https://github.com/ragetools/vi-natives/blob/main/natives/PED/_IsBloody.md), [disable weapon selection](https://github.com/ragetools/vi-natives/blob/main/natives/WEAPON/_DisableWeaponSelectionForPed.md), [traffic laws](https://github.com/ragetools/vi-natives/blob/main/natives/VEHICLE/_SetVehicleFollowsTrafficRules.md), [traffic avoidance](https://github.com/ragetools/vi-natives/blob/main/natives/VEHICLE/_DisableVehicleTrafficAvoidance.md), [drive to coordinate](https://github.com/ragetools/vi-natives/blob/main/natives/TASK/TaskVehicleDriveToCoord.md), and [pursuit](https://github.com/ragetools/vi-natives/blob/main/natives/TASK/TaskGoToEntity.md). The VISE catalog supplies invocation signatures; the two traffic native names have low-confidence semantic annotations, and legacy driving style constants are compatibility assumptions. No live game assets or third-party binaries are included.

## 0.9.5 user-provided sound effects
The following four recordings were supplied by the user for inclusion in their private mod package. FieldKit trims/splits, downmixes, fades and adjusts gain on these files, and lowers the pitch of a copy of the growl for elite/boss voices. Audio licensing and redistribution permission have not been independently verified; confirm the source licenses before distributing this ZIP publicly.

- Dragon Studio — dragon-studio-zombie-sound-2-357976.mp3 (clips 01–02)
- Dragon Studio — dragon-studio-zombie-dying-sound-357974.mp3 (clips 07–08)
- Dragon Studio — dragon-studio-female-zombie-screams-324744.mp3 (clips 03–06)
- PhatPhrogStudio — phatphrogstudio-zombie-voice-growl-477834.mp3 (clips 00, 09)

## 0.9.6 user-provided crowd effects and emergency native references

- freesound_community-crowdpanic-6442.mp3 (clips 10–12); the separately supplied file with (1) in its name was byte-identical, so it is not duplicated.
- freesound_community-zombifest-25874.mp3 (clips 13–14).
- These supplied recordings were excerpted, downmixed, faded and gain-adjusted. Their redistribution licenses were not independently verified; confirm the original sources before posting publicly.
- Emergency model identifiers use the MIT Kerosene model catalog. Native creation signatures and request semantics were consulted from VISE's SDK and upstream core/src/vehicle_create.cpp and npc_director.luau example. No third-party binaries, game assets or loader are included. See the included MIT notices.

## 0.9.7 model references
The supplied Modmee character-editor people list was searched for Street Thrash, zombie and UFO names. No identifiable Street Thrash zombie was listed. The four UFO-related names are optional unconfirmed runtime model identifiers, not copied assets. The fallback civilian model hash is documented in the supplied VISE 0.9.9 npc_director.luau SDK example. No original minigame/game artwork, models, textures or third-party code are extracted or bundled.

## 0.9.8 model identifier reference
The user supplied Leonida Zombie by RavnVarg as a reference. Static inspection of the supplied packaged script identified the three model names recorded in the horde configuration. Only those identifiers are used as optional runtime lookups in the independently written FieldKit spawner; no executable was launched and no third-party code, models, textures or other assets from that reference are redistributed. The talent badges are original generated geometric designs.

## 0.9.9 original icon set and exact model references
The included icon generator produces original illustrative inventory thumbnails and hash labels, using prior FieldKit original category art for some clothing types. No game meshes, screenshots, textures, protected artwork or other mod assets are included. The three exact Street Thrash hashes are references from the user-supplied Leonida script metadata; the independently implemented streaming queue does not copy that script.
