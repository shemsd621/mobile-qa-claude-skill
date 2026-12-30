# Report formats

### Bug / suggestion card (Word)

```
Title:
BUG | Module | Description            (or SUGGESTION | Module | Description)

Description:
•  What is the issue?                  (or "What is the suggestion?")
•  Why is it a problem (impact on user/system)?

Steps to Reproduce:
1. Step-by-step actions QA took
2. Environment: app version/build, device brand and model, Android version,
   screen size, network, test account (role only, no credentials), date

Expected Behavior:
•  What should happen if the system worked correctly

Actual Behavior:
•  What actually happened during testing (exact text and values)

Severity/Priority:
•  Critical / Moderate / Minor

Attachments:
•  Screenshots (embedded, captioned), recordings, logs (file names in qa-evidence\out)
```

Severity guide: **Critical**: safety, security, data loss, wrong clinical/financial values, store blocker. **Moderate**: breaks or degrades a key journey, compliance or accessibility failure. **Minor**: cosmetic, copy, low impact.

The Word report also contains: cover (app, device, test date, scope), executive summary and readiness verdict, scope and method, findings register, bugs grouped by severity, suggestions, what passed, not tested and why, questions for developers.

### Test suite (Excel)

Sheets: **Summary** (live counts), **Test Cases** (ID, section, screen, device, steps, expected, linked AC, priority, executor, status dropdown, actual, linked finding, tested by, date, not-tested reason), **Findings**, **Acceptance Criteria**, **Coverage Matrix** (by section and status), **Not Tested** (every case not run, with reason and who can run it), **Developer Questions**.

Statuses: Pass · Fail · Partial · Blocked · N/A · Not tested. Never mark Pass without checking.
