## Context

The pinned Forever UI export shows an event-driven loot history keyed by encounter and drop, while the Classic-family native roll dispatch uses a roll ID. The available source does not establish a safe mapping between those keys. Native Group Loot frame bindings, event timing and actual data visibility need a game-client check.

## Goals / Non-Goals

**Goals:** Keep the native interaction unchanged, show only confirmed decisions, and update just the affected roll or visible tooltip.

**Non-goals:** A separate loot window, persistent history, polling, communication between addons, or support for other clients.

## Decisions

1. **Verify data and keys first.** Trace native roll activation, cancellation and reuse, and history updates in the same session. Use a proven one-to-one correlation for every displayed roll. Item links and item IDs are insufficient when duplicate items can roll concurrently.
2. **Normalize at the boundary.** When the Forever client confirms the pinned history contract, use the symbolic NeedMainSpec and NeedOffSpec states as Need, Greed as Greed, and explicit Pass as Pass. Exclude NoRoll, Transmog, malformed rows and unproven states. Replace a roll snapshot on authoritative refresh, keyed by player GUID.
3. **Keep the UI additive.** Bind after the native frame acquires its roll, attach non-interactive labels and use additive hover/hide hooks. Preserve native feedback, including ineligibility reasons. Clear the widget binding on hide, cancellation or reuse. Use an owned native-style tooltip anchored at the cursor and redraw its category only when its roll data changes.
4. **Use native identity and assets.** Use verified client display names, including surnames where available, and native class resources. Treat absent fields as unknown. Prefer a verified member unit for name enrichment and use the exact game-provided history name as fallback. Strip or escape display markup where needed without using display names as identity.
5. **Leave unverified rolls undecorated.** Incomplete reads may update the view only where identities and choices remain provable. If a data limitation prevents the requested behavior, return to the owner with evidence before revising scope.

## Risks / Trade-offs

- A history event available only after resolving a roll cannot power the live display. Verify event timing with multiple players, including explicit Pass and timeout.
- Simultaneous identical items require a verified mapping. Do not silently correlate by item link, item ID, order or time.
- Shared tooltips, pooled frames and protected state can regress stock behavior. Check hover, confirmation, combat and frame reuse in Forever before archive or release.

## Migration Plan

There is no saved state or conversion. Removing the addon restores the standard UI after reload.

## Open Questions

- What is the current supported Forever build and reliable runtime discriminator?
- Can addon code observe accessible decisions and an exact frame-to-drop mapping before resolution?
- Which name fields contain surnames for remote players, and which class assets and hooks are available on the target build?
