# FieldKit 2.5.2 — Critical Combat & Targeting

Install using FieldKit_Setup.bat, select Update, and retain your saves. The package ID, original art, soundtrack, launcher, native ASIs and save formats are unchanged from 2.5.1.

## Critical-hit progression
CHC is the chance of additional damage on an eligible, observed hostile impact. CHD is the **additional damage percentage** above a normal 1x hit; 400% CHD equals a 5x intended critical multiplier. Base CHC/CHD still use character marksmanship and weapon level. Implant bonuses are additive and scale from level 1 to 1000. Only equipped implants count, and disabling LAZARUS immediately removes their bonuses.

| Implant | Basic | Uncommon | Rare | Epic | Legendary | Mythic |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Optics (ranged CHC) | +5% | +10% | +15% | +25% | +40% | 100% final CHC |
| Neural (CHD) | +15% | +30% | +50% | +100% | +200% | +400% |
| Arms (unarmed CHC/CHD) | +5%/+15% | +10%/+30% | +15%/+50% | +25%/+100% | +40%/+200% | +60%/+400% |
| Cardiac (CHD at 35% HP or less) | +3.75% | +7.5% | +12.5% | +25% | +50% | +100% |
| Vascular (CHC at 90% stamina or more) | +1.25% | +2.5% | +3.75% | +6.25% | +10% | +15% |
| Legs (CHC during/recently after on-foot movement ≥4 m/s) | +1.25% | +2.5% | +3.75% | +6.25% | +10% | +15% |

All values in the table are level 1000 values, except Mythic Optics' guarantee which applies at level 1. Mythic Optics provide a 5x intended critical multiplier before other bonuses. CHC clamps to 100%, CHD to +900% (10x total). Mythic Optics remain compatible with VISE's native Focus toggle and prior bounded Focus refill behavior. The native headshot/bone and lock-on range interfaces are not validated, so FieldKit does not redirect shots, force headshots, alter native aim range, or modify VISE's time scale.

## Faster targeting observation
FieldKit prioritizes the entity that native free aim or lock-on already reports. The regular bridge scan remains at 200 ms; an additional bounded on-foot aim sample can run at 150 ms without optics or 70–140 ms with optics depending on tier, subject to game tick cadence. This improves the chance of establishing a pre-impact health baseline; it is not extended auto-aim distance.

Critical application requires recent firing evidence or observed ammunition loss, or unarmed attack input, plus confirmed player-attributed hostile health loss. Allies, player, unverified targets and protected gameplay are excluded. The bonus is nonlethal by itself to preserve native death/loot credit. Armor-only loss and killing hits can show observed damage when attribution is available, but extra damage requires verified nonlethal HP loss. Sampling can aggregate multiple impacts; it does not capture every individual projectile or verify headshots. The number displayed reports observed damage plus confirmed extra HP loss, not a predicted roll.

## Controls
F6 → Progression: Critical hit bonuses, Priority target observation, Combat damage numbers, Combat critical telemetry. All are green ON/red OFF switches; controller navigation uses the existing bindings. Character Sheet → Combat tab shows current chance, multiplier, bonus, counters, measured aimed-target distance, and native capability status. LAZARUS implants show current and projected bonuses. Nine supported interface languages retain their existing font and glyph paths. CHC, CHD and CRIT are universal stat abbreviations.

## Inventory Overview and equipment selection
Live Inventory now has one Overview page. Q/E or LT/RT cycle the category selector (including the existing trade/locker/medical/favorites filters). LB/RB move between Equipment, Backpack and Quick Access. The FieldKit main navigation tabs are unchanged. Favoriting still uses V or the Y/RMB contextual item menu, and the same protection/underlying stock is retained.

Use the D-pad or arrow keys to move by the actual geometry of all 27 equipment slots. Confirm on an occupied or empty slot to browse only items whose type fits that slot. Select an item to equip through the existing verified native inventory service. B/Esc returns to the selected equipment pane without closing inventory. Delete/X removes an equipped piece, and NVG still uses its existing toggle. Full outfits remain protected when the native outfit API cannot safely replace them. After closing a picker, a second Back closes the top-level inventory.

The dropdown above body armor is reached by LB from Equipment, or Up from the top equipment row. Choose Save as loadout and enter a name (keyboard or existing controller text input). Up/down selects a saved loadout; A/Enter applies it; left/right selects the delete action (confirm twice). B/Esc returns to Overview. Up to eight saved, character-specific named presets reference owned carried weapons and equipped supported garments. Missing/disabled items fail preflight; restored garments use the existing outfit queue, and the saved held weapon uses the existing equip transaction. No items are created, moved out of the locker, or purchased. Empty clothing slots do not strip currently worn clothing; native refusal stops the remaining queue and reports partial application rather than claiming all changes succeeded. Presets do not override existing safety checks.

Inventory rarity indicators now use the existing tier color as a bounded pulsing inner halo. Green selection outlines remain separate. No extra world effects or textures are added.

## QA boundary
Portable simulation, exact SDK audit, artwork/font validation, package and installer-manifest checks are included. These do not substitute for a Windows run of VISE and GTA gameplay. Test on a backed-up save before replacing a stable installation.
