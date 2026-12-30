# FieldKit 2.6.0 — Combat Logistics & Live Inventory Controls

This is an update to the verified FieldKit 2.5.2 package, not a separate mod. Install/update using FieldKit_Setup.bat, ideally with the game and runner closed. Preserve the installer backup. Existing characters, native ownership, loot, wardrobe, implants, progression, settlement, party, garage and add-on state are carried forward.

## Controller navigation

- L1/R1 (LB/RB): previous/next **main** FieldKit tab from the inventory.
- Hold L2 (LT) and press L1/R1: cycle Equipment, Backpack, and Quick Access; from Equipment, L2+L1 opens saved loadouts.
- Tap and release L2 to select the previous inventory category; R2 selects the next. Q/E still work.
- D-pad movement is spatial in the equipment pane, including the new central Rig slot. A/Cross selects, B/Circle backs out of a picker without closing the inventory.
- Existing configured keyboard shortcuts, tab disabling, and modal input ownership remain. A pending native equip, text entry, or save transaction intentionally owns its input until complete or canceled.

## Rig and magazines

Go to Inventory > Equipment. Navigate to **RIG** in the center near the leg slots, press A/Enter. Four selectable virtual carrier presets are available:

| Carrier preset | FieldKit pouch slots |
|---|---:|
| Crye JPC 2.0 | 3 |
| Spiritus LV-119 | 4 |
| Crye SPC | 5 |
| Crye AVS | 6 |

These pouch counts are fictional game-balance values. They are not claims about physical product configurations. Carrier presets are virtual inventory logistics equipment, not native wardrobe replacements, purchasable armor, or real-world tactical advice.

1. Select a rig, confirm.
2. Select a compatible owned firearm. A verified ammo-pool identifier is required.
3. Choose the pouch slot and desired number of rounds.
4. Load rounds from the persistent FieldKit backpack reserve. An empty compatible container is created as needed. The amount picker includes individual rounds and preset quantities.
5. Return rounds to Pack to use the existing native ammo withdrawal action; remove an empty magazine to free its slot.
6. Changing to a smaller carrier is refused if any occupied slot would disappear. Unloading respects the original loose-ammo pool limit. Magazine rounds still count toward backpack carry weight.

The virtual magazine ledger does not inject ammunition, replace GTA's engine magazine mechanics, or change its ammo identifiers. The native firearm continues to use its original engine ammunition pool. If multiple different or unknown calibers share that pool, the system displays the existing weapon-based pool label rather than falsely treating it as a distinct cartridge. Existing ammo deposit, withdrawal, autoload and purchasing continue to operate on loose reserve, not on rounds stored in virtual magazines.

### Display mappings

| Original | Updated display | In-game nominal container |
|---|---|---|
| Duke 1922 | Colt M1911 | .45 ACP, 7-round magazine |
| AdB M350 Combat MG | M249B SAW | 5.56×45mm, 200-round belt box |
| AdB PD-90 | FN P90 | 5.7×28mm, 50-round magazine |
| Fairview Kalinga .50 | Desert Eagle | .50 AE, 7-round magazine |
| Hawk & Little .38 | .357 Magnum Revolver | .357 Magnum, 6-round speedloader (game abstraction) |
| Vom Feuer VF5 | HK MP5 | 9×19mm, 30-round magazine |

The Hawk & Little Morgan and VF5C are not remapped because the requested references did not identify those separate variants. Nominal capacity is the virtual container capacity, not a claim about current engine clip capacity. See docs/Weapon_Profile_Sources.md. User-defined weapon renames remain authoritative. Native IDs and artwork filenames are untouched.

## Quick Access

From a backpack item, open its item menu with Y/RMB and select Quick slot 1–4. Alternatively use L2+R1 to reach Quick Access, highlight an empty slot, press A/Enter, choose an owned usable consumable and confirm. An item can occupy only one quick slot; the saved reference uses the existing supply ID, not an inventory duplicate. B returns to the inventory. Favorites and saved loadouts remain intact.

## Settings and HUD

Settings header now reports FieldKit 2.6.0. Under **Progression**:
- **Hide XP bar** actually suppresses the existing FieldKit progression bar while XP continues accruing.
- **Weapon and rounds HUD** (on by default): small left-side weapon tile with original art and last verified native on-hand ammo; unknown values display --. It deliberately does not claim clip/chamber readback.
- **Experimental request switches**, default off: hide native reticle, health, stamina, Focus, top-right weapon icon, minimap; disable auto aim, extend auto aim, forced headshots, direct first-person ADS. These are saved requests only. Exact safe native interface/restore behavior was not verified in the available VISE SDK, so no game changes are made when enabled. The SDK's minimap override setter does not supply a verified reversible visibility state. No memory patches, guessed native calls, or input injection are introduced.
- Existing Focus behavior, Mythic implants, CHC and CHD are unchanged.

FieldKit Lab has a refreshed dark/mint header and a new **Open FieldKit Settings** action at the top of its Settings page. Select it with A/Enter. On the native phone, it releases the Lab overlay, then waits for the player to close the phone before opening the full control center. The fallback Lab opens Settings after the next safe update. Deferred requests expire after 15 seconds and do not activate during protected scenes. F6 remains available.

Launcher 0.4.0 external executable and native ASIs are preserved. The launcher binary retains its old internal banner/version baseline; no Windows executable was rebuilt in this release.

## Compatibility & rollback

New RG/MG rows are validated by the existing banked backpack save system. Legacy saves without such rows load with no rig equipped. Magazine and rig contents persist per character. Do not downgrade a modified backpack to 2.5.2 without restoring the pre-update backup or unloading and removing all magazines and unequipping the rig first. Older FieldKit builds do not recognize the new records.

Portable tests use a simulated VISE host. They cannot replace a real Windows game session. Back up saves, run the batch installer, and test Settings, Inventory, ammo transfer, and the Lab link first.
