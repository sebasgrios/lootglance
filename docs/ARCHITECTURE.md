# Proposed architecture

The runtime is deferred pending the [Forever feasibility evidence](FOREVER_FEASIBILITY.md). The design keeps game-facing assumptions in one place.

| Component | Responsibility |
| --- | --- |
| Forever adapter | Validate the client capabilities and roll correlation, subscribe to confirmed lifecycle and data events, normalize snapshots, and resolve native name and class resources. |
| Roll state | Pure Lua model keyed by active roll and player GUID. Replace a snapshot only when authoritative, derive counts and the category roster from the same data, and release a roll's state when its lifecycle ends. |
| Native presentation | Attach passive labels once per frame, associate them with the current roll, and reuse one native-style cursor tooltip. Refresh only the affected roll or visible tooltip and clear bindings when a native frame is recycled. |

A small bootstrap wires these components through a single addon namespace. Keep the module order in `addon/LootGlance/LootGlance.toc` when implementation starts. Use Lua 5.1 syntax and Lua-only runtime files for the first version. Reuse client labels, fonts and class visuals. No saved variables or external runtime dependencies are needed.

Read on data or lifecycle events, with work proportional to the affected drop. Require a verified key for duplicate-item safety, maintain one decision per player, and preserve the native click and hover scripts. Additive hooks and addon-owned visual regions keep runtime changes localized. See [ADR 0001](decisions/0001-confirmed-roll-identity.md).
