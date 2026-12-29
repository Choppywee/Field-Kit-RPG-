# FieldKit 1.4.6 — VISE 1.2 SDK audit

Source: user-supplied VISE Developer SDK 1.2.0 Windows x64 ZIP. The SDK is not packaged with FieldKit. Offline checks used its bundled GTA VI 1.0.2.1 native profile, C/C++ declarations and documented Luau helpers. A native name in a profile is **not** proof of a working native or a safe signature.

## Changes and verified interfaces

- ABI 1.11: the host API, native context and plugin info struct declarations match the existing ABI 1.10 SDK. FieldKit retains all six existing Windows ASIs, package ID, settings and saves; no requirement to upgrade older compatible runners. All six native C harnesses were compiled with the supplied 1.2 header; the view test exercised the parser only, using dead-code elimination for unavailable Windows pipe APIs.
- Weather: `VISE::_WEATHER_TYPE_COUNT()->i32` and `VISE::_WEATHER_TYPE_AT(i32)->u32` enumerate loaded hashes; use hurricane, thunderstorm, thunder, hail, rain or overcast for severe radiation weather when listed, and smog/foggy/fog/misty/overcast for haze. For older hosts, the SDK's binary-verified THUNDER and FOG hashes are the fallback. `MISC::SET_WEATHER_TYPE` uses the documented seven-cell call. An unsupported dust/sandstorm is not fabricated; no fake fullscreen tint.
- Custom soundtrack: `AUDIO::_GET_LOCAL_PLAYER_RADIO_IS_ON()->b` wins over a retained station selection if available. Legacy entity-station fallback recognizes the verified OFF hash (0x077E9145) and the existing user calibration. Environmental music remains manually registered zones or nearby-radio detection; no broad audio muting.
- Population: optional `VISE::_POOL_GET_CAPACITY(0)->i32` and `VISE::_POOL_GET_COUNT(0)->i32` checks every two gameplay seconds when civilian density is >1. Effective density progressively reduces above 70% pool usage, and returns to 1x at 90% (thresholds chosen as conservative safety margins, not engine limits). Existing FPS feedback and requested setting persist, no spawning or deletion forced. Missing/unready probes retain the existing FPS-controlled behavior.
- NPC radiation health and 64-bit model identity use the documented entity calls, with null instigator and invincibility respected. No radiation reward or reanimation for confirmed radiation fatalities. A single bounded batch reuses the existing near-ped scan.
- Existing VISE integrations audited: tracked entity creation, guarded pool fallback, weapon DEFAULT_AMMO lookup, vehicle mod-kit metadata/plate, incoming-vs-outgoing damage and map marker. Weapon info exposes only seven verified fields (group, carry class, infinite-ammo flag, flags, sublethal, default ammo, ammo slot count), not native damage/fire-rate/range stats. No guessed fields are written.

## Current limits, explicitly retained

| Feature | Supported status |
|---|---|
| VISE first-person | Existing Local Control Pipe uses the actual VISE Camera row. Raw first-person native names appear in the catalog, but the SDK does not establish their safe setter signatures or that they control VISE's mode. Keep the verified existing bridge and scripted optional third-person adjustments. |
| Score-only suppression / arbitrary environmental music audibility | No documented safe selective score mute or complete positional music audibility enumeration; no master mute. |
| Stock full garage / arbitrary mod-kit apply | Live kit enumeration and plate/handling interfaces exist; no verified complete stored-car ownership inventory or universally safe mod-kit application in the supplied interface. Keep existing registered/session garage and supported services. |
| Character sleep, exact kg, nutrition, calories, body shape/fat | No verified getters with those meanings in the SDK; existing character page reports unavailable rather than inventing numbers. |
| Physical dismemberment of playable model | No verified safe native allowing this without replacing the character model. Keep functional regional disability, prosthetics and regeneration. |
| Universal climbing, construction assets, weapon delivery | Existing collision-tested grip, verified model lookup, and transactional grant paths remain. Catalog names alone cannot prove every surface, asset, or grant is accepted by the game. |
| Absolute native ballistic stats, fire-rate setter, arbitrary attachments | No verified safe native implementation established by SDK; existing relative RPG stats and clearly limited/locked rows remain. |

Run `python tests/audit_vise_sdk.py <SDK zip>` to reproduce canonical-name and ABI structure checks. It does not verify dynamic names, all argument signatures, engine acceptance or runner-specific loading. In-game testing remains necessary.
