# Decisions

Why Sip, Gulp, Chug is the way it is: the reason, what was rejected, and who decided. What the mod does is in the
README. Decisions that apply to every Fungusfriend mod (licensing, layout, testing) are in
[pz-tools `DECISIONS.md`](https://github.com/Fungusfriend/pz-tools/blob/main/DECISIONS.md).

One entry per decision. Add new entries at the end. When a decision changes, add a new entry and mark the old one
superseded rather than editing it. "By" is "Fungusfriend" for Fungusfriend's own instructions, and "Claude, accepted
by Fungusfriend" when Claude Code proposed it and Fungusfriend agreed. Entries up to 2026-12-08 were backfilled from a
review of the work sessions.

A superseded entry gets a strikethrough on its heading and, as its first line, a **Status:** line saying when and by
what it was superseded, with a link. Don't otherwise change the heading: GitHub builds the anchor from the heading
text, so an emoji or added word would break links to the entry.

```markdown
### ~~Old decision~~

- **Status:** ❌ Superseded 2026-12-08 by [New decision](#new-decision).
- **Date:** ...
```

---

### Fixed amounts instead of fractions

- **Date:** 2026-12-05
- **Decision:** Chug, Gulp, and Sip replace the All, 1/2, and 1/4 drink options, and each drinks a fixed amount in
  millilitres.
- **Reason:** Allows players to consume consistent amounts so the amount left in the container doesn't affect the
  drink amounts.
- **Rejected:** Fractions of the container.
- **By:** Fungusfriend

### Sip is 50 ml

- **Date:** 2026-12-05
- **Decision:** Sip drinks 50 ml.
- **Reason:** A balanced amount that allows many sips from almost any container size.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### Gulp is the auto-drink amount, 200 ml

- **Date:** 2026-12-05
- **Decision:** Gulp drinks the same amount as the game's auto-drink, which is 200 ml.
- **Reason:** Research in the game's code found auto-drink takes 200 ml.
- **Rejected:** 300 ml, Fungusfriend's first estimate.
- **By:** Claude, accepted by Fungusfriend

### Chug drinks what it can, up to 1,000 ml

- **Date:** 2026-12-05
- **Decision:** Chug drinks as much as it can, up to a maximum of 1,000 ml.
- **Reason:** Chug is a replacement for All, except it comes with a cap. It's effectively the character's best attempt
  at drinking the whole container.
- **Rejected:** Disabling Chug when less than the maximum is available.
- **By:** Fungusfriend

### Duration scales with the amount

- **Date:** 2026-12-05
- **Decision:** Drinking time scales with the amount drunk, with a minimum.
- **Reason:** The minimum lets the drink animation play.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### Companion to Snack, Dine, Gorge

- **Date:** 2026-12-05
- **Decision:** sip-gulp-chug and snack-dine-gorge work together but neither needs the other, and they share no code.
  Their READMEs link each other.
- **Reason:** They perform very similar functions and should be paired for consistency, but this allows users to choose
  one, the other, or both.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### ~~No pz-tools references in the README~~

- **Status:** ❌ Superseded 2026-12-08 by
  [pz-tools is public](https://github.com/Fungusfriend/pz-tools/blob/main/DECISIONS.md#pz-tools-is-public): the
  README links pz-tools by GitHub URL.
- **Date:** 2026-12-05
- **Decision:** The README doesn't mention pz-tools.
- **Reason:** This repo was going to be public and pz-tools was private.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### "(all of it)" and Taste, from Snack, Dine, Gorge

- **Date:** 2026-12-06
- **Decision:** Two features brought over from snack-dine-gorge. The tooltip says "(all of it)" when an option would
  finish the drink, using the game's finish-it rule. Taste is added for roleplay; its tooltip line is in-world flavour,
  "A slow, savoring drink."
- **Reason:** Taste is for roleplay. It's helpful to know when a drink will finish off the item.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### Yuyu for the preview image and poster

- **Date:** 2026-12-15
- **Decision:** `preview.png` and the `mod.info` poster are a text logo of the mod's name in Yuyu by Julia García
  López (SIL Open Font License), drawn from `art/preview.html` with pz-tools' `Export-PzPreview.ps1`, and credited on
  the Workshop page.
- **Reason:** The font makes me think of a cozy café or bar.
- **Rejected:** Fredoka, with each line heavier than the one before (offered by Claude).
- **By:** Fungusfriend

### ~~Use a Flaticon whiskey icon as the mod icon~~

- **Status:** ❌ Superseded 2026-12-15 by [Use a Smash Icons beer icon as the mod icon](#use-a-smash-icons-beer-icon-as-the-mod-icon).
- **Date:** 2026-12-15
- **Decision:** The mod's `icon=` is Magnific's whiskey icon from Flaticon, credited on the Workshop page with
  Flaticon's attribution ("Whiskey icons created by Magnific - Flaticon", linking
  https://www.flaticon.com/free-icons/whiskey). The icon isn't covered by the GPL; the README says so. It ships as
  `common/sipgulpchug_icon.png`, 32×32.
- **Reason:** The drink menu is most often used for alcohol, so an alcoholic beverage makes a fitting icon.
- **Rejected:** A text icon drawn from the preview page (offered by Claude).
- **By:** Fungusfriend

### Use a Smash Icons beer icon as the mod icon

- **Date:** 2026-12-15
- **Decision:** The mod's `icon=` is a pixel-art beer icon from Smash Icons (smashicons.com), credited on the
  Workshop page ("Mod icon by Smash Icons", linking https://smashicons.com) though its license doesn't require
  credit. The icon isn't covered by the GPL; the README says so. It ships as `common/sipgulpchug_icon.png`, scaled
  from 416×416 to 32×32 by sampling one pixel per 16 px cell, so it stays sharp.
- **Reason:** The whiskey icon may have been AI generated, which I want to avoid.
- **Rejected:** The Flaticon whiskey icon.
- **By:** Fungusfriend

### Amounts are per-player mod options; drinking time stays sandbox

- **Date:** 2026-12-20
- **Decision:** The Sip and Gulp amounts and the Chug limit move from sandbox options to per-player mod options
  (Options > Mods), as sliders from 10 to 3,000 ml in steps of 10. Drinking speed and minimum drinking time stay
  sandbox options. Version 2.0.0, since three sandbox options are removed.
- **Reason:** The amounts can be per player because a multiplayer server drinks the fraction the client sends. The
  drinking time can't: the server works out each drink's duration itself (`NetTimedAction.getDuration`, build
  27379912) and can't read a client's mod options, so client timing would desync, and letting the client send its
  timing would let players make drinks instant. Sliders keep values in range.
- **Rejected:** Moving all five options (drinking time only in single player, or the client sending its timing to the
  server); text entry for the amounts (offered by Claude).
- **By:** Claude, accepted by Fungusfriend

### ~~The amount options are named SipMax, GulpMax, and ChugMax~~

- **Status:** ❌ Superseded 2026-12-20 by
  [The Sip and Gulp options are named SipAmount and GulpAmount](#the-sip-and-gulp-options-are-named-sipamount-and-gulpamount).
- **Date:** 2026-12-20
- **Decision:** The per-player options are `SipMax`, `GulpMax`, and `ChugMax`, shown as "Sip limit (ml)", "Gulp limit
  (ml)", and "Chug limit (ml)", instead of `SipAmount` and `GulpAmount` ("Sip amount", "Gulp amount") beside `ChugMax`.
- **Reason:** Each sets the most its option drinks, so ending every name in Max is consistent and more specific.
- **Rejected:** `SipAmount` and `GulpAmount`.
- **By:** Fungusfriend

### The Sip and Gulp options are named SipAmount and GulpAmount

- **Date:** 2026-12-20
- **Decision:** The per-player options are `SipAmount`, `GulpAmount`, and `ChugMax`, shown as "Sip amount (ml)",
  "Gulp amount (ml)", and "Chug limit (ml)".
- **Reason:** Only Chug is a maximum: it drinks its limit or what's left, whichever is less. Sip and Gulp always drink
  exactly their setting, and are hidden when the option above them would drink as much, so "Amount" describes them
  and "Max" would suggest they shrink to fit the container.
- **Rejected:** `SipMax` and `GulpMax`, for names consistent with `ChugMax`.
- **By:** Claude, accepted by Fungusfriend

### ~~Mod options: visible help text for the sliders, and one reset button~~

- **Status:** ❌ Superseded 2026-12-24 by
  [Mod options: one help text below the sliders](#mod-options-one-help-text-below-the-sliders).
- **Date:** 2026-12-22
- **Decision:** Each slider's help is always-visible text below it (`addDescription`) instead of a tooltip. One "Reset
  to defaults" button sets all of the mod's options back to their defaults on the page; the player still has to apply.
- **Reason:** The game never shows a slider's tooltip (a vanilla bug, seen in build 27379912), so players couldn't see
  the help.
- **Rejected:** None recorded.
- **By:** Fungusfriend

### Workshop page: companion link says "Workshop page"

- **Date:** 2026-12-24
- **Decision:** The companion line names Snack, Dine, Gorge as plain text, followed by a link with the text "Workshop page".
- **Reason:** On snack-dine-gorge's Workshop page, Steam showed the full URL instead of the name when "Sip, Gulp, Chug"
  was the text of a link to a Steam page. "Snack, Dine, Gorge" has the same pattern, so it would probably fail too.
- **Rejected:** The name without its commas as the link text (gets the mod's name wrong).
- **By:** Fungusfriend (wording suggested by Claude)

### Mod options: one help text below the sliders

- **Date:** 2026-12-24
- **Decision:** One always-visible help text below the three sliders (`addDescription`) explains them all, instead of
  one below each slider. The "Reset to defaults" button stays as it was.
- **Reason:** Text between the sliders took up a lot of vertical space.
- **Rejected:** A help text below each slider; the one help text above the sliders (tried first).
- **By:** Fungusfriend

### Workshop page: no note about untested lag

- **Date:** 2026-12-24
- **Decision:** "Not yet tested with several players at once or over a laggy connection" is removed from the known
  issues and limitations.
- **Reason:** It only says whether the mod holds up against lag, an outside influence. Handling lag is up to the base
  game's code; the mod doesn't specifically guard against it.
- **Rejected:** Narrowing the note to several players and a constantly slow connection (suggested by Claude).
- **By:** Fungusfriend
