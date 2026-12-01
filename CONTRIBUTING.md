# Contributing to LootGlance

## Contributing and licensing

Anyone may report bugs, suggest improvements or submit a pull request. By submitting a contribution for inclusion, you agree to make it available under the [project license](LICENSE) and confirm that you have the right to contribute it. Preserve the required project attribution in redistributed copies, including modified versions.

## Codex Cloud

Open the existing repository checkout and start each change from the current `main`, preserving local work. Required tools are Node 24, npm and Python 3.11 or newer. Install the lockfile with `npm ci`. If the Cloud npm cache is read-only, use `npm ci --cache /tmp/lootglance-npm`. Run `npm run check` from the repository root. Once runtime files exist, the check also uses `luac5.1` and `lua5.1`. See [testing](docs/TESTING.md) for the commands, package and client validation.

## Change lifecycle

1. Open a GitHub Issue with the problem, acceptance criteria and relevant Forever evidence. Use the issue forms for proposals and bugs. Link the issue in each related PR.
2. For a functional or compatibility change, allocate the next unused per-type ID after checking active and archived OpenSpec changes and open PRs. Use a lowercase ID such as `feat001-native-group-loot`, branch `spec/feat001-native-group-loot` and a spec-only PR. Include proposal, design, delta specs and tasks. Ask the owner to approve scope and acceptance criteria.
3. After the approved proposal is on `main` and its prerequisite evidence is recorded, use a separate branch such as `feat/001-native-group-loot` for implementation. Link the proposal PR, record touched areas and keep work inside the reviewed scope. Use a new proposal for material scope changes.
4. Run checks, audit the documentation and open the implementation PR. Report tests that passed, failed or remain pending, including exact client evidence. Synchronize canonical specs and archive the complete change with the implementation when its required acceptance is evidenced. Keep the active proposal and its unresolved tasks open otherwise.
5. The Product Owner authorizes merging and publication. After opening or updating a PR, verify the checks on its current head. Keep branch protection administration and release approval with the owner.

This initialization PR introduces project governance and the first proposed specification together. It contains no functional addon changes. For focused documentation and maintenance work, a linked issue and one review PR suffice.

## Conventions

Use Conventional Commits, for example `chore: initialize project validation`, `docs: record Forever API evidence` or `fix: clear roll labels when the native frame is recycled`. Keep release versions in the manifest and changelog in sync with the intended Git tag, using Semantic Versioning. Keep the changelog under **Unreleased** until an approved release. Write Lua with stable module boundaries and test the pure roll model with plain Lua fixtures. Prefer native localization and keep fallback strings centralized.

See the [CraftAtlas review](docs/CRAFTATLAS_REVIEW.md) for the source of the workflow and the [testing and release guide](docs/TESTING.md) for verification.
