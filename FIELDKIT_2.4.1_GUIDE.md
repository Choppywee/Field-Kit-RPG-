# FieldKit 2.4.1 — Settlement Life & Recruitment Hotfix

## Update safely

Use the existing FieldKit installer in Update mode. Back up your character saves and current FieldKit installation before updating. The package ID, native plugin entry points and all existing keybindings remain the same. Existing settlements receive adult life profiles on their first simulation tick or life-related transaction. Older saves without life records are accepted. A pre-2.4.1 reader cannot be assumed to understand the new records, so retain the pre-update save for rollback.

## Party recruitment

The previous purchase guard treated any background companion deployment as a busy recruitment system. Manual civilian, police and military purchases now take priority over background model loading. If an existing companion has already submitted a creation request or is being claimed, one manual hire can queue behind that operation. A second manual request is refused without replacing the first. Cancel a queued recruit with the existing Remove binding (typically X/controller or Delete/keyboard) on the recruit side. If a model or roster is not confirmed, the request fails conservatively; no early charge. Native identity, exact tracked creation, friendly group/loyalty, save verification and payment/refund protections are unchanged. The mod never assumes an unregistered world NPC is a party member.

## Base of Operations > Territory

D-pad up/down moves by one grid row (8 territories); left/right moves within the row. Keyboard arrows behave the same. Page up/down moves two rows. Selection clamps at the grid edges; changing selection clears an outstanding conquest/kingdom confirmation. The latest battle reports the number injured and fallen. Conquest rewards, the alignment ledger, territory loss and kingdom prestige remain in place.

## Base of Operations > Settlers

Every resident now has a stable identity, age and four individual stats (0–100):

- Health — current physical condition; recovery is supported by supplies and medical facilities.
- Morale — supply security, wounds and the impact of losing a partner.
- Energy — rest, supplies, deployment and recovery.
- Social — household stability and partnered affinity.

Conditions include healthy, sprain, wounded, fever, exhausted and fallen. Affected adults temporarily cannot work, travel on expeditions, train, arm or contribute to battle strength. They recover on the existing 30-second settlement simulation cadence; medical facility level 3+ with power accelerates recovery. Medical care is the existing facility, not a new manual treatment inventory. Scarcity and high radiation can cause ailments. Health cannot fall to zero from routine scarcity or aging; fatalities arise from the strategic battle system. Injuries preserve the existing farm assignment until recovery, while fatalities clear it. A fallen adult is shown until the vacant roster slot is reused. The lifetime loss count survives replacement.

### Families and growth

When the settlement has sufficient food, water, happiness and housing, eligible adult residents can automatically form a partnership. Mutual affinity (bond) increases during stable cycles. Two available, sufficiently bonded adult residents can welcome a child, consuming five food and five water; a household is capped at two recorded children. Residents retain stable parent IDs even if an old slot is reused. Known close relatives are excluded from pairing; this is not a full multigeneration genealogy database. Housing capacity is 10 residents per housing level, capped at 100. Existing adult immigration/hiring still occurs. An infant is age 0–2, a child is age 3–17, and age 18+ is adult. One simulated year elapses every six active 30-second colony ticks (three minutes), about 54 active minutes from birth to adulthood. Children are abstract household records rather than world-spawned entities. They consume supplies and occupy housing, but cannot be armed, assigned, sent to combat, or selected as casualties; adult actions become available at 18. Age caps at 100. No explicit adult interaction is represented.

### Combat consequences

Conquest odds and rewards still use the existing faction/campaign formula. An assault may injure one available adult and, when at least three eligible adults are present, may lose one adult; failed assaults always injure an eligible adult and have higher fatality odds. Territorial defense losses can incur the same consequences. The deterministic casualty roll is tied to the campaign state rather than re-rolled on a failed save. Campaign injury timers persist. Children, already deployed or recovering adults are excluded. Births, deaths, total injuries, most recent battle casualties, four stats, age, partners and parent IDs are saved in optional bounded character-bound records. Prestige does not reset resident lives.

### Compatibility and QA

The prior five ASIs, audio, weapon illustrations, add-on interface, category toggles and green/red switch visual language remain untouched. No new native functions or hooks. Full portable integration/regression and SDK header/profile audit are available in docs/QA_2.4.1.txt. Preview images are generated from actual mock-host UI draw commands; they are not live-game captures. Windows/Vodka/VISE gameplay and your exact save cannot be tested in this environment. See KNOWN_ISSUES.md and TESTS.md.
