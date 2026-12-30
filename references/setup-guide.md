# Mobile App QA with Claude – Setup and Process Guide (Android)

This guide lets a QA engineer test any Android app (native, hybrid/WebView, Capacitor, Flutter, React Native) on a real phone with Claude as a lead-QA assistant. Claude can see the phone's screen and tap inside the app under test, and only that app, through a small "bridge" on the QA's Windows computer. The bridge uses `adb`, Google's official Android Debug Bridge.

It works with any Android phone model (Samsung, Xiaomi/Redmi/POCO, Pixel, Oppo, Vivo, Realme, OnePlus, Huawei, Motorola, Nokia and others). Brand-specific steps are listed where they differ.

---

## 1. What you get

- Claude reads the screen (screenshots and the on-screen text/accessibility tree) and taps, swipes, types and presses Back **only while the app under test is on screen**.
- Evidence saved to the QA computer: screenshots (`.png`), screen dumps (`.xml`), screen recordings (`.mp4`, up to 3 minutes each), app logs (`.txt`).
- Deliverables: a Word bug report in a fixed card format and an Excel test suite, with a "Not tested" sheet that explains every gap.

**What the bridge can't do (on purpose):** press Home or Recents, open other apps, change phone settings, install or uninstall apps, or type anything except plain test text. Those steps stay with the QA.

---

## 2. Requirements

| Item | Notes |
|---|---|
| Android phone, Android 7.0 or later | Screen recordings with `screenrecord` need Android 5+; microphone audio capture by mirroring tools needs Android 11+ |
| USB data cable | A charge-only cable will not work |
| Windows 10/11 computer | Steps below are for Windows; see section 11 for macOS/Linux |
| Claude desktop app, signed in, with this chat linked to the computer | Claude needs access to one folder (e.g. `Downloads`) for this session only |
| The APK under test | Installed by the QA |
| A **test account** in the app | Never use real customer or patient accounts |

---

## 3. Phone setup (once per phone)

1. **Install the APK** you are testing (allow "Install unknown apps" for your file manager if asked).
2. **Turn on Developer options:** Settings → About phone → tap **Build number** 7 times. On some brands the setting has another name:
   - Xiaomi/Redmi/POCO: Settings → About phone → **OS version** (tap 7 times)
   - Samsung: Settings → About phone → Software information → **Build number**
   - Oppo/Realme: Settings → About device → Version → **Build number**
   - Vivo: Settings → System → About phone → **Software version**
3. Open Developer options (usually Settings → System → Developer options; Xiaomi: Settings → Additional settings → Developer options) and turn on **USB debugging**.
4. **Brand-specific switch needed for taps:** without it, screenshots work but taps silently do nothing.
   - **Xiaomi / Redmi / POCO (MIUI, HyperOS):** turn on **USB debugging (Security settings)**. It may need a Mi account sign-in and a SIM card.
   - **Oppo / Realme / OnePlus (ColorOS):** turn on **Disable permission monitoring**, if present.
   - **Vivo / iQOO:** turn on **USB debugging (Security settings)**, if present.
   - **Huawei / Honor:** turn on **Allow ADB debugging in charge only mode**, if present.
   - Samsung, Pixel, Motorola, Nokia: nothing extra.
5. Connect the cable. On the phone choose **File transfer** if asked, then tap **Allow** on "Allow USB debugging?". Tick "Always allow from this computer" only if this is your own computer.

---

## 4. Computer setup (once per computer)

1. Download Google's **SDK Platform-Tools for Windows** (the official `adb` package) and unzip it to `Downloads\qa-bridge\`, so that `adb.exe` is at `Downloads\qa-bridge\adb.exe`.
   - Alternatively, the scrcpy Windows zip includes `adb.exe` and the DLLs it needs.
   - **Windows Smart App Control** may block unsigned tools such as scrcpy with "Bad Image … 0xc0e90002". Google's `adb.exe` is signed and normally runs. Don't turn Smart App Control off just for this: on many Windows versions it can't be turned back on without resetting Windows.
2. Create the evidence folder `Downloads\qa-evidence\` (the bridge creates `out\` inside it).
3. Copy [`scripts/Start QA bridge.vbs`](../scripts/Start%20QA%20bridge.vbs) to `Downloads\qa-bridge\` (section 8) and edit the one line `APP_PACKAGE = "..."` to your app's package name (for example `com.example.app`). Claude can find the package name from the APK.
4. Copy [`scripts/QA cleanup and disconnect.vbs`](../scripts/QA%20cleanup%20and%20disconnect.vbs) to the same folder (section 9). It needs no edits.

> Tip: let Claude write both scripts into the folder for you. It needs folder access for this session only, and you approve that in the Claude app.

---

## 5. Starting a session

1. Phone plugged in, unlocked, app under test open and signed in to the **test account**. Sign in yourself: never paste passwords into chat.
2. Double-click **`Start QA bridge.vbs`**. Nothing visible happens; it runs in the background.
3. Tell Claude **"bridge on"**. Claude sends `info; focus` to confirm the phone model, Android version, screen size, app version and that the app is in front.
4. Start a screen recording for each test section (Claude sends `recstart <name> 175`).

**To stop at any time:** tell Claude "stop the bridge", or end **wscript.exe** in Task Manager. Restarting the computer also stops it.

---

## 6. Test process (lead-QA pipeline)

Run the phases in order. Claude stops for your approval at the gates marked ⛔.

1. **Intake ⛔**: mode (new audit, re-test, UAT write-up, targeted check), environment (production or staging), accounts, allowed actions (default: view-only, nothing saved, sent, paid or deleted), devices, report language.
2. **Recon**: static APK analysis: package, versions, min/target SDK, permissions, exported components, signing certificate, debug flags, network security config, WebView/Capacitor config, third-party SDKs.
3. **Domain research**: industry expectations, local law (data protection, consumer, health or finance rules), Google Play policy (target API level, account deletion, WebView-only apps, sensitive permissions).
4. **Acceptance criteria and test plan ⛔**: AC list plus a test suite covering install, launch, network/offline, navigation and Back, WebView behaviour, auth, permissions, keyboard, layout/responsive, accessibility (WCAG 2.2 AA), performance, security, privacy/legal, store readiness, interruptions, device compatibility, every functional module, content.
5. **Execution**, screen by screen:
   - Before **every** tap, Claude re-reads the screen (`ui`) to confirm which screen it is on. Detail screens often have no bottom tab bar, so remembered coordinates go wrong.
   - Forms: fill with obviously fake test values to check validation, then **discard**. Never press Save/Confirm/Send/Pay/Delete/Sign out unless the QA approved it.
   - Check: empty states, error messages, discard guards, Android Back (sheets, forms, tabs, root screen), search edge cases (spaces, international phone formats, case, partial text), date/number/unit formats for the target country, text truncation, accessibility labels.
   - Pull the app log (`log <name>`) after each module: look for crashes, JS errors, leaked identifiers or tokens, leftover debug output.
6. **Features that need a human** (QA runs them on the phone while recording with the phone's own screen recorder, "Microphone" audio on): microphone/voice features, camera, calls, notifications, offline/airplane mode, rotation, dark mode, font size, TalkBack, low battery, other brands and Android versions. Claude supplies scripts and expected results, then reviews the videos or the app's saved output.
7. **Triage ⛔**: de-duplicate, root cause, BUG vs SUGGESTION, severity (Critical / Moderate / Minor), developer questions.
8. **Deliverables**: Word bug report and Excel test suite (section 10).

### Speech / voice feature scripts (if the app has one)

Use fixed scripts so output can be checked word by word, even if the recording turns out silent. Cover: numbers said as words, decimals and fractions, self-corrections ("15… no, 50"), negations ("no allergy"), stop/continue instructions, conditional instructions ("only if…"), similar-sounding values (13 vs 30, mg vs mcg), mixed languages, names with joined letters, two speakers, small talk that should be excluded, "don't record this" requests, personal identifiers, background noise, a long recording, and interruptions (lock screen, home, incoming call, airplane mode during upload, Back, rotation). Write each script in every language your users speak, with a pronunciation line and the expected output.

---

## 7. Safety rules

- The bridge refuses taps, swipes, typing, keys, screenshots and screen dumps unless the app under test is on screen. A system permission dialog also counts as "not the app", so the QA answers those.
- View-only by default. Anything that saves, sends, pays, deletes or signs out needs the QA's explicit approval.
- Passwords and one-time codes are typed by the QA on the phone, never in chat.
- Evidence stays on the QA computer. Don't screenshot real personal data; use test accounts and fake names only.
- If anything outside the app is captured by mistake, overwrite that file and tell the QA.

---

## 8. Bridge script (Windows) – `Start QA bridge.vbs`

Source: [`scripts/Start QA bridge.vbs`](../scripts/Start%20QA%20bridge.vbs). Copy it to `Downloads\qa-bridge\` and edit only the `APP_PACKAGE` line.

How it works: Claude writes a request file (`qa-evidence\req.txt`); the bridge runs each command through `adb` and writes the result to `qa-evidence\done.txt`. Every command that reads or touches the screen first checks that the app under test is in front, and refuses otherwise. Each run is logged to `qa-evidence\bridge_log.txt`.

### Claude-side helpers (run in Claude's shell on the linked computer)

- [`scripts/bridge.sh`](../scripts/bridge.sh): sends one request line (commands separated by `;`) and prints the result. Set `QA_EVIDENCE_DIR` if the evidence folder is not `$HOME/mnt/Downloads/qa-evidence`.
- [`scripts/ui.py`](../scripts/ui.py): turns a screen dump into a list of elements with tap coordinates (`*` = clickable).

Example: `bridge.sh "tap 540 1200; wait 2000; shot s010_patients; ui s010_patients"`, then `python3 ui.py .../out/s010_patients.xml`.

**Command reference:** `info` · `focus` · `start` · `shot <name>` · `ui <name>` · `tap x y` · `swipe x1 y1 x2 y2 ms` · `text <plain text>` · `key BACK|ENTER|DEL|TAB|ESCAPE|…` · `wait <ms>` · `recstart <name> <secs≤180>` · `recpull <name>` · `log <name>` · `stopbridge`

---

## 9. Cleanup script – `QA cleanup and disconnect.vbs`

Source: [`scripts/QA cleanup and disconnect.vbs`](../scripts/QA%20cleanup%20and%20disconnect.vbs). Copy it next to the bridge script.

Run it once at the end, with the phone still plugged in. It removes only the files the bridge created on the phone (`/sdcard/qa_ui.xml`, `/sdcard/qa_rec_*.mp4`), logs what it removed to `qa-evidence\cleanup_log.txt`, and disconnects adb.

**Then, on the phone:**
1. Developer options → **Revoke USB debugging authorizations**.
2. Turn off any brand-specific switch from section 3, step 4, then **USB debugging**, and optionally **Developer options**.

**On the computer (optional):** delete `Downloads\qa-bridge`. Keep `Downloads\qa-evidence` for the bug report, or archive it.

---

## 10. Report formats

See [`report-formats.md`](report-formats.md) for the bug/suggestion card, severity guide, Word report sections and Excel test suite structure. The card on its own is in [`templates/bug-card.txt`](../templates/bug-card.txt).

---

## 11. Troubleshooting

| Symptom | Fix |
|---|---|
| `adb devices` lists nothing / "unauthorized" | Use a data cable, choose File transfer, accept "Allow USB debugging?" on the phone |
| Screenshots work, taps do nothing | Brand switch from section 3, step 4 (Xiaomi: "USB debugging (Security settings)") |
| Every command returns `TIMEOUT` | Bridge not running: double-click `Start QA bridge.vbs` again |
| Commands return OK but no files appear | Quoting: `RunCmd` must wrap the command in outer quotes (already done in `scripts/Start QA bridge.vbs`) |
| "Bad Image … 0xc0e90002" | Windows Smart App Control is blocking an unsigned DLL; use Google's signed `adb.exe` instead of that tool |
| `REFUSED (app not on screen)` | The app is in the background or a system dialog is open; the QA brings the app back or answers the dialog |
| Screen dump shows only one `WebView` node | The page was still loading; wait 1–2 s and dump again |
| Recording file is 0 bytes | It was pulled before `screenrecord` finished; wait for the time limit, then `recpull` again |
| Taps land on the wrong element | Re-dump the screen before tapping; layouts move when errors appear, the keyboard opens or a screen has no tab bar |

**macOS / Linux:** install `adb` (Android Platform-Tools) and use the same commands from a small shell loop instead of the VBS file: read `req.txt`, run `adb …`, write `done.txt`, with the same app-in-front check before any screen capture or input.
