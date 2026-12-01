# ADR 0001 — Render only confirmed decisions for a verified native roll

**Status:** Proposed with the initial OpenSpec change.

The Forever source export contains two identity schemes. The native roll start event identifies a roll by `rollID` and optionally `lootHandle`. Structured decision history identifies the drop by encounter and loot list key. Both references may be valid even when two drops have the same item link.

Use structured client events and decision snapshots once their availability, timing and correlation are verified in Forever. Store decisions by verified drop binding and player GUID. Leave a roll undecorated when the binding or source cannot be established. Never infer Pass from latency, missing data or timeout.

This avoids misreporting one item's or player's decision as another's. It keeps implementation contingent on proof of the mapping. Chat text parsing and item-link matching cannot satisfy the isolation requirement, and addon-to-addon communication would depend on peer installation and introduce trust and coverage gaps.

[Feasibility evidence](../FOREVER_FEASIBILITY.md) · [Initial design](../../openspec/changes/feat001-native-group-loot/design.md)
