# FieldKit 2.6.1 — Graphical Rig Inventory

This visual update retains the 2.6.0 virtual carrier and magazine save schema and all native weapon IDs, ammunition pools, carry-weight accounting, and inventory safeguards. Install with the existing batch installer over 2.6.0; keep the pre-update backup. Older releases before 2.6.0 still require the pre-magazine backup to downgrade.

## Rig screen

Open Inventory > Equipment > Rig. The existing inventory remains behind the new graphical overlay. Three bordered sections share the live inventory's dark surfaces, mint selection outline, and rarity glow treatment:

- **Equipment:** original FieldKit plate-carrier artwork with the five carrier choices (including No rig), the displayed carrier capacity and the currently equipped marker. The generic illustration represents the chosen carrier preset; it is not a product photograph or distinct armor item.
- **Pouches:** six graphical cards in a 3×2 grid. Empty and locked pouches are distinct. Stored rounds, caliber, fill bars and associated firearm rarity are drawn from existing persistent data; magazine/rig rarity is not a separate stat.
- **Item inspection:** owned firearm artwork and caliber, weapon rarity, the highlighted pouch's actual content independently of the candidate weapon, backpack reserve and transfer actions. The total stored pouch rounds is separate from native on-hand ammo.

Up/Down selects a control; Left/Right adjusts carrier, firearm, pouch or round quantity. Select Magazine slot and press A/Cross (or Enter) to enter the 3×2 spatial pouch grid. All four directions move within available pouches; A confirms the choice and focuses Load amount. B/Circle backs out of pouch selection first, then out of the rig overlay, without closing the live inventory. No transfer occurs while picking a pouch. Load, return and remove retain existing validated confirmation and save/refusal behavior.

Five new labels are localized across all nine supported languages. The existing native-aim, forced-headshot, HUD and direct ADS experimental request limitations remain unchanged; 2.6.1 only revises the rig UI and its selection controls.

## QA limitations
Portable regression and actual script rendering use a simulated host. Windows installer and live VISE runtime are unverified.
