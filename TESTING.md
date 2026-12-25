# Testing Sip, Gulp, Chug

The mod was written and tested in single player. The multiplayer cases below cover what multiplayer could break:
- whether the client reads the server's sandbox settings, and keeps its own mod options,
- whether the server accepts non-vanilla drink amounts,
- whether client and server agree on how long drinking takes.

Tested together with Snack, Dine, Gorge: one server run covers both mods (see "Both mods together").

## Multiplayer setup

Follow [`MP-TEST-SETUP.md`](https://github.com/Fungusfriend/pz-tools/blob/main/docs/MP-TEST-SETUP.md) in
[pz-tools](https://github.com/Fungusfriend/pz-tools) (server choice, dedicated server, logs, relog check). For this mod:

- Deploy with pz-tools' [`Deploy-PzMods.ps1`](https://github.com/Fungusfriend/pz-tools/blob/main/scripts/Deploy-PzMods.ps1):
  `Deploy-PzMods.ps1 sip-gulp-chug` (with `snack-dine-gorge` to test both).
- Server `servertest.ini`: `Mods=SipGulpChug` (or `Mods=SnackDineGorge;SipGulpChug`).
- Sandbox values, set on the server so they differ from the defaults (`servertest_SandboxVars.lua`):
  ```lua
  SipGulpChug = {
      DrinkRate = 50.0,
      MinDrinkTime = 5.0,
  },
  ```
- Client mod option, set in case 3: Sip amount 30 ml (Options → Mods → Sip, Gulp, Chug).

## Cases

Set Thirst high in the debugger and use a full non-water container: a Carton of Milk (`Base.Milk`, 1 L) is best. Water is
auto-drunk when the character is thirsty, which drains the container between checks. Whiskey (`Base.Whiskey`, 1 L) also
works, but it makes the character drunk, and moodle slowdowns change drink times.

| # | Case | Last run |
|---|---|---|
| 1 | **No errors.** Joining shows no Lua errors in either console. Search for `SipGulpChug`, `ERROR`, and `tried to call nil`. After an update from 1.0.0, the server drops the removed options (`SipAmount`, `GulpAmount`, and `ChugMax`) from `servertest_SandboxVars.lua` without logging anything. | 2026-12-22 |
| 2 | **Sandbox page.** The Sandbox Options page, viewed from the client in admin, shows the two drinking-time values set on the server, and no amount options. | 2026-12-22 |
| 3 | **Mod options.** Options → Mods → Sip, Gulp, Chug shows three sliders: Sip amount 50, Gulp amount 200, Chug limit 1000, then one help text, then Reset to defaults. The help text wraps and overlaps nothing. Set Sip to 30 and apply: Sip's tooltip shows 30 ml without restarting. Restart the game and rejoin: the slider and the tooltip still say 30. Change all three sliders and apply, then press Reset to defaults: every slider and its number goes back to its default and Apply turns on. Leave without applying: the changed values are still there. Reset again and apply: the defaults are kept after a game restart. Set Sip back to 30 for the cases below. | 2026-12-24 |
| 4 | **Duration.** With rate 50 ml/s, a 200 ml Gulp should take about 4 s, but MinDrinkTime is 5, so it takes 5 s. Time it. It must last the whole time and finish normally, not end early, rubber-band, or restart. An action that ends early means the server is using the vanilla duration instead of the shared file. | 2026-12-24 |
| 5 | **Long drink.** Chug 1000 ml: about 20 s at 50 ml/s. The progress bar runs to the end without being interrupted. | 2026-12-24 |
| 6 | **Amount.** After each drink, relog. The container's remaining ml matches the amount drunk, and Thirst dropped to match. | 2026-12-24 |
| 7 | **Cancel mid-drink.** Press Esc halfway through a Chug. Relog: the container lost only part of the drink, matching the client's view before the relog. | 2026-12-24 |
| 8 | **Taste.** Listed last; its tooltip reads `Drinks 10 ml.` and `A slow, savoring drink.` It takes about 14.5 s whatever DrinkRate and MinDrinkTime say, and finishes normally. Relog: the container is 10 ml lower. | 2026-12-24 |
| 9 | **"(all of it)".** Drink the container down to about 150 ml. Chug's tooltip reads `Drinks 150 ml (all of it).` (Gulp is hidden: it would drink no less than Chug). Chug empties it. Relog: still empty. | 2026-12-24 |
| 10 | **Lag.** Optional. Repeat the Duration case with a second client connected, or over a slower link. It must not desync. | 2026-12-24 |

### Both mods together

| # | Case | Last run |
|---|---|---|
| 11 | **Both menus.** Canned milk shows snack-dine-gorge's Chug / Gulp / Sip (drinkable food) and a water bottle shows sip-gulp-chug's. Neither menu shows duplicate or vanilla options. | 2026-12-24 |

## Results

| Build | Server type | Date | Pass / fail | Notes |
|---|---|---|---|---|
| 26486631 (game), 26486687 (server) | Dedicated | 2026-12-06 | Pass | Run together with snack-dine-gorge. Optional Lag case not run. |
| 27379912 (game), 27379959 (server) | Dedicated | 2026-12-15 | Pass | Run together with snack-dine-gorge. Optional Lag case not run. |
| 27379912 (game), 27379959 (server) | Dedicated | 2026-12-24 | Pass | Full run after the amounts became mod options: cases 1 and 2 on 2026-12-22 with 2.1.0, the rest on 2026-12-24 with 2.1.2. Run together with snack-dine-gorge. Lag case: client frozen for 2 s during a 200 ml Gulp, instead of a steady slow link; it drank 200 ml, and the amount matched after a relog. |

## If something fails

- **Drinking time uses the defaults on the client:** the client isn't seeing `SandboxVars.SipGulpChug` from the server.
  Check that `sandbox-options.txt` loaded on the server (its console lists sandbox options at startup).
- **A mod option resets after a restart:** check `ModOptions.ini` in the client's profile folder for
  `slider|SipGulpChug|SipAmount|30`. If it's there, the mod isn't reading it back at `OnGameStart`.
- **Drink action cut short:** the server didn't run `SipGulpChug_DrinkDuration.lua`. Check that it is under
  `media/lua/shared` on the server copy.
