# Social Time Monitor — review pack

Written for the product owner. First written 18 November 2026; audited
and re-levelled 25 November (see below). One page of truth about what
the repository contains and how sure we are about each part.

## State at 29 November (read this first)

The app has now been **driven, not just photographed**. Three new
kinds of evidence, all from GitHub's Mac (Xcode 26.6):

1. **It compiles for a real iPhone** — the device architecture, in
   both debug and release (`device-compile` on `ci-logs/STATUS.txt`).
2. **The real app runs** (no sample data) in the simulator: first
   launch, onboarding, the empty states and the access banner — six
   live captures, the process alive after each.
3. **30 automated UI tests pass** — 13 tap through the demo screens
   (tabs, rows, period tabs, day focus, target sheet, switches,
   onboarding, persistence) and 17 drive the real app (L1–L8: first
   launch, empty states, target, daily/weekly conversion, master
   switch, Settings, Diagnostics, amber point, relaunch; A1–A4: the
   alert switches; R4–R13: the code-review fixes). 164 unit tests.
5. **A whole-app code review (30 November)** found thirteen faults
   in the paths a simulator cannot reach; all are fixed — the table
   is at the top of `PROGRESS.md`.
4. **Alerts, each on its own switch** (30 November, at the owner's
   request): Settings → Alerts — `docs/alerts.md` says what each does
   and what is proven.

Running the real app found six faults that screenshots of the demo
could never show; all six are fixed (`docs/first-run-trace.md` §5.6).

What is still unproven is unchanged and needs the iPhone: real Screen
Time access, real usage figures, alerts (Gates A–D).

## Audit of 25 November

**The last successful cloud build was 18 November at 11:13 (`337203d`,
run 19). Since then 50 Swift files changed — the ten visual fixes, the
extra demo states and the whole Summary page — and none of it had been
through a compiler.** The capture branch held no screenshots of the
current code. This file's earlier levels overstated four features as
"screenshot" from captures of code since rewritten or removed.

State now (26 November, the close): every screen compiles (builds
green through run 39) and **the full 36-capture manifest verified —
every marker matched, no crashes, no duplicates (screens run 40,
NOTE.txt clean).** Visual reviews passed rounds 3–6; the last few
captures (Settings, the hourly Daily chart, the accessibility pair)
await your final eye-check. What remains unproven is everything that
needs a real iPhone: the Screen Time data itself, the alerts, and
interaction inside Apple's sealed usage view (Gates A–D).

## Corrections after review (18 November)

The first screenshot claim was wrong and is corrected here. A manual
review of the first captures found (18 November):

1. Only two of five screens were really captured — Home, All apps and
   dark Target were identical pictures of onboarding card 1; the demo
   routing never skipped onboarding or selected a tab.
2. The "onboarding" captures showed the iPhone home screen: the app
   crashed there (a missing environment in one demo route).
3. The daily bar chart merged days that share a weekday initial
   (T/T, S/S), drawing five bars for seven days — in the real app, not
   just the demo.
4. Alerts could repeat: monitoring restarted on every launch with
   nothing recording which alert had already been sent.
5. Weekly mode disagreed with itself: rolling 7 days on Home, a calendar
   week in alerts, and daily alerts firing alongside weekly ones.
6. Monitoring start-up errors were silently swallowed.
7. The two CI workflows overwrote each other's results on `ci-logs`
   (how one build's verdict disappeared).
8. This file overstated three features (R5, R11, R16) as
   screenshot-verified when only App detail (R15) had earned it.

Fixes F1–F9 in `06-FIXES-AFTER-REVIEW.md` address all eight; the
screenshot workflow now verifies every capture itself (screen marker,
process alive, no duplicate checksums) because GLM cannot see images.

## Audit of 27 November (the no-cloud round)

Parts 1–5 of `12-NEXT-WITHOUT-CLOUD.md` landed **locally verified
only** — the cloud has published nothing since 26 November 16:45, so
nothing after `d165792` has been compiled remotely: the Diagnostics
screen and its report, the Part 2 fallbacks (context codec, single
rows, host-driven focus, history gating, alerts kill switch), and the
S-round Settings fixes. Everything else (through screens run 40)
keeps its proven level. The first plain push when the cloud returns
settles these rows.

## What works, and how sure we are

Levels, lowest to highest: **compiles** (built on GitHub's Mac with
Xcode 26.6, simulator and device architecture), **tested** (unit tests
pass), **screenshot** (rendered in a simulator), **behaves** (a UI
test taps it and checks the result — demo screens, or the real app
where marked *live*), **unverified on device** marks what only an
iPhone can settle (everything Screen Time).

| # | Feature | Level (29 Nov) |
| --- | --- | --- |
| R1 | Choose apps via Apple's picker | compiles; the empty state and its "Choose apps" button behave (*live*, L2); the picker itself unverified on device |
| R2 | Per-app on/off switch (App detail) | behaves (demo: the switch flips, test 6); its effect on real rows unverified on device |
| R3 | Master switch (Target tab) | behaves (*live*: off → Home "Paused", on → back, L5; demo test 10); stopping real monitoring unverified on device |
| R4 | Usage statistics per app and combined | behaves (demo: period tabs and day focus change the figures, tests 3, 4, 8); live data unverified on device |
| R5 | Charts: ranked donut, daily bars, hero bars | screenshot — captured in both appearances, verified by the round 3–6 reviews |
| R6 | Overall target, daily or weekly | behaves (*live*: stores, converts 2h a day ↔ 14h a week, survives relaunch — L3, L4; demo tests 9, 13) + tested |
| R7 | Colour zones green/amber/orange-red | behaves (demo: a 2h target turns Home to "Over target", test 9; *live*: the amber point moves the caption and persists, L8) + tested |
| R8 | Weekly average logic | tested |
| R9 | Alerts, each on its own switch (limit 75/100, extra steps 50/90, over-target 125/150, per-app, sound, break through Focus, block apps at the limit) — `docs/alerts.md` | tested (rules) + behaves (*live*: every switch, the master gate, the block's release, across a relaunch — A1–A4) + compiles for the device; a banner or block actually firing is unverified on device |
| R10 | Privacy: everything on the phone | compiles; privacy manifest + documents written |
| R11 | One-minute setup with presets | behaves (*live*: first launch opens card 1, the last card stores the target and lands on Home — L1, L7; demo test 12); the permission prompt unverified on device |
| R12 | Access health check + banner | behaves (*live*: the banner shows above the title without covering it, Settings reads "Off" / "Needs access" — L2, L6); granting access unverified on device |
| R13 | Evening and Sunday recaps | compiles; unverified on device |
| R14 | Optional per-app targets | behaves (demo: the sheet saves and the hero follows, a row removes — tests 5, 11) + tested; with real apps unverified on device |
| R15 | App detail screen | behaves (demo: a Home row opens it, back returns, tabs, day bars, sheet, switch — tests 2–6) |
| R16 | **Summary page** (ranked donut, share cards, period tabs, day pills, focus) | behaves (demo: card focus and day pills, tests 7, 8; *live*: the empty page explains itself, L2) |
| R18 | Gate A diagnostics (debug) | behaves (*live*: opens from Settings, host rows honest in the simulator — L6, `live-diagnostics-dark.png`); excluded from release (release device build green); fallbacks parked |
| R17 | Focus effect (donut segment ↔ card, centre cross-fade) | behaves (demo: tap focuses, tap again clears — tests 4, 7); Core logic tested |

Plus the Core unit tests (cloud build) and the full capture manifest
with the live set — `NOTE.txt` on `ci-logs` is the evidence (markers,
checksums, no crashes).

Honest limits of "behaves": the demo detail's target and switch are
local to that screen (the sample app has no real token), so the demo
tests prove the controls, not their knock-on to Home rows; and nothing
here touches real usage data.

## Summary-page decisions GLM took as defaults (08 plan §11)

One line each; change any answer and the change is small:

| Decision | Default | Consequence if changed |
| --- | --- | --- |
| Where the page lives | Replaces All apps as the Stats tab, renamed Summary | a fourth tab needs RootTabs + spacing rework |
| Yearly tab | Hidden until a device shows a year of history | a greyed tab needs one flag flip (B7 switch) |
| App colours | **By the user's row order (position)** — X2 (round 4) reversed the earlier default: rank colouring made the same app change colour from tab to tab | by rank, largest first |
| Underline bar on the active tab | share of the period elapsed | share of target used would move it inside the report |
| Day pills | tap = that day, Daily view | pills on every period = one showsDayPills flag |
| Fonts | system font | Space Grotesk needs bundling + licence note |
| Red/yellow/green as app colours | kept, Summary only | non-zone hues = new Rank colour values only |
| Skin tokens | applied to every screen | Summary-only = revert five view colour calls |
| Footer strip from the mock | left out | shown = one view above the tab bar |
| App name | Social Time Monitor | rename = bundle ID stays, display name + docs |

## Decisions GLM made on your behalf (ASSUMED, project-wide)

| Decision | Default used | The alternative |
| --- | --- | --- |
| Amber zone | On, from 75% of target | green and red only |
| App name | Social Time Monitor | your choice |
| Organisation ID | `YOURORG` placeholder everywhere | tell GLM your `com.x` |
| Websites (Safari) counted | No (research verdict: app-only v1, opt-in domains v1.1) | add web-domain tokens |
| Recaps | Off until switched on | On |
| Per-app alerts | Out of scope for v1 | later |
| Pricing, launch countries | Left open | your call before listing |
| Neutral app-row bar scale | Fixed 60-minute reference (matches the mock within 0.4 pt) | not reachable inside a single-app report |
| Donut month caption | Hidden for Month | approximate monthly allowance |
| App icon | Placeholder ring gauge (`tools/make_icon.swift`) | your artwork |
| UK day boundary | `AppCalendar.uk()` (Europe/London) drives Summary | device-local time |

## Where to look

- **Screenshots**: the repo's `ci-logs` branch → `screenshots/`
  (the full manifest plus the six `live-*` captures, 29 November).
- **Test results**: `ci-logs` → `uitests/SUMMARY.txt` (one line per
  test) and `STATUS.txt` (one line per workflow run).
- **The design canvas**: `design/reference/` and `SKINS/*/screen.png`.
- **Build history**: the repo's Actions tab; last green run 19
  (`337203d`, 18 Nov); run 24 (25 Nov) restarted the series.
- **Everything else**: `PROGRESS.md` (top section = 29 November run),
  `docs/unbuilt-review.md` (all 50 files), `09-AUDIT-AND-NEXT.md`.

## What could not be done, and why

1. **Nothing is proven on an iPhone.** The 2016 build Mac tops out at
   macOS 12; every device gate stays open. The no-new-Mac route is
   ready and waits on Developer Program membership
   (`docs/owner-steps.md`: cloud-signed build, install, Diagnostics
   report). The device workflow was run without secrets on 29 November
   and stops cleanly saying so.
2. **Visual comparison of screenshots** — GLM has no image input (also
   why the PDF and jpg renders went unread).
3. **VoiceOver and largest-text walkthroughs** — labels are in place;
   proving them needs hands on a device.
4. **App Group reads from the report extension** — the code path exists;
   Apple's sandbox drops extension *writes* by design, reads are
   expected to work but are proven only at Gate A.

## What you need to supply, in order

1. **A build Mac** (2018+ Intel until April 2027, or any Apple silicon).
2. **Apple Developer Program** membership; then `docs/portal-steps.md`
   (bundle IDs, App Group, Family Controls requests — answers
   pre-drafted in `docs/AppStore/family-controls-request.md`).
3. **Your organisation identifier** — GLM replaces `YOURORG` in one
   pass.
4. **Decisions** on every ASSUMED row above (both tables).
5. **An iPhone** on iOS 17.4+, ideally a second on the newest iOS, for
   `docs/device-checks.md` (Gate A; checks A1–A24) and the matrix in
   `03-ENGINEER-CHECKLISTS.md` §11.

## Gate A, step by step

`docs/device-checks.md` has the full table; `docs/gate-a-card.md` is the
one-page version. In short: allow access, pick two or three apps, use
one for five minutes, then check that Home's total matches Settings ›
Screen Time, that removing an app removes its time, and that changing
the target recolours the bar and moves the marker. Record the result in
`PROGRESS.md` — Gates B–D follow the same pattern.
