--[[
    WildCat - Feral Druid Bar & Resource Tracker for World of Warcraft: Forever
    Author: Eremite
    Version: 1.0.2
]]

-- Only load for Druids
local _, playerClass = UnitClass("player")
if playerClass ~= "DRUID" then
    return
end

local ADDON_NAME = "WildCat"
local WildCat = CreateFrame("Frame", "WildCatFrame", UIParent)
WildCat:Hide()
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
    hideUnlearned = true,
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

-- WoW Forever ability unlock metadata (trainer levels, talent requirements, and spell aliases/IDs)
local ABILITY_UNLOCK_DATA = {
    -- Cat Form
    ["rake"] = {
        minLevel = 24,
        requiresTalent = false,
        spellNames = { "Rake" },
        spellIDs = { 1822, 1823, 1824, 9904, 27003 },
    },
    ["rip"] = {
        minLevel = 20,
        requiresTalent = false,
        spellNames = { "Rip" },
        spellIDs = { 1079, 9492, 9493, 9752, 9894, 9896, 27008 },
    },
    ["pounce"] = {
        minLevel = 36,
        requiresTalent = false,
        spellNames = { "Pounce" },
        spellIDs = { 9005, 9823, 9827, 27006 },
    },
    ["shifting_power"] = {
        minLevel = 40,
        requiresTalent = true,
        spellNames = { "Shifting Power" },
        talentNames = { "Shifting Power" },
        spellIDs = { 1322605 },
    },
    ["faerie_fire"] = {
        minLevel = 18,
        requiresTalent = false,
        spellNames = { "Faerie Fire", "Faerie Fire (Feral)" },
        talentNames = { "Faerie Fire (Feral)" },
        spellIDs = { 770, 778, 9749, 9907, 16857, 17390, 17391, 17392 },
    },
    ["dash"] = {
        minLevel = 26,
        requiresTalent = false,
        spellNames = { "Dash" },
        spellIDs = { 1850, 9821 },
    },
    ["feral_charge_cat"] = {
        minLevel = 20,
        requiresTalent = true,
        spellNames = { "Feral Charge (Cat)", "Feral Charge - Cat", "Feral Charge" },
        talentNames = { "Feral Charge" },
        spellIDs = { 49376, 16979 },
    },
    ["cower"] = {
        minLevel = 28,
        requiresTalent = false,
        spellNames = { "Cower" },
        spellIDs = { 8998, 9000, 9892 },
    },

    -- Bear Form
    ["lacerate"] = {
        minLevel = 25,
        requiresTalent = true,
        spellNames = { "Lacerate" },
        talentNames = { "Lacerate" },
        spellIDs = { 33745 },
    },
    ["primal_bite"] = {
        minLevel = 40,
        requiresTalent = true,
        spellNames = { "Primal Bite" },
        talentNames = { "Primal Bite" },
        spellIDs = { 1322601 },
    },
    ["demoralizing_roar"] = {
        minLevel = 10,
        requiresTalent = false,
        spellNames = { "Demoralizing Roar" },
        spellIDs = { 99, 1735, 9490, 9747, 9898 },
    },
    ["bash"] = {
        minLevel = 14,
        requiresTalent = false,
        spellNames = { "Bash" },
        spellIDs = { 5211, 6798, 8983 },
    },
    ["challenging_roar"] = {
        minLevel = 28,
        requiresTalent = false,
        spellNames = { "Challenging Roar" },
        spellIDs = { 5209 },
    },
    ["feral_charge_bear"] = {
        minLevel = 20,
        requiresTalent = true,
        spellNames = { "Feral Charge (Bear)", "Feral Charge - Bear", "Feral Charge" },
        talentNames = { "Feral Charge" },
        spellIDs = { 16979 },
    },
    ["enrage"] = {
        minLevel = 12,
        requiresTalent = false,
        spellNames = { "Enrage" },
        spellIDs = { 5229 },
    },
    ["frenzied_regen"] = {
        minLevel = 36,
        requiresTalent = false,
        spellNames = { "Frenzied Regeneration" },
        spellIDs = { 22842, 22895, 22896 },
    },
    ["growl"] = {
        minLevel = 10,
        requiresTalent = false,
        spellNames = { "Growl" },
        spellIDs = { 6795 },
    },
}

-- Current runtime state
WildCat.currentForm = nil -- "CAT", "BEAR", or nil
WildCat.isTestMode = false
WildCat.barFrames = {}
WildCat.comboCircles = {}
WildCat.lacerateDots = {}
WildCat.knownSpellNames = {}
WildCat.knownSpellIDs = {}
WildCat.knownSpellNameToID = {}
WildCat.knownTalents = {}
WildCat.castKnownSpellNames = {}
WildCat.castKnownSpellIDs = {}
WildCat.spellbookHasData = false
WildCat.spellbookCount = 0
WildCat.talentsHasData = false
WildCat.playerLevel = 1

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
WildCat.activeDebuffs = {}
WildCat.activeGlobalDebuffs = {}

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

    -- 0. Live spellbook lookup (picks up custom WoW Forever spell IDs automatically)
    if self.knownSpellNameToID then
        local okLow, low = pcall(string.lower, spellName)
        if okLow and low and self.knownSpellNameToID[low] then
            spellIDCache[spellName] = self.knownSpellNameToID[low]
            return self.knownSpellNameToID[low]
        end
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
        ["Shifting Power"]          = 1322605,
        ["Primal Bite"]             = 1322601,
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

-- Helper to safely check if a value is a valid, readable number (not a Blizzard secret value or nil)
local function IsSafeNumber(val)
    if type(val) ~= "number" then return false end
    if issecretvalue and issecretvalue(val) then return false end
    if canaccessvalue and not canaccessvalue(val) then return false end
    local ok, res = pcall(function() return val > 0 end)
    return ok and res
end

local function IsSafeDuration(val)
    if type(val) ~= "number" then return false end
    if issecretvalue and issecretvalue(val) then return false end
    if canaccessvalue and not canaccessvalue(val) then return false end
    local ok, res = pcall(function() return val > 1.0 end)
    return ok and res
end

local function SafeNumber(val, default)
    if not IsSafeNumber(val) then
        return default or 0
    end
    return val
end

local function IsSafeString(val)
    if type(val) ~= "string" then return false end
    if issecretvalue and issecretvalue(val) then return false end
    if canaccessvalue and not canaccessvalue(val) then return false end
    local ok = pcall(function() return string.len(val) end)
    return ok
end

local function IsSafeTable(tbl)
    if type(tbl) ~= "table" then return false end
    if issecrettable and issecrettable(tbl) then return false end
    if issecretvalue and issecretvalue(tbl) then return false end
    if canaccessvalue and not canaccessvalue(tbl) then return false end
    local ok = pcall(function() local _ = next(tbl) end)
    return ok
end

local function IsSafeTableKey(key)
    if key == nil then return false end
    if issecretvalue and issecretvalue(key) then return false end
    if canaccessvalue and not canaccessvalue(key) then return false end
    local ok = pcall(function() local _ = ({})[key] end)
    return ok
end

local function IsSafeTrue(val)
    if issecretvalue and issecretvalue(val) then return false end
    if canaccessvalue and not canaccessvalue(val) then return false end
    local ok, res = pcall(function() return val == true end)
    return ok and res
end

--------------------------------------------------------------------------------
-- Spellbook, Talent & Ability Unlock Detection (WoW Forever / Modern & Classic)
--------------------------------------------------------------------------------

local function IsSpellKnownByAPI(spellID)
    if not IsSafeNumber(spellID) then return false end
    local playerBank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0

    if C_SpellBook and C_SpellBook.IsSpellKnown then
        local ok, known = pcall(C_SpellBook.IsSpellKnown, spellID)
        if ok and IsSafeTrue(known) then return true end
    end
    if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
        local ok, inBook = pcall(C_SpellBook.IsSpellInSpellBook, spellID, playerBank)
        if ok and IsSafeTrue(inBook) then return true end
    end
    if IsPlayerSpell then
        local ok, known = pcall(IsPlayerSpell, spellID)
        if ok and IsSafeTrue(known) then return true end
    end
    if IsSpellKnown then
        local ok, known = pcall(IsSpellKnown, spellID)
        if ok and IsSafeTrue(known) then return true end
    end
    return false
end

function WildCat:RefreshKnownSpells(overrideLevel, clearCastCache)
    if UnitLevel then
        local ok, lvl = pcall(UnitLevel, "player")
        if ok and IsSafeNumber(lvl) then
            self.playerLevel = lvl
        end
    end
    if IsSafeNumber(overrideLevel) and overrideLevel > (self.playerLevel or 1) then
        self.playerLevel = overrideLevel
    end

    local newNames = {}
    local newIDs = {}
    local newNameToID = {}
    local newTalents = {}
    local scannedCount = 0

    if clearCastCache then
        self.castKnownSpellNames = {}
        self.castKnownSpellIDs = {}
    end

    local function recordSpell(name, spellID)
        if IsSafeString(name) and name ~= "" then
            local okLow, low = pcall(string.lower, name)
            if okLow and low then
                newNames[low] = true
                if IsSafeNumber(spellID) then
                    newNameToID[low] = spellID
                end
            end
        end
        if IsSafeNumber(spellID) then
            newIDs[spellID] = true
        end
        scannedCount = scannedCount + 1
    end

    -- 1. Modern C_SpellBook API (WoW 11.0 / 12.0 / WoW Forever Interface 16001)
    local playerBank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
    local itemTypeSpell = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
    local itemTypeFuture = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.FutureSpell

    if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookSkillLineInfo then
        local okLines, numLines = pcall(C_SpellBook.GetNumSpellBookSkillLines)
        if okLines and IsSafeNumber(numLines) then
            for lineIdx = 1, numLines do
                local okLine, lineInfo = pcall(C_SpellBook.GetSpellBookSkillLineInfo, lineIdx)
                if okLine and IsSafeTable(lineInfo) and not lineInfo.offSpecID and not lineInfo.isGuild then
                    local offset = SafeNumber(lineInfo.itemIndexOffset, 0)
                    local count = SafeNumber(lineInfo.numSpellBookItems, 0)
                    for slot = offset + 1, offset + count do
                        local isLearnedSpell = false
                        local spellID = nil
                        local spellName = nil

                        if C_SpellBook.GetSpellBookItemInfo then
                            local okInfo, itemInfo = pcall(C_SpellBook.GetSpellBookItemInfo, slot, playerBank)
                            if okInfo and IsSafeTable(itemInfo) and not itemInfo.isOffSpec then
                                local iType = itemInfo.itemType
                                if (itemTypeSpell ~= nil and iType == itemTypeSpell) or iType == "SPELL" then
                                    isLearnedSpell = true
                                end
                                if isLearnedSpell then
                                    if IsSafeNumber(itemInfo.spellID) then
                                        spellID = itemInfo.spellID
                                    elseif IsSafeNumber(itemInfo.actionID) then
                                        spellID = itemInfo.actionID
                                    end
                                    if IsSafeString(itemInfo.name) then
                                        spellName = itemInfo.name
                                    end
                                end
                            end
                        elseif C_SpellBook.GetSpellBookItemType then
                            local okType, iType, actionID = pcall(C_SpellBook.GetSpellBookItemType, slot, playerBank)
                            if okType and ((itemTypeSpell ~= nil and iType == itemTypeSpell) or iType == "SPELL") and iType ~= itemTypeFuture then
                                isLearnedSpell = true
                                if IsSafeNumber(actionID) then
                                    spellID = actionID
                                end
                            end
                        end

                        if isLearnedSpell then
                            if not spellName and C_SpellBook.GetSpellBookItemName then
                                local okName, nm = pcall(C_SpellBook.GetSpellBookItemName, slot, playerBank)
                                if okName and IsSafeString(nm) then
                                    spellName = nm
                                end
                            end
                            if not spellName and spellID then
                                if C_Spell and C_Spell.GetSpellInfo then
                                    local okS, sInfo = pcall(C_Spell.GetSpellInfo, spellID)
                                    if okS and IsSafeTable(sInfo) and IsSafeString(sInfo.name) then
                                        spellName = sInfo.name
                                    end
                                elseif GetSpellInfo then
                                    local okS, sName = pcall(GetSpellInfo, spellID)
                                    if okS and IsSafeString(sName) then
                                        spellName = sName
                                    end
                                end
                            end
                            if spellName or spellID then
                                recordSpell(spellName, spellID)
                            end
                        end
                    end
                end
            end
        end
    end

    -- 2. Legacy Spellbook API fallback (Classic Era)
    if scannedCount == 0 and GetNumSpellTabs and GetSpellTabInfo then
        local bookType = BOOKTYPE_SPELL or "spell"
        local okTabs, numTabs = pcall(GetNumSpellTabs)
        if okTabs and IsSafeNumber(numTabs) then
            for tab = 1, numTabs do
                local okTab, _, _, offset, numSpells = pcall(GetSpellTabInfo, tab)
                if okTab and type(offset) == "number" and IsSafeNumber(numSpells) then
                    for slot = offset + 1, offset + numSpells do
                        local isLearnedSpell = false
                        local spellID = nil
                        local spellName = nil

                        if GetSpellBookItemInfo then
                            local okInfo, slotType, id = pcall(GetSpellBookItemInfo, slot, bookType)
                            if okInfo and slotType == "SPELL" then
                                isLearnedSpell = true
                                if IsSafeNumber(id) then
                                    spellID = id
                                end
                            end
                        end

                        if isLearnedSpell then
                            if GetSpellBookItemName then
                                local okName, nm = pcall(GetSpellBookItemName, slot, bookType)
                                if okName and IsSafeString(nm) then
                                    spellName = nm
                                end
                            end
                            if not spellID and GetSpellLink then
                                local okLink, link = pcall(GetSpellLink, slot, bookType)
                                if okLink and IsSafeString(link) then
                                    local sid = tonumber(string.match(link, "spell:(%d+)"))
                                    if sid and sid > 0 then spellID = sid end
                                end
                            end
                            if spellName or spellID then
                                recordSpell(spellName, spellID)
                            end
                        end
                    end
                end
            end
        end
    end

    -- 3. Classic Talent Tree scan (for talent-unlocked abilities such as Lacerate, Primal Bite, Shifting Power, Feral Charge)
    local talentScanned = 0
    if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
        local okTabs, numTabs = pcall(GetNumTalentTabs)
        if okTabs and IsSafeNumber(numTabs) then
            for tab = 1, numTabs do
                local okNum, numTalents = pcall(GetNumTalents, tab)
                if okNum and IsSafeNumber(numTalents) then
                    for idx = 1, numTalents do
                        local okT, tName, _, _, _, rank = pcall(GetTalentInfo, tab, idx)
                        if okT and IsSafeString(tName) then
                            talentScanned = talentScanned + 1
                            if IsSafeNumber(rank) then
                                local okLow, low = pcall(string.lower, tName)
                                if okLow and low then
                                    newTalents[low] = rank
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    self.knownSpellNames = newNames
    self.knownSpellIDs = newIDs
    self.knownSpellNameToID = newNameToID
    self.knownTalents = newTalents
    self.spellbookHasData = (scannedCount > 0)
    self.spellbookCount = scannedCount
    self.talentsHasData = (talentScanned > 0)
end

function WildCat:IsAbilityUnlocked(barConfig)
    if not barConfig then return true end

    local info = ABILITY_UNLOCK_DATA[barConfig.id]
    local spellNames = (info and info.spellNames) or { barConfig.name }
    local spellIDs = info and info.spellIDs
    local talentNames = info and info.talentNames

    -- 1. Check cached spellbook names (works across all spell ranks & custom WoW Forever spell IDs)
    for _, name in ipairs(spellNames) do
        local low = string.lower(name)
        if self.knownSpellNames[low] or self.castKnownSpellNames[low] then
            return true
        end
    end

    -- 2. Check cached spellbook IDs & direct WoW spell-known APIs
    if spellIDs then
        for _, sid in ipairs(spellIDs) do
            if self.knownSpellIDs[sid] or self.castKnownSpellIDs[sid] or IsSpellKnownByAPI(sid) then
                return true
            end
        end
    end

    -- 3. Check cached talent tree ranks
    if talentNames then
        for _, tName in ipairs(talentNames) do
            local low = string.lower(tName)
            if self.knownTalents[low] and self.knownTalents[low] > 0 then
                return true
            end
        end
    end

    -- 4. If the spellbook was successfully read and this ability was not found, it is not unlocked
    if self.spellbookHasData then
        return false
    end

    -- 5. Fallback when spellbook data is unavailable: enforce WoW Forever unlock level & talent checks
    if info then
        local level = self.playerLevel or 1
        if info.minLevel and level < info.minLevel then
            return false
        end
        if info.requiresTalent and self.talentsHasData then
            return false
        end
    end

    return true
end

function WildCat:GetAbilityUnlockDescription(barConfig)
    if not barConfig then return nil end
    local info = ABILITY_UNLOCK_DATA[barConfig.id]
    if not info then return nil end
    if info.requiresTalent then
        return string.format("Requires Feral talent (min level %d)", info.minLevel or 10)
    elseif info.minLevel then
        return string.format("Unlocks at level %d", info.minLevel)
    end
    return nil
end

local nextPlateSeq = 0
local plateKeyByFrame = {}
local plateKeyByToken = {}
local plateFrameByToken = {}

local function SafeUnitIsUnit(unitA, unitB)
    if not UnitIsUnit then return false end
    local ok, same = pcall(UnitIsUnit, unitA, unitB)
    return ok and IsSafeTrue(same)
end

local function AssignPlateKey(unitToken, plate)
    nextPlateSeq = nextPlateSeq + 1
    local key = "np:" .. nextPlateSeq
    if plate and IsSafeTableKey(plate) then
        plateKeyByFrame[plate] = key
    end
    if IsSafeString(unitToken) then
        plateKeyByToken[unitToken] = key
        if plate and IsSafeTableKey(plate) then
            plateFrameByToken[unitToken] = plate
        end
    end
    return key
end

local function RemovePlateKey(unitToken)
    if not IsSafeString(unitToken) then return end
    local oldKey = plateKeyByToken[unitToken]
    local oldFrame = plateFrameByToken[unitToken]
    plateKeyByToken[unitToken] = nil
    plateFrameByToken[unitToken] = nil
    if oldFrame and IsSafeTableKey(oldFrame) and plateKeyByFrame[oldFrame] == oldKey then
        plateKeyByFrame[oldFrame] = nil
    end
    if oldKey and WildCat.activeDebuffs then
        WildCat.activeDebuffs[oldKey] = nil
    end
end

local function GetTargetPlateKey()
    -- 1. Direct C_NamePlate.GetNamePlateForUnit("target")
    if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, "target")
        if ok and plate and IsSafeTableKey(plate) then
            local existing = plateKeyByFrame[plate]
            if existing then
                return existing
            end
            local token = IsSafeTable(plate) and IsSafeString(plate.namePlateUnitToken) and plate.namePlateUnitToken or nil
            if token and plateKeyByToken[token] then
                plateKeyByFrame[plate] = plateKeyByToken[token]
                plateFrameByToken[token] = plate
                return plateKeyByToken[token]
            end
            return AssignPlateKey(token, plate)
        end
    end

    -- 2. Match against tracked active nameplate unit tokens
    for token, key in pairs(plateKeyByToken) do
        if SafeUnitIsUnit("target", token) then
            return key
        end
    end

    -- 3. Fallback: scan currently visible nameplates if created before events fired
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local ok, plates = pcall(C_NamePlate.GetNamePlates)
        if ok and IsSafeTable(plates) then
            for _, plate in ipairs(plates) do
                if IsSafeTable(plate) and IsSafeString(plate.namePlateUnitToken) then
                    local token = plate.namePlateUnitToken
                    if SafeUnitIsUnit("target", token) then
                        local existing = plateKeyByToken[token] or (IsSafeTableKey(plate) and plateKeyByFrame[plate])
                        if existing then return existing end
                        return AssignPlateKey(token, plate)
                    end
                end
            end
        end
    end

    return nil
end

local function GetTargetKeys()
    if not UnitExists("target") then return nil end

    local keys = {}
    local seen = {}
    local function addKey(k)
        if k and not seen[k] then
            seen[k] = true
            table.insert(keys, k)
        end
    end

    -- 1. Real UnitGUID (when readable / non-secret)
    if UnitGUID then
        local ok, guid = pcall(UnitGUID, "target")
        if ok and guid and IsSafeTableKey(guid) then
            addKey(guid)
        end
    end

    -- 2. Persistent NamePlate identity (survives tab-targeting even when UnitGUID is secret)
    local plateKey = GetTargetPlateKey()
    if plateKey then
        addKey(plateKey)
    end

    -- 3. Boss unit tokens (boss1..boss5) for dungeon/raid bosses even when nameplates are off
    for i = 1, 5 do
        local bossUnit = "boss" .. i
        if UnitExists(bossUnit) and SafeUnitIsUnit("target", bossUnit) then
            addKey(bossUnit)
            break
        end
    end

    -- 4. Focus target identity
    if UnitExists("focus") and SafeUnitIsUnit("target", "focus") then
        addKey("focus")
    end

    -- 5. Fallback only when no persistent per-mob key is available
    if #keys == 0 then
        addKey("target")
    end

    return keys
end

function WildCat:GetTargetKeys()
    return GetTargetKeys()
end

local function IsPlayerOrNilSource(src)
    if src == nil then return true end
    if not IsSafeString(src) then return false end
    return src == "player"
end

local function StoreDebuffOnKeys(keys, debuffKey, entry)
    if not keys or not debuffKey or not entry then return end
    for _, k in ipairs(keys) do
        if not WildCat.activeDebuffs[k] then
            WildCat.activeDebuffs[k] = {}
        end
        WildCat.activeDebuffs[k][debuffKey] = entry
    end
end

local function ClearDebuffsOnKeys(keys)
    if not keys or not WildCat.activeDebuffs then return end
    for _, k in ipairs(keys) do
        WildCat.activeDebuffs[k] = nil
    end
end

-- Known abilities and their base cooldowns for instant, taint-proof event tracking
local KNOWN_SPELL_IDS = {
    [1322605] = { name = "Shifting Power", duration = 8.0 },
    [1322601] = { name = "Primal Bite", duration = 6.0 },
    [1850]    = { name = "Dash", duration = 180.0 },
    [49376]   = { name = "Feral Charge (Cat)", duration = 15.0 },
    [16979]   = { name = "Feral Charge (Bear)", duration = 15.0 },
    [8998]    = { name = "Cower", duration = 10.0 },
    [5211]    = { name = "Bash", duration = 60.0 },
    [5209]    = { name = "Challenging Roar", duration = 600.0 },
    [5229]    = { name = "Enrage", duration = 60.0 },
    [22842]   = { name = "Frenzied Regeneration", duration = 180.0 },
    [6795]    = { name = "Growl", duration = 8.0 },
    [5217]    = { name = "Tiger's Fury", duration = 30.0 },
    [22812]   = { name = "Barkskin", duration = 60.0 },
    [61336]   = { name = "Survival Instincts", duration = 180.0 },
}

local KNOWN_SPELL_NAMES = {
    ["shifting power"]         = { name = "Shifting Power", duration = 8.0, id = 1322605 },
    ["primal bite"]            = { name = "Primal Bite", duration = 6.0, id = 1322601 },
    ["dash"]                   = { name = "Dash", duration = 180.0, id = 1850 },
    ["feral charge (cat)"]     = { name = "Feral Charge (Cat)", duration = 15.0, id = 49376 },
    ["feral charge (bear)"]    = { name = "Feral Charge (Bear)", duration = 15.0, id = 16979 },
    ["feral charge"]           = { name = "Feral Charge", duration = 15.0, id = 16979 },
    ["cower"]                  = { name = "Cower", duration = 10.0, id = 8998 },
    ["bash"]                   = { name = "Bash", duration = 60.0, id = 5211 },
    ["challenging roar"]       = { name = "Challenging Roar", duration = 600.0, id = 5209 },
    ["enrage"]                 = { name = "Enrage", duration = 60.0, id = 5229 },
    ["frenzied regeneration"]  = { name = "Frenzied Regeneration", duration = 180.0, id = 22842 },
    ["growl"]                  = { name = "Growl", duration = 8.0, id = 6795 },
    ["tiger's fury"]           = { name = "Tiger's Fury", duration = 30.0, id = 5217 },
    ["barkskin"]               = { name = "Barkskin", duration = 60.0, id = 22812 },
    ["survival instincts"]     = { name = "Survival Instincts", duration = 180.0, id = 61336 },
}

-- Safely queries cooldown for a given spell identifier (name or ID) without type or secret value errors
local function QueryRawCooldown(identifier)
    if not identifier then return 0, 0, false end

    -- 1. Modern C_Spell.GetSpellCooldown
    if C_Spell and C_Spell.GetSpellCooldown then
        local ok, cd = pcall(C_Spell.GetSpellCooldown, identifier)
        if ok and type(cd) == "table" then
            local s = cd.startTime or cd.start
            local d = cd.duration
            if IsSafeNumber(s) and IsSafeDuration(d) then
                return s, d, cd.isEnabled
            end
        end
    end

    -- 2. Global GetSpellCooldown (handles table return or multi-arg return)
    if GetSpellCooldown then
        local ok, r1, r2, r3 = pcall(GetSpellCooldown, identifier)
        if ok then
            if type(r1) == "table" then
                local s = r1.startTime or r1.start
                local d = r1.duration
                if IsSafeNumber(s) and IsSafeDuration(d) then
                    return s, d, r1.isEnabled
                end
            elseif IsSafeNumber(r1) and IsSafeDuration(r2) then
                return r1, r2, r3
            end
        end
    end

    -- 3. Modern C_Spell.GetSpellCooldownDuration
    if C_Spell and C_Spell.GetSpellCooldownDuration then
        local ok, durObj = pcall(C_Spell.GetSpellCooldownDuration, identifier)
        if ok and type(durObj) == "table" then
            local s = durObj.startTime or durObj.start
            local d = durObj.duration
            if IsSafeNumber(s) and IsSafeDuration(d) then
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
        if ok and IsSafeNumber(start) and IsSafeDuration(duration) then
            return start, duration, enabled
        end
    end

    -- Scan action bar slots (1 to 120)
    for slot = 1, 120 do
        local okAction, actionType, id = pcall(GetActionInfo, slot)
        if okAction and actionType == "spell" and id then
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
                if ok and IsSafeNumber(start) and IsSafeDuration(duration) then
                    return start, duration, enabled
                end
            end
        elseif okAction and actionType == "macro" and id then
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
                if ok and IsSafeNumber(start) and IsSafeDuration(duration) then
                    return start, duration, enabled
                end
            end
        end
    end

    return 0, 0, false
end

function WildCat:GetSpellCooldownInfo(spellName)
    if not spellName then return 0, 0, false end

    local now = GetTime()

    -- 1. Event cast tracker (pure local Lua numbers, 100% immune to secret value taint)
    if self.activeCooldowns and self.activeCooldowns[spellName] then
        local tracked = self.activeCooldowns[spellName]
        if (tracked.start + tracked.duration) > now then
            return tracked.start, tracked.duration, true
        else
            self.activeCooldowns[spellName] = nil
        end
    end

    -- 2. Query hotbar / action bar slots (covers macros like /cast [nocombat] Prowl; Shifting Power)
    local s, d, e = WildCat:GetActionCooldownForSpell(spellName)
    if IsSafeNumber(s) and IsSafeDuration(d) and (s + d) > now then
        return s, d, e
    end

    -- 3. Query by spellName directly
    s, d, e = QueryRawCooldown(spellName)
    if IsSafeNumber(s) and IsSafeDuration(d) and (s + d) > now then
        return s, d, e
    end

    -- 4. Query by resolved spellID
    local spellID = WildCat:ResolveSpellID(spellName)
    if spellID then
        s, d, e = QueryRawCooldown(spellID)
        if IsSafeNumber(s) and IsSafeDuration(d) and (s + d) > now then
            return s, d, e
        end
    end

    return 0, 0, true
end

local function spellNameMatches(auraName, targetSpellName)
    if not auraName or not targetSpellName then return false end
    if issecretvalue and (issecretvalue(auraName) or issecretvalue(targetSpellName)) then return false end
    if canaccessvalue and ((not canaccessvalue(auraName)) or (not canaccessvalue(targetSpellName))) then return false end
    if type(auraName) ~= "string" or type(targetSpellName) ~= "string" then return false end
    local ok, match = pcall(function()
        local a = string.lower(auraName)
        local t = string.lower(targetSpellName)
        if a == t then return true end

        -- Special druid aliases
        if t == "faerie fire" and (a == "faerie fire" or a == "faerie fire (feral)") then return true end
        if t == "pounce" and (a == "pounce" or a == "pounce bleed") then return true end
        if (t == "feral charge (cat)" or t == "feral charge (bear)") and (a == "feral charge" or a == t) then return true end
        
        return false
    end)
    return ok and match
end

-- Known Druid Debuffs and their base durations (WoW Forever values)
local KNOWN_DEBUFFS = {
    ["rake"] = {
        name = "Rake",
        duration = 9.0,
        maxStacks = 1,
        spellIDs = { [1822] = true, [1823] = true, [1824] = true, [9904] = true, [27003] = true },
    },
    ["rip"] = {
        name = "Rip",
        duration = 12.0,
        maxStacks = 1,
        spellIDs = { [1079] = true, [9492] = true, [9493] = true, [9752] = true, [9894] = true, [9896] = true, [27008] = true },
    },
    ["pounce"] = {
        name = "Pounce",
        duration = 18.0,
        maxStacks = 1,
        aliases = { ["pounce bleed"] = true },
        spellIDs = { [9005] = true, [9823] = true, [9827] = true, [27006] = true },
    },
    ["faerie fire"] = {
        name = "Faerie Fire",
        duration = 40.0,
        maxStacks = 1,
        aliases = { ["faerie fire (feral)"] = true },
        spellIDs = { [770] = true, [778] = true, [9749] = true, [9907] = true, [16857] = true, [17390] = true, [17391] = true, [17392] = true },
    },
    ["lacerate"] = {
        name = "Lacerate",
        duration = 15.0,
        maxStacks = 5,
        spellIDs = { [33745] = true },
    },
    ["demoralizing roar"] = {
        name = "Demoralizing Roar",
        duration = 30.0,
        maxStacks = 1,
        ignoreTarget = true,
        resetOnLeaveCombat = true,
        spellIDs = { [99] = true, [1735] = true, [9490] = true, [9747] = true, [9898] = true },
    },
}

local function GetCanonicalDebuffName(rawNameOrID)
    if not rawNameOrID then return nil, nil end
    if issecretvalue and issecretvalue(rawNameOrID) then return nil, nil end
    if canaccessvalue and not canaccessvalue(rawNameOrID) then return nil, nil end
    if type(rawNameOrID) == "number" then
        for key, info in pairs(KNOWN_DEBUFFS) do
            if info.spellIDs and info.spellIDs[rawNameOrID] then
                return key, info
            end
        end
    end
    local ok, low = pcall(function() return string.lower(tostring(rawNameOrID)) end)
    if not ok or not low then return nil, nil end
    if KNOWN_DEBUFFS[low] then
        return low, KNOWN_DEBUFFS[low]
    end
    for key, info in pairs(KNOWN_DEBUFFS) do
        if info.aliases and info.aliases[low] then
            return key, info
        end
    end
    return nil, nil
end

function WildCat:FindTargetDebuff(spellName)
    local now = GetTime()
    local debuffKey, debuffInfo = GetCanonicalDebuffName(spellName)

    -- 0. Global / AoE cast-based debuffs (e.g. Demoralizing Roar): ignore target changes, reset on leaving combat
    if debuffKey and debuffInfo and debuffInfo.ignoreTarget then
        if self.activeGlobalDebuffs and self.activeGlobalDebuffs[debuffKey] then
            local debuff = self.activeGlobalDebuffs[debuffKey]
            if debuff.expirationTime and debuff.expirationTime > now then
                return debuff.duration, debuff.expirationTime, debuff.count, debuff.icon
            else
                self.activeGlobalDebuffs[debuffKey] = nil
            end
        end
        return nil
    end

    if not UnitExists("target") then return nil end

    local targetKeys = GetTargetKeys()

    -- 1. Check event-tracked debuffs FIRST (100% immune to secret values & taint)
    if targetKeys and debuffKey and self.activeDebuffs then
        for _, key in ipairs(targetKeys) do
            if self.activeDebuffs[key] and self.activeDebuffs[key][debuffKey] then
                local debuff = self.activeDebuffs[key][debuffKey]
                if debuff.expirationTime and debuff.expirationTime > now then
                    -- Mirror onto all active keys for this target (e.g., GUID + newly appeared NamePlate)
                    if #targetKeys > 1 then
                        StoreDebuffOnKeys(targetKeys, debuffKey, debuff)
                    end
                    return debuff.duration, debuff.expirationTime, debuff.count, debuff.icon
                else
                    self.activeDebuffs[key][debuffKey] = nil
                end
            end
        end
    end

    -- 2. Modern C_UnitAuras API (instance-based and index-based with safe error catching)
    if C_UnitAuras then
        if C_UnitAuras.GetUnitAuraInstanceIDs and C_UnitAuras.GetAuraDataByAuraInstanceID then
            local okIDs, instanceIDs = pcall(C_UnitAuras.GetUnitAuraInstanceIDs, "target", "HARMFUL")
            if okIDs and IsSafeTable(instanceIDs) then
                for _, instanceID in ipairs(instanceIDs) do
                    local okData, aura = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "target", instanceID)
                    if okData and IsSafeTable(aura) and IsPlayerOrNilSource(aura.sourceUnit) and spellNameMatches(aura.name, spellName) then
                        local d = aura.duration
                        local exp = aura.expirationTime
                        if IsSafeNumber(d) and IsSafeNumber(exp) and exp > now then
                            local count = SafeNumber(aura.applications or aura.charges, 1)
                            if targetKeys and debuffKey then
                                StoreDebuffOnKeys(targetKeys, debuffKey, {
                                    start = exp - d,
                                    duration = d,
                                    expirationTime = exp,
                                    count = count,
                                    icon = aura.icon,
                                })
                            end
                            return d, exp, count, aura.icon
                        end
                    end
                end
            end
        end

        if C_UnitAuras.GetDebuffDataByIndex then
            for i = 1, 40 do
                local ok, aura = pcall(C_UnitAuras.GetDebuffDataByIndex, "target", i)
                if not ok or not aura then break end
                if IsSafeTable(aura) and IsPlayerOrNilSource(aura.sourceUnit) and spellNameMatches(aura.name, spellName) then
                    local d = aura.duration
                    local exp = aura.expirationTime
                    if IsSafeNumber(d) and IsSafeNumber(exp) and exp > now then
                        local count = SafeNumber(aura.applications or aura.charges, 1)
                        if targetKeys and debuffKey then
                            StoreDebuffOnKeys(targetKeys, debuffKey, {
                                start = exp - d,
                                duration = d,
                                expirationTime = exp,
                                count = count,
                                icon = aura.icon,
                            })
                        end
                        return d, exp, count, aura.icon
                    end
                end
            end
        end
    end

    -- 3. Classic UnitDebuff / UnitAura fallback
    if UnitDebuff or UnitAura then
        for i = 1, 40 do
            local ok, name, icon, count, debuffType, duration, expirationTime, unitCaster
            if UnitDebuff then
                ok, name, icon, count, debuffType, duration, expirationTime, unitCaster = pcall(UnitDebuff, "target", i)
            end
            if (not ok or not name) and UnitAura then
                ok, name, icon, count, debuffType, duration, expirationTime, unitCaster = pcall(UnitAura, "target", i, "HARMFUL")
            end
            if not ok or not name then break end

            if IsPlayerOrNilSource(unitCaster) and spellNameMatches(name, spellName) then
                if IsSafeNumber(duration) and IsSafeNumber(expirationTime) and expirationTime > now then
                    local cnt = SafeNumber(count, 1)
                    if targetKeys and debuffKey then
                        StoreDebuffOnKeys(targetKeys, debuffKey, {
                            start = expirationTime - duration,
                            duration = duration,
                            expirationTime = expirationTime,
                            count = cnt,
                            icon = icon,
                        })
                    end
                    return duration, expirationTime, cnt, icon
                end
            end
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

    if GetNumShapeshiftForms then
        local numForms = GetNumShapeshiftForms()
        if not numForms or numForms == 0 then
            return nil -- Fresh druid with no shapeshift forms unlocked yet
        end
    end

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
                local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
                name = ok and info and info.name
            elseif GetSpellInfo then
                local ok, spellInfoName = pcall(GetSpellInfo, spellID)
                name = ok and spellInfoName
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
            local ok, aura = pcall(C_UnitAuras.GetBuffDataByIndex, "player", i)
            if not ok or not aura then break end
            auraName = aura.name
        elseif UnitBuff then
            local ok, name = pcall(UnitBuff, "player", i)
            if not ok or not name then break end
            auraName = name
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

    -- Lacerate Stack Bar Container (Top of Frame, Bear Form Only)
    -- 5 grey rectangles spanning the width of the Rage bar (~half its height) with crisp separators,
    -- turning red from left to right with each stack of Lacerate (1..5)
    local lacerateFrame = CreateFrame("Frame", "WildCatLacerateFrame", self)
    local initSegHeight = math.max(4, math.floor((WildCatDB.powerHeight or 10) * 0.5 + 0.5))
    lacerateFrame:SetSize(WildCatDB.barWidth, initSegHeight)
    lacerateFrame:SetPoint("TOP", self, "TOP", 0, 0)
    lacerateFrame:Hide()

    -- Dark backing behind gaps so separators between rectangles stay crisp over any background
    local lacerateBg = lacerateFrame:CreateTexture(nil, "BACKGROUND")
    lacerateBg:SetAllPoints(lacerateFrame)
    lacerateBg:SetTexture(TEXTURE_BAR_BG)
    lacerateBg:SetVertexColor(0.06, 0.06, 0.08, 0.85)
    lacerateFrame.bg = lacerateBg
    self.lacerateFrame = lacerateFrame

    self.lacerateDots = {}
    for idx = 1, 5 do
        local seg = CreateFrame("Frame", nil, lacerateFrame)
        seg:SetSize(40, initSegHeight)

        local fill = seg:CreateTexture(nil, "ARTWORK")
        fill:SetAllPoints(seg)
        fill:SetTexture(TEXTURE_BAR_FILL)
        fill:SetVertexColor(0.38, 0.38, 0.42, 0.85)
        seg.fill = fill

        seg.stackIndex = idx
        self.lacerateDots[idx] = seg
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
    if self.lacerateFrame then
        local segHeight = math.max(4, math.floor((WildCatDB.powerHeight or 10) * 0.5 + 0.5))
        local totalW = WildCatDB.barWidth
        local sep = 2
        local availW = math.max(5, totalW - sep * 4)
        local baseW = math.floor(availW / 5)
        local rem = availW - baseW * 5

        self.lacerateFrame:SetSize(totalW, segHeight)
        local xOffset = 0
        for idx = 1, 5 do
            local seg = self.lacerateDots and self.lacerateDots[idx]
            if seg then
                local segW = baseW + ((idx <= rem) and 1 or 0)
                seg:ClearAllPoints()
                seg:SetSize(segW, segHeight)
                seg:SetPoint("TOPLEFT", self.lacerateFrame, "TOPLEFT", xOffset, 0)
                xOffset = xOffset + segW + sep
            end
        end
    end
    self.powerBar:SetSize(WildCatDB.barWidth, WildCatDB.powerHeight)

    local isPreviewBear = self.previewForm and string.lower(self.previewForm) == "bear"
    local isCat = (self.currentForm == "CAT" or (self.isTestMode and not isPreviewBear))
    self.powerBar:ClearAllPoints()
    if isCat then
        self.comboFrame:Show()
        if self.lacerateFrame then
            self.lacerateFrame:Hide()
        end
        self.powerBar:SetPoint("TOP", self.comboFrame, "BOTTOM", 0, -2)
    else
        self.comboFrame:Hide()
        local hideUnlearned = (WildCatDB.hideUnlearned ~= false)
        local showLacerateDots = self.lacerateFrame and (
            self.isTestMode
            or not hideUnlearned
            or self:IsAbilityUnlocked({ id = "lacerate", name = "Lacerate" })
        )
        if showLacerateDots then
            self.lacerateFrame:Show()
            self.powerBar:SetPoint("TOP", self.lacerateFrame, "BOTTOM", 0, -2)
        else
            if self.lacerateFrame then
                self.lacerateFrame:Hide()
            end
            self.powerBar:SetPoint("TOP", self, "TOP", 0, 0)
        end
    end

    self.barsContainer:ClearAllPoints()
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
            local ok, val = pcall(UnitPower, "player", (Enum and Enum.PowerType and Enum.PowerType.ComboPoints) or 4)
            if ok and IsSafeNumber(val) then cp = val end
        end
        if cp == 0 and GetComboPoints then
            local ok, val = pcall(GetComboPoints, "player", "target")
            if ok and IsSafeNumber(val) then cp = val end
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
-- Lacerate Stack Segments Logic (Bear Form: 5 Grey Rectangles Turning Red Left-to-Right)
--------------------------------------------------------------------------------

function WildCat:UpdateLacerateDots()
    if not self.lacerateDots then return end

    local stacks = 0
    if self.isTestMode then
        stacks = 3 -- preview state
    elseif self.currentForm == "BEAR" then
        local duration, expirationTime, count = self:FindTargetDebuff("Lacerate")
        if IsSafeNumber(duration) and IsSafeNumber(expirationTime) and expirationTime > GetTime() then
            stacks = math.max(0, math.min(5, SafeNumber(count, 1)))
        end
    end

    local pulse = (stacks == 5) and (0.5 + 0.5 * math.sin(GetTime() * 6)) or 0
    for idx = 1, 5 do
        local seg = self.lacerateDots[idx]
        if seg and seg.fill then
            if idx <= stacks then
                -- Active Lacerate stack (Red, filling left to right; subtle bright pulse at 5 stacks)
                seg.fill:SetVertexColor(0.92 + 0.08 * pulse, 0.16 + 0.14 * pulse, 0.16 + 0.06 * pulse, 1.0)
            else
                -- Inactive stack (Grey)
                seg.fill:SetVertexColor(0.38, 0.38, 0.42, 0.85)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Power Bar Logic (Energy in Cat, Rage in Bear)
--------------------------------------------------------------------------------

function WildCat:UpdatePowerBar()
    local isPreviewBear = self.previewForm and string.lower(self.previewForm) == "bear"
    local isCat = (self.currentForm == "CAT" or (self.isTestMode and not isPreviewBear))
    local powerType = isCat and ((Enum and Enum.PowerType and Enum.PowerType.Energy) or 3)
                            or  ((Enum and Enum.PowerType and Enum.PowerType.Rage) or 1)

    if self.isTestMode then
        local current = isCat and 85 or 60
        self.powerBar:SetMinMaxValues(0, 100)
        self.powerBar:SetValue(current)
        if WildCatDB.showPowerText then
            self.powerBar.text:SetText(tostring(current))
            self.powerBar.text:Show()
        else
            self.powerBar.text:Hide()
        end
    else
        local ok1, cur = pcall(UnitPower, "player", powerType)
        if not ok1 or cur == nil then
            ok1, cur = pcall(UnitPower, "player")
        end

        local ok2, mx = pcall(UnitPowerMax, "player", powerType)
        if not ok2 or mx == nil then
            ok2, mx = pcall(UnitPowerMax, "player")
        end

        -- Pass values directly to StatusBar so C-side widgets handle WoW 12.0/16001 secret numbers natively
        local maxToSet = 100
        if ok2 and mx ~= nil then
            if issecretvalue and issecretvalue(mx) then
                maxToSet = mx
            elseif IsSafeNumber(mx) then
                maxToSet = mx
            end
        end

        local curToSet = (ok1 and cur ~= nil) and cur or 0
        local okMax = pcall(self.powerBar.SetMinMaxValues, self.powerBar, 0, maxToSet)
        if not okMax then
            pcall(self.powerBar.SetMinMaxValues, self.powerBar, 0, 100)
        end
        local okVal = pcall(self.powerBar.SetValue, self.powerBar, curToSet)
        if not okVal then
            self.powerBar:SetValue(0)
        end

        if WildCatDB.showPowerText then
            if ok1 and cur ~= nil then
                local isSecret = (issecretvalue and issecretvalue(cur)) or (canaccessvalue and not canaccessvalue(cur))
                if not isSecret and type(cur) == "number" then
                    self.powerBar.text:SetText(tostring(math.floor(cur + 0.5)))
                else
                    local okText = false
                    if self.powerBar.text.SetFormattedText then
                        okText = pcall(self.powerBar.text.SetFormattedText, self.powerBar.text, "%d", cur)
                    end
                    if not okText then
                        okText = pcall(self.powerBar.text.SetText, self.powerBar.text, cur)
                    end
                    if not okText then
                        self.powerBar.text:SetText("")
                    end
                end
            else
                self.powerBar.text:SetText("0")
            end
            self.powerBar.text:Show()
        else
            self.powerBar.text:Hide()
        end
    end

    if isCat then
        self.powerBar:SetStatusBarColor(1.0, 0.85, 0.10, 1.0) -- Energy Yellow
    else
        self.powerBar:SetStatusBarColor(0.85, 0.18, 0.18, 1.0) -- Rage Red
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

-- Key Attack & Cooldown Saturation Ramp: 0% saturation (greyscale) at 0% fill, ramping up to full color at 100%
local function getRampedSaturationColor(baseR, baseG, baseB, progress)
    local p = math.max(0.0, math.min(1.0, progress))
    local grey = 0.299 * baseR + 0.587 * baseG + 0.114 * baseB
    local r = grey + (baseR - grey) * p
    local g = grey + (baseG - grey) * p
    local b = grey + (baseB - grey) * p
    return r, g, b
end

function WildCat:UpdateBars()
    local formKey
    if self.isTestMode then
        local pf = self.previewForm and string.lower(self.previewForm)
        if pf == "cat" or pf == "bear" then
            formKey = pf
        else
            formKey = (self.currentForm == "BEAR") and "bear" or "cat"
        end
    elseif self.currentForm == "CAT" then
        formKey = "cat"
    elseif self.currentForm == "BEAR" then
        formKey = "bear"
    else
        -- Not in Cat or Bear form and not in test mode: ensure bars and frame stay hidden
        for i = 1, #self.barFrames do
            self.barFrames[i]:Hide()
        end
        if self:IsShown() then
            self:Hide()
        end
        return
    end

    local barList = WildCatDB.bars[formKey] or {}
    local hideUnlearned = (WildCatDB.hideUnlearned ~= false)
    local activeIndex = 0
    local now = GetTime()

    for _, barConfig in ipairs(barList) do
        if barConfig.enabled and (self.isTestMode or not hideUnlearned or self:IsAbilityUnlocked(barConfig)) then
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
                    if IsSafeNumber(duration) and IsSafeNumber(expirationTime) and expirationTime > now then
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
                    if IsSafeNumber(start) and IsSafeDuration(duration) and (start + duration) > now then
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
                    if IsSafeNumber(start) and IsSafeDuration(duration) and (start + duration) > now then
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
            if self:IsShown() then
                self:Hide()
            end
            return
        end

        if UnitExists("target") and UnitIsDead("target") then
            ClearDebuffsOnKeys(GetTargetKeys())
        end

        self:UpdateAlpha(false)
        self:UpdateComboPoints()
        self:UpdateLacerateDots()
        self:UpdatePowerBar()
        self:UpdateBars()
    end
end)

function WildCat:CheckFormChange(force)
    local newForm = self:GetCurrentForm()
    local formChanged = (newForm ~= self.currentForm)
    self.currentForm = newForm

    if not self.currentForm and not self.isTestMode then
        if self:IsShown() then
            self:Hide()
        end
        return
    end

    local wasHidden = not self:IsShown()
    if wasHidden then
        self:Show()
    end

    if formChanged or force or wasHidden then
        self:UpdateAlpha(true)
        self:UpdateLayout()
        self:UpdateComboPoints()
        self:UpdateLacerateDots()
        self:UpdatePowerBar()
        self:UpdateBars()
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

-- Safely register spell/talent/level events across client versions (avoiding unknown-event errors)
for _, optionalEvent in ipairs({
    "SPELLS_CHANGED",
    "PLAYER_LEVEL_UP",
    "LEARNED_SPELL_IN_SKILL_LINE",
    "LEARNED_SPELL_IN_TAB",
    "PLAYER_TALENT_UPDATE",
    "CHARACTER_POINTS_CHANGED",
    "ACTIVE_TALENT_GROUP_CHANGED",
    "TRAIT_CONFIG_UPDATED",
    "NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED",
    "PLAYER_FOCUS_CHANGED",
    "UNIT_POWER_FREQUENT",
}) do
    pcall(WildCat.RegisterEvent, WildCat, optionalEvent)
end

WildCat:SetScript("OnEvent", function(self, event, arg1, arg2, arg3, arg4, arg5)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        WildCatDB = deepMergeDefaults(WildCatDB or {}, DEFAULT_CONFIG)
        WildCatDB.isUnlocked = false
        self.isTestMode = false
        if not WildCatDB.frameHeight or WildCatDB.frameHeight > 250 then
            WildCatDB.frameHeight = 150
        end
        self:InitializeFrames()
        self:Hide()
        self:RefreshKnownSpells()
        self:CheckFormChange(true)

    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        self:RefreshKnownSpells()
        self:CheckFormChange(true)

    elseif event == "SPELLS_CHANGED"
        or event == "PLAYER_LEVEL_UP"
        or event == "LEARNED_SPELL_IN_SKILL_LINE"
        or event == "LEARNED_SPELL_IN_TAB"
        or event == "PLAYER_TALENT_UPDATE"
        or event == "CHARACTER_POINTS_CHANGED"
        or event == "ACTIVE_TALENT_GROUP_CHANGED"
        or event == "TRAIT_CONFIG_UPDATED" then
        local overrideLevel = (event == "PLAYER_LEVEL_UP") and tonumber(arg1) or nil
        local isTalentChange = (event == "SPELLS_CHANGED"
            or event == "PLAYER_TALENT_UPDATE"
            or event == "CHARACTER_POINTS_CHANGED"
            or event == "ACTIVE_TALENT_GROUP_CHANGED"
            or event == "TRAIT_CONFIG_UPDATED")
        self:RefreshKnownSpells(overrideLevel, isTalentChange)
        self:CheckFormChange(true)
        if self.RefreshConfigBarList then
            self:RefreshConfigBarList()
        end

    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        if self.currentForm or self.isTestMode then
            self:UpdateAlpha(false)
        elseif self:IsShown() then
            self:Hide()
        end
        if event == "PLAYER_REGEN_ENABLED" then
            if self.activeGlobalDebuffs then
                for k in pairs(self.activeGlobalDebuffs) do
                    local info = KNOWN_DEBUFFS[k]
                    if not info or info.resetOnLeaveCombat then
                        self.activeGlobalDebuffs[k] = nil
                    end
                end
            end
            if self.activeDebuffs then
                local now = GetTime()
                for guid, list in pairs(self.activeDebuffs) do
                    for k, d in pairs(list) do
                        if not d.expirationTime or d.expirationTime <= now then
                            list[k] = nil
                        end
                    end
                    if not next(list) then
                        self.activeDebuffs[guid] = nil
                    end
                end
            end
            if self.currentForm or self.isTestMode then
                self:UpdateBars()
            end
        end

    elseif event == "UPDATE_SHAPESHIFT_FORM" or event == "UPDATE_SHAPESHIFT_FORMS" then
        self:CheckFormChange()

    elseif event == "NAME_PLATE_UNIT_ADDED" and arg1 then
        local plate = nil
        if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
            local ok, p = pcall(C_NamePlate.GetNamePlateForUnit, arg1)
            if ok and p and IsSafeTableKey(p) then
                plate = p
            end
        end
        local newKey = AssignPlateKey(arg1, plate)
        -- If this newly appeared nameplate belongs to our current target, carry over any debuffs already tracked on it
        if newKey and UnitExists("target") and SafeUnitIsUnit("target", arg1) and self.activeDebuffs then
            local existingKeys = GetTargetKeys()
            if existingKeys then
                for _, k in ipairs(existingKeys) do
                    if k ~= newKey and self.activeDebuffs[k] then
                        if not self.activeDebuffs[newKey] then self.activeDebuffs[newKey] = {} end
                        for dKey, dVal in pairs(self.activeDebuffs[k]) do
                            if not self.activeDebuffs[newKey][dKey] then
                                self.activeDebuffs[newKey][dKey] = dVal
                            end
                        end
                    end
                end
            end
        end

    elseif event == "NAME_PLATE_UNIT_REMOVED" and arg1 then
        RemovePlateKey(arg1)

    elseif event == "PLAYER_FOCUS_CHANGED" then
        if self.activeDebuffs then
            self.activeDebuffs["focus"] = nil
        end

    elseif event == "PLAYER_TARGET_CHANGED" then
        if self.activeDebuffs then
            self.activeDebuffs["target"] = nil
        end
        if UnitExists("target") and UnitIsDead("target") then
            ClearDebuffsOnKeys(GetTargetKeys())
        end
        if self.currentForm or self.isTestMode then
            self:UpdateComboPoints()
            self:UpdateLacerateDots()
            self:UpdateBars()
        end

    elseif event == "UNIT_AURA" and arg1 == "target" then
        if self.currentForm or self.isTestMode then
            self:UpdateLacerateDots()
            self:UpdateBars()
        end

    elseif (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT") and arg1 == "player" then
        if self.currentForm or self.isTestMode then
            if IsSafeString(arg2) and arg2 == "COMBO_POINTS" then
                self:UpdateComboPoints()
            elseif not IsSafeString(arg2) or arg2 == "ENERGY" or arg2 == "RAGE" then
                self:UpdatePowerBar()
            end
        end

    elseif event == "UNIT_MAXPOWER" and arg1 == "player" then
        if self.currentForm or self.isTestMode then
            self:UpdatePowerBar()
        end

    elseif event == "SPELL_UPDATE_COOLDOWN" or event == "ACTIONBAR_UPDATE_COOLDOWN" then
        if self.currentForm or self.isTestMode then
            self:UpdateBars()
        end

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" and arg1 == "player" then
        local spellID, spellName
        -- Multi-argument scan for numeric spellID
        for _, arg in ipairs({ arg2, arg3, arg4, arg5 }) do
            if IsSafeNumber(arg) and arg > 0 then
                spellID = arg
                break
            end
        end
        -- Multi-argument scan for string spellName
        for _, arg in ipairs({ arg2, arg3, arg4 }) do
            if IsSafeString(arg) and arg ~= "" and not string.find(arg, "^Cast%-") then
                spellName = arg
                break
            end
        end

        -- Ensure spellName is resolved from spellID if not passed in event
        if not spellName and spellID then
            if C_Spell and C_Spell.GetSpellInfo then
                local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
                if ok and IsSafeTable(info) and IsSafeString(info.name) then
                    spellName = info.name
                end
            elseif GetSpellInfo then
                local ok, infoName = pcall(GetSpellInfo, spellID)
                if ok and IsSafeString(infoName) then
                    spellName = infoName
                end
            end
        end

        -- Record cast spell as known in case a custom spell wasn't exposed by spellbook APIs
        if spellID then
            self.castKnownSpellIDs[spellID] = true
        end
        if spellName and IsSafeString(spellName) then
            local okLow, low = pcall(string.lower, spellName)
            if okLow and low then
                self.castKnownSpellNames[low] = true
            end
        end

        local matchedEntry = nil
        if spellID and KNOWN_SPELL_IDS[spellID] then
            matchedEntry = KNOWN_SPELL_IDS[spellID]
        end

        if not matchedEntry and spellName and IsSafeString(spellName) then
            local ok, low = pcall(string.lower, spellName)
            if ok and low then
                matchedEntry = KNOWN_SPELL_NAMES[low]
            end
        end

        if matchedEntry then
            local now = GetTime()
            self.activeCooldowns[matchedEntry.name] = {
                start = now,
                duration = matchedEntry.duration,
            }
            if matchedEntry.id then
                spellIDCache[matchedEntry.name] = matchedEntry.id
            end
            if self.currentForm or self.isTestMode then
                self:UpdateBars()
            end
        end

        -- Check if this cast applies a debuff (global/AoE or target-specific)
        local debuffKey, debuffInfo = nil, nil
        if spellID then
            debuffKey, debuffInfo = GetCanonicalDebuffName(spellID)
        end
        if not debuffKey and spellName then
            debuffKey, debuffInfo = GetCanonicalDebuffName(spellName)
        end
        if debuffKey and debuffInfo then
            if spellID and debuffInfo.spellIDs then
                debuffInfo.spellIDs[spellID] = true
            end
            local now = GetTime()
            if debuffInfo.ignoreTarget then
                self.activeGlobalDebuffs[debuffKey] = {
                    start = now,
                    duration = debuffInfo.duration,
                    expirationTime = now + debuffInfo.duration,
                    count = 1,
                    icon = WildCat:GetSpellIcon(debuffInfo.name),
                }
                if self.currentForm or self.isTestMode then
                    self:UpdateBars()
                end
            else
                local targetKeys = GetTargetKeys()
                if targetKeys and not UnitIsDead("target") and UnitCanAttack("player", "target") then
                    local cur = nil
                    for _, k in ipairs(targetKeys) do
                        if self.activeDebuffs[k] and self.activeDebuffs[k][debuffKey] then
                            cur = self.activeDebuffs[k][debuffKey]
                            break
                        end
                    end
                    local count = 1
                    if debuffInfo.maxStacks and debuffInfo.maxStacks > 1 and cur and (cur.expirationTime > now) then
                        count = math.min(debuffInfo.maxStacks, cur.count + 1)
                    end
                    StoreDebuffOnKeys(targetKeys, debuffKey, {
                        start = now,
                        duration = debuffInfo.duration,
                        expirationTime = now + debuffInfo.duration,
                        count = count,
                        icon = WildCat:GetSpellIcon(debuffInfo.name),
                    })
                    if self.currentForm or self.isTestMode then
                        self:UpdateLacerateDots()
                        self:UpdateBars()
                    end
                end
            end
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
        self:UpdateLacerateDots()
        self:UpdatePowerBar()
        self:UpdateBars()
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat:|r Unlocked. Drag the frame to reposition. Type |cFFFFD100/wc lock|r when done.")
    else
        self.dragOverlay:Hide()
        self:CheckFormChange(true)
        if self.currentForm then
            self:UpdateAlpha(true)
        end
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF7D0AWildCat:|r Locked.")
    end
end

function WildCat:ToggleLock()
    self:SetUnlocked(not WildCatDB.isUnlocked)
end
