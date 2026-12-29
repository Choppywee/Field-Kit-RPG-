> **2.2.1 validation:** The runtime additionally rejects unknown manifest/recipe fields, malformed UTF-8, sparse metadata, invalid destinations, and every copy of a duplicated add-on ID. Valid v1 manifests and the existing preparation workflow are unchanged. Malformed or failed operations are isolated without automatic craft replay.

# FieldKit 2.2.0 — Batch and strategic supply add-ons

The existing v1 manifest schema is retained. Recipes without a destination still use the backpack exactly as before. The Add-ons manager now allows left/right or D-pad batch selection **1–5** on a recipe; ingredients and outputs scale together and are committed atomically. No background jobs or extra watched files are created.

New optional recipe property: `"destination": "settlement"` or `"destination": "farm"`. An omitted destination means the original backpack output. With a destination, valid output IDs are:

| Destination | Approved outputs |
|---|---|
| settlement | food, water |
| farm | seeds, fertilizer, farm_water, animal_feed |

Inputs remain 1–3 approved backpack supply IDs, 1–10 per input. A single output is 1–5 units and strictly fewer than total consumed inputs; a batch is at most 5 repetitions. The 100,000-unit farm or settlement stock cap is checked before any changes are saved. Missing settlement, insufficient ingredients, full storage, busy state, character change or save refusal cancels the entire conversion. No payments, XP, actor creation or direct storage writes are exposed. Existing per-add-on fingerprint approval remains unchanged.

Copy `examples/settlement-support.json` into the immediate `addons/` folder to try the supplied nine-language example, then run FieldKit_Prepare_Addons.bat and FieldKit_Setup.bat with VISE stopped. It is an optional example, not enabled or inserted automatically into existing player registries. The compiler rejects the new destinations on pre-2.2.0 packages. The new schema is documented in `sdk/addon.schema.json`. Existing cooperative external-mod protocol is unchanged: no force unloading or arbitrary mod control.

To open ADD-ONS from General, press Q/LT twice (TABS now follows ADD-ONS).

---

# FieldKit 2.1.0 — Korean localization (한국어)

Korean is the ninth supported interface locale (saved ID 9; the original IDs 1–8 are unchanged). In-game choose Settings → Language → Interface language → 한국어. Setup provides option 9 or the command-line locale ko-KR (alias ko). Korean is opt-in; existing languages and settings remain selected during normal updates. The Korean dictionary covers 1,845 entries, including all 1,311 unique existing base/expansion translation keys plus 534 additional entries, notably Settings descriptions and Fractured controls. 1,715 static Korean label rasters and a separate OFL Korean font subset with 655 bitmap glyphs support native-atlas-independent rendering and dynamic numeric text. The original eight-language files and all other shared art are unchanged. Legacy English-only item names, some unregistered status/details, authored narrative, external mod labels, and user-generated names may remain English. Translation has not been reviewed by a native Korean speaker or tested in the live Windows game.

The existing add-on manifest API v1 remains compatible. The optional `ko-KR` field can be supplied on display name, description, and recipe names. Older eight-language JSON manifests remain valid and unchanged; Korean uses the built-in translation for known English labels and otherwise uses English. New optional Korean strings must use glyphs from the bundled subset. Copy custom manifests into the new release and re-prepare as usual. No gameplay functionality or save structure changes other than accepting language ID 9.

# FieldKit Inventory 2.0.1 — Add-ons switch consistency

The Add-ons manager now uses the exact shared FieldKit Settings toggle renderer for master, individual local, and cooperative mod switches. A confirmed ON is green with its knob at the right; OFF is red with the knob at the left. The localized state label remains visible. Confirmation, waiting for acknowledgement, refusal and conflict are neutral statuses, not misleading switches. Recipes, refresh and external menu actions remain action rows. This is a presentation-only patch; no add-on API, limits, state ownership, storage format or installer behavior changed.

# FieldKit 2.0 — Add-ons developer kit

## Zero additional VISE script slots: JSON add-ons

1. Extract this FieldKit release. Keep the `addons/` folder **beside** FieldKit_Setup.bat, not inside the VISE packages directory.
2. The included `supply_workshop.json` is already compiled and shipped disabled. It demonstrates a recipe converting three bandages and one water bottle into a first aid kit. Use it as a template. Copy `examples/manifest-template.json` to a new unique `addons/<your-id>.json`, edit its ID, version, localized name/description and recipes.
3. Run `FieldKit_Prepare_Addons.bat` (requires Python 3; no third-party packages). Alternatively run `python tools/prepare_addons.py --check` to validate only, or `python tools/prepare_addons.py` to prepare the release. It reads only the immediate JSON manifests, rejects invalid/duplicate manifests atomically, and rebuilds one fixed-size data-only registry plus its existing owned manifest hash. It never executes add-on text, reads unrelated mods, or changes installer ownership. Do not edit the generated Luau registry manually.
4. Run FieldKit_Setup.bat to update the existing installation; restart VISE/game to refresh the registry safely. Keep your source JSON manifests when replacing the extracted release, and re-prepare them against the new API/version. The add-on source folder intentionally is not deployed into the watched VISE package. This keeps file count and script slots fixed and avoids live script discovery.
5. In FieldKit, F6 → **ADD-ONS** (Q/LT from General), turn on **Enable local add-ons**, then toggle each add-on individually. Select a recipe and confirm twice to close Settings and request a single atomic conversion on the next eligible live free-roam tick with the backpack enabled. No changes are made on first confirmation; the request is canceled if the player, save, or eligibility changes. Remove an add-on by removing its JSON and preparing/installing again. Previously crafted supplies remain normal backpack items. Changing manifest contents invalidates that add-on's prior enable approval, even if its version was not changed.

Schema: `addons/sdk/addon.schema.json` (editor assistance only; compiler is authoritative). Locale order: English, Simplified Chinese, German, Spanish, French, Russian, Taiwan Traditional Chinese, Hong Kong/Macau Traditional Chinese. Custom text must use the existing bundled glyph coverage; the compiler refuses unsupported characters rather than allowing unsafe native text rendering. Manifest filenames do not become module names. Use globally unique lowercase IDs e.g. yourname.supplyworkshop.

## Hard limits

| Limit | Enforcement |
|---|---|
| Local add-ons | 8 JSON files, 16 KiB each |
| Recipes | 4 per add-on, 32 total |
| Generated registry | One data-only Luau file, max 64 KiB; no new VISE script slots or asset files |
| Recipe inputs | 1–3 different approved supply IDs; 1–10 units per input |
| Recipe output | One different approved supply ID, 1–5 units, fewer units than all inputs combined |
| Allowed supply IDs | ration, snack, water, bandage, medkit, battery, tourniquet, ammo_cache |
| Names/descriptions | All 8 locales, 44/100 characters, supported glyphs only |
| Execution | Explicit confirmation only; no ticks, timers, natives, threads, arbitrary functions, custom script execution, cash/XP changes, weapon grants, entity spawning or raw save access |
| Persistence | One bounded global VISE preference key, fingerprinted by exact manifest. Recipe results go through existing per-character backpack capacity and atomic save |
| Discovery | Only while explicitly scanning from the Add-ons screen; 8 cooperative control IDs and 16 VISE UI Kit menus maximum |
| External toggle | Explicit two-step targeted request; one pending request, exact token+nonce acknowledgement; adapter caps each scan at 16 unique requests; no retry loop or forced unloading |

Approved supplies and limited recipe operations are the initial safe API. More host-managed capabilities can be introduced in later API versions without opening unrestricted native or save calls.

## Existing VISE mods and optional cooperative adapter

VISE SDK 1.2 documents `vise.events.on/emit` and the SDK UI Kit's shared Mods menu. **Discover participating mods** sends a single hello/scan. FieldKit can list registered UI Kit menus and request the selected owner's menu to open, after closing FieldKit. It does not claim that all installed mods are discoverable, read private script data, alter their package manifests, or stop their running code. Only printable bounded registered display names are shown.

For a standalone mod that opts in to FieldKit control, copy `sdk/fieldkit_addon_client.luau` into your own package's scripts/lib and integrate it as shown in `examples/cooperative_example`. The example is NOT installed by FieldKit Setup. If you deliberately install the sample package, copy it to the runner packages directory only when VISE is stopped, respect VISE max_scripts and package budgets, then restart. Unlike a JSON add-on, a separate package uses a VISE script slot.

The adapter's `connect(vise, metadata, read, apply)` registers one passive subscription. Provide a unique lowercase package-style ID, printable ASCII display name, X.Y.Z version, a boolean read function and an apply function returning true only when the requested feature state is applied. Your code owns its own settings persistence and cleanup. The toggle should be limited to your own optional feature, not other mods or host systems. Your script must honor the requested state, not treat disabled as forced script unload. It must also implement its own fault, native safety, and world-phase safeguards. The example records only a private boolean flag.

Protocol events (API version 1):

| Event | Payload |
|---|---|
| fieldkit.addons.v1.request | `{kind="scan",api=1,token=...}` |
| fieldkit.addons.v1.response | `{kind="announce",api=1,token=...,id=...,name=...,version=...,capability="toggle",enabled=boolean}` |
| fieldkit.addons.v1.request | `{kind="set",api=1,token=...,id=...,nonce=...,enabled=boolean}` |
| fieldkit.addons.v1.response | `{kind="ack",api=1,token=...,id=...,nonce=...,accepted=boolean,enabled=boolean}` |

A mod can refuse or ignore commands. FieldKit reports acknowledgement only for the matching request and reported state. Refresh clears pending requests, duplicate conflicting IDs, and discovery results. Closing Settings clears the local discovery session and confirmations. Local add-ons master toggle affects only FieldKit-managed JSON add-ons; independently running mods retain their own state. Event-bus tokens correlate requests, **not authenticate senders**; third-party scripts are outside FieldKit's trust boundary and must be vetted. No remote event can grant inventory or invoke the local recipe transaction.

## QA and troubleshooting

Read FIELDKIT_2.0_GUIDE.md and docs/QA_2.0.0.txt. Local manifests can be validated without running the game; runtime tests use a mock VISE host and SDK declaration comparisons. Actual Windows/VISE discovery and lifecycle still need in-game testing. Never install untrusted standalone Luau or native ASIs. If any add-on is incompatible, disable it, remove the source manifest, re-prepare, reinstall, and restart.
