# FieldKit 2.6.2 — Weapon Catalog & Rig Logistics

## Weapon names and ammunition
All 117 existing FieldKit weapon catalog identifiers were audited. 57 firearm/specialist records now have researched real-world-inspired display names and caliber metadata; 50 have nominal virtual container profiles. Read [the mapping CSV](docs/Real_Weapon_Catalog_2.6.2.csv) for original name, stable hash, display name, confidence, ammunition label and virtual capacity. Ambiguous or fictional designs are marked accordingly. Unknown legacy, melee and utility items retain their existing names rather than receive invented model identities.

Weapon names are shared by the existing catalog resolver, inventory and shop. Marketing/model names are preserved as proper nouns; generic descriptors and interface text have nine-language localization. Caliber labels are applied to native ammo pools only when the available weapon bindings agree. Conflicting or unknown pools retain their existing generic/native identifier. No native ammunition hash, purchase quantity, price, ownership or reload behavior has been changed. See [research notes](docs/Weapon_Research_2.6.2.md).

## Refill all magazines
Open Live Inventory, select the rig and open its graphical panel. Navigate to **Refill all magazines** and confirm (A / Enter). Existing magazines are refilled up to their nominal capacity from matching backpack ammunition. Pouches are processed in numerical order. A shortage leaves the next magazine partially filled; unowned, mismatched, full and empty pouches are skipped. No money or native rounds are consumed. All updates are committed as one character-local save; a failed commit leaves the previous ledger intact.

## Optional round loading
**Settings → Inventory → Round loading** is enabled by default for compatibility. The existing green ON / red OFF switches persist this choice. Off disables both manual loading and refill-all, while keeping stored magazines and allowing returns to the backpack and removal of empty magazines. The normal ammo shop, native on-hand ammo transfer and native reload continue independently. This is a virtual reserve ledger, not a replacement engine reload mechanic.

## Compatibility
The original package ID, weapon identifiers, native plugins, save formats and launcher executable are retained. Back up saves before updating, and especially before downgrading: older builds may not recognize expanded magazine profiles. Windows/Vodka/VISE runtime validation is still required. Use the batch installer; it verifies the regenerated payload manifest.
