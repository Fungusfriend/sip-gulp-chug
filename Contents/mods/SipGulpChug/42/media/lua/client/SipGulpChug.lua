-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

--[[
    Sip, Gulp, Chug
    Replaces the vanilla Drink submenu (All / 1/2 / 1/4) with fixed-volume options:
      Chug - drink everything, up to the Chug limit (default 1000 ml)
      Gulp - drink a fixed amount (default 200 ml, the smallest amount auto-drink takes)
      Sip  - drink a fixed amount (default 50 ml)
      Taste - always listed last: 10 ml over a long drink (3 drinking loops), for roleplay.
              Its action, SipGulpChugTasteAction, is in shared so a server agrees on the time.
    Amounts are sandbox options (SandboxVars.SipGulpChug). Each tooltip shows the millilitres
    drunk, with "(all of it)" when the option empties the container.

    The vanilla menu builder still decides whether drinking is allowed at all (sealed,
    too full to eat, container too big, ...). We only rebuild its submenu afterwards.
]]

require "ISUI/ISInventoryPaneContextMenu"
require "TimedActions/SipGulpChugTasteAction"

SipGulpChug = SipGulpChug or {}

local DEFAULTS = { SipAmount = 50, GulpAmount = 200, ChugMax = 1000 }

-- Millilitres a Taste drinks.
local TASTE_ML = 10

local function setting(name)
    local vars = SandboxVars and SandboxVars.SipGulpChug
    local v = vars and tonumber(vars[name])
    if not v or v <= 0 then v = DEFAULTS[name] end
    v = math.floor(v)
    return v
end

-- Fluid amounts are stored in litres as floats; work in whole millilitres.
local function toMl(litres)
    return math.floor(litres * 1000 + 0.5)
end

-- ISDrinkFluidAction takes the fraction of the *current* contents to drink.
-- Less than 0.5 ml left rounds to 0 ml: drink the trace.
local function fractionFor(ml, amountMl)
    if amountMl <= 0 then return 1 end
    return math.min(1, ml / amountMl)
end

local function addTooltip(option, text)
    local tooltip = ISInventoryPaneContextMenu.addToolTip()
    tooltip.description = text
    option.toolTip = tooltip
end

-- Run fn while ISDrinkFluidAction:new builds a Taste action (SipGulpChugTasteAction, in shared)
-- instead, so vanilla's onDrinkFluid queues a Taste with all its usual preparation
-- (moving the container to the inventory, opening recipe, masks).
local function asTaste(fn, ...)
    local drinkNew = ISDrinkFluidAction.new
    ---@diagnostic disable-next-line: duplicate-set-field
    ISDrinkFluidAction.new = function(_, character, item, percentage)
        return SipGulpChugTasteAction:new(character, item, percentage)
    end
    local ok, err = pcall(fn, ...)
    ISDrinkFluidAction.new = drinkNew
    if not ok then error(err) end
end

-- Option callback for Taste: same arguments as ISInventoryPaneContextMenu.onDrinkFluid.
function SipGulpChug.onTaste(fluidContainer, percent, playerObj, openingRecipe, item)
    asTaste(ISInventoryPaneContextMenu.onDrinkFluid, fluidContainer, percent, playerObj, openingRecipe, item)
end

function SipGulpChug.buildSubMenu(subMenu, fluidContainer, playerObj, openingRecipe, item)
    local amountMl = toMl(fluidContainer:getFluidContainer():getAmount())
    local sipMl = setting("SipAmount")
    local gulpMl = setting("GulpAmount")
    local chugMax = setting("ChugMax")

    subMenu:clear()

    -- note: optional extra tooltip line (translation key).
    local function add(key, ml, onSelect, note)
        local option = subMenu:addOption(getText(key), fluidContainer, onSelect or ISInventoryPaneContextMenu.onDrinkFluid,
            fractionFor(ml, amountMl), playerObj, openingRecipe, item)
        local tooltipKey = ml >= amountMl and "Tooltip_SipGulpChug_DrinksAll" or "Tooltip_SipGulpChug_Drinks"
        local text = getText(tooltipKey, tostring(math.min(ml, amountMl)))
        if note then text = text .. " <LINE> " .. getText(note) end
        addTooltip(option, text)
    end

    -- Chug: always listed; drinks everything, or as much as the Chug limit allows.
    local chugMl = math.min(amountMl, chugMax)
    add("ContextMenu_SipGulpChug_Chug", chugMl)

    -- Gulp and Sip only appear when they drink less than the option above them;
    -- otherwise they would just be another name for it.
    local largestMl = chugMl
    if gulpMl < largestMl then
        add("ContextMenu_SipGulpChug_Gulp", gulpMl)
        largestMl = gulpMl
    end
    if sipMl < largestMl then
        add("ContextMenu_SipGulpChug_Sip", sipMl)
    end

    -- Taste: always listed, last. A token amount over a long drink, for roleplay.
    -- The note tells players the long drink is intended.
    add("ContextMenu_SipGulpChug_Taste", TASTE_ML, SipGulpChug.onTaste, "Tooltip_SipGulpChug_TasteNote")
end

local vanillaDoDrinkFluidMenu = ISInventoryPaneContextMenu.doDrinkFluidMenu

---@diagnostic disable-next-line: duplicate-set-field
ISInventoryPaneContextMenu.doDrinkFluidMenu = function(playerObj, fluidContainer, context)
    local firstNew = context.numOptions
    local result = vanillaDoDrinkFluidMenu(playerObj, fluidContainer, context)

    -- Vanilla adds exactly one top-level option ("Drink"/custom name) and, when drinking
    -- is allowed, hangs the All / Half / Quarter submenu off it.
    local drinkOption = context.options[firstNew]
    if not drinkOption or not drinkOption.subOption then return result end
    local subMenu = context:getSubMenu(drinkOption.subOption)
    if not subMenu or subMenu.numOptions <= 1 then return result end

    -- Reuse the arguments vanilla passed to onDrinkFluid, so the opening recipe and
    -- real item are handled exactly as vanilla decided.
    local allOption = subMenu.options[1]
    SipGulpChug.buildSubMenu(subMenu, fluidContainer, playerObj, allOption.param3, allOption.param4)
    return result
end
