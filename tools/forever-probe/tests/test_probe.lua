local handler, hook
local time = 0
local link = "|Hitem:12345:0:0|h[Private Item Display Name]|h"
local secret = {}
local groupFrame = {
  rollID = 33,
  GetName = function() return "GroupLootFrame1" end,
  IsForbidden = function() return false end,
  IsShown = function() return true end,
}

SlashCmdList = {}
Enum = { EncounterLootDropRollState = { Pass = 5, NoRoll = 4 } }
UIParent = { GetEffectiveScale = function() return 0.8 end }
function CreateFrame()
  return {
    SetScript = function(_, _, callback) handler = callback end,
    RegisterEvent = function(_, event) assert(event ~= "LOOT_HISTORY_CLEAR_HISTORY") end,
  }
end
function GroupLootFrame_OpenNewFrame() end
function hooksecurefunc(name, callback)
  assert(name == "GroupLootFrame_OpenNewFrame")
  hook = callback
end
function EnumerateFrames(previous)
  if not previous then return groupFrame end
end
function GetTime() return time end
function GetBuildInfo() return "1.60.1", "fixture", "date", 16001 end
function GetLocale() return "enUS" end
function GetLootRollItemLink() return link end
function issecretvalue(value) return value == secret end

local decision = 4
C_LootHistory = {
  GetSortedInfoForDrop = function(_, drop)
    if drop == 42 then error("Fixture: unavailable") end
    return {
      itemHyperlink = link,
      rollInfos = {
        { playerGUID = "private-guid", playerName = "Private Name", playerClass = "WARRIOR", state = decision },
        { playerGUID = secret, playerName = secret, state = secret },
      },
    }
  end,
}

dofile("tools/forever-probe/LootGlanceProbe/Probe.lua")
local command = SlashCmdList.LOOTGLANCEPROBE
handler(nil, "START_LOOT_ROLL", 33)
assert(LootGlanceProbeTrace == nil)

command("start")
local trace = LootGlanceProbeTrace
assert(trace.interface == 16001 and trace.states.Pass == 5 and trace.nativeOpenHook)
assert(trace.events.START_LOOT_ROLL and not trace.events.LOOT_HISTORY_CLEAR_HISTORY)

hook(33)
handler(nil, "START_LOOT_ROLL", 33, 1000, 3)
handler(nil, "START_LOOT_ROLL", 34, 1000, 4)
handler(nil, "LOOT_HISTORY_UPDATE_DROP", 50, 1)
time = 1
command("mark pass")
decision = 5
handler(nil, "LOOT_HISTORY_UPDATE_DROP", 50, 1)
handler(nil, "LOOT_HISTORY_UPDATE_DROP", 50, 42)
command("inspect")

local rows = trace.rows
assert(rows[1].event == "NATIVE_OPEN" and rows[1].roll == 33)
assert(rows[2].roll == 33 and rows[3].roll == 34 and rows[2].item == rows[3].item)
assert(rows[4].item == rows[2].item and rows[4].players[1].state == 4)
assert(rows[5].action == "pass")
assert(rows[6].players[1].state == 5 and rows[6].seconds == 1)
assert(rows[6].players[1].player == rows[4].players[1].player)
assert(rows[6].players[1].name == true and rows[6].players[1].class == true)
assert(rows[6].players[2].player == nil and rows[6].players[2].state == nil)
assert(rows[7].status == "error" and rows[8].roll == 33 and rows[9].event == "INSPECT_COMPLETE")

local function checkPrivacy(value)
  if type(value) == "table" then
    for _, child in pairs(value) do checkPrivacy(child) end
  elseif type(value) == "string" then
    assert(not value:lower():find("private", 1, true))
    assert(not value:find("12345", 1, true) and value ~= "WARRIOR")
  end
end
checkPrivacy(trace)

command("stop")
handler(nil, "CANCEL_LOOT_ROLL", 33)
assert(#rows == 9)
command("start")
assert(LootGlanceProbeTrace ~= trace and #LootGlanceProbeTrace.rows == 0)
for index = 1, 401 do handler(nil, "CANCEL_LOOT_ROLL", index) end
assert(#LootGlanceProbeTrace.rows == 400 and LootGlanceProbeTrace.truncated == true)
print("PASS: probe capture, identity isolation, redaction and bounds")
