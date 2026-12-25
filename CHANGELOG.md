# Changelog

Changes to Sip, Gulp, Chug in each release, newest first. A release is a Steam Workshop upload.

How versions work:

- The version is `MAJOR.MINOR.PATCH` in the `modversion=` line of
  [`Contents/mods/SipGulpChug/42/mod.info`](Contents/mods/SipGulpChug/42/mod.info).
  The game's Mods screen shows it as the mod's version.
- Every update bumps it, before 1.0.0 too: MINOR for adding, removing, or significantly changing a feature, PATCH for
  a bug fix or a change that doesn't affect mechanics (e.g. a label typo), MAJOR only for a change that can break
  things for players (saves, sandbox options, the mod id or `require=`, a removed feature, or the multiplayer setup).
  Updates between releases add no entry here.
- A release ships the version `modversion=` has by then (the first release is 1.0.0). It adds an entry here, headed
  `## X.Y.Z (Month Day, Year)`, and tags the released commit `vX.Y.Z` in Git.
  The entry covers everything since the last release, written for players, so it can be pasted into the upload's
  change notes. Its text starts with the version too (`vX.Y.Z - <summary>`), since Steam heads each change note with
  the date, not the version, and each paragraph and bullet is one unwrapped line, so it pastes without broken words.

The full rules and release steps are in pz-tools'
[PZ-NOTES.md](https://github.com/Fungusfriend/pz-tools/blob/main/docs/PZ-NOTES.md#house-rules-fungusfriend).

## 2.1.2 (December 24, 2026)

v2.1.2 - Each player now chooses their own drink amounts.

- The Sip amount, Gulp amount, and Chug limit moved from the sandbox options to Options > Mods, where each player sets their own.
- Server admins and hosts: the old sandbox values for these three are no longer used and are removed from the server's settings. Players start with the defaults: 50, 200, and 1000 ml. Drinking speed and minimum drinking time are still sandbox options.
- The new options page has a short help text and a Reset to defaults button.

## 1.0.0 (December 20, 2026)

v1.0.0 - First release.

- Replaces the Drink submenu's All / 1/2 / 1/4 options with fixed amounts: Chug drinks the whole container, up to 1000 ml; Gulp drinks 200 ml; and Sip drinks 50 ml.
- Taste, always listed last, drinks 10 ml over a long, slow drink (about 14.5 seconds), for roleplay.
- Each option's tooltip shows how many ml it drinks, and "(all of it)" when it empties the container. Gulp and Sip are hidden when they would drink the same as the option above them.
- Drinking time scales with the amount: 100 ml per second, with a 2 second minimum so the animation still plays. Slowdowns from moodles, pain, and traits still apply.
- Sandbox options for the Sip and Gulp amounts, the Chug limit, the drinking speed, and the minimum drinking time.
