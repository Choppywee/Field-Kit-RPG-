# FieldKit 2.6.3 — Magazine Purchasing and Spatial Rig Navigation

Open Live Inventory → Equipment → Rig. Equip a carrier, then use the D-pad or arrow keys to navigate directly between carrier choices, individual pouch tiles, inspection and actions. A / Enter selects a pouch, edits a firearm or amount, or confirms an action. Select a vacant pouch to focus Buy magazine. Select an occupied pouch to focus Load rounds (or Return rounds when round loading is off). A / Enter enters the firearm and amount selectors; D-pad changes the value, A confirms, B cancels edit. B backs out without closing Live Inventory; L1/R1 retain main tab navigation.

## Purchasing

- **Buy magazine:** Purchase one empty virtual magazine for the selected compatible firearm in the selected vacant pouch.
- **Buy max magazines:** Purchase empty magazines for every vacant unlocked pouch of the current carrier, for the selected compatible firearm. Existing magazines and their rounds are never replaced.
- Gameplay-only price: $100 per empty container. The quote shows total and quantity; use the configured Wallet or BUCK ME account. First confirm reviews; second confirm purchases. Back or navigation cancels the quote. If the account, weapon binding or vacancy pattern changes, review the quote again. A full rig, unavailable shop, pending native job or insufficient funds refuses purchase.
- Purchases require a verified owned firearm and matching observed native ammunition pool. Containers include no ammunition. The existing complete transaction publishes all purchased containers once; the same refund safeguards used elsewhere in FieldKit apply if publishing fails.

## Loading

Purchased magazines are stored as existing zero-round MG records. Previously saved magazines are retained without paying again. Loading into vacant pouches requires a magazine purchase first. Load rounds uses compatible backpack ammunition; Refill all magazines fills existing containers only. Return rounds to pack and Remove empty magazine retain their original behavior; removing an empty magazine permanently discards the container with no refund. When round loading is disabled, purchasing empty magazines and unloading remain available, but loading/refilling does not. Native reload remains independent.

The original 117-entry catalog, nine-language localization, five native plugins and previously released systems remain. This is a portable mock-host validated update; Windows/VISE live gameplay remains to be tested.
