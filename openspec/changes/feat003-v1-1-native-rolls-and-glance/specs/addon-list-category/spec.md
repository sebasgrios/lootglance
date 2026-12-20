## ADDED Requirements

### Requirement: Share the Glance category with AuraGlance

The LootGlance installation SHALL declare `Glance` as its native AddOns list category.

#### Scenario: LootGlance is installed on its own

- **WHEN** the player opens the native AddOns list with LootGlance installed
- **THEN** the LootGlance entry appears in the Glance category

#### Scenario: Both Glance addons are installed

- **WHEN** LootGlance and AuraGlance are installed with the same `Glance` category metadata
- **THEN** the native list displays both independent addon entries under a single Glance category
