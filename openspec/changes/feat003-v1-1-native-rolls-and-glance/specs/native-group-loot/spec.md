## ADDED Requirements

### Requirement: Show confirmed-choice counters when a new roll opens

LootGlance SHALL render the Need, Greed and Pass counters on the first display of a supported new native roll with a verified active frame and a supported decision source. While the first snapshot is pending, each counter SHALL show zero confirmed choices. When a usable snapshot is already available for that roll, the first display SHALL show its verified totals. The Pass counter SHALL include only confirmed manual passes.

#### Scenario: New roll before any confirmed choice

- **WHEN** a supported new native roll opens and the first loot-history snapshot is pending
- **THEN** Need, Greed and Pass each show zero from the first display
- **AND** the first confirmed choice changes only its own category for that roll

#### Scenario: Snapshot already present at frame bind

- **WHEN** the frame opens for a supported new roll with a verified snapshot already available
- **THEN** its confirmed totals appear on the first display

#### Scenario: Explicit, automatic and unclassified passes

- **WHEN** a roll snapshot contains one explicit manual pass, one automatic pass and one pass with no readable manual marker
- **THEN** Pass shows one and its roster contains only the player who explicitly passed

#### Scenario: Unsupported source or reused frame

- **WHEN** the decision source is unavailable or a frame closes or becomes bound to another roll
- **THEN** the old labels and choices are cleared
- **AND** the replacement roll can initialize only once its own support and frame binding are verified

### Requirement: Keep the roll update path native and lightweight

LootGlance SHALL prefer verified Forever APIs and lifecycle events. It SHALL restrict decision updates to the affected active roll, preserve native controls, and keep runtime state bounded without continuous polling or external dependencies.

#### Scenario: Repeated update or unrelated roll

- **WHEN** the client repeats an unchanged decision snapshot or updates a different roll
- **THEN** unchanged labels and roster text are not rebuilt
- **AND** each roll continues to show only its own confirmed choices
