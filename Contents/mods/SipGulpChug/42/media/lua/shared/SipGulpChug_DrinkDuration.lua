-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

--[[
    Sip, Gulp, Chug: drink duration
    Vanilla gives ISDrinkFluidAction a fixed duration (460 ticks for water, 160 for a pop
    can, 232 per "eating loop" for drinks with calories), however much is drunk. This scales it
    with the volume instead, with a floor so the drinking animation still plays for a tiny sip.

    Timed-action time is in ticks: each frame adds GameTime:getMultiplier(), which at normal
    speed is (60 / fps) * 0.8, so 48 ticks per second. Moodle/pain/trait slowdowns are applied
    afterwards by ISBaseTimedAction:create(), the same as for vanilla's duration.

    Shared, so the client and the server compute the same duration in multiplayer.
]]

require "TimedActions/ISDrinkFluidAction"

local TICKS_PER_SECOND = 48
local DEFAULTS = { DrinkRate = 100, MinDrinkTime = 2 }

local function setting(name)
    local vars = SandboxVars and SandboxVars.SipGulpChug
    local v = vars and tonumber(vars[name])
    if not v or v <= 0 then v = DEFAULTS[name] end
    return v
end

local vanillaNew = ISDrinkFluidAction.new

---@diagnostic disable-next-line: duplicate-set-field
function ISDrinkFluidAction:new(character, item, percentage)
    local o = vanillaNew(self, character, item, percentage)

    local ml = o.fluidContainer:getAmount() * 1000 * (o.percentage or 1)
    local seconds = math.max(setting("MinDrinkTime"), ml / setting("DrinkRate"))
    o.maxTime = math.floor(seconds * TICKS_PER_SECOND + 0.5)

    return o
end
