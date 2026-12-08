-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

--[[
    Sip, Gulp, Chug: Taste
    A drink action for a token amount that lasts 3 drinking loops (232 ticks each, the per-loop
    time vanilla's ISDrinkFluidAction uses), about 14.5 seconds at normal speed. Lets players
    roleplay a drink without using up the container.

    Shared, so a multiplayer server rebuilds the same action (from its Type and its constructor
    arguments) and agrees on the duration.
]]

require "TimedActions/ISDrinkFluidAction"

local TASTE_LOOPS = 3
local TICKS_PER_LOOP = 232

-- Taken at load, so the client can redirect ISDrinkFluidAction.new to this class while vanilla
-- queues a drink (see SipGulpChug.lua) without this calling back into the redirect.
local drinkNew = ISDrinkFluidAction.new

SipGulpChugTasteAction = ISDrinkFluidAction:derive("SipGulpChugTasteAction")

function SipGulpChugTasteAction:getDuration()
    if self.character:isTimedActionInstant() then
        return 1
    end
    return TICKS_PER_LOOP * TASTE_LOOPS
end

function SipGulpChugTasteAction:new(character, item, percentage)
    local o = drinkNew(self, character, item, percentage)
    -- ISDrinkFluidAction.new (and the mod's volume-based timing) set maxTime; Taste uses its own.
    o.maxTime = o:getDuration()
    return o
end
