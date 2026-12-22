local _, addon = ...
local Rolls, View = addon.Rolls, addon.View
local forever = WOW_PROJECT_CAMELOT or WOW_PROJECT_FOREVER or 18
if WOW_PROJECT_ID ~= forever or not C_LootHistory or not Enum then return end
local states = Enum.EncounterLootDropRollState
if not states or not C_LootHistory.GetSortedInfoForDrop then return end

local active, recentlyClosed = {}, {}
local openerHooks = {}
local expand = C_LootHistory.GetSortedInfoForDrop
local pendingGroups = { need = {}, greed = {}, pass = {} }

local function readNumber(value)
  if Rolls.readable(value, "number") then return value end
end

local function readCall(callback, ...)
  if not Rolls.readable(callback, "function") then return nil end
  local ok, value = pcall(callback, ...)
  if ok then return value end
end

local function render(id)
  local roll = active[id]
  for frame, view in pairs(View.frames) do
    if view.id == id then
      local groups = roll and frame:IsShown() and readNumber(frame.rollID) == id and roll.groups
      if groups == pendingGroups then
        local remaining = readNumber(readCall(GetLootRollTimeLeft, id))
        if not remaining or remaining <= 0 then groups = nil end
      end
      View.show(view, groups or nil)
    end
  end
end

local function bindFrames()
  for index = 1, 4 do
    local frame = _G["GroupLootFrame" .. index]
    local id = frame and frame:IsShown() and readNumber(frame.rollID)
    local view = frame and View.frames[frame]
    if view and view.id and view.id ~= id then
      view.id = nil
      View.show(view, nil)
    end
    local roll = id and active[id]
    if roll then
      view = view or View.attach(frame)
      if view then
        view.id = id
        roll.nativeEncounter = readNumber(frame.encounterID)
        roll.nativeDrop = readNumber(frame.lootListKey)
      end
    end
  end
end

local function retire(id)
  local roll = active[id]
  active[id] = nil
  render(id)
  if roll and roll.item and C_Timer then
    local token = {}
    recentlyClosed[roll.item] = token
    C_Timer.After(2, function()
      if recentlyClosed[roll.item] == token then recentlyClosed[roll.item] = nil end
    end)
  end
end

local function start(id, duration, handle)
  if active[id] then return end
  local item = Rolls.itemKey(readCall(GetLootRollItemLink, id))
  local roll = {
    item = item, handle = handle,
    started = readNumber(readCall(C_LootHistory.GetLootHistoryTime)),
    ambiguous = item and recentlyClosed[item] ~= nil,
  }
  active[id] = roll
  if item then
    for otherID, other in pairs(active) do
      if otherID ~= id and other.item == item then
        roll.ambiguous, other.ambiguous = true, true
        if not other.exact then
          other.groups = nil
          render(otherID)
        end
      end
    end
  end
  if not roll.ambiguous then roll.groups = pendingGroups end
  -- Cancel/completion events can be absent after a frame closes or is reused.
  if C_Timer and duration and duration > 0 then
    C_Timer.After(duration / 1000, function()
      if active[id] == roll then retire(id) end
    end)
  end
end

local function displayNames()
  local names = {}
  if not NameUtil or not NameUtil.FormatUnitNameForDisplay then return names end
  local function add(unit)
    local guid = readCall(UnitGUID, unit)
    if not Rolls.readable(guid, "string") or guid == "" then return end
    local name = readCall(NameUtil.FormatUnitNameForDisplay, unit)
    if Rolls.readable(name, "string") and name ~= "" then names[guid] = name end
  end
  add("player")
  local size = readNumber(readCall(GetNumGroupMembers)) or 0
  local raid = IsInRaid and IsInRaid()
  for index = 1, math.min(40, raid and size or math.max(0, size - 1)) do
    add((raid and "raid" or "party") .. index)
  end
  return names
end

local function update(encounter, drop)
  if not next(active) then return end
  local info = readCall(expand, encounter, drop)
  if not Rolls.readable(info, "table") then
    for id, roll in pairs(active) do
      if (roll.encounter == encounter and roll.drop == drop)
          or (roll.nativeEncounter == encounter and roll.nativeDrop == drop) then
        roll.groups = nil
        render(id)
      end
    end
    return
  end
  bindFrames()
  local id, exact = Rolls.match(active, encounter, drop, info)
  if not id then return end
  local roll = active[id]
  if not exact and roll.drop and (roll.drop ~= drop or roll.encounter ~= encounter) then
    roll.ambiguous, roll.groups = true, nil
  else
    roll.encounter, roll.drop, roll.exact = encounter, drop, exact
    local remaining = readNumber(readCall(GetLootRollTimeLeft, id))
    if remaining and remaining > 0 and not (Rolls.readable(info.allPassed, "boolean") and info.allPassed)
        and not Rolls.readable(info.winner, "table") and Rolls.readable(info.rollInfos, "table") then
      roll.groups = Rolls.snapshot(info.rollInfos, states, displayNames())
    else
      roll.groups = nil
    end
  end
  render(id)
end

local function hookOpeners()
  for _, name in ipairs({ "GroupLootFrame_OpenNewFrame", "GroupLootContainer_OpenNewFrame" }) do
    if not openerHooks[name] and type(_G[name]) == "function" then
      openerHooks[name] = pcall(hooksecurefunc, name, function(id)
        id = readNumber(id)
        if id then
          bindFrames()
          if active[id] then render(id) end
        end
      end)
    end
  end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, first, second, third)
  if event == "ADDON_LOADED" or event == "PLAYER_LOGIN" then
    hookOpeners()
  elseif event == "START_LOOT_ROLL" then
    local id = readNumber(first)
    if id then
      start(id, readNumber(second), readNumber(third))
      bindFrames()
      render(id)
    end
  elseif event == "LOOT_HISTORY_UPDATE_DROP" then
    local encounter, drop = readNumber(first), readNumber(second)
    if encounter and drop then update(encounter, drop) end
  elseif event == "CANCEL_LOOT_ROLL" then
    local id = readNumber(first)
    if id then retire(id) end
  elseif event == "LOOT_ROLLS_COMPLETE" then
    local handle = readNumber(first)
    if handle then
      for id, roll in pairs(active) do
        if roll.handle == handle then retire(id) end
      end
    end
  elseif event == "LOOT_HISTORY_CLEAR_HISTORY" then
    for id, roll in pairs(active) do
      roll.groups = nil
      render(id)
    end
  elseif event == "CANCEL_ALL_LOOT_ROLLS" or event == "PLAYER_LEAVING_WORLD" then
    for id in pairs(active) do retire(id) end
  end
end)
for _, event in ipairs({
  "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_LEAVING_WORLD", "START_LOOT_ROLL", "CANCEL_LOOT_ROLL",
  "CANCEL_ALL_LOOT_ROLLS", "LOOT_ROLLS_COMPLETE", "LOOT_HISTORY_UPDATE_DROP", "LOOT_HISTORY_CLEAR_HISTORY",
}) do
  pcall(events.RegisterEvent, events, event)
end
