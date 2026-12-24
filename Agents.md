# WildCat — Agent & Developer Guide

## Overview
**WildCat** is a Feral Druid resource, combo point, DoT, debuff, and cooldown bar tracker addon for **World of Warcraft: Forever** (`## Interface: 16001`).

## Repository Layout
- `WildCat.toc` — Addon manifest (`Interface: 16001`, SavedVariables: `WildCatDB`, loads `WildCat.lua` then `Config.lua`).
- `WildCat.lua` — Core addon frame, form detection, spellbook/talent unlock detection, secret-safe cooldown & debuff tracking engine, combo points, power bar, bar pool, event handling, and `OnUpdate` ticker (~30 FPS).
- `Config.lua` — Standalone `/wc` / `/wildcat` settings window, Blizzard Settings panel integration, bar enable/disable/reorder/recolor controls, tooltips, and `/wc debug`.
- `Textures/` — Custom `.tga` textures (`bar_fill.tga`, `bar_bg.tga`, `circle_fill.tga`, `circle_border.tga`, `circle_glow.tga`).
- `.pkgmeta` — CurseForge automatic packaging config (`package-as: WildCat`, excludes `Agents.md`).
- `README.md` — User-facing feature overview, installation instructions, and slash commands.

## Target Client Constraints (WoW Forever / Interface 16001)
WoW Forever runs on a modern Blizzard client architecture (Patch 12.0 / Midnight-style security sandbox) paired with Classic+ Druid spells and talent trees:
- **Secret Values & Taint:** In combat/instances, APIs such as `UnitGUID("target")`, `C_UnitAuras`, `GetSpellCooldown`, and `aura.sourceUnit` may return protected *secret values* or *secret tables*. Always guard reads using `IsSafeNumber`, `IsSafeDuration`, `IsSafeString`, `IsSafeTable`, `IsSafeTableKey`, `IsSafeTrue`, and `IsPlayerOrNilSource` before indexing, comparing, or doing arithmetic.
- **No `COMBAT_LOG_EVENT_UNFILTERED`:** Forbidden/tainted in this client; do not register it. Use `UNIT_SPELLCAST_SUCCEEDED` for taint-proof cast tracking instead.
- **Modern vs. Legacy APIs:** Prefer `C_Spell`, `C_SpellBook`, `C_UnitAuras`, `C_NamePlate`, and `Settings.RegisterCanvasLayoutCategory`, with `pcall`-guarded fallbacks to legacy Classic APIs. Wrap client-dependent event registrations (e.g., `LEARNED_SPELL_IN_SKILL_LINE`, `LEARNED_SPELL_IN_TAB`, `PLAYER_TALENT_UPDATE`, `TRAIT_CONFIG_UPDATED`, `NAME_PLATE_UNIT_ADDED`) in `pcall`.

## Core Behavior & Design Rules

### Form-Aware Display
- Displays **only** in **Cat Form** or **Bear / Dire Bear Form** (or while unlocked via `/wc unlock` test mode).
- Hidden on creation, on login/reload, after `/wc lock`, and whenever in humanoid/caster, Travel, Aquatic, Flight, or Moonkin form.
- Guards `GetNumShapeshiftForms() == 0` so fresh Druids without Bear/Cat Form never see bars.

### Combo Points & Power Bar
- **Cat Form:** 5-circle symmetrical display (`..o..`: two small circles on each side of a larger center finisher circle) filling outside-in: Far Left (1), Far Right (2), 2nd Left (3), 2nd Right (4), Center Finisher (5, crimson-gold pulse), above a yellow **Energy** bar.
- **Bear / Dire Bear Form:** Displays 5 grey segmented Lacerate rectangles (total width matching the Rage bar, ~half its height, separated by 2px dark gaps) above the crimson **Rage** bar that turn red from left to right with each `Lacerate` stack (1–5) on the target (hidden automatically when `Lacerate` is not unlocked and `hideUnlearned` is enabled). Power bar values (`UnitPower`/`UnitPowerMax`) are passed directly to `StatusBar:SetValue` / `FontString:SetFormattedText` via `pcall` so WoW 12.0/16001 secret power numbers update natively on the C side.

### Tracked Bars & Categories
- **DoTs (Red, counts down from target duration):**
  - Cat: `Rake` (9s, lv 24), `Rip` (12s, lv 20), `Pounce` (18s, lv 36)
  - Bear: `Lacerate` (15s, up to `x5` stacks, Feral talent min lv 25)
- **Key Attacks (Orange, counts UP from 0% greyscale to 100% saturated when ready):**
  - Bear: `Primal Bite` (6s CD, spell ID `1322601`, Feral capstone talent min lv 40)
- **Buff Cooldowns (Cyan, counts UP until ready):**
  - Cat: `Shifting Power` (8s CD, spell ID `1322605`, Feral capstone talent min lv 40)
- **Debuffs (Blue, counts down):**
  - Cat: `Faerie Fire` / `Faerie Fire (Feral)` (40s, lv 18; canonical key `"faerie fire"`)
  - Bear: `Demoralizing Roar` (30s, lv 10; `ignoreTarget = true`, `resetOnLeaveCombat = true` — tracked as a combat-wide AoE countdown from last cast, ignoring target changes and resetting to `0` on `PLAYER_REGEN_ENABLED`)
- **Other Cooldowns (Indigo, disabled by default):**
  - Cat: `Dash` (lv 26), `Feral Charge (Cat)` (talent, min lv 20), `Cower` (lv 28)
  - Bear: `Bash` (lv 14), `Challenging Roar` (lv 28), `Feral Charge (Bear)` (talent, min lv 20), `Enrage` (lv 12), `Frenzied Regeneration` (lv 36), `Growl` (lv 10)

### Per-Mob Target Debuff Memory
Target-specific debuffs (`Rake`, `Rip`, `Pounce`, `Faerie Fire`, `Lacerate`) survive tab-targeting via multi-tier keys in `GetTargetKeys()`:
1. `UnitGUID("target")` when readable (non-secret).
2. Persistent NamePlate identity (`np:<seq>`) via `C_NamePlate.GetNamePlateForUnit("target")`, `NAME_PLATE_UNIT_ADDED`, and `NAME_PLATE_UNIT_REMOVED` (cleans up on nameplate removal to prevent stale carryover on recycled plates).
3. `boss1`–`boss5` and `focus` unit tokens via safe `UnitIsUnit`.
4. Fallback `"target"` key (cleared on `PLAYER_TARGET_CHANGED`) only when no persistent identifier is available.

### Automatic Unlock Filtering
- Enabled by default (`WildCatDB.hideUnlearned = true`, configurable in `/wc`; bypassed in `/wc unlock` test mode).
- `WildCat:RefreshKnownSpells()` scans the spellbook (`C_SpellBook` excluding `FutureSpell`, with legacy `GetNumSpellTabs` fallback), checks `IsSpellKnown`/`IsPlayerSpell`, scans classic talent ranks (`GetTalentInfo`), and falls back to WoW Forever unlock levels in `ABILITY_UNLOCK_DATA` if spellbook data is unavailable.

## Development & Release Workflow
- **Syntax Check:** `luac -p WildCat.lua Config.lua`
- **Local WoW Install Path:** `/var/home/Eremite/.local/share/Steam/steamapps/compatdata/3357858172/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/WildCat/`
- **CurseForge Releases:** Push a version tag (`vX.Y.Z` for Release, `vX.Y.Z-beta` for Beta, `vX.Y.Z-alpha` for Alpha) to `git@github.com:Erumite/WildCat.git` to trigger CurseForge Automatic Packaging via webhook.
