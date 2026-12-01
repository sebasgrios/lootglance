# Agent instructions

- Work in the attached Codex Cloud checkout. Read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Forever feasibility report](docs/FOREVER_FEASIBILITY.md) before planning game-facing work.
- Write source, specifications, technical documentation and PR material in English. Communicate with the Product Owner in Spanish.
- Track work in GitHub Issues. Use a dedicated branch and a pull request. Use Conventional Commits. The Product Owner controls approval for merges to `main` and releases. Keep CI, rulesets and publication permissions intact.
- Use OpenSpec. For functional work, propose an independently reviewable change first. Begin implementation only after the owner has approved the scope, the proposal is on `main`, and the required Forever feasibility evidence exists. Keep approved requirements stable. Update tasks based on evidence and archive only after the acceptance criteria are met.
- Develop to the approved scope. Keep Lua 5.1 syntax, use descriptive locals and one addon namespace, and isolate game calls at the boundary. Prefer small event handlers, bounded state for active rolls and native resources. Preserve the native click, confirmation, hover and close behavior. Keep the addon free of runtime dependencies.
- Verify API signatures, data access, frame identity and event behavior against the target Forever build. Record the version, build and interface ID. Treat unavailable data explicitly. Use GUIDs and verified roll keys for identity.
- Run the shared checks in [docs/TESTING.md](docs/TESTING.md). Use [.agents/skills/documentation-sync/SKILL.md](.agents/skills/documentation-sync/SKILL.md) before a functional PR. Report source inspection, offline validation and actual client testing with their own evidence.
