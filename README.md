# Sip, Gulp, Chug

Project Zomboid (Build 42) mod. Replaces the vanilla **Drink → All / 1/2 / 1/4** submenu with fixed volumes:

| Option | Drinks | Shown when |
|---|---|---|
| Chug | Everything in the container, up to `ChugMax` ml (default 1000) | Always |
| Gulp | `GulpAmount` ml (default 200) | Gulp would drink less than Chug |
| Sip  | `SipAmount` ml (default 50)   | Sip would drink less than Gulp (or Chug, if Gulp is hidden) |

Gulp and Sip are hidden when they would drink the same as the option above them.

## Companion to Snack, Dine, Gorge

[Snack, Dine, Gorge](../snack-dine-gorge) does the same for the **Eat** submenu of food. The two mods touch different
menus and share no code. You can run either one alone, or both together.

## Why 200 ml for Gulp

In Build 42 auto-drink isn't a fixed amount. `IsoGameCharacter.autoDrink()` starts when thirst passes 0.1 and drinks
`min(thirst × 2 L, contents)`, which is enough to quench thirst completely. So the smallest auto-drink, when it first kicks in,
is 0.1 × 2 L = **200 ml**.

## Sandbox options (page "Sip, Gulp, Chug")

- `SipGulpChug.SipAmount`: default 50 ml
- `SipGulpChug.GulpAmount`: default 200 ml
- `SipGulpChug.ChugMax`: default 1000 ml

## How it works

`media/lua/client/SipGulpChug.lua` wraps `ISInventoryPaneContextMenu.doDrinkFluidMenu`. Vanilla still decides whether drinking is
allowed (sealed, too full, container over 3 L, and so on). If it built the submenu, the mod clears it and adds Chug/Gulp/Sip,
reusing vanilla's `onDrinkFluid` and its opening-recipe arguments. Millilitres are converted to the fraction of current contents
that `ISDrinkFluidAction` expects.

## Layout

Steam Workshop layout: `Contents/mods/SipGulpChug/{common,42}`. To install by hand, copy `Contents/mods/SipGulpChug` into
`%UserProfile%\Zomboid\mods\`.

## Drinking time

Vanilla drinks take a fixed time whatever the amount (water: 460 ticks, about 9.6 s; pop can: 160 ticks, about 3.3 s).
`media/lua/shared/SipGulpChug_DrinkDuration.lua` wraps `ISDrinkFluidAction:new` so the time is
`max(MinDrinkTime, ml / DrinkRate)` seconds, converted at 48 ticks per second (each frame adds `60 / fps × 0.8` ticks at
normal game speed). Slowdowns from moodles, pain and traits are still applied afterwards by `ISBaseTimedAction:create()`. This file is
shared, so client and server agree in multiplayer. It applies to every drink that goes through `ISDrinkFluidAction`.

- `SipGulpChug.DrinkRate`: default 100 ml/s (about vanilla's pop-can pace)
- `SipGulpChug.MinDrinkTime`: default 2 s

With the defaults, Sip (50 ml) takes 2 s, Gulp (200 ml) takes 2 s and a full 1000 ml Chug takes 10 s.
