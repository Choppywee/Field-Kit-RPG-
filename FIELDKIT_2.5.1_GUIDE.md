# FieldKit 2.5.1 — Unified Inventory & Mythic Implants

## Live inventory

All equipment, backpack contents, inspection and four quick-access positions remain visible simultaneously. Open with your configured inventory shortcut. The equipment view renders each native or virtual slot, actual equipped item art, weapon on-hand rounds, real character health, armor and weight. Select Pack to recover nearby loot; there is no Nearby tab.

- D-pad/arrows: move selection. Down from the last backpack row enters Quick Access; up returns.
- LB/RB: move between Equipment, Backpack and Quick Access. LT/RT (Q/E) change filters. The equipment Loadout category remains for keyboard access.
- TAB or hold LT + LB/RB: switch core FieldKit tabs from live inventory. Other pages retain normal tab controls.
- Enter/A: context-appropriate use, equip, pickup or purchase. RMB/Y: item options, including favorite, sort, and Quick slot 1–4 on valid consumables. T cycles sorting on keyboard. V toggles favorites.
- Select a carried consumable → item menu → Quick slot 1–4. The slots point to actual backpack stock. Quick slot actions use the existing guarded consumption code; use does not duplicate items. A depleted assignment shows x0. Select its context menu to clear it or assign a different item.
- Favorite items are protected against inventory discard and sale. Unfavorite first to intentionally dispose of stock. Consumption and unequip are not blocked.
- Equipment comparisons show compatible equipped item's level difference, firearm damage/accuracy rank difference or verified named protection difference. Weight sorting is for known tracked stack weights; no fabricated native firearm weight.

The last explicit category is remembered per character. The existing native ownership reconciliation, ammo ledger, locker, trade, drop and purchase code remain responsible for actual game state.

## Mythic LAZARUS implants

Buy via the LAZARUS implants page or Dr. Lin. Eight new sixth-tier models cost $1,500,000 plus $500 per slot index; upgrades use existing confirmed payment, 1,000 levels, and one active implant per body slot. The existing five tiers retain their models and effects. At maximum level, the following are the base requested bonuses before subsystem caps:

| Slot | Implant | Mythic power |
| --- | --- | --- |
| Neural | Infinite Cognition | +500% XP |
| Optics | Null Horizon | +400% firearm damage; active Focus recharge when unlocked; guaranteed critical rolls on confirmed firearm hits (5× critical multiplier) |
| Cardiac | Deathless Reactor | +400% maximum health and 8% maximum HP/sec regeneration |
| Vascular | Perpetual Circulation | +300% maximum stamina; up to 100% stamina conservation |
| Dermal | Aegis Prime | Up to 75% resistance before composition/caps |
| Arms | Cataclysm Arms | Up to 20× unarmed damage request through existing safe native maximum, available on equip |
| Legs | Eventide Striders | Up to +70% run speed, existing movement caps |
| Immune | Genesis Prime | Up to 65% infection, 85% bleeding, 85% fracture resistance |

Optics and arms intentionally use verified systems, not literal forced headshot redirection or guaranteed kills. The existing VISE Focus toggle remains the sole activation control. During actual Focus the meter is replenished using confirmed read/write calls; a locked ability is not unlocked, and FieldKit does not force Focus on or off. Deeper global slow-motion requires a verified native time-scale owner with restoration, and is not enabled in this release. This protects VISE and other mods from an unverified global time write.

## Upgrade

Back up your FieldKit saves. Extract the complete release and run FieldKit_Setup.bat, selecting Update as usual. Launcher 0.4.0, the authorized soundtrack, all five native plug-ins and existing installer ownership checks are retained. Manifest version 2.5.1 is authoritative; launcher informational text may still say 2.4.2.

Portable automated QA covers simulated real input paths, nine-language glyphs, item assets, package ownership, native binary checks and save transactions. The preview is drawn from the renderer fixture; actual Windows/VISE runtime and native effects must be smoke-tested locally.
