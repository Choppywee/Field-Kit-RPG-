# FieldKit 2.6.4 — Vendor Magazines

Open **Shop → Rourke (Weapons & ammunition) → Buy → Magazines**. Magazines are also searchable by their real model, original game name, or compatible caliber in the Trade Network's Buy view. Use Left / Right to choose a quantity, bounded by current vacant unlocked pouches, and confirm the quoted price twice. Each empty virtual magazine costs $100 from the configured Wallet or BUCK ME account.

Listings are generated for the player's currently owned and observed compatible firearms, with nominal capacity, caliber, number of available pouches, quantity and total. Purchases fill vacant pouches of the currently equipped rig in increasing pouch order, without replacing existing magazines or creating ammunition. If all pouches are filled or no rig is equipped, the listing is visible but buying is refused. There is no separate spare magazine stash, and no native ammo or reload write for a magazine purchase. The existing direct Ammunition section is unchanged.

The quote binds the weapon hash, observed native ammo pool, rig capacity, exact vacant pouch mask, quantity, account and character. If any of these changes, reconfirmation is required; an unverified ownership/ammo binding or failed save refuses the order. Existing FieldKit debit/readback/refund logic is reused. All prior magazine records, rig purchasing, Refill All and optional round loading remain compatible. No changes were made to weapon catalog IDs or any native plugin binary.

Controls and safeguards are tested in the portable host; live Windows/VISE runtime still requires playtesting.
