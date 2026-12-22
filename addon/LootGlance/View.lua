local _, addon = ...
local View = { frames = {} }
addon.View = View
local choices = { need = "Need", greed = "Greed", pass = "Pass" }
local hovered, rosterLine, observedTooltip

local function clearRoster()
  if rosterLine then
    rosterLine:SetText("")
    rosterLine:Hide()
  end
end

local function closeTooltip()
  if hovered and GameTooltip and GameTooltip:IsOwned(hovered.button) then
    clearRoster()
  end
  hovered, rosterLine = nil, nil
end

local function ownedTooltip()
  local native = GameTooltip
  if hovered and native and native:IsShown() and native:IsOwned(hovered.button) then
    return native
  end
end

local function sameRoster(previous, current)
  if previous == current then return true end
  if not previous or not current or #previous ~= #current then return false end
  for index, player in ipairs(current) do
    if player.name ~= previous[index].name or player.class ~= previous[index].class then return false end
  end
  return true
end

local function refreshTooltip()
  local native = ownedTooltip()
  if not native then
    rosterLine = nil
    return
  end
  local group = hovered.view.groups and hovered.view.groups[hovered.category]
  local names = {}
  for _, player in ipairs(group or {}) do
    local name = player.name and player.name:gsub("|", "||")
    if name and name ~= "" then
      local color = player.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[player.class]
      if color and color.WrapTextInColorCode then name = color:WrapTextInColorCode(name) end
      local atlas = player.class and player.class:match("^[A-Z]+$") and ("classicon-" .. player.class:lower())
      if atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
        name = "|A:" .. atlas .. ":12:12|a " .. name
      end
      table.insert(names, name)
    end
  end
  if #names == 0 then
    if rosterLine then
      clearRoster()
      native:Show()
    end
    return
  end

  if observedTooltip ~= native then
    native:HookScript("OnTooltipCleared", function() rosterLine = nil end)
    observedTooltip = native
  end

  -- Update a single multiline entry without clearing or duplicating native text.
  local text = " \n" .. table.concat(names, "\n")
  if rosterLine then
    rosterLine:SetText(text)
    rosterLine:Show()
  else
    native:AddLine(text, 1, 1, 1, true)
    rosterLine = native:GetLeftLine(native:NumLines())
  end
  native:Show()
end

function View.attach(frame)
  if View.frames[frame] then return View.frames[frame] end
  local container = frame.LootButtonContainer or frame
  local view = { buttons = {}, labels = {}, counts = {} }
  for category, name in pairs(choices) do
    local button = container[name .. "Button"] or _G[(frame:GetName() or "") .. name .. "Button"]
    if not button or not button.HookScript then return nil end
    view.buttons[category] = button
  end
  View.frames[frame] = view
  for category, button in pairs(view.buttons) do
    local choice = category
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, -1)
    label:Hide()
    view.labels[choice] = label
    button:HookScript("OnEnter", function()
      hovered = { view = view, button = button, category = choice }
      refreshTooltip()
    end)
    button:HookScript("OnLeave", function()
      if hovered and hovered.button == button then closeTooltip() end
    end)
  end
  frame:HookScript("OnHide", function()
    if hovered and hovered.view == view then closeTooltip() end
    View.show(view, nil)
  end)
  return view
end

function View.show(view, groups)
  local previous = view.groups
  view.groups = groups
  for category, label in pairs(view.labels) do
    local count = groups and #groups[category]
    if category == "pass" and count == 0 then count = nil end
    if count ~= view.counts[category] then
      view.counts[category] = count
      if count then
        label:SetText(count)
        label:Show()
      else
        label:Hide()
      end
    end
  end
  if hovered and hovered.view == view then
    local category = hovered.category
    if not ownedTooltip() or not rosterLine
        or not sameRoster(previous and previous[category], groups and groups[category]) then
      refreshTooltip()
    end
  end
end
