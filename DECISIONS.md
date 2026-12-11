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
- **Decision:** Chug, Gulp and Sip replace the All, 1/2 and 1/4 drink options, and each drinks a fixed amount in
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
