---
name: documentation-sync
description: Audit LootGlance documentation and evidence after implementation and before opening or updating a functional pull request.
---

# Documentation sync

1. Compare the PR diff with its linked issue, approved OpenSpec change and planned scope.
2. Read the README, architecture, feasibility report, testing guide and changelog. Update affected claims and preserve versioned source references.
3. Record commands and outcomes. For client checks, record who tested what, on which build, locale and UI scale. Mark unexecuted scenarios and unresolved compatibility assumptions.
4. Update completed OpenSpec tasks. If every required criterion has evidence, prepare the canonical specification and dated archive together. Otherwise retain the active change and list the outstanding criteria in the PR.
5. Review the final diff for license and source provenance, stale links, package contents and unsupported claims. Summarize the documentation changes and evidence in the PR.
