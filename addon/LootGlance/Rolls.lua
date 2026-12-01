local _, addon = ...
local Rolls = {}
addon.Rolls = Rolls

function Rolls.readable(value, valueType)
  return not (issecretvalue and issecretvalue(value)) and type(value) == valueType
end

function Rolls.itemKey(link)
  if Rolls.readable(link, "string") then
    return link:match("|H(item:[^|]+)|h")
  end
end

-- An exact native key wins. Otherwise only consider a single fresh, matching
-- item instance. A second observed roll with that item invalidates this fallback.
function Rolls.match(active, encounter, drop, info)
  local exact, selected, count
  local link = Rolls.itemKey(info.itemHyperlink)
  local knownRoll = Rolls.readable(info.rollID, "number") and info.rollID
  local started = Rolls.readable(info.startTime, "number") and info.startTime
  for id, roll in pairs(active) do
    local nativeMatch = roll.nativeEncounter == encounter and roll.nativeDrop == drop
    local established = roll.exact and roll.encounter == encounter and roll.drop == drop
    if nativeMatch or established or knownRoll == id then
      if knownRoll and knownRoll ~= id then return nil end
      if exact or (link and roll.item and link ~= roll.item) then return nil end
      exact = id
    elseif not knownRoll and not roll.exact and not roll.ambiguous and link and link == roll.item
        and started and roll.started and math.abs(started - roll.started) <= 1.5 then
      selected, count = id, (count or 0) + 1
    end
  end
  if exact then return exact, true end
  if count == 1 then return selected, false end
end

function Rolls.snapshot(entries, states, names)
  local groups = { need = {}, greed = {}, pass = {} }
  local unique = {}
  for _, player in ipairs(entries) do
    if Rolls.readable(player, "table") and Rolls.readable(player.playerGUID, "string")
        and player.playerGUID ~= "" and Rolls.readable(player.state, "number") then
      local category
      if player.state == states.NeedMainSpec or player.state == states.NeedOffSpec then
        category = "need"
      elseif player.state == states.Greed then
        category = "greed"
      elseif player.state == states.Pass and Rolls.readable(player.isAutoPass, "boolean")
          and player.isAutoPass == false then
        category = "pass"
      end
      unique[player.playerGUID] = category and {
        category = category,
        name = names[player.playerGUID] or (Rolls.readable(player.playerName, "string") and player.playerName or nil),
        class = Rolls.readable(player.playerClass, "string") and player.playerClass or nil,
      } or nil
    end
  end
  for _, player in pairs(unique) do
    table.insert(groups[player.category], player)
  end
  for _, group in pairs(groups) do
    table.sort(group, function(left, right) return (left.name or "") < (right.name or "") end)
  end
  return groups
end
