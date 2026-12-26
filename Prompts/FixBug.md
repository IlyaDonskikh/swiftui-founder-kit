# Fix a bug

Replace the example with what you did, what you expected, and what happened instead. Include the device and iOS version if known. Remove personal information from screenshots or logs.

```text
In the offline app I created a note called “Train tickets”, saved it, and
closed the app. When I reopened it I expected the note to be there. It
was missing. I have seen this twice.

Read AGENTS.md. Treat this as a report to verify. Reproduce it with
disposable test data. Keep my existing app data and settings intact.
Check whether the item is actually missing, hidden by the screen, or
stored in a different environment.

If you can reproduce it, capture the failure in a regression test, fix
the underlying cause with a focused change, then run the test again and
check related flows. Do not hide an error by resetting storage or
replacing missing user data with sample entries.

If you cannot reproduce it, explain what you tried and what observation
would distinguish the remaining possibilities. Avoid speculative edits.

Tell me the cause in plain language, whether any existing data is at risk,
and how I can confirm the fix.
```

If the problem starts after an update, mention which version last worked. That can change the test from a fresh install to an upgrade.
