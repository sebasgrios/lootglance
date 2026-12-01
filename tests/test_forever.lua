local addon = {}
local script, hooks, timers, eventFrame = nil, {}, {}, {}
local function frame()
  local object = { shown = true, handlers = {} }
  function object:IsShown() return self.shown end
  function object:GetName() return "GroupLootFrame1" end
  function object:HookScript(name, callback) self.handlers[name] = callback end
  function object:Show() self.shown = true end
  function object:Hide() self.shown = false end
  function object:SetText(text) self.text = text end
  function object:IsOwned(owner) return self.owner == owner end
  function object:SetPoint() end
  function object:ClearLines()
    self.lines = {}
    if self.handlers.OnTooltipCleared then self.handlers.OnTooltipCleared(self) end
  end
  function object:AddLine(text)
    local line = frame()
    line:SetText(text)
    table.insert(self.lines, line)
  end
  function object:GetLeftLine(index) return self.lines[index] end
  function object:NumLines() return #self.lines end
  function object:CreateFontString()
    self.label = frame()
    return self.label
  end
  return object
end
function eventFrame:SetScript(_, handler) script = handler end
function eventFrame:RegisterEvent() end
function CreateFrame(kind)
  assert(kind ~= "GameTooltip", "The roster must use the existing tooltip")
  return eventFrame
end
function hooksecurefunc(name, callback) hooks[name] = callback end

WOW_PROJECT_ID, WOW_PROJECT_CAMELOT = 18, 18
Enum = { EncounterLootDropRollState = { NeedMainSpec = 0, Greed = 3, Pass = 5 } }
local item = "|Hitem:42:0|h[Item]|h"
local info = {
  itemHyperlink = item, startTime = 12.1,
  rollInfos = { { playerGUID = "remote", playerName = "Player", state = 0 } },
}
C_LootHistory = {
  GetLootHistoryTime = function() return 12 end,
  GetSortedInfoForDrop = function() return info end,
}
C_Timer = { After = function(_, callback) table.insert(timers, callback) end }
function GetLootRollItemLink() return item end
function GetLootRollTimeLeft() return 5000 end
function GroupLootFrame_OpenNewFrame() end
GroupLootFrame1 = frame()
GroupLootFrame1.rollID = 10
GroupLootFrame1.LootButtonContainer = {
  NeedButton = frame(), GreedButton = frame(), PassButton = frame(),
}

for _, name in ipairs({ "Rolls", "View", "Forever" }) do
  assert(loadfile("addon/LootGlance/" .. name .. ".lua"))("LootGlance", addon)
end
script(nil, "PLAYER_LOGIN")
script(nil, "START_LOOT_ROLL", 10, 5000, 100)
hooks.GroupLootFrame_OpenNewFrame(10)

local buttons = GroupLootFrame1.LootButtonContainer
GameTooltip = frame()
GameTooltip.owner = buttons.NeedButton
GameTooltip:ClearLines()
GameTooltip:AddLine("Necesidad")
GameTooltip:AddLine("Native eligibility text")
assert(not buttons.NeedButton.label.shown)
buttons.NeedButton.handlers.OnEnter()
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.text == 1 and buttons.NeedButton.label.shown)
assert(buttons.GreedButton.label.text == 0 and not buttons.PassButton.label.shown)
assert(GameTooltip:NumLines() == 3)
assert(GameTooltip:GetLeftLine(1).text == "Necesidad")
assert(GameTooltip:GetLeftLine(2).text == "Native eligibility text")
local roster = GameTooltip:GetLeftLine(3)
assert(roster.text == " \nPlayer")
info.rollInfos[1].playerName = "Player Updated"
info.rollInfos[2] = { playerGUID = "second", playerName = "Second Player", state = 0 }
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(GameTooltip:NumLines() == 3 and GameTooltip:GetLeftLine(3) == roster)
assert(roster.text == " \nPlayer Updated\nSecond Player")

GameTooltip:ClearLines()
GameTooltip:AddLine("Necesidad rebuilt")
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(GameTooltip:NumLines() == 2 and GameTooltip:GetLeftLine(1).text == "Necesidad rebuilt")
roster = GameTooltip:GetLeftLine(2)
script(nil, "START_LOOT_ROLL", 11, 5000, 101)
assert(not buttons.NeedButton.label.shown and not roster.shown and GameTooltip:IsShown())
info.rollID = 10
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.shown and roster.shown and GameTooltip:NumLines() == 2)
script(nil, "CANCEL_LOOT_ROLL", 10)
assert(not buttons.NeedButton.label.shown and not roster.shown)
timers[1]()
assert(not buttons.NeedButton.label.shown)

GameTooltip.owner = buttons.GreedButton
GameTooltip:ClearLines()
GameTooltip:AddLine("Codicia")
buttons.NeedButton.handlers.OnLeave()
assert(GameTooltip:NumLines() == 1 and GameTooltip:GetLeftLine(1).text == "Codicia")
print("PASS: live labels, native tooltip title and roster refresh, duplicate suppression and cleanup")
