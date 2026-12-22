# Architecture

LootGlance implements the event adapter, roll state and native presentation. Its [Forever compatibility assumptions](FOREVER_FEASIBILITY.md#compatibility-in-v1) remain provisional.

| Component | Responsibility |
| --- | --- |
| Forever adapter | Validate the client capabilities and roll correlation, subscribe to confirmed lifecycle and data events, normalize snapshots, and resolve native name and class resources. |
| Roll state | Pure Lua model keyed by active roll and player GUID. Replace a snapshot only when authoritative, derive counts and the category roster from the same data, and release a roll's state when its lifecycle ends. |
| Native presentation | Attach passive labels once per frame and associate them with the current roll. Show zero confirmed choices during the supported initial state and skip writes for unchanged counts and hovered roster text. Append one roster entry to the native tooltip and clear bindings when the frame is recycled. |

The TOC loads `Rolls.lua`, `View.lua` and `Forever.lua` through a single addon namespace. The native AddOns list reads the packaged TGA through `IconTexture` and organizes the addon using the `Glance` category. The runtime uses Lua 5.1 and reuses client labels, fonts and class visuals.

Read on data or lifecycle events, with work proportional to the affected drop. Require a native key to distinguish simultaneous duplicate items, maintain one decision per player, and preserve the native click and hover scripts. Additive hooks and addon-owned visual regions keep runtime changes localized. See [ADR 0001](decisions/0001-confirmed-roll-identity.md).
