# Testing Sip, Gulp, Chug

The mod was written and tested in single player. The multiplayer cases below cover what multiplayer could break:
- whether the client reads the server's sandbox settings,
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
      SipAmount = 30,
      DrinkRate = 50.0,
      MinDrinkTime = 5.0,
  },
  ```

## Cases

Set Thirst high in the debugger and use a full non-water container: a Carton of Milk (`Base.Milk`, 1 L) is best. Water is
auto-drunk when the character is thirsty, which drains the container between checks. Whiskey (`Base.Whiskey`, 1 L) also
works, but it makes the character drunk, and moodle slowdowns change drink times.

| # | Case | Last run |
|---|---|---|
| 1 | **No errors.** Joining shows no Lua errors in either console. Search for `SipGulpChug`, `ERROR` and `tried to call nil`. | 2026-12-15 |
| 2 | **Sandbox page.** The Sandbox Options page, viewed from the client in admin, shows the values set on the server. | 2026-12-15 |
| 3 | **Sandbox sync.** Sip's tooltip shows 30 ml. | 2026-12-15 |
| 4 | **Duration.** With rate 50 ml/s, a 200 ml Gulp should take about 4 s, but MinDrinkTime is 5, so it takes 5 s. Time it. It must last the whole time and finish normally, not end early, rubber-band or restart. An action that ends early means the server is using the vanilla duration instead of the shared file. | 2026-12-15 |
| 5 | **Long drink.** Chug 1000 ml: about 20 s at 50 ml/s. The progress bar runs to the end without being interrupted. | 2026-12-15 |
| 6 | **Amount.** After each drink, relog. The container's remaining ml matches the amount drunk, and Thirst dropped to match. | 2026-12-15 |
| 7 | **Cancel mid-drink.** Press Esc halfway through a Chug. Relog: the container lost only part of the drink, matching the client's view before the relog. | 2026-12-15 |
| 8 | **Taste.** Listed last; its tooltip reads `Drinks 10 ml.` and `A slow, savoring drink.` It takes about 14.5 s whatever DrinkRate and MinDrinkTime say, and finishes normally. Relog: the container is 10 ml lower. | 2026-12-15 |
| 9 | **"(all of it)".** Drink the container down to about 150 ml. Chug's tooltip reads `Drinks 150 ml (all of it).` (Gulp is hidden: it would drink no less than Chug). Chug empties it. Relog: still empty. | 2026-12-15 |
| 10 | **Lag.** Optional. Repeat the Duration case with a second client connected, or over a slower link. It must not desync. | |

### Both mods together

| # | Case | Last run |
|---|---|---|
| 11 | **Both menus.** Canned milk shows snack-dine-gorge's Chug / Gulp / Sip (drinkable food) and a water bottle shows sip-gulp-chug's. Neither menu shows duplicate or vanilla options. | 2026-12-15 |

## Results

| Build | Server type | Date | Pass / fail | Notes |
|---|---|---|---|---|
| 26486631 (game), 26486687 (server) | Dedicated | 2026-12-06 | Pass | Run together with snack-dine-gorge. Optional Lag case not run. |
| 27379912 (game), 27379959 (server) | Dedicated | 2026-12-15 | Pass | Run together with snack-dine-gorge. Optional Lag case not run. |

## If something fails

- **Sandbox value is the default on the client:** the client isn't seeing `SandboxVars.SipGulpChug` from the server.
  Check that `sandbox-options.txt` loaded on the server (its console lists sandbox options at startup).
- **Drink action cut short:** the server didn't run `SipGulpChug_DrinkDuration.lua`. Check that it is under
  `media/lua/shared` on the server copy.
