# Testing Sip, Gulp, Chug

The mod was written and tested in single player. The multiplayer cases below cover what multiplayer could break:
- whether the client reads the server's sandbox settings, and keeps its own mod options,
- whether the server accepts non-vanilla drink amounts,
- whether client and server agree on how long drinking takes.

Tested together with Snack, Dine, Gorge: one server run covers both mods (see [Both mods together](#both-mods-together)).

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
- Client mod option, set in [case 3](#case-3-mod-options): Sip amount 30 ml (Options → Mods → Sip, Gulp, Chug).

## In-game cases

Set Thirst high in the debugger and use a full non-water container: a Carton of Milk (`Base.Milk`, 1 L) is best. Water is
auto-drunk when the character is thirsty, which drains the container between checks. Whiskey (`Base.Whiskey`, 1 L) also
works, but it makes the character drunk, and moodle slowdowns change drink times.

| # | Case | Last run | Last result |
|---|---|---|---|
| 1 | [No errors](#case-1-no-errors) | 2026-12-22 | pass |
| 2 | [Sandbox page](#case-2-sandbox-page) | 2026-12-22 | pass |
| 3 | [Mod options](#case-3-mod-options) | 2026-12-24 | pass |
| 4 | [Duration](#case-4-duration) | 2026-12-24 | pass |
| 5 | [Long drink](#case-5-long-drink) | 2026-12-24 | pass |
| 6 | [Amount](#case-6-amount) | 2026-12-24 | pass |
| 7 | [Cancel mid-drink](#case-7-cancel-mid-drink) | 2026-12-24 | pass |
| 8 | [Taste](#case-8-taste) | 2026-12-24 | pass |
| 9 | [All of it](#case-9-all-of-it) | 2026-12-24 | pass |
| 10 | [Lag](#case-10-lag) | 2026-12-24 | pass |

### Case 1: No errors

1. Join the server.
2. Search both consoles for `SipGulpChug`, `ERROR`, and `tried to call nil`.
3. After an update from 1.0.0, look for the removed options (`SipAmount`, `GulpAmount`, and `ChugMax`) in
   `servertest_SandboxVars.lua`.

**Pass:** joining shows no Lua errors in either console. After an update from 1.0.0, the server drops the removed options
from the file without logging anything.

### Case 2: Sandbox page

1. From the client in admin, open the Sandbox Options page.

**Pass:** it shows the two drinking-time values set on the server, and no amount options.

### Case 3: Mod options

1. Open Options → Mods → Sip, Gulp, Chug. It shows three sliders: Sip amount 50, Gulp amount 200, Chug limit 1000, then
   one help text, then Reset to defaults. The help text wraps and overlaps nothing.
2. Set Sip to 30 and apply. Sip's tooltip shows 30 ml without restarting.
3. Restart the game and rejoin. The slider and the tooltip still say 30.
4. Change all three sliders and apply.
5. Press Reset to defaults. Every slider and its number goes back to its default, and Apply turns on.
6. Leave without applying. The changed values are still there.
7. Reset again and apply. The defaults are kept after a game restart.
8. Set Sip back to 30 for the cases below.

**If it fails:** if a mod option resets after a restart, check `ModOptions.ini` in the client's profile folder for
`slider|SipGulpChug|SipAmount|30`. If it's there, the mod isn't reading it back at `OnGameStart`.

**Results:**

- **2026-12-06, pass** (42.22.2) and **2026-12-15, pass** (42.23.0): an earlier version of this case, "Sandbox sync",
  from when the amounts were sandbox options: Sip's tooltip shows 30 ml.

### Case 4: Duration

With rate 50 ml/s, a 200 ml Gulp should take about 4 s, but MinDrinkTime is 5, so it takes 5 s.

1. Gulp 200 ml, and time it.

**Pass:** it takes 5 s. It lasts the whole time and finishes normally: it doesn't end early, rubber-band, or restart.

**If it fails:**

- **The action ends early:** the server is using the vanilla duration instead of the shared file, so it didn't run
  `SipGulpChug_DrinkDuration.lua`. Check that it is under `media/lua/shared` on the server copy.
- **Drinking time uses the defaults on the client:** the client isn't seeing `SandboxVars.SipGulpChug` from the server.
  Check that `sandbox-options.txt` loaded on the server (its console lists sandbox options at startup).

### Case 5: Long drink

1. Chug 1000 ml.

**Pass:** it takes about 20 s at 50 ml/s. The progress bar runs to the end without being interrupted.

### Case 6: Amount

1. After each drink, relog.

**Pass:** the container's remaining ml matches the amount drunk, and Thirst dropped to match.

### Case 7: Cancel mid-drink

1. Press Esc halfway through a Chug.
2. Relog.

**Pass:** the container lost only part of the drink, matching the client's view before the relog.

### Case 8: Taste

1. Open the drink menu. Taste is listed last, and its tooltip reads `Drinks 10 ml.` and `A slow, savoring drink.`
2. Taste, and time it. It takes about 14.5 s whatever DrinkRate and MinDrinkTime say, and finishes normally.
3. Relog.

**Pass:** the container is 10 ml lower.

### Case 9: All of it

Checks the "(all of it)" tooltip.

1. Drink the container down to about 150 ml.
2. Open the drink menu. Chug's tooltip reads `Drinks 150 ml (all of it).` Gulp is hidden: it would drink no less than
   Chug.
3. Chug. It empties the container.
4. Relog.

**Pass:** the container is still empty.

### Case 10: Lag

Optional.

1. Repeat [case 4](#case-4-duration) with a second client connected, or over a slower link.

**Pass:** it doesn't desync.

**Results:**

- **2026-12-24, pass** (42.23.0): client frozen for 2 s during a 200 ml Gulp, instead of a steady slow link; it drank
  200 ml, and the amount matched after a relog.

## Both mods together

**Setup:** both mods on the server: `Mods=SnackDineGorge;SipGulpChug`.

| # | Case | Last run | Last result |
|---|---|---|---|
| 11 | [Both menus](#case-11-both-menus) | 2026-12-24 | pass |

### Case 11: Both menus

1. Open the menu of canned milk. It shows snack-dine-gorge's Chug / Gulp / Sip (drinkable food).
2. Open the menu of a water bottle. It shows sip-gulp-chug's.

**Pass:** neither menu shows duplicate or vanilla options.

## Results

Every run, oldest first. Notes on a run are under its case. The dedicated server's own Steam build was 26486687 for 42.22.2
and 27379959 for 42.23.0. Every run was together with snack-dine-gorge. The optional Lag case was not run on 2026-12-06 or
2026-12-15. The 2026-12-22 and 2026-12-24 runs are one full run after the amounts became mod options: cases 1 and 2 with
2.1.0, the rest with 2.1.2.

| Build | Server type | Date | Case | Result |
|---|---|---|---|---|
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 1 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 2 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 3 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 4 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 5 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 6 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 7 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 8 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 9 | pass |
| 42.22.2 (Steam build 26486631) | Dedicated | 2026-12-06 | 11 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 1 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 2 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 3 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 4 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 5 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 6 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 7 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 8 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 9 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-15 | 11 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-22 | 1 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-22 | 2 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 3 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 4 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 5 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 6 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 7 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 8 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 9 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 10 | pass |
| 42.23.0 (Steam build 27379912) | Dedicated | 2026-12-24 | 11 | pass |
