# FieldKit 2.4.0 — Kingdom Legacy and Farm Assignment

## Territory prestige
Open **Hideout → Territory**. Conquer all 40 sites at the same time. Once all sites are controlled, the **Prestige Kingdom** action becomes available. Press the displayed Remove binding (default Delete/gamepad X) twice to confirm. Normal capture still uses Confirm (Enter/A). Any navigation, other action, leaving the menu, character change or unsafe state cancels a pending prestige. A failed save leaves the original kingdom and its rewards unchanged.

Each completed kingdom is archived with its number, settlement name, wins, failed attacks and losses. Open **Prior Kingdoms** using the displayed Context binding (default RMB/gamepad Y) to view the latest 12 detailed records, six per page, and a lifetime completed-kingdom count. Return to the map with Context. The current kingdom is numbered independently of the settlement name. Earlier records roll into the permanent count and legacy reward rather than growing the save indefinitely.

- Reset: all 40 campaign sites revert to a rotated faction distribution; current holdings and per-campaign wins/failures/losses/first-capture rewards reset. This is the strategic settlement map, not a world respawn or reset of the Outbreak local-sector map.
- Reward: first prestige grants 200 food and 200 water; subsequent awards increase by 20 each, capped at 500 each. Normal stock caps apply.
- Legacy: each prior kingdom grants +2 food and +2 water per six active 30-second settlement ticks (3 minutes of eligible gameplay), capped at +40 each. The existing income display includes the legacy contribution. No offline accumulation.
- Challenge: the initial enemy settlement population increases by 5% per completed kingdom, capped at +50%; this scales the existing combat-power calculation. Each site has an unchanged maximum of 300. The existing faction relations, capture odds, counterattack risks and injury rules still apply. Campaign outcome rolls are deterministic and include the kingdom number.
- Preserve: settlement name, settlers, levels, facilities, farm crops/animals and supplies, worker assignments, existing injuries and deployment countdown, stored items, character state, faction standing, wallet, bank, casino, pets, party, garage and add-ons. No additional NPCs, world natives, DLLs or loader changes.

## One-button farm assignment
Select an occupied crop plot or livestock pen in the farm grid. Press the displayed Remove binding (default Delete/gamepad X), or open the plot and select the new **Auto Assign** action then Confirm. The least-loaded present, healthy settler below the existing six-plot cap is chosen, with stable settler ID breaking ties. An already active worker stays assigned; an injured/deployed worker can be replaced if another eligible worker is available. A shortage never displaces other plots or silently hires settlers. Manual assignment, irrigation, tend/collect, breeding, remove plot and supply management remain available. Assignments are free and persistent. They use the same save transaction as manual assignment and the existing supply/care cycle.

## VISE 1.2.2
The supplied Windows SDK archive was compared to 1.2.0. The native profile, Luau ABI declarations and native helper catalogs are byte-identical. FieldKit's three tested core ABI structs match. The new SDK introduces append-only optional native Settings choice, conditional visibility, programmatic row value and dependency APIs, plus a bundled pause-menu flag. FieldKit deliberately retains its custom UI and verified existing native bridges; it does not install or redistribute the SDK. No verified live performance gain or live runtime validation is claimed.

The SDK's shared UI Kit Mods shortcut changed to RB + D-Pad Down (R1 + D-pad Down), which matches the existing FieldKit Party default. If another SDK UI Kit mod intercepts that chord, use P, access Party from FieldKit, or remap Party in FieldKit Settings → Controls. Existing bindings are never silently changed. Existing APIs, protection and file limits remain intact.

## Installation and rollback
Close the game, back up saves/settings and run FieldKit_Setup.bat in update mode. The optional kingdom record only appears after the first prestige, so old saves load with zero previous kingdoms. Earlier releases cannot interpret a save containing a new kingdom record; use the pre-update backup if rolling back. Keep the original audio licensing notices. Full package retains the user's 15 supplied audio clips.
