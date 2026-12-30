# Mobile App QA Skill for Claude (Android)

A Claude skill that turns Claude into a lead-QA assistant for Android apps. Claude sees a real phone's screen and taps, swipes and types inside the app under test (and only that app) through a small adb "bridge" on a Windows computer. It runs a structured QA pipeline and delivers a Word bug report in a fixed card format and an Excel test suite.

Works with native, WebView/Capacitor, Flutter and React Native apps, and with any Android phone brand.

## What it does

- **Structured pipeline** with approval gates: intake, APK recon, domain and compliance research, acceptance criteria and test plan, screen-by-screen execution, manual checks, triage, deliverables.
- **Real-device testing** through Google's official `adb`. No scrcpy needed, which helps when Windows Smart App Control blocks unsigned tools.
- **Evidence capture**: screenshots, screen dumps, screen recordings and app logs saved to the QA's computer.
- **Standard deliverables**:
  - Word bug report: `BUG | Module | Description` cards with description, steps to reproduce and environment, expected and actual behavior, severity (Critical / Moderate / Minor) and attachments.
  - Excel test suite: Summary, Test Cases, Findings, Acceptance Criteria, Coverage Matrix, Not Tested and Developer Questions sheets.
- **Safety built in**: the bridge only acts while the app under test is on screen, testing is view-only by default, passwords never go in chat, and personal data is kept out of evidence.

## Repository layout

```
.
├── SKILL.md                            Instructions Claude follows (entry point of the skill)
├── README.md                           This file
├── CHANGELOG.md                        Version history
├── references/
│   ├── setup-guide.md                  Full setup and process guide for the QA
│   └── report-formats.md               Bug card, severity guide, report and test suite structure
├── templates/
│   └── bug-card.txt                    Bug / suggestion card template
└── scripts/
    ├── Start QA bridge.vbs             Windows bridge (edit APP_PACKAGE)
    ├── QA cleanup and disconnect.vbs   Removes bridge files from the phone and disconnects adb
    ├── bridge.sh                       Claude-side helper that sends bridge commands
    └── ui.py                           Lists tappable elements in a screen dump
```

The scripts are the single source of truth: the guides link to them instead of repeating the code.

## Quick start

1. **Add the skill to Claude**: zip this folder and upload it as a skill in Claude, or copy it into your Claude skills folder.
2. **Set up the phone**: turn on Developer options and USB debugging, plus your brand's extra switch if it has one (for example Xiaomi: "USB debugging (Security settings)"). See `references/setup-guide.md`, section 3.
3. **Set up the computer**: unzip Google's SDK Platform-Tools to `Downloads\qa-bridge\`, then copy both `.vbs` files from `scripts/` into that folder and set `APP_PACKAGE` to your app's package name.
4. **Start a session**: plug in the phone, open the app signed in to a test account, double-click `Start QA bridge.vbs`, and tell Claude "bridge on".
5. **Finish**: tell Claude "stop the bridge", run `QA cleanup and disconnect.vbs`, then revoke USB debugging authorizations on the phone.

Full details, brand-specific steps and troubleshooting are in [references/setup-guide.md](references/setup-guide.md).

## Requirements

- Android 7.0 or later and a USB data cable
- Windows 10/11 (macOS/Linux notes are in the setup guide)
- Claude desktop app, with the chat linked to the computer
- A test account for the app under test. Never use real customer data.
- Python 3.8+ for `ui.py`, and Bash for `bridge.sh` (both run in Claude's shell)

## Configuration

| Setting | Where | Default |
|---|---|---|
| `APP_PACKAGE` | `scripts/Start QA bridge.vbs` | `com.example.app` (change to your app's package name) |
| `QA_EVIDENCE_DIR` | Environment variable for `bridge.sh` | `$HOME/mnt/Downloads/qa-evidence` |

## Privacy

Test evidence (screenshots, screen dumps, recordings, logs) and generated reports can contain personal data, so `.gitignore` keeps them out of the repository. Don't commit APKs, `adb.exe`, credentials or real customer data.
