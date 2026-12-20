#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
find TrailLedger -name '*.lua' -exec luac5.1 -p {} +
lua5.1 tools/terrain.lua
for row in 'Horde HUNTER Skyborne 18 managed' 'Horde HUNTER Skyborne 18 deep' 'Alliance HUNTER Skyborne 60 deep' 'Horde WARRIOR Orc 1' 'Horde SHAMAN Orc 12' 'Horde ROGUE Orc 20' 'Alliance DRUID Skyborne 35' 'Horde WARLOCK Orc 28' 'Alliance PRIEST Human 40' 'Alliance MAGE Human 50 deep' 'Alliance PALADIN Human 60'; do
 read -r -a config <<< "$row"
 lua5.1 tools/test.lua "${config[@]}" | tail -2
done
