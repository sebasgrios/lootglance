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
  function object:SetAnchorType() end
  function object:SetOwner(owner, anchor) self.owner, self.anchor = owner, anchor end
  function object:IsOwned(owner) return self.owner == owner end
  function object:ClearAllPoints() self.point = nil end
  function object:SetPoint(...) self.point = { ... } end
  function object:SetClampedToScreen(clamped) self.clamped = clamped end
  function object:GetBottom() return self.bottom end
  function object:GetEffectiveScale() return 1 end
  function object:GetHeight() return #self.lines * 14 end
  function object:ClearLines() self.lines = {} end
  function object:AddLine(line) table.insert(self.lines, line) end
  function object:NumLines() return #self.lines end
  function object:CreateFontString()
    self.label = frame()
    return self.label
  end
  return object
end
function eventFrame:SetScript(_, handler) script = handler end
function eventFrame:RegisterEvent() end
GameTooltipHeaderText, GameTooltipText = {}, {}
function CreateFrame(kind)
  if kind == "GameTooltip" then
    LootGlanceRollTooltip = frame()
    LootGlanceRollTooltip.TextLeft1 = { font = GameTooltipHeaderText }
    function LootGlanceRollTooltip.TextLeft1:SetFontObject(font) self.font = font end
    function LootGlanceRollTooltip:ClearLines()
      self.lines = {}
      self.TextLeft1.font = GameTooltipHeaderText
    end
    return LootGlanceRollTooltip
  end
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
GameTooltip.owner, GameTooltip.bottom = buttons.NeedButton, 100
assert(not buttons.NeedButton.label.shown)
buttons.NeedButton.handlers.OnEnter()
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.text == 1 and buttons.NeedButton.label.shown)
assert(buttons.GreedButton.label.text == 0 and not buttons.PassButton.label.shown)
assert(LootGlanceRollTooltip.lines[1] == "Player")
assert(LootGlanceRollTooltip.TextLeft1.font == GameTooltipText)
assert(LootGlanceRollTooltip.clamped and LootGlanceRollTooltip.anchor == "ANCHOR_NONE")
local below = LootGlanceRollTooltip.point
assert(below[1] == "TOPLEFT" and below[2] == GameTooltip and below[3] == "BOTTOMLEFT" and below[5] == -4)
info.rollInfos[1].playerName = "Player Updated"
info.rollInfos[2] = { playerGUID = "second", playerName = "Second Player", state = 0 }
GameTooltip.bottom = 20
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(LootGlanceRollTooltip.lines[1] == "Player Updated")
assert(LootGlanceRollTooltip.lines[2] == "Second Player")
assert(LootGlanceRollTooltip.TextLeft1.font == GameTooltipText)
local above = LootGlanceRollTooltip.point
assert(above[1] == "BOTTOMLEFT" and above[2] == GameTooltip and above[3] == "TOPLEFT" and above[5] == 4)
GameTooltip.owner = buttons.GreedButton
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(LootGlanceRollTooltip.anchor == "ANCHOR_CURSOR_RIGHT")
script(nil, "START_LOOT_ROLL", 11, 5000, 101)
assert(not buttons.NeedButton.label.shown and not LootGlanceRollTooltip.shown)
info.rollID = 10
script(nil, "LOOT_HISTORY_UPDATE_DROP", 7, 8)
assert(buttons.NeedButton.label.shown)
script(nil, "CANCEL_LOOT_ROLL", 10)
assert(not buttons.NeedButton.label.shown)
timers[1]()
assert(not buttons.NeedButton.label.shown)
print("PASS: Forever events, live labels, tooltip refresh, duplicate suppression and cleanup")
