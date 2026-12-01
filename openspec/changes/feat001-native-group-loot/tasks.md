## 1. Compatibility evidence

- [x] Obtain Product Owner approval of this proposal before functional implementation ([PR #1](https://github.com/sebasgrios/lootglance/pull/1)).
- [ ] Record the target Forever build, interface ID, runtime discriminator and native frame buttons.
- [ ] Capture pre-resolution decision updates for Need, Greed, explicit Pass and pending/timeout.
- [ ] Demonstrate exact history-to-frame correlation, including concurrent identical drops and frame reuse.
- [ ] Verify accessible surname and class data, native hooks and tooltip coexistence.

## 2. Functional implementation

- [ ] Implement the verified Forever adapter and a pure Lua snapshot model with stable player and roll identities.
- [ ] Add passive native counter labels and category hover details, with cleanup on native frame lifecycle events.
- [ ] Cover missing and malformed data, duplicate updates and competing roll lifecycles in offline Lua tests.

## 3. Acceptance

- [x] Run strict OpenSpec validation, offline checks and installable ZIP verification for the alpha.
- [ ] Complete the Forever client matrix and record the exact build, tester, locale, scale and outcome.
- [ ] Synchronize documentation and canonical specifications and prepare the archive when all required evidence is available.
