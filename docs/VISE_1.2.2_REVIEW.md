# VISE 1.2.2 SDK compatibility & optimization review

Inputs: developer SDK 1.2.0 and user-provided 1.2.2 Windows x64 archives. Static comparison and FieldKit portable harness; no Windows binaries executed.

| Finding | Decision |
|---|---|
| Seven changed files, no added or removed paths | SDK comparison recorded; no SDK artifacts copied into FieldKit. |
| Native name/hash profile, Luau API header, canonical helpers byte-identical | No new native calls or signature changes. |
| The three core SDK ABI structs used by the existing C bridges match both SDKs | Retain all five shipped ASIs byte-for-byte. |
| Game UI API has four appended optional native Settings methods: conditional page-row visibility, choices, setter and dependency mask | Useful future targeted integration for conditional settings. Requires version/size checks and native UI validation; custom FieldKit keeps its existing switches, localization, and control scheme. |
| New bundled pause-entry flag | No change. FieldKit retired the pause bridge and must not reintroduce it. |
| UI Kit shared Mods chord now RB + DPAD_DOWN | Potential conflict with FieldKit Party default. Preserve saved bindings, use keyboard or remap if necessary. |
| Updated four Windows offline host/test/demo/plugin binaries | No assumption that internal performance changed; cannot run PE host here. |
| Faction holdings draw was six full 40-site scans | New single-pass count all six factions, at most 40 site inspections rather than 240 per Factions render. Fallback old method retained. |
| Farm automatic worker selection | One bounded load scan across up to 72 plots and one pass across up to 100 settlers, only on explicit action. No polling or NPC calls. |

The four additional native Settings methods are not exposed as verified Luau integration in the supplied changes. Reimplementing the FieldKit overlay, native pause or money/actor systems solely because of this SDK update would risk breaking compatibility; none was attempted. Future candidates: optional native conditional settings page and a live Windows 1.2.2 offline-host smoke test followed by an in-game trace/profile at high NPC counts. The audit validates declared names and selected structs, not native signature semantics, ABI behavior, actual frame times or game crashes.
