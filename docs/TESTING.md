# Testing and release evidence

## Shared Cloud and CI checks

Run these commands from the existing repository checkout:

```sh
npm ci --cache /tmp/lootglance-npm
OPENSPEC_TELEMETRY=0 npm run check
```

The check validates all OpenSpec changes in strict mode and runs the Python packaging fixtures. It also runs the synthetic Lua tests for the [Forever compatibility probe](../tools/forever-probe/README.md). For the product, it builds a temporary archive, parses Lua using `luac5.1`, and runs each `tests/test_*.lua` with `lua5.1`. The Python packaging tests use a synthetic addon. The Lua tests cover decision deduplication, ambiguous drops, tooltip refresh and roll cleanup using simulated Forever APIs.

On a Debian 13 (trixie) Codex Cloud machine without system package installation, download the Debian package through the signed APT index and extract it under a writable directory. Run this from the checkout before the check if Lua 5.1 is missing:

```bash
lua_tools=$(mktemp -d /tmp/lootglance-lua.XXXXXX)
mkdir -p "$lua_tools/lists" "$lua_tools/cache"
printf '%s\n' 'deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] https://deb.debian.org/debian trixie main' > "$lua_tools/sources.list"
apt_options=(
  -o "Dir::State::lists=$lua_tools/lists"
  -o "Dir::Cache=$lua_tools/cache"
  -o "Dir::Etc::sourcelist=$lua_tools/sources.list"
  -o 'Dir::Etc::sourceparts=-'
  -o 'Acquire::Languages=none'
)
(
  cd "$lua_tools" &&
    apt-get "${apt_options[@]}" update &&
    apt-get "${apt_options[@]}" download lua5.1 &&
    dpkg-deb -x lua5.1_*.deb "$lua_tools"
) && export PATH="$lua_tools/usr/bin:$PATH"
```

GitHub Actions runs the shared check on PRs and pushes to `main`. On PRs that touch runtime paths, the traceability step requires a referenced OpenSpec proposal in the PR base. The owner verifies the prior approval and the actual scope in review. Treat the `repository-validation` check as required when configuring branch protection. `CODEOWNERS` routes reviews. GitHub rulesets, required reviews, status enforcement and push protection must be configured and verified separately by the owner.

## Runtime test plan

- Pure Lua: multiple concurrent rolls, two copies of the same item, identical names with different GUIDs, duplicate updates, updated snapshots, missing data, explicit Pass vs NoRoll and cancellation/cleanup.
- Mocked adapter and UI: data arriving before or after a frame bind, unsupported APIs, unreadable metadata, minimal updates while hovering, frame reuse and correct ownership of tooltip cleanup.
- Real Forever client: capture the [feasibility evidence](FOREVER_FEASIBILITY.md#client-evidence-for-stable-acceptance). Then test counters and tooltip with real group decisions, pending and timed-out players, positive and missing surname/class data, simultaneous identical items, cancel/hide/reload, two client locales and two UI scales. Verify native mouse tooltips and disabled reasons, click/confirmation, no duplicate labels, no protected-action block and no addon-attributed taint. Record build and interface ID, exact artifact or commit, locale, scale, participants' roles and scenario-level results.

**Real-client status: partial.** The Product Owner confirmed the tooltip layout, spacing and AddOns-list presentation during alpha iteration. Screenshots show a Greed roster with class colors and icons in the Spanish client. The exact build, UI scale and full client matrix are unrecorded.

The v1.1.0 candidate adds simulated coverage for initial zero counts on Need, Greed and Pass, a snapshot arriving before frame bind, an unreadable snapshot, a missing native timer, and isolated updates for identical drops with distinct native keys. The Pass fixture verifies one manual pass, ignores automatic, unknown and pending entries, and clears the roster and label when appropriate. On the same duplicate history event with the Need tooltip hovered, the v1.0.0 runtime wrote two count labels and one roster line. The v1.1.0 candidate wrote zero of either. In Forever, check Pass before anyone chooses, after a player manually passes, and when a player lets a roll time out. Record whether the client exposes the manual-Pass marker.

## Packaging and releases

Build an installable archive with `python3 scripts/package_addon.py`. The ZIP uses one top-level `LootGlance/` directory and includes its TOC, the declared Lua files, the `IconTexture` TGA and the project license with its required attribution notice. Run `unzip -t` on the printed archive path. Extract the ZIP under a temporary `Interface/AddOns/` and verify that the TOC's icon reference resolves to the shipped square texture. In Forever, check the installed icon at the native list size and that both addons appear under Glance with the corresponding AuraGlance build installed.

The Product Owner's screenshots show the v1.1.0 die icon and both addons under Glance in a Spanish client. The original gold frame was too faint in the list. The revised 64 × 64 TGA has four visible gold sides in the 16 × 16 and 20 × 20 offline previews. Check the revised frame at the reported UI scale after restarting Forever. The installed TOC provides English `Notes` and Spanish `Notes-esES` and `Notes-esMX`. Hover LootGlance in the native AddOns list to verify the description in each locale. The roll buttons and tooltip headings use the client's localized text.

The owner may dispatch **CI** on the canonical `main` to build and upload a release candidate. Without an installable runtime the dispatch cannot produce a product ZIP. A successful artifact upload neither creates a Git tag nor publishes a GitHub Release. After the owner approves release evidence, use the same validated commit, expect tag `v<version>` to match the TOC, update the changelog and publish the verified ZIP through GitHub Releases. No workflow deploys or publishes automatically.
