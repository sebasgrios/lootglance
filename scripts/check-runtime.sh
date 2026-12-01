#!/usr/bin/env bash
set -euo pipefail

probe=tools/forever-probe
if [[ -d "$probe" ]]; then
  luac5.1 -p "$probe/LootGlanceProbe/Probe.lua" "$probe/tests/test_probe.lua"
  lua5.1 "$probe/tests/test_probe.lua"
fi

addon=addon/LootGlance
if [[ ! -e "$addon" && ! -L "$addon" ]]; then
  echo "Product Lua and packaging checks skipped: the addon has no runtime yet."
  exit 0
fi

package_dir=$(mktemp -d)
trap 'rm -rf -- "$package_dir"' EXIT
python3 scripts/package_addon.py --output-dir "$package_dir"

find "$addon" tests -type f -name '*.lua' -exec luac5.1 -p {} +
shopt -s nullglob
fixtures=(tests/test_*.lua)
if (( ${#fixtures[@]} == 0 )); then
  echo "Add Lua test fixtures before shipping runtime code." >&2
  exit 1
fi
for fixture in "${fixtures[@]}"; do
  lua5.1 "$fixture"
done
