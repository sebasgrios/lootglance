## Why

Players deciding how to roll on group loot cannot see the choices already made by the rest of the group alongside the native controls. LootGlance should present that information without diverting them to another window or changing how they roll.

## What Changes

- Add compact Need, Greed and Pass counts to the corresponding existing buttons.
- Show a cursor-anchored list of the characters in the hovered category, with native class icons and class-colored display names where available.
- Update counts and the open tooltip from confirmed client data for the exact active roll.
- Keep the stock roll controls, confirmation dialogs and eligibility behavior intact.

The first version targets Forever only. It adds no settings, persistence, roll automation, extra roll categories, chat inference or inter-addon messages. The change depends on an in-game demonstration of timely confirmed choices, unambiguous roll correlation and safe access to native controls.

## Capabilities

### New Capabilities

- `native-group-loot`: Live counts and hover details on the existing Group Loot buttons.

### Modified Capabilities

None.

## Impact

The expected implementation is limited to `addon/LootGlance/`, tests for the feature, and the affected project documentation and changelog. An initial package must pass the release checks and the documented Forever client matrix. See the [feasibility report](../../../docs/FOREVER_FEASIBILITY.md).
