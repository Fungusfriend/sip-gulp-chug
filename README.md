# Sip, Gulp, Chug

Project Zomboid (Build 42) mod. Replaces the vanilla **Drink → All / 1/2 / 1/4** submenu with fixed volumes:

| Option | Drinks | Shown when |
|---|---|---|
| Chug | Everything in the container, up to the Chug limit (default 1000 ml) | Always |
| Gulp | The Gulp amount (default 200 ml) | Gulp would drink less than Chug |
| Sip  | The Sip amount (default 50 ml)   | Sip would drink less than Gulp (or Chug, if Gulp is hidden) |
| Taste | 10 ml, taking 3 drinking loops (about 14.5 s) | Always, last |

Gulp and Sip are hidden when they would drink the same as the option above them.

Each option's tooltip shows the millilitres it drinks. "(all of it)" marks an option that empties the container.

**Taste** is for roleplay: you go through a long drink (3 loops of 232 ticks, the per-loop time vanilla's `ISDrinkFluidAction`
uses) while drinking almost nothing. It ignores the drinking-time settings below. With 10 ml or less left, Taste empties the
container and its tooltip says "(all of it)". Its tooltip adds "A slow, savoring drink." so the long time reads as intended.

## Companion to Snack, Dine, Gorge

[Snack, Dine, Gorge](https://github.com/Fungusfriend/snack-dine-gorge) does the same for the **Eat** submenu of food. The two mods touch different
menus and share no code. You can run either one alone, or both together.

## Why 200 ml for Gulp

In Build 42 auto-drink isn't a fixed amount. `IsoGameCharacter.autoDrink()` starts when thirst passes 0.1 and drinks
`min(thirst × 2 L, contents)`, which is enough to quench thirst completely. So the smallest auto-drink, when it first kicks in,
is 0.1 × 2 L = **200 ml**.

## Mod options (Options → Mods, per player)

- **Sip amount (ml)**: default 50.
- **Gulp amount (ml)**: default 200.
- **Chug limit (ml)**: default 1000.
- **Reset to defaults**: a button that sets all of the options above back to their defaults on the page. Press Apply to
  save them.

Sliders from 10 to 3000 ml, in steps of 10. Keep Sip below Gulp below the Chug limit: a Gulp or Sip that drinks no less than
the option above it is hidden. The help for each slider is a line of text below it, because the game never shows a slider's
tooltip.

The amounts are saved on each player's machine (`ModOptions.ini`), so in multiplayer each player chooses for themselves, and
the server needs no change. They can be per player because the server drinks the fraction the client sends. The drinking
time can't: the server works out each drink's duration itself and can't read a client's options, so it stays a sandbox
option (see [Drinking time](#drinking-time)).

## How it works

`media/lua/client/SipGulpChug.lua` wraps `ISInventoryPaneContextMenu.doDrinkFluidMenu`. Vanilla still decides whether drinking is
allowed (sealed, too full, container over 3 L, and so on). If it built the submenu, the mod clears it and adds Chug/Gulp/Sip,
reusing vanilla's `onDrinkFluid` and its opening-recipe arguments. Millilitres are converted to the fraction of current contents
that `ISDrinkFluidAction` expects.

The per-player options are in `media/lua/client/SipGulpChugOptions.lua`, built with Build 42's `PZAPI.ModOptions`. The game
reads `ModOptions.ini` when it builds its Options screen; the mod reads it again at `OnGameStart`, so saved values apply before
that screen is opened.

Taste's action, `SipGulpChugTasteAction` in `media/lua/shared/TimedActions/`, derives from `ISDrinkFluidAction` and only
changes the duration. It is shared because a multiplayer server rebuilds a timed action from its type and constructor
arguments and asks it for its duration, so both sides agree on the time. The Taste option runs vanilla's `onDrinkFluid` with
`ISDrinkFluidAction.new` briefly redirected to it, so the usual preparation (moving the container, opening recipe, masks) still
happens.

## Layout

Steam Workshop layout: `Contents/mods/SipGulpChug/{common,42}`. To install by hand, copy `Contents/mods/SipGulpChug` into
`%UserProfile%\Zomboid\mods\`.

## Drinking time

Vanilla drinks take a fixed time whatever the amount (water: 460 ticks, about 9.6 s; pop can: 160 ticks, about 3.3 s).
`media/lua/shared/SipGulpChug_DrinkDuration.lua` wraps `ISDrinkFluidAction:new` so the time is
`max(MinDrinkTime, ml / DrinkRate)` seconds, converted at 48 ticks per second (each frame adds `60 / fps × 0.8` ticks at
normal game speed). Slowdowns from moodles, pain, and traits are still applied afterwards by `ISBaseTimedAction:create()`. This file is
shared, so client and server agree in multiplayer. It applies to every drink that goes through `ISDrinkFluidAction`.

Sandbox options (page "Sip, Gulp, Chug"):

- `SipGulpChug.DrinkRate`: default 100 ml/s (about vanilla's pop-can pace)
- `SipGulpChug.MinDrinkTime`: default 2 s

With the defaults, Sip (50 ml) takes 2 s, Gulp (200 ml) takes 2 s, and a full 1000 ml Chug takes 10 s.

## Versions

The Workshop item changes only when a version is released. Each release is tagged `vX.Y.Z` and listed under
[Releases](https://github.com/Fungusfriend/sip-gulp-chug/releases), with its notes in [CHANGELOG.md](CHANGELOG.md).
`main` can have changes that aren't released yet.

## Testing

See [TESTING.md](TESTING.md) for the multiplayer test cases and results. Offline tests: `.\tests\run-tests.ps1` (needs
LuaJIT). They check the menu, the drinking time, Taste, the options, and the version in `mod.info`.

## Contributing

Bug reports, fixes, and translations are welcome: see the shared
[contributing guide](https://github.com/Fungusfriend/.github/blob/main/CONTRIBUTING.md).

## License

Copyright (C) 2026 Fungusfriend. Licensed under the GNU General Public License v3.0 or later (GPL-3.0-or-later):
see [LICENSE](LICENSE). A copy ships with the mod in `Contents/mods/SipGulpChug/LICENSE`.

### Exception: the mod icon

`Contents/mods/SipGulpChug/common/sipgulpchug_icon.png` is a pixel-art beer icon by
[Smash Icons](https://smashicons.com), scaled to 32×32. It's used under the
[Smash Icons Free Licence](https://smashicons.com/license), with a credit on the Workshop page, and is not licensed
under the GPL.