# Alerts — what exists, how it is switched, what is proven

Every kind of alert sits behind its own switch in **Settings →
Alerts** (the standard iOS switch). The rules are in
`Packages/Core/Sources/Core/AlertPlan.swift` and are unit-tested; the
scheduler (`App/Monitoring/MonitoringScheduler.swift`) schedules the
threshold events and the background monitor
(`UsageMonitor/UsageMonitor.swift`) posts the banners and applies the
block.

| Switch | Does | Default | Stored as |
| --- | --- | --- | --- |
| Limit alerts | Banners at 75% and 100% of the overall target. The master: the five below only work while it is on. Also shown on the Target tab — one switch, two places. | off | `alertsEnabled` |
| Extra steps | Also at 50% and 90% | off | `alertExtraSteps` |
| Over-target reminders | Also at 125% and 150% | off | `alertOverTarget` |
| Per-app alerts | A banner when one app passes its own target | off | `alertPerApp` |
| Alert sound | The standard alert sound with each banner | **on** | `alertSound` |
| Break through Focus | Banners are time-sensitive: shown during Focus and Do Not Disturb | off | `alertTimeSensitive` |
| Block apps at the limit | Shields the monitored apps once the overall target is reached. Independent of the alert switches. | off | `shieldAtLimit` |

## Wording

| Step | Daily | Weekly |
| --- | --- | --- |
| 50% | Half of today's target used | Half of this week's target used |
| 75% | About three-quarters of today's target used | About three-quarters of this week's target used |
| 90% | Nearly at today's target | Nearly at this week's target |
| 100% | Today's target reached | This week's target reached |
| 125% | A quarter over today's target | A quarter over this week's target |
| 150% | Half as much again as today's target | Half as much again as this week's target |
| Per-app | One of your apps has reached its own target | (per-app targets are daily) |

Body of the overall banners: "Figures are approximate — open the app
for the accurate total." Per-app: "Open the app to see which one."
Tapping any banner opens the Apps tab.

## Rules

- One banner per step per day (per week in weekly mode); a later step
  still arrives. Per-app: one banner per app per day.
- In weekly mode only the weekly schedule alerts or blocks.
- An event that fires before that much usage was possible is dropped
  (the iOS early-fire guard), for banners and the block alike.
- The block lifts by itself at the next day (or week). The person can
  lift it sooner: Settings → Alerts → "Unblock until tomorrow" (or
  "until next week"). Switching the block off, changing the target or
  pausing monitoring also lifts it; if the limit is still passed the
  monitor applies it again.

## Limits, stated plainly

1. **A per-app banner cannot name the app.** Apple hides app names
   from the background monitor. The Apps tab shows which one.
2. **The block screen is Apple's standard one** ("restricted", OK). A
   custom screen with "Ignore for 15 minutes" needs two more
   extensions (ShieldConfiguration, ShieldAction) — held until the
   first run on an iPhone (`docs/later.md`).
3. **Break through Focus needs the Time Sensitive Notifications
   capability** (`com.apple.developer.usernotifications.time-sensitive`
   in `Config/SocialTimeMonitor.entitlements`). Cloud signing turns it
   on with the others. If signing ever refuses it, delete those two
   lines — the switch then does nothing and everything else works.
4. With extra steps on, each schedule carries seven threshold events
   instead of six; per-app alerts add one event per app target.

## Proven / unproven

- **tested**: `AlertPlanTests` (which steps alert under which
  switches, wording, per-app names and ledger, block and release,
  day/week intervals).
- **behaves** (simulator, real app): `AlertSwitchesUITests` — the
  defaults, the master gate, each switch storing on its own, the block
  switch and its release, weekly wording, all across a relaunch.
- **compiles** for the iPhone, debug and release.
- **unverified on device**: any banner actually arriving, its sound,
  breaking through Focus, the block appearing and lifting. These are
  Gate C (`docs/device-checks.md`, A12–A12f).
