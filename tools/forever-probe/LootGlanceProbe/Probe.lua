local events = {
  "START_LOOT_ROLL", "CANCEL_LOOT_ROLL", "CANCEL_ALL_LOOT_ROLLS",
  "LOOT_ROLLS_COMPLETE", "LOOT_ITEM_ROLL_WON",
  "LOOT_HISTORY_UPDATE_DROP", "LOOT_HISTORY_UPDATE_ENCOUNTER", "LOOT_HISTORY_CLEAR_HISTORY",
}
local limit = 400
local frame = CreateFrame("Frame")
local active, hooked, players, items, startedAt
local marks = { need = true, greed = true, pass = true, timeout = true, closed = true }

local function readable(value, kind)
  return not (issecretvalue and issecretvalue(value)) and type(value) == kind
end

local function number(value)
  if readable(value, "number") then return value end
end

local function alias(pool, value)
  if not readable(value, "string") or value == "" then return nil end
  if not pool.ids[value] then
    pool.next = pool.next + 1
    pool.ids[value] = pool.next
  end
  return pool.ids[value]
end

local function itemAlias(link)
  if not readable(link, "string") then return nil end
  return alias(items, link:match("|H(item:%d+)[:|]"))
end

local function append(row)
  if not active then return end
  local trace = LootGlanceProbeTrace
  row.seconds = GetTime() - startedAt
  trace.rows[#trace.rows + 1] = row
  if #trace.rows >= limit then
    trace.truncated = true
    active = false
    print("LootGlance Probe: trace limit reached. Reload to save.")
  end
end

local function snapshot(encounter, drop)
  local row = { event = "LOOT_HISTORY_UPDATE_DROP", encounter = encounter, drop = drop }
  if not encounter or not drop or not C_LootHistory
      or not readable(C_LootHistory.GetSortedInfoForDrop, "function") then
    row.status = "unavailable"
    return row
  end
  local ok, info = pcall(C_LootHistory.GetSortedInfoForDrop, encounter, drop)
  if not ok or not readable(info, "table") then
    row.status = ok and "unreadable" or "error"
    return row
  end
  row.item = itemAlias(info.itemHyperlink)
  row.roll = number(info.rollID)
  row.handle = number(info.lootHandle)
  if not readable(info.rollInfos, "table") then
    row.status = "no-readable-rolls"
    return row
  end
  row.status = "readable"
  row.players = {}
  for index, infoRow in ipairs(info.rollInfos) do
    if index > 80 then
      row.playersTruncated = true
      break
    end
    if readable(infoRow, "table") then
      row.players[#row.players + 1] = {
        player = alias(players, infoRow.playerGUID),
        state = number(infoRow.state),
        name = readable(infoRow.playerName, "string") and infoRow.playerName ~= "",
        class = readable(infoRow.playerClass, "string") and infoRow.playerClass ~= "",
      }
    end
  end
  return row
end

frame:SetScript("OnEvent", function(_, event, first, second, third)
  if not active then return end
  if event == "LOOT_HISTORY_UPDATE_DROP" then
    append(snapshot(number(first), number(second)))
  elseif event == "START_LOOT_ROLL" then
    local roll = number(first)
    local item
    if roll and readable(GetLootRollItemLink, "function") then
      local ok, link = pcall(GetLootRollItemLink, roll)
      if ok then item = itemAlias(link) end
    end
    append({ event = event, roll = roll, duration = number(second), handle = number(third), item = item })
  elseif event == "LOOT_HISTORY_UPDATE_ENCOUNTER" then
    append({ event = event, encounter = number(first) })
  elseif event == "LOOT_ROLLS_COMPLETE" then
    append({ event = event, handle = number(first) })
  elseif event == "LOOT_ITEM_ROLL_WON" then
    append({ event = event, item = itemAlias(first) })
  else
    append({ event = event, roll = number(first) })
  end
end)

local function openFrame(roll)
  append({ event = "NATIVE_OPEN", roll = number(roll) })
end

local function inspect()
  if not readable(EnumerateFrames, "function") then return end
  local widget = EnumerateFrames()
  local seen = 0
  while widget and active and seen < 50000 do
    seen = seen + 1
    local name = not widget:IsForbidden() and widget:GetName()
    if readable(name, "string") and name:match("^GroupLootFrame%d*$")
        and widget:IsShown() then
      append({
        event = "NATIVE_FRAME", roll = number(widget.rollID),
        drop = number(widget.lootListKey), encounter = number(widget.encounterID),
        handle = number(widget.lootHandle),
      })
    end
    widget = EnumerateFrames(widget)
  end
  append({ event = "INSPECT_COMPLETE", scanLimit = widget ~= nil })
end

local function start()
  local version, build, _, interface = GetBuildInfo()
  startedAt = GetTime()
  players = { ids = {}, next = 0 }
  items = { ids = {}, next = 0 }
  LootGlanceProbeTrace = {
    version = version, build = build, interface = interface, locale = GetLocale(),
    uiScale = UIParent:GetEffectiveScale(), events = {}, states = {}, rows = {},
  }
  local states = Enum and Enum.EncounterLootDropRollState
  if readable(states, "table") then
    for _, key in ipairs({ "NeedMainSpec", "NeedOffSpec", "Transmog", "Greed", "NoRoll", "Pass" }) do
      LootGlanceProbeTrace.states[key] = number(states[key])
    end
  end
  for _, event in ipairs(events) do
    LootGlanceProbeTrace.events[event] = pcall(frame.RegisterEvent, frame, event)
  end
  if not hooked and readable(hooksecurefunc, "function")
      and readable(GroupLootFrame_OpenNewFrame, "function") then
    hooked = pcall(hooksecurefunc, "GroupLootFrame_OpenNewFrame", openFrame)
  end
  LootGlanceProbeTrace.nativeOpenHook = not not hooked
  active = true
  print("LootGlance Probe: recording. Use /lgprobe stop before reloading.")
end

SLASH_LOOTGLANCEPROBE1 = "/lgprobe"
SlashCmdList.LOOTGLANCEPROBE = function(message)
  local command, argument = message:match("^%s*(%S+)%s*(%S*)%s*$")
  if command == "start" and not active then
    start()
  elseif command == "stop" and active then
    active = false
    print("LootGlance Probe: stopped. Reload to save the trace.")
  elseif command == "inspect" and active then
    inspect()
  elseif command == "mark" and active and marks[argument] then
    append({ event = "MARK", action = argument })
  else
    print("LootGlance Probe: /lgprobe start, inspect, mark need|greed|pass|timeout|closed, or stop.")
  end
end
