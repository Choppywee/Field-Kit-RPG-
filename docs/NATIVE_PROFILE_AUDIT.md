# Game profile and progression native audit (GTA VI 1.0.2.1)

Reference: supplied VISE 0.9.9 native catalog, plus the matching local VISE SDK/native documentation and MIT-licensed menu implementation. No game binary or live player data accessed; actual results must be verified in story mode.

| Character screen field | Source |
|---|---|
| Criminal profile / morality | PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE / _LEVEL / _CONDITION |
| Pocket wallet | Existing FieldKit native wallet read |
| Height | PED::_GET_PED_HEIGHT |
| Weight rank | ATTRIBUTE::GET_ATTRIBUTE_RANK, verified index 14 (not kilograms) |
| Muscle rank | Same, index 29 |
| Health / stamina rank | Same, indices 30 and 31 |
| Current / maximum health | ENTITY::GET_ENTITY_HEALTH and PED::GET_PED_MAX_HEALTH |
| Current / maximum stamina | PED::_GET_PED_STAMINA and PED::_GET_PED_MAX_STAMINA |
| Focus | PLAYER::IS_SPECIAL_ABILITY_ENABLED / _GET_PLAYER_SPECIAL_ABILITY_METER, slot 0 |
| Strength, cardio, focus training level | STATS::STAT_ID_IS_VALID and STAT_ID_GET_INT, known protagonist-specific scope and known current-level keys, with 1-based display |
| Sleep, nutrition, calories, exact kg, body shape, body fat | No verified meaning/identity/read interface; intentionally displayed as unavailable |

VISE's plugins/vise-menu/src/ped_attributes.hpp lists verified indices 14, 29, 30 and 31, muscle/weight bounds 0–100, health/stamina rank bounds 1–1000. Its training_levels.hpp documents native physique levels 0–3 and Lucia strength 0–4; training_levels.cpp synchronizes native training stats with managed script records. Writing a raw training enum beyond its supported range is not safe. Its physique record exposes raw presentation fields, not documented nutrition/calorie/fat/sleep data, and locating it requires a separate script-arena scanner; FieldKit does not scan or modify that memory.

VISE's docs/re-deep/issue-244-sleep-recovery-audit.md specifically reports no verified Luau sleep/tiredness helper. It discusses unverified managed script symbols and warns of crashes when scripts are invoked with guessed arguments. No such calls ship here. A verified stat ID, supported getter, or actual documented game interface for each missing field is needed before connecting it. Native names and signatures are validated against the matching SDK, and the simulation mocks readbacks; engine acceptance is still untested.

Stat upgrades use native gameplay effects only and keep the existing independent character rank ledger. Native modifiers are not the same thing as extending stock physique training's level table. See README for the mapping, bounds and reset behavior.
