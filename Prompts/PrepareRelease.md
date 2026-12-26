# Check release readiness

Use this for a local rehearsal. Replace the first paragraph with the intended audience and the single flow that matters most.

```text
I want to send a first TestFlight build to five people. They must be able
to create a note, close the app, reopen it and edit the same note.

Read AGENTS.md and Docs/ReleaseChecklist.md. Review the current revision.
Run ./Scripts/test.sh and inspect the selected release configuration.
Keep verification offline. Do not change files, versions, signing, live
data or external services. Do not upload or distribute a build.

Check that the intended build uses the right data source, handles missing
configuration, and keeps sample data and test shortcuts out of release
flows. Inspect visible app identity, localization, accessibility, privacy
declarations and error recovery. Consider both a fresh install and an
upgrade with existing notes.

For each important check label the evidence as passed, failed or unverified.
Separate what you observed in the simulator from what still needs a device,
a backend or an App Store Connect account.

Give me a go or hold recommendation, the blockers in priority order, and
one short manual test script for my testers. Never paste credentials or
private configuration values into the report.
```

An offline test run can verify the user journey. Signing, server access, and distribution each need their own evidence.
