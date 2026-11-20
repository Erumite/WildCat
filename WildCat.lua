--[[
    WildCat - Feral Druid Bar & Resource Tracker for World of Warcraft: Forever
    Author: Eremite
    Version: 1.0.0
]]

-- Only load for Druids
local _, playerClass = UnitClass("player")
if playerClass ~= "DRUID" then
    return
end

local ADDON_NAME = "WildCat"
local WildCat = CreateFrame("Frame", "WildCatFrame", UIParent)
_G["WildCat"] = WildCat

-- Texture paths
local TEXTURE_CIRCLE_FILL   = "Interface\\AddOns\\WildCat\\Textures\\circle_fill.tga"
local TEXTURE_CIRCLE_BORDER = "Interface\\AddOns\\WildCat\\Textures\\circle_border.tga"
local TEXTURE_CIRCLE_GLOW   = "Interface\\AddOns\\WildCat\\Textures\\circle_glow.tga"
local TEXTURE_BAR_FILL      = "Interface\\AddOns\\WildCat\\Textures\\bar_fill.tga"
local TEXTURE_BAR_BG        = "Interface\\AddOns\\WildCat\\Textures\\bar_bg.tga"

-- Fallback icon textures for abilities
local FALLBACK_ICONS = {
    ["Rake"]                    = "Interface\\Icons\\Ability_Druid_Disembowel",
    ["Rip"]                     = "Interface\\Icons\\Ability_GhoulFrenzy",
    ["Pounce"]                  = "Interface\\Icons\\Ability_Druid_SupriseAttack",
    ["Shifting Power"]          = "Interface\\Icons\\Spell_Arcane_ArcaneTorrent",
    ["Faerie Fire"]             = "Interface\\Icons\\Spell_Nature_FaerieFire",
    ["Faerie Fire (Feral)"]     = "Interface\\Icons\\Spell_Nature_FaerieFire",
    ["Dash"]                    = "Interface\\Icons\\Ability_Druid_Dash",
    ["Feral Charge (Cat)"]      = "Interface\\Icons\\Ability_Hunter_Pet_Cat",
    ["Cower"]                   = "Interface\\Icons\\Ability_Druid_Cower",
    ["Lacerate"]                = "Interface\\Icons\\Ability_Druid_Lacerate",
    ["Primal Bite"]             = "Interface\\Icons\\Ability_Druid_FerociousBite",
    ["Demoralizing Roar"]       = "Interface\\Icons\\Ability_Druid_DemoralizingRoar",
    ["Bash"]                    = "Interface\\Icons\\Ability_Druid_Bash",
    ["Challenging Roar"]        = "Interface\\Icons\\Ability_Druid_ChallangingRoar",
    ["Feral Charge (Bear)"]     = "Interface\\Icons\\Ability_Hunter_Pet_Bear",
    ["Enrage"]                  = "Interface\\Icons\\Ability_Druid_Enrage",
    ["Frenzied Regeneration"]   = "Interface\\Icons\\Ability_BullRush",
    ["Growl"]                   = "Interface\\Icons\\Ability_Physical_Taunt",
}

-- Default Configuration Table
local DEFAULT_CONFIG = {
    point = "CENTER",
    relativePoint = "CENTER",
    posX = 0,
    posY = -160,
    barWidth = 220,
    barHeight = 14,
    powerHeight = 10,
    spacing = 0,
    frameHeight = 150,
    showPowerText = true,
    isUnlocked = false,
    inCombatAlpha = 1.0,
    outOfCombatAlpha = 0.8,
    bars = {
        cat = {
            { id = "rake", name = "Rake", type = "dot", enabled = true, hideWhenInactive = false, color = { 0.90, 0.20, 0.20, 1.0 } },
            { id = "rip", name = "Rip", type = "dot", enabled = true, hideWhenInactive = false, color = { 0.90, 0.20, 0.20, 1.0 } },
            { id = "pounce", name = "Pounce", type = "dot", enabled = true, hideWhenInactive = false, color = { 0.90, 0.20, 0.20, 1.0 } },
            { id = "shifting_power", name = "Shifting Power", type = "buff_cd", enabled = true, hideWhenInactive = false, color = { 0.10, 0.85, 0.95, 1.0 } },
            { id = "faerie_fire", name = "Faerie Fire", type = "debuff", enabled = true, hideWhenInactive = false, color = { 0.20, 0.50, 1.00, 1.0 } },
            { id = "dash", name = "Dash", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "feral_charge_cat", name = "Feral Charge (Cat)", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "cower", name = "Cower", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
        },
        bear = {
            { id = "lacerate", name = "Lacerate", type = "dot", enabled = true, hideWhenInactive = false, color = { 0.90, 0.20, 0.20, 1.0 } },
            { id = "primal_bite", name = "Primal Bite", type = "key_attack", enabled = true, hideWhenInactive = false, color = { 1.00, 0.55, 0.00, 1.0 } },
            { id = "demoralizing_roar", name = "Demoralizing Roar", type = "debuff", enabled = true, hideWhenInactive = false, color = { 0.20, 0.50, 1.00, 1.0 } },
            { id = "bash", name = "Bash", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "challenging_roar", name = "Challenging Roar", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "feral_charge_bear", name = "Feral Charge (Bear)", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "enrage", name = "Enrage", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "frenzied_regen", name = "Frenzied Regeneration", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
            { id = "growl", name = "Growl", type = "other_cd", enabled = false, hideWhenInactive = false, color = { 0.45, 0.25, 0.95, 1.0 } },
        }
    }
}

-- Current runtime state
WildCat.currentForm = nil -- "CAT", "BEAR", or nil
WildCat.isTestMode = false
WildCat.barFrames = {}
WildCat.comboCircles = {}

-- Utility: Deep Copy & Merge
local function deepMergeDefaults(dst, src)
    if type(src) ~= "table" then return dst end
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            if dst[k] == nil then
                dst[k] = {}
            end
            deepMergeDefaults(dst[k], v)
        else
            if dst[k] == nil then
                dst[k] = v
            end
        end
    end
    return dst
end

--------------------------------------------------------------------------------
-- API Wrappers (Cross-Client Compatibility: Modern Mainline / Classic)
--------------------------------------------------------------------------------

function WildCat:GetSpellIcon(spellName)
    if not spellName then return "Interface\\Icons\\INV_Misc_QuestionMark" end
    if C_Spell and C_Spell.GetSpellTexture then
        local tex = C_Spell.GetSpellTexture(spellName)
        if tex then return tex end
    end
    if GetSpellTexture then
        local tex = GetSpellTexture(spellName)
        if tex then return tex end
    end
    if GetSpellInfo then
        local _, _, icon = GetSpellInfo(spellName)
        if icon then return icon end
    end
    return FALLBACK_ICONS[spellName] or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local spellIDCache = {}
local actionSlotCache = {}
WildCat.activeCooldowns = {}

-- Dynamically scan the player's spellbook to find a spell's true numeric ID
local function scanSpellbookForID(targetSpellName)
    if not targetSpellName then return nil end
    local targetLower = string.lower(targetSpellName)

    local numTabs = GetNumSpellTabs and GetNumSpellTabs() or 0
    for tab = 1, numTabs do
        local _, _, offset, numSpells = GetSpellTabInfo(tab)
        if offset and numSpells then
            for i = offset + 1, offset + numSpells do
                local name
                if C_SpellBook and C_SpellBook.GetSpellBookItemName then
                    name = C_SpellBook.GetSpellBookItemName(i, BOOKTYPE_SPELL)
                elseif GetSpellBookItemName then
                    name = GetSpellBookItemName(i, BOOKTYPE_SPELL)
                end

                if name and string.lower(name) == targetLower then
                    if C_SpellBook and C_SpellBook.GetSpellBookItemSpellID then
                        local sid = C_SpellBook.GetSpellBookItemSpellID(i, BOOKTYPE_SPELL)
                        if sid and sid > 0 then return sid end
                    end
                    if GetSpellLink then
                        local link = GetSpellLink(i, BOOKTYPE_SPELL)
                        if link then
                            local sid = tonumber(string.match(link, "spell:(%d+)"))
                            if sid and sid > 0 then return sid end
                        end
                    end
                    if GetSpellBookItemInfo then
                        local slotType, id = GetSpellBookItemInfo(i, BOOKTYPE_SPELL)
                        if slotType == "SPELL" and id and id > 0 then
                            return id
                        end
                    end
                end
            end
        end
    end

    return nil
end

function WildCat:ResolveSpellID(spellName)
    if not spellName then return nil end
    if spellIDCache[spellName] then
        return spellIDCache[spellName]
    end

    -- 1. Standard classic druid spell IDs
    local standardIDs = {
        ["Rake"]                    = 1822,
        ["Rip"]                     = 1079,
        ["Pounce"]                  = 9005,
        ["Faerie Fire"]             = 770,
        ["Faerie Fire (Feral)"]     = 16857,
        ["Dash"]                    = 1850,
        ["Feral Charge (Cat)"]      = 49376,
        ["Cower"]                   = 8998,
        ["Lacerate"]                = 33745,
        ["Demoralizing Roar"]       = 99,
        ["Bash"]                    = 5211,
        ["Challenging Roar"]        = 5209,
        ["Feral Charge (Bear)"]     = 16979,
        ["Enrage"]                  = 5229,
        ["Frenzied Regeneration"]   = 22842,
        ["Growl"]                   = 6795,
    }
    if standardIDs[spellName] then
        spellIDCache[spellName] = standardIDs[spellName]
        return standardIDs[spellName]
    end

    -- 2. Modern C_Spell.GetSpellInfo
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, spellName)
        if ok and info and info.spellID then
            spellIDCache[spellName] = info.spellID
            return info.spellID
        end
    end

    -- 3. Legacy GetSpellInfo
    if GetSpellInfo then
        local ok, _, _, _, _, _, _, spellID = pcall(GetSpellInfo, spellName)
        if ok and spellID then
            spellIDCache[spellName] = spellID
            return spellID
        end
    end

    -- 4. Dynamic spellbook scan
    local bookID = scanSpellbookForID(spellName)
    if bookID then
        spellIDCache[spellName] = bookID
        return bookID
    end

    return nil
end

-- Safely queries cooldown for a given spell identifier (name or ID) without type errors
local function QueryRawCooldown(identifier)
    if not identifier then return 0, 0, false end

    -- 1. Modern C_Spell.GetSpellCooldown
    if C_Spell and C_Spell.GetSpellCooldown then
        local ok, cd = pcall(C_Spell.GetSpellCooldown, identifier)
        if ok and type(cd) == "table" then
            local s = cd.startTime or cd.start or 0
            local d = cd.duration or 0
            if type(s) == "number" and type(d) == "number" and s > 0 and d > 1.0 then
                return s, d, cd.isEnabled
            end
        end
    end

    -- 2. Global GetSpellCooldown (handles table return or multi-arg return)
    if GetSpellCooldown then
        local ok, r1, r2, r3 = pcall(GetSpellCooldown, identifier)
        if ok then
            if type(r1) == "table" then
                local s = r1.startTime or r1.start or 0
                local d = r1.duration or 0
                if type(s) == "number" and type(d) == "number" and s > 0 and d > 1.0 then
                    return s, d, r1.isEnabled
                end
            elseif type(r1) == "number" and type(r2) == "number" then
                if r1 > 0 and r2 > 1.0 then
                    return r1, r2, r3
                end
            end
        end
    end

    -- 3. Modern C_Spell.GetSpellCooldownDuration
    if C_Spell and C_Spell.GetSpellCooldownDuration then
        local ok, durObj = pcall(C_Spell.GetSpellCooldownDuration, identifier)
        if ok and type(durObj) == "table" then
            local s = durObj.startTime or durObj.start or 0
            local d = durObj.duration or 0
            if type(s) == "number" and type(d) == "number" and s > 0 and d > 1.0 then
                return s, d, true
            end
        end
    end

    return 0, 0, false
end

function WildCat:GetActionCooldownForSpell(spellName)
    if not spellName or not GetActionCooldown or not GetActionInfo then return 0, 0, false end

    local targetName = string.lower(spellName)

    -- Check cached slot first
    local cachedSlot = actionSlotCache[spellName]
    if cachedSlot then
        local ok, start, duration, enabled = pcall(GetActionCooldown, cachedSlot)
        if ok and type(start) == "number" and type(duration) == "number" and start > 0 and duration > 1.0 then
            return start, duration, enabled
        end
    end

    -- Scan action bar slots (1 to 120)
    for slot = 1, 120 do
        local actionType, id = GetActionInfo(slot)
        if actionType == "spell" and id then
            local name
            if C_Spell and C_Spell.GetSpellInfo then
                local ok, info = pcall(C_Spell.GetSpellInfo, id)
                name = ok and info and info.name
            elseif GetSpellInfo then
                local ok, spellInfoName = pcall(GetSpellInfo, id)
                name = ok and spellInfoName
            end
            if name and string.lower(name) == targetName then
                actionSlotCache[spellName] = slot
                local ok, start, duration, enabled = pcall(GetActionCooldown, slot)
                if ok and type(start) == "number" and type(duration) == "number" and start > 0 and duration > 1.0 then
                    return start, duration, enabled
                end
            end
        elseif actionType == "macro" and id then
            local matched = false
            local macroSpell = GetMacroSpell and GetMacroSpell(id)
            if macroSpell and string.lower(macroSpell) == targetName then
                matched = true
            elseif GetMacroBody then
                local body = GetMacroBody(id)
                if body and string.find(string.lower(body), targetName) then
                    matched = true
                end
            end

            if matched then
                actionSlotCache[spellName] = slot
                local ok, start, duration, enabled = pcall(GetActionCooldown, slot)
                if ok and type(start) == "number" and type(duration) == "number" and start > 0 and duration > 1.0 then
                    return start, duration, enabled
                end
            end
        end
    end

    return 0, 0, false
end

function WildCat:GetSpellCooldownInfo(spellName)
    if not spellName then return 0, 0, false end

    -- 1. Query by spellName directly
    local s, d, e = QueryRawCooldown(spellName)
    if s > 0 and d > 1.0 then
        return s, d, e
    end

    -- 2. Query by resolved spellID
    local spellID = WildCat:ResolveSpellID(spellName)
    if spellID then
        s, d, e = QueryRawCooldown(spellID)
        if s > 0 and d > 1.0 then
            return s, d, e
        end
    end

    -- 3. Query hotbar / action bar slots (covers macros like /cast [nocombat] Prowl; Shifting Power)
    s, d, e = WildCat:GetActionCooldownForSpell(spellName)
    if s > 0 and d > 1.0 then
        return s, d, e
    end

    -- 4. Event cast tracker fallback (from UNIT_SPELLCAST_SUCCEEDED)
    if self.activeCooldowns and self.activeCooldowns[spellName] then
        local tracked = self.activeCooldowns[spellName]
        if (tracked.start + tracked.duration) > GetTime() then
            return tracked.start, tracked.duration, true
        else
            self.activeCooldowns[spellName] = nil
        end
    end

    return 0, 0, true
end

local function spellNameMatches(auraName, targetSpellName)
    if not auraName or not targetSpellName then return false end
    if type(auraName) ~= "string" or type(targetSpellName) ~= "string" then return false end
    local a = string.lower(auraName)
    local t = string.lower(targetSpellName)
    if a == t then return true end

    -- Special druid aliases
    if t == "faerie fire" and (a == "faerie fire" or a == "faerie fire (feral)") then return true end
    if t == "pounce" and (a == "pounce" or a == "pounce bleed") then return true end
    if (t == "feral charge (cat)" or t == "feral charge (bear)") and (a == "feral charge" or a == t) then return true end
    
    return false
end

function WildCat:FindTargetDebuff(spellName)
    if not UnitExists("target") then return nil end

    -- Modern C_UnitAuras API
    if C_UnitAuras and C_UnitAuras.GetDebuffDataByIndex then
        for i = 1, 40 do
            local aura = C_UnitAuras.GetDebuffDataByIndex("target", i)
            if not aura then break end
            if aura.sourceUnit == "player" and spellNameMatches(aura.name, spellName) then
                local duration = aura.duration or 0
                local expirationTime = aura.expirationTime or 0
                local count = aura.applications or aura.charges or 1
                return duration, expirationTime, count, aura.icon
            end
        end
        return nil
    end

    -- Classic UnitDebuff / UnitAura
    for i = 1, 40 do
        local name, icon, count, debuffType, duration, expirationTime, unitCaster, _, _, spellId
        if UnitDebuff then
            name, icon, count, debuffType, duration, expirationTime, unitCaster, _, _, spellId = UnitDebuff("target", i)
        end
        if not name and UnitAura then
            name, icon, count, debuffType, duration, expirationTime, unitCaster, _, _, spellId = UnitAura("target", i, "HARMFUL")
        end
        if not name then break end

        if (unitCaster == "player" or unitCaster == nil) and spellNameMatches(name, spellName) then
            return duration or 0, expirationTime or 0, count or 1, icon
        end
    end

    return nil
end

--------------------------------------------------------------------------------
-- Form / Stance Detection
--------------------------------------------------------------------------------

function WildCat:GetCurrentForm()
    local _, class = UnitClass("player")
    if class ~= "DRUID" then return nil end

    local formIndex = GetShapeshiftForm()
    if not formIndex or formIndex == 0 then
        return nil -- Humanoid / Caster form
    end

    -- 1. Modern API: GetShapeshiftFormID()
    if GetShapeshiftFormID then
        local formID = GetShapeshiftFormID()
        if formID == 1 then
            return "CAT"
        elseif formID == 5 or formID == 8 then
            return "BEAR"
        end
    end

    -- 2. Stance info: GetShapeshiftFormInfo(formIndex)
    if GetShapeshiftFormInfo then
        local ret1, ret2, ret3, ret4, ret5 = GetShapeshiftFormInfo(formIndex)
        local texture, name, spellID

        if type(ret2) == "string" then
            -- Legacy signature: icon, name, active, castable, spellId
            texture = ret1
            name = ret2
            spellID = ret5
        else
            -- Modern signature: icon, active, castable, spellId
            texture = ret1
            name = nil
            spellID = ret4
        end

        -- Check texture if it's a string
        if type(texture) == "string" then
            local lowTex = string.lower(texture)
            if string.find(lowTex, "catform") or string.find(lowTex, "cat_form") then
                return "CAT"
            elseif string.find(lowTex, "bearform") or string.find(lowTex, "bear_form") then
                return "BEAR"
            end
        end

        -- Resolve spellID to name if name wasn't provided directly
        if not name and type(spellID) == "number" and spellID > 0 then
            if C_Spell and C_Spell.GetSpellInfo then
                local info = C_Spell.GetSpellInfo(spellID)
                name = info and info.name
            elseif GetSpellInfo then
                name = GetSpellInfo(spellID)
            end
        end

        -- Check name if it's a string
        if type(name) == "string" then
            local lowName = string.lower(name)
            if string.find(lowName, "cat") then
                return "CAT"
            elseif string.find(lowName, "bear") then
                return "BEAR"
            end
        end
    end

    -- 3. Fallback: check active player buffs
    for i = 1, 40 do
        local auraName
        if C_UnitAuras and C_UnitAuras.GetBuffDataByIndex then
            local aura = C_UnitAuras.GetBuffDataByIndex("player", i)
            if not aura then break end
            auraName = aura.name
        elseif UnitBuff then
            auraName = UnitBuff("player", i)
            if not auraName then break end
        end

        if type(auraName) == "string" then
            local lowAura = string.lower(auraName)
            if string.find(lowAura, "cat form") then
                return "CAT"
            elseif string.find(lowAura, "bear form") or string.find(lowAura, "dire bear") then
                return "BEAR"
            end
        end
    end

    return nil -- Travel, Aquatic, Flight, Moonkin, etc.
end

--------------------------------------------------------------------------------
-- Frame Setup & UI Creation
--------------------------------------------------------------------------------

function WildCat:InitializeFrames()
    local fHeight = WildCatDB.frameHeight or 150
    self:SetSize(WildCatDB.barWidth, fHeight)
    self:SetPoint(WildCatDB.point, UIParent, WildCatDB.relativePoint, WildCatDB.posX, WildCatDB.posY)
    self:SetMovable(true)
    self:SetClampedToScreen(true)

    -- Drag Handle Overlay (visible only when unlocked)
    local dragOverlay = CreateFrame("Frame", "WildCatDragOverlay", self, "BackdropTemplate")
    dragOverlay:SetAllPoints(self)
    dragOverlay:SetFrameLevel(self:GetFrameLevel() + 20)
    dragOverlay:EnableMouse(true)
    dragOverlay:RegisterForDrag("LeftButton")
    dragOverlay:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    dragOverlay:SetBackdropColor(0.1, 0.4, 0.8, 0.4)
    dragOverlay:SetBackdropBorderColor(0.3, 0.7, 1.0, 0.9)

    local dragText = dragOverlay:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    dragText:SetPoint("CENTER", dragOverlay, "CENTER", 0, 0)
    dragText:SetText("|cFFFFD100WildCat|r\nDrag to Move\n|cFF888888(/wc lock to save)|r")
    dragText:SetJustifyH("CENTER")
    dragOverlay.text = dragText

    dragOverlay:SetScript("OnDragStart", function(f)
        WildCat:StartMoving()
    end)
    dragOverlay:SetScript("OnDragStop", function(f)
        WildCat:StopMovingOrSizing()
        local pt, _, relPt, x, y = WildCat:GetPoint()
        WildCatDB.point = pt
        WildCatDB.relativePoint = relPt
        WildCatDB.posX = math.floor(x + 0.5)
        WildCatDB.posY = math.floor(y + 0.5)
        if WildCat.SyncConfigSliders then
            WildCat:SyncConfigSliders()
        end
    end)
    dragOverlay:Hide()
    self.dragOverlay = dragOverlay

    -- Combo Points Container (Top of Frame, Cat Form Only)
    -- Layout: ..o.. (Index 1: Far Left, Index 2: 2nd Left, Index 3: Center (large), Index 4: 2nd Right, Index 5: Far Right)
    local comboFrame = CreateFrame("Frame", "WildCatComboFrame", self)
    comboFrame:SetSize(WildCatDB.barWidth, 24)
    comboFrame:SetPoint("TOP", self, "TOP", 0, 0)
    self.comboFrame = comboFrame

    local circleConfigs = {
        { idx = 1, size = 14, xOffset = -44 }, -- Far Left
        { idx = 2, size = 14, xOffset = -24 }, -- 2nd Left
        { idx = 3, size = 22, xOffset = 0   }, -- Center (Large)
        { idx = 4, size = 14, xOffset = 24  }, -- 2nd Right
        { idx = 5, size = 14, xOffset = 44  }, -- Far Right
    }

    self.comboCircles = {}
    for i, cfg in ipairs(circleConfigs) do
        local c = CreateFrame("Frame", nil, comboFrame)
        c:SetSize(cfg.size, cfg.size)
        c:SetPoint("CENTER", comboFrame, "CENTER", cfg.xOffset, 0)

        -- Glow texture (for 5 CP center pulse or active points)
        local glow = c:CreateTexture(nil, "BACKGROUND")
        glow:SetPoint("CENTER", c, "CENTER", 0, 0)
        glow:SetSize(cfg.size * 1.8, cfg.size * 1.8)
        glow:SetTexture(TEXTURE_CIRCLE_GLOW)
        glow:SetVertexColor(1.0, 0.4, 0.1, 0)
        c.glow = glow

        -- Fill texture
        local fill = c:CreateTexture(nil, "ARTWORK")
        fill:SetAllPoints(c)
        fill:SetTexture(TEXTURE_CIRCLE_FILL)
        fill:SetVertexColor(0.15, 0.15, 0.18, 0.8)
        c.fill = fill

        -- Border ring
        local border = c:CreateTexture(nil, "OVERLAY")
        border:SetAllPoints(c)
        border:SetTexture(TEXTURE_CIRCLE_BORDER)
        border:SetVertexColor(0.40, 0.40, 0.45, 0.9)
        c.border = border

        c.circleIndex = cfg.idx
        self.comboCircles[cfg.idx] = c
    end

    -- Thinner Power Bar (Rage in Bear, Energy in Cat)
    local powerBar = CreateFrame("StatusBar", "WildCatPowerBar", self)
    powerBar:SetSize(WildCatDB.barWidth, WildCatDB.powerHeight)
    powerBar:SetPoint("TOP", comboFrame, "BOTTOM", 0, -2)
    powerBar:SetStatusBarTexture(TEXTURE_BAR_FILL)
    powerBar:SetMinMaxValues(0, 100)
    powerBar:SetValue(100)

    local powerBg = powerBar:CreateTexture(nil, "BACKGROUND")
    powerBg:SetAllPoints(powerBar)
    powerBg:SetTexture(TEXTURE_BAR_BG)
    powerBg:SetVertexColor(0.12, 0.12, 0.15, 0.9)
    powerBar.bg = powerBg

    local powerText = powerBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    powerText:SetPoint("CENTER", powerBar, "CENTER", 0, 0)
    powerText:SetText("100")
    powerText:SetShadowColor(0, 0, 0, 1)
    powerText:SetShadowOffset(1, -1)
    powerBar.text = powerText

    self.powerBar = powerBar

    -- Bars Container Frame
    local barsContainer = CreateFrame("Frame", "WildCatBarsContainer", self)
    barsContainer:SetSize(WildCatDB.barWidth, 200)
    barsContainer:SetPoint("TOP", powerBar, "BOTTOM", 0, -WildCatDB.spacing)
    self.barsContainer = barsContainer

    self:CreateBarPool()
end

-- Pool of reusable status bar frames for ability tracking
function WildCat:CreateBarPool()
    self.barFrames = {}
    for i = 1, 16 do
        local bar = CreateFrame("StatusBar", "WildCatBar_" .. i, self.barsContainer)
        bar:SetSize(WildCatDB.barWidth, WildCatDB.barHeight)
        bar:SetStatusBarTexture(TEXTURE_BAR_FILL)
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)

        -- Icon Frame & Texture on Left Side
        local iconFrame = CreateFrame("Frame", nil, bar)
        iconFrame:SetSize(WildCatDB.barHeight, WildCatDB.barHeight)
        iconFrame:SetPoint("TOPRIGHT", bar, "TOPLEFT", -2, 0)
        
        local icon = iconFrame:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(iconFrame)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        bar.icon = icon
        bar.iconFrame = iconFrame

        -- Dark background trough
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(bar)
        bg:SetTexture(TEXTURE_BAR_BG)
        bg:SetVertexColor(0.15, 0.15, 0.18, 0.85)
        bar.bg = bg

        -- Spell Name Label (Left aligned on bar)
        local nameText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        nameText:SetPoint("LEFT", bar, "LEFT", 4, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetWordWrap(false)
        nameText:SetShadowColor(0, 0, 0, 1)
        nameText:SetShadowOffset(1, -1)
        bar.nameText = nameText

        -- Countdown / Ready Text (Right aligned on bar)
        local timeText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        timeText:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
        timeText:SetJustifyH("RIGHT")
        timeText:SetShadowColor(0, 0, 0, 1)
        timeText:SetShadowOffset(1, -1)
        bar.timeText = timeText

        bar:Hide()
        self.barFrames[i] = bar
    end
end

--------------------------------------------------------------------------------
-- Layout & Sizing Updates
--------------------------------------------------------------------------------

function WildCat:UpdateAlpha(immediate)
    if self.isTestMode or (WildCatDB and WildCatDB.isUnlocked) then
        self:SetAlpha(1.0)
        return
    end

    local inCombat = InCombatLockdown() or UnitAffectingCombat("player")
    local inAlpha = (WildCatDB and WildCatDB.inCombatAlpha ~= nil) and WildCatDB.inCombatAlpha or 1.0
    local outAlpha = (WildCatDB and WildCatDB.outOfCombatAlpha ~= nil) and WildCatDB.outOfCombatAlpha or 0.8
    local targetAlpha = inCombat and inAlpha or outAlpha

    if immediate then
        self:SetAlpha(targetAlpha)
    else
        local currentAlpha = self:GetAlpha()
        if math.abs(currentAlpha - targetAlpha) < 0.02 then
            self:SetAlpha(targetAlpha)
        else
            -- Smooth fade transition
            local newAlpha = currentAlpha + (targetAlpha - currentAlpha) * 0.25
            self:SetAlpha(newAlpha)
        end
    end
end

function WildCat:UpdateLayout()
    if not WildCatDB then return end

    local fHeight = WildCatDB.frameHeight or 150
    self:SetSize(WildCatDB.barWidth, fHeight)
    self.comboFrame:SetSize(WildCatDB.barWidth, 24)
    self.powerBar:SetSize(WildCatDB.barWidth, WildCatDB.powerHeight)

    local isCat = (self.currentForm == "CAT" or (self.isTestMode and self.previewForm ~= "BEAR"))
    if isCat then
        self.comboFrame:Show()
        self.powerBar:SetPoint("TOP", self.comboFrame, "BOTTOM", 0, -2)
    else
        self.comboFrame:Hide()
        self.powerBar:SetPoint("TOP", self, "TOP", 0, 0)
    end

    self.barsContainer:SetSize(WildCatDB.barWidth, fHeight)
    self.barsContainer:SetPoint("TOP", self.powerBar, "BOTTOM", 0, -WildCatDB.spacing)

    for _, bar in ipairs(self.barFrames) do
        local barW = WildCatDB.barWidth - WildCatDB.barHeight - 2
        bar:SetSize(barW, WildCatDB.barHeight)
        bar.iconFrame:SetSize(WildCatDB.barHeight, WildCatDB.barHeight)
        bar.nameText:SetWidth(barW * 0.60)
    end
end

--------------------------------------------------------------------------------
-- Combo Points Logic (Symmetrical Fill Order: Left, Right, 2nd Left, 2nd Right, Mid)
--------------------------------------------------------------------------------

-- Fill sequence per spec: left (1), right (5), 2nd left (2), 2nd right (4), mid (3)
local COMBO_FILL_ORDER = { 1, 5, 2, 4, 3 }

function WildCat:UpdateComboPoints()
    local cp = 0
    if self.isTestMode then
        cp = 3 -- preview state
    else
        if UnitPower then
            cp = UnitPower("player", (Enum and Enum.PowerType and Enum.PowerType.ComboPoints) or 4) or 0
        end
        if cp == 0 and GetComboPoints then
            cp = GetComboPoints("player", "target") or 0
        end
    end

    for step = 1, 5 do
        local circleIdx = COMBO_FILL_ORDER[step]
        local c = self.comboCircles[circleIdx]
        if c then
            if step <= cp then
                -- Point is active
                if circleIdx == 3 then
                    -- Center (Large / Finisher point)
                    c.fill:SetVertexColor(1.0, 0.25, 0.12, 1.0)
                    c.border:SetVertexColor(1.0, 0.70, 0.30, 1.0)
                    local pulseAlpha = (cp == 5) and (0.60 + 0.35 * math.sin(GetTime() * 6)) or 0.85
                    c.glow:SetVertexColor(1.0, 0.30, 0.10, pulseAlpha)
                else
                    -- Outer and 2nd points (Amber Gold)
                    c.fill:SetVertexColor(1.0, 0.82, 0.15, 1.0)
                    c.border:SetVertexColor(1.0, 0.95, 0.50, 1.0)
                    c.glow:SetVertexColor(1.0, 0.80, 0.20, 0.40)
                end
            else
                -- Point is empty
                c.fill:SetVertexColor(0.12, 0.12, 0.15, 0.75)
                c.border:SetVertexColor(0.35, 0.35, 0.40, 0.80)
                c.glow:SetVertexColor(0, 0, 0, 0)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Power Bar Logic (Energy in Cat, Rage in Bear)
--------------------------------------------------------------------------------

function WildCat:UpdatePowerBar()
    local isCat = (self.currentForm == "CAT" or (self.isTestMode and self.previewForm ~= "BEAR"))
    local powerType = isCat and ((Enum and Enum.PowerType and Enum.PowerType.Energy) or 3)
                            or  ((Enum and Enum.PowerType and Enum.PowerType.Rage) or 1)

    local current, maxVal
    if self.isTestMode then
        current = isCat and 85 or 60
        maxVal = 100
    else
        current = UnitPower("player", powerType) or 0
        maxVal = UnitPowerMax("player", powerType) or 100
        if maxVal <= 0 then maxVal = 100 end
    end

    self.powerBar:SetMinMaxValues(0, maxVal)
    self.powerBar:SetValue(current)

    if isCat then
        self.powerBar:SetStatusBarColor(1.0, 0.85, 0.10, 1.0) -- Energy Yellow
    else
        self.powerBar:SetStatusBarColor(0.85, 0.18, 0.18, 1.0) -- Rage Red
    end

    if WildCatDB.showPowerText then
        self.powerBar.text:SetText(tostring(current))
        self.powerBar.text:Show()
    else
        self.powerBar.text:Hide()
    end
end

--------------------------------------------------------------------------------
-- Ability Bars Update & Real-Time Ticker
--------------------------------------------------------------------------------

local function formatRemainingTime(rem)
    if rem >= 60 then
        return string.format("%d:%02d", math.floor(rem / 60), math.floor(rem % 60))
    elseif rem >= 10 then
        return string.format("%.0fs", rem)
    elseif rem > 0 then
        return string.format("%.1fs", rem)
    else
        return "Ready"
    end
end

-- Key Attack Saturation Ramp: grey at 0% fill, ramping up to full orange at 100%
local function getRampedSaturationColor(baseR, baseG, baseB, progress)
    local greyR, greyG, greyB = 0.42, 0.42, 0.42
    local p = math.max(0.0, math.min(1.0, progress))
    local r = greyR + (baseR - greyR) * p
    local g = greyG + (baseG - greyG) * p
    local b = greyB + (baseB - greyB) * p
    return r, g, b
end

function WildCat:UpdateBars()
    local formKey = (self.currentForm == "CAT") and "cat" or "bear"
    if self.isTestMode and self.previewForm then
        formKey = self.previewForm
    end

    local barList = WildCatDB.bars[formKey] or {}
    local activeIndex = 0
    local now = GetTime()

    for _, barConfig in ipairs(barList) do
        if barConfig.enabled then
            activeIndex = activeIndex + 1
            local bar = self.barFrames[activeIndex]
            if not bar then break end

            local iconTex = WildCat:GetSpellIcon(barConfig.name)
            bar.icon:SetTexture(iconTex)
            bar.nameText:SetText(barConfig.name)

            local baseColor = barConfig.color or { 1, 1, 1, 1 }
            local isVisible = true
            local barProgress = 0
            local timeString = ""
            local r, g, b = baseColor[1], baseColor[2], baseColor[3]

            if self.isTestMode then
                -- Simulated values for visual configuration
                if barConfig.type == "dot" then
                    barProgress = 0.65
                    timeString = "8.2s"
                elseif barConfig.type == "key_attack" then
                    barProgress = 0.45
                    timeString = "3.3s"
                    r, g, b = getRampedSaturationColor(baseColor[1], baseColor[2], baseColor[3], barProgress)
                elseif barConfig.type == "buff_cd" then
                    barProgress = 0.50
                    timeString = "4.0s"
                    r, g, b = getRampedSaturationColor(baseColor[1], baseColor[2], baseColor[3], barProgress)
                elseif barConfig.type == "debuff" then
                    barProgress = 0.75
                    timeString = "14.5s"
                else -- other_cd
                    barProgress = 0.30
                    timeString = "18.0s"
                end
            else
                -- Live Gameplay Tracking
                if barConfig.type == "dot" or barConfig.type == "debuff" then
                    local duration, expirationTime, count, icon = WildCat:FindTargetDebuff(barConfig.name)
                    if duration and duration > 0 and expirationTime and expirationTime > now then
                        local remaining = expirationTime - now
                        barProgress = math.max(0, math.min(1, remaining / duration))
                        local timeFormatted = formatRemainingTime(remaining)
                        if count and count > 1 then
                            timeString = string.format("x%d %s", count, timeFormatted)
                        else
                            timeString = timeFormatted
                        end
                    else
                        -- Not applied on target
                        if barConfig.hideWhenInactive then
                            isVisible = false
                        else
                            barProgress = 0
                            timeString = "—"
                            r, g, b = r * 0.45, g * 0.45, b * 0.45 -- dimmed
                        end
                    end

                elseif barConfig.type == "key_attack" or barConfig.type == "buff_cd" then
                    -- Counts UP until ready (filling left to right). Greyed out at 0%, ramps up in saturation until full.
                    local start, duration, enabled = WildCat:GetSpellCooldownInfo(barConfig.name)
                    if start and start > 0 and duration and duration > 1.0 and (start + duration) > now then
                        local remaining = (start + duration) - now
                        barProgress = math.max(0, math.min(1, 1 - (remaining / duration)))
                        timeString = formatRemainingTime(remaining)
                        r, g, b = getRampedSaturationColor(baseColor[1], baseColor[2], baseColor[3], barProgress)
                    else
                        -- Ability is Ready
                        if barConfig.hideWhenInactive then
                            isVisible = false
                        else
                            barProgress = 1.0
                            timeString = "Ready"
                            r, g, b = baseColor[1], baseColor[2], baseColor[3]
                        end
                    end

                elseif barConfig.type == "other_cd" then
                    -- Hotbar Cooldown timer
                    local start, duration, enabled = WildCat:GetSpellCooldownInfo(barConfig.name)
                    if start and start > 0 and duration and duration > 1.0 and (start + duration) > now then
                        local remaining = (start + duration) - now
                        barProgress = math.max(0, math.min(1, remaining / duration))
                        timeString = formatRemainingTime(remaining)
                    else
                        -- Ready
                        if barConfig.hideWhenInactive then
                            isVisible = false
                        else
                            barProgress = 1.0
                            timeString = "Ready"
                        end
                    end
                end
            end

            if isVisible then
                bar:Show()
                bar:SetValue(barProgress)
                bar:SetStatusBarColor(r, g, b, 1.0)
                bar.timeText:SetText(timeString)
            else
                bar:Hide()
            end
        end
    end

    -- Hide remaining unused bars in pool
    for i = activeIndex + 1, #self.barFrames do
        self.barFrames[i]:Hide()
    end

    -- Re-anchor visible bars in vertical stack
    local offsetY = 0
    for i = 1, activeIndex do
        local bar = self.barFrames[i]
        if bar:IsShown() then
            bar:ClearAllPoints()
            bar:SetPoint("TOPRIGHT", self.barsContainer, "TOPRIGHT", 0, -offsetY)
            offsetY = offsetY + WildCatDB.barHeight + WildCatDB.spacing
        end
    end
end

--------------------------------------------------------------------------------
-- Main Event Handling & Ticker
--------------------------------------------------------------------------------

local updateTimer = 0
local UPDATE_INTERVAL = 0.033 -- ~30 FPS ticker for smooth animations

WildCat:SetScript("OnUpdate", function(self, elapsed)
    updateTimer = updateTimer + elapsed
    if updateTimer >= UPDATE_INTERVAL then
        updateTimer = 0

        if not self.isTestMode and not self.currentForm then
            return
        end

        self:UpdateAlpha(false)
        self:UpdateComboPoints()
        self:UpdatePowerBar()
        self:UpdateBars()
    end
end)

function WildCat:CheckFormChange()
    local newForm = self:GetCurrentForm()
    if newForm ~= self.currentForm then
        self.currentForm = newForm
        if not self.currentForm and not self.isTestMode then
            self:Hide()
        else
            self:Show()
            self:UpdateAlpha(true)
            self:UpdateLayout()
            self:UpdateComboPoints()
            self:UpdatePowerBar()
            self:UpdateBars()
        end
    end
end

WildCat:RegisterEvent("ADDON_LOADED")
WildCat:RegisterEvent("PLAYER_LOGIN")
WildCat:RegisterEvent("PLAYER_ENTERING_WORLD")
WildCat:RegisterEvent("PLAYER_REGEN_DISABLED")
WildCat:RegisterEvent("PLAYER_REGEN_ENABLED")
WildCat:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
WildCat:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
WildCat:RegisterEvent("PLAYER_TARGET_CHANGED")
WildCat:RegisterEvent("UNIT_AURA")
WildCat:RegisterEvent("UNIT_POWER_UPDATE")
WildCat:RegisterEvent("UNIT_MAXPOWER")
WildCat:RegisterEvent("SPELL_UPDATE_COOLDOWN")
WildCat:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN")
WildCat:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")

WildCat:SetScript("OnEvent", function(self, event, arg1, arg2, arg3)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        WildCatDB = deepMergeDefaults(WildCatDB or {}, DEFAULT_CONFIG)
        if not WildCatDB.frameHeight or WildCatDB.frameHeight > 250 then
            WildCatDB.frameHeight = 150
        end
        self:InitializeFrames()
        self:UpdateLayout()
        self:UpdateAlpha(true)

    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        self:CheckFormChange()
        self:UpdateAlpha(true)

    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        self:UpdateAlpha(false)

    elseif event == "UPDATE_SHAPESHIFT_FORM" or event == "UPDATE_SHAPESHIFT_FORMS" then
        self:CheckFormChange()

    elseif event == "PLAYER_TARGET_CHANGED" then
        self:UpdateComboPoints()
        self:UpdateBars()

    elseif event == "UNIT_AURA" and arg1 == "target" then
        self:UpdateBars()

    elseif event == "UNIT_POWER_UPDATE" and arg1 == "player" then
        if arg2 == "COMBO_POINTS" then
            self:UpdateComboPoints()
        elseif arg2 == "ENERGY" or arg2 == "RAGE" then
            self:UpdatePowerBar()
        end

    elseif event == "UNIT_MAXPOWER" and arg1 == "player" then
        self:UpdatePowerBar()

    elseif event == "SPELL_UPDATE_COOLDOWN" or event == "ACTIONBAR_UPDATE_COOLDOWN" then
        self:UpdateBars()

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" and arg1 == "player" then
        local spellID = (type(arg3) == "number") and arg3 or ((type(arg2) == "number") and arg2 or nil)
        local spellName
        if type(arg2) == "string" and not string.find(arg2, "Cast%-") then
            spellName = arg2
        end

        if not spellName and spellID then
            if C_Spell and C_Spell.GetSpellInfo then
                local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
                spellName = ok and info and info.name
            elseif GetSpellInfo then
                local ok, infoName = pcall(GetSpellInfo, spellID)
                spellName = ok and infoName
            end
        end

        local lowName = spellName and string.lower(spellName) or ""
        if string.find(lowName, "shifting power") then
            if spellID then
                spellIDCache["Shifting Power"] = spellID
            end
            local now = GetTime()
            local _, dur = WildCat:GetSpellCooldownInfo("Shifting Power")
            if not dur or dur <= 1.0 then
                dur = 8.0
            end
            self.activeCooldowns["Shifting Power"] = {
                start = now,
                duration = dur,
            }
            self:UpdateBars()
        elseif string.find(lowName, "primal bite") then
            if spellID then
                spellIDCache["Primal Bite"] = spellID
            end
            local now = GetTime()
            local _, dur = WildCat:GetSpellCooldownInfo("Primal Bite")
            if not dur or dur <= 1.0 then
                dur = 6.0
            end
            self.activeCooldowns["Primal Bite"] = {
                start = now,
                duration = dur,
            }
            self:UpdateBars()
        end
    end
end)

--------------------------------------------------------------------------------
-- Lock / Unlock & Test Mode Functions
--------------------------------------------------------------------------------

function WildCat:SetUnlocked(unlocked)
    WildCatDB.isUnlocked = unlocked
    self.isTestMode = unlocked
    if unlocked then
        self:Show()
        self:SetAlpha(1.0)
        self.dragOverlay:Show()
        self:UpdateLayout()
        self:UpdateComboPoints()
        self:UpdatePowerBar()
        self:UpdateBars()
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat:|r Unlocked. Drag the frame to reposition. Type |cFFFFD100/wc lock|r when done.")
    else
        self.dragOverlay:Hide()
        self:CheckFormChange()
        self:UpdateAlpha(true)
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat:|r Locked.")
    end
end

function WildCat:ToggleLock()
    self:SetUnlocked(not WildCatDB.isUnlocked)
end
