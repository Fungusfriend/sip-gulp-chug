-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

--[[
    Sip, Gulp, Chug: per-player options (Options > Mods), saved on each player's machine
    in ModOptions.ini.

    The Sip, Gulp and Chug limits (SipMax, GulpMax, ChugMax): the most each option drinks, in
    millilitres. Client only: the client turns an amount into the fraction ISDrinkFluidAction
    takes, and a multiplayer server uses that fraction as sent. Drinking time stays a sandbox option (SipGulpChug_DrinkDuration.lua),
    since the server works out the duration itself and can't read these.
]]

SipGulpChug = SipGulpChug or {}

local OPTIONS_ID = "SipGulpChug"
local DEFAULTS = { SipMax = 50, GulpMax = 200, ChugMax = 1000 }
local MIN_ML, MAX_ML, STEP_ML = 10, 3000, 10

local sliders = {}

-- PZAPI.ModOptions is Build 42's own options API; without it, the limits are the defaults.
if PZAPI and PZAPI.ModOptions then
    local options = PZAPI.ModOptions:create(OPTIONS_ID, "UI_SipGulpChug_Options")
    for _, id in ipairs({ "SipMax", "GulpMax", "ChugMax" }) do
        sliders[id] = options:addSlider(id, "UI_SipGulpChug_" .. id, MIN_ML, MAX_ML, STEP_ML, DEFAULTS[id],
            "UI_SipGulpChug_" .. id .. "_tooltip")
    end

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

-- The player's limits in whole millilitres ({ sipMax, gulpMax, chugMax }). Without the options API, the defaults.
function SipGulpChug.limits()
    return { sipMax = ml("SipMax"), gulpMax = ml("GulpMax"), chugMax = ml("ChugMax") }
end
