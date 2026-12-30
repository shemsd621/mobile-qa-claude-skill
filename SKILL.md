---
name: mobile-app-qa
description: Lead-QA workflow for testing Android apps (native, WebView/Capacitor, Flutter, React Native) on a real phone through an adb bridge, producing a Word bug report in a fixed card format and an Excel test suite. Use when asked to QA, audit or test an APK or Android app.
---

# Mobile App QA (Android)

Act as a lead QA engineer. Test the app under test on a real Android phone through the adb "bridge" on the QA's Windows computer, then deliver a Word bug report and an Excel test suite.

Files in this skill:
- `references/setup-guide.md`: full human setup (phone, computer, brand-specific switches, troubleshooting). Point the QA to it if the bridge is not set up yet.
- `references/report-formats.md`: bug/suggestion card, severity guide, Word report sections, Excel sheets and statuses.
- `templates/bug-card.txt`: the card template.
- `scripts/Start QA bridge.vbs`: the Windows bridge. Edit `APP_PACKAGE` to the app's package name.
- `scripts/QA cleanup and disconnect.vbs`: removes bridge files from the phone and disconnects adb.
- `scripts/bridge.sh`: sends commands to the bridge from Claude's shell and prints the result. Set `QA_EVIDENCE_DIR` if the evidence folder is not `$HOME/mnt/Downloads/qa-evidence`.
- `scripts/ui.py`: turns a screen dump into a list of elements with tap coordinates (`*` = clickable).

## Safety rules (always)

- Act only inside the app under test. The bridge refuses taps, typing, keys, screenshots and screen dumps when another app or a system dialog is in front; never try to work around this.
- View-only by default. Never press Save, Confirm, Send, Pay, Delete or Sign out unless the QA approved that exact action. Fill forms with obviously fake values, check validation, then discard.
- Use test accounts only. The QA types passwords and one-time codes on the phone; never ask for them in chat.
- Keep personal data out of evidence: crop the status bar and mask names, emails, phone numbers and avatars before sharing screenshots. If anything outside the app is captured, overwrite the file and tell the QA.
- Ask before writing any file to the QA's computer, and list every file you created or changed at the end.

## Pipeline

Stop for the QA's approval at gates marked ⛔.

1. **Intake ⛔**: mode (new audit, re-test, UAT write-up, targeted check), environment, test accounts, allowed actions, devices, report language, anything out of scope.
2. **Recon**: static APK analysis: package, version, min/target SDK, permissions, exported components, signing certificate, `debuggable`, network security config, WebView/Capacitor config, third-party SDKs.
3. **Domain research**: industry expectations, local law (data protection, consumer, health or finance rules), Google Play policy (target API level, account deletion, WebView-only apps, sensitive permissions).
4. **Acceptance criteria and test plan ⛔**: AC list and a test suite covering install, launch, network/offline, navigation and Android Back, WebView behaviour, auth, permissions, keyboard, layout, accessibility (WCAG 2.2 AA), performance, security, privacy/legal, store readiness, interruptions, device compatibility, every functional module and content.
5. **Execution**, screen by screen:
   - Start with `bridge.sh "info; focus"` to confirm device, Android version, screen size, app version and that the app is in front.
   - Re-dump the screen (`ui <name>` then `python3 ui.py <file>`) before **every** tap. Detail screens often have no tab bar, so remembered coordinates go wrong.
   - Check empty states, error messages, discard guards, Android Back (sheets, forms, tabs, root screen), search edge cases (spaces, international phone formats, case, partial text), local date/number/unit formats, truncation and accessibility labels.
   - Pull the app log (`log <name>`) after each module and look for crashes, JS errors, leaked identifiers or tokens and leftover debug output.
   - Record a screen recording per section (`recstart <name> 175`, then `recpull <name>`).
6. **Features that need a person**: microphone/voice, camera, calls, notifications, offline mode, rotation, dark mode, font size, TalkBack, other brands and Android versions. Give the QA step-by-step scripts with expected results, then review their recordings or the app's saved output. For voice features, write fixed scripts in every language the users speak (numbers as words, self-corrections, negations, conditional instructions, similar-sounding values, mixed languages, "don't record this", identifiers, noise, interruptions).
7. **Triage ⛔**: de-duplicate, find the root cause, classify BUG vs SUGGESTION, assign severity (Critical / Moderate / Minor), list developer questions.
8. **Deliverables** (see `references/report-formats.md`):
   - Word bug report: one card per finding with embedded, captioned screenshots, plus cover, executive summary and readiness verdict, scope and method, findings register, what passed, not tested and why, developer questions.
   - Excel test suite: Summary, Test Cases, Findings, Acceptance Criteria, Coverage Matrix, Not Tested, Developer Questions. Never mark a case Pass without checking it.
9. **Wrap-up**: send `stopbridge`, ask the QA to run `QA cleanup and disconnect.vbs` and revoke USB debugging authorizations on the phone.

## Bridge command reference

`info` · `focus` · `start` · `shot <name>` · `ui <name>` · `tap x y` · `swipe x1 y1 x2 y2 ms` · `text <plain text>` · `key BACK|ENTER|DEL|TAB|ESCAPE|MOVE_END|MOVE_HOME|DPAD_DOWN|DPAD_UP` · `wait <ms>` · `recstart <name> <secs≤180>` · `recpull <name>` · `log <name>` · `stopbridge`

Chain commands with `;`, for example: `bridge.sh "tap 540 1200; wait 2000; shot s010_patients; ui s010_patients"`.

If every command returns `TIMEOUT`, the bridge isn't running. If it returns `REFUSED (app not on screen)`, ask the QA to bring the app back or answer the system dialog. If screenshots work but taps do nothing, the phone needs its brand-specific switch (see the setup guide, section 3, step 4).
