local _, addon = ...
local View = { frames = {} }
addon.View = View
local choices = { need = "Need", greed = "Greed", pass = "Pass" }
local tooltip, hovered

local function closeTooltip()
  hovered = nil
  if tooltip then tooltip:Hide() end
end

local function refreshTooltip()
  if not hovered then return end
  local view, category, button = hovered.view, hovered.category, hovered.button
  local group = view.groups and view.groups[category]
  if not group or #group == 0 then
    if tooltip then tooltip:Hide() end
    return
  end
  if not tooltip then
    tooltip = CreateFrame("GameTooltip", "LootGlanceRollTooltip", UIParent, "GameTooltipTemplate")
    tooltip:SetClampedToScreen(true)
  end
  local native = GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(button) and GameTooltip
  if native then
    tooltip:SetOwner(button, "ANCHOR_NONE")
    tooltip:ClearAllPoints()
    tooltip:SetPoint("TOPLEFT", native, "BOTTOMLEFT", 0, -4)
  else
    tooltip:SetOwner(button, "ANCHOR_CURSOR_RIGHT")
    tooltip:SetAnchorType("ANCHOR_CURSOR_RIGHT", 8, -28)
  end
  tooltip:ClearLines()
  -- This tooltip contains a roster, so the first row uses the body font too.
  local firstLine = tooltip.TextLeft1 or LootGlanceRollTooltipTextLeft1
  if firstLine and GameTooltipText then firstLine:SetFontObject(GameTooltipText) end
  for _, player in ipairs(group) do
    local name = player.name and player.name:gsub("|", "||")
    if name and name ~= "" then
      local atlas = player.class and player.class:match("^[A-Z]+$") and ("classicon-" .. player.class:lower())
      if atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
        name = "|A:" .. atlas .. ":12:12|a " .. name
      end
      local color = player.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[player.class]
      tooltip:AddLine(name, color and color.r or 1, color and color.g or 1, color and color.b or 1)
    end
  end
  if tooltip:NumLines() == 0 then
    tooltip:Hide()
    return
  end
  tooltip:Show()
  if native then
    local bottom = native:GetBottom()
    local required = (tooltip:GetHeight() + 4) * tooltip:GetEffectiveScale()
    if bottom and bottom * native:GetEffectiveScale() < required then
      tooltip:ClearAllPoints()
      tooltip:SetPoint("BOTTOMLEFT", native, "TOPLEFT", 0, 4)
    end
  end
end

function View.attach(frame)
  if View.frames[frame] then return View.frames[frame] end
  local container = frame.LootButtonContainer or frame
  local view = { buttons = {}, labels = {} }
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
    View.show(view, nil)
  end)
  return view
end

function View.show(view, groups)
  view.groups = groups
  for category, label in pairs(view.labels) do
    local count = groups and #groups[category]
    if count and (category ~= "pass" or count > 0) then
      label:SetText(count)
      label:Show()
    else
      label:Hide()
    end
  end
  if hovered and hovered.view == view then
    if groups then refreshTooltip() else closeTooltip() end
  end
end
