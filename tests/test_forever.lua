local addon = {}
local script, hooks, timers, eventFrame = nil, {}, {}, {}
local function frame()
  local object = { shown = true, handlers = {} }
  function object:IsShown() return self.shown end
  function object:GetName() return "GroupLootFrame1" end
  function object:HookScript(name, callback) self.handlers[name] = callback end
  function object:Show() self.shown = true end
  function object:Hide() self.shown = false end
  function object:SetText(text)
    self.text = text
    self.textWrites = (self.textWrites or 0) + 1
  end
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
Enum = { EncounterLootDropRollState = { NeedMainSpec = 0, Greed = 3, NoRoll = 4, Pass = 5 } }
local item = "|Hitem:42:0|h[Item]|h"
local nextItem, remaining = item, 5000
local info = {
  itemHyperlink = item, startTime = 12.1,
  rollInfos = { { playerGUID = "remote", playerName = "Player", state = 0 } },
}
C_LootHistory = {
  GetLootHistoryTime = function() return 12 end,
  GetSortedInfoForDrop = function() return info end,
}
C_Timer = { After = function(_, callback) table.insert(timers, callback) end }
function GetLootRollItemLink() return nextItem end
function GetLootRollTimeLeft() return remaining end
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
assert(buttons.NeedButton.label.shown and buttons.NeedButton.label.text == 0)
assert(buttons.GreedButton.label.shown and buttons.GreedButton.label.text == 0)
assert(buttons.PassButton.label.shown and buttons.PassButton.label.text == 0)
buttons.NeedButton.handlers.OnEnter()
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.text == 1 and buttons.NeedButton.label.shown)
assert(buttons.GreedButton.label.text == 0 and buttons.PassButton.label.text == 0)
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

local needWrites = buttons.NeedButton.label.textWrites
local greedWrites = buttons.GreedButton.label.textWrites
local passWrites = buttons.PassButton.label.textWrites
local rosterWrites = roster.textWrites
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.textWrites == needWrites)
assert(buttons.GreedButton.label.textWrites == greedWrites)
assert(buttons.PassButton.label.textWrites == passWrites)
assert(roster.textWrites == rosterWrites)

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

-- A verified history snapshot can arrive before the native frame opens.
nextItem = "|Hitem:43:0|h[Other item]|h"
GroupLootFrame1:Hide()
script(nil, "START_LOOT_ROLL", 20, 5000, 102)
info.itemHyperlink, info.rollID = nextItem, 20
script(nil, "LOOT_HISTORY_UPDATE_DROP", 9, 10)
GroupLootFrame1.rollID = 20
GroupLootFrame1:Show()
hooks.GroupLootFrame_OpenNewFrame(20)
assert(buttons.NeedButton.label.shown and buttons.NeedButton.label.text == 2)

-- A reused frame must clear old totals even before its new start event arrives.
nextItem = "|Hitem:44:0|h[Another item]|h"
GroupLootFrame1.rollID, GroupLootFrame1.encounterID, GroupLootFrame1.lootListKey = 21, 9, 11
hooks.GroupLootFrame_OpenNewFrame(21)
assert(not buttons.NeedButton.label.shown)
script(nil, "START_LOOT_ROLL", 21, 5000, 103)
assert(buttons.NeedButton.label.shown and buttons.NeedButton.label.text == 0)

-- A known failed read is distinct from a pending first snapshot.
info = nil
script(nil, "LOOT_HISTORY_UPDATE_DROP", 9, 11)
hooks.GroupLootFrame_OpenNewFrame(21)
assert(not buttons.NeedButton.label.shown and not buttons.GreedButton.label.shown)

-- A roll with an unavailable native timer cannot display pending zeros.
nextItem, remaining = "|Hitem:45:0|h[Last item]|h", nil
GroupLootFrame1.rollID = 22
GroupLootFrame1.encounterID, GroupLootFrame1.lootListKey = nil, nil
script(nil, "START_LOOT_ROLL", 22, 5000, 104)
assert(not buttons.NeedButton.label.shown and not buttons.GreedButton.label.shown)

-- Identical items can update independently when the frames expose distinct keys.
script(nil, "CANCEL_ALL_LOOT_ROLLS")
nextItem, remaining = "|Hitem:46:0|h[Identical item]|h", 5000
GroupLootFrame1.rollID, GroupLootFrame1.encounterID, GroupLootFrame1.lootListKey = 30, 12, 13
GroupLootFrame2 = frame()
GroupLootFrame2.rollID, GroupLootFrame2.encounterID, GroupLootFrame2.lootListKey = 31, 12, 14
local otherButtons = { NeedButton = frame(), GreedButton = frame(), PassButton = frame() }
GroupLootFrame2.LootButtonContainer = otherButtons
script(nil, "START_LOOT_ROLL", 30, 5000, 105)
script(nil, "START_LOOT_ROLL", 31, 5000, 106)
info = {
  itemHyperlink = nextItem,
  rollInfos = { { playerGUID = "remote", playerName = "Player", state = 0 } },
}
script(nil, "LOOT_HISTORY_UPDATE_DROP", 12, 13)
assert(buttons.NeedButton.label.shown and buttons.NeedButton.label.text == 1)
assert(not otherButtons.NeedButton.label.shown)
needWrites = buttons.NeedButton.label.textWrites
info.rollInfos[1].state = 3
script(nil, "LOOT_HISTORY_UPDATE_DROP", 12, 14)
assert(otherButtons.GreedButton.label.shown and otherButtons.GreedButton.label.text == 1)
assert(buttons.NeedButton.label.shown and buttons.NeedButton.label.textWrites == needWrites)
script(nil, "CANCEL_LOOT_ROLL", 30)
assert(not buttons.NeedButton.label.shown and otherButtons.GreedButton.label.shown)

-- Only explicitly manual passes contribute to the visible Pass count and roster.
GameTooltip.owner = otherButtons.PassButton
GameTooltip:ClearLines()
GameTooltip:AddLine("Pasar")
otherButtons.PassButton.handlers.OnEnter()
assert(otherButtons.PassButton.label.shown and otherButtons.PassButton.label.text == 0)
assert(GameTooltip:NumLines() == 1)
local states = Enum.EncounterLootDropRollState
info.rollInfos = {
  { playerGUID = "manual", playerName = "Manual", state = states.Pass, isAutoPass = false },
  { playerGUID = "timeout", playerName = "Timeout", state = states.Pass, isAutoPass = true },
  { playerGUID = "unknown", playerName = "Unknown", state = states.Pass },
  { playerGUID = "pending", playerName = "Pending", state = states.NoRoll },
}
script(nil, "LOOT_HISTORY_UPDATE_DROP", 12, 14)
assert(otherButtons.PassButton.label.text == 1)
assert(GameTooltip:GetLeftLine(1).text == "Pasar" and GameTooltip:NumLines() == 2)
local passRoster = GameTooltip:GetLeftLine(2)
assert(passRoster.text == " \nManual")
info.rollInfos[1].state = states.NoRoll
script(nil, "LOOT_HISTORY_UPDATE_DROP", 12, 14)
assert(otherButtons.PassButton.label.shown and otherButtons.PassButton.label.text == 0)
assert(not passRoster.shown)
script(nil, "CANCEL_LOOT_ROLL", 31)
assert(not otherButtons.PassButton.label.shown)
print("PASS: first display, confirmed passes, delayed frame binding, native tooltip, unchanged updates and cleanup")
