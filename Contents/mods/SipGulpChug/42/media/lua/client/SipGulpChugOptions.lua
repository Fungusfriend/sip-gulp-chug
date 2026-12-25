-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

--[[
    Sip, Gulp, Chug: per-player options (Options > Mods), saved on each player's machine
    in ModOptions.ini.

    The Sip and Gulp amounts and the Chug limit, in millilitres. Client only: the client turns
    an amount into the fraction ISDrinkFluidAction takes, and a multiplayer server uses that
    fraction as sent. Drinking time stays a sandbox option (SipGulpChug_DrinkDuration.lua),
    since the server works out the duration itself and can't read these.

    Reset to defaults puts all three back to their defaults on the page; like any other change
    there, it is only kept once the player applies it.
]]

SipGulpChug = SipGulpChug or {}

local OPTIONS_ID = "SipGulpChug"
local DEFAULTS = { SipAmount = 50, GulpAmount = 200, ChugMax = 1000 }
local MIN_ML, MAX_ML, STEP_ML = 10, 3000, 10

local sliders = {}

-- The Reset to defaults button. It moves the page's sliders, not the saved values, so the page's Apply saves the
-- defaults and Cancel drops them. Moving a slider also updates its number and turns Apply on. Sliders only exist
-- (option.element) while the page is built.
local function resetToDefaults()
    for id, slider in pairs(sliders) do
        if slider.element then slider.element:setCurrentValue(DEFAULTS[id]) end
    end
end

-- PZAPI.ModOptions is Build 42's own options API; without it, the amounts are the defaults.
-- The options page never shows a slider's tooltip (a vanilla bug), so the help is a description below the sliders: one
-- for all three, to keep the page short.
if PZAPI and PZAPI.ModOptions then
    local options = PZAPI.ModOptions:create(OPTIONS_ID, "UI_SipGulpChug_Options")
    for _, id in ipairs({ "SipAmount", "GulpAmount", "ChugMax" }) do
        sliders[id] = options:addSlider(id, "UI_SipGulpChug_" .. id, MIN_ML, MAX_ML, STEP_ML, DEFAULTS[id])
    end
    options:addDescription("UI_SipGulpChug_Help")
    options:addButton("ResetDefaults", "UI_SipGulpChug_ResetDefaults", "UI_SipGulpChug_ResetDefaults_tooltip",
        resetToDefaults)

    -- The game reads ModOptions.ini when it builds its Options screen. Read it again once every
    -- mod has registered its options, so saved values apply before that screen is opened.
    Events.OnGameStart.Add(function()
        pcall(PZAPI.ModOptions.load, PZAPI.ModOptions)
    end)
end

local function ml(id)
    local v = sliders[id] and tonumber(sliders[id]:getValue())
    if not v or v < 1 then return DEFAULTS[id] end
    return math.floor(v + 0.5)
end

-- The player's amounts in whole millilitres ({ sip, gulp, chugMax }). Without the options API, the defaults.
function SipGulpChug.amounts()
    return { sip = ml("SipAmount"), gulp = ml("GulpAmount"), chugMax = ml("ChugMax") }
end
