# Gate A card — with the Diagnostics screen (~30 minutes)

Run the app on the iPhone (after `tools/first-run.sh`), open
**Settings → Diagnostics (Gate A checklist)** and work down this card.
The screen shows most answers itself; the sealed report at its centre
answers the rest. Copy the report at the end and paste it to GLM.

## Already seen without a phone (29 November)

Proven in the simulator, so the card below is only what needs the
iPhone: the app compiles for the device architecture (debug and
release); a first launch opens onboarding; with onboarding done and no
access it shows the banner and its empty states, never a blank page;
this Diagnostics screen opens and its host rows read honestly (access
Not Determined, counts 0, App Group wrote + read back = match); the
target, daily/weekly conversion, amber point and master switch store
and survive a relaunch (UI tests L1–L8).

What a simulator cannot show, and this card does: real access, real
usage figures inside the sealed report, the report reading the App
Group, monitoring thresholds and alerts.

## Set up (5 min)

1. Allow Screen Time access; tick the **Social** category + **YouTube**.
2. Target: **1 hour a day**; Monitoring on.
3. Use TikTok (or any chosen app) for about five minutes.
4. Re-open Diagnostics so everything refreshes.

## The checklist, in screen order

| Screen line | You check | Gate A # |
| --- | --- | --- |
| Screen Time access = PASS | automatic | — |
| Selection counts match what you picked | automatic | A1/A2 (setup) |
| App Group host echo = match | automatic | — |
| **Report's "App Group timestamp"** equals the host's Timestamp row | read the report | A8 |
| **Report's "Target read"** = 60 min | read the report | A4/A7 |
| **Report's "Today total"** ≈ your 5 minutes | read the report | A1 |
| **Apps returned** = your app count | read the report | A2 |
| **Day segments (35-day ask)** — note the number (history depth) | read the report | A15 |
| **Tap test** counter rises when tapped | tap it | A14 |
| Home rows: start the stopwatch, tap Stop when drawn | time by eye | A9 |
| Monitoring activities ≥ 1 | automatic | F4 |
| Notifications: send the test alert; it arrives in 10 s | tap + wait | — |

## Beyond the screen (10 min)

- **Home total** vs Settings › Screen Time (A1): the Diagnostics
  report's "Today total" is the same figure — compare once.
- **Remove an app** in the picker: counts drop (A3).
- **Alerts**: use an app past 75% of the 1-hour target; one alert
  arrives; force-quit + reopen — no repeat (A12).
- **Weekly mode**: set a weekly target; Home's week matches Screen
  Time's Monday-to-Sunday (A13).

## After the hour (well, 30 minutes)

1. Tap **Copy report**, fill in the `[____]` blanks from the report's
   rows, and paste it into `PROGRESS.md` under a "Gate A" heading.
2. For any FAIL: `docs/gate-a-outcomes.md` says which switch to flip —
   a one-line change, not a redesign.
3. The remaining device checks (A17–A24: time zones, browsers, PiP,
   pickups, pulses) follow when those features matter.

**That's the gate.** Everything in `REVIEW.md` marked "unverified on
device" moves to proven as this card's results land.
