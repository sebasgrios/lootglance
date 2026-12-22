## Why

LootGlance currently waits for a usable loot-history snapshot before rendering its count labels. Players should see the confirmed-choice counters from the moment a supported new roll opens. The latest Forever update is also an opportunity to simplify the native adapter, and Glance addons should be easy to find together in the AddOns list.

## What Changes

- Review the updated Forever APIs and simplify the roll adapter where verified native events, identifiers, or data make existing work redundant. Keep the addon lightweight, event driven, and free of runtime dependencies.
- Show Need, Greed and Pass counters on the first display of a supported new roll. Begin at zero confirmed choices while the first snapshot is pending, or show the verified totals immediately if available.
- Change the AddOns list category from Lootable to Glance. Coordinate the same category in AuraGlance so the client shows both entries together.

## Capabilities

### New Capabilities

- `addon-list-category` places the standalone addon in the shared Glance category using native manifest metadata.

### Modified Capabilities

- `native-group-loot` initializes counters when the native frame opens and uses the verified, lightweight update path on the target Forever build.

## Impact

This is a v1.1.0 follow-up to the approved [custom die icon proposal](https://github.com/sebasgrios/lootglance/pull/8). It covers the runtime adapter and presentation path, manifest category, and affected checks and documentation. AuraGlance's matching manifest value requires a companion change in its repository. [Issue #9](https://github.com/sebasgrios/lootglance/issues/9)
