# FieldKit 0.9.1 verification

Target: VISE runner 0.9.9 / native map 1.0.2.1. Offline only, no launched game.

- Luau compilation: eight scripts.
- Native strict validator from MIT VISE upstream using the supplied runner's native map and VISE ABI patch table: zero errors / warnings.
- Offline Luau model/host test suite: passed. See `tests/mock_host.luau`.
- Native pause mock: stale readiness accepts selection; fallback draw calls, slider edit, acknowledged Lua, timeout and close/unregister. Passed.
- Native progression mock: managed nearby entity data bounds / target guards. Passed.
- Windows x64 pause bridge compiled with Zig CC; progression bridge carried over from validated 0.9.0.
- Native functions were checked against supplied VISE reference examples and upstream VISE 1.0.2.1 reverse-engineering ABI documents. Examples used include chaos_guns, inventory carry helpers, sandbox fire, custom weapon giving, and the native API header.
- The complete game's stock remote locker transfer, full native trade catalog, stock Tyrone sale, weapon base-stat data, fire-rate and ballistic-range setters, and compatible attachment purchase transaction have not been verified and are not represented as working native integration. See README for exactly what is implemented.
