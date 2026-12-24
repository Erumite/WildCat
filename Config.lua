--[[
    WildCat - Configuration Interface & Slash Commands
    Author: Eremite
    Version: 1.0.2
]]

-- Only load for Druids
local _, playerClass = UnitClass("player")
if playerClass ~= "DRUID" then
    return
end

local ADDON_NAME = "WildCat"
local WildCat = _G["WildCat"]

-- Standalone Configuration Frame
local configFrame = CreateFrame("Frame", "WildCatConfigFrame", UIParent, "BackdropTemplate")
configFrame:SetSize(520, 690)
configFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
configFrame:SetMovable(true)
configFrame:EnableMouse(true)
configFrame:RegisterForDrag("LeftButton")
configFrame:SetScript("OnDragStart", configFrame.StartMoving)
configFrame:SetScript("OnDragStop", configFrame.StopMovingOrSizing)
configFrame:SetClampedToScreen(true)
configFrame:SetFrameStrata("DIALOG")
configFrame:Hide()

configFrame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 24,
    insets = { left = 6, right = 6, top = 6, bottom = 6 }
})

-- Title Header
local titleText = configFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titleText:SetPoint("TOPLEFT", configFrame, "TOPLEFT", 20, -16)
titleText:SetText("|cFFFF7D0AWildCat|r Settings")

local subText = configFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
subText:SetPoint("TOPLEFT", titleText, "BOTTOMLEFT", 0, -4)
subText:SetText("Feral Druid resource and ability tracking for World of Warcraft: Forever")

-- Close Button (X in top right)
local closeBtn = CreateFrame("Button", nil, configFrame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", configFrame, "TOPRIGHT", -8, -8)

-- Lock / Unlock Toggle Button in Header
local lockToggleBtn = CreateFrame("Button", nil, configFrame, "UIPanelButtonTemplate")
lockToggleBtn:SetSize(110, 24)
lockToggleBtn:SetPoint("TOPRIGHT", closeBtn, "TOPLEFT", -6, -2)
lockToggleBtn:SetText("Unlock Frame")

local function updateLockBtnText()
    if WildCatDB and WildCatDB.isUnlocked then
        lockToggleBtn:SetText("Lock Frame")
    else
        lockToggleBtn:SetText("Unlock Frame")
    end
end

lockToggleBtn:SetScript("OnClick", function()
    WildCat:ToggleLock()
    updateLockBtnText()
end)

--------------------------------------------------------------------------------
-- Sliders & Controls Creation Helpers
--------------------------------------------------------------------------------

local function createSlider(name, parent, label, minVal, maxVal, step, currentVal, onChange)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(currentVal)
    slider:SetWidth(140)

    _G[name .. "Low"]:SetText(tostring(minVal))
    _G[name .. "High"]:SetText(tostring(maxVal))
    _G[name .. "Text"]:SetText(string.format("%s: %d", label, currentVal))

    slider:SetScript("OnValueChanged", function(self, val)
        val = math.floor((val / step) + 0.5) * step
        _G[name .. "Text"]:SetText(string.format("%s: %d", label, val))
        onChange(val)
    end)

    return slider
end

local function createPercentSlider(name, parent, label, minVal, maxVal, step, currentVal, onChange)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(currentVal)
    slider:SetWidth(140)

    _G[name .. "Low"]:SetText(minVal .. "%")
    _G[name .. "High"]:SetText(maxVal .. "%")
    _G[name .. "Text"]:SetText(string.format("%s: %d%%", label, currentVal))

    slider:SetScript("OnValueChanged", function(self, val)
        val = math.floor((val / step) + 0.5) * step
        _G[name .. "Text"]:SetText(string.format("%s: %d%%", label, val))
        onChange(val)
    end)

    return slider
end

local function createCheckbox(name, parent, label, checked, onChange)
    local cb = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    cb:SetChecked(checked)
    _G[name .. "Text"]:SetText(label)
    _G[name .. "Text"]:SetFontObject("GameFontHighlightSmall")
    cb:SetScript("OnClick", function(self)
        onChange(not not self:GetChecked())
    end)
    return cb
end

--------------------------------------------------------------------------------
-- General Settings Section
--------------------------------------------------------------------------------

local generalHeader = configFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
generalHeader:SetPoint("TOPLEFT", subText, "BOTTOMLEFT", 0, -14)
generalHeader:SetText("Dimensions & Placement")

local widthSlider, heightSlider, powerSlider, spacingSlider, frameHeightSlider, xSlider, ySlider
local inCombatAlphaSlider, outOfCombatAlphaSlider

widthSlider = createSlider("WildCatWidthSlider", configFrame, "Bar Width", 140, 360, 5, 220, function(v)
    WildCatDB.barWidth = v
    WildCat:UpdateLayout()
    WildCat:UpdateBars()
end)
widthSlider:SetPoint("TOPLEFT", generalHeader, "BOTTOMLEFT", 6, -16)

heightSlider = createSlider("WildCatHeightSlider", configFrame, "Bar Height", 10, 32, 1, 14, function(v)
    WildCatDB.barHeight = v
    WildCat:UpdateLayout()
    WildCat:UpdateBars()
end)
heightSlider:SetPoint("TOPLEFT", widthSlider, "TOPRIGHT", 25, 0)

powerSlider = createSlider("WildCatPowerHeightSlider", configFrame, "Power Bar Height", 6, 20, 1, 10, function(v)
    WildCatDB.powerHeight = v
    WildCat:UpdateLayout()
end)
powerSlider:SetPoint("TOPLEFT", heightSlider, "TOPRIGHT", 25, 0)

spacingSlider = createSlider("WildCatSpacingSlider", configFrame, "Bar Spacing", 0, 10, 1, 0, function(v)
    WildCatDB.spacing = v
    WildCat:UpdateLayout()
    WildCat:UpdateBars()
end)
spacingSlider:SetPoint("TOPLEFT", widthSlider, "BOTTOMLEFT", 0, -26)

frameHeightSlider = createSlider("WildCatFrameHeightSlider", configFrame, "Frame Height", 60, 300, 5, 150, function(v)
    WildCatDB.frameHeight = v
    WildCat:UpdateLayout()
end)
frameHeightSlider:SetPoint("TOPLEFT", spacingSlider, "TOPRIGHT", 25, 0)

ySlider = createSlider("WildCatYSlider", configFrame, "Y Offset", -500, 500, 5, -160, function(v)
    WildCatDB.posY = v
    WildCat:ClearAllPoints()
    WildCat:SetPoint(WildCatDB.point, UIParent, WildCatDB.relativePoint, WildCatDB.posX, WildCatDB.posY)
end)
ySlider:SetPoint("TOPLEFT", frameHeightSlider, "TOPRIGHT", 25, 0)

xSlider = createSlider("WildCatXSlider", configFrame, "X Offset", -600, 600, 5, 0, function(v)
    WildCatDB.posX = v
    WildCat:ClearAllPoints()
    WildCat:SetPoint(WildCatDB.point, UIParent, WildCatDB.relativePoint, WildCatDB.posX, WildCatDB.posY)
end)
xSlider:SetPoint("TOPLEFT", spacingSlider, "BOTTOMLEFT", 0, -26)

inCombatAlphaSlider = createPercentSlider("WildCatInCombatAlphaSlider", configFrame, "In-Combat Alpha", 0, 100, 5, 100, function(v)
    WildCatDB.inCombatAlpha = v / 100
    WildCat:UpdateAlpha(true)
end)
inCombatAlphaSlider:SetPoint("TOPLEFT", xSlider, "TOPRIGHT", 25, 0)

outOfCombatAlphaSlider = createPercentSlider("WildCatOutOfCombatAlphaSlider", configFrame, "Out-of-Combat Alpha", 0, 100, 5, 80, function(v)
    WildCatDB.outOfCombatAlpha = v / 100
    WildCat:UpdateAlpha(true)
end)
outOfCombatAlphaSlider:SetPoint("TOPLEFT", inCombatAlphaSlider, "TOPRIGHT", 25, 0)

local powerTextCb = createCheckbox("WildCatPowerTextCb", configFrame, "Show numeric power value on bar", true, function(checked)
    WildCatDB.showPowerText = checked
    WildCat:UpdatePowerBar()
end)
powerTextCb:SetPoint("TOPLEFT", xSlider, "BOTTOMLEFT", -4, -14)

local hideUnlearnedCb = createCheckbox("WildCatHideUnlearnedCb", configFrame, "Hide abilities not yet unlocked", true, function(checked)
    WildCatDB.hideUnlearned = checked
    WildCat:UpdateLayout()
    WildCat:UpdateLacerateDots()
    WildCat:UpdateBars()
end)
hideUnlearnedCb:SetPoint("LEFT", powerTextCb, "LEFT", 240, 0)

function WildCat:SyncConfigSliders()
    if not WildCatDB then return end
    if widthSlider then widthSlider:SetValue(WildCatDB.barWidth) end
    if heightSlider then heightSlider:SetValue(WildCatDB.barHeight) end
    if powerSlider then powerSlider:SetValue(WildCatDB.powerHeight) end
    if spacingSlider then spacingSlider:SetValue(WildCatDB.spacing) end
    if frameHeightSlider then frameHeightSlider:SetValue(WildCatDB.frameHeight or 150) end
    if xSlider then xSlider:SetValue(WildCatDB.posX) end
    if ySlider then ySlider:SetValue(WildCatDB.posY) end
    if inCombatAlphaSlider and WildCatDB.inCombatAlpha ~= nil then
        inCombatAlphaSlider:SetValue(math.floor(WildCatDB.inCombatAlpha * 100 + 0.5))
    end
    if outOfCombatAlphaSlider and WildCatDB.outOfCombatAlpha ~= nil then
        outOfCombatAlphaSlider:SetValue(math.floor(WildCatDB.outOfCombatAlpha * 100 + 0.5))
    end
    if powerTextCb then powerTextCb:SetChecked(WildCatDB.showPowerText) end
    if hideUnlearnedCb then hideUnlearnedCb:SetChecked(WildCatDB.hideUnlearned ~= false) end
    updateLockBtnText()
end

--------------------------------------------------------------------------------
-- Form Bars Configuration Tabs & List
--------------------------------------------------------------------------------

local activeConfigForm = "cat" -- "cat" or "bear"

local formHeader = configFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
formHeader:SetPoint("TOPLEFT", powerTextCb, "BOTTOMLEFT", 4, -14)
formHeader:SetText("Ability Tracking & Bar Order")

-- Tab Switch Buttons
local catTabBtn = CreateFrame("Button", nil, configFrame, "UIPanelButtonTemplate")
catTabBtn:SetSize(110, 24)
catTabBtn:SetPoint("TOPLEFT", formHeader, "BOTTOMLEFT", 0, -6)
catTabBtn:SetText("Cat Form")

local bearTabBtn = CreateFrame("Button", nil, configFrame, "UIPanelButtonTemplate")
bearTabBtn:SetSize(110, 24)
bearTabBtn:SetPoint("LEFT", catTabBtn, "RIGHT", 6, 0)
bearTabBtn:SetText("Bear Form")

-- Scroll Frame for Bar List
local scrollContainer = CreateFrame("Frame", nil, configFrame, "BackdropTemplate")
scrollContainer:SetPoint("TOPLEFT", catTabBtn, "BOTTOMLEFT", 0, -8)
scrollContainer:SetPoint("BOTTOMRIGHT", configFrame, "BOTTOMRIGHT", -20, 42)
scrollContainer:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
})
scrollContainer:SetBackdropColor(0.08, 0.08, 0.10, 0.8)
scrollContainer:SetBackdropBorderColor(0.3, 0.3, 0.35, 0.8)

local scrollFrame = CreateFrame("ScrollFrame", "WildCatBarListScrollFrame", scrollContainer, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", scrollContainer, "TOPLEFT", 4, -4)
scrollFrame:SetPoint("BOTTOMRIGHT", scrollContainer, "BOTTOMRIGHT", -24, 4)

local scrollContent = CreateFrame("Frame", nil, scrollFrame)
scrollContent:SetSize(450, 400)
scrollFrame:SetScrollChild(scrollContent)

local barRows = {}

-- Color Picker Compatibility Helper
local function openColorPicker(r, g, b, callback)
    if ColorPickerFrame.SetupColorPickerAndShow then
        -- Modern WoW 10.x / 11.x / 1.60
        local info = {
            swatchFunc = function()
                local newR, newG, newB
                if ColorPickerFrame.GetColorRGB then
                    newR, newG, newB = ColorPickerFrame:GetColorRGB()
                end
                if not newR and ColorPickerFrame.GetColor then
                    local c = ColorPickerFrame:GetColor()
                    if c then newR, newG, newB = c.r, c.g, c.b end
                end
                if newR then
                    callback(newR, newG, newB)
                end
            end,
            cancelFunc = function()
                callback(r, g, b)
            end,
            r = r, g = g, b = b,
            hasOpacity = false,
        }
        ColorPickerFrame:SetupColorPickerAndShow(info)
    else
        -- Classic WoW API
        ColorPickerFrame.func = function()
            local newR, newG, newB = ColorPickerFrame:GetColorRGB()
            if newR then
                callback(newR, newG, newB)
            end
        end
        ColorPickerFrame.cancelFunc = function()
            callback(r, g, b)
        end
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Show()
    end
end

local TYPE_BADGES = {
    ["dot"]         = "|cFFFF4040[DoT]|r",
    ["key_attack"]  = "|cFFFF9900[Key Attack]|r",
    ["buff_cd"]     = "|cFF00D0FF[Buff CD]|r",
    ["debuff"]      = "|cFF4080FF[Debuff]|r",
    ["other_cd"]    = "|cFF8050FF[Other CD]|r",
}

local function refreshBarList()
    -- Clear old rows
    for _, row in ipairs(barRows) do
        row:Hide()
    end

    local list = WildCatDB.bars[activeConfigForm] or {}
    local rowHeight = 32

    for index, barCfg in ipairs(list) do
        local row = barRows[index]
        if not row then
            row = CreateFrame("Frame", nil, scrollContent)
            row:SetSize(440, rowHeight)

            -- Spell Icon
            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(22, 22)
            icon:SetPoint("LEFT", row, "LEFT", 4, 0)
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.icon = icon

            -- Move Up Button
            local upBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
            upBtn:SetSize(22, 22)
            upBtn:SetPoint("LEFT", icon, "RIGHT", 4, 0)
            upBtn:SetText("▲")
            row.upBtn = upBtn

            -- Move Down Button
            local downBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
            downBtn:SetSize(22, 22)
            downBtn:SetPoint("LEFT", upBtn, "RIGHT", 2, 0)
            downBtn:SetText("▼")
            row.downBtn = downBtn

            -- Enable Checkbox
            local enableCb = CreateFrame("CheckButton", "WildCatEnableCb_" .. index, row, "UICheckButtonTemplate")
            enableCb:SetPoint("LEFT", downBtn, "RIGHT", 6, 0)
            row.enableCb = enableCb

            -- Spell Name & Category Badge Label
            local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            label:SetPoint("LEFT", enableCb, "RIGHT", 4, 0)
            label:SetWidth(150)
            label:SetJustifyH("LEFT")
            row.label = label

            -- Hide When Inactive Checkbox
            local hideInactiveCb = CreateFrame("CheckButton", "WildCatHideCb_" .. index, row, "UICheckButtonTemplate")
            hideInactiveCb:SetPoint("LEFT", label, "RIGHT", 4, 0)
            _G[hideInactiveCb:GetName() .. "Text"]:SetText("Hide inactive")
            _G[hideInactiveCb:GetName() .. "Text"]:SetFontObject("GameFontNormalSmall")
            row.hideInactiveCb = hideInactiveCb

            -- Color Swatch Button
            local colorBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
            colorBtn:SetSize(24, 18)
            colorBtn:SetPoint("LEFT", hideInactiveCb, "RIGHT", 70, 0)
            colorBtn:SetBackdrop({
                edgeFile = "Interface\\Buttons\\WHITE8X8",
                edgeSize = 1,
            })
            colorBtn:SetBackdropBorderColor(0.8, 0.8, 0.8, 1)

            local swatchTex = colorBtn:CreateTexture(nil, "ARTWORK")
            swatchTex:SetAllPoints(colorBtn)
            swatchTex:SetTexture("Interface\\Buttons\\WHITE8X8")
            colorBtn.swatch = swatchTex
            row.colorBtn = colorBtn

            barRows[index] = row
        end

        row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 4, -((index - 1) * (rowHeight + 2)))
        row.icon:SetTexture(WildCat:GetSpellIcon(barCfg.name))

        local isUnlocked = WildCat:IsAbilityUnlocked(barCfg)
        if row.icon.SetDesaturated then
            row.icon:SetDesaturated(not isUnlocked)
        end
        row.icon:SetAlpha(isUnlocked and 1.0 or 0.45)

        local badge = TYPE_BADGES[barCfg.type] or ""
        if isUnlocked then
            row.label:SetText(string.format("%s %s", barCfg.name, badge))
        else
            row.label:SetText(string.format("|cFF888888%s|r %s", barCfg.name, badge))
        end

        row:EnableMouse(true)
        row:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(barCfg.name, 1, 1, 1)
                local unlockDesc = WildCat:GetAbilityUnlockDescription(barCfg)
                if unlockDesc then
                    GameTooltip:AddLine(unlockDesc, 0.85, 0.85, 0.85)
                end
                if isUnlocked then
                    GameTooltip:AddLine("Status: Unlocked", 0.2, 0.9, 0.2)
                else
                    GameTooltip:AddLine("Status: Not yet unlocked (hidden in combat)", 1.0, 0.4, 0.4)
                end
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function()
            if GameTooltip then
                GameTooltip:Hide()
            end
        end)

        row.enableCb:SetChecked(barCfg.enabled)
        row.enableCb:SetScript("OnClick", function(self)
            barCfg.enabled = not not self:GetChecked()
            WildCat:UpdateBars()
        end)

        row.hideInactiveCb:SetChecked(barCfg.hideWhenInactive or false)
        row.hideInactiveCb:SetScript("OnClick", function(self)
            barCfg.hideWhenInactive = not not self:GetChecked()
            WildCat:UpdateBars()
        end)

        -- Swatch Color
        local c = barCfg.color or { 1, 1, 1, 1 }
        row.colorBtn.swatch:SetVertexColor(c[1], c[2], c[3], 1.0)
        row.colorBtn:SetScript("OnClick", function()
            openColorPicker(c[1], c[2], c[3], function(nr, ng, nb)
                barCfg.color = { nr, ng, nb, 1.0 }
                row.colorBtn.swatch:SetVertexColor(nr, ng, nb, 1.0)
                WildCat:UpdateBars()
            end)
        end)

        -- Up / Down Reordering
        if index > 1 then
            row.upBtn:Enable()
        else
            row.upBtn:Disable()
        end
        row.upBtn:SetScript("OnClick", function()
            if index > 1 then
                list[index], list[index - 1] = list[index - 1], list[index]
                refreshBarList()
                WildCat:UpdateBars()
            end
        end)

        if index < #list then
            row.downBtn:Enable()
        else
            row.downBtn:Disable()
        end
        row.downBtn:SetScript("OnClick", function()
            if index < #list then
                list[index], list[index + 1] = list[index + 1], list[index]
                refreshBarList()
                WildCat:UpdateBars()
            end
        end)

        row:Show()
    end

    scrollContent:SetHeight(#list * (rowHeight + 2) + 10)
end

function WildCat:RefreshConfigBarList()
    if configFrame and configFrame:IsShown() then
        refreshBarList()
    end
end

local function updateTabStyles()
    if activeConfigForm == "cat" then
        catTabBtn:LockHighlight()
        bearTabBtn:UnlockHighlight()
    else
        bearTabBtn:LockHighlight()
        catTabBtn:UnlockHighlight()
    end
    refreshBarList()
end

catTabBtn:SetScript("OnClick", function()
    activeConfigForm = "cat"
    WildCat.previewForm = "cat"
    updateTabStyles()
    if WildCat.isTestMode then
        WildCat:UpdateLayout()
        WildCat:UpdateComboPoints()
        WildCat:UpdateLacerateDots()
        WildCat:UpdatePowerBar()
        WildCat:UpdateBars()
    end
end)

bearTabBtn:SetScript("OnClick", function()
    activeConfigForm = "bear"
    WildCat.previewForm = "bear"
    updateTabStyles()
    if WildCat.isTestMode then
        WildCat:UpdateLayout()
        WildCat:UpdateComboPoints()
        WildCat:UpdateLacerateDots()
        WildCat:UpdatePowerBar()
        WildCat:UpdateBars()
    end
end)

-- Bottom Reset Button
local resetBtn = CreateFrame("Button", nil, configFrame, "UIPanelButtonTemplate")
resetBtn:SetSize(140, 24)
resetBtn:SetPoint("BOTTOMLEFT", configFrame, "BOTTOMLEFT", 20, 12)
resetBtn:SetText("Reset to Defaults")
resetBtn:SetScript("OnClick", function()
    WildCatDB = nil
    ReloadUI()
end)

configFrame:SetScript("OnShow", function()
    if WildCat.RefreshKnownSpells then
        WildCat:RefreshKnownSpells()
    end
    WildCat:SyncConfigSliders()
    updateTabStyles()
end)

--------------------------------------------------------------------------------
-- Slash Command Registry
--------------------------------------------------------------------------------

SLASH_WILDCAT1 = "/wildcat"
SLASH_WILDCAT2 = "/wc"

SlashCmdList["WILDCAT"] = function(msg)
    local cmd = string.lower(strtrim(msg or ""))
    if cmd == "unlock" then
        WildCat:SetUnlocked(true)
        updateLockBtnText()
    elseif cmd == "lock" then
        WildCat:SetUnlocked(false)
        updateLockBtnText()
    elseif cmd == "config" or cmd == "options" or cmd == "" then
        if configFrame:IsShown() then
            configFrame:Hide()
        else
            configFrame:Show()
        end
    elseif cmd == "reset" then
        WildCatDB = nil
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat:|r Configuration reset. Reloading UI...")
        ReloadUI()
    elseif cmd == "debug" then
        WildCat:RefreshKnownSpells()
        local form = WildCat:GetCurrentForm() or "None"
        local inCombat = InCombatLockdown() and "Yes" or "No"
        local isShown = WildCat:IsShown() and "Yes" or "No"
        local hideUnlearned = (WildCatDB and WildCatDB.hideUnlearned ~= false) and "Yes" or "No"
        local spStart, spDur = WildCat:GetSpellCooldownInfo("Shifting Power")
        local pbStart, pbDur = WildCat:GetSpellCooldownInfo("Primal Bite")
        local spID = WildCat:ResolveSpellID("Shifting Power") or "Unknown"
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat Debug Info:|r")
        DEFAULT_CHAT_FRAME:AddMessage(string.format("  Level: |cFFFFD100%d|r | Form: |cFFFFD100%s|r | Frame Shown: |cFFFFD100%s|r | InCombat: |cFFFFD100%s|r | Alpha: |cFFFFD100%.2f|r", WildCat.playerLevel or 1, form, isShown, inCombat, WildCat:GetAlpha()))
        DEFAULT_CHAT_FRAME:AddMessage(string.format("  HideUnlearned: |cFFFFD100%s|r | Spellbook Spells: |cFFFFD100%d|r | Talents Read: |cFFFFD100%s|r", hideUnlearned, WildCat.spellbookCount or 0, WildCat.talentsHasData and "Yes" or "No"))
        local targetKeys = WildCat.GetTargetKeys and WildCat:GetTargetKeys() or nil
        local targetKeyStr = (targetKeys and #targetKeys > 0) and table.concat(targetKeys, ", ") or "No Target"
        DEFAULT_CHAT_FRAME:AddMessage(string.format("  Target Keys: |cFFFFD100%s|r", targetKeyStr))
        DEFAULT_CHAT_FRAME:AddMessage(string.format("  Shifting Power: SpellID=|cFFFFD100%s|r, CD: Start=%.1f, Dur=%.1f", tostring(spID), spStart or 0, spDur or 0))
        DEFAULT_CHAT_FRAME:AddMessage(string.format("  Primal Bite: CD: Start=%.1f, Dur=%.1f", pbStart or 0, pbDur or 0))
        if WildCatDB and WildCatDB.bars then
            local formsToCheck = (form == "CAT") and { "cat" } or ((form == "BEAR") and { "bear" } or { "cat", "bear" })
            for _, fKey in ipairs(formsToCheck) do
                local unlockedList, lockedList = {}, {}
                for _, barCfg in ipairs(WildCatDB.bars[fKey] or {}) do
                    if barCfg.enabled then
                        if WildCat:IsAbilityUnlocked(barCfg) then
                            table.insert(unlockedList, barCfg.name)
                        else
                            table.insert(lockedList, barCfg.name)
                        end
                    end
                end
                DEFAULT_CHAT_FRAME:AddMessage(string.format("  [%s] Unlocked: |cFF40FF40%s|r | Locked: |cFFFF6060%s|r", string.upper(fKey), (#unlockedList > 0 and table.concat(unlockedList, ", ") or "None"), (#lockedList > 0 and table.concat(lockedList, ", ") or "None")))
            end
        end
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat Commands:|r")
        DEFAULT_CHAT_FRAME:AddMessage("  |cFFFFD100/wc|r or |cFFFFD100/wildcat|r - Toggle settings panel")
        DEFAULT_CHAT_FRAME:AddMessage("  |cFFFFD100/wc unlock|r - Unlock frame for moving & test preview")
        DEFAULT_CHAT_FRAME:AddMessage("  |cFFFFD100/wc lock|r - Lock frame")
        DEFAULT_CHAT_FRAME:AddMessage("  |cFFFFD100/wc reset|r - Reset all settings to defaults")
        DEFAULT_CHAT_FRAME:AddMessage("  |cFFFFD100/wc debug|r - Show debug info in chat")
    end
end

--------------------------------------------------------------------------------
-- Blizzard Options Panel Integration
--------------------------------------------------------------------------------

local blizzPanel = CreateFrame("Frame", "WildCatBlizzPanel", UIParent)
blizzPanel.name = "WildCat"

local blizzTitle = blizzPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
blizzTitle:SetPoint("TOPLEFT", 16, -16)
blizzTitle:SetText("|cFFFF7D0AWildCat|r - Feral Druid Tracker")

local blizzDesc = blizzPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
blizzDesc:SetPoint("TOPLEFT", blizzTitle, "BOTTOMLEFT", 0, -8)
blizzDesc:SetText("Resource, combo point, DoT, debuff, and cooldown bar tracker.")

local openConfigBtn = CreateFrame("Button", nil, blizzPanel, "UIPanelButtonTemplate")
openConfigBtn:SetSize(160, 26)
openConfigBtn:SetPoint("TOPLEFT", blizzDesc, "BOTTOMLEFT", 0, -16)
openConfigBtn:SetText("Open WildCat Settings")
openConfigBtn:SetScript("OnClick", function()
    if InterfaceOptionsFrame_OpenToCategory then
        -- Close game menu if open
        HideUIPanel(InterfaceOptionsFrame)
    end
    configFrame:Show()
end)

-- Safely register with modern or classic settings API
pcall(function()
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(blizzPanel, "WildCat")
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(blizzPanel)
    end
end)
