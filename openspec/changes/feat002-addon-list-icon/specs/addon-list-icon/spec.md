## ADDED Requirements

### Requirement: Show the selected icon in the AddOns list

The LootGlance AddOns list entry SHALL display the approved die icon using the client's icon texture metadata at the list's 20 × 20 interface-unit size.

#### Scenario: Identify LootGlance in the AddOns list

- **WHEN** a player opens the Forever AddOns list with the packaged addon installed
- **THEN** the LootGlance entry displays the selected die icon with a recognizable outline and pips at the list's size

### Requirement: Package the declared texture

The installation ZIP SHALL contain the custom texture at the case-exact path addressed by the installed TOC's `IconTexture` reference.

#### Scenario: Install from the ZIP

- **WHEN** the LootGlance ZIP is extracted into `Interface/AddOns/`
- **THEN** the installed TOC's icon reference resolves to the shipped square texture

#### Scenario: Package with a missing icon

- **WHEN** the TOC references an addon-local icon that is missing
- **THEN** the packager fails before writing the ZIP
