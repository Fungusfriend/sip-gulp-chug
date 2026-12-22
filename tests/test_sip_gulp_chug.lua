-- Copyright (C) 2026 Fungusfriend
-- SPDX-License-Identifier: GPL-3.0-or-later

-- Offline tests for Sip, Gulp, Chug: LuaJIT with stubs for the game API. Run tests/run-tests.ps1.
-- The stubs copy what the vanilla code the mod relies on does (ISContextMenu, ISBaseTimedAction,
-- ISDrinkFluidAction:new, ISInventoryPaneContextMenu.doDrinkFluidMenu / onDrinkFluid, checked against build
-- 26486631's Lua). They show what the mod does with what the game returns, not that the game returns it:
-- TESTING.md still covers that.
local root = arg[1]
local repo = (arg[0]:gsub("\\", "/"):match("^(.*)/tests/[^/]+$")) or "."
package.path = root .. "/client/?.lua;" .. root .. "/shared/?.lua;" .. package.path

local count, fails = 0, 0
local function check(name, ok)
    count = count + 1
    if ok then print("ok   " .. name) else fails = fails + 1; print("FAIL " .. name) end
end
local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-9 end

-- Stubs ---------------------------------------------------------------------
SandboxVars = {}
-- Translated text: the key, then any arguments, so checks can see both.
local usedKeys = {}
getText = function(key, ...)
    usedKeys[key] = true
    local args = { ... }
    if #args == 0 then return key end
    return key .. "|" .. table.concat(args, "|")
end
instanceof = function(o, cls) return o and o.class == cls end

-- Events: handlers by event name.
local handlers = {}
Events = setmetatable({}, { __index = function(t, name)
    local e = { Add = function(fn) handlers[name] = fn end }
    rawset(t, name, e)
    return e
end })

-- PZAPI.ModOptions: each control keeps its value; the screen's texts are recorded so they can be checked.
-- page lists what the options page shows, in order.
local controls, optionTexts, modOptionsLoads, page, resetButton = {}, {}, 0, {}, {}
PZAPI = { ModOptions = {
    create = function(_, id, name)
        optionTexts[#optionTexts + 1] = name
        local o = { id = id }
        function o:addSlider(cid, label, min, max, step, default, tooltip)
            optionTexts[#optionTexts + 1] = label
            page[#page + 1] = cid
            local c = { value = default, min = min, max = max, step = step, default = default, tooltip = tooltip }
            function c:getValue() return self.value end
            controls[cid] = c
            return c
        end
        function o:addDescription(text)
            optionTexts[#optionTexts + 1] = text
            page[#page + 1] = text
        end
        function o:addButton(cid, label, tooltip, onclick)
            optionTexts[#optionTexts + 1] = label
            optionTexts[#optionTexts + 1] = tooltip
            page[#page + 1] = cid
            resetButton = { onclick = onclick }
        end
        return o
    end,
    load = function() modOptionsLoads = modOptionsLoads + 1 end,
} }

-- ISContextMenu: options[1..numOptions-1], submenus found by subOption.
local subMenus = {}
local Menu = {}
Menu.__index = Menu
local function newMenu()
    local m = setmetatable({ options = {}, numOptions = 1 }, Menu)
    subMenus[#subMenus + 1] = m
    m.subOptionNums = #subMenus
    return m
end
function Menu:addOption(name, target, onSelect, p1, p2, p3, p4)
    local o = { name = name, target = target, onSelect = onSelect, param1 = p1, param2 = p2, param3 = p3, param4 = p4 }
    self.options[self.numOptions] = o
    self.numOptions = self.numOptions + 1
    return o
end
function Menu:addSubMenu(option, menu) option.subOption = menu.subOptionNums end
function Menu:getSubMenu(num) return subMenus[num] end
function Menu:clear() self.options = {}; self.numOptions = 1 end

-- ISBaseTimedAction: derive and new as vanilla does them.
ISBaseTimedAction = { Type = "ISBaseTimedAction" }
ISBaseTimedAction.__index = ISBaseTimedAction
function ISBaseTimedAction:derive(type)
    local o = {}
    setmetatable(o, self)
    self.__index = self
    o.Type = type
    return o
end
function ISBaseTimedAction:new(character)
    local o = {}
    setmetatable(o, self)
    self.__index = self
    o.character = character
    return o
end

-- ISDrinkFluidAction:new, cut down: the fields the mod reads, and vanilla's fixed duration (232 ticks per loop).
package.preload["TimedActions/ISDrinkFluidAction"] = function()
    ISDrinkFluidAction = ISBaseTimedAction:derive("ISDrinkFluidAction")
    function ISDrinkFluidAction:new(character, item, percentage)
        local o = ISBaseTimedAction.new(self, character)
        o.item = item
        o.fluidContainer = item:getFluidContainer()
        o.percentage = percentage
        if not o.percentage then o.percentage = 1 end
        o.maxTime = 232
        return o
    end
    return true
end

-- Vanilla's drink menu: a top-level Drink option and, when drinking is allowed, an All / 1/2 / 1/4 submenu
-- calling onDrinkFluid(fluidContainer, percent, playerObj, openingRecipe, item).
local queued = {}
local vanillaMenu = { allowed = true, options = 3 }
package.preload["ISUI/ISInventoryPaneContextMenu"] = function()
    ISInventoryPaneContextMenu = {}
    ISInventoryPaneContextMenu.addToolTip = function() return {} end
    ISInventoryPaneContextMenu.onDrinkFluid = function(item, percent, playerObj, openingRecipe, realItem)
        if vanillaMenu.failDrink then error("vanilla broke") end
        queued[#queued + 1] = ISDrinkFluidAction:new(playerObj, item, percent)
    end
    ISInventoryPaneContextMenu.doDrinkFluidMenu = function(playerObj, fluidContainer, context)
        local option = context:addOption("ContextMenu_Drink", fluidContainer, nil)
        if not vanillaMenu.allowed then return end
        local sub = newMenu()
        context:addSubMenu(option, sub)
        local percents = { 1, 0.5, 0.25 }
        for i = 1, vanillaMenu.options do
            sub:addOption("Vanilla " .. i, fluidContainer, ISInventoryPaneContextMenu.onDrinkFluid, percents[i],
                playerObj, vanillaMenu.recipe, vanillaMenu.realItem)
        end
    end
    return true
end

local player = { name = "player", instant = false }
function player:isTimedActionInstant() return self.instant end

-- An item holding `ml` millilitres (stored in litres, as the game does).
local function container(ml)
    local fc = { amount = ml / 1000 }
    function fc:getAmount() return self.amount end
    local item = { class = "InventoryItem" }
    function item:getFluidContainer() return fc end
    return item
end

-- Load, in the game's order: shared before client, each folder sorted by path.
require "SipGulpChug_DrinkDuration"
require "TimedActions/SipGulpChugTasteAction"
require "SipGulpChug"

-- Sets the amount sliders (nil: its default).
local function setAmounts(amounts)
    amounts = amounts or {}
    for id, c in pairs(controls) do
        if amounts[id] ~= nil then c.value = amounts[id] else c.value = c.default end
    end
end

-- Builds the Drink menu for a container and returns the rebuilt submenu (nil if there is none).
local function drinkMenu(ml, amounts)
    setAmounts(amounts)
    local context = newMenu()
    context:addOption("Something before", nil, nil)
    local item = container(ml)
    ISInventoryPaneContextMenu.doDrinkFluidMenu(player, item, context)
    local drink = context.options[2]
    return drink.subOption and context:getSubMenu(drink.subOption), item
end
local function names(menu)
    local t = {}
    for i = 1, menu.numOptions - 1 do t[i] = menu.options[i].name end
    return table.concat(t, ",")
end
local function tip(option) return option.toolTip and option.toolTip.description end

-- Drink duration ------------------------------------------------------------
-- 48 ticks a second; default 100 ml/s, at least 2 s.
SandboxVars = {}
local a = ISDrinkFluidAction:new(player, container(500), 1)
check("duration: 500 ml at 100 ml/s is 5 s = 240 ticks", a.maxTime == 240)
a = ISDrinkFluidAction:new(player, container(500), 0.5)
check("duration: half of 500 ml is 120 ticks", a.maxTime == 120)
a = ISDrinkFluidAction:new(player, container(500), 0.1)
check("duration: 50 ml is under the 2 s floor: 96 ticks", a.maxTime == 96)
a = ISDrinkFluidAction:new(player, container(500), nil)
check("duration: no percentage drinks it all (240)", a.maxTime == 240)
a = ISDrinkFluidAction:new(player, container(333), 1)
check("duration: rounds to the nearest tick (3.33 s = 159.84 -> 160)", a.maxTime == 160)
SandboxVars = { SipGulpChug = { DrinkRate = 50, MinDrinkTime = 1 } }
a = ISDrinkFluidAction:new(player, container(500), 1)
check("duration: DrinkRate 50 doubles it (480)", a.maxTime == 480)
a = ISDrinkFluidAction:new(player, container(20), 1)
check("duration: MinDrinkTime 1 s floor (48)", a.maxTime == 48)
SandboxVars = { SipGulpChug = { DrinkRate = 0, MinDrinkTime = -1 } }
a = ISDrinkFluidAction:new(player, container(500), 1)
check("duration: DrinkRate 0 falls back to 100 ml/s", a.maxTime == 240)
a = ISDrinkFluidAction:new(player, container(10), 1)
check("duration: negative MinDrinkTime falls back to 2 s", a.maxTime == 96)
SandboxVars = { SipGulpChug = { DrinkRate = "fast" } }
a = ISDrinkFluidAction:new(player, container(500), 1)
check("duration: non-numeric DrinkRate falls back", a.maxTime == 240)
SandboxVars = nil
a = ISDrinkFluidAction:new(player, container(500), 1)
check("duration: no SandboxVars at all uses defaults", a.maxTime == 240)
SandboxVars = {}
a = ISDrinkFluidAction:new(player, container(0), 1)
check("duration: empty container still takes the floor", a.maxTime == 96)

-- Taste action --------------------------------------------------------------
a = SipGulpChugTasteAction:new(player, container(500), 0.02)
check("taste: 3 loops of 232 ticks (696), not volume-based", a.maxTime == 696)
check("taste: Type is its class name (server rebuilds it)", a.Type == "SipGulpChugTasteAction")
check("taste: is a drink action", getmetatable(SipGulpChugTasteAction) == ISDrinkFluidAction)
check("taste: keeps the percentage", a.percentage == 0.02)
player.instant = true
a = SipGulpChugTasteAction:new(player, container(500), 0.02)
check("taste: instant timed actions take 1 tick", a.maxTime == 1)
player.instant = false

-- Drink menu ----------------------------------------------------------------
local menu = drinkMenu(1000)
check("1000 ml: Chug, Gulp, Sip, Taste", names(menu) ==
    "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Gulp,ContextMenu_SipGulpChug_Sip,ContextMenu_SipGulpChug_Taste")
check("1000 ml: Chug drinks it all", menu.options[1].param1 == 1)
check("1000 ml: Gulp drinks 0.2", near(menu.options[2].param1, 0.2))
check("1000 ml: Sip drinks 0.05", near(menu.options[3].param1, 0.05))
check("1000 ml: Taste drinks 0.01", near(menu.options[4].param1, 0.01))
check("1000 ml: Chug tooltip says all of it", tip(menu.options[1]) == "Tooltip_SipGulpChug_DrinksAll|1000")
check("1000 ml: Gulp tooltip", tip(menu.options[2]) == "Tooltip_SipGulpChug_Drinks|200")
check("1000 ml: Sip tooltip", tip(menu.options[3]) == "Tooltip_SipGulpChug_Drinks|50")
check("1000 ml: Taste tooltip has its note",
    tip(menu.options[4]) == "Tooltip_SipGulpChug_Drinks|10 <LINE> Tooltip_SipGulpChug_TasteNote")
check("1000 ml: Chug/Gulp/Sip call vanilla's onDrinkFluid",
    menu.options[1].onSelect == ISInventoryPaneContextMenu.onDrinkFluid
    and menu.options[3].onSelect == ISInventoryPaneContextMenu.onDrinkFluid)
check("1000 ml: Taste calls onTaste", menu.options[4].onSelect == SipGulpChug.onTaste)

menu = drinkMenu(2000)
check("2000 ml: Chug stops at the 1000 ml limit (0.5)", near(menu.options[1].param1, 0.5))
check("2000 ml: Chug tooltip isn't 'all of it'", tip(menu.options[1]) == "Tooltip_SipGulpChug_Drinks|1000")
check("2000 ml: Gulp 0.1", near(menu.options[2].param1, 0.1))

menu = drinkMenu(150)
check("150 ml: Gulp hidden (not less than Chug)", names(menu) ==
    "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Sip,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(200)
check("200 ml: Gulp equal to Chug is hidden", names(menu) ==
    "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Sip,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(50)
check("50 ml: Sip equal to Chug is hidden", names(menu) == "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(40)
check("40 ml: only Chug and Taste", names(menu) == "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(5)
check("5 ml: Taste drinks it all", menu.options[2].param1 == 1)
check("5 ml: Taste tooltip says 5 ml, all of it",
    tip(menu.options[2]) == "Tooltip_SipGulpChug_DrinksAll|5 <LINE> Tooltip_SipGulpChug_TasteNote")
menu = drinkMenu(333.3)
check("333.3 ml: works in whole ml (Chug tooltip 333)", tip(menu.options[1]) == "Tooltip_SipGulpChug_DrinksAll|333")
check("333.3 ml: Gulp is 200/333", near(menu.options[2].param1, 200 / 333))
menu = drinkMenu(0.2)
check("a trace (0.2 ml) rounds to 0: every option drinks it all",
    menu.options[1].param1 == 1 and menu.options[2].param1 == 1)

-- Mod options ---------------------------------------------------------------
check("options: three sliders registered", controls.SipAmount ~= nil and controls.GulpAmount ~= nil
    and controls.ChugMax ~= nil)
check("options: slider defaults 50, 200, 1000", controls.SipAmount.default == 50 and controls.GulpAmount.default == 200
    and controls.ChugMax.default == 1000)
local slidersOk = true
for _, c in pairs(controls) do
    slidersOk = slidersOk and c.min == 10 and c.max == 3000 and c.step == 10 and c.default % c.step == 0
end
check("options: sliders run 10 to 3000 ml in steps of 10, defaults on a step", slidersOk)
check("options: saved values reloaded at game start", modOptionsLoads == 0 and handlers.OnGameStart ~= nil)
handlers.OnGameStart()
check("options: OnGameStart reads ModOptions.ini", modOptionsLoads == 1)
check("options page: help under each slider, then the reset button", table.concat(page, ",") ==
    "SipAmount,UI_SipGulpChug_SipAmount_help,GulpAmount,UI_SipGulpChug_GulpAmount_help,"
    .. "ChugMax,UI_SipGulpChug_ChugMax_help,ResetDefaults")
check("sliders: no tooltip, which the game never shows", controls.SipAmount.tooltip == nil
    and controls.GulpAmount.tooltip == nil and controls.ChugMax.tooltip == nil)

-- Reset to defaults. The page's sliders (option.element) as ISSliderPanel: moving one without its ignore flag tells
-- the page something changed, which updates its number and turns Apply on.
check("reset with the page not built: no error", pcall(resetButton.onclick, nil, {}))
local pageChanges = 0
for _, c in pairs(controls) do
    c.value = 770
    c.element = { currentValue = 770, setCurrentValue = function(self, v, ignoreOnChange)
        self.currentValue = v
        if not ignoreOnChange then pageChanges = pageChanges + 1 end
    end }
end
resetButton.onclick(nil, {}) -- ISButton calls onclick(target, button, ...); the mod sets no target
check("reset: every slider back to its default", controls.SipAmount.element.currentValue == 50
    and controls.GulpAmount.element.currentValue == 200 and controls.ChugMax.element.currentValue == 1000)
check("reset: the page is told about each slider, so Apply turns on", pageChanges == 3)
check("reset: saved values unchanged until applied", controls.SipAmount.value == 770
    and controls.GulpAmount.value == 770 and controls.ChugMax.value == 770)
for _, c in pairs(controls) do c.value, c.element = c.default, nil end

-- Player amounts.
menu = drinkMenu(1000, { SipAmount = 100, GulpAmount = 300, ChugMax = 500 })
check("custom: Chug 500 of 1000", near(menu.options[1].param1, 0.5))
check("custom: Gulp 300", near(menu.options[2].param1, 0.3))
check("custom: Sip 100", near(menu.options[3].param1, 0.1))
menu = drinkMenu(1000, { GulpAmount = 200, ChugMax = 100 })
check("Gulp over the Chug limit is hidden", names(menu) ==
    "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Sip,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(1000, { SipAmount = 300 })
check("Sip over Gulp is hidden", names(menu) ==
    "ContextMenu_SipGulpChug_Chug,ContextMenu_SipGulpChug_Gulp,ContextMenu_SipGulpChug_Taste")
menu = drinkMenu(1000, { SipAmount = 0, GulpAmount = -5, ChugMax = "x" })
check("bad amounts fall back to the defaults", tip(menu.options[1]) == "Tooltip_SipGulpChug_DrinksAll|1000"
    and tip(menu.options[2]) == "Tooltip_SipGulpChug_Drinks|200" and tip(menu.options[3]) == "Tooltip_SipGulpChug_Drinks|50")
menu = drinkMenu(1000, { SipAmount = 75.7 })
check("fractional amounts are rounded (75.7 -> 76)", tip(menu.options[3]) == "Tooltip_SipGulpChug_Drinks|76")

-- What vanilla decided is kept.
vanillaMenu.recipe, vanillaMenu.realItem = "openRecipe", "realItem"
local item
menu, item = drinkMenu(1000)
check("opening recipe and real item kept on every option",
    menu.options[1].param3 == "openRecipe" and menu.options[1].param4 == "realItem"
    and menu.options[4].param3 == "openRecipe" and menu.options[4].param4 == "realItem")
check("player and container kept", menu.options[2].param2 == player and menu.options[2].target == item)
vanillaMenu.recipe, vanillaMenu.realItem = nil, nil

vanillaMenu.options = 1
menu = drinkMenu(1000)
check("vanilla's one-option submenu (All only) is rebuilt too", menu.numOptions == 5)
vanillaMenu.options = 0
menu = drinkMenu(1000)
check("an empty submenu is left alone", menu.numOptions == 1)
vanillaMenu.options = 3
vanillaMenu.allowed = false
menu = drinkMenu(1000)
check("no submenu (drinking not allowed): nothing added", menu == nil)
vanillaMenu.allowed = true

-- Taste callback ------------------------------------------------------------
local drinkNew = ISDrinkFluidAction.new
queued = {}
local c = container(500)
SipGulpChug.onTaste(c, 0.02, player, nil, nil)
check("onTaste queues a Taste action", #queued == 1 and queued[1].Type == "SipGulpChugTasteAction")
check("onTaste: Taste's duration", queued[1].maxTime == 696)
check("onTaste: percentage passed through", queued[1].percentage == 0.02)
check("onTaste restores ISDrinkFluidAction.new", ISDrinkFluidAction.new == drinkNew)
queued = {}
ISInventoryPaneContextMenu.onDrinkFluid(c, 0.5, player)
check("a later ordinary drink is a normal drink action", queued[1].Type == "ISDrinkFluidAction")
vanillaMenu.failDrink = true
local ok, err = pcall(SipGulpChug.onTaste, c, 0.02, player, nil, nil)
vanillaMenu.failDrink = false
check("onTaste passes an error on", not ok and tostring(err):find("vanilla broke") ~= nil)
check("onTaste restores ISDrinkFluidAction.new after an error", ISDrinkFluidAction.new == drinkNew)

-- Without PZAPI.ModOptions the amounts are the defaults.
local savedPZAPI, savedAmounts = PZAPI, SipGulpChug.amounts
PZAPI = nil
dofile(root .. "/client/SipGulpChugOptions.lua")
local fallback = SipGulpChug.amounts()
check("without PZAPI: amounts are the defaults", fallback.sip == 50 and fallback.gulp == 200 and fallback.chugMax == 1000)
PZAPI, SipGulpChug.amounts = savedPZAPI, savedAmounts

-- Mod files -----------------------------------------------------------------
local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local text = f:read("*a")
    f:close()
    return text
end
local media = repo .. "/Contents/mods/SipGulpChug/42/media"
local translations = {}
for _, file in ipairs({ "ContextMenu", "Sandbox", "Tooltip", "UI" }) do
    local text = readFile(media .. "/lua/shared/Translate/EN/" .. file .. ".json")
    check("Translate/EN/" .. file .. ".json found", text ~= nil)
    for key in (text or ""):gmatch('"([^"]+)"%s*:') do translations[key] = true end
end
local missing = {}
for _, key in ipairs(optionTexts) do usedKeys[key] = true end
for key in pairs(usedKeys) do
    if key:find("SipGulpChug", 1, true) and not translations[key] then missing[#missing + 1] = key end
end
check("every text the menu and options used is translated (missing: " .. table.concat(missing, ", ") .. ")", #missing == 0)

-- sandbox-options.txt: each option translated, and its default is what the Lua falls back to.
local sandbox = readFile(media .. "/sandbox-options.txt") or ""
local defaults = {}
for name, body in sandbox:gmatch("option%s+SipGulpChug%.(%w+)%s*=%s*(%b{})") do
    defaults[name] = tonumber(body:match("default%s*=%s*([%d%.]+)"))
    check("sandbox option " .. name .. " translated",
        translations["Sandbox_SipGulpChug_" .. name] and translations["Sandbox_SipGulpChug_" .. name .. "_tooltip"])
end
check("sandbox page translated", translations["Sandbox_SipGulpChug"] == true)
local sandboxCount = 0
for _ in pairs(defaults) do sandboxCount = sandboxCount + 1 end
check("sandbox-options.txt has only the 2 drinking-time options",
    sandboxCount == 2 and defaults.DrinkRate and defaults.MinDrinkTime)
check("the amounts are no longer sandbox options (translations gone)", not translations["Sandbox_SipGulpChug_SipAmount"]
    and not translations["Sandbox_SipGulpChug_GulpAmount"] and not translations["Sandbox_SipGulpChug_ChugMax"])
SandboxVars = {}
local fallbackTime = ISDrinkFluidAction:new(player, container(5000), 1).maxTime
SandboxVars = { SipGulpChug = defaults }
check("duration fallbacks match sandbox-options.txt defaults",
    ISDrinkFluidAction:new(player, container(5000), 1).maxTime == fallbackTime
    and ISDrinkFluidAction:new(player, container(1), 1).maxTime == 96)

print(string.format("%d/%d passed", count - fails, count))
os.exit(fails == 0 and 0 or 1)
