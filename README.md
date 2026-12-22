# LootGlance

<p align="center">
  <img src="docs/images/lootglance-cover.png" alt="LootGlance in WoW Forever. The Greed button shows three votes, and its native tooltip lists the three players with class icons and colors.">
</p>

**See who rolled for group loot in World of Warcraft: Forever.** LootGlance puts the count on the game's existing roll buttons and the names inside their tooltips.

## At a glance

| Where | What you see |
| --- | --- |
| **Need, Greed and Pass buttons** | Confirmed-choice counts from the first display of a supported new roll. |
| **Native roll tooltip** | Hover to see the players who picked that option. Each name uses its class color and icon when available. |
| **AddOns list** | Find LootGlance under **Glance** by the purple die icon. |

The tooltip updates while you hover. Choose Need, Greed or Pass using the usual game controls.

## Install

1. Extract the `LootGlance` folder from the addon ZIP into Forever's `Interface/AddOns/` directory.
2. Restart the game and enable **LootGlance** under **Glance** in the AddOns list.
3. Play normally. The counters appear when the game opens a supported Group Loot roll.

LootGlance requires no other addons or setup. To build the ZIP from this repository, run `python3 scripts/package_addon.py` from the repository root. The archive is written to `dist/`.

## Availability

LootGlance targets **World of Warcraft: Forever**. A supported new roll shows zero confirmed choices while the first history snapshot is pending. Votes require readable loot history and a match to the open roll. Ambiguous rolls can remain undecorated, including simultaneous drops of the same item. **Pass** counts choices the client explicitly identifies as manual and can stay at zero when that information is unavailable. See the [Forever compatibility notes](docs/FOREVER_FEASIBILITY.md#compatibility-in-v1).

## Project

[Contributing](CONTRIBUTING.md) · [Architecture](docs/ARCHITECTURE.md) · [Testing](docs/TESTING.md) · [Changelog](CHANGELOG.md)

## License

LootGlance is available under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, modify and redistribute it for noncommercial purposes, including modified versions. Keep the license terms and the required attribution to **Sebastián González Ríos (@sebasgrios)** when redistributing. Contributions are welcome through issues and pull requests.

Earlier copies distributed under MIT retain their original terms.
