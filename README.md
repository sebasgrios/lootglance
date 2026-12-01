# LootGlance

LootGlance adds Need and Greed counters and hover rosters to the standard Group Loot buttons in World of Warcraft: Forever. The current installable alpha, `0.1.0-alpha.6`, is available as a development ZIP. In the AddOns list, look for LootGlance under **Lootable**, with the native Greed coin icon.

Extract the `LootGlance` folder into the Forever client's `Interface/AddOns/`, enable it in the AddOns list, and use Group Loot normally. The compatibility probe is separate and is not required. The alpha leaves the native UI untouched when it cannot read or match a live history drop. It suppresses ambiguous duplicate items and only shows Pass if the snapshot explicitly distinguishes a manual pass. See the [Forever feasibility report](docs/FOREVER_FEASIBILITY.md#installable-alpha) for the limits of this build.

- [Contributing and Codex Cloud setup](CONTRIBUTING.md)
- [Architecture and decisions](docs/ARCHITECTURE.md)
- [Test and release process](docs/TESTING.md)
- [Initial OpenSpec proposal](openspec/changes/feat001-native-group-loot/proposal.md)

LootGlance source is licensed under the [MIT License](LICENSE).
