# FieldKit 2.4.2 — Zombie Defense

Navigate to **Hideout / Base of Operations > Zombie Defense** (the new eighth subtab). Q/E or the existing LT/RT subtab bindings change pages. The minigame is a self-contained abstract tower defense with 14×7 build grid, a winding 22-tile route, a 20-health gate and five individually launched waves, totaling 98 zombies. Regular walkers, fast runners and armored brutes have different health, movement, and gate damage. Each uses four original directional walking frames. Towers fire automatically at the closest-to-gate enemy within range.

## Controls

- Confirm (A / Enter): start from lobby, build a tower on a free non-road tile, upgrade an occupied tile, or save a completed result.
- Directional pad or arrow keys: move one tile in any direction.
- Context (Y / RMB): cycle the four tower types. The highlighted type is the next new build; occupied tiles always upgrade their existing tower type.
- Remove (X / Delete): launch the next wave from the build phase, pause or resume a running wave.
- Confirm on the saved result starts another fresh defense session.
- Switching tabs or closing FieldKit freezes the minigame; return to resume. No offline catch-up. Switching character or restarting the mod clears the unsaved match. The normal FieldKit world-safety controls remain in effect.

## Towers

All four towers can be upgraded twice for three tiers. Towers and upgrades consume only in-match defense credits. The starting budget is 450 credits, additional credits are awarded for kills and completed waves. Maximum 16 towers. Build and upgrade in planning or while a wave runs, but not while paused. Road tiles cannot be built on; towers cannot block the route. There is no sell or reposition mechanic in this initial version.

| Type | Base cost | Upgrade 2 | Upgrade 3 | Capability |
|---|---:|---:|---:|---|
| Turret | 95 | 110 | 175 | Fast single-target fire; more damage, range and rate |
| Mortar | 145 | 145 | 220 | Splash damage; stronger and wider area at higher tiers |
| Cryo | 115 | 120 | 185 | Damage and slowing; greater range/fire rate and slow duration |
| Sniper | 175 | 165 | 245 | Strong, long-range piercing damage against armored brutes |

## Results and persistence

After clearing wave five, confirm to save the result and award +60 food and +60 water to the existing settlement (capped at the existing resource limit). A failed defense records a loss without killing settlers, damaging buildings or changing existing faction/territory state. Confirm the result before closing/restarting the mod; an unfinished or unclaimed session is intentionally volatile. Wins, losses and best kills are saved in one compact optional character-bound record through the existing verified backpack commit. No real money, wallet/Buck Me native, in-world zombies, player effects, spawn requests or new hooks are used. Your existing farms, party, prestige, add-ons and Outbreak remain independent.

## Compatibility

Update using the current installer. Back up pre-update saves; older readers may not understand new X8V records. Existing 2.4.1 saves without defense records work unchanged and start with zero history. The five existing ASIs and other artwork remain unchanged. The 62 new tower/animation sprites are original, generated with the included build script. All new UI labels support the existing nine languages. The new tab is appended so existing subtab indexes remain stable; previous from Base now wraps to Defense instead of Farm.

Portable QA uses the actual packaged source and mock-host renderer, not a live Windows game. See the included QA report and preview images.
