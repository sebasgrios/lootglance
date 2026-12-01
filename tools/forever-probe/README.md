# Forever compatibility probe

This temporary diagnostic addon records opt-in evidence for [issue #2](https://github.com/sebasgrios/lootglance/issues/2). It is outside the product ZIP. It does not decorate native buttons, cast rolls or send network messages. Command registration, event subscriptions and a post-hook on the native opener are the only client integrations. Installation and event behavior still need verification on a real Forever client.

## Capture

1. Extract the complete `LootGlanceProbe` folder into the confirmed Forever client's `Interface/AddOns/`. The diagnostic TOC uses interface `16001` from the last recorded in-game Forever session. If the client rejects that TOC, report its build and displayed interface version before proceeding.
2. With the loot history window closed, form a group with voluntary participants and run `/lgprobe start` before the first roll. Start a roll, then have different people choose Need, Greed and explicit Pass, one at a time. Leave at least one player pending to test timeout. Just before each planned action, run `/lgprobe mark need`, `/lgprobe mark greed`, `/lgprobe mark pass` or `/lgprobe mark timeout` from the observing client.
3. Repeat with concurrently active copies of one item. Have participants act on one roll while the other remains pending, then act on the second roll. Record which roll they acted on at each marker. Keep both roll frames visible and run `/lgprobe inspect` while they are open. Note which native frame belongs to each item using the frame stack (`/fstack`) if the probe finds no named frame. Run `/lgprobe mark closed` when the observer sees a native roll finish or disappear. Markers represent observer timing and do not assign player or roll identities.
4. Run `/lgprobe stop`, then `/reload` so the client writes `LootGlanceProbe.lua` under the account's `WTF/Account/<account>/SavedVariables/` directory. Share only this file, without the account path, and identify any notable timing differences or actions in the test. For name/class coverage, note whether a participant with a visible surname is present, without sending the name itself. Remove the probe after capture.

The trace stores build, locale, scale, event names, relative timing, numeric candidate roll/drop keys, symbolic enum mappings and temporary per-session aliases. It stores presence flags for name/class and omits actual names, GUIDs and item links. Starting a new capture replaces the previous trace. The probe caps each capture at 400 rows and each drop snapshot at 80 player rows; report any truncation. No updates in a trace can mean unsupported events, an untested trigger or delayed client delivery. A matching numeric value is a correlation candidate that still needs validation with simultaneous identical drops.

## Offline check and package

From the repository root with Lua 5.1 installed, run:

```sh
bash scripts/check-runtime.sh
mkdir -p dist
(cd tools/forever-probe && zip -q ../../dist/LootGlanceProbe.zip LootGlanceProbe/LootGlanceProbe.toc LootGlanceProbe/Probe.lua)
unzip -t dist/LootGlanceProbe.zip
```
