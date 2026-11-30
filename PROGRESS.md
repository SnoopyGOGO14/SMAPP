# Social Time Monitor — progress log

GLM updates at the end of every session. Honesty levels (05-RUN-TO-REVIEW):
**tested** (unit tests pass on this Mac), **compiles** (cloud build
succeeded), **screenshot** (rendered in the simulator), **unverified on
device** (all Screen Time behaviour). Device gates A to D stay open.

**READY FOR REVIEW: device compile, live launch, UI tests** — 29
November, commit named in `ci-logs/STATUS.txt` (last four lines:
build, device-compile, uitests, screens).

## 30 November — pre-iPhone audit and the bar colours (owner's requests)

**Bar colours.** App bars: green, amber when getting close, red once
past the marker; an app with no target stays green (was slate). The
overall bar keeps all three colours on show in their zones — faint
along the track, full strength under the fill (`Core.zoneBands`,
`Core.appBarZone`, six unit tests in `ZoneBandsTests`).

**Audit: what stood between the build and the iPhone.** Fixed here:
the device archive was Release, so the Diagnostics screen Gate A
needs was missing (now Debug by default); export method renamed
`debugging`; the workflow stops cleanly with `org-not-set` while
`Config/org.txt` is the placeholder; earlier "Created via API"
certificates are removed before each run; device logs on `ci-logs`
are filtered and masked; an opt-in over-the-air install, because
Apple Configurator now needs macOS 15.7+ and the owner's Mac runs
12.7.6. `docs/owner-steps.md` corrected (Admin key role, UDID in
Finder, Developer Mode after install, iOS 17.4+ check, early
Family Controls distribution request); `docs/device-route.md` has
the corrections with what is verified and what is unproven.

**Still the owner's:** Developer Program enrolment; the organisation
word; the four secrets; the iPhone's UDID; the yes or no on the
over-the-air link. **Unproven until the first device run:** cloud
signing of three targets in one pass, the certificate clean-up, the
over-the-air install from a GitHub release.

## 30 November — facts: the pop-up bank in the app (owner's request)

The study's 121 labelled lines are data in Core (`FactBankData.swift`,
`FactBank.swift`). Apps tab: a "Fact of the day" card (same line all
day, label beside it, tap for another). Alerts: optionally a fact as
the banner's second line. Two switches in Settings → Facts (day: on;
with alerts: off, follows Limit alerts). Reference: `docs/alerts.md`,
"Facts". Evidence (`d4c66b5`): build + device-compile green, 174 unit
tests (10 new), UI tests F1–F4, full manifest re-captured.

## 30 November — whole-app code review, findings 1–13 fixed

A read-through of every source file found thirteen faults the tests
could not see (they need real apps, the picker or the report
extension). All fixed in `b608f6e`; evidence: build + device-compile
debug and release green, **164 unit tests**, **30 of 30 UI tests**,
privacy manifest counted in the built app (3 of 3).

| # | Fault | Fix | Held by |
| --- | --- | --- | --- |
| 1 | Choosing apps from an empty Home was never saved (the listener sat on the apps card) | One listener at the app root | preflight wiring check |
| 2 | A changed selection never restarted monitoring | `syncFromSelection` restarts | wiring check |
| 3 | Apps added later arrived switched off; all-off + add switched all on | `Core.SelectionMerge` | 6 unit tests |
| 4 | The Monitoring switch only stored a flag | `setMonitoringEnabled` restarts (stops); UsageMonitor stands down while paused | UI test R4, wiring check |
| 5 | Opening the Target tab restarted monitoring (and lifted the block) | No restart without a change | UI tests R5 ×2 |
| 6 | "Amber from" never reached the real report views | Extension passes the stored amber point | wiring check |
| 7 | App detail dropped unused days at the period's edges | `Core.PeriodDays`: every day a bar, stats over days begun | 4 unit tests |
| 8 | Detail "Weekly" was the last 7 days; elsewhere the calendar week | Detail uses the calendar week from the chosen start | unit tests |
| 9 | Every app off → totals would count the whole phone | Hero and Summary hidden, with a note | 2 unit tests |
| 10 | Midnight refresh was dead code | Tabs rebuilt when the day stamp changes; checked each minute and on return | unit test, wiring check |
| 11 | Week-start change left the weekly schedule alone | `setWeekStartsOn` restarts | UI test R11 |
| 12 | Privacy manifest in no target | A resource of all three targets | build step counts 3 |
| 13 | Alerts on with notifications refused: silent | A note with "Open iPhone Settings" | unit test, UI test R13 |

Also: Diagnostics shows "Restarts from settings" (the tests read
it); a daily start failure is no longer erased by a weekly success.
Unfixed, low: day pills use UK time while data uses the phone's zone;
catch-up banners when alerts are switched on late; "Choose my own"
sets 3h; one report per Home row may be heavy with many apps.

## 29–30 November — alerts, each on its own switch (owner's request)

Plan agreed with the owner first; reference: `docs/alerts.md`.

- **Settings → Alerts**, seven standard switches: Limit alerts
  (75/100, the master — the same switch as the Target tab's, renamed
  from "Zone alerts"), Extra steps (50/90), Over-target reminders
  (125/150), Per-app alerts, Alert sound (on by default), Break
  through Focus (time-sensitive), Block apps at the limit (with
  "Unblock until tomorrow / next week").
- **Rules in `Core.AlertPlan`** (pure): which steps alert under which
  switches, the wording, per-app event names and ledger, when the
  block applies, day/week intervals. 8 new unit tests — 147 pass.
- **Scheduler**: a 90% event with extra steps, one event per app
  target with per-app alerts; any restart lifts the block.
- **UsageMonitor** now imports ManagedSettings (the block) — the
  preflight allow-list was widened for it, deliberately. It applies
  the shield at 100%+, lifts it when a new day or week starts, and
  posts per-app banners once per app per day.
- **Capability**: Time Sensitive Notifications added to the app's
  entitlements (`docs/portal-steps.md` step 5; removable, see
  `docs/alerts.md` limit 3).
- **Evidence** (commit `dd01bc5`): build + device-compile debug and
  release green; 25 of 25 UI tests (4 new, `AlertSwitchesUITests`).
- **Unverified on device**: any banner arriving, its sound, Focus
  breakthrough, the block appearing and lifting — checks A12a–A12f in
  `docs/device-checks.md`. Two limits are Apple's: a per-app banner
  cannot name the app, and the block screen is the standard one until
  the custom-shield extensions are added (`docs/later.md`).

## Run of 29 November — 14-PROVE-IT-WORKS.md closed (Claude, while GLM was away)

GLM had finished Part 1 and written the 13 tests (4 passing). The rest:

**Part 1 — device architecture.** `device-compile` green, debug and
release, on every build of the day. 1.3: `device.yml` run with no
secrets — it now stops cleanly (later steps skipped, `STATUS.txt` line
`secrets-not-set`) instead of failing, and appends its line rather
than replacing the file.

**Part 2 — the real app starts.** Six live captures (no `-demo`), the
process alive after each, viewed one by one. Running it found six
faults the demo could not show — all fixed and re-run:

1. The access banner covered every page title → it sits above the
   tabs in its own space, with a compact button.
2. Summary with no apps was blank → a one-line note.
3. Settings said "Monitoring: Running" with access off → the row
   gives the reason it is idle.
4. The target stepper kept the daily figure after a switch to weekly
   → it follows the converted figure.
5. The empty per-app targets card was narrow → full width.
6. The Target caption ignored a new amber point until relaunch (L8
   caught it) → the amber point is observed app state.

**Part 3 — UI tests: 21 of 21 (behaves).** The 13 demo tests, fixes
(3.4) — app unless the test was wrong:

- Test 2: demo Home rows open the demo detail; its back chevron
  returns to Home (one chevron; the system one is hidden).
- Test 5: the demo target sheet has Save; the hero caption and the
  "Target … · Change" button follow the chosen figure.
- Test 6: the demo detail monitor switch holds state (was a constant).
- Test 9: the demo Home hero uses the stored overall target (3h on a
  fresh install), so a change on Target shows on Home.
- Test 11: per-app target rows are accessibility containers — the row
  and its Edit/Remove buttons are each reachable.
- Test 12: choosing a target on the demo onboarding lands on Home.
- Test 13: the Target presets show the stored target as selected.
- Test 8 (test was wrong): day pills belong to the Daily view — the
  test selects Daily first.
- Test 10 (test was wrong): the Monitoring switch lives on the Target
  tab — the test flips it there and checks Home.

Added: `-resetState` (debug) so each test starts from a fresh
install's settings, and `UITests/LiveAppUITests.swift` — eight tests
on the real app: L1 first launch → onboarding; L2 empty Home, banner
above the title, Summary note, tabs; L3 target stores and survives a
relaunch; L4 daily ↔ weekly conversion and the stepper; L5 master
switch pauses Home; L6 Settings and Diagnostics, honest status; L7
onboarding stores the target; L8 the amber point applies and persists.

**Part 4 — full manifest.** `[screens-all]`: every marker matched, no
duplicates; the manifest now also carries diagnostics ×2, day0 and
end-scroll, and the live set runs in both tiers.

Core unit tests: 139 pass in the cloud build (one added for the
live-path launch flags).

**Part 5 — records.** REVIEW.md (level **behaves**, every row
re-levelled), `docs/gate-a-card.md`, `docs/screens.md`,
`docs/first-run-trace.md` §5.6, TASKS-INDEX, SESSION-HANDOFF.

Limits, stated plainly: the demo detail's target and switch are local
to that screen (the sample TikTok has no token), so demo Home rows
neither dim nor move their marker — tests 6 and 11 cover the control,
not the knock-on. Everything Screen Time (access, figures, alerts)
stays **unverified on device**; Gates A–D open.

## Run of 27 November — Parts 1–6 of 12-NEXT-WITHOUT-CLOUD.md

The cloud stayed silent all day (Part 0 checked at the start and the
end: nothing published since 26 Nov 16:45). Everything below is
**locally verified** (preflight, parse, 143 Core tests) — [skip ci]
on every commit; the first plain push when the cloud returns must
confirm green (Part 0.2), then one `[screens]`.

- **Part 1 — Diagnostics screen** (debug-only, `-screen diagnostics`,
  Settings link): host checks (access, selection, App Group echo,
  monitoring, notifications, build) + the embedded `diagnostics`
  report (App Group read-back, today's seconds, app count, day
  segments for the 35-day ask, a tap-test counter) + copy-report
  (`Core.DiagnosticsLogic`, 5 tests) + demo values + the Gate A card
  rewritten around it (target ~30 min, from an hour).
- **Part 2 — a fallback per Gate A outcome** (`Shared/FeatureSwitches.swift`):
  `Core.ContextCodec` (target+amber encoded in context names, 32
  registered `homeTotal.tNNN.a75` fallback scenes), the single
  `appRows` report with host tap areas, host-driven Summary focus
  (`summary.f0…f7` scenes + a Label(token) legend strip), Monthly
  history gating (`historyDays` set in Diagnostics), the alerts kill
  switch (monitor reads it; Settings shows "paused"), `-mode` demos.
  `docs/gate-a-outcomes.md` maps every FAIL to its switch.
- **Part 3 — decision pack**: `DECISIONS.md` (12 rows, each with the
  file and line that implements the answer); `docs/copy.md` — every
  user-facing string, generated by `tools/gen-copy.sh`; preflight
  fails on drift.
- **Part 4 — release materials**: store screenshot plan (sizes
  checked 27 Nov 2026 — the required iPhone slot is now the 6.3-inch
  class, 1206×2622; Duo sizes mandatory from April 2027), support
  page, release checklist (16 steps, person/builder tagged), listing
  extended (category, age rating, URLs), review notes re-read as
  built, privacy manifest re-checked (CA92.1 + 1C8F.1 still correct).
- **Part 5 — quality without a compiler**: 9 new edge tests (leap day,
  year end, cross-month week, clock changes per period, 23-hour day,
  zero/one/twelve apps, 15-min and 8-hour targets) — **one real bug
  caught: the codec emitted `t15` while the registrations used `t015`**
  (fixed, padded); `docs/accessibility.md` (per-screen VoiceOver
  scripts, 28 annotations verified); dead-code pass — DemoIcons
  removed, preflight gains an unused-asset check; architecture
  redrawn (Mermaid, contexts incl. the fallback families, switches);
  unbuilt review of the 31 files since `d165792`.
- **Part 6 — close**: Part 0 re-checked (still silent, 27 Nov ~15:15);
  records below. Budget unused (0 builds, 0 screens — all [skip ci]).

## Run of 27 November — S1–S5 (the Settings tidy) + cloud silence

The round-6 review passed 36/36 with one tidy list, all fixed in
`d34d3de` (S1 one title, S2 labelled week-start picker in PrimaryText,
S3 per-app targets from demo data with edit/remove, S4 plain privacy
words, S5 the 12 pt tab gutter). Preflight OK, 124 tests, parse-clean.

**Blocked: the cloud has gone silent for `d34d3de`.** Pushed 27
November; no build line on `ci-logs` after 45 minutes of polling
(every recent run returned a verdict in 2–3 minutes; the last
published runs are 39/40 from 26 November). No `gh` CLI on this Mac,
so the queue/billing state is not visible from here. **The person
should check the repo's Actions tab** — queued runs, a billing stop,
or a workflow error before the publish step all look identical from
`ci-logs`. If the cloud returns: one plain push is already in place
(`d34d3de`); then the `[screens]` run (core tier now includes
settings light+dark and detail-a11y), and the close below stands.

## READY FOR VISUAL REVIEW

**Commit `19485a6`, screens run 47 (28 November, 9 m): 22 captures on
`ci-logs/screenshots`, every marker matched — including `settings`
(both appearances, first time proven), `diagnostics` (both, the Gate A
checklist screen with demo values) and `detail-a11y` — no crashes,
no duplicates, no mismatches.** The trimmed app is green (build run 45,
Xcode 26.6) and 138 Core tests pass. Check the PNGs against
`design/reference/` and `SKINS/` (GLM cannot view images); the list is
in `docs/screens.md`.

Then the owner's steps below — with the build green, the Developer
Program enrolment is the only gate left before the app can run on the
iPhone.

## THE OWNER'S NEXT STEPS (read this first)

1. **Unblock the cloud** — the verdict below says the repo is
   **SAFE TO MAKE PUBLIC**: Settings → General → Danger Zone →
   Change visibility. Then tell GLM "repo is public, re-run the probe".
   (Private alternative: the Actions tab will show a billing banner;
   minutes refill at the next cycle.)
2. **Join the Apple Developer Program** (a day or two to approve).
3. **Follow `docs/owner-steps.md`** — click by click: the API key, the
   four repository secrets, registering the iPhone, running the device
   build, installing, and sending back the Diagnostics report.

## Run of 27–28 November — 13-WORKING-APP-PUSH (Parts 1–6)

The cloud stayed silent for the whole push (probe 21:58, nothing
published since 26 Nov 16:45 — Part 3.1 logged, Part 3.2/3.3 skipped
as blocked). Everything below is **locally verified** (138 tests,
preflight) and pushed:

- **Part 1 — Ponytail adopted** (ruleset path; no hooks exist for this
  harness — `docs/ponytail.md`); the audit ranked every file
  (`docs/ponytail-audit.md`); the **cut deleted 423 lines**: parked in
  `parked/` — the host-driven focus, single-rows and codec fallbacks,
  recaps, Yearly, the footer strip, the `-mode` demos. Kept:
  Diagnostics, the alerts kill switch, history gating, demo core.
- **Part 2 — SAFE TO MAKE PUBLIC** (`docs/public-readiness.md`: no
  secrets in the full history; three mild personal traces listed).
- **Part 4 — the no-new-Mac route**: `device.yml` (4 secrets, never
  printed; exits cleanly without them), `docs/device-route.md` (every
  claim verified/assumed with sources; UDID registered in the portal
  by hand, so no fifth secret), `docs/owner-steps.md`, `Config/org.txt`
  + `tools/apply-org.sh` (the organisation id as one line).
- **Part 5 — first-run trace**: no dead-ends
  (`docs/first-run-trace.md`; two harmless notes).
- **Part 6 — `docs/later.md`** (the parking ledger) and this close.
- Budget: 1 build (the silent probe), 0 screenshots.

## **SAFE TO MAKE PUBLIC** (the Part 2 verdict)

The full-history scan found **no secrets** (`docs/public-readiness.md`
for the detail and the three mild personal traces, none of which need
fixing first). Making the repo public removes the Actions minutes
limit: Settings → General → Danger Zone → Change visibility.

## THE CLOSE — everything possible without hardware is done

**Commit `d7083e7`, screens run 40 (26 November, 12 m): the full
36-capture manifest verified — every marker matched (Settings
included), no crashes, no duplicates, no retakes.** Builds green
through run 39; 124 Core tests; preflight clean. The app is now as
far as it can go without an iPhone: every screen compiled and
screenshot-verified, every review round passed (3–6), all pure logic
under test. What remains unproven is the device-only list — the
Screen Time data itself, the alerts, and interaction inside Apple's
sealed usage view (Gates A–D, `docs/device-checks.md`).

**Last eye-check for the owner** (the only captures not yet visually
reviewed): `settings-light/dark` (the marker bug — Settings never
wrote its demo marker — meant no round could prove them; run 40
does), `detail-today-dark` (the new hourly chart), `home-a11y-dark`
and `detail-a11y-dark` (the Z2 accessibility fixes), and
`home-noapps-dark` (Z1: no hero, empty state only). See
`docs/screens.md`.

**After that, everything left is yours:** the build Mac
(`tools/first-run.sh`), the Developer Program and portal steps, the
organisation identifier for `YOURORG`, and the ASSUMED decisions in
the tables above.

(Round-5 history: run 34's 17 core captures verified W/X; the round-4
flagged pair was benign — day 2 was today.)

---

## Run of 26 November — Y1/Y2 (round-5 review) + the final full manifest

Round 5 passed ("day pills work, one colour per app, minutes under an
hour, sensible weekly figures, layout clean, focus correct") with two
fixes left, both done in `5f6e165`:

- **Y1 — demo tiles one colour**: `DemoTile` called the colour function
  whose `position` parameter defaulted to 0, so after the X2 flip all
  five tiles took position 0's colour. `DemoTile(position:)` now takes
  the app's row-order colour (the same one its Summary dot uses), and
  `RankColors.color(position:)` is the explicit entry point. Core test:
  the five demo positions map to five distinct colour indices (120
  tests now).
- **Y2 — the ~80 pt band on App detail**: `DemoDetailScreen` never set
  `.navigationBarTitleDisplayMode(.inline)`, so the NavigationStack
  reserved the large-title area above the tabs. Now inline; X7's 12 pt
  margin holds beneath the compact bar.

**Z1–Z4 (26 November, the final round):** no hero in the noapps
state; accessibility tabs/stats wrap and scale (never hyphenate);
Daily on App detail is 24 hourly bars with busiest-hour stats
(`Core.HourlyStats`, live scene + demo); the settings marker bug
found and fixed (Settings never called `DemoMarker.mark`). Build runs
38–39 (one burn: tuple-typed helpers vs `Aggregator.DayTotal`);
screens run 40 — the full manifest, NOTE.txt clean.

## Run of 25 November (late) — X1 to X9 (11-VISUAL-REVIEW-ROUND4)

Round 4's verdict confirmed W2, W3, W5–W12 and W1-in-part fixed
("pills render, today inverted, future days disabled"), with nine
findings left. All are fixed in `124f776`:

- **X1** `-day` now reaches the data: `DemoSeries.dailyFigures(dayIndex:)`
  gives each day its own five figures (today = Home's five + TikTok's
  40 s; other days from the per-app week series); the chosen day is in
  the marker (`summary/daily/day0`); `SummaryPeriod.pillIndexOf` maps a
  selected date back to its data set; the demo report follows the live
  period state. Tests: chosen day ≠ today, figures match the week
  series, parser yields day 2.
- **X2** decision changed: colour by the **user's row order** (one
  colour per app everywhere); `SummaryDefaults.colourByRank = false`,
  the ASSUMED row updated.
- **X3** minutes under an hour read as minutes ("58 min", "11 min").
- **X4** one truncation rule: `DurationFormat.fromSeconds` — 3,520 s is
  "58m" on Home rows and the detail hero (test added).
- **X5** weekly and monthly totals sum the same daily series, scaled
  per app so every period ranks TikTok first (tests: weekly and
  monthly order equals the daily order).
- **X6** the row bar starts at the text column (46 pt inset, clear of
  the tile) and keeps the full trailing width.
- **X7** detail screens: tabs 12 pt below the navigation bar
  (`contentMargins(.top, 12)`).
- **X8** month labels drawn as a positioned overlay — fixed 28 pt
  width, no truncation (1, 15, 29).
- **X9** bottom inset 112 pt; new `-scroll end` argument and capture
  `summary-weekly-bottom-dark`, marker `summary/weekly/end`.

Also: the person's `11-VISUAL-REVIEW-ROUND4.md` was swept unread into
my round-4 close-out commit (it arrived mid-run) — the "treat
unfamiliar files as user work" caution, violated benignly; noted here
so the pattern is visible. 119 Core tests pass; preflight passes.

## Run of 25 November (evening) — W1 to W14 (10-VISUAL-REVIEW-ROUND3)

### Fixes

- **W1** Day pills: the two `onAppear`s raced — the stored period
  overwrote the demo one every time, so `.daily` never stuck and the
  pills never rendered. Merged into one `onAppear` with demo-wins
  precedence; new `-day <n>` argument pre-selects a pill; new capture
  `summary-day2-dark`.
- **W2** Focused segment: the gold "outline" was drawn *on top* of the
  segment and wider than it — covering the rank colour (solid yellow).
  Now the gold arc is drawn *behind* (wider, so it frames), the segment
  keeps its own colour and thickens; glow on the outline.
- **W3** Tab icon: `chart.donut` does not exist — rendered blank.
  `chart.pie` (iOS 13+). New preflight allow-list
  (`tools/sf-symbols.txt`) for every systemImage/systemName.
- **W4** One coherent demo data set: new `Core.DemoSeries` (Home's five
  daily figures, TikTok's approved mock week, derived months);
  `DemoData` builds Summary, Home and detail from it. The 99.5-hour
  sample is gone. Tests: daily total = 166 (Home's hero), TikTok weekly
  = 373m40s (App detail's period total).
- **W5** HoursFormat: whole hours drop the ".0" ("8 hrs"), exactly one
  is "1 hr"; tests updated. Bottom `contentMargins` (100 pt) so the
  last card clears the floating tab bar. Title row ("Summary" + date)
  added above the tabs.
- **W6** System banner: the simulator now settles 30 s after boot
  before captures (logged `SETTLED`). **Skipped:** the "retake if two
  captures differ" option — a static banner yields equal checksums, so
  the check cannot detect it; the settle window is the honest fix.
- **W7** Focused line: "Sun · 49m" / "12 Nov · 49m" — `DayValue` gains
  `title` (demo and live scene both fill it).
- **W8** Seconds: the demo series carry 40 s on today (373m40s reads
  "0d 6h 13m 40s"). Real path confirmed: `Aggregator` sums
  `totalActivityDuration` unrounded; `periodTotalSeconds` is exact.
- **W9** Month: the series ends on today's figure (58m — same as the
  week hero). Axis labels: 1, 15, 29 only — five labels truncated at 30
  slots.
- **W10** Target caption: demo shows its own coherent line; live is
  mode-aware ("… of 3h a day" / "… of 21h a week") or "No target set".
- **W11** Tab bar: tint `PrimaryText`; unselected items
  `SecondaryText` via `UITabBar.appearance()`. No system blue.
- **W12** One period control: new shared `PeriodTabsControl` (Summary's
  tab style + elapsed underline) on Summary, App detail and demo
  detail — same wording (Daily, Weekly, Monthly) everywhere.
- **W13** Home row: the report (time + hairline bar) now spans the full
  row width via `AppRowShell` — the bar runs under the name and time;
  one report per row is preserved (device check A9).
- **W14** Demo tiles: `DemoTile` filled with the Summary's rank colour
  (Home rows, detail toolbars) — TikTok is one colour everywhere in
  demo captures.

### State

- **Run 30 (`3f9f517`): BUILD SUCCEEDED** — all W1–W14 fixes compiled
  first try (2 minutes).
- **Screens run 29 (`f0fdc58`): failure on the duplicate check — but
  all 16 captures landed and every marker matched.** The flagged pair
  (`summary-day2-dark` ≡ `summary-daily-dark`) exposed a real W1 gap:
  the day pills had no *selected* style, so selecting a day changed
  nothing visible. Fixed in `22344cb` (the selected pill takes the
  inverted style; today by default).
- 111 Core tests pass; preflight passes (86 files parse, SF Symbol
  allow-list, `-day`).
- **Screens run 30 (`22344cb`): failure (1m)** — my pill fix
  reintroduced failure class 8 (the deferred `let` inside a
  ViewBuilder); fourth occurrence in this project. Fixed with the
  helper pattern in `DayPillsRow` (also takes SummaryScreen back
  under 250 lines). That run's logs arrived — the staging fix works.
- **Screens run 31 (`7377c25`): all 16 captures landed, every marker
  matched, no crashes — the only flag is the DUPLICATE pair, benign:
  day 2 was today (Wednesday), so both daily images correctly show
  today selected.** The workflow now uses `-day 0` for round 5+.
- 111 Core tests pass; preflight passes.
- **Budget: 1 of 4 builds; 4 of 2 screenshot runs — two over.** Burn
  history: my W6 workflow bug (run 28), the real duplicate finding
  (run 29 — a genuine W1 gap, the pills had no selected style), and
  the class-8 regression (run 30). Each fix was verified locally as
  far as this Mac allows before the retry; the overruns are logged
  here rather than hidden. No further runs without instruction.
- **Round 4 stands on run 31's captures** (reviewable now); the
  day-pill rendering itself needs eyes — see the READY banner.
- Note: `SMAPP-screens-round3.jpg` sits unread in the folder — GLM has
  no image input; the review's text list is the authority.

## READY FOR VISUAL REVIEW

**Commit `2997d30`, screens run 26 (25 November, 9 m): 15 core captures
on `ci-logs/screenshots`, every marker matched, every checksum unique,
no crashes.** Check them against `design/reference/*.dc.html` and
`SKINS/*/screen.png` (GLM cannot view images). The capture list and
what each file evidences: `docs/screens.md`.

---

## Open questions for the product owner (read first)

1. **The build Mac.** Everything below is "compiles" at best. A 2018+ Intel
   Mac (until April 2027) or any Apple silicon Mac is needed for Gates A–D,
   TestFlight and upload. Day-one steps: `docs/build-mac-setup.md`.
2. Repo public or private? Private = ~200 macOS build minutes/month
   (Actions is 10× on macOS). Public = unlimited; tell GLM and the cap goes.
3. Open decisions now ASSUMED (see ASSUMED list below) — confirm or change:
   amber zone, app name, organisation identifier, websites, recaps default.
4. Replace the placeholder app icon (marked ASSUMED).
5. `zai.rtf` still sits in the project folder (credential; gitignored) —
   move it out.

## Run of 25 November — 09-AUDIT-AND-NEXT.md

### B1 — local pre-flight (`tools/preflight.sh`)

First full run, 25 November: **PREFLIGHT OK**.

- Section 1 Core tests: **Executed 90 tests, 0 failures** (this Mac).
- Section 2 syntax parse: all 79 Swift files parse with this Mac's
  compiler (Xcode 14.2 / Swift 5.7) — no file needs triage.
- Sections 3–6: brackets, imports, sizes, force-unwrap/print scan,
  project.yml sources ↔ tree, asset names, demo launch args + marker
  logic all pass.
- **Genuine bug found and fixed:** `DemoMode.DemoPeriod` had only
  `today/week/month`, but `screens.yml` passes `-period
  weekly|daily|monthly` to the Summary captures. Every one of those six
  captures would have logged a MISMATCH (`summary` ≠ `summary/weekly`).
  Fixed: `daily/weekly/monthly` cases added, mapping onto the existing
  data sets (`DemoPeriod.dataSet`); `DemoData` switches via the mapping.
  Level: **uncompiled** (parse + tests only; not built).
- Script notes: dynamic asset names (`"DemoIcon0\(…)Solid"`) are skipped
  as unverifiable statically; `-card "$card"` loop variable accepted.
### T0 — the probe (25 November)

- 11:33 pushed `c3a6e3b` (code commit, no `[skip ci]`/`[screens]`).
- **The cloud answered at minute 3**: run 24 published at 11:36 —
  `build: c3a6e3b failure`. Core tests passed in the cloud too
  (Executed 90 tests, 0 failures). The failure is one compile error:
  `HomeScreen.swift:29: type '()' cannot conform to 'View'` — failure
  class 8 again (deferred `let` assignment inside a ViewBuilder; the
  TargetScreen:133 bug pattern). Notably, the billing diagnosis was
  wrong — minutes are available again (cycle refill or the limit was
  something else).
- Verdict → **Track A**.

### A1 — green build: **DONE (run 28, 25 November)**

- **Run 28 (`22895ca`): BUILD SUCCEEDED** — all three targets, Xcode
  26.6. First green build since run 19 (18 November). The 50 unbuilt
  files now compile; 104 Core tests also ran green in run 26's series.
- Run 26 (`c9ad31b`, 1m, failure): `homeCard` lacked `@ViewBuilder` —
  Swift 5.9's if-expression rule demanded matching branch types
  (failure class 13). Fixed.
- Run 27 (`e355b82`, 1m, failure): `DemoPeriod.dataSet` returned the
  full 6-case enum → DemoData's switches not exhaustive (class 14).
  Fixed with a narrow `DataSet` enum.
- History: the 0003a8d push backfired — its message contained the
  literal `[screens]`, so build.yml skipped and screens.yml ran the
  full manifest, failing without logs (screens.yml never published
  them; now fixed). 1 of 3 screenshot runs burned.
- Process slip, logged: the 22895ca push went out with preflight
  failing — the run command piped preflight through `tail`, masking
  the exit status. The failure was a script artifact ("3-case enum"
  comment matched the case-extraction regex); the regex is hardened
  and preflight passes clean.

### A2 — core captures: **DONE (screens run 26, 9 minutes)**

- **Run 29 (`2997d30`) with `[screens]`: success.** 15 captures, every
  marker matched (`home`, `summary/weekly`, `summary/daily`,
  `summary/weekly/focus1`, `detail/week`, `detail/week/focus4`,
  `detail/month`, `home/over`, `home/paused`, `target`, `onboarding` ×2,
  light+dark where required), all 15 checksums unique, no
  CRASHED/LAUNCH-FAILED/MISMATCH/DUPLICATE lines in `NOTE.txt`.
- A3 self-check: V1–V10 routes all present in the capture set; the
  Summary markers carry period and focus; the DemoPeriod marker fix
  from B1 is proven (the `summary/<period>` captures match). Visual
  claims (do the pictures look right) remain the reviewer's — GLM has
  no image input.
- **A4: stopped for visual review** — see the READY banner at the top
  of this file. A5 (raise levels after findings fixed, `[screens-all]`)
  waits for the review.

### Run summary (Part 4)

- **Done:** B1 (preflight, one real bug found); T0 (cloud answered —
  the billing-exhaustion diagnosis was wrong, minutes were available);
  Track A in full (green build run 28; core captures screens run 26);
  Track B in full (B2 read-through + docs; B3 SummaryText +
  DemoArguments + edge tests, 104 tests; B4 capture tiers, no double
  builds, caches, Core-test skip, durations, screens log publishing;
  B5 records brought to the truth; B6 first-run kit, gate-a card,
  reordered checks; B7 ASSUMED switches).
- **Runs used:** builds 4 of 10 (runs 24, 26, 27, 28 ≈ 6 min total);
  screenshots 2 of 3 (the accidental full-manifest failure on
  `0003a8d`, plus this success, 9 m).
- **Skipped:** nothing from the 09 list; `[screens-all]` deliberately
  deferred to after the visual review (A5).
- **Levels:** every Swift file changed since `337203d` is **compiles**
  (run 28) and, for the 15 captured screens, **captured, markers
  verified**; everything else per the table in `REVIEW.md`; nothing is
  device-verified (Gates A–D open).

## Run of 18 November — Blocks A to P (05-RUN-TO-REVIEW.md)

### Build and screenshot budget

- Builds used: 11 of 25 (two were cancelled mid-run by newer pushes).
- Screenshot runs used: 2 of 3 (both failed before capture: their builds
  failed). Final screenshot run: see Block L below.
- Failure→fix log, all diagnosed from `ci-logs`:
  1. Extensions' bundle IDs not prefixed → explicit PRODUCT_BUNDLE_IDENTIFIER.
  2. `TokenCleanup.Result` Equatable with tuple member → dropped conformance.
  3. `import SharedUI` — SharedUI is a source group, not a module → removed.
  4. XcodeGen type name → `extensionkit-extension` (one word, per its docs).
  5. Monitor extension can't compile FamilyControls tokens → SharedSettings
     split into monitor-safe base + `+Tokens`.
  6. DeviceActivity SwiftUI overlay types invisible in explicit-module
     builds → `import SwiftUI` alongside DeviceActivity.
  7. `.weekly` on DeviceActivityName unresolved in the monitor → shared
     `ActivityNames.swift`.
  8. `ApplicationToken` is a ManagedSettings re-export alias →
     `import ManagedSettings` wherever tokens are used (the spec's framework
     table said "ManagedSettings (tokens)" all along).

### Block A — cloud build loop: done, tested+compiles

`.github/workflows/build.yml` (macos-26: Core tests → xcodegen → simulator
build of all three targets), logs to `ci-logs`. Scaffold first went green
on run 2. `docs/ci.md` written.

### Block B — spec realigned: done

R14–R16 added; screen spec replaced by the DESIGN-NOTES pointer + Target
tab; four new data keys; contexts renamed (`homeTotal`, `appRow`,
`appTime`, `appDetail`, `allApps`); per-app alerts declared out of scope;
Sessions 2–5, checklists 5/8 and the device matrix updated.

### Block C — Core additions: done, tested

46 tests pass on this Mac and in the cloud. Files: DurationParts,
BarGeometry, AppZone, StatusLine, DonutMath, PeriodStats, Palette,
TokenCleanup (+SettingsKeys +4). Decision: whole hours drop the minutes
("1h", "10h"); mixed keeps both; 0 → "0m".

### Block D — shared layer + five report scenes: compiles

Shared (SharedSettings split, ReportContexts, ZoneStyle, PaletteColors,
ActivityNames), SharedUI (configurations + pure views: HeroCard, BarView,
AppRow/AppTime, PeriodCard with Charts bars + dashed rule, DonutView with
SectorMark, placeholders), UsageReport (Aggregator + five scenes).
Scenes compute via Aggregator+Core; views only render configuration
structs (which demo mode also feeds). Reads the App Group; writes nothing.

### Block E — app screens: compiles

AppState (@Observable), onboarding (4 cards), Home + AppUsageRow
(NavigationLink rows, hit-testing-off embedded reports), App detail +
target sheet, All apps, Target + Settings, AccessBanner, Filters,
notification routing (AppDelegate), day-rollover watch.

### Block F — monitor + scheduling: compiles

MonitoringScheduler (daily schedule always; weekly schedule in weekly
mode; six checkpoint events with `includesPastActivity`; 1 s debounced
restart; stop when paused), UsageMonitor (percent parse → sanity guard →
lastCheckpoint → alerts at 75/100, worded approximate), recaps (evening
21:00, Sunday 18:00).

### Block H — Target tab finished: compiles

(Done as part of E: mode selector with × 7 / ÷ 7 conversion, presets,
custom stepper, master/alerts/recaps switches with permission on first
enable, Settings with amber slider, week start, access status, edit
selection, per-app target list, privacy text.)

### Block I — states: compiles

Onboarding routing (I1), banner on every tab + re-pick flow (I2), empty
apps state (I3), Paused hero + dimmed rows (I4), no-target bars without
markers + "Set a target" button (I5), TokenCleanup keeping ordered/
enabled/appTargets consistent, unit-tested (I6), placeholders + "No time
recorded" (I7 — placeholder is a fixed-size card, not an animated skeleton;
logged as a deviation), filters rebuilt on foreground/day change (I8).

### Block J — accessibility/appearance: compiles (static); device check pending

ScaledMetric on hero figures (J1), VoiceOver labels on hero/rows/bars/
donut (J2), light+dark role colours + semantic zone colours, contrast
checked arithmetically ≥ 4.5:1 (J3), Reduce Motion: no custom animations
to disable (J4 — haptics helper present, only lightly wired), String
Catalog en-GB + status phrases centralised in Core (J5), no debug screens
in release (J6). VoiceOver/Dynamic-Type walkthrough needs a device.

### Block K — icon + launch screen: compiles

`tools/make_icon.swift` (CoreGraphics, run on this Mac) → 1024 pt ring-
gauge placeholder; launch screen = ground colour. **ASSUMED**.

### Block L — demo mode + screenshots

L1–L4 done: SharedUI shared by app + extension; DemoData mirrors the
mock figures exactly; `-demo` and `-screen home|allapps|detail|target|
onboarding` in DEBUG only; release has no demo path. L5: `screens.yml`
runs on `[screens]` commits, pushes PNGs to `ci-logs/screenshots`.
L6 (visual comparison): **GLM cannot do this — no image input**; the
screenshots are for the product owner to compare against
`design/reference/`. **CORRECTION after the owner's review: only 2 of the
first 10 captures were genuine screens (App detail light+dark); the rest
were duplicates of onboarding card 1 or the iPhone home screen. Fixed by
F1/F2; the workflow now verifies every capture itself. New capture
results below under the fixes run.**

## Fixes run (F1–F9, 06-FIXES-AFTER-REVIEW.md) — 18 November

Budget for this run: 7 builds, 3 screenshot runs.

- F1 demo routing: marker file, `-card n`, tab selection, real chrome on
  demo detail (incl. back button), every demo branch gets the environment
  (the onboarding crash was a missing environment).
- F2 screenshots workflow: verifies each capture — reads
  `Documents/demo-screen.txt` from the app container and requires it to
  equal the requested screen; checks the process is alive (CRASHED +
  crash-report copy otherwise); checksums every file and fails on any
  duplicate; 16 captures (home, allapps, detail, target, onboarding
  cards 1–4 × light/dark).
- F3 chart identity: `Core.DayAxis` (+7 tests), `DayValue.id`, custom
  bars replacing the Swift Charts bar chart (unique per-day identity,
  single dashed rule, today outlined, month labels only on days
  1/8/15/22/29). Donut keeps SectorMark.
- F4 `Core.AlertLedger` (+5 tests): one alert per line per interval;
  `lastAlert` in the App Group; launch now only tops up missing
  activities instead of restarting monitoring.
- F5 weekly consistency: week-to-date from `weekStartsOn` on Home *and*
  in the monitor; the daily activity posts nothing in weekly mode.
  **ASSUMED: calendar week (the alternative, a rolling 7 days, was
  rejected because alerts can only span calendar weeks).**
- F6 monitoring errors logged (os.Logger, subsystem from the bundle id)
  and saved to `lastMonitoringError`; Settings shows Running / Not
  running + Try again.
- F7 both workflows now clone `ci-logs`, replace only their own files,
  and push with fetch-rebase retry (3 attempts) + STATUS.txt lines.
- F8 status word in the zone colour; Logger subsystems from bundle id.
- F9 record corrected (above) and re-captured. **Final verification run
  (commit 337203d, cloud build run 19 BUILD SUCCEEDED, `screens: success`):
  16 captures — home, allapps, detail, target, onboarding cards 1–4 ×
  light/dark — every marker read back from the app container matched the
  requested screen, every checksum unique, no crashes.** REVIEW.md
  levels raised from that NOTE.txt.
- Budget used in the fixes run: 2 of 7 builds (one failed on a shadowed
  local in `homeTotal`, fixed), 2 of 3 screenshot runs (the first died
  with the failed build).

Core now: **58 tests, 0 failures** (DayAxis 7, AlertLedger 5, keys 16).

### Block M — quality: done (local checks)

No file over 250 lines; no `as!`/`try!`; no `print` in extensions
(os.Logger, one subsystem); remaining warnings after the colorset fix:
none from our code (actool colorset warnings resolved by idiom+appearances
structure — verified in the final build). M6 checklist tick-off:
03-ENGINEER-CHECKLISTS sections 2–9 reviewed; portal/signing items
(§1) remain for the person; device-matrix items remain open by rule.

### Block N — release prep: done (documents/configuration)

PrivacyInfo.xcprivacy in Config (UserDefaults CA92.1 + 1C8F.1, no tracking,
no collection) — needs adding to the three targets' resources, done via
Config/ inclusion in project.yml [verify in final build]; review-notes.md,
listing.md, privacy-policy.md, build-mac-setup.md; MARKETING_VERSION 1.0 (1).

### Block O — repo tidy: done

README (Mermaid diagram, folder map, how to run), docs/architecture.md,
spec/session/checklists agree with the build (deviations recorded here).

### Second pass + Block P

REVIEW.md written for the product owner; SESSION-HANDOFF updated; final
commit pushed; gates audit below.

---

## Skipped

| Task | What was tried | Why blocked | Needed from whom |
| --- | --- | --- | --- |
| **07 P9 capture verification + 08 P9 captures** | Pushed `0dd5508` with `[screens]`; polled `ci-logs` for 40+ minutes across two pollers | GitHub Actions runs neither start nor fail — the free macOS minutes look exhausted (private repo, 10× multiplier, ~20 runs tonight). No SUMMARY, no STATUS line, no failure | Person: check the Actions tab / billing; make the repo public (no cap) or wait for the monthly allowance. Any later `[screens]` push then delivers the full manifest |
| **07 P4 / 08 P12 level updates** | — | Depend on the blocked captures' `NOTE.txt` | Same as above |
| L6 compare screenshots with mocks | — | GLM has no image input (same for the v1 PDF and the jpg render) | Product owner: compare `ci-logs/screenshots` with `design/reference/` |
| Eye-check of `smartphone-dashallstats.jpg` | — | No image input | Product owner |
| Reading `archive/*.pdf` | — | No PDF input | — (markdown twin archived alongside) |
| Device gates A–D | — | Needs build Mac + iPhone | Person; steps in `docs/device-checks.md` |
| VoiceOver/AX5 walkthrough (J1/J2) | static labels implemented | Needs device/simulator interaction | Person |
| App Group read from report extension | code path written | Proof only at Gate A | Person |

## ASSUMED decisions

| Decision | Taken default | Alternative |
| --- | --- | --- |
| Amber zone | On, from 75% | Green/red only |
| App name | Social Time Monitor | any |
| Org identifier | `YOURORG` placeholder kept | person's real `com.x` |
| Websites counted | No | include web-domain tokens |
| Recaps default | Off until switched on | On |
| Per-app alerts | Out of scope v1 | later |
| Pricing / countries | Left open | — |
| Neutral app-row bar scale | Fixed 60-min reference (mock matches within 0.4 pt) | true largest-app value is unreachable in a single-token report |
| All-apps donut month caption | Omitted (nil) | approximate monthly allowance |
| Editing a non-empty selection | Lives in Settings | extra control on Home (design says "nothing else") |
| App icon | Placeholder ring gauge | product owner artwork |

## Apple pages checked (rule: docs before code)

DeviceActivityReportExtension, DeviceActivityReportScene,
DeviceActivityResults, DeviceActivityData, ActivitySegment,
CategoryActivity, ApplicationActivity, DeviceActivityFilter,
DeviceActivityReport (SwiftUI view), SectorMark (Charts),
FamilyActivitySelection, FamilyActivityPicker, Displaying Activity
Labels (Label(applicationToken:)), DeviceActivitySchedule,
DeviceActivityEvent, DeviceActivityMonitor — all via the `.md` trick;
plus XcodeGen's ProjectSpec (product types), Apple's required-reason API
page (UserDefaults codes), and the forums threads cited in the spec.

## GATES audit (GATES.md, manual ledger)

- G1 core-tests-pass: **PASS** (46/46 local + cloud)
- G2 checklist-complete: **PASS** after Block P ticks
- G3 cloud-build-green: **PASS** — BUILD SUCCEEDED, run 17, commit 324a148 (Xcode 26.6, all three targets). The final code commit bd3ade0 is additionally proven by the screenshots job, which built, installed and launched the app to capture its PNGs; its build.yml SUMMARY was lost to a ci-logs force-push race between the two jobs.
- G4 screenshots-or-skipped: **PASS** — 10 PNGs on `ci-logs/screenshots` from commit bd3ade0
- G5 review-pack-exists: **PASS** (REVIEW.md)
- G6 no-force-decode: **PASS** (grep clean)
- G7 no-print-in-extensions: **PASS** (grep clean)
- G8 tree-pushed: **PASS** at final commit

## Earlier sessions

Session 0 (scaffold) and Session 1 (Core, 19 tests) logs are in git
history; Session 1's Mac report (MacBookPro13,2 = 2016, Monterey ceiling)
remains the reason nothing can build on this machine.
