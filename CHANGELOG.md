# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-30

### Added
- `SKILL.md` with the lead-QA pipeline, safety rules and bridge command reference.
- Windows adb bridge (`Start QA bridge.vbs`) that only acts while the app under test is on screen.
- Cleanup script that removes bridge files from the phone and disconnects adb.
- Claude-side helpers: `bridge.sh` (send commands) and `ui.py` (list tappable elements).
- Setup guide, report formats (Word bug card, Excel test suite) and bug card template.
