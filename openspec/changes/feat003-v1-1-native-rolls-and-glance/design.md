## Forever source review

The [December 18, 2026 Forever source export](https://github.com/Gethe/wow-ui-source/commit/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5) is labeled 1.60.1 (71542). The generated Loot, LootHistory, and AddOns API documentation, Classic roll event routing and implementation, and AddOns list Lua were compared against the 71139 export. Those six files are identical in the two exports. Verify the deployed build, interface ID, and addon-context behavior in the live client before changing the compatibility assumptions.

- [Native roll start](https://github.com/Gethe/wow-ui-source/blob/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/Blizzard_APIDocumentationGenerated/LootDocumentation.lua#L405-L416) exposes the roll ID, duration, and optional loot handle. [Loot history](https://github.com/Gethe/wow-ui-source/blob/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/Blizzard_APIDocumentationGenerated/LootHistoryDocumentation.lua#L58-L73) uses an encounter ID and loot-list key. Its documented [drop and player fields](https://github.com/Gethe/wow-ui-source/blob/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/Blizzard_APIDocumentationGenerated/LootHistoryDocumentation.lua#L143-L175) provide neither a native roll identifier nor an explicit manual-Pass marker.
- Prefer a native binding or event when its identity, timing, payload, and accessibility are verified on the target build. Preserve the existing conservative behavior for unavailable or ambiguous decisions. Retire a fallback only after equivalent behavior is demonstrated in the client.

## First display

Initialize the counts when a newly opened, supported native frame is bound to its readable active roll ID. Pending-first-snapshot state shows zero confirmed Need, Greed and Pass choices. If a valid snapshot is already available, render it on first display. Keep pending-first-snapshot state distinct from a failed read, an unsupported source, or a stale snapshot. Each confirmed choice still requires a verified association with that roll. The Pass counter and roster include only explicit manual passes. Preserve native feedback on disabled buttons and clear state and labels when the frame closes or is reused.

## Runtime work

Reuse the roll model and native view. The current path expands history snapshots, scans for frames, rebuilds a party or raid name map, and sorts tooltip rows on eligible updates. Measure repeated work over the same roll trace before and after refactoring. Check reductions in frame scans, roster lookups, or tooltip work while preserving GUID deduplication, readable values, exact roll isolation, and the tooltip's next visible update. Use event-driven updates restricted to the affected roll and bounded state. Keep native button eligibility, hover, confirmation, and close behavior.

## Shared AddOns list category

The [Forever AddOns list](https://github.com/Gethe/wow-ui-source/blob/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/Blizzard_AddOnList/AddonList.lua#L453-L495) reads `Category` and reuses a list node keyed by the exact category string. Set `## Category: Glance` in the LootGlance TOC. [AuraGlance's inspected TOC](https://github.com/sebasgrios/auraglance/blob/8bb8d024155ae3cc93c772fe18313fee1b4bc6cf/addon/AuraGlance/AuraGlance.toc) has no category. Its companion change must use the same value. Both addons retain their own entries and can still be enabled independently.
