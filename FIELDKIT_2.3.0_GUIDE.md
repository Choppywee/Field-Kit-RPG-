# FieldKit 2.3.0 — Garage & Vehicle Keys

Close the game and VISE, back up your existing mod saves and settings, extract the complete new release, then run FieldKit_Setup.bat. Package ID, existing native bridges, update ownership checks, and existing vehicles are retained.

## Redesigned Garage

The Garage contains a fleet panel (observed and registered vehicles), selected vehicle dashboard (category illustration, verified model/plate/kit information, engine/body/tank health, estimated and current speed), and all 15 visible actions grouped into Services & Tuning, Key Management, and Registration & Tracking. The category illustrations are original generic vehicle artwork, not model-specific game pictures. Fuel tank health is not fuel quantity. Green ON and red OFF controls use the original settings switch renderer; unavailable options are neutral.

Keyboard or controller: Left/Right switches panel; Up/Down selects; Enter/A applies; Delete/X lowers tuning. Page Up/Down on keyboard or assigned page controls jumps between the action groups or fleet pages. The existing tab visibility and garage settings still govern access. Confirm twice for paid and persistent changes. Navigation, closing, character changes, price/account changes and request expiry cancel the quote.

## Vehicle key cloning

1. Drive and park a car or motorcycle, or select an existing registered vehicle with a verified plate. Open Garage; select the vehicle, then the Key Management section.
2. Select **Clone vehicle key**. Confirm twice on the same vehicle to pay **$750** using the existing Wallet / BUCK ME setting. This registers a driven unregistered vehicle in the same transaction; existing registration and tracker tiers are preserved. One cloned key per vehicle and per character, with no duplicate charge.
3. Select **Use cloned key** to unlock that exact verified live vehicle within **35 m**. Key use is free and does not start the engine, spawn a vehicle or change native ownership. The native door-lock setter must confirm the change on readback. The vehicle must not have another driver.
4. If a registered key's vehicle is offline, the selected record may relink on supported VISE runners using an exact model + plate match within 35 m, if the complete vehicle pool snapshot is at most 64 entries. Probes occur only while Garage is open and at most once per five seconds; a duplicate matching model/plate, partial/oversized snapshot, or absent bridge is refused. The original current/last driven discovery remains available. If the car is not loaded or the identity cannot be verified, use remains unavailable.
5. **Revoke cloned key** removes only the key, retaining registration and trackers. Confirm twice; no refund. Remove registration also removes its cloned key.

This is FieldKit's simulated persistent access key, not a clone of a real-world key system or the game's proprietary native key inventory. Model+plate is the strongest existing verified registry identity, not a globally unique persistent game ID. Indistinguishable native vehicles outside the observed snapshot and game despawning remain limitations. Existing garage rows are capped at 128, with up to 64 persistent registrations; oldest unregistered observations are discarded to bound memory. No global traffic lock changes, extra native plugins, script slots, or arbitrary nearby vehicle registration.

## Storage and QA

Earlier saves load with no key record. The new optional ",K" suffix on a registered vehicle row stores one virtual key; no shared/global state. Use a pre-2.3.0 backup if rolling back, since old versions cannot decode cloned-key rows. All 9 interface locales retain their IDs. 103 garage phrases/templates were supplied with regional font and raster fallback; legacy unrelated untranslated text may still occur. The visual preview files are mock-host render traces, not live in-game screenshots. QA is portable simulation, static SDK/installer checks, and native C unit tests; live Windows/VISE behavior and hardware controller confirmation remain unverified.
