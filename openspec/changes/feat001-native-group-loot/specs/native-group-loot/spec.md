## ADDED Requirements

### Requirement: Confirmed native roll counts

LootGlance SHALL show a compact count beside each existing Need, Greed and Pass button for a supported active roll with verified identity and a usable data source. It SHALL count each verified player at most once in the category of their latest confirmed applicable choice. It SHALL refresh the affected roll when new confirmed decisions are observable.

#### Scenario: Explicit decisions and pending players

- **WHEN** a roll has two confirmed Need decisions, one confirmed Greed decision, one explicit Pass and players whose decisions are still unknown
- **THEN** the counters show 2, 1 and 1, respectively
- **AND** unknown decisions and choices outside the three supported categories contribute to none of the counters

#### Scenario: Duplicate and updated observations

- **WHEN** a player's same decision is observed again or an authoritative snapshot replaces it with another supported decision
- **THEN** the player contributes once to the category in the current snapshot

#### Scenario: Independent rolls for identical items

- **WHEN** two simultaneous active rolls have the same item link and distinct verified identities
- **THEN** decisions update only the roll they belong to
- **AND** completing, cancelling or replacing one roll clears its state and leaves the other roll intact

#### Scenario: Unavailable or ambiguous roll data

- **WHEN** the client data source is unavailable or the addon cannot bind a native frame to an exact drop
- **THEN** the addon leaves that roll undecorated instead of showing inferred counts

### Requirement: Category-specific cursor tooltip

LootGlance SHALL show a native-style cursor-anchored tooltip on a supported roll button. It SHALL list only the characters with a confirmed decision in that category and use the native class icon and official class color for the full display name when the corresponding class data and resources are available.

#### Scenario: Names and classes

- **WHEN** a hovered category contains characters with verified class and name data
- **THEN** each entry shows the client's name, including the surname when provided, with its class icon and class-colored full text
- **AND** entries with missing metadata use the available game-provided name and render without any unverified surname, class icon or color

#### Scenario: Refresh while hovered

- **WHEN** another character's confirmed choice changes the hovered category while the tooltip is visible
- **THEN** the displayed list refreshes without requiring a new hover
- **AND** leaving the button or retiring its roll clears the owned tooltip

### Requirement: Native behavior and client compatibility

LootGlance SHALL use additive presentation and verified Forever APIs. It SHALL preserve native eligibility, hover feedback, click behavior, confirmation dialogs and roll lifecycle. It SHALL use client-localized roll labels and operate without external runtime dependencies or continuous polling.

#### Scenario: Original interaction remains available

- **WHEN** the player hovers an unavailable choice or uses a native roll button that opens a confirmation dialog
- **THEN** the original feedback and dialog behavior still work
- **AND** the addon casts no roll on the player's behalf

#### Scenario: Unsupported or unverified client

- **WHEN** the required Forever compatibility or native UI binding cannot be verified
- **THEN** the addon leaves the stock UI functional without augmentation
