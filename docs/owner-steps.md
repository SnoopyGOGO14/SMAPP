# Owner steps — from Developer Program to app on your iPhone

Click by click, no engineering needed. Written 27 November 2026,
corrected 30 November 2026 after the pre-iPhone audit (API key role,
where the UDID is, when Developer Mode appears, the install route for
this Mac, and repeat builds); every technical claim is in
`docs/device-route.md` with its source.

Before starting, check the iPhone: **Settings → General → About →
iOS Version** must read **17.4 or later**.

## 0. Join the Apple Developer Program (once, ~$99/yr)

1. Go to developer.apple.com/programs and enrol as an Individual.
2. You get a Team ID (10 characters) — you'll need it in step 3.

## 1. Register the app's identifiers and your iPhone

1. Sign in at developer.apple.com/account.
2. **Identifiers → + → App IDs** — create these three (Bundle ID,
   explicit, no capabilities needed yet; the cloud signing turns the
   capabilities on):
   - `com.<your-org>.socialtimemonitor`
   - `com.<your-org>.socialtimemonitor.UsageReport`
   - `com.<your-org>.socialtimemonitor.UsageMonitor`
3. **Identifiers → App Groups** is not needed by hand if the build
   step below succeeds; if it fails, create the group
   `group.com.<your-org>.socialtimemonitor` and tick it on all three
   App IDs.
4. **Devices → +** — register your iPhone: paste its **UDID**. Find
   it on the Mac: plug the iPhone in, open **Finder**, click the
   iPhone in the sidebar, then click the small grey line under its
   name until it shows the UDID; right-click → Copy UDID. (iPhone
   Settings does not show it.)
5. Choose your organisation word (just the part after "com.", lower
   case, letters and digits only, e.g. `yourname`) and put it into
   `Config/org.txt` in the project — replace the single line
   `YOURORG` — or tell Claude the word and it does it. The device
   build stops with `org-not-set` until this is done.

## 2. Create the App Store Connect API key

1. Sign in at appstoreconnect.apple.com → **Users and Access →
   Integrations → App Store Connect API**.
2. **+** → name it "build machine" → role **Admin** → Generate.
   (Cloud signing creates the certificate and profiles itself; reports
   from other developers say a lesser role is refused at that step.)
3. **Download API Key** (a `.p8` file — once only). Note the **Key ID**
   (shown in the table) and the **Issuer ID** (shown above the table).

## 3. Add the four repository secrets on GitHub

1. On the repo page: **Settings → Secrets and variables → Actions →
   New repository secret**, four times:
   - `ASC_KEY_ID` — the Key ID
   - `ASC_ISSUER_ID` — the Issuer ID
   - `ASC_KEY_P8` — the whole `.p8` file's contents (open it in
     TextEdit; paste everything, including the BEGIN/END lines)
   - `TEAM_ID` — your Team ID from step 0
2. While you are there, if you want the free cloud builds back:
   **Settings → General → Danger Zone → Change visibility → Public**
   (the repo was scanned on 27 November: no secrets in history —
   `docs/public-readiness.md`).

## 4. Run the device build

1. On the repo: **Actions → device → Run workflow**. Leave
   **configuration** on **Debug** (that build carries the Diagnostics
   screen step 6 needs). Tick **ota** if you want the install link of
   step 5 — see the note there first. Press **Run workflow**.
2. Wait ~15 minutes; the run ends with an artefact
   **SocialTimeMonitor-ipa** (the `.ipa` inside), and, with **ota**
   ticked, an install link in `device/INSTALL-LINK.txt` on the
   `ci-logs` branch.
3. Building again later is fine: each run first removes the
   certificate the previous run made, then makes a fresh one.

## 5. Install, then turn on Developer Mode

Apple Configurator now needs macOS 15.7 or later, and this Mac runs
macOS 12, so the install goes over the air instead.

1. **Over the air (needs the ota box ticked in step 4).** On the
   iPhone, in Safari, open the link from `INSTALL-LINK.txt` and tap
   **Install**. The app icon appears on the Home Screen.
   *What ticking the box means:* the build is placed on the repo's
   public Releases page so the iPhone can fetch it. Anyone with the
   link can download the file; it installs only on iPhones registered
   in step 1. The box is off unless you tick it.
2. Tap the new app icon once. iOS says Developer Mode is required.
3. Now **Settings → Privacy & Security → Developer Mode → on** — the
   switch only appears after a development app has been installed.
   The iPhone restarts; confirm **Turn On** after the restart.
4. If the over-the-air install is refused: borrow any Mac on macOS
   15.7+ for ten minutes, install **Apple Configurator** (App Store,
   free), plug the iPhone in, and drag the `.ipa` onto it → Add.

## 6. First run and the report

1. Open the app: allow Screen Time access, tick Social + YouTube,
   set a 1-hour target.
2. Use TikTok for five minutes.
3. **Settings → Diagnostics → Copy report** — paste it into a message
   to Claude. That single screen tells us which parts work with real
   data and which fallback (if any) to switch on.
4. Then work down `docs/device-checks.md` (alerts, sound, the block).

## 7. Start early: the request for sharing the app later

Running on your own iPhone needs nothing more. Sharing the app through
TestFlight or the App Store needs Apple's **Family Controls
(Distribution)** entitlement for each of the three identifiers, and
Apple answers in its own time. Ask now, at
developer.apple.com/contact/request/family-controls-distribution, so
the answer is waiting when the app is ready.

## If any step fails

Tell Claude the step and what the screen said — `docs/device-route.md`
has a fallback for each, and the last resort is one hour on any
Apple-silicon Mac.
